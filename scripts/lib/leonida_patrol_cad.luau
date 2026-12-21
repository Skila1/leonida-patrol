-- Dispatch assignments require HQ. Senior officers can review cases on mobile CAD.
-- The board projects station and POI coordinates into the same world grid
-- as the incident blips on the game's pause map.
return function(M: any)
    local C,V,D=M.C,M.V,M.V.dispatch
    local data=D.data
    local tabs={"Call queue","Unit board","Reports","Internal affairs","Current shift","Radio log"}
    local headers={"OPEN INCIDENTS","FIELD UNITS","CASE HISTORY","OPEN INQUIRIES","PATROL & CUSTODY","TRANSMISSIONS"}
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
    local selected={1,1,1,1,1,1}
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
        if p.tab==6 then return data.radio end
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
        if p.tab==6 then return row.details,row.title,mint end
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
            local assigned={}
            for _,id in c.units do table.insert(assigned,data.units[id].code) end
            if c.guard then table.insert(assigned,"Guard") end
            local status=if #assigned==0 then "Awaiting response" else table.concat(assigned," + ")
            return "#"..c.id.."   "..c.source.."   /   "..c.place.."   /   "..status,
                c.details.."  "..(if #assigned>=c.needed then "Fully assigned." else (c.needed-#assigned).." unit(s) still needed.")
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
        local cx,cy,scale=-2850,0,0.03
        local path="leonida_patrol/dispatch.png"
        if p.zoom and V.chartCrop and V.recording then
            local focus=target or (p.tab==2 and data.units[p.sel]) or p
            local sx=math.clamp(math.floor(1236+(focus.x+2850)*0.09-412),0,1648)
            local sy=math.clamp(math.floor(768-focus.y*0.09-256),0,1024)
            path..="#"..sx..","..sy..",824,512"
            cx,cy,scale=(sx+412-1236)/0.09-2850,(768-sy-256)/0.09,0.09
        end
        if not p.zoom or (V.chartCrop and V.recording) then
            V.picture(path,x,y,w,h,{255,255,255,1})
        end
        if p.zoom and (not V.chartCrop or not V.recording) then
            cx,cy,scale=(target or p).x,(target or p).y,0.09
            for i=1,9 do draw.rect(x+w*i/10,y,1,h,line) end
            for i=1,7 do draw.rect(x,y+h*i/8,w,1,line) end
        end
        p.pins={}
        local function point(a,b)
            local xx=x+w/2+(a-cx)*scale
            local yy=y+h/2-(b-cy)*scale
            if xx<x+8 or xx>x+w-12 or yy<y+12 or yy>y+h-12 then return nil end
            return xx,yy
        end
        draw.round_rect(x+10,y+10,140,32,4,base)
        put(if p.zoom then "LOCAL" else "LEONIDA",x+18,y+19,13,muted)
        put("N",x+w-34,y+16,13,ink)
        for i,st in M.stations do
            local a,b=point(st.x,st.y)
            if a then
                draw.rect(a-4,b-4,9,9,blue)
                if (i<=5 or p.zoom) and a<x+w-154 then
                    local name=V.station_name(st):gsub(" Police Department"," PD"):gsub(" Sheriff's Department"," SO"):gsub(" National Coast Guard"," CG")
                    put(name,a+9,b-6,10,muted)
                end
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
                table.insert(p.pins,{x=a,y=b,call=c})
                if c==target then draw.shape("circle",a-14,b-14,28,28,{255,255,255,0.35}) end
                draw.shape("circle",a-7,b-7,14,14,priority[c.priority])
                put("#"..c.id,if a>x+w-61 then a-50 else a+11,b-13,12,ink)
            end
        end
        local a,b=point(p.x,p.y)
        if a then draw.rect(a-5,b-5,11,11,ink) end
        draw.round_rect(x+10,y+h-34,361,30,4,base)
        put("PD",x+18,y+h-23,12,blue)
        put("UNITS",x+80,y+h-23,12,mint)
        put("P1",x+166,y+h-23,12,red)
        put("P2",x+219,y+h-23,12,gold)
        put("P3",x+268,y+h-23,12,blue)
        put("YOU",x+314,y+h-23,12,ink)
    end

    local function origin(p)
        local draw=V.UI.draw
        local w,h=if p.hq then 1480 else 1190,if p.hq then 904 else 756
        return (draw.width()-w)/2,(draw.height()-h)/2,w,h
    end
    local function paint(p)
        local draw=V.UI.draw
        local x,y,w,h=origin(p)
        local _,title,_,nextXP=D.rank()
        local accent=if p.hq then mint else gold
        local function text(t,dx,dy,size,color,width)
            V.put(t,x+dx,y+dy,size,"condensed",color or ink,nil,width)
        end
        local function body(t,dx,dy,width)
            draw.text(t,x+dx,y+dy,{size=V.cap(15,"plain"),capline=true,wrap=width,line_gap=5,color=muted})
        end
        draw.round_rect(x,y,w,h,10,base)
        draw.rect(x,y,w,4,accent)
        V.picture("leonida_patrol/seal.png",x+25,y+12,55,55,{255,255,255,1})
        text("LEONIDA    /    PUBLIC SAFETY",92,16,11,accent)
        text(if p.hq then "Dispatch operations" else "Patrol records   •   CAD",92,36,22,ink)
        if p.hq then
            text(title.."     "..data.xp..(if nextXP then " / "..nextXP else "").." XP     "..#data.units.." units     "..data.closed.." cleared",740,30,16,muted,630)
        else
            text(M.rank(M.xp()).."    /    "..M.xp().." XP",710,30,16,muted,380)
        end
        text("×",w-50,24,22,ink)
        for i,id in p.pages do
            local left=30+(i-1)*210
            local active=id==p.tab
            text(tabs[id],left,88,16,if active then ink else muted)
            if active then draw.rect(x+left,y+115,184,3,accent) end
        end
        local rows=entries(p)
        p.painted=table.clone(rows)
        local first=math.max(1,p.sel-8)
        local head=if p.detail=="assign" then "Assign  /  "..p.call.title elseif p.detail then "Disposition" else headers[p.tab]
        text(head,32,144,16,accent,432)
        text((if #rows>0 then p.sel else 0).." / "..#rows,510,145,13,muted)
        for i=first,math.min(first+8,#rows) do
            local ay=186+(i-first)*52
            local name,status,col=caption(p,rows[i])
            draw.round_rect(x+30,y+ay,570,47,4,if p.sel==i then {40,75,100,1} else surface)
            if p.sel==i then draw.rect(x+30,y+ay,4,47,accent) end
            text(name,46,ay+15,16,ink,382)
            text(status,436,ay+16,13,col,150)
        end
        if #rows==0 then text("No entries",46,202,16,muted) end
        local heading,description=info(p,rows[p.sel])
        if p.hq then
            map(p,x+626,y+140,824,512)
            text(heading,32,677,18,ink,1400)
            body(description,32,711,1390)
            draw.round_rect(x+30,y+771,w-60,46,5,surface)
            text(if p.message and not string.find(p.message,"   /   ",1,true) then "SYSTEM" else "RADIO   01",44,787,13,mint)
            text(p.message or D.notice or "Channel clear",165,785,15,ink,1250)
        else
            draw.round_rect(x+625,y+140,535,512,6,surface)
            text(if p.tab==4 then "PROFESSIONAL STANDARDS" else "OFFICER COPY",651,170,13,gold)
            text(heading,651,211,20,ink,480)
            draw.rect(x+651,y+256,480,1,line)
            body(description,651,282,475)
            local current=rows[p.sel]
            if p.tab==5 and current and current.paths then
                draw.rect(x+651,y+349,480,5,line)
                draw.rect(x+651,y+349,480*current.fraction,5,gold)
                text("ACTIVITY",651,379,12,muted)
                text("XP EACH",950,379,12,muted)
                text("NEEDED",1060,379,12,muted)
                for i,path in current.paths do
                    local top=379+i*45
                    text(path.label,651,top,15,ink,288)
                    text(tostring(path.xp),950,top,15,muted)
                    text(tostring(path.count),1060,top,15,gold)
                end
            elseif p.tab==5 and V.hud then
                local stats=V.hud
                for i,item in {{"Arrests",stats.arrests},{"Citations",stats.citations},{"Pursuits won",stats.pursuits},{"In custody",stats.prisoners}} do
                    text(item[1],651,360+42*i,14,muted)
                    text(tostring(item[2] or 0),1070,360+42*i,15,ink)
                    draw.rect(x+651,y+386+42*i,480,1,line)
                end
            end
            if p.tab==4 then
                text("IA arrests     "..data.arrests.."      /      Next promotion in "..(3-data.arrests%3),651,536,15,muted,472)
            end
            if p.message then body(p.message,651,585,475) end
        end
        draw.rect(x+30,y+h-75,w-60,1,line)
        local action=if p.detail then "Confirm" elseif p.tab==1 then "Assign" elseif p.tab==2 then "Patrol / recall" elseif p.tab==4 then "Investigate" elseif p.tab==5 and rows[p.sel] and rows[p.sel].station then "Route" else "Next"
        text(if V.pad then "Left/right   Tabs      Up/down   Select" else "Click to select    •    Right-click to go back",32,h-45,14,muted,430)
        local buttons={if V.pad then "B   Back" else "Back",if V.pad then "A   "..action else action}
        if p.hq then
            table.insert(buttons,if V.pad then "Y   Zoom" else "Zoom")
            table.insert(buttons,if V.pad then "X   Route" else "Route")
        end
        for i,label in buttons do
            local dx=w-22-i*178
            draw.round_rect(x+dx,y+h-59,164,40,4,if i==2 then accent else surface)
            text(label,dx+14,h-46,14,if i==2 then base else ink,139)
        end
        if #rows>9 then text("▲     ▼",400,143,14,ink) end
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
        local mouse=V.mouse(p)
        local accept,close,route,zoom=false,false,false,false
        if mouse then
            local x,y,w,h=origin(p)
            local dx,dy=mouse.x-x,mouse.y-y
            close=mouse.back or (mouse.left and dx>w-70 and dx<w and dy>0 and dy<65)
            if mouse.left and dy>=h-59 and dy<h-19 then
                local i=math.ceil((w-22-dx)/178)
                local offset=dx-(w-22-i*178)
                if offset>=0 and offset<164 then
                    close,accept,zoom,route=i==1,i==2,i==3,i==4
                end
            elseif mouse.left and dy>=72 and dy<120 and not p.detail then
                local tab=p.pages[1+math.floor((dx-30)/210)]
                if tab then p.tab=tab back(p) end
            elseif mouse.left and dx>=30 and dx<600 and dy>=186 and dy<654 and (dy-186)%52<47 then
                local i=math.max(1,p.sel-8)+math.floor((dy-186)/52)
                local row=entries(p)[i]
                if row and p.painted and p.painted[i]==row then
                    accept=p.sel==i
                    p.sel=i
                    p.message=nil
                end
            elseif mouse.left and dx>=390 and dx<470 and dy>128 and dy<180 then
                p.sel+=if dx<427 then -1 else 1
            elseif mouse.left and p.hq and dx>=626 and dx<1450 and dy>=140 and dy<652 then
                local hit=nil
                for _,pin in p.pins or {} do
                    if (mouse.x-pin.x)^2+(mouse.y-pin.y)^2<16^2 then hit=table.find(data.calls,pin.call) break end
                end
                if hit and not p.detail then
                    p.tab,p.sel,p.message=1,hit,nil
                else zoom=true end
            end
        end
        if close or (I.pressed("back") and not p.blockBack) then
            if p.detail then back(p) return true end
            if p.locker then return V.open_panel("locker",0) end
            return false
        end
        if not p.detail and (I.pressed("left") or I.pressed("right")) then
            p.tab=p.pages[(table.find(p.pages,p.tab)-1+(if I.pressed("left") then -1 else 1))%#p.pages+1]
            back(p)
        end
        local rows=entries(p)
        p.sel=math.clamp(p.sel,1,math.max(#rows,1))
        if p.hq and (zoom or I.pressed("extra")) then p.zoom=not p.zoom end
        if #rows>0 then
            if I.pressed("up") or I.pressed("down") then
                p.sel=(p.sel-1+(if I.pressed("up") then -1 else 1))%#rows+1
                p.message=nil
            elseif p.hq and (route or I.pressed("alt")) then
                p.action={route=currentCall(p) or false}
            elseif (accept or (not p.blockAccept and I.pressed("accept"))) and p.shown==rows[p.sel] then
                p.action={row=rows[p.sel]}
                p.blockAccept=true
            end
        end
        if not p.detail then selected[p.tab]=p.sel end
        return true
    end

    local function execute(p,a)
        if a.route~=nil then
            local c=a.route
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
            if #row.units+(if row.guard then 1 else 0)>=row.needed then return "Fully assigned. Use the Unit board to recall a responder." end
            p.detail,p.call,p.sel="assign",row,1
            for i,u in data.units do if D.available(u) then p.sel=i break end end
            return "Choose an available unit."
        elseif p.tab==2 then
            if not p.hq then return "HQ access required." end
            return if row.status=="Available" then D.patrol(row) else D.recall(row)
        elseif p.tab==4 then
            if not V.senior() then return "Senior Officer access required." end
            if row.step<3 then return D.investigate(row,nil) end
            p.file,p.detail,p.sel=row,"decision",1
            return "Confirm the disposition. Back cancels."
        end
        if p.tab==5 and row.station then
            V.set_route(row.station.x,row.station.y,row.station.z)
            return "Station waypoint set."
        end
        local list=entries(p)
        if #list>0 then
            p.sel=p.sel%#list+1
            selected[p.tab]=p.sel
        end
        return nil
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
        if hq then D.start() end
        local pages=if hq then {1,2,6} else {5,3,4}
        local p={id=if hq then "dispatch" else "cad",hq=hq,locker=locker,x=x,y=y,localUnits={},
            pages=pages,tab=pages[1],sel=selected[pages[1]],patrol={},revision=0,refresh=0,step=step,
            paint=function(self,top)
                if not top then return end

                local key=table.concat({self.revision,self.tab,self.sel,self.detail or "",self.zoom and 1 or 0,V.pad and 1 or 0},"/")
                V.record_list(self,key,paint)
                self.shown=self.painted and self.painted[self.sel]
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
        if p.hq then p.localUnits=V.patrol_positions() pins() return end
        local _,nextXP=M.rank(M.xp())
        p.patrol={{title="Officer status",details=M.rank(M.xp()).." on duty. "..(if nextXP then (nextXP-M.xp()).." XP to promotion." else "Highest patrol rank.")}}
        table.insert(p.patrol,V.promotion_track())
        local index,distance=M.nearest(me)
        if index and M.stations[index] then
            local station=M.stations[index]
            table.insert(p.patrol,{title="Nearest station",details=V.station_name(station).."   /   "..math.floor(distance).." m away.",station=station})
        end
        local s=M.stop()
        if s then
            local r=s.record
            table.insert(p.patrol,{title=r.name,details=(if s.foot then "On foot" else "Vehicle "..tostring(r.plate))
                .." / "..s.stage.." / "..(if r.checked then (if r.warrant then "Active warrant" else "No warrants") else "ID not checked")})
        end
        for _,q in M.prisoners() do
            table.insert(p.patrol,{title=q.name,details="Custody / "..q.stage..(if q.seat then " / rear seat "..q.seat else "")})
        end
    end
    function V.close_cad()
        clearPins()
        D.flush()
        V.dispatching=false
    end
end
