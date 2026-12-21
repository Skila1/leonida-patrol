-- Exercise the live search, citation, gate and towing routines with a small game host.
local function noop() end
local function yes() return true end
local function no() return false end
local senior,consent,busy=true,true,false
local x,y=0,0
local function pos() return x,y,0 end
local function call(name)
    if name=="ENTITY::GET_ENTITY_FORWARD_VECTOR" then return true,0,1 end
    return true,busy
end
local function empty() return {} end
local M={nearby_vehicles=empty}
local function node(a,b,c) return {a,b,c,0} end
local V={road_node=node,nearby_peds=empty,ai=noop,senior=function() return senior end,
    authorize_search=function() return consent,"" end,dispatch={record=noop},note=noop,arrest_justified=yes,
    tick_me="officer",l3_taps=0}
local C={XP={ticket_proof=50,ticket=35,ticket_contested=-10},OFFENSES={
    {text="Suspended",fine=500,proof="checked",applies=no},
    {text="Expired",fine=120,proof="checked",applies=yes}}}
local vise={storage={set=noop},input={pad_just_pressed=yes}}
local stop,prisoners,citations,xp=nil,{},0,0
local function add_xp(n) xp+=n end
local valid,is_dead,hint=yes,no,noop
local in_car,on_duty=true,true
local rows,opts
local GameUI={menu=function(r,o) rows,opts=r,o return true end}
-- PATROL
local s={vehicle="car",record={name="Driver",spot="trunk",contraband={text="Evidence"}}}
local r=s.record
consent=false
V.search_vehicle(s,"officer","driver",0)
assert(not V.searching)
consent=true
senior=false
V.search_vehicle(s,"officer","driver",0)
V.search_tick(s,"officer",6,2)
assert(r.areas.driver and not r.areas.trunk and not r.searched)
senior=true
V.search_vehicle(s,"officer","driver",0)
V.search_tick(s,"officer",1,9)
assert(not r.searched and not V.searching)
V.search_vehicle(s,"officer","driver",0)
V.search_tick(s,"officer",6,2)
assert(r.searched and r.search_ok and r.spot=="trunk")
for _,k in C.SEARCH_ORDER do assert(r.areas[k]) end
local clear={vehicle="car",record={search_illegal=true}}
V.search_vehicle(clear,"officer","driver",0)
V.search_tick(clear,"officer",6,2)
assert(clear.record.searched and not clear.record.search_ok)
s.cuffed,r.checked=true,true
stop=s
V.citation_menu(s)
assert(not rows[1].enabled and rows[2].enabled)
opts.on_select(2,nil,true)
assert(xp==50 and citations==1 and stop==s and s.cuffed)
opts.on_select(2,nil,true)
assert(xp==50)
stop,V.talk_open=nil,false
local file={record=r,cuffed=true}
local q={tickets=file,stage="in_car",ped="driver"}
prisoners={q}
table.insert(C.OFFENSES,{text="Speeding",fine=180,applies=yes})
V.citation_menu(file,q)
assert(not rows[2].enabled and rows[3].enabled)
opts.on_select(3,nil,true)
assert(xp==100 and citations==2 and q.stage=="in_car")
prisoners={}
assert(not tow_clear("me",0,25,0,nil))
assert(not tow_clear("me",0,-5,0,nil))
assert(not tow_clear("me",0,-20,8,nil))
assert(tow_arrived(12,0) and not tow_arrived(25,0) and not tow_arrived(8,9))
V.model_box=function(h) return {lo={-1,-3,-1},hi={1,2,1}} end
local tail,height=hook_offset({car="truck"},"car")
assert(math.abs(tail+5.45)<0.001 and math.abs(height-0.08)<0.001)
local scene={x=0,y=0,z=0,fx=0,fy=1}
local tx,ty=tow_start(scene,"me")
assert(tx==0 and ty==-25)
busy=true
assert(not tow_start(scene,"me"))
busy=false
l3()
assert(V.l3_taps==1 and not V.gate_toggle)
x,y=-2684.6,-3561.5
l3()
assert(V.l3_taps==0 and V.gate_toggle)
V.gate_toggle=nil
x+=31
l3()
assert(V.l3_taps==1 and not V.gate_toggle)
print("PASS: one-pass search, custody citations, tow positioning and gate horn")
