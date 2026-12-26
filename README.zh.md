# Fury's Performance Toolset

**已停用。** 本插件现已并入 [Fury's Quality of Life](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life)：其中的插件检查器具有相同的功能。本仓库仅作为历史保留，不再更新。

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | **简体中文**

**AI 说明：** 本插件的代码是在 AI 的协助下，按照我的设计和要求编写的。每个版本发布前，我都会用自己的角色在游戏中测试，并负责维护。

**在游戏里找出是什么让游戏变慢。**

录制一分钟的游戏或下一次登录，窗口会显示每个插件用了多少时间、哪些函数最慢，以及每一秒有多流畅。所有统计都在游戏内完成。不保存原始数据，所以存档文件很小，也不需要为导出而重载，更不需要游戏外的程序。

## 需要什么

你需要这些免费的库。在 Minion 中搜索并安装每一个。

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (43 或更新版本)。用于生成设置页面。
- [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.22.02 或更新版本)。包含所有 Fury 插件共用的外观、弹窗和设置窗口。
- [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 或更新版本)，作者 votan、Sharlikran 和 Dack。LibFury 需要它。

本插件为键盘和鼠标设计，没有为手柄模式制作或测试。

## 如何使用

1. 在聊天框输入 `/fperf` 并按回车。窗口会打开。
2. 点击 **录制**，照常游戏一分钟：打开你常用的窗口、战斗、制造。录制期间游戏会变慢。这是游戏自带的录制器造成的，不是本插件。
3. 录制停止后，它会每帧统计一点，然后显示结果。

如果登录后马上卡顿，点击 **录制重载**。它会先询问，然后重载界面。秒表会计时每个插件的加载用时，回到世界后开始录制，持续一分钟。或者打开 **Performance Toolset 设置 > 录制我的下一次登录**：它会在下一次登录或重载时做同样的事一次，之后自动关闭。加载过程中录制器保持关闭：插件很多时，它会让加载慢到服务器可能断开你的连接。

## 窗口

- **插件**：每个插件的自身时间、含游戏调用的时间、最忙的一秒，以及它在全部工作中的占比。点击插件可查看它最慢的函数。
- **函数**：本次录制中最慢的 200 个函数，附文件和行号。游戏函数列在调用它的插件名下。
- **秒**：每一秒的帧率、最长帧、Lua 工作、最忙的插件和最忙的函数。上方的图表显示同样的内容；将鼠标移到柱上可查看最忙的插件。登录录制会标出你到达的那一秒。
- **加载** (仅“录制重载”)：每个插件的加载用时 (用秒表计时)，以及你进入世界前游戏所用的其余加载时间。
- **对比** 把较早的录制放在这一次旁边，看看改动带来了什么变化。
- **导出** 将任何列表复制为文本，各列之间用制表符分隔。

保留你最近的 10 次录制。

## 命令

- `/fperf` 打开窗口
- `/fperf record [秒]` 立即录制 (不填数字为 60 秒，最多 300 秒)
- `/fperf stop` 提前停止录制
- `/fperf reload` 重载界面，计时每个插件的加载，然后录制之后的第一分钟
- `/fperf start` 打开“从这里开始”
- `/fperf settings` 打开设置

在“控制”中还有用于窗口和“录制 / 停止”的按键。

## 须知

- 时间是整次录制的总和，而录制时游戏比平时慢。请拿插件互相比较，不要和平时的帧率比较。
- 比本插件更早加载的插件 (主要是库) 不在“加载”列表中。

## 语言

英语、德语、法语、西班牙语、俄语、日语和简体中文。翻译为机器翻译，欢迎更好的措辞。

## 致谢

在游戏内查看插件性能的想法，很大程度上要归功于 sirinsidiator 和 votan 的 ESO Profiler。本插件没有使用它的任何代码，而是以自己的方式读取游戏自带的脚本分析器。

## 许可证

[PolyForm Noncommercial 1.0.0](LICENSE).

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
