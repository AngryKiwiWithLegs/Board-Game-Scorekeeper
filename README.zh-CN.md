# 桌游计分器

[English](README.md)

懂规则的桌游计分器，支持 iPhone 和 iPad。每一轮怎么结算、奖励分怎么加、剩余的牌怎么扣，都由它来算，不用再为算术争起来。

<p align="center">
  <img src="docs/images/home-zh.png" width="200" alt="首页，有一局没结束">
  <img src="docs/images/dice-zh.png" width="200" alt="点入五颗骰子后，每一格能得多少分">
  <img src="docs/images/tiles-zh.png" width="200" alt="数字牌，已结算两轮">
  <img src="docs/images/result-zh.png" width="200" alt="拼字的最终得分">
</p>

## 能记什么

| 游戏 | 它替你算什么 |
| --- | --- |
| **拼字** | 每回合得分、七张全部用完加 50 分、跳过，以及结束时剩余字母的加减。 |
| **五骰** | 点入掷出的五颗骰子，每个空格直接显示能得多少分。满 63 分加 35 分，之后每次五同加 100 分。 |
| **数字牌** | 选谁出完了，填其他人手里的剩牌，这一轮就结算好。牌堆空了没人出完也能算。 |
| **自定义** | 其他任何游戏，最高分赢或最低分赢都行，可以记 0 分和负分。 |

2 到 6 人。[完整计分规则](docs/scoring-rules.zh-CN.md)

## 在桌上

- **随手保存**：每记一笔就存下来，关掉 App 再打开，那一局还在。
- **都能改**：撤回上一笔，修改或删除之前任何一笔，也能重新打开已结束的对局，总分会跟着变。
- **并列就是并列**：同分的人名次相同。
- **再来一局**：点一下，人和规则不变。
- **中文和英文、浅色和深色**：跟随系统，或在设置里选。
- **设置**里还有对局时屏幕常亮、撒彩纸、清除所有对局、计分规则和版本号。

所有内容只留在这台设备上：不用注册，不联网，不追踪。

## 安装

App 没有上架 App Store，需要用 Xcode 16.2 或更高版本自己编译，设备或模拟器要 iOS 18.2 以上：

1. 克隆这个仓库，打开 `Board Game Scorekeeper.xcodeproj`。
2. 装到自己的设备上，要先在 Signing & Capabilities 里选你的团队。
3. 运行。

## 更多

- [更新记录](CHANGELOG.md)（英文）
- [参与开发](CONTRIBUTING.md)（英文）：代码结构、文案和测试
- [反馈问题或建议新游戏](https://github.com/AngryKiwiWithLegs/Board-Game-Scorekeeper/issues/new/choose)

## 许可证

[MIT](LICENSE)。独立开发，与任何桌游厂商无关。
