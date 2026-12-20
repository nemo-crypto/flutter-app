# 加密行情 Demo

默认 Flutter 应用里选择 **Markets**。手机使用底部导航，宽屏使用左侧导航。行情是固定编排的 Mock 数据，可在断网时使用。

```bash
flutter pub get --enforce-lockfile
flutter run -d chrome
```

手机或模拟器请先运行 `flutter devices`，再将 `chrome` 换成对应的设备 ID。

## 体验现货和永续

| 操作 | 预期结果 |
| --- | --- |
| 在 **Spot** 打开 BTC/USDT | 看最新价、24 小时涨跌、高低价、成交额和 K 线 |
| 切到 **Perpetual** 再打开 BTC/USDT | 同一个标的有独立合约报价，并多显示标记价、指数价、资金费率及名义持仓量 |
| 选 **1H**、**4H** 或 **1D** | 切换单根 K 线的时间跨度，共 32 根。悬停、点击或横向拖动图表查看对应时间和 OHLC |
| 搜索 `ETH`、`Ethereum` 或 `ETHUSDT` | 在当前市场匹配币种代码、名称或交易对 |
| 点双箭头更改排序 | 按 24 小时涨跌幅或名义成交额降序，默认按样例列表排序 |
| 在详情点星标，再点 **Watchlist** | 只显示当前市场的自选。现货与永续分别收藏，自选在当前应用会话中保留 |
| 点顶部右侧的下一帧按钮 | 模拟时钟前进一分钟，同时更新价格和图表。共有 12 个可复现快照，最后一帧后循环 |

所有价格、资金费率、时间和成交额均为演示数据。两个市场都以 USDT 报价，本模块只提供行情阅读交互。

## 代码入口

- [领域模型](../lib/features/markets/domain/market_models.dart) 定义市场身份、报价、OHLC 和永续字段。
- [Mock 数据源](../lib/features/markets/data/mock_market_repository.dart) 生成可重复的报价和 K 线。最后一根 K 线的收盘值与当前演示报价一致。
- [行情页面](../lib/features/markets/presentation/markets_page.dart) 管理筛选、排序、自选与页面导航。窄屏进入详情页，宽屏在列表旁展开详情。
- [详情](../lib/features/markets/presentation/market_detail.dart) 与 [K 线图](../lib/features/markets/presentation/market_chart.dart) 共用同一组行情模型。

```bash
flutter test test/markets_test.dart
```
