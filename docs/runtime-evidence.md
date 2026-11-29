# 构建、通关与断点恢复记录

## 构建记录

DevEco Studio 5.0.13.240 自带的 Hvigor、HarmonyOS 5.0.5 SDK（API 17）构建 entry。命令任务为 assembleHap。最终 HAP 的 SHA-256 为 `def74080366a73d322d21f5756e26e84953f0ba41f37a4267325d32207df6d79`。

```text
> hvigor Finished :entry:default@CompileArkTS... after 11 s 656 ms
> hvigor Finished :entry:default@PackageHap... after 511 ms
> hvigor WARN: No signingConfig found for product default
> hvigor BUILD SUCCESSFUL in 28 s 292 ms
```

## 两条实际路线

[操作录屏](media/walkthrough.mp4)由 DevEco 原生动态预览器执行 ArkUI 页面时采集。录制时只保留操作及必要等待，两个章节均为真实应用运行画面。分辨率 540 × 1040，8 帧/秒，549 帧，共 68.625 秒，视频已完整解码检查。

| 入场票与槽位 | 操作 | 实际观察 |
|---|---|---|
| 黄铜票 / 1 | 转动九宫线路、校准机芯、组合描片和格纸、排序纸带，再将铜轴与打孔音片组装，在钟面层输入四拍 | 以「整点再响」交卷，0 条提示、0 次误判、11 项发现 |
| 青瓷票 / 2 | 先开玻璃展柜，按另一套时序整理纸带，确认拆开来信，前往信件台 | 原封寄回锁定并显示原因，登记署名开放；收到「找回署名」，全局收藏 2/4 |

第一章取自功能验证版；回归测试发现的底栏背包计数刷新和禁用按钮配色已在第二章及交付版修正。交付时未连接完整手机模拟器或真机。Windows 启动脚本附于工程，可在联网到本地 HDC 设备后验证安装与系统导航。

## 关闭后恢复

第一次原生进程在门厅旋转底行左边一格，保留未完成线路后退出。第二次进程从首页继续，仍在同一物件，上次旋转结果保留。退出前与恢复后的 JPEG 字节一致，SHA-256 均为 `41ea56ad2f2f6873926ca9897f3d0b03a9bea441ce2a19f10b0a88588db492e1`。

| 结束前 | 重启后的首页 | 继续后的相同盘面 |
|:---:|:---:|:---:|
| <img src="media/restore-before.jpg" width="180" alt="退出前草稿"> | <img src="media/restore-home.jpg" width="180" alt="重启后仍可继续"> | <img src="media/restore-after.jpg" width="180" alt="新进程恢复的盘面"> |

[16 项测试原始输出](test-results.txt)同时涵盖 Mock 写失败、非法操作、坏档、异步并发、独立进程文件恢复和全部票面／结局组合。
