# Nemo Mobile Lab

这是与根目录 Flutter 应用并列的 React Native / TypeScript 客户端。使用 Expo 开发工具生成原生工程。Swift、Kotlin 代码保存在 [modules/device-power](modules/device-power)，修改原生模块后要重新编译。模拟钱包不收集助记词、私钥或真实账户。

### iPhone 模拟器实测

| 交易复核 | 离线消息 | 听众入房 | 只读 WebView |
| --- | --- | --- | --- |
| ![交易复核](screens/wallet.png) | ![离线消息](screens/messages.png) | ![语音房](screens/room.png) | ![网页读取费率](screens/webview.png) |

## 启动与验证

使用 Node 24 和 npm。Android 使用 JDK 17、平台 android-37.0、Build Tools 37.0.0、NDK 27.1.12297006 和模拟器或 USB 调试设备。iOS 需 macOS、Xcode、CocoaPods 和模拟器。首次安装需联网下载原生依赖。

```sh
cd mobile
npm ci
npm run typecheck
npm test
npm run bundle
npm run android
# 或在 macOS 上运行
npm run ios
```

`npm run bundle` 导出两个 Hermes 包。只有原生构建才包含 DevicePower。Expo Go 中可能缺少原生模块，页面会显示“未加载电源模块”。不要直接修改自动生成的 android/ 和 ios/。原生配置改在 app.json，模块改在 modules/。请勿在原生编译期间重建工程。

## 现场演示

| 操作 | 预期结果 | 核心实现 |
| --- | --- | --- |
| 连接 Demo A → 允许查看 → 输入 25.00 | 显示 0.25 费用和 24.75 到账。授权查看与本次签名分开 | [Transfer](src/Transfer.tsx) |
| 输入 0.25、100.01、0.259 或 1e2 | 按钮不可用，不能隐式四舍五入 | [amount](src/core.ts) |
| 核对 → 成功 → 连点两次确认 | 只写一次待查记录。收据成功后清理 | [Wallet.sign](src/core.ts) |
| 核对 → 改动 1 分 → 签名 | 用原签名校验被改动的载荷，显示验签失败，不写订单 | [Ed25519](src/proof.ts) |
| 核对 → 拒签 | 不落盘、不发单。结束会话后可重试 | [状态测试](tests/core.test.mjs) |
| 等待签名时立刻切换账户或退到后台 | 原签名回调作废，重新授权 | [会话装配](App.tsx) |
| 核对 → 超时 → 等待“待查单” → 杀进程后重开 | 恢复原编号与金额，禁止再次提交。点查单模拟成功后清除记录 | [安全存储](App.tsx) |
| 消息 → 模拟断网 → 连发两条 → 恢复网络 → 分别重试 | 原编号更新，重复回执无副作用。切换标签保留，重启不保留 | [消息流](src/Stream.tsx) |
| 系统切换低电量模式后返回前台 | 支持该状态的设备显示节能标识，FlatList 窗口从 7 缩到 3 | [原生模块](modules/device-power) |
| 语音 → 听众 → 申请麦克风 → 拒绝或允许 → 断线重连 | 听众无需权限。拒绝后可去设置。重连恢复听众。离开销毁计时器 | [房间](src/Room.tsx) |
| 网页 → 查询费率 → 请求签名 → 重建页面 | 返回 sandbox 与 25 cents，签名被拦截，重建后旧 nonce 失效 | [网页桥](src/Browser.tsx) |
| 诊断 → 检查记录 | 只保留最近 30 次操作的状态和耗时。模拟等待包含在内，不能当网络性能数据 | [诊断](src/core.ts) |

## 架构与边界

**钱包。** 状态按连接、授权、复核、签名、查单、完成推进。金额用整数美分。每次签名由系统随机源产生一次性种子，签入版本、演示网络、币种、请求编号、账户、收款人、金额和手续费。签名演算实际执行，用户身份、广播、节点回执都为模拟。种子数组用完清零，无法保证清除 JS 引擎内部副本。真实接入应由外部钱包持有密钥，核对链、账户、目标合约、授权额度、有效期和签名域。服务端需以账户和请求编号幂等处理，按回执判断失败、确认和最终性。结果未明时禁止自动重发。

**持久化。** SecureStore 只保存待查编号、演示账户和金额。恢复记录损坏时暂停交易，不擅自清空。应用进入后台撤销普通授权，已提交的待查单继续保留。演示没有用户登录、链上余额或生产会话恢复。根目录 Flutter 示例只保留当前页面的余额和订单。

**WebView。** 内嵌静态页面不加载第三方脚本。CSP 禁止外链资源和表单。静态 HTML 使用通配 originWhitelist，把导航交给应用回调，避免 WebView 默认把未知 URL 交给外部应用。只接受本地基址及初始化空页，消息必须匹配固定基址、随机会话值、唯一序号和只读方法。每页最多受理 100 次，单包限制 512 个 JS 字符。网页可见 nonce，不能用作用户身份凭据。接入远程内容前必须重新评估来源及 iframe 隔离，不能直接复用此桥做资产操作。

**消息与语音。** 100 条种子数据、内存队列、手动断网和模拟发言用于测交互。200 条满载时优先淘汰已确认消息。没有 WebSocket 服务、跨设备同步、真实音频采集或 WebRTC。接入前先做两台真机的信令、入房凭据、TURN、音频路由、打断恢复和离房释放测试。

## 性能与发布检查

1. 在相同设备、相同构建类型上记录冷启动、连续滚动 60 秒、连续切换标签 30 次后的内存和掉帧。用 React Profiler 查看行组件提交，用 Instruments / Android Studio Profiler 区分 JS 计算与主线程阻塞。先记录基线再比较，避免用调试模式代表上线表现。
2. 弱网复现覆盖超时、重复 ACK、先断线后确认、授权中切号和后台重启。记录场景、设备、系统、版本和步骤。诊断页只在本机工作。接入崩溃服务时按版本上传 dSYM、mapping 和 JS source map，过滤地址、签名、令牌、消息及 WebView 原文，使用测试崩溃核对符号化。
3. [CI](../.github/workflows/mobile-lab.yml) 在相关改动时执行类型检查、测试、依赖审计和双端打包。手动触发额外编译 Android Debug 和 iOS Simulator，可在无发布密钥的情况下执行。
4. 上架前更换示例包名、图标、版本和签名配置。逐项核对隐私披露、麦克风使用说明、审核演示账号、无权限路径、支持链接和地区可用性。签名凭据只保存在受控发布环境。先走 TestFlight 和 Play 内测，验证升级与数据迁移后再分批发布。未集成生产钱包或商店发布凭据。

## iOS UI 回归

使用独立模拟器，先用 `npm run ios` 安装并启动本示例，保持 Metro 运行。保留默认模拟器签名以访问 Keychain。测试会在演示应用内产生和清除待查单，请使用干净的演示会话。需要 Ruby 的 xcodeproj gem。

```sh
xcrun simctl list devices booted
# Homebrew CocoaPods 环境若找不到 xcodeproj，可在当前终端执行下一行
export GEM_PATH="$(brew --prefix cocoapods)/libexec:$(gem env gempath)"
tests/ios/smoke.sh <模拟器UDID>
```

测试工程由脚本在临时目录创建，使用 XCUITest 直接操作已安装的 com.example.nemomobilelab。用例覆盖签名载荷变更、终止进程后查单、离线消息重试、听众断线重连和 WebView 双向响应。无需真实钱包、麦克风录音或生产服务。

## Android 回归与离线安装

选择专用模拟器，在新会话的钱包首页执行 `python3 tests/android_smoke.py emulator-5554`，替换为 `adb devices` 输出的模拟器编号。脚本只点击示例包内的控件，检查超时、查单、网页响应及签名拒绝。UI 文案使用中文，测试前关闭系统弹窗。

- 调试时若 Metro 对模拟器的 10.0.2.2 返回 403，可执行 `adb -s emulator-5554 reverse tcp:8081 tcp:8081`，在 React Native 开发者设置中将调试服务器改为 `localhost:8081` 后重新加载。无需对外开放开发服务器。
- Android WebView 可能传回不带尾斜杠的来源，iOS 可能传回完整基址。两者都做精确匹配，不接受其他端口、路径和子域。
- Debug 模板可能加入悬浮窗权限。发布前检查合并后的最终清单，不能只检查 app.json。

在 `mobile/` 下构建可离线运行的 arm64 演示包：

```sh
npx expo prebuild --platform android --no-install
cd android
NODE_ENV=production ./gradlew :app:assembleRelease -PreactNativeArchitectures=arm64-v8a
adb -s emulator-5554 install -r app/build/outputs/apk/release/app-release.apk
```

Expo 示例生成的 release 构建默认使用开发签名，此包仅供本地测试。上架需独立的签名配置和商店审核，不要把凭据或安装包提交进仓库。
