local saved={}
local vise={storage={get=function(k) return saved[k] end,set=function(k,v) saved[k]=v end}}
-- MODULES
local xp,roll,key,car,scene,menu,task=0,0.1,nil,nil,nil,nil,nil
local function noop() end
local function yes() return true end
local function no() return false end
local V={ui_ready=true,calmed={},places={{"Bank",1,2,3,"bank"},{"Shop",55,55,1,"shop"}},
    UI={busy=no,input={pressed=function(k) return k==key end,held=no},
        draw={width=function() return 1920 end,height=function() return 1080 end,
            shape=noop,rect=noop,text=noop,round_rect=noop}},
    station_name=function() return "Central" end,at_station=yes,remove_blip=noop,
    mouse=noop,picture=noop,block_controls=noop,cap=function(n) return n end,put=noop,
    record_list=function(p,k,paint) paint(p) end,
    ai=function(name) task=name return true end,
    nearby_peds=function() return {"citizen","cop"} end,is_person=yes,
    foot_contact=noop,foot_record=noop,open_foot_menu=noop}
V.panel_open=function(p) V.panel=p return true end
local M={V=V,C={RANKS={{xp=0},{xp=250},{xp=400},{xp=550},{xp=750,name="Senior Officer"},{xp=1100,name="Corporal"}},XP={ticket_proof=50,arrest=100,booking=80,transport=40},STATION_RADIUS_M=30},
    rand=function() return roll end,xp=function() return xp end,
    rank=function(n) return "Officer",1100 end,add_xp=function(n) xp+=n end,
    log=noop,hint=noop,call=noop,duty=yes,vehicle=function() return car end,
    stop=function() return scene end,prisoners=function() return {} end,
    nearest=function() return 1,10 end,stations={{kind="police",x=0,y=0}},
    pos=function() return 0,0 end,valid=yes,dead=no,cop=function(h) return h=="cop" end,
    begin=function() scene={record={name="Test"}} end,distance=function() return 1 end,
    ui={blip=yes,is_menu_open=no,menu=function(_,m) menu=m return true end}}
for _,name in {"dispatch","beat","cad"} do require("leonida_patrol_"..name)(M) end
local D=V.dispatch
local data=D.data
local function press(k)
    local p=V.panel
    p:paint(true)
    key=k
    assert(p:step(0.03))
    key=nil
    V.cad_tick("me",0.1)
    p:paint(true)
end
assert(not V.open_cad("me",false,false))
car="squad"
assert(not V.open_cad("me",true,true))
assert(V.open_cad("me",false,false))
assert(V.panel.tab==5 and #data.calls==0)
press("right")
assert(V.panel.tab==3)
press("accept")
assert(data.units[1].status=="Available")
car=nil
V.cad_tick("me",0.1)
assert(V.panel.leave)
V.panel.onClose()
assert(V.open_cad("me",true,true))
assert(#data.units==3 and #data.calls==3)
assert(data.calls[1].title~=data.calls[2].title)
local function click(dx,dy)
    V.mouse=function() return {x=220+dx,y=88+dy,left=true} end
    press(nil)
    V.mouse=noop
end
click(458,94)
assert(V.panel.tab==6)
click(38,94)
assert(V.panel.tab==1)
click(52,246)
assert(V.panel.sel==2)
click(52,196)
assert(V.panel.sel==1)
click(975,867)
assert(V.panel.zoom)
press("accept")
press("accept")
local c,u=data.calls[1],data.units[1]
assert(u.job==c.id and #c.units==1)
assert(#data.radio==2 and data.radio[1].title==u.code and string.find(data.radio[2].details,c.place,1,true))
D.assign(data.calls[2],u)
assert(#data.radio==2 and #data.calls[2].units==0)
D.recall(u)
assert(#c.units==0 and D.available(u))
D.assign(c,u)
data.xp=95
D.step(30)
assert(data.closed==1 and D.rank()==2 and #data.units==5)
c=data.calls[1]
c.major,c.needed=true,2
D.guard(c)
assert(not c.guard)
data.xp=650
D.start()
assert(#data.units==9)
D.guard(data.calls[2])
assert(not data.calls[2].guard)
press("accept")
press("up")
press("accept")
assert(c.guard)
press("down")
press("accept")
assert(#c.units==1)
D.step(35)
assert(data.closed==2)
local p={name="Sam"}
assert(not D.delegate(p))
V.solo_order("cop")
assert(not task)
xp=750
local tracker=V.promotion_track()
assert(tracker.fraction==0 and tracker.paths[1].count==7 and tracker.paths[3].count==2)
M.C.XP.ticket_proof=0
assert(#V.promotion_track().paths==3)
V.solo_order("cop")
assert(task=="solo_walk")
assert(D.delegate(p) and not D.transfer(p,false))
assert(D.delegate(p) and not D.transfer(p,true))
roll=0.01
for i=1,4 do
    assert(D.delegate(p) and D.transfer(p,true))
    local file=data.cases[1]
    assert(not D.available(data.units[file.officer]))
    D.investigate(file,"arrest")
    assert(file.step==0)
    for _=1,3 do D.investigate(file,nil) end
    D.investigate(file,if i==1 then "dismiss" else "arrest")
    D.investigate(file,"arrest")
    assert(data.arrests==i-1 and #data.cases==0)
    assert(xp==(if i==4 then 1100 else 750))
end
assert(#V.promotion_track().paths==0)
V.panel.onClose()
V.panel=nil
roll=0.75
V.street_tick("me",1)
assert(not V.talk_stop and not V.open_talk)
assert(V.citizen_key("me"))
menu.on_select(1)
assert(not scene and task=="move_along")
roll=0
assert(V.citizen_key("me"))
menu.on_select(1)
assert(scene.record.crime_arrest and scene.foot)
require("leonida_patrol_dispatch")(M)
assert(V.dispatch.data.arrests==3 and #V.dispatch.data.reports<=32)
print("PASS: CAD, dispatch assignments, Guard, solo patrol, refusals, transfers, IA and promotions")
