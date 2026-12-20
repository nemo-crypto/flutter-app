# Demo 操作手册

按 [README](../README.md#从零开始) 启动，或打开 [线上预览](https://nemo-crypto.github.io/flutter-app/)。

| 场景 | 操作 | 预期结果 |
| --- | --- | --- |
| 表单验证 | 留空标题，点 Add task | 提示填写标题 |
| 新建与筛选 | 新增任务后点 Active，再标记完成并点 Completed | 任务按状态出现，完成数量随操作更新 |
| 保留进度 | 新增或完成任务后刷新页面 | 在同一个浏览器中可以看到之前的记录 |
| 清理完成项 | 点 Remove completed，先取消再确认 | 取消保留记录，确认仅移除已完成项 |
| 组件与反馈 | 打开 Components，切换 Loading、Empty 和 Error | 可以分别预览数据加载、空列表和失败重试 |
| 自适应与主题 | 在 Settings 切换深色，调整窗口宽度 | 宽屏为侧栏，窄屏为底部导航 |
| [加密行情](markets.zh-CN.md) | 打开 Markets，在 Spot 和 Perpetual 间切换，点交易对查看 K 线 | 现货和永续分别报价，永续展示标记价、指数价、资金费率与持仓量 |
| 抽卡示例 | 用 [抽卡入口](https://nemo-crypto.github.io/flutter-app/gacha/) 体验单抽、十连和收藏筛选 | 默认使用内置数据，可在本地切换为自有后端 |

如果清除了站点储存或设备应用数据，任务列表会回到初始样例。设备构建、签名与部署步骤见 [测试与发布](test.md)。
