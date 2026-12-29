# iOS TestFlight CI/CD 配置指南（Windows 版）

型迹 StyleTrace（Flutter）借助 GitHub Actions 打包 iOS 并上传 TestFlight。

> **本指南面向只有 Windows 电脑的情况**：全程不需要 Mac。
> - **构建**：GitHub Actions 的 `macos-14` 云端 runner 完成（Flutter 构建 + 签名 + 上传）。
> - **证书**：不本地生成，交给 `fastlane match` 在 CI 里首次运行生成（或需要时用 GitHub 网页端/本地 Python 生成 CSR 上传 Apple 后台）。
> - 只有「真机调试安装到 iPhone」仍需要 Mac（Xcode），但走 TestFlight 分发就不需要。

相关文件：

| 文件 | 作用 |
| --- | --- |
| `.github/workflows/ios-testflight.yml` | 主流水线：Flutter 构建 → fastlane 签名 → 上传 TestFlight |
| `.github/workflows/flutter-ci.yml` | PR/Push 静态检查 + 单元测试 |
| `app/ios/fastlane/Fastfile` | `beta`（签名+上传）、`prepare_signing`、`build` 三个 lane |
| `app/ios/fastlane/Appfile` | Bundle ID：`com.styletrace.styletrace` |
| `app/ios/fastlane/Matchfile` | 仅 `SIGNING_MODE=match` 时使用的证书仓库配置（默认不走） |

---

## 0. 前置条件（一次性准备）

### 0.1 代码托管到 GitHub
当前仓库已有两个 remote：

```bash
git remote -v
# origin  git@gitee.com:huangh-gitee/hair_style.git      （原 Gitee）
# github  git@github.com:321686496/hair_style.git        （新增，GitHub Actions 所在仓库）
```

GitHub 仓库目前是空的。把本地 `master` 推上去（Windows 的 Git Bash 里执行）：

```bash
cd /d/projects/hair_style
git add -A
git commit -m "feat: iOS TestFlight CI/CD + iOS icons + compliance"
git push -u github master
```

> 仓库根目录已新增 `.gitignore`：忽略 `build/`、`certificate/`、`*.p12/*.p8/*.mobileprovision`、`.workbuddy/`、`deliverables/` 等。
> **证书私钥（`certificate/appstore/AuthKey_xxx.p8`、`certificate/public.p12`、`distribution.p12`）绝不能进 GitHub**，CI 用的是 Secrets 里的 App Store Connect API Key 与分发证书 `.p12`（`IOS_DIST_P12_BASE64`）。
> 推送前请确认工作区改动已提交（当前有 120+ 个未提交改动，含 iOS 图标与 `Info.plist` 权限文案，这些会随包上架，务必先 commit）。

### 0.2 Apple Developer 后台（拿 Team ID + 注册 App ID）

前置：Apple ID 已加入 Apple Developer Program（个人/公司，¥688/年）。个人账号也可以，但 App Store 上显示的开发者名称是实名。

#### (1) 拿 Team ID
1. 打开 https://developer.apple.com/account → 登录 Apple ID（可能需要双因素验证）。
2. 左侧 **Membership Details**（会员信息）。
3. 找到 **Team ID**（10 位，如 `ABCDE12345`），复制保存 → 对应 Secret `APPLE_TEAM_ID`。

#### (2) 注册 App ID（Bundle ID）
1. 左侧 **Certificates, IDs & Profiles** → **Identifiers** → 右上角 **+**。
2. 选 **App IDs** → Continue。
3. **Description**：`型迹 StyleTrace`（随便写，仅供自己识别）。
4. **Bundle ID**：选 **Explicit**，填 `com.styletrace.styletrace`（**必须一字不差**，与 `Runner.xcodeproj` 的 `PRODUCT_BUNDLE_IDENTIFIER` 一致）。
5. **Capabilities**：默认不勾即可（本应用纯本地离线，不需要 Push/iCloud）。
6. Continue → Register 完成。

### 0.3 App Store Connect 建 App

1. 打开 https://appstoreconnect.apple.com → 登录同一 Apple ID。
2. **Apps** → 右上角 **+** → **新建 App**。
3. 填写表单：

| 字段 | 填什么 |
| --- | --- |
| 平台 | iOS |
| 名称 | `型迹`（App Store 展示名，≤30 字符；该名称全局唯一，被占用就换，如 `型迹-发型适配`） |
| 主要语言 | 简体中文 |
| 套装 ID（Bundle ID） | 下拉选 `com.styletrace.styletrace`（下拉里没有 → 说明 0.2(2) 没注册成功） |
| SKU | `styletrace-ios`（内部编号，用户看不到，创建后不能改） |
| 用户访问权限 | 完全访问权限（默认） |

4. 创建完成后先不用填完所有审核元数据——TestFlight 上传不要求元数据齐全。但**首次上传前**建议先准备：
   - **App 信息 → 隐私政策 URL**：把 `deliverables/agc/legal/privacy-policy.html` 放到公网可访问地址（如 GitHub Pages / 自己的服务器），填这个 URL。
   - 隐私政策与用户协议文案已在 `app/lib/compliance/legal_content.dart` 中（v1.1，2026-12-24）。

> 首次上传时，App Store Connect 会要求先填写 App 的**隐私信息（App Privacy）**，如实选择“不收集数据”即可（本应用不联网收集任何个人信息）。

### 0.4 App Store Connect API Key

> 你本地 `certificate/appstore/AuthKey_7M8TUWQ8N9.p8` 就是这把密钥的 `.p8` 文件（**只允许下载一次，妥善保存，不要提交到 git**）。还需要在页面上找到对应的 Key ID 与 Issuer ID。

1. App Store Connect → **用户和访问**（Users and Access）→ 顶部 **集成**（Integrations）→ **App Store Connect API**。
2. 点 **+** 新建密钥（若还没建）：名称 `GitHub Actions`；访问权限选 **App 管理（App Manager）** 或 **Admin**（上传 TestFlight 至少 App Manager）。
3. 生成后**立刻下载 `.p8`**（只允许下载一次，文件名类似 `AuthKey_XXXXXXXXXX.p8`），妥善保存。
4. 在密钥列表页记下：
   - **Key ID**（8 位）
   - **Issuer ID**（UUID）

### 0.5 签名证书（不用证书仓库，直接走 GitHub Secrets）

> **不需要 Mac，也不需要建证书仓库**。工作流默认 `SIGNING_MODE=secrets`：把分发证书 `.p12` 以 base64 存进 GitHub Secret，CI 运行时写进临时 keychain，再自动签名归档。

#### 方式 A（推荐）：先在 Windows 上手动创建 Apple Distribution 证书

1. 打开 https://developer.apple.com/account → **Certificates, IDs & Profiles** → **Certificates** → **+**。
2. 选 **Apple Distribution** → Continue。
3. 页面要求上传 CSR。在 Windows 上用 Git Bash 自带的 openssl 生成（**私钥 `distribution.key` 必须留着**，后面导出 p12 要用）：
   ```bash
   cd /d/projects/hair_style/certificate/appstore
   openssl req -new -newkey rsa:2048 -nodes \
     -keyout distribution.key -out distribution.csr \
     -subj "/CN=StyleTrace Distribution"
   ```
4. 把 `distribution.csr` 上传到 Apple 页面 → 下载生成的 `distribution.cer`。
5. 在 Windows 上把 `distribution.cer` + `distribution.key` 合成 `.p12`：
   ```bash
   openssl x509 -inform DER -in distribution.cer -out distribution.pem
   openssl pkcs12 -export -inkey distribution.key -in distribution.pem \
     -out distribution.p12 -passout pass:你的密码
   ```
   （也可以把 `.cer` 直接改名 `.pem` 跳过 `x509` 这步，取决于下载的文件格式；报错就按上面先转一次。）
6. 把 `distribution.p12` 转成 base64（Git Bash，`-w 0` 不换行）：
   ```bash
   base64 -w 0 distribution.p12
   ```
   输出填到 Secret **`IOS_DIST_P12_BASE64`**；第 5 步设的密码填到 **`IOS_DIST_P12_PASSWORD`**（没设密码就留空）。
7. **描述文件（可选）**：如果 CI 自动签名匹配不到描述文件，再到 developer.apple.com → **Profiles** → **+** → **App Store** → 选 `com.styletrace.styletrace` → 选刚建的证书 → 下载 `.mobileprovision`，`base64 -w 0 xxx.mobileprovision` 后填到 Secret **`IOS_APPSTORE_PROFILE_BASE64`**。多数情况下不填也能自动匹配。

#### 方式 B（不想手动建证书时）：CI 里用 fastlane match 自动生成

工作流把 `SIGNING_MODE` 从 `secrets` 改成 `match`（或临时用 `fastlane match`），在 GitHub Actions 的 macOS runner 上首次运行会自动在 Apple 后台创建证书 + 描述文件并推到你的私有证书仓库。此时需要：
- 私有仓库 `ios-cert`
- `MATCH_GIT_URL=https://github.com/321686496/ios-cert.git`
- `MATCH_PASSWORD`（自设，记牢）
- `MATCH_GIT_BASIC_AUTHORIZATION`：GitHub Fine-grained PAT（`ios-cert` 仓库 Contents 读写），`printf '%s' '321686496:<PAT>' | base64 -w 0`

> 两种方式二选一即可；**默认走方式 A，不需要任何额外仓库**。证书 `.p12` 的私钥只存在你本地和 GitHub Secret 里，`.gitignore` 已忽略 `certificate/`，不会被提交。

> 关于 `Podfile`：当前仓库没有 `app/ios/Podfile`（`flutter build ios` 会自动生成并 `pod install`），无需在 Windows 上手动创建。

---

## 1. 配置 GitHub Secrets

仓库 → Settings → Secrets and variables → Actions → New repository secret：

**必填（默认 `SIGNING_MODE=secrets`，不需要证书仓库）：**

| Secret | 说明 |
| --- | --- |
| `APP_STORE_CONNECT_API_KEY_KEY_ID` | API Key 的 Key ID（8 位） |
| `APP_STORE_CONNECT_API_KEY_ISSUER_ID` | Issuer ID（UUID） |
| `APP_STORE_CONNECT_API_KEY_KEY_CONTENT` | `.p8` 文件内容的 **base64**（见下方） |
| `APPLE_TEAM_ID` | 10 位 Team ID |
| `IOS_DIST_P12_BASE64` | Apple Distribution 证书 + 私钥 `.p12` 的 **base64**（0.5 方式 A 第 6 步） |
| `IOS_DIST_P12_PASSWORD` | `.p12` 导出时设的密码（无密码留空） |
| `IOS_APPSTORE_PROFILE_BASE64` | （可选）App Store 描述文件 `.mobileprovision` 的 base64，自动匹配失败时才需要 |
| `IOS_KEYCHAIN_PASSWORD` | （可选）CI 临时 keychain 的密码，不填用默认值 |
| `APPLE_ID` | （可选）Apple ID 邮箱，fastlane 兜底用 |

**仅当改用 `SIGNING_MODE=match`（方式 B）时需要：**

| Secret | 说明 |
| --- | --- |
| `MATCH_GIT_URL` | `https://github.com/321686496/ios-cert.git` |
| `MATCH_PASSWORD` | match 加密密码（自设，记牢） |
| `MATCH_GIT_BASIC_AUTHORIZATION` | `base64(用户名:PAT)`，见 0.5 方式 B |

**在 Windows 上生成 `.p8` 的 base64**（Git Bash，注意是 `-w 0` 不换行）：

```bash
base64 -w 0 certificate/appstore/AuthKey_7M8TUWQ8N9.p8
```

把输出整段粘贴到 `APP_STORE_CONNECT_API_KEY_KEY_CONTENT`。

> 工作流里已设 `APP_STORE_CONNECT_API_KEY_KEY_CONTENT_BASE64: "true"`，所以 secret 里必须存 base64 而不是明文。

---

## 2. 触发发布

### 方式 A：打 tag（推荐，发布即记录）
```bash
git tag v1.0.1
git push github v1.0.1
```
> 推送 tag 会自动触发 **iOS TestFlight** 工作流。
- tag 形如 `v1.0.1` → 版本 `1.0.1`，build number 用时间戳 `YYYYMMDDHHMM`（保证每次递增）。
- tag 形如 `v1.0.1+12` → 版本 `1.0.1`，build number `12`。

### 方式 B：Actions 页面手动触发
GitHub → Actions → **iOS TestFlight** → Run workflow：
- `build_number`：留空则用 `pubspec.yaml` 的 `+N`（当前是 `1`）；填数字则覆盖。
- `skip_waiting`：`true` 时上传完就结束，不等待 Apple 处理。

### 流水线做了什么
1. `macos-14` runner（GitHub 云端 macOS，**不需要你有 Mac**），安装 Flutter 3.7.12（与 `pubspec.yaml` 的 `sdk: '>=2.19.6 <3.0.0'` 匹配）。
2. `flutter pub get` → `flutter build ios --release --no-codesign`（用解析出的版本号写 `Generated.xcconfig`）。
3. `fastlane beta`（默认 `SIGNING_MODE=secrets`）：
   - `prepare_signing`：把 `IOS_DIST_P12_BASE64` 解码成 `.p12` 导入临时 keychain（有描述文件则一并写入），**不依赖任何证书仓库**；
   - `gym` 用自动签名（`DEVELOPMENT_TEAM=APPLE_TEAM_ID`）归档并导出 IPA；
   - `pilot` 上传到 TestFlight，`skip_submission: true` 只进 TestFlight 不提交审核。
   - 若改成 `SIGNING_MODE=match`，则先由 `match` 从证书仓库同步证书与描述文件，再以手动签名（`CODE_SIGN_STYLE=Manual` + `match AppStore com.styletrace.styletrace`）导出。
4. 产物（IPA + fastlane 日志）作为 artifact 保留 7 天。

---

## 3. 上传后在 TestFlight 生效

1. App Store Connect → 你的 App → TestFlight，构建处理通常 5–15 分钟（`skip_waiting=false` 时流水线会等）。
2. 处理完成后需要填写 **出口合规信息**（出口合规性），一般选“否”（未使用自定义加密）。
3. 在“内部测试”里添加测试员（填对方 Apple ID 邮箱即可，Windows 上操作），测试员通过 TestFlight App 安装。

---

## 4. 常见问题

| 现象 | 原因 / 处理 |
| --- | --- |
| `缺少环境变量 IOS_DIST_P12_BASE64` | 没填 Secret，或 `SIGNING_MODE=secrets` 下缺证书。按 0.5 方式 A 生成 `.p12` 并填 Secret |
| `security import` 报密码错误 | `IOS_DIST_P12_PASSWORD` 与导出 `.p12` 时设的密码不一致（没设密码就留空，不要填占位符） |
| 签名报 `No signing certificate "iOS Distribution" found` | `.p12` 里不是 Apple Distribution 证书，或证书已过期/被吊销，重新在 Apple 后台生成 |
| 签名报 `No profiles for 'com.styletrace.styletrace' were found` | 自动匹配不到描述文件：在 Apple 后台 **Profiles** 新建 App Store 描述文件，base64 后填 `IOS_APPSTORE_PROFILE_BASE64` |
| `match` 报 `Could not find a matching provisioning profile` | 仅 `SIGNING_MODE=match` 时出现：确认 `MATCH_GIT_BASIC_AUTHORIZATION` 对 `ios-cert` 有 Contents 读写权限 |
| 上传报 `The provided entity includes an attribute with a value that has already been used`（build number 重复） | build number 必须严格递增，用 tag 触发（时间戳）或手动填更大的 `build_number` |
| `Invalid Bundle. The bundle at ... does not support the minimum OS Version` | `IPHONEOS_DEPLOYMENT_TARGET = 11.0` 与 Flutter 3.7 的 `MinimumOSVersion` 一致，若升级 Flutter 需同步调整 |
| 构建超时 | `macos-14` 上首次 `pod install` 较慢，`timeout-minutes: 60` 已放宽；`subosito/flutter-action` 保留 `cache: true` |
| `image_picker_ohos` 在 CI 拉取失败 | 它是 `pub get` 阶段的 git 依赖，与 iOS 构建无关；若 gitcode 不可达，可把它从 iOS 构建路径剥离或换镜像 |
| 签名报 `requires a development team` | `APPLE_TEAM_ID` 未配置或 `xcargs` 没生效 |
| 想本地验证但只有 Windows | **不需要本地验证**，直接推 tag 让 GitHub Actions 跑；看 Actions 日志与 artifact 即可。Windows 上无法运行 fastlane/gym/xcodebuild |

---

## 5. Windows 上的完整操作清单（照着做）

```bash
# ① 推代码到 GitHub
cd /d/projects/hair_style
git add -A && git commit -m "feat: iOS TestFlight CI/CD"
git push -u github master

# ② 生成 Apple Distribution 证书 .p12（0.5 方式 A 第 3~6 步，粘贴到 Secret）
cd certificate/appstore
openssl req -new -newkey rsa:2048 -nodes -keyout distribution.key -out distribution.csr -subj "/CN=StyleTrace Distribution"
# → 上传 distribution.csr 到 Apple 后台，下载 distribution.cer
openssl x509 -inform DER -in distribution.cer -out distribution.pem
openssl pkcs12 -export -inkey distribution.key -in distribution.pem -out distribution.p12 -passout pass:你的密码
base64 -w 0 distribution.p12        # → IOS_DIST_P12_BASE64

# ③ 生成 .p8 的 base64（→ APP_STORE_CONNECT_API_KEY_KEY_CONTENT）
cd /d/projects/hair_style
base64 -w 0 certificate/appstore/AuthKey_7M8TUWQ8N9.p8

# ④ 配置好 Secrets 后，打 tag 触发发布
git tag v1.0.1
git push github v1.0.1
```

然后在 GitHub → Actions 看 **iOS TestFlight** 运行结果；成功后在 App Store Connect → TestFlight 查看构建。
