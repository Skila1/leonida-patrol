local vise = {}
-- MODULES
local function noop() end
local function no() return false end
local V, C, occupants, prisoners = {}, {SEARCH_CAR_M=4, SEARCH_AREAS={driver={name="seat"}}, SEARCH_ORDER={"driver"}}, {}, {}
local menu, active, orders, full = nil,nil,{},false
local function call(name, sig, a,b)
    if name=="PED::IS_PED_IN_ANY_VEHICLE" then return true,occupants[a]~=nil end
    if name=="VEHICLE::GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS" then return true,3 end
    if name=="VEHICLE::GET_PED_IN_VEHICLE_SEAT" then return true,if b==0 then "guest" else nil end
    return true
end
local M={V=V,C=C,valid=function(h) return h~=nil end,vehicle=function(p) return occupants[p] end,
    driver=function(car) return if car=="patrol" and occupants.me=="patrol" then "me" else nil end,
    dead=no,cop=no,call=call,prisoners=function() return prisoners end,free=function(car) return car=="patrol" and not full end,
    hint=noop,log=noop,lock=noop,buffer=tostring,follow=noop,speed=function() return 0 end,
    distance=function(me,car) return if car=="patrol" then 3 else 2 end,
    task=function(_,_,ped,car,ms,seat) orders[ped]=seat return true end,
    ui={is_menu_open=no,menu=function(rows,opts) menu={rows=rows,select=opts.on_select} return true end},
    stop=function() return active end,begin=function(kind,veh,ped) active={driver=ped,record={name="passenger",contraband={}}} end}
V.cuffs_busy=no
V.ai=function() return true end
V.foot_record,V.foot_contact=noop,noop
V.nearby_peds=function() return {"guest","guest","bystander"} end
V.senior=function() return true end
V.search_area=function() return "driver",0 end
V.search_vehicle=function(s) V.searching={s=s} end
V.search_tick=function(s) s.record.searched=true V.searching=nil end
V.make_case=function(r) return {found=r.searched} end
require("leonida_patrol_custody")(M)
for i=1,3 do prisoners[i]={ped="p"..i,name="P"..i,stage="cuffed",timer=0,case={}} end
occupants.me="patrol"
V.update_custody("me",0.1)
for _,p in prisoners do V.board_tick(p,"me","patrol",0.1) end
assert(orders.p1==1 and orders.p2==2 and orders.p3==nil)
occupants.me=nil
occupants.p1="patrol"
V.board_tick(prisoners[1],"me",nil,0.1)
assert(prisoners[1].stage=="in_car")
full=true
prisoners[2].timer=16
V.board_tick(prisoners[2],"me",nil,0.1)
assert(prisoners[2].stage=="cuffed" and not prisoners[2].seat)
full=false
assert(V.custody_key("me"))
menu.select(1)
assert(prisoners[2].seat==2)
local r={name="driver"}
V.retain_car({vehicle="car",driver="p1",record=r}, prisoners[1])
occupants.guest="car"
assert(V.custody_key("me"))
assert(menu.rows[1].text=="Stop passenger 1" and menu.rows[2].enabled==false)
menu.select(1)
occupants.guest=nil
V.update_custody("me",1)
assert(active.driver=="guest" and active.foot and not active.record.contraband)
active=nil
assert(V.custody_key("me"))
assert(menu.rows[1].text=="Search entire vehicle")
menu.select(1)
assert(V.searching.s.record==r)
V.update_custody("me",0.5)
assert(prisoners[1].case.found and not prisoners[2].case.found)
V.release_cases()
assert(not V.case_car("car"))
print("Rear seats, passenger exit, retained vehicle and late evidence passed")
