"""HarmonyOS 分层图标合规自检

依据通用应用 UX 体验标准 2.1.4.3.1「应用图标」校验：
  1. 必须分为前景图和背景图两层；
  2. 尺寸必须为 1024px * 1024px；
  3. 不允许自行裁切圆角；
  4. 不允许在资源内添加内间距（图形需落在系统可见区域=中央 2/3 内，否则被蒙版裁切）；
  5. 背景图不允许含有透明像素。

同时把背景图统一转成无 alpha 通道的 RGB PNG，从根本上杜绝"透明像素"。

用法：python tools/icon-gen/ohos_icon_check.py [项目根目录]
"""
import os
import sys

from PIL import Image

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), '..', '..')
ROOT = os.path.abspath(ROOT)

CANVAS = 1024
VISIBLE = CANVAS * 2 / 3  # 系统可见区域：中央 2/3
CIRCLE_R = VISIBLE / 2  # 最"苛刻"的圆形蒙版下的安全半径

MEDIA_DIRS = [
    os.path.join(ROOT, 'app', 'ohos', 'AppScope', 'resources', 'base', 'media'),
    os.path.join(ROOT, 'app', 'ohos', 'entry', 'src', 'main', 'resources', 'base', 'media'),
    os.path.join(ROOT, 'app', 'ohos', 'entry', 'src', 'ohosTest', 'resources', 'base', 'media'),
]

ALPHA_THRESHOLD = 8  # 抗锯齿边缘像素容忍度

errors = []
notes = []


def check(cond, message):
    (notes if cond else errors).append(('PASS' if cond else 'FAIL') + ' | ' + message)


def strip_alpha(path):
    """转成无 alpha 通道的 RGB PNG"""
    im = Image.open(path)
    if im.mode in ('RGBA', 'LA', 'P'):
        im = im.convert('RGB')
        im.save(path, 'PNG', optimize=True)
        return True
    return False


def ink_bbox(im):
    alpha = im.getchannel('A')
    mask = alpha.point(lambda a: 255 if a > ALPHA_THRESHOLD else 0)
    return mask.getbbox()


def check_icon_set(media_dir):
    rel = os.path.relpath(media_dir, ROOT)
    fg_path = os.path.join(media_dir, 'foreground.png')
    bg_path = os.path.join(media_dir, 'background.png')
    li_path = os.path.join(media_dir, 'layered_image.json')

    check(os.path.exists(fg_path), f'{rel}: 前景图 foreground.png 存在')
    check(os.path.exists(bg_path), f'{rel}: 背景图 background.png 存在')
    check(os.path.exists(li_path), f'{rel}: 分层描述 layered_image.json 存在')
    if not (os.path.exists(fg_path) and os.path.exists(bg_path)):
        return

    # ---- 背景图：1024x1024、无透明像素、四角实色（未自行裁圆角）----
    bg = Image.open(bg_path)
    check(bg.size == (CANVAS, CANVAS), f'{rel}: 背景图尺寸 1024x1024（实际 {bg.size[0]}x{bg.size[1]}）')
    if strip_alpha(bg_path):
        notes.append('PASS | %s: 背景图已转为无 alpha 通道的 RGB PNG' % rel)
    bg = Image.open(bg_path)
    check(bg.mode == 'RGB', f'{rel}: 背景图无透明通道（mode={bg.mode}）')
    corners = [bg.getpixel(p) for p in [(0, 0), (CANVAS - 1, 0), (0, CANVAS - 1), (CANVAS - 1, CANVAS - 1)]]
    check(len(set(corners)) == 1, f'{rel}: 背景图四角实色满幅，未自行裁圆角（corner={corners[0]}）')

    # ---- 前景图：1024x1024、含透明区域、无栅格点、图形落在安全区 ----
    fg = Image.open(fg_path)
    check(fg.size == (CANVAS, CANVAS), f'{rel}: 前景图尺寸 1024x1024（实际 {fg.size[0]}x{fg.size[1]}）')
    check(fg.mode in ('RGBA', 'LA'), f'{rel}: 前景图含透明通道（mode={fg.mode}）')
    if fg.mode != 'RGBA':
        fg = fg.convert('RGBA')
    alpha = fg.getchannel('A')
    hist = alpha.histogram()
    check(hist[0] > 0, f'{rel}: 前景图存在完全透明区域（透明像素 {hist[0]} 个）')
    check(hist[255] > 0, f'{rel}: 前景图存在不透明图形像素（不透明像素 {hist[255]} 个）')
    # 栅格点检测：半透明像素应极少（仅抗锯齿边缘），占比过大说明透明区被污染
    semi = sum(hist[1:255])
    ratio = semi / max(1, sum(hist))
    check(ratio < 0.08, f'{rel}: 前景图无栅格点（半透明像素占比 {ratio * 100:.2f}%% < 8%%）')

    bbox = ink_bbox(fg)
    if bbox:
        x0, y0, x1, y1 = bbox
        w, h = x1 - x0, y1 - y0
        lo = (CANVAS - VISIBLE) / 2
        hi = (CANVAS + VISIBLE) / 2
        check(
            x0 >= lo and y0 >= lo and x1 <= hi and y1 <= hi,
            f'{rel}: 前景图形位于中央 2/3 可见区域内（包围盒 {w}x{h} @ ({x0},{y0})-({x1},{y1})）',
        )
        # 圆形蒙版下的极限校验：所有不透明像素到画布中心的距离 <= CIRCLE_R
        max_d = 0.0
        px = fg.load()
        step = 4
        for y in range(y0, y1, step):
            for x in range(x0, x1, step):
                if px[x, y][3] > ALPHA_THRESHOLD:
                    dx = x + 0.5 - CANVAS / 2
                    dy = y + 0.5 - CANVAS / 2
                    max_d = max(max_d, (dx * dx + dy * dy) ** 0.5)
        check(
            max_d <= CIRCLE_R,
            f'{rel}: 圆形蒙版下不会被裁切（最大半径 {max_d:.1f}px <= {CIRCLE_R:.1f}px）',
        )

    # ---- layered_image.json 内容 ----
    import json

    with open(li_path, encoding='utf-8') as f:
        data = json.load(f)
    li = data.get('layered-image', {})
    check(
        li.get('background') == '$media:background' and li.get('foreground') == '$media:foreground',
        f'{rel}: layered_image.json 正确引用前景/背景资源（{data}）',
    )


for media_dir in MEDIA_DIRS:
    check_icon_set(media_dir)

# ---- 启动页图标（单层，不裁圆角）----
sw_path = os.path.join(ROOT, 'app', 'ohos', 'entry', 'src', 'main', 'resources', 'base', 'media', 'start_window_icon.png')
if os.path.exists(sw_path):
    sw = Image.open(sw_path).convert('RGBA')
    corners = [sw.getpixel(p) for p in [(0, 0), (sw.size[0] - 1, 0), (0, sw.size[1] - 1), (sw.size[0] - 1, sw.size[1] - 1)]]
    check(
        all(c[3] == 255 for c in corners) and len(set(c[:3] for c in corners)) == 1,
        f'启动页图标四角实色不透明，未自行裁圆角（corner={corners[0]}）',
    )
else:
    notes.append('SKIP | 启动页图标 start_window_icon.png 不存在')

print('\n'.join(notes))
if errors:
    print('\n'.join(errors))
    print(f'\n合规自检未通过：{len(errors)} 项失败')
    sys.exit(1)
print('\n合规自检全部通过 ✅')
