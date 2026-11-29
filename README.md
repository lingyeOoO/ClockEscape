# 钟楼密室逃脱

一座闭馆后的钟楼博物馆，四间可探索的展室，一封等待处理的旧信。探索者可以先接通线路盘进入机芯室，也可以从展签和抽屉取得道具，拼合线索进入档案室。俯身查看哪件物品、是否拆信、是否走完两条路线，都会影响能从钟面层领取哪份回执。

**实际运行录屏**　[观看鼠标探索和两条通关路线](docs/media/walkthrough.mp4)

**课程材料**　[软件需求说明书](docs/requirements.md) · [系统架构](docs/media/architecture.png) · [分支流程](docs/media/flow.png) · [测试原始输出](docs/test-results.txt) · [构建与恢复实测](docs/runtime-evidence.md)

| 鼠标移到空处 | 鼠标靠近木抽屉 | 鼠标移到玻璃展柜 |
|:---:|:---:|:---:|
| <img src="docs/media/foyer.jpg" width="206" alt="门厅原画，没有覆盖标记"> | <img src="docs/media/hover-drawer.jpg" width="206" alt="抽屉的外轮廓亮起，出现木抽屉名称"> | <img src="docs/media/hover-cabinet.jpg" width="206" alt="玻璃展柜单独亮起"> |
| 叠合后的符号线索 | 拆信后的信件台 | 两轮后的结局收藏 |
| <img src="docs/media/craft.jpg" width="206" alt="背包内的解码叠片及符号次序"> | <img src="docs/media/mail.jpg" width="206" alt="拆信后原封寄回关闭，公开署名开放"> | <img src="docs/media/album.jpg" width="206" alt="两份已收藏的回执"> |

## 试玩

首次打开点「开始逃脱」。将鼠标移到原画中的物件附近，它的轮廓会泛出暖光，并显示名称。单击物件即可调查，移到空处提示就消失。触屏可直接点物件，下方「现场物件」也有同名入口。右上角「点亮提灯」能照亮暗处，再点一次恢复暗场。

- **门厅**　四个热点可以自由检查。线路盘按真实端口连通计算，转动方块后只有接到左侧入口的部分会亮；接到右侧出口后点「通电检验」。另一条路线要求把两件物品在背包中组合，再结合现场记录输入三位数字。
- **机芯室和档案室**　工作台上的目标值用于校准联动刻度；值班簿上的时间顺序用于排列纸带。档案柜打开后可以拿信，拆开蜡封前有二次确认。
- **钟面层**　完成任何一条支线即可到达。离场、原封寄回、登记署名和重启报时钟各有明确的前置条件。未提交结局时可用地图返回其他展室。
- **存档和重玩**　三槽独立，逐步保存房间、已看物件、机关草稿、提示和错误次数；全局结局去重。新开一轮按顺序发放三种入场票，改变符号、刻度、纸带顺序和四拍答案。五道题各有三级提示。

## 在 DevEco Studio 运行

开发环境为 Windows、DevEco Studio 5.0.13.240、HarmonyOS 5.0.5 / API 17、ArkTS、ArkUI Stage 与 ArkData Preferences。应用离线运行。

1. 完整解压工程包。在 DevEco Studio 里点 **Open**，选包含 `AppScope`、`entry`、`build-profile.json5` 的 **ClockEscape** 文件夹，等待项目同步。
2. 用手机模拟器时，在 **Device Manager** 启动 API 17 或以上的 HarmonyOS 手机模拟器。看到系统桌面后，选 `entry` 和该设备，点绿色 **Run ▶**。
3. Windows 也可在模拟器已经开机时双击工程内的 **run-emulator.cmd**。它查找 DevEco 的 HDC，只选择手机模拟器，覆盖安装本应用并启动。仓库新检出时先 Build Hap(s)；交付 ZIP 已附 `build-artifact/entry-default-unsigned.hap`。如果机器自定义了 SDK 路径，可运行 `run-emulator.ps1 -HdcPath "你的hdc.exe路径"`。检测到多台时可传 `-Target` 指定。
4. 用页面预览器时，打开 `entry/src/main/ets/pages/Index.ets`，在右侧点 **Previewer**。真机调试请在 DevEco 中使用个人调试签名。本工程包名为 `com.fieldnotes.clockescape`，与《莓田夜班》可并存。

## 代码与验证

| 位置 | 实现 |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | Navigation 页面、图上热点、道具合成、机关交互、进度状态和结局确认 |
| `entry/src/main/ets/components/Kit.ets` | 线路方块、页栏、动作行等复用组件 |
| `entry/src/main/ets/components/RoomScene.ets`、`domain/SceneHit.ets` | 在画面上定位鼠标和触点，沿命中物件的原画轮廓绘制高亮与名称 |
| `entry/src/main/ets/domain/Catalog.ets` | 房间、票面、线索、道具与结局目录 |
| `entry/src/main/ets/domain/Game.ets` | 光路搜索、刻度耦合、纸带与节拍校验、路线门槛 |
| `entry/src/main/ets/domain/Store.ets`、`data/PreferencesPort.ets` | 校验三槽存档、串行提交、原生写盘 |
| `tests/run.cjs`、`docs/` | 可复现测试、需求、图和真实运行素材 |

在工程目录使用 Node.js 24 运行 `node --disable-warning=ExperimentalWarning tests/run.cjs`。18 项测试全部通过，其中两项检查四幅原画的命中区域、鼠标与触屏的边缘容差和背景空白。三套票面和四个结局的 12 种组合均能到达、归档并恢复。录屏演示其中两条路线，来源为 DevEco 原生动态预览器。

## Git 历史

交付包内附实际提交历史 `ClockEscape-history.bundle`，可用 `git clone ClockEscape-history.bundle ClockEscapeWork` 还原。工程基线的提交署名 Codex。课程要求个人以本人的 GitHub 账号提交实际开发变更，并在答案栏填写本人 GitHub 用户名与真实仓库地址。
