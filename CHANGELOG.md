# Changelog

## 2026.12.25.01
- New **Start here** guide: 5 steps in plain words instead of one long page, with the Record button and the Seconds to record slider in it. Dots show where you are.

## 2026.12.24.03
- Tidier code, nothing you see changes: long lines are wrapped. The column headers get their mouse handlers from a template.

## 2026.12.24.02
- Fixed: the Seconds chart draws again (its second bar had the same name as the second row of buttons since 2026.12.24.01).

## 2026.12.24.01
- Record a reload no longer runs the recorder during the load. On a big setup the recorder slowed the load so much that the server dropped the connection (Error 303). Now a stopwatch times each addon's load, and the recording starts when you arrive. The times are in a new Load view.
- The window's drop-downs and search now sit on two rows. In the Functions view, the Addon drop-down used to cover the Record button.

## 2026.12.23.07
- Code tidy: four checks for functions that are always there removed. README: the ZeniMax disclaimer the Add-On Terms ask for. Nothing changes in game.

## 2026.12.23.06
- Code tidy only: long lines wrapped and crammed lines opened up. Line breaks only; the compiled code is the same. Nothing changes in game.

## 2026.12.23.05
- Nothing changes in game. The code that finds which addon owns each recorded call was moved into its own small function so it is easier to read.

## 2026.12.23.04
- Nothing changes in game. Code comments were shortened.

## 2026.12.23.03
- "Record my next login or reload" and "Record a reload" now record from the very start of the load, using the game's own start switch. LibFury and every addon that loads before this one are in the load part now. The switch is put back as soon as that load begins.

## 2026.12.23.02
- A frame with more than 150,000 records (the load frame of a login or reload recording, and the worst hitches) is now read in full. Before it was cut off without a word, so a login recording showed only part of the load. If a frame still has to be cut, chat says so.
- The result window no longer opens in the middle of a fight. It opens when the fight is over.

## 2026.12.23.01
- First build. Record a minute of play or a reload, counted in game: time per addon, the slowest functions, and frame rate per second with the busiest addon. Last 10 runs kept, Compare with, Export with tabs. One-shot "Record my next login" switch. All 7 languages.
