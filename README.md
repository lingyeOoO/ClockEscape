# 钟楼密室逃脱

八室版（2.0.0）。闭馆后，钟楼停在了没有人记得的那一分钟。玩家可以先修机芯，也可以先查档案。两条支线各留下一份谱带；先开启的门，会改变后来演奏的声部顺序。故事最后，钟匠的信可以原封寄回，也可以拆读并署名。

[八室实际操作录屏](docs/media/walkthrough.mp4) · [软件需求说明书](docs/requirements.md) · [系统架构](docs/media/architecture.png) · [分支流程](docs/media/flow.png) · [实测与恢复记录](docs/runtime-evidence.md)

| 门厅原画 | 放大和平移后的线路盘 | 配重井 |
|:---:|:---:|:---:|
| <img src="docs/media/foyer.jpg" width="200" alt="默认通过原画探索的钟楼门厅"> | <img src="docs/media/zoom.jpg" width="200" alt="放大后横向拖动，右墙线路盘高亮"> | <img src="docs/media/well.jpg" width="200" alt="石井、三臂秤及右侧谱匣"> |
| 星图室 | 共鸣室 | 校时中枢 |
| <img src="docs/media/observatory.jpg" width="200" alt="星位图、星环和星谱卷"> | <img src="docs/media/resonance.jpg" width="200" alt="总谱、音管、打孔机"> | <img src="docs/media/regulator.jpg" width="200" alt="校时图例、分针与铁门"> |

## 试玩

点击原画调查。鼠标靠近会勾亮物件并显示名称，手机直接点按。点「放大观察」可横向拖动，点「还原全景」回到总览。「手记」保存已读线索，末尾的「辅助 · 文字调查」可按需展开。提灯切换照明，每道机关另有三级可选提示。

| 房间 | 要做的事 |
|---|---|
| 钟楼门厅 | 自选先接通九宫线路，或将展签、抽屉里的物品在背包拼合，再打开密码展柜。 |
| 机芯室 → 配重井 | 校准会相互带动的齿轮。用工作台的空载零偏修正井壁铭牌的读数，挑选并安排三个不同砝码，平衡后从右侧取井谱。 |
| 档案室 → 星图室 | 按值班时刻排列纸带。结合叠片顺序、星图和三项方位修正定位三环，合光后取走星谱卷。 |
| 共鸣室 | 按总谱规定的读向交织两卷旋律。先开的检修门决定每对音由哪个声部领先，正确演奏后取五齿轮打孔卡。 |
| 校时中枢 | 找出与三份齿轮读数同时吻合的分钟。可以直接点击表盘，也可用微调键。 |
| 钟面层 | 八道主线机关完成后开放。楼梯、寄信与公开署名保留各自条件。把铜轴与音片装成报时轮，再敲对四拍可得第四种结局。 |

三套入场票更换数值、次序和节拍。三个独立存档逐步保存谜面和草稿。旧版的图纸、道具、选择与历史回执可以读回。此前停在钟面层的未完成存档回到门厅，已获得的材料仍在。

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
| `domain/Store.ets`、`data/PreferencesPort.ets` | 三槽存档、旧版迁移、校验与原生写盘 |

在工程目录使用 Node.js 24 运行 `node --disable-warning=ExperimentalWarning tests/run.cjs`。25 项测试通过。三种票面、两种先行分支和四种结局的 24 种组合均可通关和读回。四类新增机关的半成品都可恢复，三套配重和分钟题各有唯一解。[测试原始输出](docs/test-results.txt)

## Git 历史

交付包内附实际提交历史 `ClockEscape-history.bundle`，可用 `git clone ClockEscape-history.bundle ClockEscapeWork` 还原。工程基线的提交署名 Codex。课程要求个人以本人的 GitHub 账号提交实际开发变更，并在答案栏填写本人 GitHub 用户名与真实仓库地址。
