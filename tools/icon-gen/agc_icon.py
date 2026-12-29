"""按"设备实际显示效果"导出 AGC 上架素材图标

HarmonyOS 分层图标在设备上由系统合成：前景图叠加背景图后，取中央 2/3 可见区域，
再套系统蒙版。本脚本输出该合成效果的平铺版本（方形、不透明、不裁圆角），
用于 AGC 开发者中心「应用图标」上传，保证商店展示与设备桌面一致。

用法：python tools/icon-gen/agc_icon.py [项目根目录]
"""
import os
import shutil
import sys
import zipfile

from PIL import Image

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), '..', '..')
ROOT = os.path.abspath(ROOT)

CANVAS = 1024
VISIBLE = CANVAS * 2 // 3

MEDIA = os.path.join(ROOT, 'app', 'ohos', 'AppScope', 'resources', 'base', 'media')
ICON_DIRS = [
    os.path.join(ROOT, 'deliverables', 'agc', 'icon'),
    os.path.join(ROOT, 'deliverables', '型迹-AGC上架材料', 'icon'),
]
SIZES = {'app_icon_1024.png': 1024, 'app_icon_512.png': 512, 'app_icon_216.png': 216}


def build_composite():
    fg = Image.open(os.path.join(MEDIA, 'foreground.png')).convert('RGBA')
    bg = Image.open(os.path.join(MEDIA, 'background.png')).convert('RGB').convert('RGBA')
    comp = Image.alpha_composite(bg, fg)
    off = (CANVAS - VISIBLE) // 2
    return comp.crop((off, off, off + VISIBLE, off + VISIBLE)).convert('RGB')


def main():
    composite = build_composite()
    for icon_dir in ICON_DIRS:
        if not os.path.isdir(icon_dir):
            continue
        for name, size in SIZES.items():
            out = os.path.join(icon_dir, name)
            composite.resize((size, size), Image.LANCZOS).save(out, 'PNG', optimize=True)
            print('OK', os.path.relpath(out, ROOT))

    # 同步刷新上架材料压缩包内的图标条目
    for zip_name in ['型迹-StyleTrace-AGC上架材料.zip', '型迹-StyleTrace-AGC上架材料-协议独立版.zip']:
        zip_path = os.path.join(ROOT, 'deliverables', zip_name)
        if not os.path.exists(zip_path):
            continue
        with zipfile.ZipFile(zip_path) as z:
            entries = [(i, z.read(i.filename)) for i in z.infolist()]
        changed = 0
        tmp = zip_path + '.tmp'
        with zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED) as z:
            for info, data in entries:
                base = os.path.basename(info.filename)
                if base in SIZES and info.filename.endswith('.png'):
                    data = open(os.path.join(ICON_DIRS[0], base), 'rb').read()
                    changed += 1
                z.writestr(info.filename, data)
        shutil.move(tmp, zip_path)
        print(f'OK {zip_name}: 更新 {changed} 个图标条目')


if __name__ == '__main__':
    main()
