-- Persistent station dispatch simulation. Only plain data is stored. Game
-- handles (including local officers and blips) belong to the live shift.
return function(M: any)
    local V,C,rand = M.V,M.C,M.rand
    local D = {}
    V.dispatch = D
    local ranks = {
        {0,"Call taker",3}, {100,"Dispatcher",5},
        {300,"Senior dispatcher",7}, {650,"Dispatch supervisor",9},
    }
    local names = {"Vega","Chen","Patel","Brooks","Soto","Hayes","Ali","Rios","Bishop","Choi","Singh","Diaz","Hart","Dunn"}
    local events = {
        {"911","Assault in progress",1,"Caller reports a fight outside the entrance. Separate the parties and request medical aid.","Victim treated. Statements taken."},
        {"Report","Vehicle break-in",3,"Owner found a broken window. Check nearby cameras and take a theft report.","Footage secured. Theft report filed."},
        {"Anonymous tip","Suspicious exchange",2,"Unconfirmed exchange near parked cars. Observe and verify before intervening.","Tip checked. Witness statement logged."},
        {"911","Injury collision",1,"Two vehicles blocking a lane. Secure traffic and coordinate EMS.","Road reopened. EMS cleared the scene."},
        {"Report","Shoplifting",2,"Staff have detained a suspect. Collect CCTV and speak to the manager.","Property returned. Incident documented.","shop"},
        {"911","Disorderly customer",2,"A customer is threatening staff. Send a unit to de-escalate.","Parties separated. Staff are safe."},
        {"Anonymous tip","Stolen vehicle sighting",3,"Check a vehicle description against the stolen vehicle register.","Vehicle checked. Owner notified."},
        {"911","Bank robbery",1,"Alarm confirmed. Establish a perimeter and protect civilians.","Perimeter secured. Suspects in custody.","bank",true},
        {"911","Terrorist attack",1,"Multiple emergency calls. Coordinate evacuation and emergency services.","Area secured. Survivors transferred to EMS.",nil,true},
    }
    local state = vise.storage.get("dispatch_v1")
    if type(state) ~= "table" or state.version ~= 1 then
        state = {version=1,xp=0,seq=0,closed=0,arrests=0,calls={},units={},reports={},cases={},next=0}
    end
    local dirty, elapsed = false, 0
    D.data = state
    state.radio = state.radio or {}
    function D.transmit(sender,line)
        table.insert(state.radio,1,{title=sender,details=line})
        if #state.radio>24 then table.remove(state.radio) end
        dirty=true
        -- Use the existing radio speaker selection and the player's voice preference.
        M.hint("RADIO",sender..": "..line,6)
        D.notice=sender.."   /   "..line
        return D.notice
    end

    function D.save()
        vise.storage.set("dispatch_v1",state)
        dirty = false
    end
    function D.rank()
        local level=1
        for i,r in ranks do if state.xp>=r[1] then level=i end end
        return level,ranks[level][2],ranks[level][3],if ranks[level+1] then ranks[level+1][1] else nil
    end
    function D.report(title,details)
        table.insert(state.reports,1,{title=title,details=details})
        if #state.reports>32 then table.remove(state.reports) end
        dirty=true
    end
    local function choose(list)
        return list[1+math.floor(rand()*#list)]
    end
    local function site(kind)
        local list={}
        for _,pt in V.places do
            if not kind or pt[5]==kind then table.insert(list,pt) end
        end
        if #list==0 then list=V.places end
        return if #list>0 then choose(list) else nil
    end
    local function roster()
        local _,_,count=D.rank()
        while #state.units<count do
            local i=#state.units+1
            local pt=site(nil)
            if not pt then return end
            table.insert(state.units,{id=i,code=string.format("L-%02d",i),name=names[i],x=pt[2],y=pt[3],
                status="Available",rank=({"Officer I","Officer II","Officer III"})[(i-1)%3+1]})
            dirty=true
        end
    end
    roster()
    -- The van is a live game entity. An interrupted trip has to be requested again.
    for _,u in state.units do
        if u.status=="Transport" then u.status="Available" end
    end

    local function generate()
        local choices={}
        for _,event in events do
            local used=false
            for _,c in state.calls do if c.title==event[2] then used=true break end end
            if not used then table.insert(choices,event) end
        end
        if #choices==0 then return end
        local event=choose(choices)
        if event[7] and rand()>0.35 and not choices[1][7] then event=choices[1] end
        local pt=site(event[6])
        if not pt then return end
        state.seq+=1
        local c={id=state.seq,source=event[1],title=event[2],priority=event[3],details=event[4],outcome=event[5],
            place=pt[1],x=pt[2],y=pt[3],z=pt[4],major=event[7]==true,age=0,needed=if event[7] then 2 else 1,
            work=if event[7] then 52 else 24,units={}}
        table.insert(state.calls,c)
        dirty=true
        return c
    end
    function D.start()
        roster()
        if #state.calls==0 then
            for _=1,3 do generate() end
            state.next=36
        end
        D.save()
    end
    function D.available(u)
        return u and (u.status=="Available" or u.status=="Patrol")
    end
    function D.assign(c,u)
        if not table.find(state.calls,c) then return "This incident has closed." end
        if not D.available(u) then return "Unit unavailable." end
        if #c.units+(if c.guard then 1 else 0)>=c.needed then return "All required units assigned." end
        u.status,u.job="En route",c.id
        table.insert(c.units,u.id)
        local line="Priority "..c.priority..", "..c.title.." at "..c.place.."."
        local msg=D.transmit("Dispatch",u.code..", respond. "..line)
        D.transmit(u.code,"10-4, en route to "..c.place..".")
        D.save()
        return msg
    end
    function D.guard(c)
        if not table.find(state.calls,c) or not c.major or D.rank()<#ranks then return "Supervisor and major incident required." end
        if c.guard then return "National Guard already assigned." end
        if #c.units>=c.needed then return "All required units assigned." end
        c.guard=true
        D.transmit("Dispatch","National Guard, support local units at "..c.place..". "..c.title..".")
        D.report("National Guard deployed",c.title.." at "..c.place..". Evacuation support and perimeter relief.")
        D.save()
        return "Guard deployed. Send one local unit to lead."
    end
    function D.recall(u)
        if u.status=="Transport" or u.status=="Suspended" then return "Unit unavailable." end
        for _,c in state.calls do
            local i=table.find(c.units,u.id)
            if i then table.remove(c.units,i) end
        end
        u.job,u.status,u.patrol=nil,"Available",nil
        local msg=D.transmit("Dispatch",u.code..", stand down and return to service.")
        D.save()
        return msg
    end
    local function advance(u,x,y,dt,speed)
        local dx,dy=x-u.x,y-u.y
        local dist=math.sqrt(dx*dx+dy*dy)
        if dist<=speed*dt then u.x,u.y=x,y return true end
        u.x+=dx*speed*dt/dist
        u.y+=dy*speed*dt/dist
        return false
    end
    function D.patrol(u,continuing)
        if not D.available(u) then return "Unit unavailable." end
        local pt=site(nil)
        if not pt then return "No patrol area available." end
        u.status,u.patrol="Patrol",{x=pt[2],y=pt[3],place=pt[1]}
        if not continuing then D.transmit("Dispatch",u.code..", patrol the area around "..pt[1]..".") D.save() end
        return u.code.." on patrol near "..pt[1]
    end
    local pending=0
    function D.step(dt)
        pending+=dt
        if pending<0.5 then return end
        dt,pending=pending,0
        elapsed+=dt
        state.next-=dt
        if state.next<=0 and #state.calls<8 and V.dispatching then
            local c=generate()
            state.next=math.max(20,45-D.rank()*5)
            if c then D.notice="New P"..c.priority.."   "..c.title end
        end
        for _,u in state.units do
            if u.status=="Patrol" and u.patrol and advance(u,u.patrol.x,u.patrol.y,dt,38) then D.patrol(u,true) end
        end
        for i=#state.calls,1,-1 do
            local c=state.calls[i]
            c.age+=dt
            local arrived=0
            for _,id in c.units do
                local u=state.units[id]
                if u.status=="En route" and advance(u,c.x,c.y,dt,if c.priority==1 then 125 else 92) then
                    u.status="On scene"
                    D.transmit(u.code,"On scene at "..c.place..". Incident "..c.id..".")
                end
                if u.status=="On scene" then arrived+=1 end
            end
            if arrived>0 and arrived+(if c.guard then 1 else 0)>=c.needed then
                c.work-=dt*(if c.guard then 1.7 else 1)
            end
            local expired=#c.units==0 and c.age>180+c.priority*60
            if c.work<=0 or expired then
                for _,id in c.units do
                    local u=state.units[id]
                    u.job,u.status,u.patrol=nil,"Available",nil
                end
                table.remove(state.calls,i)
                if expired then
                    D.report("Mutual aid • #"..c.id,c.title.." at "..c.place.." transferred to another jurisdiction.")
                else
                    local level=D.rank()
                    local reward=if c.major then 40 else 30-5*c.priority
                    state.xp+=reward
                    state.closed+=1
                    D.report("#"..c.id.." • "..c.title,c.place..". "..c.outcome.."  +"..reward.." dispatch XP")
                    D.notice="Cleared #"..c.id.."   +"..reward.." dispatch XP"
                    if D.rank()>level then
                        roster()
                        local _,title=D.rank()
                        D.notice="Promoted to "..title
                    end
                end
                D.save()
            end
        end
        dirty=true
        if elapsed>=10 then D.save() elapsed=0 end
    end
    -- Use the current rank thresholds and reward settings, including edits made in F4.
    function V.rank_progress()
        local points,base=M.xp(),0
        for _,rank in C.RANKS do
            if rank.xp>points then
                return rank.name,rank.xp-points,(points-base)/(rank.xp-base)
            end
            base=rank.xp
        end
        return nil,0,1
    end
    function V.promotion_track()
        local title,gap,fraction=V.rank_progress()
        if not title then
            return {title="Highest patrol rank",details="You have reached the highest patrol rank.",fraction=1,paths={}}
        end
        local rewards=C.XP
        local paths={}
        for _,item in {
            {"Ticket backed by a check", rewards.ticket_proof},
            {"Lawful arrest", rewards.arrest},
            {"Arrest + station booking", rewards.arrest+rewards.booking},
            {"Arrest + transport", rewards.arrest+rewards.transport},
        } do
            if item[2]>0 then
                table.insert(paths,{label=item[1],xp=item[2],count=math.ceil(gap/item[2])})
            end
        end
        return {title="Next rank   /   "..title,details=gap.." XP remaining. Estimates assume one type of work, with no bonuses or penalties.",fraction=fraction,paths=paths}
    end
    function V.senior()
        local threshold=C.RANKS[5]
        return threshold~=nil and M.xp()>=threshold.xp
    end
    local function freeOfficer()
        for _,u in state.units do
            if D.available(u) then return u end
        end
        return nil
    end
    function D.delegate(p)
        if not V.senior() or p.delegate then return false end
        local u=freeOfficer()
        if not u then return false end
        u.status,u.patrol="Transport",nil
        p.delegate=u.id
        D.transmit("Dispatch",u.code..", prisoner transport for "..p.name..".")
        D.report(u.code.." • Booking",u.rank.." "..u.name.." assigned to "..p.name)
        D.save()
        M.hint("TRANSPORT",u.rank.." "..u.name.." will handle booking for "..p.name..".",6)
        return true
    end
    function D.transfer(p,success)
        local u=state.units[p.delegate]
        if not u then return false end
        p.delegate=nil
        u.status="Available"
        if success and rand()<0.04 then
            u.status="Suspended"
            local file={officer=u.id,name=u.name,suspect=p.name,step=0}
            table.insert(state.cases,1,file)
            D.report("Intake discrepancy",u.code.." reported a handover but "..p.name.." was never booked.")
            M.hint("PROFESSIONAL STANDARDS","A prisoner is missing from intake. Review the case in CAD.",8)
            D.save()
            return true
        end
        D.report(u.code.." • "..(if success then "Booked" else "Cancelled"),u.name.." / "..p.name)
        D.save()
        return false
    end
    function D.investigate(file,decision)
        local idx=table.find(state.cases,file)
        if not idx then return "Case closed." end
        local u=state.units[file.officer]
        local evidence={
            "GPS shows an unscheduled stop. No matching intake signature.",
            "Body camera shows a cash exchange and the suspect leaving the van.",
            "Interview complete. The officer admits accepting payment for release.",
        }
        if file.step<3 then
            if decision then return "Complete the investigation first." end
            file.step+=1
            file.finding=evidence[file.step]
            D.report("IA • "..file.name,file.finding)
            D.save()
            return file.finding
        end
        if decision~="arrest" and decision~="dismiss" then return "Choose a disposition." end
        table.remove(state.cases,idx)
        u.status="Available"
        if decision=="arrest" then
            state.arrests+=1
            u.name=names[1+(u.id+state.arrests+7)%#names]
            D.report("IA arrest • "..file.name,"Internal Affairs arrested "..file.name.." for taking a payoff from "..file.suspect..".")
            if state.arrests%3==0 then
                local _,goal=M.rank(M.xp())
                if goal then M.add_xp(goal-M.xp(),"three corrupt officers arrested") end
            end
        else
            D.report("IA dismissed • "..file.name,"No arrest ordered. Officer returned to duty.")
        end
        D.save()
        return if decision=="arrest" then "Officer arrested by Internal Affairs." else "Investigation closed."
    end
    function D.record(event,details)
        D.report(event,details)
        D.save()
    end
    function D.next_unit()
        return freeOfficer()
    end
    function D.flush()
        if dirty then D.save() end
    end
end
