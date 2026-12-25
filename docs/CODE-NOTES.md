# Fury's Performance Toolset: code notes

Longer explanations of how the code works. They used to sit in the code as comments;
the code keeps a short line and the full text lives here. Grouped by file, in file order.

## FurysPerformanceToolset.lua

Above `FurysPerformanceToolset = {}`:

```text
Fury's Performance Toolset
Finds what slows your game. It records the game's own script profiler (the same recorder every
addon may use), then counts the records in game, a slice per frame: time per addon, per
function and per second. The raw records are never saved, so the saved file stays small, and
nothing needs an export, a reload or a viewer outside the game.

  Recorder.lua   start and stop the game's recorder, count the records, keep the last 10 runs
  Window.lua     the window: Addons, Functions and Seconds views, Export
  Settings.lua   the settings page and the Start here guide (five steps in LibFury's guide window)

Inspired by ESO Profiler by sirinsidiator and votan. No code of it is used here: this addon
talks to the game's recorder directly (StartScriptProfiler and friends).

This addon's code was written with the assistance of an AI coding assistant (Claude by
Anthropic), working from my designs and instructions. License: PolyForm Noncommercial 1.0.0.
```

Above `local LOAD_SWITCH = "StartLuaProfilingOnUILoad"`:

```text
A login recording used to start when
this addon loaded, so LibFury and every addon that loads earlier were missing from the load
part. The game has its own switch that starts its recorder at the very start of the next UI
load (the setting "StartLuaProfilingOnUILoad"). "Record my next login or reload" now sets it,
and the load after that takes the running recording over instead of starting one. The switch
is put back to off as soon as that load begins, so it never stays on.
```

## Recorder.lua

Above `local PT = FurysPerformanceToolset`:

```text
Fury's Performance Toolset - the recorder.

Recording: the game's own script profiler (StartScriptProfiler / StopScriptProfiler). While it
runs, a tiny update runs every frame, so every frame holds at least one record and the frames
can be counted for the frame rate.

Counting: after the recorder stops, the records are read a slice per frame (never more than
BUDGET_MS of work in one frame, so nothing freezes). Each record has a start, an end and the
record that called it. A record's own time is its time minus the time of the records it called.
  Own time        the own time of an addon's Lua functions (from the file's folder)
  With game calls its own time plus the own time of everything it called: the game's functions,
                  the game UI code it called and the garbage collection it set off
  Game UI         the game's own Lua that no addon called
  Lua garbage collection   collection steps that no addon's code set off
Every record's own time lands in exactly one "With game calls", so those add up to the total.
Nothing raw is kept: one run is every addon, the top functions and one row per second.
```

Above `local sRec, sKind, sData, sOwner, sOwn = {}, {}, {}, {}, {}`:

```text
A big frame is read
as a stream: one pass with a small stack of the calls that are still open, so nothing of the
frame is held and it can pause after any record. A record's own time is known when it leaves
the stack. This needs a caller to come before the calls it made; the first records of the
frame are checked for that, and if it does not hold the frame is cut as before and the run
says so.
```

## Window.lua

Above `local PT = FurysPerformanceToolset`:

```text
Fury's Performance Toolset - the window (/fperf).

  [glyph] Fury's Performance Toolset v..  [Start here]               [gear] [X]
  Recorded   Lua work   Fury addons   Worst second
  [View ▼] [Run ▼] [Compare with ▼ | Addon ▼] [search]      [Record] [Record a reload] [Export]
  (Seconds view: a bar per second, its frame rate)
  the list: every header sorts; the open view, filters and sorting are remembered

Views: Addons (click a row for its functions), Functions, Seconds (hover a row or bar for the
busiest addons of that second). Export copies the open view with tabs between the columns.
```
