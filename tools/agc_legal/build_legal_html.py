#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成型迹 - 发型适配与打卡的独立 HTML 协议页面（隐私政策 / 用户协议）。

内容与 App 内 lib/compliance/legal_content.dart 保持一致：
协议有实质修改时，请同步修改 legal_content.dart 与本文件，并更新 LEGAL_VERSION。

用法：
    python tools/agc_legal/build_legal_html.py [输出目录]
默认输出目录：deliverables/agc/legal
"""
from __future__ import annotations

import html
import io
import os
import sys
from datetime import date

APP_NAME = "型迹 - 发型适配与打卡"
APP_SHORT = "型迹"
APP_SLOGAN = "找到发型，留下轨迹"
APP_VERSION = "1.0.0"
# 运营者 / 开发者主体名称：必须与华为开发者中心「开发者名称」完全一致，
# 并与 App 内 lib/compliance/legal_content.dart 的 kAppOperator 保持同步。
OPERATOR = "黄豪"
CONTACT_EMAIL = "321686496@qq.com"
LEGAL_VERSION = "v1.1"
EFFECTIVE_DATE = "2026 年 12 月 24 日"
UPDATED_DATE = "2026 年 12 月 24 日"

# 每节：heading / paragraphs / bullets / table（首行为表头）
PRIVACY = {
    "id": "privacy",
    "file": "privacy-policy.html",
    "title": "型迹隐私政策",
    "eyebrow": "PRIVACY POLICY",
    "summary": (
        "型迹是一款完全离线运行的发型工具应用：无需注册登录，不收集账号、手机号等个人身份信息；"
        "你的偏好、收藏、浏览与打卡记录只保存在本机；拍照诊断在本机离线完成，照片不会上传。"
    ),
    "sections": [
        {
            "heading": "引言",
            "paragraphs": [
                f"欢迎使用「{APP_NAME}」（以下简称“型迹”或“本应用”）。本应用由{OPERATOR}（以下简称“我们”）开发与运营。我们深知个人信息对你的重要性，并会尽全力保护你的个人信息安全。",
                "本政策说明你在使用型迹的过程中，我们如何对待与你有关的信息，以及你享有的权利。请你在使用前仔细阅读并充分理解本政策，特别是加粗或单独提示的内容。",
                "在首次启动时，我们会请你主动勾选“我已阅读并同意《用户协议》与《隐私政策》”后，才会进入应用并使用相关功能；你未勾选或点击“不同意并退出”时，我们不会收集、处理你的任何信息，也不会调用相机、相册等系统能力。",
                "本政策适用于型迹 HarmonyOS 版本及后续发布的移动端版本。",
            ],
        },
        {
            "heading": "我们收集哪些信息",
            "paragraphs": [
                "型迹坚持“数据最小化、本地优先”的原则。在你不使用拍照诊断、拍照打卡或更换头像等功能的情况下，我们不会收集、也不会向任何服务器传输你的任何个人信息。具体而言：",
            ],
            "bullets": [
                "账号信息：本应用不提供账号体系，不要求注册或登录，不收集你的手机号、邮箱、姓名、身份证号、位置、通讯录、短信、通话记录、设备识别码（如 IMEI、OAID）等信息。",
                "偏好与档案：性别表达、脸型、头型、发质、当前长度、常见场合、昵称与个性签名，仅保存在你的设备本地。",
                "使用记录：收藏、最近浏览、打卡记录（含打卡照片、备注、理发店与理发师信息）仅保存在你的设备本地。",
                "照片与图像：仅在你主动使用拍照诊断、打卡拍照、更换头像或从相册选择图片时，读取你当次拍摄或选择的那一张图片，处理过程全部在本机完成，不上传、不备份、不用于训练任何模型。",
                "崩溃与统计：本应用不集成第三方统计、广告、推送或崩溃上报 SDK，不会在后台采集设备信息或使用行为。",
            ],
        },
        {
            "heading": "设备权限与系统能力的调用说明",
            "paragraphs": [
                "型迹仅在你主动触发对应功能时，才通过系统提供的相机、图库选择器访问你当次拍摄或选择的图片，不会在后台调用相机或读取相册。你可以在系统设置中随时关闭相关授权，关闭后仅影响对应功能，不影响其他功能的正常使用。",
            ],
            "table": [
                ["权限 / 能力", "使用场景", "处理方式", "是否必须"],
                ["相机", "拍照诊断脸型、头型、发质；打卡拍照；更换头像", "照片仅在本机处理或保存到本机应用目录，不上传", "可选，可拒绝"],
                ["相册 / 图片", "从相册选择打卡照片、头像，或用于拍照诊断", "仅读取你主动选择的那一张图片，不上传", "可选，可拒绝"],
                ["网络访问", "应用基础运行环境", "当前版本不向我们的服务器传输你的照片、偏好、收藏或打卡数据", "基础运行"],
            ],
        },
        {
            "heading": "拍照诊断的特别说明",
            "paragraphs": [
                "拍照诊断（正脸、侧面、后脑三张照片）用于在本机离线估算你的脸型、头型与发质，帮助你筛选更适合的发型。",
                "分析过程在你的设备本地通过图像算法完成，不需要联网，也不会将照片上传至任何服务器。分析完成后，原始照片不会被本应用留存或建立档案；只有识别出的脸型、头型、发质结果会写入你的本地适配档案。",
                "拍照诊断结果由算法根据照片中的轮廓、比例与纹理估算得出，仅供参考，不构成医疗、健康或专业美发诊断意见。",
            ],
        },
        {
            "heading": "信息的存储与删除",
            "paragraphs": [
                "存储位置：你的偏好、收藏、浏览记录、打卡记录、打卡照片、头像与协议同意状态均保存在你的设备本地应用沙箱目录中。",
                "存储期限：在你使用本应用期间持续保存，直至你在应用内删除、清空本地数据或卸载本应用。",
                "删除方式：你可以在「我的 - 清空本地数据」一键清除收藏、浏览记录与打卡记录（含打卡照片）；可以删除单条打卡、移除头像；也可以卸载本应用或在系统设置中清除应用数据。卸载后，本地数据随应用一并删除，且无法恢复。",
                "由于本应用不设服务器账号，我们不留存你的任何个人信息副本，因此也不存在需要向你返还或迁移的云端数据。",
            ],
        },
        {
            "heading": "我们不会共享、转让或公开披露你的信息",
            "bullets": [
                "我们不会向任何第三方出售、出租、共享、转让或公开披露你的个人信息。",
                "本应用不接入第三方广告、统计、推送、支付或登录 SDK，不存在第三方 SDK 收集个人信息的情形。",
                "若未来因业务发展需要接入相关服务，我们会在接入前更新本政策，并再次征得你的明示同意。",
            ],
        },
        {
            "heading": "你的权利",
            "bullets": [
                "查询与更正：你可以在「我的 - 编辑档案」中查看并修改昵称、头像、签名与适配档案。",
                "删除：你可以删除单条打卡记录、移除头像，或通过「清空本地数据」一次性清除全部使用记录。",
                "撤回同意：你可以卸载本应用或在系统设置中清除应用数据以撤回同意；撤回不影响此前基于你的同意已进行的处理。",
                "复制与导出：打卡照片保存在本机应用目录中，你可以在应用内查看；当前版本暂不提供批量导出功能。",
                "投诉与建议：你可以通过本政策末尾的邮箱联系我们，我们会在 15 个工作日内回复。",
            ],
        },
        {
            "heading": "未成年人保护",
            "paragraphs": [
                "我们非常重视对未成年人个人信息的保护。若你是未满 14 周岁的未成年人，请在监护人的陪同下阅读本政策，并在取得监护人同意后使用本应用。",
                "由于本应用不收集个人身份信息，我们不会主动收集未成年人的个人信息。如监护人发现未成年人未经同意使用本应用，可通过邮箱联系我们协助处理。",
            ],
        },
        {
            "heading": "信息安全",
            "paragraphs": [
                "你的数据保存在设备本地的应用沙箱目录中，受操作系统沙箱机制保护。我们不会将数据上传至网络，从而降低了数据在传输与服务器端泄露的风险。",
                "请你妥善保管自己的设备与锁屏密码。设备丢失或被他人使用时，他人可能查看到你保存在本机的打卡照片与档案，建议你及时删除敏感内容或清除应用数据。",
            ],
        },
        {
            "heading": "本政策的更新",
            "paragraphs": [
                "当本应用的功能、权限使用方式或相关法律法规发生变化时，我们可能更新本政策。更新后的政策会在本应用内公布，并在涉及实质变化时通过首次启动弹窗重新征得你的同意。",
                f"本政策当前版本为 {LEGAL_VERSION}，更新与生效日期为 {UPDATED_DATE}。",
            ],
        },
        {
            "heading": "联系我们",
            "paragraphs": [
                "如果你对本政策或个人信息保护有任何疑问、意见或投诉，可以通过以下邮箱联系我们：",
                CONTACT_EMAIL,
                "我们会在收到邮件后的 15 个工作日内予以回复。",
            ],
        },
    ],
}

TERMS = {
    "id": "terms",
    "file": "user-agreement.html",
    "title": "型迹用户协议",
    "eyebrow": "TERMS OF SERVICE",
    "summary": (
        f"本协议是你与{OPERATOR}之间关于使用「{APP_NAME}」所订立的协议。"
        "请你在首次启动时仔细阅读并同意本协议与《型迹隐私政策》；如你不同意，请停止使用并退出本应用。"
    ),
    "sections": [
        {
            "heading": "协议的范围与接受",
            "paragraphs": [
                f"本协议是你与{OPERATOR}（以下简称“我们”）之间就下载、安装、使用「{APP_NAME}」（以下简称“本应用”）所订立的协议。",
                "你在首次启动本应用时，需要先阅读本协议与《型迹隐私政策》，并主动勾选“我已阅读并同意《用户协议》与《隐私政策》”后，点击“同意并继续”，方可使用本应用。勾选并点击“同意并继续”即视为你已充分阅读、理解并接受本协议的全部内容。如你不同意本协议的任何内容，请点击“不同意并退出”，停止使用本应用。",
                "若你为未成年人，请在监护人的陪同下阅读本协议，并在取得监护人同意后使用本应用。",
            ],
        },
        {
            "heading": "服务内容",
            "paragraphs": [
                "型迹是一款本地离线运行的发型工具应用，帮助你“先看脸型头型，再选发型，照着做出来，并记录每一次真实效果”。主要功能包括：",
            ],
            "bullets": [
                "发型库浏览与筛选：内置 108 款男生、女生与中性发型，可按性别、发长、风格、脸型、头型、发质、烫染与场景筛选和搜索。",
                "拍照诊断：按引导拍摄正脸、侧面、后脑照片，在本机离线识别脸型、头型与发质，并生成你的适配档案。",
                "适配推荐：结合脸型、头型、发质、长度与场合，为发型计算 55–99 分的适配分并排序推荐。",
                "制作流程与教程：分步骤说明、所需工具、耗时、注意事项与打理建议，帮助你自己动手或理解发型做法。",
                "给理发师看：以大字模式展示发型图、风格标签与关键要求，并提供可直接复制的理发沟通话术。",
                "打卡档案：记录每次剪完或打理后的实际效果照片、时间、理发店、理发师与备注，支持标记“常剪发型”。",
                "收藏与最近浏览：统一管理你喜欢的发型与浏览轨迹。",
            ],
        },
        {
            "heading": "使用规则",
            "paragraphs": ["你在使用本应用时，应遵守中华人民共和国法律法规及公序良俗，并遵守以下规则："],
            "bullets": [
                "仅将本应用用于个人非商业目的的发型参考、学习与记录。",
                "不得对本应用进行反向工程、反编译、破解、修改，或制作衍生版本，法律法规另有规定的除外。",
                "不得批量复制、抓取、转载、传播本应用内置的发型库数据、教程文案、示意图与界面设计用于商业用途。",
                "不得利用本应用上传、存储或传播违法违规、侵权或令人不适的内容（包括打卡照片与备注）。",
                "不得以任何方式干扰本应用的正常运行，或绕过、破坏与本应用相关的安全机制。",
            ],
        },
        {
            "heading": "发型识别结果与造型建议的说明",
            "paragraphs": [
                "拍照诊断得出的脸型、头型、发质结果，以及适配分、发型推荐、制作步骤与打理建议，均由算法与内置内容提供，仅供你个人参考，不构成医疗、健康、皮肤或专业美发诊断意见。",
                "每个人的发质、发量、头骨形状、脸型比例与理发师手法存在差异，同一款发型在不同人身上的实际效果可能不同。烫发、染发、漂发等操作存在过敏、受损等风险，请在操作前评估自身情况，必要时咨询专业理发师或皮肤科医生。",
                "你依据本应用内容自行造型、烫染或与理发师沟通所产生的效果与风险，由你自行判断和承担。",
            ],
        },
        {
            "heading": "知识产权",
            "paragraphs": [
                "本应用的界面设计、图标、LOGO、品牌名称、发型库数据、教程文案、示意图、适配算法与软件代码等知识产权均归我们或相关权利人所有，受法律保护。",
                "在未取得我们书面许可的情况下，你不得将上述内容用于任何商业用途。你仅可在个人学习、参考的范围内使用，并应保留相应的权利标识。",
                "你在本机创建的打卡照片、备注等内容归你所有。",
            ],
        },
        {
            "heading": "你的内容",
            "paragraphs": [
                "你在打卡、头像等功能中拍摄或选择的照片，以及填写的备注、理发店、理发师信息，仅保存在你的设备本地，由你自行管理和删除。我们不会查看、上传或使用这些内容。",
                "请你对自己保存的内容负责，避免在打卡照片或备注中写入他人隐私或敏感信息。",
            ],
        },
        {
            "heading": "隐私保护",
            "paragraphs": [
                "我们重视你的隐私保护。本应用不要求注册登录，不收集账号、手机号等个人身份信息，照片仅在本机离线处理，具体规则详见《型迹隐私政策》。",
                "《型迹隐私政策》是本协议不可分割的组成部分，与本协议具有同等效力。",
            ],
        },
        {
            "heading": "服务的变更、中断与终止",
            "bullets": [
                "本应用的核心功能可完全离线运行。我们可能根据业务需要不定期发布新版本，对功能进行优化、调整或下线，并通过应用内说明或更新日志告知你。",
                "因设备故障、操作系统升级、不可抗力或其他非我们可控的原因，可能导致本应用部分或全部功能暂时无法使用，我们将尽力减少对你造成的影响。",
                "你可以随时停止使用本应用并卸载。卸载后，保存在本机的偏好、收藏、浏览记录、打卡记录与打卡照片将一并删除且无法恢复，请你提前做好备份。",
            ],
        },
        {
            "heading": "免责声明与责任限制",
            "bullets": [
                "本应用按“现状”提供。我们会尽力保证内容的准确性与功能的稳定性，但不对内容的完整性、及时性或适用性作出明示或默示的保证。",
                "因你自行删除数据、清空本地数据、卸载应用、更换或丢失设备、系统故障等原因造成的数据丢失，我们无法恢复，亦不承担责任。",
                "在法律允许的最大范围内，我们对因使用或无法使用本应用而产生的间接损失、附带损失不承担责任。",
            ],
        },
        {
            "heading": "协议的更新",
            "paragraphs": [
                "我们可能根据法律法规变化或功能调整更新本协议。更新后的协议会在本应用内公布；涉及实质性变化的，我们会在你下次启动应用时重新提示并征得你的同意。若你不同意更新后的协议，可以停止使用并卸载本应用。",
                f"本协议当前版本为 {LEGAL_VERSION}，更新与生效日期为 {UPDATED_DATE}。",
            ],
        },
        {
            "heading": "法律适用与争议解决",
            "paragraphs": [
                "本协议的成立、生效、履行、解释及争议解决均适用中华人民共和国法律（为本协议之目的，不含中国香港特别行政区、中国澳门特别行政区及中国台湾地区法律）。",
                "因本协议或使用本应用发生的争议，双方应首先友好协商解决；协商不成的，任何一方均可向开发者住所地有管辖权的人民法院提起诉讼。",
            ],
        },
        {
            "heading": "联系我们",
            "paragraphs": [
                "如果你对本协议有任何疑问、意见或建议，可以通过以下邮箱联系我们：",
                CONTACT_EMAIL,
                "我们会在收到邮件后的 15 个工作日内予以回复。",
            ],
        },
    ],
}

DOCS = [PRIVACY, TERMS]

# 品牌 LOGO 图形（方向 C Monogram S）：与 App 内 widgets/brand.dart 同一路径。
LOGO_SVG = """<svg class="mark" viewBox="0 0 96 96" width="44" height="44" role="img" aria-label="型迹 Logo">
  <rect width="96" height="96" rx="24" fill="#101418"/>
  <path d="M66.5 30.5C63 24.5 55.5 21.5 47.5 22.5C38 23.7 31.5 29.5 32 37C32.5 44.5 39.5 47.5 48 49.5C56.5 51.5 64 54.5 64.5 62C65 69.5 57.5 74.5 48 74.5C39.5 74.5 32.5 70.5 30 64"
        fill="none" stroke="#F4F1EB" stroke-width="9" stroke-linecap="round"/>
  <circle cx="30" cy="64" r="6.5" fill="#1F7A5C"/>
</svg>"""

CSS = r"""
:root{
  --ink:#101418; --fog:#F4F1EB; --green:#1F7A5C; --soft:#D7EAE1;
  --stone:#58625F; --line:#E4DFD4; --card:#FFFFFF; --surface:#FCFBF8;
  --radius:20px; --maxw:1080px;
}
*{box-sizing:border-box}
html{-webkit-text-size-adjust:100%;scroll-behavior:smooth}
body{
  margin:0;background:var(--fog);color:var(--ink);
  font-family:"HarmonyOS Sans SC","HarmonyOS Sans","PingFang SC","Microsoft YaHei","Noto Sans SC",system-ui,-apple-system,"Segoe UI",sans-serif;
  font-size:15px;line-height:1.8;-webkit-font-smoothing:antialiased;
}
a{color:var(--green);text-decoration:none}
a:hover{text-decoration:underline}
.wrap{max-width:var(--maxw);margin:0 auto;padding:0 20px}
.topbar{position:sticky;top:0;z-index:20;background:rgba(244,241,235,.88);backdrop-filter:saturate(1.4) blur(14px);border-bottom:1px solid var(--line)}
.topbar .wrap{display:flex;align-items:center;gap:12px;height:64px}
.brand{display:flex;align-items:center;gap:11px;color:var(--ink);font-weight:800;letter-spacing:.02em}
.brand:hover{text-decoration:none}
.brand small{display:block;font-size:10.5px;font-weight:700;letter-spacing:.22em;color:var(--stone)}
.topnav{margin-left:auto;display:flex;gap:6px}
.topnav a{padding:8px 12px;border-radius:999px;font-size:13px;font-weight:700;color:var(--stone)}
.topnav a.active,.topnav a:hover{background:var(--soft);color:var(--green);text-decoration:none}
.hero{padding:44px 0 8px}
.eyebrow{font-size:11px;font-weight:900;letter-spacing:.2em;color:var(--green);text-transform:uppercase}
h1{font-size:clamp(30px,5vw,44px);line-height:1.15;letter-spacing:-.02em;margin:10px 0 14px;font-weight:900}
.meta{display:flex;flex-wrap:wrap;gap:8px;margin:0 0 20px;padding:0;list-style:none}
.meta li{font-size:12px;font-weight:700;color:var(--stone);background:var(--card);border:1px solid var(--line);border-radius:999px;padding:5px 12px}
.summary{background:linear-gradient(135deg,#1F7A5C 0%,#2C8A6C 55%,#1A6550 100%);color:#fff;border-radius:var(--radius);padding:22px 24px;font-size:15.5px;line-height:1.8;box-shadow:0 14px 30px rgba(16,20,24,.10)}
.summary strong{font-weight:800}
.layout{display:grid;grid-template-columns:250px minmax(0,1fr);gap:28px;align-items:start;padding:28px 0 56px}
.toc{position:sticky;top:84px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:16px 14px;box-shadow:0 8px 22px rgba(16,20,24,.05)}
.toc h2{font-size:12px;letter-spacing:.16em;color:var(--green);margin:2px 8px 10px;font-weight:900}
.toc ol{list-style:none;margin:0;padding:0;counter-reset:toc}
.toc li{counter-increment:toc}
.toc a{display:flex;gap:8px;align-items:baseline;padding:6px 8px;border-radius:10px;font-size:13px;line-height:1.45;color:var(--ink);font-weight:600}
.toc a::before{content:counter(toc,decimal-leading-zero);font-size:10.5px;font-weight:900;color:var(--green);font-variant-numeric:tabular-nums;min-width:18px}
.toc a:hover{background:var(--surface);text-decoration:none;color:var(--green)}
.doc{display:flex;flex-direction:column;gap:14px;min-width:0}
.card{background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:24px 26px 20px;box-shadow:0 8px 22px rgba(16,20,24,.045);scroll-margin-top:84px}
.card h2{display:flex;align-items:center;gap:10px;font-size:18px;line-height:1.4;margin:0 0 12px;letter-spacing:-.01em;font-weight:900}
.num{display:inline-flex;align-items:center;justify-content:center;min-width:28px;height:28px;border-radius:9px;background:rgba(31,122,92,.10);color:var(--green);font-size:11.5px;font-weight:900;font-variant-numeric:tabular-nums}
.card p{margin:0 0 10px;color:var(--stone);font-size:14.5px;line-height:1.85}
.card p:last-child{margin-bottom:0}
.card ul{margin:2px 0 4px;padding:0;list-style:none}
.card li{position:relative;padding-left:18px;margin:0 0 9px;color:var(--stone);font-size:14.5px;line-height:1.8}
.card li::before{content:"";position:absolute;left:2px;top:10px;width:5px;height:5px;border-radius:50%;background:var(--green)}
.card li:last-child{margin-bottom:0}
.table-wrap{margin-top:8px;border:1px solid var(--line);border-radius:14px;overflow:hidden;background:var(--surface)}
table{width:100%;border-collapse:collapse;font-size:13.5px;line-height:1.65}
th{background:rgba(31,122,92,.07);color:var(--green);font-weight:900;text-align:left;padding:11px 14px;font-size:12.5px;letter-spacing:.02em}
td{padding:12px 14px;border-top:1px solid var(--line);color:var(--stone);vertical-align:top}
td:first-child{color:var(--ink);font-weight:800;white-space:nowrap}
.table-note{display:none}
.contact{margin-top:6px;background:var(--surface);border:1px solid rgba(31,122,92,.22);border-radius:var(--radius);padding:20px 22px;display:flex;flex-wrap:wrap;align-items:center;gap:14px}
.contact .txt{flex:1 1 240px;min-width:0}
.contact h3{margin:0 0 4px;font-size:15px;font-weight:900}
.contact a.mail{font-size:18px;font-weight:900;color:var(--green);word-break:break-all}
.contact .hint{margin:4px 0 0;font-size:12px;color:var(--stone)}
.btn{appearance:none;border:0;cursor:pointer;background:var(--green);color:#fff;font-weight:800;font-size:13.5px;padding:11px 18px;border-radius:999px;font-family:inherit;transition:transform .12s ease,background .12s ease}
.btn:hover{background:#1A6650}
.btn:active{transform:scale(.97)}
.btn.ghost{background:transparent;color:var(--green);border:1px solid rgba(31,122,92,.3)}
.btn.ghost:hover{background:rgba(31,122,92,.08)}
.cross{display:flex;flex-wrap:wrap;gap:10px;margin-top:2px}
.cross a{display:inline-flex;align-items:center;gap:6px;padding:10px 16px;border-radius:999px;background:var(--card);border:1px solid var(--line);font-size:13px;font-weight:800;color:var(--ink)}
.cross a:hover{border-color:rgba(31,122,92,.4);color:var(--green);text-decoration:none}
footer{border-top:1px solid var(--line);padding:26px 0 40px;color:var(--stone);font-size:12.5px}
footer .wrap{display:flex;flex-wrap:wrap;gap:10px 20px;align-items:center;justify-content:space-between}
footer .slogan{font-weight:800;color:var(--ink);letter-spacing:.08em}
.toast{position:fixed;left:50%;bottom:28px;transform:translate(-50%,16px);background:var(--ink);color:#fff;font-size:13px;font-weight:700;padding:10px 18px;border-radius:999px;opacity:0;pointer-events:none;transition:all .2s ease;z-index:50}
.toast.show{opacity:1;transform:translate(-50%,0)}
@media (max-width:900px){
  .layout{grid-template-columns:1fr;gap:14px;padding-top:18px}
  .toc{position:static;padding:12px}
  .toc ol{display:flex;flex-wrap:wrap;gap:4px}
  .toc li{flex:0 0 auto}
  .toc a{background:var(--surface);border:1px solid var(--line);border-radius:999px;padding:5px 11px;font-size:12px}
  .toc a::before{display:none}
}
@media (max-width:560px){
  body{font-size:14px}
  .wrap{padding:0 16px}
  .topnav{display:none}
  .hero{padding:28px 0 4px}
  .summary{padding:18px 18px;font-size:14.5px}
  .card{padding:18px 16px 16px;border-radius:18px}
  .card h2{font-size:16.5px}
  table,thead,tbody,tr,td,th{display:block}
  thead{display:none}
  tr{border-top:1px solid var(--line);padding:4px 0}
  tr:first-child{border-top:0}
  td{border:0;padding:6px 14px}
  td:first-child{padding-top:12px;color:var(--green);font-size:12.5px;letter-spacing:.02em}
  td:nth-child(3)::before{content:"处理方式：";color:var(--ink);font-weight:800}
  td:nth-child(4)::before{content:"是否必须：";color:var(--ink);font-weight:800}
  td:nth-child(4){padding-bottom:12px}
}
@media print{
  .topbar,.toc,.btn,.toast,.cross{display:none!important}
  body{background:#fff}
  .layout{display:block}
  .card{box-shadow:none;break-inside:avoid}
  .summary{box-shadow:none;-webkit-print-color-adjust:exact;print-color-adjust:exact}
}
"""

JS = r"""
(function(){
  var btn=document.getElementById('copyMail');
  var toast=document.getElementById('toast');
  if(!btn)return;
  function show(msg){if(!toast)return;toast.textContent=msg;toast.classList.add('show');setTimeout(function(){toast.classList.remove('show');},1800);}
  btn.addEventListener('click',function(){
    var mail=btn.getAttribute('data-mail');
    if(navigator.clipboard&&navigator.clipboard.writeText){
      navigator.clipboard.writeText(mail).then(function(){show('邮箱已复制：'+mail);},function(){fallback(mail);});
    }else{fallback(mail);}
  });
  function fallback(mail){
    var ta=document.createElement('textarea');ta.value=mail;ta.style.position='fixed';ta.style.opacity='0';document.body.appendChild(ta);ta.select();
    try{document.execCommand('copy');show('邮箱已复制：'+mail);}catch(e){show('请手动复制：'+mail);}
    document.body.removeChild(ta);
  }
})();
"""


def esc(text: str) -> str:
    return html.escape(text, quote=True)


def render_section(index: int, section: dict) -> str:
    parts = [f'<section class="card" id="s{index}">']
    parts.append(
        f'<h2><span class="num">{index:02d}</span><span>{esc(section["heading"])}</span></h2>'
    )
    for para in section.get("paragraphs", []):
        if para == CONTACT_EMAIL:
            parts.append(
                f'<p><a class="mail" href="mailto:{esc(CONTACT_EMAIL)}">{esc(CONTACT_EMAIL)}</a></p>'
            )
        else:
            parts.append(f"<p>{esc(para)}</p>")
    bullets = section.get("bullets", [])
    if bullets:
        parts.append("<ul>" + "".join(f"<li>{esc(b)}</li>" for b in bullets) + "</ul>")
    table = section.get("table")
    if table:
        head, *rows = table
        th = "".join(f"<th>{esc(h)}</th>" for h in head)
        body = "".join(
            "<tr>" + "".join(f"<td>{esc(cell)}</td>" for cell in row) + "</tr>"
            for row in rows
        )
        parts.append(
            f'<div class="table-wrap"><table><thead><tr>{th}</tr></thead><tbody>{body}</tbody></table></div>'
        )
    parts.append("</section>")
    return "\n".join(parts)


def render_doc(doc: dict) -> str:
    other = TERMS if doc["id"] == PRIVACY["id"] else PRIVACY
    toc = "".join(
        f'<li><a href="#s{i}">{esc(s["heading"])}</a></li>'
        for i, s in enumerate(doc["sections"], start=1)
    )
    sections = "\n".join(
        render_section(i, s) for i, s in enumerate(doc["sections"], start=1)
    )
    nav_privacy = ' class="active"' if doc["id"] == "privacy" else ""
    nav_terms = ' class="active"' if doc["id"] == "terms" else ""
    title = f'{doc["title"]} · {APP_NAME}'
    desc = doc["summary"]
    other_label = "查看《用户协议》" if other["id"] == "terms" else "查看《隐私政策》"
    return f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#F4F1EB">
<meta name="description" content="{esc(desc)}">
<title>{esc(title)}</title>
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 96 96'%3E%3Crect width='96' height='96' rx='24' fill='%23101418'/%3E%3Cpath d='M66.5 30.5C63 24.5 55.5 21.5 47.5 22.5C38 23.7 31.5 29.5 32 37C32.5 44.5 39.5 47.5 48 49.5C56.5 51.5 64 54.5 64.5 62C65 69.5 57.5 74.5 48 74.5C39.5 74.5 32.5 70.5 30 64' fill='none' stroke='%23F4F1EB' stroke-width='9' stroke-linecap='round'/%3E%3Ccircle cx='30' cy='64' r='6.5' fill='%231F7A5C'/%3E%3C/svg%3E">
<style>{CSS}</style>
</head>
<body>
<header class="topbar">
  <div class="wrap">
    <a class="brand" href="index.html" aria-label="{esc(APP_NAME)} 协议中心">
      {LOGO_SVG}
      <span>{esc(APP_SHORT)}<small>STYLETRACE</small></span>
    </a>
    <nav class="topnav" aria-label="协议导航">
      <a href="privacy-policy.html"{nav_privacy}>隐私政策</a>
      <a href="user-agreement.html"{nav_terms}>用户协议</a>
    </nav>
  </div>
</header>

<main class="wrap">
  <div class="hero">
    <div class="eyebrow">{esc(doc["eyebrow"])}</div>
    <h1>{esc(doc["title"])}</h1>
    <ul class="meta">
      <li>版本 {esc(LEGAL_VERSION)}</li>
      <li>更新日期 {esc(UPDATED_DATE)}</li>
      <li>生效日期 {esc(EFFECTIVE_DATE)}</li>
      <li>适用应用 {esc(APP_NAME)} {esc(APP_VERSION)}</li>
    </ul>
    <div class="summary">{esc(doc["summary"])}</div>
  </div>

  <div class="layout">
    <aside class="toc" aria-label="目录">
      <h2>目录 CONTENTS</h2>
      <ol>{toc}</ol>
    </aside>
    <article class="doc">
{sections}
      <div class="contact">
        <div class="txt">
          <h3>对这份{doc["title"][2:]}有疑问？</h3>
          <a class="mail" href="mailto:{esc(CONTACT_EMAIL)}">{esc(CONTACT_EMAIL)}</a>
          <p class="hint">我们会在收到邮件后的 15 个工作日内回复。也可复制邮箱后通过任意邮件客户端发送。</p>
        </div>
        <button class="btn" id="copyMail" type="button" data-mail="{esc(CONTACT_EMAIL)}">复制邮箱</button>
      </div>
      <div class="cross">
        <a href="{esc(other["file"])}">{other_label} →</a>
        <a href="index.html">返回协议中心</a>
      </div>
    </article>
  </div>
</main>

<footer>
  <div class="wrap">
    <span class="slogan">{esc(APP_SLOGAN)}</span>
    <span>© {date.today().year} {esc(APP_NAME)} · {esc(OPERATOR)} · {esc(LEGAL_VERSION)}</span>
  </div>
</footer>
<div class="toast" id="toast" role="status" aria-live="polite"></div>
<script>{JS}</script>
</body>
</html>
"""


INDEX = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#F4F1EB">
<meta name="description" content="{esc(APP_NAME)} 协议中心：隐私政策与用户协议。">
<title>协议中心 · {esc(APP_NAME)}</title>
<style>{CSS}
.entries{{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px;margin:28px 0 56px}}
.entry{{display:block;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:24px;color:var(--ink);box-shadow:0 8px 22px rgba(16,20,24,.045);transition:transform .15s ease,border-color .15s ease}}
.entry:hover{{text-decoration:none;transform:translateY(-2px);border-color:rgba(31,122,92,.35)}}
.entry .eyebrow{{margin-bottom:8px}}
.entry h2{{margin:0 0 8px;font-size:22px;font-weight:900;letter-spacing:-.02em}}
.entry p{{margin:0 0 16px;color:var(--stone);font-size:14px;line-height:1.8}}
.entry .go{{color:var(--green);font-weight:800;font-size:13.5px}}
</style>
</head>
<body>
<header class="topbar">
  <div class="wrap">
    <a class="brand" href="index.html" aria-label="{esc(APP_NAME)} 协议中心">
      {LOGO_SVG}
      <span>{esc(APP_SHORT)}<small>STYLETRACE</small></span>
    </a>
    <nav class="topnav" aria-label="协议导航">
      <a href="privacy-policy.html">隐私政策</a>
      <a href="user-agreement.html">用户协议</a>
    </nav>
  </div>
</header>
<main class="wrap">
  <div class="hero">
    <div class="eyebrow">LEGAL CENTER</div>
    <h1>协议中心</h1>
    <ul class="meta">
      <li>版本 {esc(LEGAL_VERSION)}</li>
      <li>更新日期 {esc(UPDATED_DATE)}</li>
      <li>适用应用 {esc(APP_NAME)} {esc(APP_VERSION)}</li>
    </ul>
    <div class="summary">型迹是一款完全离线运行的发型工具应用：无需注册登录，不收集个人身份信息，偏好、收藏与打卡只保存在本机，拍照诊断在本机离线完成。你可以在这里查看我们如何对待你的信息，以及使用型迹的服务约定。</div>
  </div>
  <div class="entries">
    <a class="entry" href="privacy-policy.html">
      <div class="eyebrow">PRIVACY POLICY</div>
      <h2>型迹隐私政策</h2>
      <p>说明我们不收集哪些信息、相机与相册的使用方式、拍照诊断为何不上传照片，以及你如何查询、删除与撤回同意。</p>
      <span class="go">查看全文 →</span>
    </a>
    <a class="entry" href="user-agreement.html">
      <div class="eyebrow">TERMS OF SERVICE</div>
      <h2>型迹用户协议</h2>
      <p>说明型迹提供的服务内容、使用规则、发型建议的参考性质、知识产权归属与责任限制。</p>
      <span class="go">查看全文 →</span>
    </a>
  </div>
</main>
<footer>
  <div class="wrap">
    <span class="slogan">{esc(APP_SLOGAN)}</span>
    <span>© {date.today().year} {esc(APP_NAME)} · 联系邮箱 <a href="mailto:{esc(CONTACT_EMAIL)}">{esc(CONTACT_EMAIL)}</a></span>
  </div>
</footer>
</body>
</html>
"""


def main() -> None:
    root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    out_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "deliverables", "agc", "legal")
    os.makedirs(out_dir, exist_ok=True)
    for doc in DOCS:
        path = os.path.join(out_dir, doc["file"])
        with io.open(path, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(render_doc(doc))
        print("written", path)
    index_path = os.path.join(out_dir, "index.html")
    with io.open(index_path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(INDEX)
    print("written", index_path)


if __name__ == "__main__":
    main()
