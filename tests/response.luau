local function noop() end
local function yes() return true end
local function no() return false end
local duty,senior,attacking,shots=false,false,true,0
local peds,cars,model,xyz,seat={"hostile"},{},{},{},{}
local function spawn(list,m,x,y,z)
    local h=m..tostring(#list+1)
    table.insert(list,h)
    model[h],xyz[h]=m,{x,y,z}
    return 1
end
local vise={native={call=function(name,sig,...)
    assert(name=="VISE::_CREATE_VEHICLE")
    return spawn(cars,...)
end}}
-- MODULES
local transmissions=0
local V={calmed={},backups={},shop_touched={},native_jobs={},dispatch={transmit=function() transmissions+=1 end},
    senior=function() return senior end,nearby_peds=function() return peds end,
    nearby_vehicles=function() return cars end,road_node=function(x,y,z) return {x,y,z,0} end,
    ground_z=function() return 0 end,engine_on=noop,create_ped=function(...) return spawn(peds,...) end,
    keep_driver=noop,native_give=function(h,id,opts) opts.on_done(true) return true end,
    ai=function(_,name,sig,h,target) assert(target=="hostile") if name=="TASK::TASK_VEHICLE_SHOOT_AT_PED" then shots+=1 end end,
    shop_dress_fast=noop,delete_entity=function(h) model[h]=nil end,tick_me="player"}
local function call(name,sig,h,other,idx)
    if name=="PED::IS_PED_IN_COMBAT" then return true,h=="hostile" and other=="player" and attacking end
    if name=="MISC::IS_POSITION_OCCUPIED" then return true,false end
    if name=="STREAMING::HAS_MODEL_LOADED" then return true,true end
    if name=="ENTITY::GET_ENTITY_MODEL" then return true,model[h] end
    if name=="PED::SET_PED_INTO_VEHICLE" then seat[h]=other end
    return true,100
end
local M={V=V,C={PATROL_CARS={"A","B"},GHOST_MODEL="Cop"},call=call,
    pos=function(h) if xyz[h] then return table.unpack(xyz[h]) end return 0,0,0 end,
    valid=yes,dead=no,driver=noop,vehicle=function(h) return seat[h] end,stop=noop,prisoners=function() return {} end,
    duty=function() return duty end,log=noop}
require("leonida_patrol_response")(M)
local function ticks(n)
    for i=1,n do V.response_tick("player",1/30) end
end
ticks(30)
assert(transmissions==0 and #cars==0)
duty=true
ticks(1)
assert(transmissions==1)
ticks(270)
assert(#cars==3 and #peds==4)
ticks(120)
assert(#cars==3 and transmissions==1)
duty=false
ticks(1)
assert(next(model)==nil)
senior,duty,attacking=true,true,false
peds,cars={"hostile"},{}
ticks(12)
assert(#cars==0)
attacking=true
ticks(285)
assert(#cars==7 and #peds==10 and shots>0 and transmissions==2)
local patrol=0
for _,h in cars do if model[h]=="A" or model[h]=="B" then patrol+=1 end end
assert(patrol==5)
attacking=false
ticks(480)
assert(next(model)==nil)
print("PASS: on-duty attack detection, existing combat, three/five patrol cars, SWAT, air crew, cleanup")
