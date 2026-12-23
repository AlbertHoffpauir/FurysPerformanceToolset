-- Fury's Performance Toolset - the settings page (Settings > Addons > Fury's Performance Toolset)
-- and the Start here page.

local PT = FurysPerformanceToolset

local panel

local function G(id) return GetString(id) end

local function Switch(field, name, tooltip)
    return { type = "checkbox", name = name, tooltip = tooltip,
             getFunc = function() return PT.SV()[field] end,
             setFunc = function(value) PT.SV()[field] = value end,
             default = PT.defaults[field] }
end

local function Slider(field, name, tooltip, low, high, step)
    return { type = "slider", name = name, tooltip = tooltip, min = low, max = high, step = step,
             getFunc = function() return PT.SV()[field] end,
             setFunc = function(value) PT.SV()[field] = value end,
             default = PT.defaults[field] }
end

local function Box(name, tip, controls)
    return { type = "submenu", name = name, controls = controls,
             tooltip = string.format("%s: %s", name, tip) }
end

function PT.InitSettings()
    local LAM = LibAddonMenu2
    panel = LAM:RegisterAddonPanel("FurysPerformanceToolset_Settings", {
        type = "panel",
        name = PT.title,
        displayName = "|c" .. PT.Theme.HEX.VIOLET .. PT.title .. "|r",
        author = "Furyous",
        version = PT.version,
        registerForRefresh = true,
        registerForDefaults = true,
    })
    PT.settingsPanel = panel

    local options = {
        { type = "description", text = G(SI_FURYSPERFORMANCETOOLSET_SETTINGS_INTRO) },
        { type = "button", name = G(SI_FURYSPERFORMANCETOOLSET_START_HERE), width = "half",
          tooltip = G(SI_FURYSPERFORMANCETOOLSET_START_HERE_TIP), func = function() PT.ShowGuide() end },
        { type = "button", name = G(SI_LIBFURY_W_OPEN_THE_WINDOW), width = "half",
          tooltip = G(SI_FURYSPERFORMANCETOOLSET_OPEN_TIP), func = function() PT.ShowWindow() end },

        Box(G(SI_FURYSPERFORMANCETOOLSET_BOX_LOGIN), G(SI_FURYSPERFORMANCETOOLSET_BOX_LOGIN_TIP), {
            { type = "checkbox", name = G(SI_FURYSPERFORMANCETOOLSET_RECORD_LOGIN), tooltip = G(SI_FURYSPERFORMANCETOOLSET_RECORD_LOGIN_TIP),
              getFunc = function() return PT.SV().recordLogin end,
              setFunc = function(value) PT.SetRecordLogin(value) end,
              default = PT.defaults.recordLogin },
            Slider("loginSeconds", G(SI_FURYSPERFORMANCETOOLSET_LOGIN_SECONDS), G(SI_FURYSPERFORMANCETOOLSET_LOGIN_SECONDS_TIP), 10, 180, 10),
            { type = "button", name = G(SI_FURYSPERFORMANCETOOLSET_RECORD_RELOAD), width = "full",
              tooltip = G(SI_FURYSPERFORMANCETOOLSET_RECORD_RELOAD_TIP), func = function() PT.RecordReload() end },
        }),

        Box(G(SI_FURYSPERFORMANCETOOLSET_BOX_RECORD), G(SI_FURYSPERFORMANCETOOLSET_BOX_RECORD_TIP), {
            Slider("recordSeconds", G(SI_FURYSPERFORMANCETOOLSET_RECORD_SECONDS), G(SI_FURYSPERFORMANCETOOLSET_RECORD_SECONDS_TIP), 10, PT.Rec.MAX_SECONDS, 10),
            { type = "button", name = G(SI_FURYSPERFORMANCETOOLSET_RECORD), width = "full",
              tooltip = G(SI_FURYSPERFORMANCETOOLSET_RECORD_TIP_PLAIN), func = function() PT.RecordOrStop() end },
        }),
    }
    for _, o in ipairs(PT.Theme.ChatOptions()) do options[#options + 1] = o end
    for _, o in ipairs(PT.Theme.ThemeOptions()) do options[#options + 1] = o end
    options = PT.Theme.Boxes(options)
    PT.Theme.MoreOptions(options)
    LAM:RegisterOptionControls("FurysPerformanceToolset_Settings", options)
    PT.Theme.StylePanel(panel)
end

function PT.OpenSettings()
    PT.HideGuide()
    LibAddonMenu2:OpenToPanel(panel)
end

------------------------------------------------------------------------------
-- Start here: one page on how the addon works (LibFury T.StartPage), /fperf start.
------------------------------------------------------------------------------
local SECTIONS = {
    { title = SI_FURYSPERFORMANCETOOLSET_GUIDE_1_TITLE, lines = { SI_FURYSPERFORMANCETOOLSET_GUIDE_1_A, SI_FURYSPERFORMANCETOOLSET_GUIDE_1_B } },
    { title = SI_FURYSPERFORMANCETOOLSET_GUIDE_2_TITLE, lines = { SI_FURYSPERFORMANCETOOLSET_GUIDE_2_A, SI_FURYSPERFORMANCETOOLSET_GUIDE_2_B } },
    { title = SI_FURYSPERFORMANCETOOLSET_GUIDE_3_TITLE, lines = { SI_FURYSPERFORMANCETOOLSET_GUIDE_3_A, SI_FURYSPERFORMANCETOOLSET_GUIDE_3_B,
        SI_FURYSPERFORMANCETOOLSET_GUIDE_3_C } },
    { title = SI_FURYSPERFORMANCETOOLSET_GUIDE_4_TITLE, lines = { SI_FURYSPERFORMANCETOOLSET_GUIDE_4_A } },
}

local guideReady = false
function PT.ShowGuide()
    local win = FurysPerformanceToolset_StartHere
    local T = PT.Theme
    local sections = {}
    for _, s in ipairs(SECTIONS) do
        local lines = {}
        for _, id in ipairs(s.lines) do lines[#lines + 1] = G(id) end
        sections[#sections + 1] = { title = G(s.title), lines = lines }
    end
    T.StartPage(win, G(SI_FURYSPERFORMANCETOOLSET_GUIDE_INTRO), sections)
    if not guideReady then
        guideReady = true
        T.SetTitle(win, PT.title, PT.version)
        local gear = T.Gear(win, win:GetNamedChild("Close"), PT.OpenSettings, G(SI_FURYSPERFORMANCETOOLSET_SETTINGS_TIP))
        T.TitleIcons(win, gear)
    end
end

function PT.HideGuide()
    SCENE_MANAGER:HideTopLevel(FurysPerformanceToolset_StartHere)
end
