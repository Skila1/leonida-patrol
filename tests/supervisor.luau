local vise={}
-- MODULES
local function yes() return true end
local function no() return false end
local function noop() end
local function nils() return {} end
local xp,speed,job,on=1250,0,nil,true
local rows,menu,last,task,hostile=nil,nil,nil,nil,true
local people={}
local kind={id="retail",title="Shoplifting",places={"shop"},on_foot=true}
local place={name="Market",x=1,y=1,z=0}
local C={RANKS={[7]={xp=3750}},BACKUP_UNITS={"2-Adam-12"},CALLOUTS={kind}}
local V={tick_me="me",call_off={},call_weight=function() return 1 end,
    backups={},response_owns=no,senior=yes,dispatch={record=noop,transmit=noop},
    nearby_vehicles=function() return {"cruiser"} end,
    nearby_peds=function() return people end,place_dist=function() return 2 end,
    pick_call_place=function() return place end,kind_by_id=function() return kind end,
    street_spot=function() return 1,1,0 end,make_visible=noop,keep_driver=noop,
    remove_blip=noop,can_secure=no,ai=function(t) task=t return true end,
    create_ped=function() table.insert(people,"caller") return 1 end}
local function drive(car) if car=="cruiser" then return "officer" end end
local function vehicle(h) if h=="officer" then return "cruiser" end end
local function dist(_,h) return if h=="citizen" then 1 else 3 end
local function call(n,s,h)
    if n=="PED::IS_PED_IN_COMBAT" then return true,hostile end
    if n=="TASK::CLEAR_PED_TASKS" then hostile=false end
    if n=="ENTITY::GET_ENTITY_MODEL" then return true,"0x36CB5213A45139F9" end
    return true,true
end
local M={C=C,V=V,log=noop,call=call,mark=noop,buffer=noop,valid=yes,dead=no,is_dead=no,
    speed=function() return speed end,driver=drive,vehicle=vehicle,vehicle_of=vehicle,
    distance=dist,dist_between=dist,cop=function(h) return h=="officer" end,
    stop=function() return job end,xp=function() return xp end,rand=function() return 0 end,
    duty=function() return on end,remove_prompt=noop,pos=function() return 1,1,0 end,
    hint=function(_,text) last=text end,GameUI={prompt_on=noop,menu=function(r,m) rows,menu=r,m return true end}}
require("leonida_patrol_partner")(M)
require("leonida_patrol_supervisor")(M)
V.cancel_respond=function()
    if not V.supervision.assisting then V.clear_supervisor() end
    V.respond=nil
end
V.hunt=function(_,k,p) assert(k==kind and p==place) job={driver="suspect"} return true end
V.scan_cop_near("me")
assert(V.cop_near=="officer")
V.near_citizen="citizen"
assert(not V.prefer_officer("me","officer"))
V.near_citizen=nil
V.open_cop_menu("officer")
assert(not hostile and rows[2]=="Step out for a briefing")
menu.on_select(1,nil,true)
assert(V.cop_menu_open and last:find("lights"))
menu.on_select(2)
assert(task=="leave")
speed=8
V.scan_cop_near("me")
assert(not V.cop_near)
assert(not V.supervisor_offer())
xp=5000
local k,p=V.supervisor_offer()
assert(k.supervisor and p==place and not kind.supervisor)
V.respond={kind=k,place=p}
V.supervisor_arrival("me",V.respond,0.1)
V.supervisor_arrival("me",V.respond,0.1)
assert(V.supervision.cop=="caller")
V.open_cop_menu("caller")
menu.on_select(1,nil,true)
assert(last:find("shoplifter"))
menu.on_select(2)
assert(job and V.supervision.assisting and not V.respond)
V.field_tick("me",0.1)
assert(V.field_directed("caller") and task=="field_walk")
V.open_cop_menu("caller")
assert(rows[2]=="Hold this position" and rows[4]=="Watch the suspect")
menu.on_select(2)
assert(V.field_directed("caller") and task=="field_hold")
job=nil
V.field_tick("me",0.1)
assert(not V.supervision and not V.field_directed("caller"))
people={}
V.respond={kind=k,place=p}
V.supervisor_arrival("me",V.respond,0.1)
V.supervisor_arrival("me",V.respond,0.1)
V.open_cop_menu("caller")
menu.on_select(4)
assert(not job and not V.respond and not V.supervision)
people={}
V.respond={kind=k,place=p}
V.supervisor_arrival("me",V.respond,0.1)
V.supervisor_arrival("me",V.respond,0.1)
V.open_cop_menu("caller")
menu.on_select(3)
V.field_tick("me",0.1)
assert(job and not V.field_directed("caller") and not V.respond)
job=nil
V.field_tick("me",0.1)
on=false
assert(not V.field_range("me","officer") and not V.supervisor_offer())
print("PASS: nearby patrols, friendly approach, briefing, supervisor takeover and release")
