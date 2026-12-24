-- Fury's Performance Toolset - the window (/fperf).

local PT = FurysPerformanceToolset
local R = PT.Rec

local NAME = "FurysPerformanceToolset_Window"
local W, H = 960, 700
local PAD = 24
local LIST_W = W - 2 * PAD
local ROW_H = 26
local CHART_H = 110
local MAX_BARS = R.MAX_SECONDS + 5
local STATUS_MS = 500
local ROW2 = 38             -- the second row of drop-downs pushes everything under it down

local win, list, empty, statusLabel, noteLabel, chart
local stats = {}
local heads = {}
local bars = {}
local chartParts = {}
local drops = {}
local buttons = {}
local search
local shownRows = {}        -- the rows of the open view, as shown (sorted, searched)
local cols = {}             -- the columns of the open view
local ticking = false

local function G(id) return GetString(id) end
local function F(id, ...) return string.format(GetString(id), ...) end

-- Columns of each view. id = the row's value; num = sorts high first; bar = a share bar.
local function Columns(view, comparing)
    if view == "functions" then
        return {
            { id = "n", title = G(SI_FURYSPERFORMANCETOOLSET_COL_FUNCTION), w = 440 },
            { id = "t", title = G(SI_FURYSPERFORMANCETOOLSET_COL_ADDON), w = 220 },
            { id = "calls", title = G(SI_FURYSPERFORMANCETOOLSET_COL_CALLS), w = 100, num = true },
            { id = "own", title = G(SI_FURYSPERFORMANCETOOLSET_COL_OWN), w = 140, num = true,
              tip = G(SI_FURYSPERFORMANCETOOLSET_COL_OWN_TIP) },
        }
    elseif view == "load" then
        return {
            { id = "t", title = G(SI_FURYSPERFORMANCETOOLSET_COL_ADDON), w = 440 },
            { id = "ms", title = G(SI_FURYSPERFORMANCETOOLSET_COL_LOAD), w = 180, num = true,
              tip = G(SI_FURYSPERFORMANCETOOLSET_COL_LOAD_TIP) },
            { id = "share", title = G(SI_FURYSPERFORMANCETOOLSET_COL_SHARE), w = 280, num = true, bar = true,
              tip = G(SI_FURYSPERFORMANCETOOLSET_COL_LOAD_SHARE_TIP) },
        }
    elseif view == "seconds" then
        return {
            { id = "s", title = G(SI_FURYSPERFORMANCETOOLSET_COL_SECOND), w = 90, num = true },
            { id = "fps", title = "FPS", w = 70, num = true, tip = G(SI_FURYSPERFORMANCETOOLSET_COL_FPS_TIP) },
            { id = "long", title = G(SI_FURYSPERFORMANCETOOLSET_COL_LONGEST), w = 130, num = true,
              tip = G(SI_FURYSPERFORMANCETOOLSET_COL_LONGEST_TIP) },
            { id = "lua", title = G(SI_FURYSPERFORMANCETOOLSET_COL_LUA), w = 110, num = true,
              tip = G(SI_FURYSPERFORMANCETOOLSET_COL_LUA_TIP) },
            { id = "a", title = G(SI_FURYSPERFORMANCETOOLSET_COL_BUSIEST_ADDON), w = 220 },
            { id = "fn", title = G(SI_FURYSPERFORMANCETOOLSET_COL_BUSIEST_FUNCTION), w = 190 },
        }
    end
    local c = {
        { id = "t", title = G(SI_FURYSPERFORMANCETOOLSET_COL_ADDON), w = 330 },
        { id = "own", title = G(SI_FURYSPERFORMANCETOOLSET_COL_OWN), w = 120, num = true,
          tip = G(SI_FURYSPERFORMANCETOOLSET_COL_OWN_TIP) },
        { id = "incl", title = G(SI_FURYSPERFORMANCETOOLSET_COL_INCL), w = 160, num = true,
          tip = G(SI_FURYSPERFORMANCETOOLSET_COL_INCL_TIP) },
    }
    if comparing then
        c[#c + 1] = { id = "before", title = G(SI_FURYSPERFORMANCETOOLSET_COL_BEFORE), w = 140, num = true,
                      tip = G(SI_FURYSPERFORMANCETOOLSET_COL_BEFORE_TIP) }
        c[#c + 1] = { id = "change", title = G(SI_FURYSPERFORMANCETOOLSET_COL_CHANGE), w = 140, num = true }
    else
        c[#c + 1] = { id = "bs", title = G(SI_FURYSPERFORMANCETOOLSET_COL_BUSIEST_SECOND), w = 140, num = true,
                      tip = G(SI_FURYSPERFORMANCETOOLSET_COL_BUSIEST_SECOND_TIP) }
        c[#c + 1] = { id = "share", title = G(SI_FURYSPERFORMANCETOOLSET_COL_SHARE), w = 140, num = true, bar = true,
                      tip = G(SI_FURYSPERFORMANCETOOLSET_COL_SHARE_TIP) }
    end
    return c
end

local DEFAULT_SORT = { addons = { col = "incl", desc = true }, functions = { col = "own", desc = true },
                       seconds = { col = "s", desc = false }, load = { col = "ms", desc = true } }

local function SortOf(view)
    local s = PT.SV().sort[view]
    if not s then
        local d = DEFAULT_SORT[view]
        s = { col = d.col, desc = d.desc }
        PT.SV().sort[view] = s
    end
    return s
end

-- Rows of each view. A row: cells (the shown texts, by column id), vals (how each sorts),
-- fury (drawn violet), and what a hover or click needs.
-- The view a run is shown in: the Load view only for a run that has load times.
local function ViewOf(run)
    local view = PT.SV().view
    if view == "load" and not run.load then return "addons" end
    return view
end

local function Title(run, key) return (run.titles and run.titles[key]) or key end

local function AddonRows(run, before)
    local T = PT.Theme
    local rows = {}
    local total = math.max(run.total or 0, 0.001)
    local scale = 1
    local beforeBy = {}
    if before then
        -- the compared run, scaled to this run's length so a longer run doesn't look worse
        scale = (run.seconds or 1) / math.max(before.seconds or 1, 1)
        for _, a in ipairs(before.addons) do beforeBy[a.k] = a.incl * scale end
    end
    for _, a in ipairs(run.addons) do
        local share = a.incl / total
        local row = { key = a.k, fury = PT.IsFury(a.k), share = share, cells = {}, vals = {} }
        row.cells.t, row.vals.t = a.t, a.t
        row.cells.own, row.vals.own = PT.Ms(a.own), a.own
        row.cells.incl, row.vals.incl = PT.Ms(a.incl), a.incl
        if before then
            local b = beforeBy[a.k]
            row.cells.before, row.vals.before = b and PT.Ms(b) or "-", b or -1
            local change = a.incl - (b or 0)
            row.cells.change = (change >= 0 and "+" or "-") .. PT.Ms(math.abs(change))
            row.vals.change = change
            row.changeColor = change > 0.5 and T.BAD or (change < -0.5 and T.GOOD or nil)
        else
            row.cells.bs, row.vals.bs = a.bs > 0 and F(SI_FURYSPERFORMANCETOOLSET_SECOND_N, a.bs) or "-", a.bs
            row.cells.share, row.vals.share = T.Fmt("%.1f%%", share * 100), share
        end
        rows[#rows + 1] = row
    end
    return rows
end

local function FunctionRows(run, filter)
    local rows = {}
    for _, f in ipairs(run.funcs) do
        if filter == "all" or filter == f.k then
            local row = { key = f.k, fury = PT.IsFury(f.k), cells = {}, vals = {} }
            row.cells.n, row.vals.n = f.n, f.n
            row.cells.t, row.vals.t = Title(run, f.k), Title(run, f.k)
            row.cells.calls, row.vals.calls = PT.Theme.Num(f.calls), f.calls
            row.cells.own, row.vals.own = PT.Ms(f.own), f.own
            row.tip = f.n
            rows[#rows + 1] = row
        end
    end
    return rows
end

-- The Load view: the load stopwatch of a Record a reload run, one row per addon it timed and one
-- for the rest of the load (the game's own work until you were in the world).
local function LoadRows(run)
    local T = PT.Theme
    local rows = {}
    local load = run.load
    local total = math.max(load.total or 0, 1)
    local function Add(key, title, ms)
        local share = ms / total
        local row = { key = key, fury = key and PT.IsFury(key), share = share, cells = {}, vals = {} }
        row.cells.t, row.vals.t = title, title
        row.cells.ms, row.vals.ms = PT.Ms(ms), ms
        row.cells.share, row.vals.share = T.Fmt("%.1f%%", share * 100), share
        rows[#rows + 1] = row
    end
    for _, a in ipairs(load.addons) do Add(a.k, Title(run, a.k), a.ms) end
    Add(nil, G(SI_FURYSPERFORMANCETOOLSET_LOAD_REST), load.rest or 0)
    return rows
end

-- What a second's hover tip says: its numbers and its busiest addons.
local function SecondTip(run, sec)
    local s = run.secs[sec]
    if not s then return nil end
    local lines = { F(SI_FURYSPERFORMANCETOOLSET_SECOND_TIP, sec, s.fps, PT.Ms(s.long), PT.Ms(s.lua)) }
    for _, top in ipairs(s.top or {}) do
        lines[#lines + 1] = string.format("%s: %s", Title(run, top.k), PT.Ms(top.ms))
    end
    if s.fn then lines[#lines + 1] = F(SI_FURYSPERFORMANCETOOLSET_SECOND_TIP_FN, s.fn) end
    if run.arrived == sec then lines[#lines + 1] = G(SI_FURYSPERFORMANCETOOLSET_YOU_ARRIVED) end
    return table.concat(lines, "\n")
end

local function SecondRows(run)
    local T = PT.Theme
    local rows = {}
    for sec, s in ipairs(run.secs) do
        local top = s.top and s.top[1]
        local row = { key = top and top.k, fury = top and PT.IsFury(top.k), sec = sec, cells = {}, vals = {} }
        row.cells.s, row.vals.s = F(SI_FURYSPERFORMANCETOOLSET_SECOND_N, sec), sec
        if run.arrived == sec then row.cells.s = row.cells.s .. " *" end
        row.cells.fps, row.vals.fps = tostring(s.fps), s.fps
        row.cells.long, row.vals.long = PT.Ms(s.long), s.long
        row.cells.lua, row.vals.lua = PT.Ms(s.lua), s.lua
        row.cells.a, row.vals.a = top and string.format("%s (%s)", Title(run, top.k), PT.Ms(top.ms)) or "-", top and top.ms or 0
        row.cells.fn, row.vals.fn = s.fn or "-", s.fn or ""
        row.fpsColor = s.fps < 30 and T.ORANGE or nil
        rows[#rows + 1] = row
    end
    return rows
end

-- The list
local function CellText(row, col) return row.cells[col.id] or "" end

local function SetupRow(control, data)
    local T = PT.Theme
    local row = data.row
    control.furyRow = row
    if not control.furyReady then
        control.furyReady = true
        T.Paint(control:GetNamedChild("Back"), T.STRIPE)
        T.Paint(control:GetNamedChild("Highlight"), T.HOVER)
        T.Paint(control:GetNamedChild("Bar"), T.VIOLET)
        control:GetNamedChild("Bar"):SetAlpha(0.45)
        for i = 1, 6 do control:GetNamedChild("C" .. i):SetFont(T.Font(LibFury.FONT_16)) end
    end
    control:SetWidth(LIST_W - 16)
    control:GetNamedChild("Back"):SetHidden(data.index % 2 == 0)
    control:GetNamedChild("Highlight"):SetHidden(true)
    local bar = control:GetNamedChild("Bar")
    bar:SetHidden(true)
    local x = 0
    for i = 1, 6 do
        local label = control:GetNamedChild("C" .. i)
        local col = cols[i]
        if col then
            label:SetHidden(false)
            label:ClearAnchors()
            label:SetAnchor(LEFT, control, LEFT, x + 6, 0)
            label:SetDimensions(col.w - 12, ROW_H)
            label:SetHorizontalAlignment(col.num and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT)
            label:SetText(CellText(row, col))
            local color = T.SUB
            if i == 1 and row.fury then
                color = T.VIOLET
            elseif row.fury then
                color = T.TEXT
            end
            if col.id == "change" and row.changeColor then color = row.changeColor end
            if col.id == "fps" and row.fpsColor then color = row.fpsColor end
            T.Paint(label, color)
            if col.bar and row.share then
                bar:SetHidden(false)
                bar:ClearAnchors()
                bar:SetAnchor(LEFT, control, LEFT, x + 6, 0)
                bar:SetDimensions(math.max(1, zo_round((col.w - 70) * math.min(1, row.share * 2))), 10)
                T.Paint(bar, row.fury and T.VIOLET or T.EDGE)
                bar:SetAlpha(row.fury and 0.55 or 0.9)
            end
            x = x + col.w
        else
            label:SetHidden(true)
        end
    end
end

function PT.RowEnter(control)
    control:GetNamedChild("Highlight"):SetHidden(false)
    local row = control.furyRow
    if not row then return end
    local tip
    if row.sec then
        tip = SecondTip(R.Shown(), row.sec)
    elseif row.tip then
        tip = row.tip
    elseif ViewOf(R.Shown()) == "addons" then
        tip = G(SI_FURYSPERFORMANCETOOLSET_ROW_ADDON_TIP)
    end
    if tip then PT.Theme.ShowTip(control, tip) end
end

function PT.RowExit(control)
    control:GetNamedChild("Highlight"):SetHidden(true)
    PT.Theme.HideTip()
end

-- In the Addons view a click opens that addon's functions.
function PT.RowClick(control, button, upInside)
    if not upInside or button ~= MOUSE_BUTTON_INDEX_LEFT then return end
    local row = control.furyRow
    local sv = PT.SV()
    if row and ViewOf(R.Shown()) == "addons" and row.key then
        sv.view = "functions"
        sv.addonFilter = row.key
        search.edit:SetText("")
        PT.Refresh()
    end
end

-- The chart of the Seconds view: one bar per second, its height the frame rate.
local function DrawChart(run)
    local T = PT.Theme
    local n = math.min(#run.secs, MAX_BARS)
    local top = 60
    for _, s in ipairs(run.secs) do top = math.max(top, s.fps) end
    top = math.ceil(top / 30) * 30
    local width = LIST_W - 50
    local barW = width / math.max(n, 1)
    for i = 1, MAX_BARS do
        local bar = bars[i]
        local s = run.secs[i]
        if i <= n and s then
            if not bar then
                bar = T.Rect(NAME .. "Second" .. i, chart, T.GOOD, DL_CONTROLS, 1)
                bar:SetMouseEnabled(true)
                bar.furyIndex = i
                T.Tip(bar, function() return SecondTip(R.Shown(), bar.furyIndex) end)
                bars[i] = bar
            end
            bar:SetHidden(false)
            bar:ClearAnchors()
            bar:SetAnchor(BOTTOMLEFT, chart, BOTTOMLEFT, 50 + (i - 1) * barW, 0)
            bar:SetDimensions(math.max(1, barW - (barW > 4 and 1 or 0)), math.max(2, CHART_H * s.fps / top))
            T.Paint(bar, s.fps < 30 and T.ORANGE or T.GOOD)
        elseif bar then
            bar:SetHidden(true)
        end
    end
    chartParts.top:SetText(top .. " FPS")
    chartParts.mid:SetText(tostring(top / 2))
    chartParts.right:SetText(F(SI_FURYSPERFORMANCETOOLSET_SECOND_N, n))
    if run.arrived and run.arrived <= n then
        chartParts.arrive:SetHidden(false)
        chartParts.arrive:ClearAnchors()
        chartParts.arrive:SetAnchor(BOTTOMLEFT, chart, BOTTOMLEFT, 50 + (run.arrived - 1) * barW, 0)
        chartParts.arriveText:SetHidden(false)
    else
        chartParts.arrive:SetHidden(true)
        chartParts.arriveText:SetHidden(true)
    end
end

-- Building
function PT.HeadEnter(head)
    local col = cols[head.furyIndex]
    if col and col.tip then PT.Theme.ShowTip(head, col.tip) end
end

function PT.HeadClicked(head)
    local col = cols[head.furyIndex]
    if not col then return end
    local s = SortOf(ViewOf(R.Shown()))
    if s.col == col.id then
        s.desc = not s.desc
    else
        s.col, s.desc = col.id, col.num == true
    end
    PT.Refresh()
end

-- template: an XML label to make it from (FurysPerformanceToolset_Head for a column heading).
local function Label(name, parent, font, color, template)
    local T = PT.Theme
    local label = template and WINDOW_MANAGER:CreateControlFromVirtual(name, parent, template)
        or WINDOW_MANAGER:CreateControl(name, parent, CT_LABEL)
    label:SetFont(T.Font(font or T.FONT_BODY))
    T.Paint(label, color or T.TEXT)
    return label
end

local function Build()
    local T = PT.Theme
    win = FurysPerformanceToolset_Window
    win:SetDimensions(W, H)
    T.Window(win)
    SCENE_MANAGER:RegisterTopLevel(win, false)
    T.SetTitle(win, PT.title, PT.version)
    local close = win:GetNamedChild("Close")
    T.CloseTip(close)
    local start = T.StartButton(win, PT.ShowGuide, G(SI_FURYSPERFORMANCETOOLSET_START_HERE_TIP))
    local gear = T.Gear(win, close, PT.OpenSettings, G(SI_FURYSPERFORMANCETOOLSET_SETTINGS_TIP))
    T.TitleIcons(win, gear, start)

    -- four numbers
    local STAT_W = (W - 2 * PAD) / 4
    for i = 1, 4 do
        local value = Label(NAME .. "Stat" .. i, win, T.FONT_NUMBER, i == 3 and T.VIOLET or T.TEXT)
        value:SetAnchor(TOPLEFT, win, TOPLEFT, PAD + (i - 1) * STAT_W, 58)
        local caption = Label(NAME .. "Stat" .. i .. "Caption", win, T.FONT_SMALL, T.MUTED)
        caption:SetAnchor(TOPLEFT, value, BOTTOMLEFT, 0, 0)
        caption:SetWidth(STAT_W - 10)
        stats[i] = { value = value, caption = caption }
    end

    -- the bar of drop-downs and buttons
    local bar = WINDOW_MANAGER:CreateControl(NAME .. "Bar", win, CT_CONTROL)
    bar:SetAnchor(TOPLEFT, win, TOPLEFT, PAD, 116)
    bar:SetAnchor(TOPRIGHT, win, TOPRIGHT, -PAD, 116)
    bar:SetHeight(30)
    drops.view = T.DropDown(NAME .. "View", bar)
    drops.run = T.DropDown(NAME .. "Run", bar)
    drops.compare = T.DropDown(NAME .. "Compare", bar)
    drops.addon = T.DropDown(NAME .. "Addon", bar)
    search = T.SearchBox(NAME .. "Search", bar, 170, G(SI_LIBFURY_W_SEARCH), function() PT.Refresh() end,
        G(SI_FURYSPERFORMANCETOOLSET_SEARCH_TIP))
    buttons.record = T.Button(NAME .. "Record", bar, G(SI_FURYSPERFORMANCETOOLSET_RECORD), PT.RecordOrStop,
        function() return F(SI_FURYSPERFORMANCETOOLSET_RECORD_TIP, PT.SV().recordSeconds) end, "main")
    buttons.reload = T.Button(NAME .. "Reload", bar, G(SI_FURYSPERFORMANCETOOLSET_RECORD_RELOAD), PT.RecordReload,
        G(SI_FURYSPERFORMANCETOOLSET_RECORD_RELOAD_TIP))
    buttons.export = T.Button(NAME .. "Export", bar, G(SI_FURYSPERFORMANCETOOLSET_EXPORT), function() PT.Export() end,
        G(SI_FURYSPERFORMANCETOOLSET_EXPORT_TIP))
    T.FitButton(buttons.reload)
    T.FitButton(buttons.export)
    win.furyBar = bar
    -- a second row: the compare or addon drop-down and the search (one row was too narrow)
    local bar2 = WINDOW_MANAGER:CreateControl(NAME .. "Bar2", win, CT_CONTROL)
    bar2:SetAnchor(TOPLEFT, bar, BOTTOMLEFT, 0, 8)
    bar2:SetAnchor(TOPRIGHT, bar, BOTTOMRIGHT, 0, 8)
    bar2:SetHeight(30)
    win.furyBar2 = bar2

    statusLabel = Label(NAME .. "Status", win, T.FONT_SMALL, T.WARN)
    statusLabel:SetAnchor(RIGHT, bar2, RIGHT, 0, 0)

    -- the chart (Seconds view)
    chart = WINDOW_MANAGER:CreateControl(NAME .. "Chart", win, CT_CONTROL)
    chart:SetAnchor(TOPLEFT, win, TOPLEFT, PAD, 186 + ROW2)
    chart:SetDimensions(LIST_W, CHART_H)
    local axis = T.Rect(NAME .. "ChartAxis", chart, T.EDGE, DL_CONTROLS, 0)
    axis:SetAnchor(BOTTOMLEFT, chart, BOTTOMLEFT, 50, 1)
    axis:SetAnchor(BOTTOMRIGHT, chart, BOTTOMRIGHT, 0, 1)
    axis:SetHeight(1)
    chartParts.top = Label(NAME .. "ChartTop", chart, T.FONT_SMALL, T.MUTED)
    chartParts.top:SetAnchor(TOPRIGHT, chart, TOPLEFT, 44, -4)
    chartParts.mid = Label(NAME .. "ChartMid", chart, T.FONT_SMALL, T.MUTED)
    chartParts.mid:SetAnchor(RIGHT, chart, LEFT, 44, 0)
    local zero = Label(NAME .. "ChartZero", chart, T.FONT_SMALL, T.MUTED)
    zero:SetAnchor(BOTTOMRIGHT, chart, BOTTOMLEFT, 44, 4)
    zero:SetText("0")
    local left = Label(NAME .. "ChartLeft", chart, T.FONT_SMALL, T.MUTED)
    left:SetAnchor(TOPLEFT, chart, BOTTOMLEFT, 50, 2)
    left:SetText(F(SI_FURYSPERFORMANCETOOLSET_SECOND_N, 1))
    chartParts.right = Label(NAME .. "ChartRight", chart, T.FONT_SMALL, T.MUTED)
    chartParts.right:SetAnchor(TOPRIGHT, chart, BOTTOMRIGHT, 0, 2)
    local legend = Label(NAME .. "ChartLegend", chart, T.FONT_SMALL, T.MUTED)
    legend:SetAnchor(TOP, chart, BOTTOM, 0, 2)
    legend:SetText(string.format("|c%s%s|r   |c%s%s|r   %s", T.HEX.GOOD, G(SI_FURYSPERFORMANCETOOLSET_LEGEND_GOOD),
        T.HEX.ORANGE, G(SI_FURYSPERFORMANCETOOLSET_LEGEND_SLOW), G(SI_FURYSPERFORMANCETOOLSET_LEGEND_HOVER)))
    chartParts.arrive = T.Rect(NAME .. "ChartArrive", chart, T.TEXT, DL_CONTROLS, 3)
    chartParts.arrive:SetDimensions(2, CHART_H + 6)
    chartParts.arrive:SetAlpha(0.6)
    chartParts.arriveText = Label(NAME .. "ChartArriveText", chart, T.FONT_SMALL, T.TEXT)
    chartParts.arriveText:SetAnchor(BOTTOMLEFT, chartParts.arrive, TOPLEFT, 4, 0)
    chartParts.arriveText:SetText(G(SI_FURYSPERFORMANCETOOLSET_YOU_ARRIVED))

    -- the column headings
    local header = WINDOW_MANAGER:CreateControl(NAME .. "Header", win, CT_CONTROL)
    header:SetDimensions(LIST_W, ROW_H)
    win.furyHeader = header
    local line = T.Rect(NAME .. "HeaderLine", header, T.EDGE, DL_CONTROLS, 0)
    line:SetAnchor(BOTTOMLEFT, header, BOTTOMLEFT, 0, 0)
    line:SetAnchor(BOTTOMRIGHT, header, BOTTOMRIGHT, 0, 0)
    line:SetHeight(1)
    for i = 1, 6 do
        local head = Label(NAME .. "Head" .. i, header, T.FONT_HEADER, T.BLUE, "FurysPerformanceToolset_Head")
        head:SetHeight(ROW_H)
        head:SetVerticalAlignment(TEXT_ALIGN_CENTER)
        head.furyIndex = i
        heads[i] = head
    end

    list = WINDOW_MANAGER:CreateControlFromVirtual(NAME .. "List", win, "ZO_ScrollList")
    ZO_ScrollList_AddDataType(list, 1, "FurysPerformanceToolset_Row", ROW_H, SetupRow)

    noteLabel = Label(NAME .. "Note", win, T.FONT_SMALL, T.MUTED)
    noteLabel:SetAnchor(BOTTOMLEFT, win, BOTTOMLEFT, PAD, -12)
    noteLabel:SetWidth(LIST_W)

    empty = T.EmptyState(NAME .. "Empty", win, G(SI_FURYSPERFORMANCETOOLSET_RECORD), PT.RecordOrStop,
        G(SI_FURYSPERFORMANCETOOLSET_RECORD_TIP_PLAIN))
end

-- Filling
local VIEWS = { "addons", "functions", "seconds", "load" }
local VIEW_NAMES = { addons = SI_FURYSPERFORMANCETOOLSET_VIEW_ADDONS, functions = SI_FURYSPERFORMANCETOOLSET_VIEW_FUNCTIONS,
                     seconds = SI_FURYSPERFORMANCETOOLSET_VIEW_SECONDS, load = SI_FURYSPERFORMANCETOOLSET_VIEW_LOAD }

local function FillDrops(run)
    local T = PT.Theme
    local sv = PT.SV()
    local viewChoices = {}
    for _, v in ipairs(VIEWS) do
        if v ~= "load" or run.load then
            viewChoices[#viewChoices + 1] = { id = v, label = G(VIEW_NAMES[v]) }
        end
    end
    T.SetDrop(drops.view, { prefix = G(SI_FURYSPERFORMANCETOOLSET_VIEW_PREFIX), choices = viewChoices, value = ViewOf(run),
        allId = false, tip = G(SI_FURYSPERFORMANCETOOLSET_VIEW_TIP),
        onPick = function(id) sv.view = id PT.Refresh() end })

    local runChoices, compareChoices = {}, { { id = 0, label = G(SI_FURYSPERFORMANCETOOLSET_NONE) } }
    for _, r in ipairs(R.Runs()) do
        runChoices[#runChoices + 1] = { id = r.time, label = R.Label(r) }
        if r ~= run then compareChoices[#compareChoices + 1] = { id = r.time, label = R.Label(r) } end
    end
    T.SetDrop(drops.run, { prefix = G(SI_FURYSPERFORMANCETOOLSET_RUN_PREFIX), choices = runChoices, value = run.time,
        allId = false, tip = G(SI_FURYSPERFORMANCETOOLSET_RUN_TIP),
        onPick = function(id)
            sv.runId = id
            if sv.compareId == id then sv.compareId = 0 end
            PT.Refresh()
        end })
    T.SetDrop(drops.compare, { prefix = G(SI_FURYSPERFORMANCETOOLSET_COMPARE_PREFIX), choices = compareChoices,
        value = sv.compareId or 0, allId = 0, tip = G(SI_FURYSPERFORMANCETOOLSET_COMPARE_TIP),
        onPick = function(id) sv.compareId = id PT.Refresh() end })

    local addonChoices, seen = {}, {}
    for _, f in ipairs(run.funcs) do
        if not seen[f.k] then
            seen[f.k] = true
            addonChoices[#addonChoices + 1] = { id = f.k, label = Title(run, f.k) }
        end
    end
    table.sort(addonChoices, function(a, b) return zo_strlower(a.label) < zo_strlower(b.label) end)
    table.insert(addonChoices, 1, { id = "all", label = G(SI_FURYSPERFORMANCETOOLSET_ALL_ADDONS) })
    if sv.addonFilter ~= "all" and not seen[sv.addonFilter] then sv.addonFilter = "all" end
    T.SetDrop(drops.addon, { prefix = G(SI_FURYSPERFORMANCETOOLSET_ADDON_PREFIX), choices = addonChoices,
        value = sv.addonFilter, allId = "all", tip = G(SI_FURYSPERFORMANCETOOLSET_ADDON_TIP),
        onPick = function(id) sv.addonFilter = id PT.Refresh() end })

    drops.compare:SetHidden(ViewOf(run) ~= "addons" or #compareChoices < 2)
    drops.addon:SetHidden(ViewOf(run) ~= "functions")
end

local function FillStats(run)
    local T = PT.Theme
    local total = math.max(run.total or 0, 0.001)
    stats[1].value:SetText(F(SI_FURYSPERFORMANCETOOLSET_N_SECONDS, run.seconds or 0))
    stats[1].caption:SetText(G(run.kind == "login" and SI_FURYSPERFORMANCETOOLSET_STAT_LOGIN or SI_FURYSPERFORMANCETOOLSET_STAT_RECORDED))
    stats[2].value:SetText(PT.Sec(run.total))
    stats[2].caption:SetText(G(SI_FURYSPERFORMANCETOOLSET_STAT_LUA))
    stats[3].value:SetText(PT.Sec(run.fury))
    stats[3].caption:SetText(F(SI_FURYSPERFORMANCETOOLSET_STAT_FURY, T.Fmt("%.0f%%", (run.fury or 0) / total * 100)))
    stats[4].value:SetText(run.worst > 0 and (run.worstFps .. " FPS") or "-")
    stats[4].caption:SetText(run.worst > 0 and F(SI_FURYSPERFORMANCETOOLSET_STAT_WORST, run.worst) or "")
    for i = 1, 4 do
        stats[i].value:SetHidden(false)
        stats[i].caption:SetHidden(false)
    end
end

function PT.RefreshStatus()
    if not win or win:IsHidden() then return end
    local state = R.State()
    local text = ""
    if state == "recording" then
        text = G(SI_FURYSPERFORMANCETOOLSET_STATUS_RECORDING)
        buttons.record:SetText(G(SI_LIBFURY_W_STOP))
    elseif state == "counting" then
        text = F(SI_FURYSPERFORMANCETOOLSET_STATUS_COUNTING, zo_round(R.Progress() * 100))
        buttons.record:SetText(G(SI_FURYSPERFORMANCETOOLSET_RECORD))
    else
        buttons.record:SetText(G(SI_FURYSPERFORMANCETOOLSET_RECORD))
    end
    buttons.record:SetEnabled(state ~= "counting")
    buttons.reload:SetEnabled(state == "idle")
    PT.Theme.FitButton(buttons.record)
    statusLabel:SetText(text)
    statusLabel:SetHidden(text == "")
    PT.Theme.LayoutBar(win.furyBar, { drops.view, drops.run }, { buttons.record, buttons.reload, buttons.export })
    PT.Theme.LayoutBar(win.furyBar2, { drops.compare, drops.addon, search }, {})
end

local function Tick()
    if not win or win:IsHidden() or R.State() == "idle" then
        ticking = false
        EVENT_MANAGER:UnregisterForUpdate(NAME .. "Tick")
        return
    end
    PT.RefreshStatus()
end

function PT.Refresh()
    if not win or win:IsHidden() then return end
    local T = PT.Theme
    local sv = PT.SV()
    if R.State() ~= "idle" and not ticking then
        ticking = true
        EVENT_MANAGER:RegisterForUpdate(NAME .. "Tick", STATUS_MS, Tick)
    end
    local run = R.Shown()
    if not run then
        for i = 1, 4 do
            stats[i].value:SetHidden(true)
            stats[i].caption:SetHidden(true)
        end
        for _, d in pairs(drops) do d:SetHidden(true) end
        search:SetHidden(true)
        buttons.export:SetHidden(true)
        chart:SetHidden(true)
        win.furyHeader:SetHidden(true)
        list:SetHidden(true)
        noteLabel:SetText("")
        T.ShowEmpty(empty, G(SI_FURYSPERFORMANCETOOLSET_EMPTY))
        empty.button:SetHidden(R.State() ~= "idle")
        PT.RefreshStatus()
        return
    end
    T.ShowEmpty(empty, nil)
    drops.view:SetHidden(false)
    drops.run:SetHidden(false)
    search:SetHidden(false)
    buttons.export:SetHidden(false)
    win.furyHeader:SetHidden(false)
    list:SetHidden(false)
    FillStats(run)
    FillDrops(run)

    local view = ViewOf(run)
    local before = view == "addons" and sv.compareId ~= 0 and R.Find(sv.compareId) or nil
    cols = Columns(view, before ~= nil)

    -- the list sits under the chart in the Seconds view
    local seconds = view == "seconds"
    chart:SetHidden(not seconds)
    if seconds then DrawChart(run) end
    local top = (seconds and (186 + CHART_H + 44) or 174) + ROW2
    win.furyHeader:ClearAnchors()
    win.furyHeader:SetAnchor(TOPLEFT, win, TOPLEFT, PAD, top)
    list:ClearAnchors()
    list:SetAnchor(TOPLEFT, win.furyHeader, BOTTOMLEFT, 0, 2)
    list:SetAnchor(BOTTOMRIGHT, win, BOTTOMRIGHT, -PAD, -40)

    local rows
    if view == "functions" then
        rows = FunctionRows(run, sv.addonFilter)
    elseif seconds then
        rows = SecondRows(run)
    elseif view == "load" then
        rows = LoadRows(run)
    else
        rows = AddonRows(run, before)
    end
    rows = T.SearchRows(rows, search:GetSearch(), function(row)
        local words = {}
        for _, col in ipairs(cols) do words[#words + 1] = CellText(row, col) end
        return table.concat(words, " ")
    end)
    local s = SortOf(view)
    local sortCol
    for _, col in ipairs(cols) do if col.id == s.col then sortCol = col end end
    if not sortCol then
        s.col, s.desc = DEFAULT_SORT[view].col, DEFAULT_SORT[view].desc
        sortCol = cols[1]
        for _, col in ipairs(cols) do if col.id == s.col then sortCol = col end end
    end
    rows = T.SortRows(rows, function(row) return row.vals[sortCol.id] end, s.desc)
    shownRows = rows

    -- headings
    local x = 0
    for i = 1, 6 do
        local head, col = heads[i], cols[i]
        if col then
            head:SetHidden(false)
            head:ClearAnchors()
            head:SetAnchor(LEFT, win.furyHeader, LEFT, x + 6, 0)
            head:SetWidth(col.w - 12)
            head:SetHorizontalAlignment(col.num and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT)
            head:SetText(T.HeadText(col.title, col.id == s.col, s.desc))
            x = x + col.w
        else
            head:SetHidden(true)
        end
    end

    ZO_ScrollList_Clear(list)
    local data = ZO_ScrollList_GetDataList(list)
    for i, row in ipairs(rows) do
        data[#data + 1] = ZO_ScrollList_CreateDataEntry(1, { row = row, index = i })
    end
    ZO_ScrollList_Commit(list)

    local note
    if view == "functions" then
        note = G(SI_FURYSPERFORMANCETOOLSET_NOTE_FUNCTIONS)
    elseif seconds then
        note = G(SI_FURYSPERFORMANCETOOLSET_NOTE_SECONDS)
    elseif view == "load" then
        note = G(SI_FURYSPERFORMANCETOOLSET_NOTE_LOAD)
    else
        note = G(before and SI_FURYSPERFORMANCETOOLSET_NOTE_COMPARE or SI_FURYSPERFORMANCETOOLSET_NOTE_ADDONS)
    end
    noteLabel:SetText(note)
    PT.RefreshStatus()
end

-- Export: the open view as text, tabs between the columns.
local copyReady = false
local copyEdit
local function ShowCopy(text)
    local T = PT.Theme
    local cw = FurysPerformanceToolset_Copy
    if not copyReady then
        copyReady = true
        T.Window(cw, { small = true })
        T.CloseTip(cw:GetNamedChild("Close"))
        SCENE_MANAGER:RegisterTopLevel(cw, false)
        cw:GetNamedChild("Title"):SetText(G(SI_FURYSPERFORMANCETOOLSET_EXPORT))
        local back = WINDOW_MANAGER:CreateControlFromVirtual(cw:GetName() .. "TextBack", cw, "ZO_EditBackdrop")
        back:SetAnchor(TOPLEFT, cw, TOPLEFT, 20, 56)
        back:SetAnchor(BOTTOMRIGHT, cw, BOTTOMRIGHT, -20, -56)
        copyEdit = WINDOW_MANAGER:CreateControlFromVirtual(cw:GetName() .. "Text", back, "ZO_DefaultEditMultiLineForBackdrop")
        T.SkinEdit(back, copyEdit, T.VIOLET)
        copyEdit:SetMaxInputChars(200000)
        local hint = Label(cw:GetName() .. "Hint", cw, T.FONT_SMALL, T.MUTED)
        hint:SetAnchor(BOTTOMLEFT, cw, BOTTOMLEFT, 20, -18)
        hint:SetText(G(SI_FURYSPERFORMANCETOOLSET_COPY_HINT))
        local all = T.Button(cw:GetName() .. "All", cw, G(SI_LIBFURY_W_SELECT_ALL), function()
            copyEdit:TakeFocus()
            copyEdit:SelectAll()
        end, G(SI_LIBFURY_W_SELECTS_ALL_THE_TEXT_THEN_PRESS), "main")
        T.FitButton(all)
        all:SetAnchor(BOTTOMRIGHT, cw, BOTTOMRIGHT, -20, -14)
    end
    copyEdit:SetText(text)
    SCENE_MANAGER:ShowTopLevel(cw)
    T.OnTop(cw)
    copyEdit:TakeFocus()
    copyEdit:SelectAll()
end

function PT.Export()
    local run = R.Shown()
    if not run then return end
    local out = { string.format("%s\t%s\t%s\t%s", PT.title, R.Label(run),
        F(SI_FURYSPERFORMANCETOOLSET_N_SECONDS, run.seconds or 0), PT.Sec(run.total)) }
    local titles = {}
    for _, col in ipairs(cols) do titles[#titles + 1] = col.title end
    out[#out + 1] = table.concat(titles, "\t")
    for _, row in ipairs(shownRows) do
        local cells = {}
        for _, col in ipairs(cols) do cells[#cells + 1] = PT.Theme.PlainText(CellText(row, col)) end
        out[#out + 1] = table.concat(cells, "\t")
    end
    ShowCopy(table.concat(out, "\n"))
end

-- Showing
function PT.ShowWindow()
    if not win then Build() end
    if win:IsHidden() then SCENE_MANAGER:ShowTopLevel(win) end
    PT.Theme.OnTop(win)
    PT.Refresh()
end

function PT.HideWindow()
    if win then SCENE_MANAGER:HideTopLevel(win) end
end

function PT.ToggleWindow()
    if win and not win:IsHidden() then PT.HideWindow() else PT.ShowWindow() end
end
