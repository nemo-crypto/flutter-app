# Flutter Starter + React Native Mobile Lab

Flutter 与 Dart 的 Android、iOS 应用模板。克隆后可以用内置示例启动，包含 Material 3 主题、组件目录、动效、可替换的数据层和设备 UI 测试。

[在线体验](https://nemo-crypto.github.io/flutter-app/) · [抽卡业务示例](https://nemo-crypto.github.io/flutter-app/gacha/) · [测试与发布手册](docs/test.md)

## 第一次动手

1. 执行 `flutter run -d chrome`，新增一项任务、标记完成、刷新并核对已完成列表。然后用 `flutter test` 验证本地的现有测试。
2. 改用 Android 或 iOS 时，先运行 `flutter devices`，将输出的 ID 填给 `-d`。设备缺失时优先处理 `flutter doctor` 报告中的目标平台。

[Demo 操作手册](docs/demo.zh-CN.md)

### 验证任务保存与过滤

运行 `flutter test test/persisted_task_repository_test.dart`，再从浏览器新增一项任务并切换完成状态，刷新后检查完成列表。

存储测试和浏览器操作分别提供两份证据。页面起不来时先用 `flutter --version` 核对 SDK。 [查看相关代码或说明](test/persisted_task_repository_test.dart)

## 移动端案例

| 要体验的能力 | 入口 | 运行方式 |
| --- | --- | --- |
| 现货与永续行情、K 线及自选 | Flutter → Markets | [行情 Demo 操作手册](docs/markets.zh-CN.md) |
| 金额精度、交易复核、拒签与超时查单 | Flutter → Components → Transfer lab | `flutter run -d chrome` |
| 离线签名、改动金额验签失败、跨进程恢复 | [React Native 钱包](mobile/src/Transfer.tsx) | 在 `mobile/` 执行 `npm ci` 后运行 `npm run ios` 或 `npm run android` |
| 原生省电模式、离线消息、语音权限、双向 WebView | [操作手册与测试矩阵](mobile/README.md) | 同一 React Native 示例的其余标签页 |

两个客户端独立运行。所有交易均为本地演示，不能连接主网或处理真实资金。原 Flutter 启动入口、任务数据和抽卡示例保持独立。

### iPhone 模拟器实测

| 交易复核 | 离线消息 | 听众入房 | 只读 WebView |
| --- | --- | --- | --- |
| ![交易复核](mobile/screens/wallet.png) | ![离线消息](mobile/screens/messages.png) | ![语音房](mobile/screens/room.png) | ![网页读取费率](mobile/screens/webview.png) |

## 从零开始

- Flutter **3.50.1**，版本记录在 [`.flutter-version`](.flutter-version)
- Android 使用 JDK 17、Android SDK 36 和 NDK 28.2.13676358，支持 Android 7.0 / API 24 及以上
- iOS 使用 macOS、Xcode 和 iOS Simulator，支持 iOS 15 及以上

先安装 Git 和上面指定的 Flutter SDK，并把该版本的 `bin` 加到 PATH。运行 `flutter --version`，确认终端使用 Flutter 3.50.1 和 Dart 3.14.0。如果仍显示 Dart 3.13.x，在 macOS 或 Linux 上可用 `command -v flutter` 确认当前命令指向哪个 SDK。第一次体验可以先用 Chrome，在装好 Android Studio 或 Xcode 后再切换到设备。 [Flutter 安装指南](https://docs.flutter.dev/install)

```bash
git clone https://github.com/nemo-crypto/flutter-app.git
cd flutter-app
flutter doctor -v
flutter pub get --enforce-lockfile
flutter devices
flutter run -d chrome
```

切换到模拟器或设备时运行 `flutter run -d <device-id>`，将 `<device-id>` 替换为 `flutter devices` 列出的 ID。Android 环境首次配置时按 `flutter doctor` 的提示完成 SDK 许可证确认。

默认进入任务示例。可以新增任务、标记完成、通过平台原生样式的弹窗清除已完成任务。**Components** 展示按钮、表单反馈、加载、空状态、错误重试和动画。**Settings** 可切换浅色、深色或跟随系统。默认入口将任务保存在当前设备或浏览器。可以按全部、进行中和已完成筛选，查看完成进度，刷新后继续。主题选择应用于当前会话。 [Demo 操作手册](docs/demo.zh-CN.md)

## 拿来开发自己的 App

| 路径 | 职责 |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) | 默认启动入口 |
| [`lib/app/starter_app.dart`](lib/app/starter_app.dart) | 应用装配、主题和自适应导航 |
| [`lib/ui/`](lib/ui/) | 可复用主题、间距、页面容器、反馈状态、平台弹窗和动效 |
| [`lib/features/tasks/`](lib/features/tasks/) | Repository、Controller 和页面的完整例子 |
| [`lib/core/network/`](lib/core/network/) | 可选的 JSON HTTP 适配，抽卡示例演示真实 API 接入 |
| [`integration_test/`](integration_test/) | 在模拟器和设备上运行的用户流程 |

添加一个业务功能时，可参考 `tasks/`。页面渲染状态并发送操作，Controller 处理请求、重复操作和失败状态，Repository 负责读取和更新数据。替换 `StarterApp.taskRepository` 可在 Widget 测试注入假数据，默认入口接入设备本地存储，发布自己的业务时可以替换为生产 API。

手机使用底部导航，宽度达到 720 逻辑像素时改用侧栏。UI 库提供安全区布局、键盘焦点管理、滚动表单、系统主题和减少动态效果支持。业务异步状态由 Controller 决定，动画仅用于展示。

准备发行自己的 App 时，更换 Android `applicationId`、iOS Bundle Identifier、App 图标与系统显示名。工程当前使用 `com.example.flutterstarter` 作为示例标识。[平台配置位置和签名步骤](docs/test.md)

## 运行抽卡示例

```bash
flutter run -d <device-id> --target lib/demo.dart
```

默认使用 Mock。开发真实后端时使用 `--dart-define=USE_MOCK_API=false` 和 `--dart-define=API_BASE_URL=https://api.example.com`。API 地址属于公开客户端配置。[示例架构](docs/project-structure.zh-CN.md) · [接口约定](docs/backend-api-contract.zh-CN.md)

## 自动化

提交 PR 后，GitHub Actions 检查格式及静态分析，运行单元和 Widget 测试，再在 Android Emulator 与 iOS Simulator 上验证任务和抽卡流程。通过后可下载 Android Debug APK、iOS Simulator App 和覆盖率报告。Web 模板和抽卡示例通过 GitHub Pages 工作流发布。可手动触发 Android 签名 AAB 构建。[设备测试与构建发布](docs/test.md)
