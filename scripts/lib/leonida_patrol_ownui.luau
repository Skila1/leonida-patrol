-- Leonida Patrol: menus drawn by our own renderer (plugins/leonida_ui.asi, source plugin-ui/).
-- V.record(paint, ...) runs a panel's paint with a recording stand-in for the kit's Draw; V.ui_flush() sends what was
-- recorded this tick. Without the plugin V.record just calls the paint, so the game draws as before.
-- Part of leonida_patrol.luau; the main script calls the returned function once with the helpers it needs.

return function(M: any)
    local V: any = M.V
    local own, shown = false, false
    local cmds: { string } = {}
    local alpha = 1
    local real: any = nil

    local pointer=nil
    vise.events.on("lp.ui.pointer",function(value)
        if not own or type(value)~="string" then return end
        local x,y,b=string.match(value,"^(%d+),(%d+),(%d+)$")
        if not x then return end
        local target=V.sync_list or V.panel or V.bk
        if not target then return end
        pointer={x=tonumber(x),y=tonumber(y),left=b=="1",back=b=="2",target=target,age=0}
    end)
    function V.mouse(p)
        if not pointer or p~=pointer.target or pointer.used then return nil end
        pointer.used=true
        return pointer
    end
    vise.events.on("lp.ui.pong", function(version)
        V.chartCrop=version=="pointer"
        if not own then
            own = true
            M.log("menus: drawn by leonida_ui")
        end
    end)
    vise.events.on("lp.ui.gone", function()
        own = false
        M.log("menus: leonida_ui stopped, the game draws them again")
    end)

    local function colour(c: any): string
        c = c or { 255, 255, 255, 1 }
        return string.format("%d,%d,%d,%.2f", c[1], c[2], c[3], (c[4] or 1) * alpha)
    end

    -- "|" and "~" separate fields and commands; the message is a JSON string the plugin does not unescape
    local function clean(s: any): string
        return (string.gsub(tostring(s), '[~|"\\%c]', " "))
    end

    local function rect(x: number, y: number, w: number, h: number, radius: number, c: any)
        table.insert(cmds, string.format("R|%.1f|%.1f|%.1f|%.1f|%.1f|%s", x, y, w, h, radius, colour(c)))
    end

    -- only what our panels call; sizes are cap heights in kit units (see V.cap)
    local rec: any = {
        rect = function(x, y, w, h, c)
            rect(x, y, w, h, 0, c)
        end,
        round_rect = function(x, y, w, h, r, c)
            rect(x, y, w, h, r, c)
        end,
        shape = function(name, x, y, w, h, c)
            rect(x, y, w, h, if name == "circle" then w / 2 else 0, c)
        end,
        text = function(s, x, y, o)
            table.insert(cmds, string.format("T|%.1f|%.1f|%.1f|%s|%s|%.1f|%.1f|%.1f|%s|%s", x, y, o.size,
                string.sub(o.face or "plain", 1, 1), string.sub(o.align or "left", 1, 1), o.wrap or 0,
                o.line_gap or 0, o.max_width or 0, colour(o.color), clean(s)))
        end,
        picture = function(path)
            return path
        end,
        image = function(path, x, y, w, h, c)
            table.insert(cmds, string.format("I|%.1f|%.1f|%.1f|%.1f|%s|%s", x, y, w, h, colour(c), path))
        end,
        set_alpha = function(a)
            alpha = a
        end,
        cap_size = function(n)
            return n
        end,
        -- the game font's width: a bit wider than ours, so gaps come out slightly generous
        measure = function(s, n, face)
            return real.measure(s, real.cap_size(n, face), face)
        end,
        has_icon = function()
            return false -- pad buttons are written as key caps
        end,
        width = function()
            return real.width()
        end,
        height = function()
            return real.height()
        end,
    }

    function V.record(paint: any, ...: any)
        if not own then
            paint(...)
            return
        end
        real = V.UI.draw
        V.UI.draw, V.recording, alpha = rec, true, 1
        local ok, err = pcall(paint, ...)
        V.UI.draw, V.recording = real, false
        if not ok then
            error(err, 0)
        end
    end

    -- Keep static lists alive without measuring text and encoding every row every tick.
    function V.record_list(p: any, key: string?, paint: any)
        if not own then
            paint(p, true)
            return
        end
        if key and p.frameKey == key and p.frame then
            table.insert(cmds, p.frame)
            return
        end
        local start = #cmds + 1
        V.record(paint, p, true)
        p.frameKey = key
        p.frame = if key then table.concat(cmds, "~", start) else nil
    end

    -- once a tick, after the kit's tick
    function V.ui_flush()
        if pointer then
            pointer.age+=1
            if pointer.target~=(V.sync_list or V.panel or V.bk) or pointer.age>80 then
                pointer=nil
            elseif #cmds>0 then
                alpha=1
                local x,y=pointer.x,pointer.y
                rect(x-6,y-6,13,13,7,{8,20,27,1})
                rect(x-4,y-4,9,9,5,{255,255,255,1})
            end
        end
        if #cmds > 0 then
            local frame = table.concat(cmds, "~")
            table.clear(cmds)
            local ok, err = pcall(vise.events.emit, "lp.ui.frame", frame)
            if not ok then
                own = false
                pcall(vise.events.emit, "lp.ui.frame", "")
                M.log("menus: using game renderer after rejected frame (" .. #frame .. " bytes): " .. tostring(err))
            end
            shown = ok
        elseif shown then
            shown = false
            pcall(vise.events.emit, "lp.ui.frame", "")
        end
    end
end
