-- Dispatch assignments require HQ. Senior officers can review cases on mobile CAD.
-- The board projects station and POI coordinates into the same world grid
-- as the incident blips on the game's pause map.
return function(M: any)
    local C,V,D=M.C,M.V,M.V.dispatch
    local data=D.data
    local tabs={"Incidents","Units","Reports","Internal affairs","Patrol"}
    local ink={233,241,247,1}
    local muted={151,174,193,1}
    local blue={95,200,246,1}
    local mint={97,225,186,1}
    local red={255,119,106,1}
    local gold={255,202,114,1}
    local base={10,21,32,0.98}
    local surface={18,35,50,1}
    local line={38,59,76,1}
    local priority={red,gold,blue}
    local guardRow={guard=true}
    local markers={}
    local selected={1,1,1,1,1}
    local function atHQ(me)
        local index,d=M.nearest(me)
        local station=index and M.stations[index]
        return station and (station.kind=="police" or station.kind=="sheriff") and station.builtin~="coast_guard_southwind"
            and d<=C.STATION_RADIUS_M and not M.vehicle(me)
    end
    local function clearPins()
        for _,id in markers do V.remove_blip(id) end
        markers={}
    end
    local function pins()
        local current={}
        for _,c in data.calls do
            current[c.id]=true
            if not markers[c.id] then
                markers[c.id]=M.ui.blip({coords={x=c.x,y=c.y,z=c.z},style=C.BLIP_STYLE_WAYPOINT,
                    color=if c.priority==1 then C.COLOR_RED else C.COLOR_YELLOW,icon="callout"})
            end
        end
        for i,id in markers do
            if not current[i] then V.remove_blip(id) markers[i]=nil end
        end
    end

    local function entries(p)
        if p.detail=="assign" then
            local rows=table.clone(data.units)
            if p.call.major and D.rank()==4 then table.insert(rows,guardRow) end
            return rows
        elseif p.detail=="decision" then
            return {"Authorize IA arrest","Dismiss and reinstate"}
        end
        if p.tab==1 then return data.calls end
        if p.tab==2 then return data.units end
        if p.tab==3 then return data.reports end
        if p.tab==4 then return data.cases end
        return p.patrol
    end
    local function caption(p,row)
        if type(row)=="string" then return row,"",ink end
        if row.guard==true and not row.title then return "National Guard","Support",gold end
        if p.detail=="assign" or p.tab==2 then
            return row.code.."   "..row.name,row.status,if D.available(row) then mint else gold
        elseif p.tab==1 then
            return "P"..row.priority.."   "..row.title,if row.guard or #row.units>0 then (#row.units+(if row.guard then 1 else 0)).."/"..row.needed else row.source,priority[row.priority]
        elseif p.tab==4 then
            return "Officer "..row.name,row.step.."/3",gold
        end
        return row.title,"",ink
    end
    local function currentCall(p)
        if p.detail=="assign" then return p.call end
        if p.tab==1 then return data.calls[p.sel] end
        if p.tab==2 then
            local unit=data.units[p.sel]
            for _,c in data.calls do if unit and unit.job==c.id then return c end end
        end
        return nil
    end
    local function info(p,row)
        local c=currentCall(p)
        if c and p.detail~="assign" then
            return "#"..c.id.."   "..c.source.."   /   "..c.place,
                c.details.."  "..#c.units.." local units. "..math.max(0,c.needed-#c.units-(if c.guard then 1 else 0)).." still needed. "..(if c.guard then "National Guard deployed." else "")
        end
        if not row then return "No entries","New activity will appear here." end
        if p.detail=="decision" then return "Confirm decision",p.file.finding end
        if row.guard then return "National Guard","Provide evacuation and perimeter support. One local lead still required." end
        if p.detail=="assign" or p.tab==2 then
            return row.rank.." "..row.name,row.code.."  /  "..row.status..(if row.patrol then " near "..row.patrol.place else "")
        elseif p.tab==4 then
            local step=({"Audit GPS and intake","Review body camera","Interview officer","Decide case"})[row.step+1]
            return row.suspect.."   /   "..step,row.finding or "No intake signature. Check the unit log before reaching a conclusion."
        end
        return row.title,row.details
    end

    local function map(p,x,y,w,h)
        local draw=V.UI.draw
        local function put(text,xx,yy,size,color)
            V.put(text,xx,yy,size,"bold",color)
        end
        draw.rect(x,y,w,h,{13,30,42,1})
        local target=currentCall(p)
        local cx,cy,span=-1800,400,16500
        if p.zoom then
            cx,cy,span=if target then target.x else p.x,if target then target.y else p.y,4400
        end
        local scale=(h-42)/span
        local function point(a,b)
            local xx=x+w/2+(a-cx)*scale
            local yy=y+h/2-(b-cy)*scale
            if xx<x+8 or xx>x+w-12 or yy<y+12 or yy>y+h-12 then return nil end
            return xx,yy
        end
        for i=1,9 do draw.rect(x+w*i/10,y,1,h,line) end
        for i=1,7 do draw.rect(x,y+h*i/8,w,1,line) end
        put(if p.zoom then "LOCAL" else "LEONIDA",x+18,y+16,13,muted)
        put("N",x+w-34,y+16,13,ink)
        -- Sample the real point catalog, reserving draw budget on the stock renderer.
        local step=math.max(1,math.ceil(#V.places/(if V.recording then 24 else 12)))
        for i=1,#V.places,step do
            local pt=V.places[i]
            local a,b=point(pt[2],pt[3])
            if a then draw.rect(a,b,3,3,{70,99,116,1}) end
        end
        for i,st in M.stations do
            local a,b=point(st.x,st.y)
            if a then
                draw.rect(a-4,b-4,9,9,blue)
                if (i<=5 or p.zoom) and a<x+w-154 then put(V.station_name(st):gsub(" Police Department"," PD"),a+9,b-6,10,muted) end
            end
        end
        for _,u in data.units do
            local a,b=point(u.x,u.y)
            if a and u.status~="Suspended" then
                draw.shape("circle",a-4,b-4,9,9,mint)
                if a<x+w-55 then put(u.code,a+7,b+5,10,mint) end
            end
        end
        for _,u in p.localUnits do
            local a,b=point(u.x,u.y)
            if a then draw.rect(a-5,b-5,10,10,mint) end
        end
        for _,c in data.calls do
            local a,b=point(c.x,c.y)
            if a then
                if c==target then draw.shape("circle",a-14,b-14,28,28,{255,255,255,0.35}) end
                draw.shape("circle",a-7,b-7,14,14,priority[c.priority])
                put("#"..c.id,if a>x+w-61 then a-50 else a+11,b-13,12,ink)
            end
        end
        local a,b=point(p.x,p.y)
        if a then draw.rect(a-5,b-5,11,11,ink) end
        put("PD",x+18,y+h-23,12,blue)
        put("UNITS",x+80,y+h-23,12,mint)
        put("P1",x+166,y+h-23,12,red)
        put("P2",x+219,y+h-23,12,gold)
        put("YOU",x+278,y+h-23,12,ink)
    end

    local function paint(p)
        local draw=V.UI.draw
        local x,y=(draw.width()-1480)/2,(draw.height()-904)/2
        local _,title,_,nextXP=D.rank()
        local function text(t,dx,dy,size,color,width)
            V.put(t,x+dx,y+dy,size,"condensed",color or ink,nil,width)
        end
        draw.round_rect(x,y,1480,904,12,base)
        draw.rect(x,y,1480,4,blue)
        text(if p.hq then "LEONIDA    /    DISPATCH HQ" else "LEONIDA    /    MOBILE CAD",32,28,25,ink)
        text(title.."    "..data.xp..(if nextXP then " / "..nextXP else "").." XP     "..#data.units.." units     "..data.closed.." cleared",785,32,17,mint,652)
        for i,tab in tabs do
            local left=30+(i-1)*280
            local active=i==p.tab
            text(tab,left,86,18,if active then ink else muted)
            if active then draw.rect(x+left,y+115,236,3,blue) end
        end
        local rows=entries(p)
        local first=math.max(1,p.sel-8)
        local head=if p.detail=="assign" then "Assign  /  "..p.call.title elseif p.detail then "Disposition" else tabs[p.tab]
        text(head,32,144,20,blue,432)
        text((if #rows>0 then p.sel else 0).." / "..#rows,510,147,14,muted)
        for i=first,math.min(first+8,#rows) do
            local ay=186+(i-first)*52
            local name,status,col=caption(p,rows[i])
            draw.round_rect(x+30,y+ay,570,47,4,if p.sel==i then {40,75,100,1} else surface)
            if p.sel==i then draw.rect(x+30,y+ay,4,47,blue) end
            text(name,46,ay+15,16,ink,382)
            text(status,436,ay+16,13,col,150)
        end
        if #rows==0 then text("No entries",46,202,16,muted) end
        map(p,x+626,y+140,824,512)
        local heading,body=info(p,rows[p.sel])
        text(heading,32,682,19,ink,1390)
        draw.text(body,x+32,y+718,{size=V.cap(15,"plain"),capline=true,wrap=1380,line_gap=4,color=muted})
        text(p.message or D.notice or ("Corrupt officers arrested   "..data.arrests.."    /    Next promotion in "..(3-data.arrests%3)),32,786,16,gold,1410)
        draw.rect(x+30,y+829,1420,1,line)
        local action=if p.detail then "Confirm" elseif p.tab==1 then (if p.hq then "Assign" else "Route")
            elseif p.tab==2 then "Patrol / recall" elseif p.tab==4 then "Investigate" else "Review"
        local help=if V.pad then "Left/right  Tabs      Up/down  Select      A  "..action.."      X  Route      Y  Zoom      B  Back"
            else "Left/right  Tabs      Up/down  Select      Enter  "..action.."      Space  Route      F  Zoom      Backspace  Back"
        text(help,32,854,16,ink,1410)
    end
    local function back(p)
        p.detail,p.file,p.call,p.message=nil,nil,nil,nil
        p.sel=selected[p.tab]
    end
    local function step(p,dt)
        if p.leave or not M.duty() then return false end
        local I=V.UI.input
        if not I.held("accept") then p.blockAccept=false end
        if not I.held("back") then p.blockBack=false end
        if p.action then return true end
        if I.pressed("back") and not p.blockBack then
            if p.detail then back(p) return true end
            if p.locker then return V.open_panel("locker",0) end
            return false
        end
        if not p.detail and (I.pressed("left") or I.pressed("right")) then
            p.tab=(p.tab-1+(if I.pressed("left") then -1 else 1))%#tabs+1
            back(p)
        end
        local rows=entries(p)
        p.sel=math.clamp(p.sel,1,math.max(#rows,1))
        if I.pressed("extra") then p.zoom=not p.zoom end
        if #rows>0 then
            if I.pressed("up") or I.pressed("down") then
                p.sel=(p.sel-1+(if I.pressed("up") then -1 else 1))%#rows+1
                p.message=nil
            elseif I.pressed("alt") then
                p.action={route=currentCall(p) or false}
            elseif not p.blockAccept and I.pressed("accept") and p.shown==rows[p.sel] then
                p.action={row=rows[p.sel]}
                p.blockAccept=true
            end
        end
        if not p.detail then selected[p.tab]=p.sel end
        return true
    end

    local function execute(p,a)
        if a.route~=nil or (p.tab==1 and not p.hq) then
            local c=if a.route~=nil then a.route else a.row
            if not c or not table.find(data.calls,c) then return "Select an active incident to route." end
            V.set_route(c.x,c.y,c.z)
            return "Waypoint set for "..c.place
        end
        local row=a.row
        if p.detail=="assign" then
            local result=if row.guard then D.guard(p.call) else D.assign(p.call,row)
            if #p.call.units+(if p.call.guard then 1 else 0)>=p.call.needed then back(p) end
            return result
        elseif p.detail=="decision" then
            local result=D.investigate(p.file,if row=="Authorize IA arrest" then "arrest" else "dismiss")
            back(p)
            return result
        elseif p.tab==1 then
            if not table.find(data.calls,row) then return "Incident closed." end
            p.detail,p.call,p.sel="assign",row,1
            for i,u in data.units do if D.available(u) then p.sel=i break end end
            return "Choose an available unit."
        elseif p.tab==2 then
            if not p.hq and not V.senior() then return "Unit orders require Senior Officer or a dispatch shift." end
            if not p.hq and row.status~="Patrol" and row.status~="Available" then return "Only HQ can recall responders." end
            return if row.status=="Available" then D.patrol(row) else D.recall(row)
        elseif p.tab==4 then
            if not V.senior() then return "Senior Officer access required." end
            if row.step<3 then return D.investigate(row,nil) end
            p.file,p.detail,p.sel=row,"decision",1
            return "Confirm the disposition. Back cancels."
        end
        return row.details
    end

    function V.open_cad(me,hq,locker)
        if not M.duty() or V.talk_open or V.bk or V.show or V.sync_list then return false end
        if locker then
            if not V.at_station(me) or M.vehicle(me) then return false end
        elseif not M.vehicle(me) or hq then
            M.hint("CAD","Use CAD from a vehicle or station locker.",4)
            return false
        end
        if hq and not atHQ(me) then
            M.hint("DISPATCH","Use a police or sheriff station locker on foot.",5)
            return false
        end
        if hq and (M.stop() or V.inc or V.scene or V.respond or V.search or V.sp) then
            M.hint("DISPATCH","Finish any active call, then use a police HQ locker on foot.",5)
            return false
        end
        local x,y=M.pos(me)
        if not x or not V.UI or not V.ui_ready or (V.UI.busy() and not locker) then return false end
        D.start()
        local p={id=if hq then "dispatch" else "cad",hq=hq,locker=locker,x=x,y=y,localUnits={},
            tab=1,sel=selected[1],patrol={},revision=0,refresh=0,step=step,
            paint=function(self,top)
                if not top then return end
                local row=entries(self)[self.sel]
                self.shown=row
                local key=table.concat({self.revision,self.tab,self.sel,self.detail or "",self.zoom and 1 or 0,V.pad and 1 or 0},"/")
                V.record_list(self,key,paint)
            end,
            onClose=function()
                V.dispatching=false
                D.flush()
                clearPins()
            end}
        if V.panel_open(p) then
            V.dispatching=hq
            M.log("CAD: "..p.id.." open")
            return true
        end
        return false
    end

    function V.cad_tick(me,dt)
        if V.want_cad then
            V.want_cad=false
            if not V.panel then V.open_cad(me,false,false) end
        end
        local p=V.panel
        if not p or (p.id~="cad" and p.id~="dispatch") then return end
        if not M.duty() or (p.hq and not atHQ(me)) or (p.locker and (not V.at_station(me) or M.vehicle(me)))
            or (not p.locker and not M.vehicle(me)) then
            p.leave=true
            return
        end
        if p.action then
            local a=p.action
            p.action=nil
            p.message=execute(p,a)
            p.messageTime=6
            p.revision+=1
        end
        if p.message then
            p.messageTime=(p.messageTime or 0)-dt
            if p.messageTime<=0 then p.message=nil end
        end
        p.refresh-=dt
        if p.refresh>0 then return end
        p.refresh=0.5
        p.revision+=1
        if p.call and not table.find(data.calls,p.call) then back(p) end
        local x,y=M.pos(me)
        if x then p.x,p.y=x,y end
        p.localUnits=V.patrol_positions()
        local _,nextXP=M.rank(M.xp())
        p.patrol={{title=M.rank(M.xp()),details=tostring(M.xp()).." patrol XP. "..(if nextXP then "Next rank at "..nextXP.."." else "Highest patrol rank.")}}
        local s=M.stop()
        if s then
            local r=s.record
            table.insert(p.patrol,{title=r.name,details=(if s.foot then "On foot" else "Vehicle "..tostring(r.plate))
                .." / "..s.stage.." / "..(if r.checked then (if r.warrant then "Active warrant" else "No warrants") else "ID not checked")})
        end
        for _,q in M.prisoners() do
            table.insert(p.patrol,{title=q.name,details="Custody / "..q.stage..(if q.seat then " / rear seat "..q.seat else "")})
        end
        pins()
    end
    function V.close_cad()
        clearPins()
        D.flush()
        V.dispatching=false
    end
end
