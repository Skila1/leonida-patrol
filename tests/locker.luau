-- Run with the Luau CLI through tests/run_locker.py, which injects the game modules.
local callbacks, storage, held, down, requests = {}, {}, {}, {}, {}
local applied, loads, writes, paints = 0, 0, 0, 0
local accept, insert, ready, duty = true, true, true, true
local nextCollection, released = 100, {}
local function native(name, sig, a, b)
    if name == "MISC::_REQUEST_OUTFIT_COLLECTION" then nextCollection += 1 return nextCollection end
    if name == "MISC::_COPY_PED_OUTFIT_TO_COLLECTION" then return true end
    if name == "MISC::_RELEASE_OUTFIT_COLLECTION" then released[a] = true return end
    if name == "VISE::_LOAD_OUTFIT_COLLECTION" then loads += 1 return true end
    if name == "MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION" then return "req" end
    if name == "MISC::_HAS_OUTFIT_REQUEST_LOADED" then return ready end
    if name == "INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED" then applied += 1 return accept end
    if name == "PED::IS_PED_MALE" then return true end
    if name == "0x015459341C6A1F83" or name == "0x702229C7017811F7" then
        assert(a == nextCollection, "attempt to edit a live uniform")
        writes += 1
        return insert
    end
    error(name)
end
local vise = {
    native = { call = native }, time = {clock = function() return 1 end},
    storage = { get = function(k) return storage[k] end, set = function(k,v) storage[k]=v end,
        remove = function(k) storage[k]=nil end },
    events = { on = function(name, fn) callbacks[name] = fn end,
        emit = function(name, data)
            if name == "lp.outfit.read" then table.insert(requests, data) end
        end },
}
-- MODULES
local function noop() end
local C = { LOCKER = {{id="uniform", text="Shop", info="Open", closes=true}, {id="off", text="Off", info="Leave"}} }
local V = {pay=100, ui_ready=true, block_controls=noop, cap=function(n) return n end, put=noop,
    draw_prompt=function() return 40 end, money=tostring, put_star=function() return 0 end}
local M = { C=C, V=V, log=noop, hint=noop, on_duty=function() return duty end, clock_s=function() return 1 end,
    toasts={}, call=function(...) return true,native(...) end }
local function input(k) return held[k] == true end
V.UI = {
    focus=noop, unfocus=function(p) p:_closed() end, busy=function() return false end,
    input={held=input,pressed=function(k) return down[k] == true end},
    draw={height=function() return 1080 end},
}
require("leonida_patrol_ownui")(M)
require("leonida_patrol_uniform")(M)
require("leonida_patrol_screens")(M)
callbacks["lp.ui.pong"]()
V.put=function() paints+=1 end
held.accept,down.accept=true,true
assert(V.open_panel("shop",0))
local function step()
    local p=V.panel
    assert(p:update(0.2))
    p:draw(true)
    V.ui_flush()
    assert(not V.panel_off)
end
step()
assert(V.shop_pick==nil)
local n=paints
step()
assert(n>0 and paints==n, "static panel redrawn")
held,down={}, {down=true}
step()
assert(V.panel.sel==2 and paints>n)
held,down={accept=true},{accept=true}
step()
assert(V.shop_pick.row.id=="hat")
V.shop_pick=nil
step()
assert(V.shop_pick==nil)
held,down={back=true},{back=true,right=true}
step()
assert(V.panel.id=="locker" and not V.shop_pick)
step()
assert(V.panel.id=="locker")
held,down={},{}
V.panel:_closed()
assert(V.open_panel("shop",0) and V.panel.sel==2, "lost selected uniform row")
V.panel:_closed()
V.own_coll,V.cop_coll,V.uniform_worn=1,2,true
for i=1,12 do
    V.change_piece("player",C.SHOP[1],1)
    V.update_uniform("player",0.03)
end
assert(#requests==0 and V.look_want and not V.fetch)
V.look_want=false
V.restore_selection()
local top=" CC5BC237:8B3A54BC:B7174333"
local legs=" 95ECF885:44E21C90:1D4C528A"
local feet=" 4EFA7DCE:1E2F0834:777EC6EF"
local full=top..legs..feet
local function start()
    V.fetch={need={1},colls={11}}
    V.prepare_uniform("player",V.fetch)
end
local function reply(items)
    local id=string.match(requests[#requests],"^%d+")
    callbacks["lp.outfit.items"](id..items)
    V.update_uniform("player",0.03)
end
start()
reply(full)
reply(feet)
assert(writes==0 and loads==0 and released[nextCollection] and V.cop_coll==2)
start()
reply(full)
reply(full)
reply(feet)
assert(loads==0 and V.cop_coll==2)
start()
insert=false
reply(full)
reply(full)
assert(not V.head_job and loads==0 and not released[2])
insert=true
start()
V.update_uniform("player",4.1)
assert(not V.head_job and V.cop_coll==2)
start()
callbacks["lp.outfit.items"]("999 error")
assert(not V.head_job.answer)
reply(full)
reply(full)
accept=false
reply(full)
assert(applied==1 and V.cop_coll==2 and not released[2])
accept,ready=true,false
start()
reply(full)
reply(full)
reply(full)
V.look_want,V.look_t=true,0
ready=true
V.update_uniform("player",0.03)
assert(applied==1 and V.cop_coll==2)
V.look_want=false
start()
reply(full)
reply(full)
reply(full)
assert(applied==2 and V.cop_coll==nextCollection and released[2])
start()
duty=false
V.take_off_uniform()
assert(not V.head_job and released[nextCollection] and V.dress.what=="own")
V.update_uniform("player",0.03)
assert(not V.uniform_worn and V.own_coll==nil)
print("Locker, renderer cache, input and outfit regression checks passed")

-- Buying protection must leave clothing and pending uniform jobs untouched.
local now, current, jobs = 5, 150, {}
vise.time.clock = function() return now end
vise.events.emit = function(event, payload)
    if event == "lp.rs.locker.kit" then table.insert(jobs, payload) end
end
M.call = function(name)
    if name == "PED::_GET_PED_TOTAL_ARMOUR" then return true, current end
    if name == "0x9B2B5774602469A3" then return true, 150 end
    assert(name == "ENTITY::GET_ENTITY_HEALTH" or name == "ENTITY::GET_ENTITY_MAX_HEALTH", name)
    return true, 180
end
V.hex = function() return "ped" end
V.own_coll, V.cop_coll, V.uniform_worn, duty = 1, 2, true, true
V.outfit_copy = function() error("unexpected wardrobe copy") end
require("leonida_patrol_locker")(M)
callbacks["lp.rs.pong"]("locker")
local initial = V.pay
V.locker_buy("player", 1)
assert(V.pay == initial and #jobs == 0)
current = 30
V.locker_buy("player", 1)
V.locker_buy("player", 1)
assert(V.pay == initial - 150 and #jobs == 1 and jobs[1] == "1 ped 1 0 -")
assert(V.item_queue == nil)
now += 2
V.locker_buy("player", 4)
assert(V.pay == initial - 375 and #jobs == 2 and jobs[2] == "2 ped 1 1 -")
assert(#V.item_queue == 2 and table.find(C.BOOSTS, V.item_queue[1]) and table.find(C.BOOSTS, V.item_queue[2]))
V.update_uniform("player", 0.1)
assert(V.cop_coll == 2 and V.own_coll == 1 and V.uniform_worn and not V.dress)
local prior=applied
V.recover_uniform("attack")
V.recover_uniform("damage")
V.update_uniform("player",0.8)
assert(applied==prior+1 and V.uniform_worn and V.own_coll==1 and V.cop_coll==2)
V.uniform_water(true)
V.update_uniform("player",0.9)
assert(applied==prior+1)
V.update_uniform("player",8)
assert(applied==prior+2)
print("PASS: saved uniform repair and damage cooldown")
local restore = C.SHOP[#C.SHOP]
assert(restore.id == "restore")
local department, balance = V.uniform_pick, V.pay
V.change_piece("player", restore, 1)
assert(V.look_want and V.uniform_pick == department and V.pay == balance and #jobs == 2)
print("Armour, full restock and free reapply checks passed")

local panel={}
V.panel=panel
callbacks["lp.ui.pointer"]("1500,407,1")
assert(V.mouse({})==nil)
local edge=V.mouse(panel)
assert(edge and edge.left and edge.x==1500 and not V.mouse(panel))
V.panel=nil
-- A rejected event must not stop input processing or replay the failed buffer.
local rejected=0
vise.events.emit=function(_,frame)
    if #frame>0 then rejected+=1 error("string exceeds size limit") end
end
V.record(function() V.UI.draw.rect(1,1,1,1) end)
V.ui_flush()
V.ui_flush()
assert(rejected==1)
print("PASS: rejected render event recovered")
