/**
 * 生成 HarmonyOS 分层图标资源（前景图 + 背景图）
 *
 * 官方规范 —— 通用应用 UX 体验标准 2.1.4.3.1「应用图标」：
 *   1. 应用图标资源必须分为前景图和背景图两层；
 *   2. 尺寸要求必须为 1024px * 1024px；
 *   3. 资源不允许自行裁切圆角（圆角由系统蒙版统一生成）；
 *   4. 不允许在资源内添加内间距（系统蒙版会再叠加一层 padding，叠加后图标会缩成一小块）；
 *   5. 背景图不允许含有透明像素（必须实色满幅）。
 *
 * 配置方式（官方「配置分层图标」）：
 *   AppScope/resources/base/media/{foreground.png,background.png,layered_image.json}
 *   AppScope/app.json5 -> "icon": "$media:layered_image"
 *   entry/src/main/resources/base/media/{foreground.png,background.png,layered_image.json}
 *   entry/src/main/module.json5 -> abilities[].icon -> "$media:layered_image"
 *
 * 用法：node tools/icon-gen/ohos-layered.js
 */
const { Resvg } = require('@resvg/resvg-js');
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const ROOT = path.resolve(__dirname, '..', '..');
const MASTER = path.join(ROOT, 'assets', 'logo', 'appicon-c-1024.svg');

const CANVAS = 1024; // 交付画布尺寸
const VISIBLE_RATIO = 2 / 3; // 系统可见区域：前景+背景叠加后取中央 2/3
const SAFE_RATIO = 0.8; // 图形外接框 <= 可见区域的比例（留出蒙版余量）
const START_WINDOW_SIZE = 216; // 启动页图标尺寸

const APP_SCOPE_MEDIA = path.join(ROOT, 'app', 'ohos', 'AppScope', 'resources', 'base', 'media');
const ENTRY_MEDIA = path.join(ROOT, 'app', 'ohos', 'entry', 'src', 'main', 'resources', 'base', 'media');
const TEST_MEDIA = path.join(ROOT, 'app', 'ohos', 'entry', 'src', 'ohosTest', 'resources', 'base', 'media');

// 需要配置分层图标的资源作用域（app.json5 / module.json5 / 测试模块 module.json5）
const MEDIA_DIRS = [APP_SCOPE_MEDIA, ENTRY_MEDIA, TEST_MEDIA];

function renderPng(svg, size) {
  const resvg = new Resvg(svg, { fitTo: { mode: 'width', value: size } });
  return resvg.render().asPng();
}

/** 测量 SVG 图形在画布中的实际墨迹包围盒（透明背景渲染后按 alpha 统计） */
function measureInkBBox(svg, size) {
  const probePath = path.join(ROOT, 'build', 'icon_probe.png');
  fs.mkdirSync(path.dirname(probePath), { recursive: true });
  fs.writeFileSync(probePath, renderPng(svg, size));
  const py = [
    'import sys',
    'from PIL import Image',
    'im = Image.open(sys.argv[1]).convert("RGBA")',
    'mask = im.getchannel("A").point(lambda a: 255 if a > 8 else 0)',
    'print(",".join(str(v) for v in mask.getbbox()))',
  ].join('\n');
  const out = execFileSync('python', ['-c', py, probePath], { encoding: 'utf8' }).trim();
  fs.unlinkSync(probePath);
  const [x0, y0, x1, y1] = out.split(',').map(Number);
  return { x0, y0, x1, y1, w: x1 - x0, h: y1 - y0 };
}

function writeFile(file, data) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, data);
  console.log('OK', path.relative(ROOT, file));
}

// ---------------------------------------------------------------- 母版解析
const master = fs.readFileSync(MASTER, 'utf8');
const bgRectMatch = master.match(/<rect[^>]*\/>/);
if (!bgRectMatch) throw new Error('母版 SVG 中未找到背景矩形');
const bgRect = bgRectMatch[0];
const bgColor = (bgRect.match(/fill="(#\w{6})"/) || [])[1];
if (!bgColor) throw new Error('母版 SVG 背景矩形未取到填充色');

// 前景内容 = 母版去掉背景矩形（圆角矩形是"自行裁切圆角"，必须剥离）
const inner = master
  .replace(/<svg[^>]*>/, '')
  .replace(/<\/svg>/, '')
  .replace(bgRect, '');
const svgWrap = (body) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${CANVAS} ${CANVAS}" fill="none">${body}</svg>`;

// ---------------------------------------------------------------- 前景缩放
// 系统只保证画布中央 2/3 可见，图形需落在该安全区内，否则会被系统蒙版裁切。
const ink = measureInkBBox(svgWrap(inner), CANVAS);
const target = CANVAS * VISIBLE_RATIO * SAFE_RATIO;
const scale = Math.min(1, target / Math.max(ink.w, ink.h));
const c = CANVAS / 2;
const foregroundSvg = svgWrap(
  `<g transform="translate(${c} ${c}) scale(${scale.toFixed(6)}) translate(${-c} ${-c})">${inner}</g>`,
);

console.log(
  `母版墨迹 ${ink.w}x${ink.h}px，安全区目标 ${Math.round(target)}px，缩放系数 ${scale.toFixed(4)}`,
);

// ---------------------------------------------------------------- 背景图
// 实色满幅，无圆角、无透明像素
const backgroundSvg = svgWrap(`<rect width="${CANVAS}" height="${CANVAS}" fill="${bgColor}"/>`);

// ---------------------------------------------------------------- 启动页图标
// 单层图标：方形不透明（不裁圆角），保持与现有启动页一致的视觉
const startWindowSvg = svgWrap(master.replace(/<svg[^>]*>/, '').replace(/<\/svg>/, '').replace(/rx="\d+"/, 'rx="0"'));

// ---------------------------------------------------------------- 写出资源
const foregroundPng = renderPng(foregroundSvg, CANVAS);
const backgroundPng = renderPng(backgroundSvg, CANVAS);
const startWindowPng = renderPng(startWindowSvg, START_WINDOW_SIZE);

// 前景图 / 背景图 / 分层描述，各作用域各一份
for (const mediaDir of MEDIA_DIRS) {
  writeFile(path.join(mediaDir, 'foreground.png'), foregroundPng);
  writeFile(path.join(mediaDir, 'background.png'), backgroundPng);
  writeFile(
    path.join(mediaDir, 'layered_image.json'),
    JSON.stringify(
      {
        'layered-image': {
          background: '$media:background',
          foreground: '$media:foreground',
        },
      },
      null,
      2,
    ) + '\n',
  );
}

// 启动页图标（entry 模块）
writeFile(path.join(ENTRY_MEDIA, 'start_window_icon.png'), startWindowPng);

// ---------------------------------------------------------------- 合规自检
execFileSync('python', [path.join(__dirname, 'ohos_icon_check.py'), ROOT], { stdio: 'inherit' });

// ---------------------------------------------------------------- AGC 上架素材图标
// 按"设备实际显示效果"（前景+背景合成后取中央 2/3）导出，保证商店展示与桌面一致
execFileSync('python', [path.join(__dirname, 'agc_icon.py'), ROOT], { stdio: 'inherit' });

console.log('all done');
