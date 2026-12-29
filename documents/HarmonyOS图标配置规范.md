# HarmonyOS 应用图标配置（分层图标合规改造）

> 适用范围：`app/ohos`（Flutter 工程的 HarmonyOS 宿主工程）
> 规范依据：华为《通用应用 UX 体验标准》2.1.4.3.1「应用图标」、《配置分层图标》
> 更新日期：2026-12-22

---

## 1. 官方要求（原文要点）

> 应用图标资源需分层，尺寸需满足规范要求：应用图标资源必须分为前景图和背景图两层，
> 尺寸要求必须为 1024 px * 1024 px，资源不允许自行裁切圆角，不允许在资源内添加内间距，
> 应用图标的背景图不允许含有透明像素。

拆解为可校验的 5 条硬性规则：

| # | 规则 | 本次落地方式 |
| --- | --- | --- |
| 1 | 必须分为前景图 + 背景图两层 | `foreground.png`（透明图形）+ `background.png`（纯色底） |
| 2 | 两层尺寸均为 1024×1024 | 脚本强制渲染 1024×1024，自检逐张校验 |
| 3 | 不允许自行裁切圆角 | 母版 SVG 的 `rx="224"` 圆角矩形**不进入**任何交付资源；圆角交由系统蒙版生成 |
| 4 | 不允许在资源内添加内间距 | 图形按系统可见区（中央 2/3）安全区缩放，不额外缩进画布 |
| 5 | 背景图不允许含有透明像素 | 背景图统一存为**无 alpha 通道的 RGB PNG**，从格式上杜绝透明像素 |

补充约束（审核高频踩坑点）：

- **图标与标签的配置优先级**：`module.json5` 中 `abilities[].icon` 的优先级**高于** `app.json5` 的 `icon`。
  只改 `app.json5` 而不改 `module.json5`，审核依旧会报「应用未配置图标的前景图和后景图」。
  本工程三处作用域（AppScope / entry / ohosTest）**全部**配置为分层图标。
- 前景图必须是 PNG 且透明区域 100% 透明，否则系统合成会出现细微栅格点。
- 图标上不得叠加角标、促销/节日文案、版本号。

---

## 2. 资源布局

### 2.1 AppScope（工程级）

```
app/ohos/AppScope/resources/base/media/
├── foreground.png      1024×1024 RGBA，透明底，仅图形
├── background.png      1024×1024 RGB，纯色满幅 #101418，无 alpha 通道
└── layered_image.json  分层图标描述
```

`app/ohos/AppScope/app.json5`：

```json5
{
  "app": {
    "icon": "$media:layered_image",
    "label": "$string:app_name"
  }
}
```

### 2.2 entry 模块（应用级）

```
app/ohos/entry/src/main/resources/base/media/
├── foreground.png       同上
├── background.png       同上
├── layered_image.json   同上
└── start_window_icon.png  216×216 单层方形不透明图标（启动页用，不裁圆角）
```

`app/ohos/entry/src/main/module.json5`：

```json5
"icon": "$media:layered_image",
"label": "$string:EntryAbility_label",
"startWindowIcon": "$media:start_window_icon",
```

### 2.3 ohosTest 模块（测试工程）

同样配置分层图标（`entry/src/ohosTest/resources/base/media/` + `entry/src/ohosTest/module.json5`），
保证测试包与正式包图标一致，避免测试环节出现不一致。

### 2.4 分层描述文件内容

三个作用域下的 `layered_image.json` 内容一致：

```json
{
  "layered-image": {
    "background": "$media:background",
    "foreground": "$media:foreground"
  }
}
```

---

## 3. 图标构图参数（为什么这么缩放）

HarmonyOS 合成规则：前景 + 背景叠加后，**取中央 2/3 区域**为可见区，再套系统蒙版
（圆角矩形 / 圆形 / 方形）。因此图形必须落在中央 2/3（1024 画布即 682.7px 见方）内，
否则会被蒙版裁切。

本工程的处理（`tools/icon-gen/ohos-layered.js` 自动计算，不写死）：

| 参数 | 取值 | 说明 |
| --- | --- | --- |
| 交付画布 | 1024×1024 | 规范硬性要求 |
| 系统可见区 | 中心 2/3 = 682.7px | 官方合成规则 |
| 图形安全区目标 | 可见区 × 80% = 546px | 留出蒙版与投影余量 |
| 母版原始墨迹 | 506 × 644px | `assets/logo/appicon-c-1024.svg` |
| 实际缩放系数 | **0.848** | `546 / max(506, 644)` |
| 交付墨迹包围盒 | 430 × 547px @ (290,236)-(720,783) | 居中不变形 |
| 圆形蒙版极限校验 | 最大半径 280.5px ≤ 341.3px | 任何蒙版形状下都不会裁切 |

母版 `assets/logo/appicon-c-1024.svg` 保持不变（仍是唯一设计源），分层拆分由脚本完成：

- **前景**：剥离母版中的圆角背景矩形 `<rect rx="224">`，只保留米白描边「S」+ 品牌绿圆点；
- **背景**：由母版背景色 `#101418` 生成的满幅纯色矩形。

> 背景色取自母版圆角矩形的 `fill`，若母版改色，脚本自动跟随。

---

## 4. 生成与校验流程

```bash
# 一键重建：分层图标 + 合规自检 + AGC 上架素材图标
node tools/icon-gen/ohos-layered.js
```

脚本组成：

| 文件 | 职责 |
| --- | --- |
| `tools/icon-gen/ohos-layered.js` | 从母版拆分前景/背景 → 渲染 1024×1024 → 写 3 个作用域资源 → 编排自检与素材导出 |
| `tools/icon-gen/ohos_icon_check.py` | 合规自检（尺寸/alpha/圆角/栅格点/安全区/分层描述），并把背景图转为无 alpha 的 RGB PNG |
| `tools/icon-gen/agc_icon.py` | 按「设备实际显示效果」（前景+背景合成后取中央 2/3）导出 AGC 上架图标，并同步刷新上架材料 zip |
| `tools/icon-gen/generate.js` | Android / iOS 图标主入口，OHOS 部分委托给 `ohos-layered.js` |

自检覆盖的断言（当前全部通过 ✅）：

```
PASS | 背景图尺寸 1024x1024
PASS | 背景图无透明通道（mode=RGB）
PASS | 背景图四角实色满幅，未自行裁圆角
PASS | 前景图含透明通道（mode=RGBA）
PASS | 前景图存在完全透明区域
PASS | 前景图无栅格点（半透明像素占比 0.25% < 8%）
PASS | 前景图形位于中央 2/3 可见区域内
PASS | 圆形蒙版下不会被裁切（最大半径 280.5px <= 341.3px）
PASS | layered_image.json 正确引用前景/背景资源
PASS | 启动页图标四角实色不透明，未自行裁圆角
```

---

## 5. 构建验证

```bash
cd app/ohos
hvigorw assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug --no-daemon
```

结果：`BUILD SUCCESSFUL`（41 tasks），产物 `entry/build/default/outputs/default/entry-default-signed.hap`。

HAP 内校验：

- `resources/base/media/` 含 `foreground.png`、`background.png`、`layered_image.json`、`start_window_icon.png`；
- 编译后 `module.json` 为 `"icon": "$media:layered_image"`，且 `iconId` 已解析为具体资源 ID；
- 打包后的 `layered_image.json` 已被编译为资源引用形式：
  `{"layered-image":{"background":"$media:16777225","foreground":"$media:16777226"}}`。

---

## 6. 上架注意事项

1. **必须用 DevEco Studio 5.0.5.315 及以上版本重新打包**（官方要求，用于图标再处理）。
2. 若使用 `showAssetsCreationDialog` 等依赖 `module.json5` 的 `icon`/`label` 的 API，
   本工程已在 `module.json5` 中同步配置，不会回落到空值。
3. 上架后可在**华为开发者中心 → UX 测试**中复验「应用图标」检测项。
4. AGC 开发者中心「应用图标」字段上传 `deliverables/agc/icon/app_icon_1024.png`
   （方形、不透明、无圆角，与桌面显示效果一致）。
5. 启动页图标（`startWindowIcon`）为单层资源，不参与分层审核；如需改版，
   同步改 `tools/icon-gen/ohos-layered.js` 中的 `start_window_icon` 分支。

---

## 7. 变更记录

| 日期 | 变更 |
| --- | --- |
| 2026-12-22 | 单层图标（AppScope `app_icon.png` 216、entry `app_icon.png` 96 / `app_icon_2x.png` 192 / `icon.png` 96、ohosTest `icon.png`）全部改为分层图标；新增 `foreground.png` / `background.png` / `layered_image.json` / `start_window_icon.png`；新增生成与自检脚本；AGC 上架图标改为设备合成效果并同步刷新上架 zip |
