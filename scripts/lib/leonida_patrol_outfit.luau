-- Only modify a private copy. The shop commits it after the game accepts the load.
return function(M: any)
    local V, C, call = M.V, M.C, M.call
    local slotRow = {}
    for _, slot in {"AC82AD6B", "20AAFA4D", "5E03C64B"} do slotRow[slot] = "fullbody" end
    local clean = {}
    for _, row in C.SHOP do
        for slot in string.gmatch(row.slots or "", "%x+") do slotRow[slot] = row.id end
        local dept = if type(V.pieces) == "table" then V.pieces[row.id] else nil
        if row.slots and ((dept == 0 and row.optional) or C.UNIFORMS[dept] ~= nil) then
            clean[row.id] = dept
        end
    end
    V.pieces = clean
    local lastPick, lastPieces = V.uniform_pick, table.clone(clean)
    function V.restore_selection()
        if not V.look_want then
            V.look_revision = (V.look_revision or 0) + 1
            V.uniform_pick, V.pieces, V.look_t = lastPick, table.clone(lastPieces), nil
        end
    end

    function V.commit_uniform(coll: number, vest: boolean?)
        V.outfit_release(V.cop_coll)
        V.cop_coll = coll
        if not vest then
            V.outfit_release(V.custom_coll)
            V.custom_coll = nil
            lastPick, lastPieces = V.uniform_pick, table.clone(V.pieces)
            vise.storage.set("uniform_pick", lastPick)
            vise.storage.set("uniform_pieces", lastPieces)
        end
    end

    function V.cancel_uniform_job()
        if V.dress ~= nil and V.dress.what == "uniform" then
            if V.dress.candidate then V.outfit_release(V.dress.coll) end
            V.dress = nil
        end
        if V.head_job ~= nil then V.outfit_release(V.head_job.dst) end
        V.head_job, V.shop_pick = nil, nil
    end

    local serial = math.floor(vise.time.clock() * 1000) % 1000000000
    local function request(j: any, coll: number)
        serial = (serial % 2000000000) + 1
        j.id, j.t, j.answer = serial, 0, nil
        vise.events.emit("lp.outfit.read", string.format("%d %d", serial, coll))
    end
    vise.events.on("lp.outfit.items", function(payload: any)
        local j = V.head_job
        if j == nil or type(payload) ~= "string" then return end
        local id, answer = string.match(payload, "^(%d+)(.*)$")
        if tonumber(id) == j.id then j.answer = answer end
    end)

    function V.fail_uniform(reason: string)
        if V.head_job then V.outfit_release(V.head_job.dst) end
        V.head_job, V.fetch = nil, nil
        V.restore_selection()
        M.log("uniform: kept previous outfit: " .. reason)
        if not V.look_want then M.hint("UNIFORM SHOP", reason, 5) end
    end

    function V.prepare_uniform(me: string, j: any)
        if V.look_want then V.fetch = nil return end
        for _, dept in j.need do
            if j.colls[dept] == nil then
                V.fail_uniform("A selected uniform could not be loaded.")
                return
            end
        end
        local dst = if V.own_coll ~= nil then V.outfit_copy(me) else nil
        if dst == nil then V.fail_uniform("Could not copy your outfit.") return end
        j.done, j.waited = true, 0
        V.head_job = { dst = dst, me = me, n = 0, sources = {} }
        request(V.head_job, dst)
    end

    local function parse_items(answer: string): any
        local items = {}
        for word in string.gmatch(answer, "%S+") do
            local id, variant, slot = string.match(word, "^(%x+):(%x+):(%x+)$")
            if not id or #id ~= 8 or #variant ~= 8 or #slot ~= 8 then return nil end
            table.insert(items, { id = id, variant = variant, slot = slot, row = slotRow[slot] })
        end
        return items
    end

    local function complete(items: any): boolean
        local have = {}
        for _, item in items do
            if item.row then have[item.row] = true end
        end
        return have.feet and ((have.top and have.legs) or have.fullbody) or false
    end

    local function assemble(j: any, fetch: any): boolean
        local wanted, matched = {}, {}
        for _, dept in fetch.need do
            for _, item in j.sources[dept] do
                local chosen = if item.row then V.pieces[item.row] else nil
                if (chosen or fetch.need[1]) == dept then
                    table.insert(wanted, item)
                    if item.row then matched[item.row] = true end
                end
            end
        end
        for row, dept in V.pieces do
            if dept ~= 0 and not matched[row] then return false end
        end
        if not complete(wanted) then return false end
        -- Separate shirt/trouser replacements cannot safely overwrite a one-piece outfit.
        if matched.fullbody and (matched.top or matched.legs) then return false end
        for _, item in j.original do
            local ok, removed = call("0x015459341C6A1F83", "i32,u32->b", j.dst, tonumber(item.id, 16))
            if not ok or not removed then return false end
        end
        for _, item in wanted do
            local ok, added = call("0x702229C7017811F7", "i32,u64->b", j.dst, "0x" .. item.variant .. item.id)
            if not ok or not added then return false end
        end
        if V.vest_item ~= nil then V.add_vest(j.dst) end
        return true
    end

    function V.update_head(me: string, dt: number)
        local j, fetch = V.head_job, V.fetch
        if j == nil then return end
        if V.look_want or fetch == nil or j.me ~= me or not M.on_duty() then
            V.fail_uniform("Selection changed.")
            return
        end
        j.t += dt
        if j.answer == nil then
            if j.t >= 4 then V.fail_uniform("Uniform reader timed out. Check leonida_outfit.asi.") end
            return
        end
        local items = parse_items(j.answer)
        if items == nil then V.fail_uniform("Could not read the outfit.") return end
        if j.verify then
            if not complete(items) then V.fail_uniform("Incomplete uniform. Try another department.") return end
            if not V.outfit_put_on(j.dst, "uniform", true) then V.fail_uniform("The game refused the outfit.") return end
            V.dress.candidate, V.dress.me = true, me
            V.head_job = nil
            return
        end
        if j.n == 0 then j.original = items else j.sources[fetch.need[j.n]] = items end
        j.n += 1
        local dept = fetch.need[j.n]
        if dept then
            request(j, fetch.colls[dept])
        elseif assemble(j, fetch) then
            j.verify = true
            request(j, j.dst)
        else
            V.fail_uniform("These pieces do not form a complete uniform. Try another combination.")
        end
    end
end
