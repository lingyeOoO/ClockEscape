# 钟楼密室逃脱

《撤展前夜》，版本 2.1.0。明早，印刷厂就要把旧馆藏卡上的“汛夜，机件损坏”印上新展签。馆员许禾递给负责交接的你一把钥匙。她当时在下街，记得很清楚：钟停以后，她还听见了四声。你只有这次夜班去查清当时发生了什么。

[从接钥匙到次日展签的实际录屏](docs/media/walkthrough.mp4) · [软件需求说明书](docs/requirements.md) · [系统架构](docs/media/architecture.png) · [分支流程](docs/media/flow.png) · [实测与恢复记录（含结局）](docs/runtime-evidence.md) · [逐版更新日志](CHANGELOG.md)

| 许禾的委托 | 点击门厅原画调查 | 抽屉里的饭盒 |
|:---:|:---:|:---:|
| <img src="docs/media/story-commission.jpg" width="200" alt="拆展前的委托"> | <img src="docs/media/story-foyer.jpg" width="200" alt="钟楼门厅的可调查原画"> | <img src="docs/media/story-drawer.jpg" width="200" alt="木抽屉中的饭盒和镂空描片"> |
| 未拆的家书 | 两半工单碰头 | 随证据补全的手记 |
| <img src="docs/media/story-letter-sealed.jpg" width="200" alt="写着小满亲启的信封"> | <img src="docs/media/story-interview.jpg" width="200" alt="在共鸣室与许禾约定记录方式"> | <img src="docs/media/story-journal.jpg" width="200" alt="调查手记中已有的现场证据"> |

## 试玩

点击原画调查。鼠标靠近会勾亮物件并显示名称，手机直接点按。点「放大观察」可横向拖动，点「还原全景」回到总览。「手记」保存已读线索，末尾的「辅助 · 文字调查」可按需展开。提灯切换照明，每道机关另有三级可选提示。

| 房间 | 要做的事 |
|---|---|
| 钟楼门厅 | 自选先接通九宫线路，或将展签、抽屉里的物品在背包拼合，再打开密码展柜。 |
| 机芯室 → 配重井 | 校准会相互带动的齿轮。用工作台的空载零偏修正井壁铭牌的读数，挑选并安排三个不同砝码，平衡后从右侧取井谱。 |
| 档案室 → 星图室 | 按值班时刻排列纸带。结合叠片顺序、星图和三项方位修正定位三环，合光后取走星谱卷。 |
| 共鸣室 | 在总谱处拼出两半旧工单，决定怎样记录许禾的口述。先开的门决定哪份谱领奏，正确试奏可取得打孔卡。 |
| 校时中枢 | 转动检具，令三项读数同时吻合，再到检修门背找原始存根。用物证判断为何停钟；选错会得到可以回头检查的反证。 |
| 钟面层 | 带工单下楼复核、原封寄回家书、依据信中允诺公开署名，或另装报时轮触发四声钟。回执写出次日的展签、收信人或听钟人的遭遇。 |

八道主线机关之后还要查明停钟的原因，报时结局另外需要第九道机关。三种票面改变展教检具的读数与试奏码，原件记载的历史时刻一致。证人的口述可具名、匿名或留白，馆方对钟匠署名的处理是另一个独立选择。三个槽分别保存。四室旧顶层续档回门厅，2.0 已到顶层的续档回到中枢存根处，已通关旧回执仍可原样查看。

## 在 DevEco Studio 运行

开发环境为 Windows、DevEco Studio 5.0.13.240、HarmonyOS 5.0.5 / API 17、ArkTS、ArkUI Stage 与 ArkData Preferences。应用离线运行。

1. 完整解压工程包。在 DevEco Studio 里点 **Open**，选包含 `AppScope`、`entry`、`build-profile.json5` 的 **ClockEscape** 文件夹，等待项目同步。
2. 用手机模拟器时，在 **Device Manager** 启动 API 17 或以上的 HarmonyOS 手机模拟器。看到系统桌面后，选 `entry` 和该设备，点绿色 **Run ▶**。
3. Windows 也可在模拟器已经开机时双击工程内的 **run-emulator.cmd**。它查找 DevEco 的 HDC，只选择手机模拟器，覆盖安装本应用并启动。仓库新检出时先 Build Hap(s)；交付 ZIP 已附 `build-artifact/entry-default-unsigned.hap`。如果机器自定义了 SDK 路径，可运行 `run-emulator.ps1 -HdcPath "你的hdc.exe路径"`。检测到多台时可传 `-Target` 指定。
4. 用页面预览器时，打开 `entry/src/main/ets/pages/Index.ets`，在右侧点 **Previewer**。真机调试请在 DevEco 中使用个人调试签名。本工程包名为 `com.fieldnotes.clockescape`，与《莓田夜班》可并存。

## 代码与验证

| 位置 | 实现 |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | 探索、地图、背包、手记、结局和存档导航 |
| `components/RoomScene.ets`、`domain/SceneHit.ets` | 全景、放大平移、鼠标与触屏的轮廓命中 |
| `components/ObjectDetail.ets`、`components/PuzzleStation.ets` | 原画局部和四种新增机关的操作界面 |
| `domain/Catalog.ets`、`domain/Instruments.ets`、`domain/Game.ets` | 票面、物件、观测值、解题约束、两线汇合与结局 |
| `domain/Story.ets` | 只显示当前槽已取得的证据，将口述许可、来信状态和结局转成对应的回执与后日谈 |
| `domain/Store.ets`、`data/PreferencesPort.ets` | 三槽存档、旧版迁移、校验与原生写盘 |

在工程目录使用 Node.js 24 运行 `node --disable-warning=ExperimentalWarning tests/run.cjs`。30 项测试通过。三种票面、两种先行分支和四种结局的 24 种组合均可通关和读回。另测证据显隐、口述许可、误判的反证、三种检具与同一史实时刻、四种后日谈和两代旧档迁移。[测试原始输出](docs/test-results.txt)

## Git 历史

仓库账号为 [lingyeOoO](https://github.com/lingyeOoO)，项目地址为 [lingyeOoO/ClockEscape](https://github.com/lingyeOoO/ClockEscape)。[更新日志](CHANGELOG.md)按原始提交列出每次修改。想试玩四室版、八室机关版或完整剧情版，可分别打开 [rev-05](https://github.com/lingyeOoO/ClockEscape/tree/rev-05)、[rev-09](https://github.com/lingyeOoO/ClockEscape/tree/rev-09) 和 [rev-12](https://github.com/lingyeOoO/ClockEscape/tree/rev-12)。

交付包内附开发阶段的提交历史 `ClockEscape-history.bundle`，可用 `git clone ClockEscape-history.bundle ClockEscapeWork` 还原。工程基线的提交署名 Codex。
