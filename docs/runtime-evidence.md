# 构建、通关与断点恢复记录

## 构建记录

DevEco Studio 5.0.13.240 自带的 Hvigor、HarmonyOS 5.0.5 SDK（API 17）构建 entry。命令任务为 assembleHap。含物件轮廓高亮的 HAP 的 SHA-256 为 `4cbec7e228072ac9a20ac57acc7f61abd4c22bfbf01cb9a6b4699a8c416488e8`。

```text
> hvigor Finished :entry:default@CompileArkTS... after 3 s 477 ms
> hvigor Finished :entry:default@PackageHap... after 294 ms
> hvigor WARN: No signingConfig found for product default
> hvigor BUILD SUCCESSFUL in 7 s 488 ms
```

## 物件悬停与点按

在原生预览器发送鼠标移动和左键事件。指针移过门厅的抽屉、展签、展柜和线路盘时，每次仅出现相应物件的暖色轮廓和名称。移到门厅空处后，截图与悬停前逐字节相同；从钟面层的报时钟直接移出画面也恢复原图。单击线路盘打开转线页面，模拟手指直接点木抽屉可以取物。悬停与移开均未增加发现或提示计数。

| 鼠标靠近门厅线路盘 | 鼠标靠近档案室信封 | 鼠标靠近报时钟 |
|:---:|:---:|:---:|
| <img src="media/hover-panel.jpg" width="185" alt="线路盘的轮廓及名称"> | <img src="media/hover-envelope.jpg" width="185" alt="桌面上的信封泛出暖光"> | <img src="media/hover-bell.jpg" width="185" alt="钟体及钟舌的轮廓"> |

## 两条实际路线

[操作录屏](media/walkthrough.mp4)由 DevEco 原生动态预览器执行交付版 ArkUI 页面时采集。开头展示原画、物件悬停和移开，随后实际走通两条路线。分辨率为 540 × 1040，8 帧/秒。两个章节共 864 帧、108 秒，视频已完整解码检查。

| 入场票与槽位 | 操作 | 实际观察 |
|---|---|---|
| 赤陶票 / 3 | 先修复线路，整理纸带后返回机芯室修正最后一格刻度。将两个零件组装，输入短、长、长、短四拍 | 「整点再响」，0 条提示、1 次试错、11 项发现 |
| 黄铜票 / 3 新开一轮 | 先从展柜进入档案室，整理纸带、拆开来信，在钟面层登记作者 | 「找回署名」，0 条提示、0 次试错、8 项发现。原封寄回已锁定，既有收藏去重后为 2/4 |

录制使用第三个测试存档。第一、二槽保留此前的路线记录。验证时完整手机模拟器处于离线状态，实际操作与录屏均来自原生动态预览器。

## 关闭后恢复

第一次原生进程在门厅旋转底行左边一格，保留未完成线路后退出。第二次进程从首页继续，仍在同一物件，上次旋转结果保留。退出前与恢复后的 JPEG 字节一致，SHA-256 均为 `41ea56ad2f2f6873926ca9897f3d0b03a9bea441ce2a19f10b0a88588db492e1`。

| 结束前 | 重启后的首页 | 继续后的相同盘面 |
|:---:|:---:|:---:|
| <img src="media/restore-before.jpg" width="180" alt="退出前草稿"> | <img src="media/restore-home.jpg" width="180" alt="重启后仍可继续"> | <img src="media/restore-after.jpg" width="180" alt="新进程恢复的盘面"> |

[18 项测试原始输出](test-results.txt)涵盖原画轮廓命中、鼠标与触屏容差、空白区域、Mock 写失败、非法操作、坏档、异步并发、独立进程恢复和全部票面／结局组合。
