# Fury's Performance Toolset

**Retired.** This addon is now part of [Fury's Quality of Life](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life): its Addon checker does the same job. This repository stays as history and gets no more updates.

**English** | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**AI disclosure:** This addon's code was written with the assistance of AI, working from my designs and direction. I test every release in game on my own characters before it goes up, and I maintain it.

**Find out what slows your game down, inside the game.**

Record a minute of play, or your next login, and a window shows how much time each addon took, which functions were the slowest, and how smooth every second was. Everything is counted in game. Nothing raw is saved, so the saved file stays small and there is no export reload and no program to run outside the game.

## What you need

You need these free libraries. In Minion, search for each one and install it.

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (version 43 or newer). It makes the settings page.
- [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.22.02 or newer). It holds the look, pop-ups and settings windows that all Fury addons share.
- [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 or newer), by votan, Sharlikran and Dack. LibFury needs it.

The addon is made for keyboard and mouse. It is not built or tested for gamepad mode.

## How to use it

1. Type `/fperf` in chat and press Enter. The window opens.
2. Click **Record** and play as usual for a minute: open the windows you use, fight, craft. While it records, the game runs slower. That is the game's own recorder, not this addon.
3. When it stops, it counts what it saw a little each frame, then shows the result.

For lag right after you log in, click **Record a reload**. It asks first and reloads the UI. A stopwatch times how long each addon takes to load, and the recording starts once you are back in the world and runs for a minute. Or turn on **Performance Toolset settings > Record my next login**: it does the same for your next login or reload once, then turns itself off. The recorder stays off during the load itself: with many addons it slows the load so much that the server can drop you.

## The window

- **Addons**: each addon's own time, its time with the game calls it made, its busiest second and its share of all the work. Click an addon to see its slowest functions.
- **Functions**: the 200 slowest functions of the run, with file and line. Game functions are listed under the addon that called them.
- **Seconds**: frame rate, longest frame, Lua work, the busiest addon and the busiest function of every second. The chart on top shows the same; hover a bar for the busiest addons. A login run marks the second you arrived.
- **Load** (Record a reload only): how long each addon took to load, timed with a stopwatch, and the rest of the load the game spent until you were in the world.
- **Compare with** puts an older run beside this one, so you can see what a change did.
- **Export** copies any list as text, with tabs between the columns.

Your last 10 runs are kept.

## Commands

- `/fperf` opens the window
- `/fperf record [seconds]` records now (60 seconds when no number is given, up to 300)
- `/fperf stop` stops a recording early
- `/fperf reload` reloads, times each addon's load, then records the first minute after it
- `/fperf start` opens Start here
- `/fperf settings` opens the settings

There are also keys for the window and for Record / stop under Controls.

## Good to know

- Times are for the whole recording, and the game runs slower while it records. Compare addons with each other, not with your usual frame rate.
- Addons that load before this one (mostly libraries) are not in the Load list.

## Languages

English, German, French, Spanish, Russian, Japanese and Simplified Chinese. The translations are machine translations. Better wording is welcome.

## Thanks

The idea of looking at addon performance inside the game owes a lot to ESO Profiler by sirinsidiator and votan. This addon uses none of its code. It reads the game's own script profiler in its own way.

## License

[PolyForm Noncommercial 1.0.0](LICENSE).

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
