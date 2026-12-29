// 生成各平台桌面图标：方向 A 母版 SVG -> png
// 用法: node tools/icon-gen/generate.js
const { Resvg } = require('@resvg/resvg-js');
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..');
const SVG = path.join(ROOT, 'assets', 'logo', 'appicon-c-1024.svg');
const svg = fs.readFileSync(SVG, 'utf8');

function render(size, outPath, { background = null, shape = null } = {}) {
  let content = svg;
  if (background) content = content.replace('#F4F1EB', background);
  // 方形无圆角输出（iOS/ohos 用系统蒙版裁剪；Android 需要 adaptive 前景安全区）
  if (shape === 'square') content = content.replace(/rx="224"/, 'rx="0"');
  const resvg = new Resvg(content, {
    fitTo: { mode: 'width', value: size },
  });
  const png = resvg.render().asPng();
  fs.writeFileSync(outPath, png);
  console.log('OK', outPath, size);
}

// ---- android mipmap (圆形蒙版下接近圆角方形) ----
const androidSizes = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};
for (const [dpi, size] of Object.entries(androidSizes)) {
  render(size, path.join(ROOT, 'app', 'android', 'app', 'src', 'main', 'res', `mipmap-${dpi}`, 'ic_launcher.png'));
}

// ---- android mipmap round (纯圆蒙版, 图形已含 2px 收距 => ratio approx same) ----
for (const [dpi, size] of Object.entries(androidSizes)) {
  renderRoundCircle(size, path.join(ROOT, 'app', 'android', 'app', 'src', 'main', 'res', `mipmap-${dpi}`, 'ic_launcher_round.png'));
}
function renderRoundCircle(size, outPath) {
  let content = svg.replace(/rx="224"/, 'rx="480"');
  const resvg = new Resvg(content, { fitTo: { mode: 'width', value: size } });
  fs.writeFileSync(outPath, resvg.render().asPng());
  console.log('OK', outPath, size);
}

// ---- iOS appiconset：与 Contents.json 文件名/尺寸全量对齐 ----
const iosRoot = path.join(ROOT, 'app', 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset');
const iosIcons = [
  ['Icon-App-1024x1024@1x.png', 1024],
  ['Icon-App-83.5x83.5@2x.png', 167],
  ['Icon-App-76x76@2x.png', 152],
  ['Icon-App-76x76@1x.png', 76],
  ['Icon-App-60x60@3x.png', 180],
  ['Icon-App-60x60@2x.png', 120],
  ['Icon-App-40x40@3x.png', 120],
  ['Icon-App-40x40@2x.png', 80],
  ['Icon-App-40x40@1x.png', 40],
  ['Icon-App-29x29@3x.png', 87],
  ['Icon-App-29x29@2x.png', 58],
  ['Icon-App-29x29@1x.png', 29],
  ['Icon-App-20x20@3x.png', 60],
  ['Icon-App-20x20@2x.png', 40],
  ['Icon-App-20x20@1x.png', 20],
];
for (const [name, size] of iosIcons) {
  render(size, path.join(iosRoot, name), { shape: 'square' });
}

// ---- ohos：分层图标（前景图/背景图 1024x1024 + layered_image.json）----
// 详见官方规范：通用应用 UX 体验标准 2.1.4.3.1「应用图标」
// 由 ohos-layered.js 统一生成（含合规自检）
require('./ohos-layered.js');

console.log('all done');
