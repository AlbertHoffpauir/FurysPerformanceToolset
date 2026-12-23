-- Fury's Performance Toolset: its set of LibFury's shared helpers (the Fury Night look, pop-ups,
-- chat lines, settings pages, numbers and dates), as FurysPerformanceToolset.Theme.

local PT = FurysPerformanceToolset
LibFury:New({
    addon    = PT,
    chat     = "Performance Toolset",
    menuName = "Fury's Performance Toolset",
    icon     = "/esoui/art/chatwindow/chat_options_up.dds",
    open     = function() PT.ShowWindow() end,
    settings = function() PT.OpenSettings() end,
})
