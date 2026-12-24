-- Fury's Performance Toolset Finds what slows your game. This addon's code was written with the
-- assistance of an AI coding assistant (Claude by Anthropic), working from my designs and
-- instructions. License: PolyForm Noncommercial 1.0.0.

FurysPerformanceToolset = {}
local PT = FurysPerformanceToolset

PT.name    = "FurysPerformanceToolset"
PT.title   = "Fury's Performance Toolset"
PT.version = "2026.12.24.02"

PT.MAX_RUNS = 10

local defaults = {
    welcomed = false,
    recordSeconds = 60,    -- the Record button records this long
    recordLogin = false,   -- one time: record the next login or reload, then this turns itself off
    loginSeconds = 60,     -- how long after you arrive a login recording goes on
    view = "addons",       -- the window's view: addons, functions, seconds, load
    runId = nil,           -- the run shown (its time); nil = the newest
    compareId = 0,         -- the run beside it in the Addons view; 0 = none
    addonFilter = "all",   -- the Functions view: one addon's functions, or all
    sort = {},             -- per view: { col =, desc = }
    runs = {},             -- newest first, PT.MAX_RUNS at most
}
PT.defaults = defaults

local sv
function PT.SV() return sv end

function PT.Msg(text) PT.Theme.Chat(text) end

-- Milliseconds with one decimal under 100, whole above (the game's decimal mark).
function PT.Ms(ms)
    ms = ms or 0
    if ms < 100 then return PT.Theme.Fmt("%.1f ms", ms) end
    return PT.Theme.Num(zo_round(ms)) .. " ms"
end

-- Seconds with one decimal.
function PT.Sec(ms) return PT.Theme.Fmt("%.1f s", (ms or 0) / 1000) end

-- True for Fury's own addons (drawn in violet).
function PT.IsFury(folder)
    folder = folder or ""
    return folder:find("^Furys") ~= nil or folder == "LibFury"
end

-- Slash commands: /fperf, and /furyperf.
local function Help()
    PT.Msg(string.format(GetString(SI_LIBFURY_W_N_VN_COMMANDS_2), PT.title, PT.version))
    for _, id in ipairs({ SI_FURYSPERFORMANCETOOLSET_HELP_MAIN, SI_FURYSPERFORMANCETOOLSET_HELP_RECORD,
        SI_FURYSPERFORMANCETOOLSET_HELP_STOP, SI_FURYSPERFORMANCETOOLSET_HELP_LOGIN,
        SI_FURYSPERFORMANCETOOLSET_HELP_START, SI_FURYSPERFORMANCETOOLSET_HELP_SETTINGS }) do
        PT.Msg(GetString(id))
    end
end

local function Slash(args)
    local first, rest = string.match(args or "", "^%s*(%S*)%s*(.-)%s*$")
    local cmd = zo_strlower(first or "")
    if cmd == "" then
        PT.ShowWindow()
    elseif cmd == "record" then
        PT.Rec.Start(tonumber(rest) or sv.recordSeconds, "manual")
    elseif cmd == "stop" then
        PT.Rec.Stop()
    elseif cmd == "login" or cmd == "reload" then
        PT.RecordReload()
    elseif cmd == "start" or cmd == "guide" then
        PT.ShowGuide()
    elseif cmd == "settings" then
        PT.OpenSettings()
    elseif PT.Theme.SlashWord(cmd) then
        return
    else
        Help()
    end
end

-- The keybind: record with the Record button's length, or stop a recording.
function PT.RecordOrStop()
    if PT.Rec.State() == "recording" then PT.Rec.Stop() else PT.Rec.Start(sv.recordSeconds, "manual") end
end

function PT.SetRecordLogin(on)
    sv.recordLogin = on == true
end

-- "Record a reload": turns on "Record my next login" and offers the reload (never without asking).
function PT.RecordReload()
    PT.Theme.Confirm(GetString(SI_FURYSPERFORMANCETOOLSET_RELOAD_TITLE), GetString(SI_FURYSPERFORMANCETOOLSET_RELOAD_TEXT),
        GetString(SI_FURYSPERFORMANCETOOLSET_RELOAD_YES), function()
            PT.SetRecordLogin(true)
            ReloadUI("ingame")
        end)
end

-- The load stopwatch of a login recording. Every addon that loads after this one gets the time
-- since the addon before it: its own files plus the start-up work just before it. No recorder runs
-- during the load. The recording itself starts when you arrive.
local load

local function OnAnyAddOnLoaded(_, name)
    if name == PT.name then return end
    local now = GetGameTimeMilliseconds()
    load.addons[#load.addons + 1] = { k = name, ms = now - load.last }
    load.last = now
end

local function OnPlayerActivated()
    EVENT_MANAGER:UnregisterForEvent(PT.name, EVENT_PLAYER_ACTIVATED)
    if load then
        EVENT_MANAGER:UnregisterForEvent(PT.name .. "Load", EVENT_ADD_ON_LOADED)
        local now = GetGameTimeMilliseconds()
        load.rest = now - load.last     -- the game's own work from the last addon to the world
        load.total = now - load.start
        load.last, load.start = nil, nil
        PT.Rec.Start(sv.loginSeconds, "login", load)
        load = nil
    end
    PT.Theme.Welcome(sv, "welcomed", GetString(SI_FURYSPERFORMANCETOOLSET_WELCOME))
end

local function OnAddOnLoaded(_, name)
    if name ~= PT.name then return end
    EVENT_MANAGER:UnregisterForEvent(PT.name, EVENT_ADD_ON_LOADED)
    sv = PT.Theme.SavedVars("FurysPerformanceToolset_SV")
    for key, value in pairs(defaults) do
        if sv[key] == nil then
            if type(value) == "table" then sv[key] = {} else sv[key] = value end
        end
    end
    if sv.recordLogin then
        PT.SetRecordLogin(false)   -- one time only: the next login is a normal one again
        local now = GetGameTimeMilliseconds()
        load = { start = now, last = now, addons = {} }
        EVENT_MANAGER:RegisterForEvent(PT.name .. "Load", EVENT_ADD_ON_LOADED, OnAnyAddOnLoaded)
    end

    PT.InitSettings()
    PT.Theme.Slash(Slash, "/furyperf", "/fperf")
    EVENT_MANAGER:RegisterForEvent(PT.name, EVENT_PLAYER_ACTIVATED, OnPlayerActivated)
end

EVENT_MANAGER:RegisterForEvent(PT.name, EVENT_ADD_ON_LOADED, OnAddOnLoaded)
