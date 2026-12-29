#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""合成 AGC 应用介绍截图（1080x1920）。

素材来源：
  deliverables/agc/raw/*.jpeg   —— HarmonyOS 模拟器中的真实页面截图（1280x2832）
  deliverables/agc/ai_bg/*.png  —— AI 生成的 9:16 画布背景（无文字、无界面）

标题文案与手机框由本脚本在本地精确绘制，保证中文无错字、尺寸严格合规。
"""

import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RAW = os.path.join(ROOT, "deliverables", "agc", "raw")
AI_BG = os.path.join(ROOT, "deliverables", "agc", "ai_bg")
OUT = os.path.join(ROOT, "deliverables", "agc", "screenshots")
PREVIEW = os.path.join(os.path.dirname(os.path.abspath(__file__)), "_preview")

FONT_BOLD = "C:/Windows/Fonts/Noto Sans SC Bold (TrueType).otf"
FONT_MED = "C:/Windows/Fonts/Noto Sans SC Medium (TrueType).otf"
FONT_REG = "C:/Windows/Fonts/Noto Sans SC (TrueType).otf"

W, H = 1080, 1920

INK = (16, 20, 24)
FOG = (244, 241, 235)
GREEN = (31, 122, 92)
SOFT = (215, 234, 225)
GRAY = (138, 143, 148)
GOLD = (227, 183, 120)

MARGIN = 84
BRAND_TOP = 84
BRAND_MARK = 56
EYEBROW_Y = 180
HEAD_Y = 222
HEAD_SIZE = 88
HEAD_LINE_H = 108
SUB_Y = 448
SUB_SIZE = 32
PHONE_W = 640
PHONE_TOP = 512
PHONE_RADIUS = 58
CROP_TOP = 118
CROP_BOTTOM = 2796

SPECS = [
    {
        "out": "01_home.png",
        "raw": "home_top.jpeg",
        "bg": "bg_01_hero.png",
        "index": "01 / 06",
        "eyebrow": "发型适配与造型档案",
        "headline": ["找到发型", "留下轨迹"],
        "sub": "108 款发型 · 10 套工艺 · 本地离线识别",
        "dark": False,
    },
    {
        "out": "02_diagnosis.png",
        "raw": "fit_guide.jpeg",
        "bg": "bg_02_diagnosis.png",
        "index": "02 / 06",
        "eyebrow": "本地拍照诊断 · FIT CHECK",
        "headline": ["拍 3 张照片", "认出脸型头型"],
        "sub": "正脸 · 侧面 · 后脑，本机离线识别，照片不上传",
        "dark": False,
    },
    {
        "out": "03_library.png",
        "raw": "library.jpeg",
        "bg": "bg_03_library.png",
        "index": "03 / 06",
        "eyebrow": "离线发型库 · LIBRARY",
        "headline": ["108 款发型", "挑出适合你的"],
        "sub": "按脸型、头型、发质与场景筛选，每款都标了适配分",
        "dark": False,
    },
    {
        "out": "06_craft_alt.png",
        "raw": "craft_top.jpeg",
        "bg": "bg_04_craft.png",
        "index": "06 / 06",
        "eyebrow": "沉浸式制作流程 · STEP BY STEP",
        "headline": ["每一步做法", "都有图例和标准"],
        "sub": "从判断发质到定型，分步图例拆解，每步都有通过标准",
        "dark": True,
    },
    {
        "out": "04_barber.png",
        "raw": "barber.jpeg",
        "bg": "bg_05_barber.png",
        "index": "04 / 06",
        "eyebrow": "理发话术 · BARBER MODE",
        "headline": ["不用多解释", "给理发师看"],
        "sub": "大字模式列出关键要求，到店直接给理发师看",
        "dark": False,
    },
    {
        "out": "05_privacy.png",
        "raw": "consent.jpeg",
        "bg": "bg_06_privacy.png",
        "index": "05 / 06",
        "eyebrow": "隐私优先 · PRIVACY FIRST",
        "headline": ["不注册账号", "数据留在本机"],
        "sub": "不收集手机号，照片只在本机离线分析，无广告与追踪 SDK",
        "dark": False,
    },
]


SPECS.sort(key=lambda x: x["out"])


def font(path, size):
    return ImageFont.truetype(path, size)


def cover_resize(img, w, h):
    sw, sh = img.size
    scale = max(w / sw, h / sh)
    nw, nh = int(round(sw * scale)), int(round(sh * scale))
    img = img.resize((nw, nh), Image.LANCZOS)
    left = (nw - w) // 2
    top = (nh - h) // 2
    return img.crop((left, top, left + w, top + h))


def gradient_alpha(points, w, h):
    """points: [(y, alpha 0..1), ...] 线性插值生成竖向 alpha 蒙版。"""
    col = Image.new("L", (1, h))
    px = col.load()
    for y in range(h):
        a = points[-1][1]
        for i in range(len(points) - 1):
            y0, a0 = points[i]
            y1, a1 = points[i + 1]
            if y0 <= y <= y1:
                t = 0 if y1 == y0 else (y - y0) / (y1 - y0)
                a = a0 + (a1 - a0) * t
                break
        px[0, y] = int(round(a * 255))
    return col.resize((w, h), Image.BILINEAR)


def apply_wash(canvas, color, points):
    mask = gradient_alpha(points, canvas.width, canvas.height)
    layer = Image.new("RGBA", canvas.size, color + (0,))
    layer.putalpha(mask)
    return Image.alpha_composite(canvas, layer)


def draw_tracked(draw, xy, text, fnt, fill, tracking=3):
    x, y = xy
    for ch in text:
        draw.text((x, y), ch, font=fnt, fill=fill)
        x += draw.textlength(ch, font=fnt) + tracking
    return x


def draw_mark(draw, x, y, size, dark):
    bg = FOG if dark else INK
    fg = INK if dark else FOG
    draw.rounded_rectangle([x, y, x + size, y + size], radius=int(size * 0.27), fill=bg)
    f = font(FONT_BOLD, int(size * 0.64))
    draw.text((x + size * 0.5, y + size * 0.5 - size * 0.02), "S", font=f, fill=fg, anchor="mm")
    r = size * 0.085
    cx, cy = x + size * 0.335, y + size * 0.62
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=GREEN)


def wrap_text(draw, text, fnt, max_width):
    lines, cur = [], ""
    for ch in text:
        trial = cur + ch
        if draw.textlength(trial, font=fnt) <= max_width or not cur:
            cur = trial
        else:
            lines.append(cur)
            cur = ch
    if cur:
        lines.append(cur)
    return lines


def rounded_mask(w, h, r):
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, w - 1, h - 1], radius=r, fill=255)
    return m


def build(spec):
    dark = spec["dark"]
    canvas = Image.open(os.path.join(AI_BG, spec["bg"])).convert("RGB")
    canvas = cover_resize(canvas, W, H)
    canvas = canvas.convert("RGBA")

    if dark:
        # 深色主题：只压暗底部，让文字与手机更突出
        canvas = apply_wash(canvas, (10, 13, 16), [(0, 0.18), (520, 0.0), (1700, 0.0), (1920, 0.55)])
    else:
        # 浅色主题：顶部用雾白压住背景装饰，保证标题可读；中部保留画面，底部略收
        canvas = apply_wash(canvas, FOG, [(0, 0.88), (420, 0.84), (650, 0.32), (1460, 0.24), (1920, 0.64)])

    # 手机真实截图
    shot = Image.open(os.path.join(RAW, spec["raw"])).convert("RGB")
    shot = shot.crop((0, CROP_TOP, shot.width, CROP_BOTTOM))
    ph = int(round(PHONE_W * shot.height / shot.width))
    shot = shot.resize((PHONE_W, ph), Image.LANCZOS)
    px = (W - PHONE_W) // 2
    py = PHONE_TOP

    if dark:
        # 深色背景给手机加一圈幽绿辉光
        glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(glow).rounded_rectangle(
            [px - 14, py - 14, px + PHONE_W + 14, py + ph + 14],
            radius=PHONE_RADIUS + 14,
            fill=GREEN + (120,),
        )
        glow = glow.filter(ImageFilter.GaussianBlur(52))
        canvas = Image.alpha_composite(canvas, glow)

    # 投影
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle(
        [px + 4, py + 26, px + PHONE_W - 4, py + ph + 26],
        radius=PHONE_RADIUS,
        fill=(8, 12, 16, 96 if not dark else 150),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(40))
    canvas = Image.alpha_composite(canvas, shadow)

    tight = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(tight).rounded_rectangle(
        [px + 2, py + 8, px + PHONE_W - 2, py + ph + 8],
        radius=PHONE_RADIUS,
        fill=(8, 12, 16, 54 if not dark else 90),
    )
    tight = tight.filter(ImageFilter.GaussianBlur(14))
    canvas = Image.alpha_composite(canvas, tight)

    # 手机本体
    mask = rounded_mask(PHONE_W, ph, PHONE_RADIUS)
    canvas.paste(shot, (px, py), mask)

    # 描边：白色细边 + 极淡墨线
    d = ImageDraw.Draw(canvas)
    d.rounded_rectangle(
        [px, py, px + PHONE_W - 1, py + ph - 1],
        radius=PHONE_RADIUS,
        outline=(255, 255, 255, 235 if not dark else 90),
        width=3,
    )
    d.rounded_rectangle(
        [px - 2, py - 2, px + PHONE_W + 1, py + ph + 1],
        radius=PHONE_RADIUS + 2,
        outline=(16, 20, 24, 26 if not dark else 60),
        width=1,
    )

    # 文字
    title_col = FOG if dark else INK
    sub_col = (182, 188, 192) if dark else (72, 78, 82)
    eyebrow_col = GOLD if dark else GREEN
    idx_col = (150, 156, 160) if dark else GRAY

    draw_mark(d, MARGIN, BRAND_TOP, BRAND_MARK, dark)
    f_cn = font(FONT_BOLD, 30)
    f_en = font(FONT_MED, 25)
    ty = BRAND_TOP + BRAND_MARK // 2
    x = MARGIN + BRAND_MARK + 18
    d.text((x, ty), "型迹", font=f_cn, fill=title_col, anchor="lm")
    x += d.textlength("型迹", font=f_cn) + 12
    d.text((x, ty + 2), "StyleTrace", font=f_en, fill=idx_col, anchor="lm")
    d.text((W - MARGIN, ty + 1), spec["index"], font=font(FONT_MED, 26), fill=idx_col, anchor="rm")

    draw_tracked(d, (MARGIN, EYEBROW_Y), spec["eyebrow"], font(FONT_BOLD, 28), eyebrow_col, tracking=3)

    f_head = font(FONT_BOLD, HEAD_SIZE)
    for i, line in enumerate(spec["headline"]):
        d.text((MARGIN, HEAD_Y + i * HEAD_LINE_H), line, font=f_head, fill=title_col)

    f_sub = font(FONT_REG, SUB_SIZE)
    lines = wrap_text(d, spec["sub"], f_sub, W - 2 * MARGIN)
    for i, line in enumerate(lines):
        d.text((MARGIN, SUB_Y + i * 46), line, font=f_sub, fill=sub_col)

    return canvas.convert("RGB")


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(PREVIEW, exist_ok=True)
    results = []
    for spec in SPECS:
        img = build(spec)
        path = os.path.join(OUT, spec["out"])
        img.save(path, "PNG", optimize=True)
        size_kb = os.path.getsize(path) // 1024
        results.append((spec["out"], img.size, size_kb))
        print("saved", spec["out"], img.size, "%d KB" % size_kb)

    # 预览：单张 + 拼版
    thumbs = []
    for spec in SPECS:
        img = Image.open(os.path.join(OUT, spec["out"])).convert("RGB")
        img.thumbnail((432, 768), Image.LANCZOS)
        img.save(os.path.join(PREVIEW, spec["out"].replace(".png", ".jpg")), "JPEG", quality=88)
        thumbs.append(img)
    cols, rows = 3, 2
    tw, th = thumbs[0].size
    gap = 18
    sheet = Image.new("RGB", (cols * tw + (cols + 1) * gap, rows * th + (rows + 1) * gap), (228, 226, 220))
    for i, t in enumerate(thumbs):
        r, c = divmod(i, cols)
        sheet.paste(t, (gap + c * (tw + gap), gap + r * (th + gap)))
    sheet.save(os.path.join(PREVIEW, "contact_sheet.jpg"), "JPEG", quality=90)
    print("preview sheet", sheet.size)


if __name__ == "__main__":
    main()
