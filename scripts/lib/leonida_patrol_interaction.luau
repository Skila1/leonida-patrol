-- One focused list owns both the highlight and the action. UI callbacks only
-- queue a result. The next patrol tick dispatches it after the kit releases focus.
return function(M: any)
    local V, C, ui = M.V, M.C, M.GameUI
    local original, close, isOpen = ui.menu, ui.close_menu, ui.is_menu_open
    local disabled = false
    local limit = 13
    -- One set of positions per encounter. Never keep a stop alive through the UI.
    local positions = setmetatable({}, { __mode = "k" })
    local function history(opts: any): any
        if opts.scope == nil then return { marks = {} } end
        local menus = positions[opts.scope] or {}
        positions[opts.scope] = menus
        local name = opts.title or "Interaction"
        menus[name] = menus[name] or { marks = {} }
        return menus[name]
    end
    local function enabled(row: any): boolean
        return type(row) ~= "table" or row.enabled ~= false
    end
    local function label(row: any): string
        return tostring(if type(row) == "table" then row.text else row)
    end
    local function log(s: string)
        vise.log("leonida_patrol: interaction: " .. s)
    end

    local function move(p: any, dir: number)
        local i = p.row
        for _ = 1, #p.rows do
            i = (i - 1 + dir) % #p.rows + 1
            if enabled(p.rows[i]) then
                p.row = i
                return
            end
        end
    end

    local function paint(p: any)
        local D = V.UI.draw
        local x, y, w = 54, 90, 600
        local n = math.min(limit, #p.rows)
        local h = 124 + 50 * n
        D.round_rect(x, y, w, h, 12, C.G_L)
        D.rect(x, y, w, 4, C.G_P)
        V.put(p.title, x + 24, y + 25, 23, "condensed", C.G_W, nil, w - 146)
        V.put(p.row .. " / " .. #p.rows, x + w - 24, y + 29, 16, "bold", C.G_M, "right")
        for j = 0, n - 1 do
            local i = p.first + j
            local row = p.rows[i]
            local active = p.row == i
            local ink = if not enabled(row) then C.G_M elseif active then C.G_INK else C.G_W
            local top = y + 68 + 50 * j
            if active then D.round_rect(x + 12, top, w - 24, 46, 6, C.G_P) end
            local text = label(row)
            local mark = p.history.marks[text]
            V.put(text, x + 27, top + 13, 17, "condensed", ink, nil, if mark then w - 150 else w - 62)
            if mark then
                V.put(mark, x + w - 27, top + 16, 13, "bold", if active then C.G_INK else C.G_C, "right")
            end
        end
        V.put(if V.pad then "D-pad / stick   Move       A   Select       B   Back"
            else "Arrows   Move       Enter   Select       Backspace   Back",
            x + 24, y + h - 35, 14, "bold", C.G_M, nil, w - 48)
    end

    local function update(p: any): boolean
        if p ~= V.sync_list or p.done then return false end
        V.block_controls()
        local I = V.UI.input
        -- A held press that opened the menu must not select the first item.
        if not I.held("accept") then p.acceptReady = true end
        if not I.held("back") then p.backReady = true end
        if not p.drawn or p.pending then return true end
        if p.backReady and I.pressed("back") then
            p.done = true
            return false
        end
        local up, down = I.pressed("up"), I.pressed("down")
        if up ~= down then
            move(p, if up then -1 else 1)
        elseif p.acceptReady and I.pressed("accept") and p.visible == p.row and enabled(p.rows[p.row]) then
            local row = p.rows[p.row]
            local mark = p.opts.in_place or (type(row) == "table" and row.in_place)
            if mark and label(row) ~= "Back" then
                p.pending, p.acceptReady = p.row, false
                return true
            end
            p.pick, p.done = p.row, true
            return false
        end
        return true
    end

    local function draw(p: any, top: boolean)
        if not top or p ~= V.sync_list or p.done then return end
        p.first = math.clamp(p.row - limit + 1, 1, math.max(1, #p.rows - limit + 1))
        local key = tostring(p.row) .. (if V.pad then "p" else "k")
        V.record_list(p, key, paint)
        p.visible, p.drawn = p.row, true
        local text = label(p.rows[p.row])
        if text ~= "Back" then
            p.history.selected = text
        end
        if V.card and V.draw_doc then V.draw_doc() end
        -- UI focus hides the regular HUD; keep answers and test results visible.
        if V.draw_toast then V.draw_toast() end
    end

    local function fault(p: any, err: any)
        log("panel failed: " .. tostring(err))
        p.done, p.pick, disabled = true, nil, true
    end

    -- The native list accepts 12 rows. Page only on installations without the kit.
    local function fallback(rows: any, opts: any, first: number)
        if #rows <= 12 then return original(rows, opts) end
        local page, map = {}, {}
        for i = first, math.min(first + 9, #rows) do
            table.insert(page, rows[i])
            map[#page] = i
        end
        if first > 1 then table.insert(page, "Previous page") map[#page] = -(first - 10) end
        if first + 10 <= #rows then table.insert(page, "Next page") map[#page] = -(first + 10) end
        local copy = table.clone(opts)
        copy.on_select = function(i: number)
            local index = map[i]
            if not index then return end
            if index < 0 then
                V.menu_next = function()
                    local ok = fallback(rows, opts, -index)
                    if not ok and opts.on_cancel then opts.on_cancel() end
                end
            elseif enabled(rows[index]) then
                opts.on_select(index, label(rows[index]))
            end
        end
        return original(page, copy)
    end

    function ui.menu(rows: any, opts: any): (boolean, string?)
        if type(rows) ~= "table" or #rows == 0 or type(opts) ~= "table" or type(opts.on_select) ~= "function" then
            return original(rows, opts)
        end
        if V.sync_list or isOpen() then return false, "menu already open" end
        local kit = V.UI
        if disabled or not kit or not V.ui_ready or not V.record_list or opts.stay_open then
            return fallback(rows, opts, 1)
        end
        if kit.busy() then return false, "another panel has focus" end
        local saved = history(opts)
        local selected = opts.highlight
        if not selected and saved.selected then
            -- Look up the action again. Cuffing or adding incident rows can change indices.
            for i, row in rows do
                if label(row) == saved.selected and enabled(row) then selected = i break end
            end
            -- A toggle can change its caption. Never restore a missing action
            -- onto a different arrest, release or impound command.
            if not selected and (saved.selected == "Follow me" or saved.selected == "Wait here") then
                for i, row in rows do
                    if enabled(row) and (label(row) == "Follow me" or label(row) == "Wait here") then selected = i break end
                end
            end
        end
        local p: any = { rows = rows, opts = opts, title = opts.title or "Interaction",
            row = math.clamp(selected or 1, 1, #rows), kit = kit, history = saved }
        if not enabled(rows[p.row]) then move(p, 1) end
        p.update = function(self: any)
            local ok, keep = pcall(update, self)
            if not ok then fault(self, keep) return false end
            return keep
        end
        p.draw = function(self: any, top: boolean)
            local ok, err = pcall(draw, self, top)
            if not ok then fault(self, err) end
        end
        p._closed = function(self: any)
            self.closed = true
        end
        V.sync_list = p
        local ok, err = pcall(kit.focus, p)
        if not ok then
            V.sync_list = nil
            log("focus failed: " .. tostring(err))
            return fallback(rows, opts, 1)
        end
        log("open " .. p.title .. " (" .. #rows .. " rows) at " .. p.row)
        return true, nil
    end

    function ui.is_menu_open(): boolean
        return V.sync_list ~= nil or isOpen()
    end
    function ui.close_menu()
        local p = V.sync_list
        V.sync_list = nil
        if p then
            if not p.closed then p.kit.unfocus(p) end
        else
            close()
        end
    end
    function V.sync_list_tick()
        local p = V.sync_list
        if not p then return end
        if not p.closed and V.UI == p.kit and not p.done then
            local i = p.pending
            p.pending = nil
            if i and p.visible == i and enabled(p.rows[i]) then
                local row = p.rows[i]
                local text = label(row)
                log(p.title .. " row " .. i .. " " .. text .. " (kept open)")
                p.opts.on_select(i, text, true)
                p.history.marks[text] = p.opts.in_place or row.in_place
                p.frameKey = nil
            end
            return
        end
        if not p.closed then p.kit.unfocus(p) end
        V.sync_list = nil
        local i = p.pick
        if i and p.visible == i and enabled(p.rows[i]) then
            log(p.title .. " row " .. i .. " " .. label(p.rows[i]))
            p.opts.on_select(i, label(p.rows[i]))
        elseif p.opts.on_cancel then
            p.opts.on_cancel()
        end
    end
end
