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
local transmissions,drives,exits,fights,blips=0,0,0,0,0
local visible,protected={},{}
local fallback=false
local swim,sea,aboard=false,false,false
local presets=0
local V={calmed={},backups={},shop_touched={},native_jobs={},dispatch={transmit=function() transmissions+=1 end},
    senior=function() return senior end,nearby_peds=function() return peds end,
    nearby_vehicles=function() return cars end,road_node=function(x,y,z) return {x,y,z,0} end,
    ground_z=function() return 0 end,engine_on=noop,create_ped=function(...) return spawn(peds,...) end,
    keep_driver=noop,native_give=function(h,id,opts) opts.on_done(true) return true end,
    make_visible=function(h) visible[h]=true end,
    remove_blip=function(id) assert(id) blips-=1 end,
    ai=function(_,name,sig,h,target)
        if name=="TASK::TASK_VEHICLE_DRIVE_TO_COORD" then
            assert(seat[h]==target)
            drives+=1
        elseif name=="TASK::TASK_LEAVE_ANY_VEHICLE" then
            seat[h]=nil
            exits+=1
        else
            assert(target=="hostile")
            if name=="TASK::TASK_VEHICLE_SHOOT_AT_PED" then shots+=1 else fights+=1 end
        end
        return true
    end,
    shop_dress_fast=noop,delete_entity=function(h) model[h]=nil end,tick_me="player"}
local function call(name,sig,h,other,idx)
    if name=="PED::IS_PED_SWIMMING" then return true,swim end
    if name=="WATER::GET_WATER_HEIGHT_NO_WAVES" then return true,sea end
    if name=="VEHICLE::IS_THIS_MODEL_A_BOAT" then return true,aboard end
    if name=="VEHICLE::_APPLY_VEHICLE_PRESET_BY_HASH" then presets+=1 end
    if name=="ENTITY::IS_ENTITY_VISIBLE" then return true,visible[h]==true end
    if name=="ENTITY::GET_ENTITY_ALPHA" then return true,if visible[h] then 255 else 0 end
    if name=="ENTITY::SET_ENTITY_CAN_BE_DAMAGED_BY_RELATIONSHIP_GROUP" then
        if fallback then return false end
        assert(other==false and idx==100)
        protected[h]=true
    end
    if name=="ENTITY::SET_ENTITY_INVINCIBLE" then protected[h]=other end
    if name=="PED::IS_PED_IN_COMBAT" then return true,h=="hostile" and other=="player" and attacking end
    if name=="MISC::IS_POSITION_OCCUPIED" then return true,false end
    if name=="STREAMING::HAS_MODEL_LOADED" then return true,true end
    if name=="ENTITY::GET_ENTITY_MODEL" then return true,model[h] end
    if name=="PED::SET_PED_INTO_VEHICLE" then seat[h]=other end
    return true,100
end
local M={V=V,C={PATROL_CARS={"A","B"},GHOST_MODEL="Cop"},call=call,
    mark=function() blips+=1 return blips end,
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
assert(#cars==3 and #peds==4 and drives==3 and exits==3 and blips==3)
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
assert(patrol==5 and drives==9 and exits==10 and blips==7)
for h in model do assert(visible[h] and protected[h]) end
visible[cars[1]]=false
attacking=false
local previous=fights
xyz.player={200,0,0}
ticks(480)
assert(visible[cars[1]] and fights>previous and next(model))
xyz.player={301,0,0}
ticks(570)
assert(next(model))
xyz.player={300,0,0}
ticks(1)
xyz.player={301,0,0}
ticks(570)
assert(next(model))
ticks(32)
assert(next(model)==nil and blips==0)
-- An independent response at the next incident survives the first one's expiry.
peds,cars,seat,protected={"hostile"},{},{},{}
xyz.player={0,0,0}
attacking,senior,fallback=true,false,true
ticks(210)
assert(#cars==3 and blips==3)
for h in model do assert(protected[h]) end
xyz.player={350,0,0}
ticks(240)
assert(#cars==6 and blips==6)
ticks(390)
assert(blips==3 and not model[cars[1]] and model[cars[6]])
duty=false
ticks(1)
assert(next(model)==nil and blips==0)
peds,cars,seat,protected={"hostile"},{},{},{}
duty,senior,swim,sea=true,true,true,true
V.ground_z=function() return -8 end
local oldDrives,oldExits=drives,exits
ticks(290)
assert(#cars==6 and presets==5 and #peds==13)
assert(drives==oldDrives and exits==oldExits)
for _,h in cars do assert(model[h]~="A" and model[h]~="B") end
V.clear_response()
swim=false
aboard=true
seat.player="boat"
model.boat="myBoat"
assert(V.on_water("player"))
assert(V.request_marine("player"))
V.clear_response()
seat.player=nil
aboard=false
peds,cars={"hostile"},{}
senior=false
V.ground_z=function() return 0 end
ticks(180)
assert(#cars==0,"road units must reject submerged candidate sites")
print("PASS: marine patrol, tactical crews, boat recognition and shoreline exclusion")
print("PASS: automatic backup, visibility, friendly fire, driving, exits, air cover and independent scene timers")
