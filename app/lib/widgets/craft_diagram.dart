import 'package:flutter/material.dart';

import '../craft_guides.dart';

/// 图解内的编号色板：与图例编号一一对应。
const Color dCoral = Color(0xFFFF7A66);
const Color dSky = Color(0xFF4EA8FF);
const Color dMint = Color(0xFF32C48D);
const Color dAmber = Color(0xFFF5B544);
const Color dViolet = Color(0xFFB28CFF);

/// 标题 + 4 条图例；每条都与画面中同编号的标注元素一一对应。
class CraftDiagramSpec {
  const CraftDiagramSpec({
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String title;
  final String subtitle;
  final List<DiagramLegendItem> items;
}

class DiagramLegendItem {
  const DiagramLegendItem({
    required this.number,
    required this.color,
    required this.title,
    required this.detail,
  });

  final int number;
  final Color color;
  final String title;
  final String detail;
}

DiagramLegendItem _l(int n, Color c, String title, String detail) {
  return DiagramLegendItem(
    number: n,
    color: c,
    title: title,
    detail: detail,
  );
}

List<DiagramLegendItem> _items(
  String t1, String d1,
  String t2, String d2,
  String t3, String d3,
  String t4, String d4,
) {
  return <DiagramLegendItem>[
    _l(1, dCoral, t1, d1),
    _l(2, dSky, t2, d2),
    _l(3, dMint, t3, d3),
    _l(4, dAmber, t4, d4),
  ];
}

CraftDiagramSpec buildCraftDiagramSpec(CraftGuide guide, CraftStep step) {
  final String id = guide.id;
  final String title = step.title;
  switch (step.diagram) {
    case CraftDiagram.assessment:
      return _assessmentSpec(id);
    case CraftDiagram.moisture:
      return _moistureSpec(id);
    case CraftDiagram.part:
      return _partSpec(id);
    case CraftDiagram.airflow:
      return _airflowSpec(id);
    case CraftDiagram.direction:
      return _directionSpec(id, title);
    case CraftDiagram.product:
      return _productSpec(id);
    case CraftDiagram.texture:
      return _textureSpec(id, title);
    case CraftDiagram.curl:
      return _curlSpec(id, title);
    case CraftDiagram.spray:
      return _spraySpec(id);
    case CraftDiagram.inspect:
      return _inspectSpec(id);
    case CraftDiagram.pin:
      return _pinSpec(title);
  }
}

CraftDiagramSpec _assessmentSpec(String id) {
  switch (id) {
    case 'fringe':
      return CraftDiagramSpec(
        title: '刘海基准与三束落点',
        subtitle: '正面三根参考线，对照模型实际发长',
        items: _items(
          '眉上安全线', '刘海长度停在眉上 0.5-1cm，睁眼不遮瞳',
          '三束分点', '中间 2-3cm、左右各 3-4cm，各自独立起卷',
          '眼尾落点', '左右发束落点不超过眼尾，连接处不留缺口',
          '发根旋涡点', '旋涡处不强行分缝，分束要绕开旋涡',
        ),
      );
    case 'slick':
      return CraftDiagramSpec(
        title: '分线起点与发旋位置',
        subtitle: '俯视分线走向，避开对抗发旋',
        items: _items(
          '分缝起点', '眉头到眉峰之间的上方作为分线起点',
          '分线走向', '向斜后延伸到后脑，保持直线不弯折',
          '长侧发流', '长侧向后上方梳，短侧向后下方收',
          '发旋避让点', '发旋处不硬压，用短侧发流自然盖住',
        ),
      );
    case 'buzz':
      return CraftDiagramSpec(
        title: '发际线与可抓长度',
        subtitle: '确认前额与顶部是否够长可抓',
        items: _items(
          '前额发际线', '发际线轮廓清楚，前额长度 1-2cm 即可抓',
          '顶部基准线', '头顶保留约 1cm 高度，不把发根压贴',
          '耳上边缘', '两侧推到耳上，耳廓完整露出',
          '发旋方向', '顺发旋方向轻压，不逆着发根硬抓',
        ),
      );
    case 'mullet':
      return CraftDiagramSpec(
        title: '顶部、侧区、后颈三段',
        subtitle: '三段长度分开确认，方向相反才成立',
        items: _items(
          '顶部基准线', '头顶 5-7cm，能向后上方抓立',
          '后颈基准线', '后颈保留 3-5cm，可向下顺收',
          '耳上过渡线', '两侧收在耳上，不遮耳廓、不鼓出',
          '三段分界', '顶部 / 侧区 / 后颈长度分明，过渡不连成一片',
        ),
      );
    case 'men_perm':
      return CraftDiagramSpec(
        title: '卷度目标与湿度',
        subtitle: '先确认卷束大小、湿度与温度上限',
        items: _items(
          '卷度目标', '卷束直径 1-2cm，保留弹性而不是细碎毛卷',
          '七成湿基准', '捏不出水但仍有潮感，卷束能自然成束',
          '脸周上限', '脸周卷束不高于颧骨，避免压住眼睛',
          '发旋起点', '从发旋向外分区，不逆着发旋硬卷',
        ),
      );
    case 'women_waves':
      return CraftDiagramSpec(
        title: '卷棒尺寸与温度上限',
        subtitle: '干发、梳通，再选对卷棒与温度',
        items: _items(
          '卷棒直径', '细软发选 26mm；正常发选 28-32mm',
          '温度上限', '细软发 160℃，正常发不超过 180℃',
          '干燥基准', '头发完全干透，发尾能顺滑梳通',
          '发尾检查', '发尾无打结、无分叉硬拉，否则先修剪',
        ),
      );
    case 'bob':
      return CraftDiagramSpec(
        title: '发尾落点与回弹',
        subtitle: '长度够绕圆梳半圈，发根能回弹',
        items: _items(
          '发尾落点', '发尾在下巴到锁骨之间，可向内带半圈',
          '圆梳半圈', '发尾至少能绕圆梳半圈，太短会外翘',
          '发根回弹', '手掌压下松开后发根能回弹，不立刻贴头皮',
          '两侧层次', '两侧无断层，后脑有低层次圆弧',
        ),
      );
    case 'long':
      return CraftDiagramSpec(
        title: '发长、发尾与发流方向',
        subtitle: '先梳通再吹，方向从发根到发尾一致',
        items: _items(
          '发尾分叉', '发尾没有大结，分叉范围不超过 2cm',
          '头顶蓬松线', '头顶发根不贴头皮，保留自然高度',
          '发长基准', '发尾长度超过锁骨，脸周可带弧度',
          '发流方向', '所有发束从上到下同一方向，不逆向吹尾',
        ),
      );
    case 'updo':
      return CraftDiagramSpec(
        title: '底座位置与后颈发际',
        subtitle: '后脑中部或耳下，避开后颈旋涡',
        items: _items(
          '底座位置', '后脑中部或耳下，绑在发际线上方 3-4cm',
          '发尾长度', '发尾能绕底座一圈，能全部收进发圈',
          '后颈旋涡', '有明显旋涡时底座上移，避开拉扯点',
          '脸周碎发', '预留左右各 2-3 缕，不把所有头发收光',
        ),
      );
    default:
      return CraftDiagramSpec(
        title: '发长、耳上与发旋基准',
        subtitle: '正面三条参考线，对照自身发长与发旋',
        items: _items(
          '顶部基准线', '顶部最长发束自然下垂至少 4cm，才能立起抓纹理',
          '刘海参考线', '前额发束长度约 7cm，可向前带出弧度',
          '耳上安全线', '两侧发束不盖住耳廓，鬓角干净利落',
          '发旋起点', '找到头顶发旋中心，记住头发自然倒向哪侧',
        ),
      );
  }
}

CraftDiagramSpec _moistureSpec(String id) {
  switch (id) {
    case 'fringe':
      return CraftDiagramSpec(
        title: '刘海底座微湿范围',
        subtitle: '只打湿刘海根部三角区，其余保持干爽',
        items: _items(
          '刘海底座三角区', '仅中间束根部三角区打湿，范围不超过 3cm',
          '喷瓶距离', '喷瓶距发根 15cm，均匀 2-3 下',
          '只到七成湿', '发根微湿不滴水，发尾保持干态',
          '两侧保持干', '左右连接处不喷水，避免毛躁炸开',
        ),
      );
    case 'slick':
      return CraftDiagramSpec(
        title: '全干标准与冷风收尾',
        subtitle: '从发根到发尾无潮感，再压顺应',
        items: _items(
          '全干基准', '发根到发尾完全干透，手摸无潮感',
          '风口顺发流', '风口顺着分线方向，从上往下压服',
          '发根无水滴', '头皮与发根无残留水滴，避免定型后塌',
          '冷风收尾', '最后冷风 10 秒锁住方向与光泽',
        ),
      );
    case 'buzz':
      return CraftDiagramSpec(
        title: '半干即可，不要全干',
        subtitle: '擦到不滴水，发根保留一点湿度',
        items: _items(
          '半干基准', '不滴水但仍微潮，约五成干',
          '毛巾按压', '毛巾包住头发按压吸水，不要来回揉搓',
          '发根留湿', '发根保留少量水分，吹风时才能立起',
          '等待 10 秒', '整理工具等 10 秒，让水分均匀再吹',
        ),
      );
    case 'men_perm':
      return CraftDiagramSpec(
        title: '卷束保水，不揉搓',
        subtitle: '保留三到四成水分，直接上弹力素',
        items: _items(
          '保留 30%-40% 水分', '卷束仍柔软成束，捏不出水即可',
          '毛巾按压', '用毛巾从下往上托压，吸走多余水分',
          '不揉搓卷束', '不要来回搓，避免卷度散开和毛躁',
          '立刻上弹力素', '擦干后直接取弹力素，不等全干',
        ),
      );
    case 'women_waves':
      return CraftDiagramSpec(
        title: '隔热喷雾覆盖全头',
        subtitle: '距 20cm 喷 6-8 下，尤其覆盖发尾',
        items: _items(
          '喷雾距离', '发油喷雾距头发 20cm，不贴发喷',
          '全头 6-8 下', '左右前后均匀覆盖，每区 1-2 下',
          '覆盖发尾', '发尾与中段重点喷，防止热损伤',
          '等待 20 秒', '喷完等 20 秒成膜，再分区开始卷',
        ),
      );
    case 'bob':
      return CraftDiagramSpec(
        title: '发根八成干、发尾微湿',
        subtitle: '圆梳更容易带出内扣弧度',
        items: _items(
          '发根八成干', '发根干爽蓬松，发尾仍柔软微潮',
          '毛巾按压', '按压到不滴水，不要用毛巾搓发尾',
          '发尾保湿', '发尾保留一点水分，内扣不易炸毛',
          '吹风机中温', '中温中风先吹发根，发尾留到造型时再带',
        ),
      );
    case 'long':
      return CraftDiagramSpec(
        title: '护发素只涂发中到发尾',
        subtitle: '避开头皮，停留 30 秒冲净',
        items: _items(
          '护发素用量', '约 2 元硬币大小，先在掌心搓开',
          '涂抹范围', '只涂发中到发尾最后 20cm，不碰发根',
          '避开头皮', '头皮保持清爽，避免扁塌和出油',
          '保留水分', '冲净后毛巾按压，保留约三成水分再吹',
        ),
      );
    default:
      return CraftDiagramSpec(
        title: '七成湿才是可塑状态',
        subtitle: '不滴水、仍能梳出方向，再开始吹风',
        items: _items(
          '七成湿基准', '捏不出水但仍有潮感，头顶保留 20%-30% 水分',
          '毛巾按压 30 秒', '毛巾包住按压吸水，不要来回搓',
          '不滴水即可', '发尾不滴水就停，太干会失去可塑性',
          '喷壶局部补湿', '发根太干时喷 2 下，静置 20 秒再吹',
        ),
      );
  }
}

CraftDiagramSpec _partSpec(String id) {
  switch (id) {
    case 'fringe':
      return CraftDiagramSpec(
        title: '刘海拆成三束',
        subtitle: '中间束、左束、右束分别夹起，各自吹方向',
        items: _items(
          '中间束 2-3cm', '发根位于眉中上方，先单独吹起发根',
          '左束 3-4cm', '从偏分处向左侧带，落点不超过眼尾',
          '右束 3-4cm', '与左束对称，保持连接处不留缺口',
          '夹子固定点', '鸭嘴夹只夹发根附近，避免夹出折痕',
        ),
      );
    case 'women_waves':
      return CraftDiagramSpec(
        title: '上下两层、左右四区',
        subtitle: '沿耳上线分层，每区每次只取 3cm 发束',
        items: _items(
          '上层左区', '夹起固定，等下层完成后放下',
          '上层右区', '与左区对称，分界沿头顶中线',
          '下层左区', '沿耳上水平线分开，每次取 3cm 发束',
          '下层右区', '先卷下层，卷完再放下上层覆盖',
        ),
      );
    case 'mullet':
      return CraftDiagramSpec(
        title: '顶部、侧区、后颈分区',
        subtitle: '三个区域方向不同，必须分开处理',
        items: _items(
          '顶部区', '头顶范围最大，向后上方吹并抓束',
          '侧区', '两侧收在耳上，向下压服不鼓出',
          '后颈区', '后颈保留的长度，沿后脑向下顺吹',
          '分界线', '沿耳上到后脑划清边界，产品不跨区',
        ),
      );
    case 'updo':
      return CraftDiagramSpec(
        title: '脸周留碎发，其余向后集中',
        subtitle: '脸周左右各留 2-3 缕，其余全部收拢',
        items: _items(
          '脸周碎发', '左右各留最外层 2-3 缕，修饰下颌线',
          '头顶集中点', '头顶头发向后梳，不鼓包、不贴头皮',
          '后脑底座', '其余头发集中到后脑中部，准备绑低马尾',
          '收拢方向', '两侧碎发以外的头发全部向后归入底座',
        ),
      );
    default:
      return CraftDiagramSpec(
        title: '按发旋分三区',
        subtitle: '头顶一区、两侧各一区，后区自然放下',
        items: _items(
          '头顶区', '以发旋为圆心，直径约 8cm 范围夹起',
          '左侧区', '沿耳上弧线分层，夹子夹在发根附近',
          '右侧区', '与左侧对称，边界清楚不拉扯头皮',
          '后区', '剩余后区自然放下，吹完前区最后处理',
        ),
      );
  }
}

CraftDiagramSpec _airflowSpec(String id) {
  switch (id) {
    case 'fringe':
      return CraftDiagramSpec(
        title: '圆梳抬根与方向',
        subtitle: '风口从下往上，冷风固定弧度',
        items: _items(
          '圆梳放发根下方', '圆梳放在中间束发根下方，向上抬起',
          '风口从下往上', '风口 15cm 从下往上吹发根 5 秒',
          '向外下带方向', '梳子向侧下方带出弧度，不压回发根',
          '冷风固定', '关热风，冷风 5 秒再松开圆梳',
        ),
      );
    case 'slick':
      return CraftDiagramSpec(
        title: '风口顺分线压服',
        subtitle: '顺着分线从上往下，两侧贴压',
        items: _items(
          '风口顺分线', '风嘴沿分线方向，距头发约 10cm',
          '从上往下压', '风口从发根向发尾移动，不逆向吹',
          '两侧贴压', '手掌或梳子贴住两侧向下压服',
          '冷风收尾', '冷风 5 秒固定分线与光泽方向',
        ),
      );
    case 'buzz':
      return CraftDiagramSpec(
        title: '只吹发根方向与轮廓',
        subtitle: '前额向上、两侧向下，高度不超过 1cm',
        items: _items(
          '前额发根向上', '前额发根向上吹 5 秒，立起即可',
          '两侧向下顺', '两侧沿耳上向下吹，压服不外炸',
          '掌心压发尾', '掌心轻压发尾，让顶部高度不超过 1cm',
          '局部高度 ≤1cm', '只在局部补吹，不整头吹高',
        ),
      );
    case 'mullet':
      return CraftDiagramSpec(
        title: '顶部向上、后颈向下',
        subtitle: '两个相反方向，过渡区不要吹乱',
        items: _items(
          '顶部向后上方', '顶部发根向后上方吹，托起体积',
          '后颈向下顺', '后颈发束沿后脑向下吹顺',
          '两侧服帖', '两侧顺耳上向下压，避免鼓出',
          '保住顶部体积', '不触碰顶部已吹好的发根',
        ),
      );
    case 'men_perm':
      return CraftDiagramSpec(
        title: '低温烘罩，不拨动卷束',
        subtitle: '距离 5cm 慢烘，完全冷却再碰',
        items: _items(
          '低温低风', '烘罩档低温低风，避免热风直吹卷束',
          '距离约 5cm', '烘罩轻轻罩住卷束，不贴头皮',
          '不拨动', '烘干过程不梳、不揉，保持卷束形状',
          '冷却定型', '停止加热后等 2 分钟，完全冷却再抓',
        ),
      );
    case 'bob':
      return CraftDiagramSpec(
        title: '头顶三向逆根，后脑上托',
        subtitle: '先吹起发根，再用圆梳提拉',
        items: _items(
          '三向逆根吹', '头顶向左、右、后三个方向分别逆根吹 10 秒',
          '后脑从下往上', '低头，从后颈发根向上吹 10 秒托起后脑',
          '圆梳提拉', '圆梳从发根向上托 5 秒，不贴头皮硬拉',
          '冷风锁弧度', '冷风定型 5 秒再松开，避免弧度回落',
        ),
      );
    case 'long':
      return CraftDiagramSpec(
        title: '只逆根吹头顶',
        subtitle: '发尾留到顺发流时再吹，避免毛躁',
        items: _items(
          '向左逆根', '头顶左侧发根向右逆吹 10 秒',
          '向右逆根', '头顶右侧发根向左逆吹 10 秒',
          '向后逆根', '头顶后侧发根向前逆吹 10 秒',
          '圆梳向上托', '圆梳从发根向上托 5 秒，发尾不吹',
        ),
      );
    default:
      return CraftDiagramSpec(
        title: '逆发根预吹 + 顺向定型',
        subtitle: '先让发根离开头皮，再顺发流收方向',
        items: _items(
          '风口距发根 15cm', '风口离发根约 15cm，避免烫头皮',
          '逆发根方向', '头顶发根向上、向后逆吹 10 秒立起',
          '顺发流方向', '顺头发自然流向带出方向，不来回乱吹',
          '冷风 5 秒锁形', '热风塑形后冷风 5 秒，手松开不塌',
        ),
      );
  }
}

CraftDiagramSpec _directionSpec(String id, String title) {
  if (id == 'long') {
    return CraftDiagramSpec(
      title: '顺发流吹到全干',
      subtitle: '梳子带着头发向下走，风口跟着梳子',
      items: _items(
        '大板梳从发根开始', '头发分左右两半，梳子从发根顺到发尾',
        '风口跟随向下', '风嘴朝下，跟着梳子从发根移到发尾',
        '每束 8-10 秒', '每束吹 8-10 秒直到全干，不逆向吹尾',
        '发流方向一致', '所有发束同一方向，发尾顺直有光泽',
      ),
    );
  }
  if (id == 'updo') {
    return CraftDiagramSpec(
      title: '只收最外层碎发',
      subtitle: '脸周保留自然线条，后颈向下压',
      items: _items(
        '脸周碎发', '发蜡棒只带最外层碎发，向后轻带',
        '保留 1-2 缕', '不要全部收光，留 1-2 缕自然线条',
        '后颈碎发', '后颈碎发向下压，干净不翘',
        '不压盘发主体', '产品避开盘发主体，避免压乱形状',
      ),
    );
  }
  if (id == 'slick') {
    return CraftDiagramSpec(
      title: '按分线梳向两侧',
      subtitle: '长侧向后上、短侧向后下，不交叉',
      items: _items(
        '分线', '沿已定分线梳开，不来回改线',
        '长侧向后上方', '长侧从发根向后上方梳，带出蓬松弧度',
        '短侧向后下方', '短侧贴着头皮向后下方压',
        '边界不交叉', '两侧发流在分线处汇合，不跨越覆盖',
      ),
    );
  }
  if (id == 'mullet') {
    return CraftDiagramSpec(
      title: '顶部与后颈反向过渡',
      subtitle: '顶部向后上、后颈向下，交界不粘连',
      items: _items(
        '顶部向后上方', '顶部发束向后上方吹出体积',
        '后颈向下', '后颈发束沿后脑向下顺吹',
        '交界不粘连', '顶部与后颈交界处保持层次，不糊成一片',
        '侧区不动', '侧区已经压服，不再用大风触碰',
      ),
    );
  }
  if (id == 'fringe') {
    return CraftDiagramSpec(
      title: '三束刘海的连接方向',
      subtitle: '中间向上、左右分别带出，两侧连接不留缝',
      items: _items(
        '中间束向上', '中间束发根先向上吹，再向前轻放',
        '左束向内', '左束向右侧带出弧度，与中间束衔接',
        '右束向外', '右束向右侧带，形成自然分缝',
        '两侧连接', '连接处补吹 3 秒，不留缺口或硬折',
      ),
    );
  }
  return CraftDiagramSpec(
    title: '主发流方向与收边顺序',
    subtitle: '后区到两侧再到前区，前区最后处理',
    items: _items(
      '后区向下', '后区发根先顺发流向下吹，建立主方向',
      '两侧耳上后压', '两侧沿耳上弧线向后下方压服',
      '前区最后', '前区保留到最后，用残余纹理向前带',
      '鬓角收外层', '鬓角只收最外层，贴合脸侧不压耳',
    ),
  );
}

CraftDiagramSpec _productSpec(String id) {
  String tag;
  String d1;
  String t2 = '掌心完全搓开';
  String d2;
  String t3 = '带到指缝与指尖';
  String d3;
  String t4;
  String d4;
  switch (id) {
    case 'fringe':
      tag = '米粒大小发蜡';
      d1 = '一次只取米粒大小，分 3 束只捏发尾';
      d2 = '两掌对搓 5 秒，搓成完全透明薄膜';
      d3 = '用指尖捏住每束发尾，不碰发根';
      t4 = '余量带过不补量';
      d4 = '手上剩余薄膜带过连接处，不再额外取蜡';
      break;
    case 'slick':
      tag = '葡萄大小发油';
      d1 = '一次取葡萄大小，掌心充分搓热搓开';
      d2 = '双手合拢搓 10 秒，直到看不到白色块';
      d3 = '用梳子蘸取指缝产品，从发根梳向发尾';
      t4 = '梳进发丝不浮表面';
      d4 = '梳子反复梳 2 遍，产品均匀不结块不滴油';
      break;
    case 'buzz':
      tag = '半粒黄豆发泥';
      d1 = '只取半粒黄豆大小，量多会结白屑';
      d2 = '掌心彻底搓匀，薄膜均匀不粘手';
      d3 = '指腹只带边缘与发际线，不碰头顶';
      t4 = '不碰顶部发根';
      d4 = '顶部只用余量轻带，保证不粘不塌';
      break;
    case 'men_perm':
      tag = '1 泵弹力素';
      d1 = '取 1 泵弹力素，按发量可调到 1.5 泵';
      d2 = '双掌搓匀，产品呈半透明水感';
      d3 = '手指从发尾向上托抓，让卷束均匀裹上';
      t4 = '不梳开、不堆发根';
      d4 = '抓出成束卷度即可，避免梳开或堆在发根';
      break;
    case 'women_waves':
      tag = '1-2 滴发油';
      d1 = '按发量取 1-2 滴，细软发只取 1 滴';
      d2 = '指腹对搓开，变成极薄油膜';
      d3 = '只捏发尾最外层，向上托 2 次';
      t4 = '不碰发根与头皮';
      d4 = '发根不涂油，避免卷度塌陷或显油';
      break;
    case 'bob':
      tag = '1 滴发油';
      d1 = '只取 1 滴，宁少勿多';
      d2 = '指腹完全搓开，看不到油珠';
      d3 = '顺着内扣方向只带发尾最外层';
      t4 = '不破坏内扣方向';
      d4 = '顺内扣带 2 次，不向外反拉发尾';
      break;
    case 'long':
      tag = '1-2 滴发油';
      d1 = '取 1-2 滴，只用于最后 10cm 发尾';
      d2 = '指腹搓开成薄膜，不滴落';
      d3 = '从发尾向上带 2 次，均匀覆盖发尾';
      t4 = '不抹到发根';
      d4 = '发根保持清爽蓬松，避免贴头皮';
      break;
    default:
      tag = '黄豆大小发泥';
      d1 = '一次不超过黄豆大小，分 2-3 次少量使用';
      d2 = '双掌对搓到完全透明，不留白色块';
      d3 = '指尖蘸取，带到指缝与外层发尾';
      t4 = '薄透薄膜才合格';
      d4 = '头发摸起来干爽不粘手，无白屑、不滴油';
  }
  return CraftDiagramSpec(
    title: '取量、乳化与上产品',
    subtitle: '先在手心乳化，再少量多次带到发丝',
    items: _items(
      tag, d1,
      t2, d2,
      t3, d3,
      t4, d4,
    ),
  );
}

CraftDiagramSpec _textureSpec(String id, String title) {
  if (id == 'women_waves') {
    return CraftDiagramSpec(
      title: '宽齿梳梳开波浪',
      subtitle: '从发尾向上梳 2-3 次，保留连续波浪',
      items: _items(
        '从发尾开始', '低头，用宽齿梳从发尾开始向上带',
        '向上梳 2-3 次', '每次只梳一小段，不硬拉打结',
        '不要从发根硬拉', '从发根向下拉会把卷度梳直',
        '托住发尾', '梳开后用手托住发尾，保留蓬松与弹性',
      ),
    );
  }
  if (id == 'buzz') {
    return CraftDiagramSpec(
      title: '前额抓 3 个小束',
      subtitle: '只处理前额，大小不一、高度不超过 1cm',
      items: _items(
        '前额 3 束', '食指拇指在前额捏出 3 小束，间距均匀',
        '高度 ≤1cm', '每束只提起约 1cm，避免尖刺太高',
        '只捏发尾', '指尖只捏发尾最外层，不连根拔',
        '大小略有差异', '3 束宽窄略不同，看起来更自然',
      ),
    );
  }
  if (id == 'slick') {
    return CraftDiagramSpec(
      title: '发尾轻收与光泽',
      subtitle: '只收发尾，不翘钩、不滴油',
      items: _items(
        '发尾轻收', '指尖顺着发流轻捏发尾，收拢毛躁',
        '不翘成钩', '不要向上提拉，避免发尾翘起',
        '保留光泽', '顺发流抚平，让光泽均匀不结块',
        '无白屑不滴油', '检查发丝无白色残留，指尖不发亮滴油',
      ),
    );
  }
  if (id == 'mullet') {
    return CraftDiagramSpec(
      title: '顶部抓束、后颈收顺',
      subtitle: '顶部 5-6 束向后，后颈 1 滴发油向下',
      items: _items(
        '顶部 5-6 束', '指尖从前向后捏出 5-6 束大小不一的纹理',
        '后颈 1 滴发油', '后颈只用 1 滴发油，向下顺带收毛躁',
        '后颈不碰顶部', '产品不带到顶部，避免顶部塌陷',
        '保留顶部体积', '抓束后不压顶部，保持向后上方的体积',
      ),
    );
  }
  if (id == 'men_perm') {
    return CraftDiagramSpec(
      title: '抖动发根，保留卷束',
      subtitle: '完全冷却后轻抖，不梳开、不补产品',
      items: _items(
        '轻抖发根', '手指插入发根轻抖，打散僵硬感',
        '保留卷束', '卷束保持成束，不梳开成毛躁',
        '不补产品', '不再叠加弹力素，避免厚重结块',
        '无白屑', '检查发根与卷束，无白色残留',
      ),
    );
  }
  return CraftDiagramSpec(
    title: '指尖抓出大小不一的束',
    subtitle: '只捏发尾，5-7 束交错，不连成一片',
    items: _items(
      '发束宽 1-2cm', '每束宽约 1-2cm，太宽会成块',
      '大小不一', '束的粗细与高度略有差异，纹理才自然',
      '只捏发尾中段', '指尖捏发尾到中段，不碰发根',
      '方向交错 5-7 束', '相邻发束方向略微交错，共 5-7 束',
    ),
  );
}

CraftDiagramSpec _curlSpec(String id, String title) {
  if (id == 'bob') {
    return CraftDiagramSpec(
      title: '圆梳半圈：脸周向内、后区向外',
      subtitle: '热风塑形、冷却后再松开圆梳',
      items: _items(
        '圆梳+热风 6 秒', '圆梳放在发尾下方，热风不超过 8 秒',
        '脸周向内半圈', '脸周 3cm 发束向脸方向带半圈内扣',
        '后区向外半圈', '后区最外层圆梳放在发尾上方，向外带',
        '冷却 3 秒再放开', '保持圆梳不动冷却 3 秒，弧度才持久',
      ),
    );
  }
  if (id == 'long') {
    return CraftDiagramSpec(
      title: '脸周只带半圈内扣',
      subtitle: '长发不需要明显卷度，自然柔和即可',
      items: _items(
        '脸周 3cm 发束', '只取脸周最外层 3cm 宽发束',
        '圆梳放发尾下方', '圆梳托住发尾，向内带半圈',
        '热风 5 秒', '中温热风 5 秒，不贴脸不烫根',
        '冷却 3 秒', '保持 3 秒再放开，左右弧度一致',
      ),
    );
  }
  return CraftDiagramSpec(
    title: '卷棒尺寸、发束与停留时间',
    subtitle: '从发中开始卷，不贴头皮，冷却后放开',
    items: _items(
      '卷棒 26-32mm · 160-180℃', '细软发 26mm/160℃；正常发不超过 180℃',
      '每束 3cm，从发中开始', '只卷发中到发尾，卷棒不贴头皮',
      '停留 6-8 秒', '每束停留不超过 8 秒，避免热损伤',
      '冷却后再放开', '松开后不要立刻拉直，冷却 2 分钟再梳',
    ),
  );
}

CraftDiagramSpec _spraySpec(String id) {
  String dist;
  String d1;
  String d2;
  String d3;
  switch (id) {
    case 'buzz':
      dist = '30cm · 只喷前额 1 下';
      d1 = '只在前额上方轻喷 1 下，量极少';
      d2 = '不喷两侧与后颈，避免结块发硬';
      d3 = '喷完等 10 秒，检查前额束是否更立体';
      break;
    case 'fringe':
      dist = '20-25cm · 刘海 1-2 下';
      d1 = '只喷刘海主体，每束 1 下，不喷发根';
      d2 = '距离 20-25cm，避免局部过湿结块';
      d3 = '喷完等 10 秒，轻托发尾看是否回弹';
      break;
    case 'slick':
      dist = '25-30cm · 全头 2-3 下';
      d1 = '均匀覆盖分线与两侧，每区 1 下';
      d2 = '不要喷太多，避免油头变硬或出现白点';
      d3 = '喷完等 10 秒，检查分线位置是否清晰';
      break;
    case 'mullet':
      dist = '25cm · 顶部 2 下、侧区 1 下';
      d1 = '顶部喷 2 下固定体积，侧区各 1 下收服';
      d2 = '不喷后颈，避免后颈发束粘连';
      d3 = '喷完等 10 秒，再检查顶部与后颈过渡';
      break;
    case 'men_perm':
      dist = '30cm · 全头 2-3 下';
      d1 = '从下往上轻喷卷束，每区 1 下';
      d2 = '不喷发根，避免根部粘成一片';
      d3 = '等 10 秒后托一下发尾，确认卷度有弹性';
      break;
    case 'women_waves':
      dist = '30cm · 全头 3-4 下';
      d1 = '从下往上轻喷发尾与中段，每区 1 下';
      d2 = '不喷发根，避免根部结块变硬';
      d3 = '等 10 秒后托住发尾，确认波浪能回弹';
      break;
    case 'bob':
      dist = '30cm · 脸周与后区各 1 下';
      d1 = '在脸周和后区各轻喷 1 下，共 2-3 下';
      d2 = '不喷发根，防止内扣被压塌';
      d3 = '等 10 秒后用手托一下发尾，确认弧度还在';
      break;
    case 'updo':
      dist = '30cm · 盘发与后颈 2-3 下';
      d1 = '在盘发主体和后颈各喷 1 下，脸周只 1 下';
      d2 = '不要近距离喷满脸周，避免粘连成片';
      d3 = '等 10 秒检查合并发夹是否隐藏、无白点';
      break;
    default:
      dist = '25cm · 每区 1 下';
      d1 = '距离头发约 25cm，每个区域轻喷 1 下';
      d2 = '从发根到发尾均匀覆盖，避开眼睛';
      d3 = '喷完等 10 秒定型，再检查是否有白屑';
  }
  return CraftDiagramSpec(
    title: '定型喷雾距离与用量',
    subtitle: '少量多次、保持距离，喷后冷却再检查',
    items: _items(
      dist, d1,
      '每区 1 下', d2,
      '避开眼睛与发根', '喷时闭眼，不要贴近发根喷',
      '冷却 10 秒再检查', d3,
    ),
  );
}

CraftDiagramSpec _inspectSpec(String id) {
  String f1;
  String f2;
  String f3;
  String f4;
  switch (id) {
    case 'buzz':
      f1 = '前额高度与发际线轮廓';
      f2 = '左侧耳上边界干净';
      f3 = '右侧边界与左侧对称';
      f4 = '后颈过渡自然、无断层';
      break;
    case 'slick':
      f1 = '分线是否笔直清晰';
      f2 = '左侧贴合不鼓出';
      f3 = '右侧贴合不鼓出';
      f4 = '分线延伸方向一致、光泽均匀';
      break;
    case 'mullet':
      f1 = '顶部体积与向后方向';
      f2 = '左侧过渡自然';
      f3 = '右侧过渡自然';
      f4 = '后颈顺直不炸毛';
      break;
    case 'men_perm':
      f1 = '正面卷度与顶部高度';
      f2 = '左侧不炸开';
      f3 = '右侧不炸开';
      f4 = '后脑卷束完整、有弹性';
      break;
    case 'women_waves':
      f1 = '左右卷度高度是否接近';
      f2 = '左侧脸周卷度不压眼';
      f3 = '右侧后脑圆弧饱满';
      f4 = '后脑卷束无结块、无死折';
      break;
    case 'bob':
      f1 = '左右内扣高度一致';
      f2 = '左侧发尾统一向内';
      f3 = '右侧发尾统一向内';
      f4 = '后脑饱满圆弧、发尾不翘';
      break;
    case 'long':
      f1 = '头顶蓬松不贴头皮';
      f2 = '左侧发尾顺直不毛';
      f3 = '右侧脸周线条柔和';
      f4 = '后脑圆弧连续、发尾顺滑';
      break;
    case 'updo':
      f1 = '脸周碎发左右平衡';
      f2 = '左侧盘发居中、发夹隐藏';
      f3 = '右侧圆弧与左侧一致';
      f4 = '后脑圆弧饱满、发夹不外露';
      break;
    default:
      f1 = '头顶纹理高度与两侧对称';
      f2 = '左侧鬓角干净、耳上线条清晰';
      f3 = '右侧服帖、与左侧一致';
      f4 = '后区不塌、无白屑';
  }
  return CraftDiagramSpec(
    title: '四向 360° 检查',
    subtitle: '正面、左侧、右侧、后脑各拍一张对照',
    items: _items(
      '正面', f1,
      '左侧', f2,
      '右侧', f3,
      '后脑', f4,
    ),
  );
}

CraftDiagramSpec _pinSpec(String title) {
  if (title.contains('倒梳')) {
    return CraftDiagramSpec(
      title: '倒梳只发生在内层',
      subtitle: '取 2cm 内层发束倒梳 3 次，再梳平表层',
      items: _items(
        '取 2cm 内层发束', '从底座向上取 2cm 宽发束，只动内层',
        '倒梳 3 次', '细齿梳从发尾向发根轻倒梳 3 次制造蓬度',
        '表面梳平', '用宽齿梳把表层轻轻梳平，不露倒梳痕迹',
        '发夹固定', '发夹夹住内层发束根部，固定后脑圆弧',
      ),
    );
  }
  if (title.contains('盘')) {
    return CraftDiagramSpec(
      title: '两股绕底座，发夹夹根部',
      subtitle: '左右盘平、发尾藏到盘发下方',
      items: _items(
        '左股向左绕', '马尾一半向左绕底座，每半圈固定一次',
        '右股向右绕', '另一半向右绕底座，两股交接不重叠',
        '发夹夹发束根部', '每个发夹夹住发束根部，不只夹表面',
        '发尾藏到下方', '发尾向内折后藏到盘发下方，不外露',
      ),
    );
  }
  return CraftDiagramSpec(
    title: '后脑中部低马尾底座',
    subtitle: '发圈绕两圈，第二圈拉出稳定半环',
    items: _items(
      '底座中心', '在后脑中部集中，位置不歪、不贴头皮',
      '细发圈绕两圈', '第一圈固定，第二圈不拉死',
      '第二圈拉出半环', '拉出一半形成稳定环，承托发束重量',
      '头皮不拉紧', '绑好后头皮无拉扯痛感，发圈不勒紧',
    ),
  );
}
