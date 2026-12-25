-- Fury's Performance Toolset - the settings page (Settings > Addons > Fury's Performance Toolset)
-- and the Start here guide.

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
            { type = "checkbox", name = G(SI_FURYSPERFORMANCETOOLSET_RECORD_LOGIN),
                tooltip = G(SI_FURYSPERFORMANCETOOLSET_RECORD_LOGIN_TIP),
              getFunc = function() return PT.SV().recordLogin end,
              setFunc = function(value) PT.SetRecordLogin(value) end,
              default = PT.defaults.recordLogin },
            Slider("loginSeconds", G(SI_FURYSPERFORMANCETOOLSET_LOGIN_SECONDS), G(SI_FURYSPERFORMANCETOOLSET_LOGIN_SECONDS_TIP), 10, 180,
                10),
            { type = "button", name = G(SI_FURYSPERFORMANCETOOLSET_RECORD_RELOAD), width = "full",
              tooltip = G(SI_FURYSPERFORMANCETOOLSET_RECORD_RELOAD_TIP), func = function() PT.RecordReload() end },
        }),

        Box(G(SI_FURYSPERFORMANCETOOLSET_BOX_RECORD), G(SI_FURYSPERFORMANCETOOLSET_BOX_RECORD_TIP), {
            Slider("recordSeconds", G(SI_FURYSPERFORMANCETOOLSET_RECORD_SECONDS), G(SI_FURYSPERFORMANCETOOLSET_RECORD_SECONDS_TIP), 10,
                PT.Rec.MAX_SECONDS, 10),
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

-- Start here: a short guide in LibFury's guide window, /fperf start.
local Guide   -- LibFury's guide parts; the theme is made after this file ran
local walk

local function StepWelcome()
    return Guide.Welcome(SI_FURYSPERFORMANCETOOLSET_SH1_TITLE, SI_FURYSPERFORMANCETOOLSET_SH1_IDEA, { SI_FURYSPERFORMANCETOOLSET_SH1_2_1,
        SI_FURYSPERFORMANCETOOLSET_SH1_2_2, SI_FURYSPERFORMANCETOOLSET_SH1_2_3 }, { Guide.Know(SI_FURYSPERFORMANCETOOLSET_SH1_3) })
end

local function StepRecord()
    local seconds = Slider("recordSeconds", G(SI_FURYSPERFORMANCETOOLSET_RECORD_SECONDS), G(SI_FURYSPERFORMANCETOOLSET_RECORD_SECONDS_TIP),
        10, PT.Rec.MAX_SECONDS, 10)
    seconds.hint = SI_FURYSPERFORMANCETOOLSET_SH2_2
    return { title = SI_FURYSPERFORMANCETOOLSET_RECORD, idea = SI_FURYSPERFORMANCETOOLSET_SH2_IDEA, controls = {
        { type = "button", name = G(SI_FURYSPERFORMANCETOOLSET_RECORD), hint = SI_FURYSPERFORMANCETOOLSET_SH2_1,
          tooltip = G(SI_FURYSPERFORMANCETOOLSET_RECORD_TIP_PLAIN), func = function() PT.RecordOrStop() end },
        seconds,
        Guide.Know(SI_FURYSPERFORMANCETOOLSET_SH2_3),
    } }
end

local function StepRead()
    return { title = SI_FURYSPERFORMANCETOOLSET_SH3_TITLE, idea = SI_FURYSPERFORMANCETOOLSET_SH3_IDEA, controls = {
        Guide.List(SI_FURYSPERFORMANCETOOLSET_SH3_1_1, SI_FURYSPERFORMANCETOOLSET_SH3_1_2, SI_FURYSPERFORMANCETOOLSET_SH3_1_3),
        { type = "button", name = G(SI_LIBFURY_W_OPEN_THE_WINDOW), hint = SI_FURYSPERFORMANCETOOLSET_SH3_2,
          tooltip = G(SI_FURYSPERFORMANCETOOLSET_OPEN_TIP), func = function() PT.ShowWindow() end },
    } }
end

local function StepCompare()
    return { title = SI_FURYSPERFORMANCETOOLSET_SH4_TITLE, idea = SI_FURYSPERFORMANCETOOLSET_SH4_IDEA, controls = {
        Guide.List(SI_FURYSPERFORMANCETOOLSET_SH4_1_1, SI_FURYSPERFORMANCETOOLSET_SH4_1_2, SI_FURYSPERFORMANCETOOLSET_SH4_1_3),
        Guide.Know(SI_FURYSPERFORMANCETOOLSET_SH4_2),
    } }
end

local function StepDone()
    return { title = SI_LIBFURY_W_YOURE_SET, idea = SI_FURYSPERFORMANCETOOLSET_SH5_IDEA, controls = {
        Guide.Remember(SI_FURYSPERFORMANCETOOLSET_SH5_1_1, SI_FURYSPERFORMANCETOOLSET_SH5_1_2, SI_FURYSPERFORMANCETOOLSET_SH5_1_3),
        { type = "button", name = G(SI_LIBFURY_W_OPEN_THE_WINDOW), width = "half", hint = SI_FURYSPERFORMANCETOOLSET_SH5_2,
          tooltip = G(SI_FURYSPERFORMANCETOOLSET_OPEN_TIP),
          func = function()
              PT.HideGuide()
              PT.ShowWindow()
          end },
        { type = "button", name = G(SI_LIBFURY_W_OPEN_SETTINGS), width = "half", hint = SI_FURYSPERFORMANCETOOLSET_SH5_3,
          tooltip = G(SI_FURYSPERFORMANCETOOLSET_SETTINGS_TIP), func = function() PT.OpenSettings() end },
    } }
end

function PT.ShowGuide()
    if not walk then
        Guide = PT.Theme.Guide
        walk = PT.Theme.SettingsWindow(nil, {
            title = string.format("%s: %s", PT.title, G(SI_FURYSPERFORMANCETOOLSET_START_HERE)), version = PT.version, dots = true,
            steps = { StepWelcome(), StepRecord(), StepRead(), StepCompare(), StepDone() },
        })
    end
    walk:Show(1)
end

function PT.HideGuide()
    if walk then walk:Hide() end
end
