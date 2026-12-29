import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../compliance/legal_content.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';

/// 打开一份协议全文（App 内嵌页面）。
Future<void> openLegalDoc(BuildContext context, LegalDocument doc) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => LegalDocScreen(doc: doc)),
  );
}

/// 复制联系邮箱并给出轻提示，联系页 / 关于页 / 协议页共用。
Future<void> copyContactEmail(BuildContext context) async {
  // 先拿到 messenger 再 await，避免跨异步间隙使用 context。
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(const ClipboardData(text: kContactEmail));
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('邮箱已复制：$kContactEmail')),
    );
}

// ---------------------------------------------------------------------------
// 首次启动同意弹窗
// ---------------------------------------------------------------------------

/// 首次启动（或协议版本更新后）展示的隐私同意弹窗。
/// 采用不可关闭的独立页面承载：页面内提供默认未勾选的空白复选框，
/// 必须由用户主动勾选并点击“同意并继续”后才进入业务页面，
/// 在此之前不进入任何业务页面，也不触发相机、相册等任何系统能力。
class PrivacyConsentScreen extends StatefulWidget {
  const PrivacyConsentScreen({super.key});

  @override
  State<PrivacyConsentScreen> createState() => _PrivacyConsentScreenState();
}

class _PrivacyConsentScreenState extends State<PrivacyConsentScreen> {
  /// 空白复选框的勾选状态：默认未勾选，必须由用户主动勾选后才能同意。
  bool _agreed = false;

  /// 用户未勾选协议就点「同意并继续」时的轻提示，避免按钮静默无响应。
  void _warnNotChecked() {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('请先阅读并勾选同意《用户协议》与《隐私政策》')),
      );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final bool? exit = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('确定退出吗？'),
        content: const Text(
          '需要你同意《用户协议》与《隐私政策》后，才能使用发型库、拍照诊断与打卡记录等功能。',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('再想想'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('退出应用'),
          ),
        ],
      ),
    );
    if (exit == true) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Scaffold(
      backgroundColor: tokens.background,
      body: Stack(
        children: <Widget>[
          Positioned(
            right: -70,
            top: -60,
            child: _BackdropOrbit(
              diameter: 230,
              color: tokens.primary,
              alpha: .07,
            ),
          ),
          Positioned(
            left: -90,
            bottom: -80,
            child: _BackdropOrbit(
              diameter: 280,
              color: tokens.primary,
              alpha: .05,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      StyleTraceLogoRow(
                        markSize: 60,
                        dark: tokens.isDark,
                        showSlogan: true,
                      ),
                      const SizedBox(height: 24),
                      _ConsentCard(
                        tokens: tokens,
                        agreed: _agreed,
                        onAgreedChanged: (bool value) =>
                            setState(() => _agreed = value),
                        onDecline: () => _confirmExit(context),
                        onAccept: () => context.readAppState.acceptConsent(),
                        onAcceptWithoutAgree: _warnNotChecked,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '$kAppShortName $kAppVersionName · 本地离线 · 无需登录',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: .4,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsentCard extends StatelessWidget {
  const _ConsentCard({
    required this.tokens,
    required this.agreed,
    required this.onAgreedChanged,
    required this.onDecline,
    required this.onAccept,
    required this.onAcceptWithoutAgree,
  });

  final StyleTokens tokens;
  final bool agreed;
  final ValueChanged<bool> onAgreedChanged;
  final VoidCallback onDecline;
  final VoidCallback onAccept;
  final VoidCallback onAcceptWithoutAgree;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: tokens.outline),
        boxShadow: tokens.shadowLifted,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.tintFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.privacy_tip_outlined,
                  size: 20,
                  color: tokens.primary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Eyebrow('PRIVACY & TERMS', color: tokens.primary),
                    const SizedBox(height: 3),
                    const Text(
                      '隐私政策与用户协议',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '欢迎使用型迹',
            style: TextStyle(
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w900,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '在开始之前，请了解我们如何对待你的信息：',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.6,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          _point(tokens, Icons.person_off_outlined, '不收集账号、手机号等个人身份信息'),
          _point(tokens, Icons.phone_iphone_rounded, '偏好、收藏、浏览与打卡只保存在本机'),
          _point(tokens, Icons.no_photography_outlined, '照片仅在本机离线分析，不上传、不留存'),
          _point(tokens, Icons.block_outlined, '无广告，无第三方统计与追踪 SDK'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: tokens.softFill,
              borderRadius: BorderRadius.circular(tokens.radiusSm),
            ),
            child: _ConsentNotice(tokens: tokens),
          ),
          const SizedBox(height: 4),
          _ConsentCheckbox(
            tokens: tokens,
            agreed: agreed,
            onChanged: onAgreedChanged,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: agreed ? onAccept : onAcceptWithoutAgree,
              child: const Text('同意并继续'),
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onDecline,
              style: TextButton.styleFrom(
                foregroundColor: tokens.textSecondary,
              ),
              child: const Text('不同意并退出'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _point(StyleTokens tokens, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: Icon(icon, size: 15, color: tokens.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackdropOrbit extends StatelessWidget {
  const _BackdropOrbit({
    required this.diameter,
    required this.color,
    required this.alpha,
  });

  final double diameter;
  final Color color;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(alpha),
        border: Border.all(color: color.withOpacity(alpha * 1.6)),
      ),
    );
  }
}

/// 同意弹窗中的协议说明：正文 + 两个大触控目标的协议入口按钮，
/// 避免小字号内联链接难以点击。协议入口只负责查看，勾选同意由下方空白复选框完成。
class _ConsentNotice extends StatelessWidget {
  const _ConsentNotice({required this.tokens});

  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '请先阅读以下协议，再在下方勾选同意：',
          style: TextStyle(
            fontSize: 12,
            height: 1.65,
            color: tokens.textSecondary,
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: <Widget>[
            Expanded(
              child: _LegalLinkButton(
                tokens: tokens,
                icon: Icons.description_outlined,
                label: '《用户协议》',
                onTap: () => openLegalDoc(context, userAgreement),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _LegalLinkButton(
                tokens: tokens,
                icon: Icons.privacy_tip_outlined,
                label: '《隐私政策》',
                onTap: () => openLegalDoc(context, privacyPolicy),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 空白复选框行：默认未勾选，必须由用户主动点击勾选后才表示同意。
/// 整行（复选框 + 文字）都可点击，触控区域高度不小于 44，便于拇指操作。
class _ConsentCheckbox extends StatelessWidget {
  const _ConsentCheckbox({
    required this.tokens,
    required this.agreed,
    required this.onChanged,
  });

  final StyleTokens tokens;
  final bool agreed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: agreed,
      label: '我已阅读并同意《用户协议》与《隐私政策》',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onChanged(!agreed),
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  // 视觉上保留空白方框：未勾选时是描边空框，勾选后才填充主色与对勾。
                  AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.fast),
                    curve: AppMotion.enter,
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: agreed ? tokens.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: agreed ? tokens.primary : tokens.textSecondary,
                        width: 1.6,
                      ),
                    ),
                    child: agreed
                        ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: tokens.onPrimary,
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '我已阅读并同意《用户协议》与《隐私政策》',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegalLinkButton extends StatelessWidget {
  const _LegalLinkButton({
    required this.tokens,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final StyleTokens tokens;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '查看$label',
      child: Material(
        color: tokens.card,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: tokens.primary.withOpacity(.28)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 14, color: tokens.primary),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: tokens.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 协议页 / 关于页底部的联系邮箱卡片。
class ContactEmailCard extends StatelessWidget {
  const ContactEmailCard({super.key, this.title = '还有疑问？'});

  final String title;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return AppCard(
      highlight: true,
      elevated: false,
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tokens.primary.withOpacity(.11),
              borderRadius: BorderRadius.circular(tokens.radiusXs),
            ),
            child: Icon(Icons.mail_outline_rounded,
                size: 18, color: tokens.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  kContactEmail,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.primary,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () => copyContactEmail(context),
            icon: const Icon(Icons.copy_rounded, size: 14),
            label: const Text('复制'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 协议全文页（内嵌）
// ---------------------------------------------------------------------------

class LegalDocScreen extends StatelessWidget {
  const LegalDocScreen({super.key, required this.doc});

  final LegalDocument doc;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return AppScaffold(
      title: doc.title,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
        children: <Widget>[
          _DocHeader(tokens: tokens, doc: doc),
          for (int index = 0; index < doc.sections.length; index++) ...<Widget>[
            const SizedBox(height: 12),
            _SectionCard(
              tokens: tokens,
              index: index + 1,
              section: doc.sections[index],
            ),
          ],
          const SizedBox(height: 16),
          const ContactEmailCard(title: '对本协议有疑问？'),
          const SizedBox(height: 14),
          Center(
            child: Text(
              '$kAppDisplayName · $kLegalVersionLabel · $kLegalUpdatedDate',
              style: TextStyle(fontSize: 11, color: tokens.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocHeader extends StatelessWidget {
  const _DocHeader({required this.tokens, required this.doc});

  final StyleTokens tokens;
  final LegalDocument doc;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: tokens.radius,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Eyebrow(doc.eyebrow, color: tokens.primary),
          const SizedBox(height: 6),
          Text(
            doc.title,
            style: const TextStyle(
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.w900,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '版本 $kLegalVersionLabel · 更新日期 $kLegalUpdatedDate · 生效日期 $kLegalEffectiveDate',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
            decoration: BoxDecoration(
              color: tokens.softFill,
              borderRadius: BorderRadius.circular(tokens.radiusSm),
              border: Border.all(color: tokens.primary.withOpacity(.16)),
            ),
            child: Text(
              doc.summary,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.7,
                color: tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.tokens,
    required this.index,
    required this.section,
  });

  final StyleTokens tokens;
  final int index;
  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: tokens.radius,
      elevated: false,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.tintFill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: tokens.primary,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  section.heading,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.35,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.2,
                  ),
                ),
              ),
            ],
          ),
          if (section.paragraphs.isNotEmpty || section.bullets.isNotEmpty)
            const SizedBox(height: 10),
          for (final String paragraph in section.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                paragraph,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.75,
                  color: tokens.textSecondary,
                ),
              ),
            ),
          for (final String bullet in section.bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      bullet,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.7,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (section.table.isNotEmpty) _buildTable(tokens),
        ],
      ),
    );
  }

  Widget _buildTable(StyleTokens tokens) {
    final List<String> header = section.table.first;
    final List<List<String>> rows =
        section.table.skip(1).toList(growable: false);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Container(
        decoration: BoxDecoration(
          color: tokens.surfaceMuted,
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          border: Border.all(color: tokens.outline),
        ),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 9, 11, 7),
              child: Row(
                children: <Widget>[
                  Expanded(
                    flex: 3,
                    child: Text(
                      header[0],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: tokens.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 7,
                    child: Text(
                      header[2],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: tokens.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final List<String> row in rows)
              Container(
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: tokens.outline)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 3,
                          child: Text(
                            row[0],
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 7,
                          child: Text(
                            row[2],
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.55,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '场景：${row[1]}',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: tokens.textSecondary,
                      ),
                    ),
                    if (row.length > 3) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        '授权：${row[3]}',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 联系我们与问题反馈
// ---------------------------------------------------------------------------

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return AppScaffold(
      title: '联系我们与问题反馈',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
        children: <Widget>[
          _ContactHero(tokens: tokens),
          const SizedBox(height: 14),
          AppCard(
            radius: tokens.radius,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.edit_note_rounded,
                        size: 19, color: tokens.primary),
                    const SizedBox(width: 7),
                    const Text(
                      '写邮件时建议附上',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _tip(tokens, '机型与系统版本（系统「设置 - 关于手机」中查看）'),
                _tip(tokens, 'App 版本号（「我的 - 关于型迹」中查看）'),
                _tip(tokens, '问题描述与复现步骤，越具体越好'),
                _tip(tokens, '相关截图或录屏，方便我们快速定位'),
                const SizedBox(height: 4),
                Divider(height: 18, color: tokens.outline),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.schedule_rounded,
                        size: 15, color: tokens.textSecondary),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '我们会在收到邮件后的 15 个工作日内回复。功能建议、内容纠错、合作咨询也欢迎通过同一邮箱联系。',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.65,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: '常见问题',
            eyebrow: 'FAQ',
            subtitle: '先看看这里，也许能马上解决',
          ),
          const SizedBox(height: 10),
          for (int index = 0; index < contactFaqs.length; index++) ...<Widget>[
            _FaqCard(tokens: tokens, item: contactFaqs[index]),
            if (index != contactFaqs.length - 1) const SizedBox(height: 8),
          ],
          const SizedBox(height: 18),
          Center(
            child: Text(
              '$kAppDisplayName · $kAppVersionName',
              style: TextStyle(fontSize: 11, color: tokens.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tip(StyleTokens tokens, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 7.5),
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.6,
                color: tokens.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactHero extends StatelessWidget {
  const _ContactHero({required this.tokens});

  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Color onHero = tokens.isDark ? tokens.onPrimary : Colors.white;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        gradient: tokens.brandGradient,
        borderRadius: BorderRadius.circular(tokens.radius),
        boxShadow: tokens.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.alternate_email_rounded, size: 14, color: onHero),
              const SizedBox(width: 5),
              Text(
                'CONTACT US',
                style: TextStyle(
                  color: onHero,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '有问题，写封邮件给我们',
            style: TextStyle(
              color: onHero,
              fontSize: 20,
              height: 1.25,
              fontWeight: FontWeight.w900,
              letterSpacing: -.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '使用中遇到问题、发现错误或有功能建议，欢迎随时联系我们。',
            style: TextStyle(
              color: onHero.withOpacity(.86),
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 11, 6, 11),
            decoration: BoxDecoration(
              color: onHero.withOpacity(.14),
              borderRadius: BorderRadius.circular(tokens.radiusSm),
              border: Border.all(color: onHero.withOpacity(.22)),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.mail_outline_rounded, size: 18, color: onHero),
                const SizedBox(width: 9),
                Expanded(
                  child: SelectableText(
                    kContactEmail,
                    style: TextStyle(
                      color: onHero,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .2,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => copyContactEmail(context),
                  tooltip: '复制邮箱',
                  icon: Icon(Icons.copy_rounded, size: 17, color: onHero),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => copyContactEmail(context),
              style: FilledButton.styleFrom(
                backgroundColor: onHero,
                foregroundColor: tokens.primary,
              ),
              icon: const Icon(Icons.copy_all_rounded, size: 17),
              label: const Text('复制邮箱地址'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '复制后打开任意邮件 App，粘贴到收件人即可发送。',
            style: TextStyle(
              color: onHero.withOpacity(.72),
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.tokens, required this.item});

  final StyleTokens tokens;
  final FaqItem item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: tokens.radiusSm,
      elevated: false,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.tintFill,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Q',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: tokens.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.question,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Text(
              item.answer,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.7,
                color: tokens.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
