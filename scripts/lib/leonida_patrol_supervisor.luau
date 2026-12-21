-- Supervisor callouts reuse normal dispatch offers, routes and playable incident logic.
return function(M)
    local V,C=M.V,M.C
    local OFFICER="0x36CB5213A45139F9" -- vise-validate: model-hash
    local briefs={
        retail="Staff are holding a possible shoplifter. Check the evidence and decide whether to charge.",
        loiter="The property manager wants someone removed. Check the owner's account and decide how to proceed.",
        prowler="We've had a report of a vehicle break-in. Check for damage and speak to the witness.",
        barfight="Two parties are giving different accounts of a fight. Separate them and establish who started it.",
    }
    local orders={}
    local countdown,last=0,nil
    local function live(h)
        return h~=nil and M.valid(h) and not M.dead(h)
    end
    function V.can_supervise()
        local threshold=C.RANKS[7]
        return M.duty() and threshold~=nil and M.xp()>=threshold.xp
    end
    function V.supervisor_kind(source,unit)
        if not briefs[source.id] then return source end
        local k=table.clone(source)
        k.supervisor=unit
        k.title="Supervisor requested"
        k.brief=unit.." needs a supervisor. "..source.title.."."
        k.more=nil
        return k
    end
    function V.supervisor_offer()
        if not V.can_supervise() or V.supervision then return nil end
        if countdown>0 then countdown-=1 return nil end
        local options={}
        for _,k in C.CALLOUTS do
            if briefs[k.id] and not V.call_off[k.id] and V.call_weight(k,false,7)>0 then
                table.insert(options,k)
            end
        end
        if #options==0 then return nil end
        local k=options[1+math.floor(M.rand()*#options)]
        if k.id==last and #options>1 then k=options[table.find(options,k)%#options+1] end
        local place=V.pick_call_place(V.tick_me,k.places)
        if not place then return nil end
        countdown,last=3,k.id
        local unit=C.BACKUP_UNITS[1+math.floor(M.rand()*#C.BACKUP_UNITS)]
        return V.supervisor_kind(k,unit),place
    end
    local function brief(r)
        return r.kind.supervisor.." at "..r.place.name..". "..briefs[r.kind.id]
    end
    local function hold(cop)
        return V.ai("field_hold","TASK::TASK_STAND_STILL","h,i32->",cop,60000)
    end
    local function release(job)
        if not job then return end
        V.remove_blip(job.pin)
        if job.cop then
            orders[job.cop]=nil
            V.calmed[job.cop]=nil
            if live(job.cop) then
                V.keep_driver(job.cop,false)
                M.call("TASK::CLEAR_PED_TASKS","h,b->",job.cop,true)
                M.call("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED","buf->",M.buffer(job.cop))
            end
        end
        if job.requested then M.call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",OFFICER) end
    end
    function V.clear_supervisor()
        release(V.supervision)
        V.supervision=nil
    end
    local function takeover(job,me,assist)
        if not job or job~=V.supervision or job.call~=V.respond or not V.can_supervise() then return end
        local r=job.call
        local kind=V.kind_by_id(r.kind.id)
        if M.stop() or V.inc or V.scene or V.sp or V.search then
            M.hint("SUPERVISOR","Finish your active stop first.",4)
            return
        end
        job.assisting=true
        job.support=assist==true
        V.cancel_respond(nil)
        V.remove_blip(job.pin)
        job.pin=nil
        if not V.hunt(me,kind,r.place) then
            V.clear_supervisor()
            M.hint("DISPATCH","No subject located. Request cleared.",5)
            return
        end
        V.dispatch.record("Supervisor assist / "..r.kind.supervisor,kind.title.." at "..r.place.name)
        V.dispatch.transmit(r.kind.supervisor,(if job.support then "I'll cover the subject. " else "You're in charge. ")..briefs[kind.id])
    end
    function V.supervisor_arrival(me,r,dt)
        if not V.can_supervise() then V.cancel_respond("Supervisor unavailable. Reassigning.") return end
        if V.place_dist(me,r.place)>40 and not V.supervision then return end
        local job=V.supervision
        if not job then
            job={call=r,t=0,known={},requested=true}
            V.supervision=job
            for _,ped in V.nearby_peds(me) do job.known[ped]=true end
            M.call("STREAMING::REQUEST_MODEL","u64->",OFFICER)
        end
        job.t+=dt
        if job.cop then
            if not live(job.cop) then V.cancel_respond("Requesting officer unavailable.")
            elseif job.t>=(job.holdAt or 50) then
                hold(job.cop)
                job.holdAt=job.t+50
            end
            return
        end
        if job.spawned then
            for _,ped in V.nearby_peds(me) do
                if not job.known[ped] and ped~=me and live(ped) and not M.vehicle(ped) then
                    local x,y=M.pos(ped)
                    if x and (x-job.x)^2+(y-job.y)^2<36 then
                        local ok,model=M.call("ENTITY::GET_ENTITY_MODEL","h->u64",ped)
                        if ok and type(model)=="string" and string.upper(model)==string.upper(OFFICER) then
                            job.cop=ped
                            M.call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",ped,true,true)
                            V.make_visible(ped,true)
                            V.keep_driver(ped,true)
                            V.calmed[ped]=true
                            hold(ped)
                            V.remove_blip(r.blip)
                            r.blip=nil
                            job.pin=M.mark(ped,C.COLOR_WHITE,"backup")
                            V.cop_scan_timer=0
                            V.dispatch.transmit(r.kind.supervisor,"I'm by the white marker. Come over for the briefing.")
                            return
                        end
                    end
                end
            end
        elseif job.t<8 then
            local ok,loaded=M.call("STREAMING::HAS_MODEL_LOADED","u64->b",OFFICER)
            if ok and loaded then
                if not job.x and not job.tried then
                    job.tried=true
                    job.x,job.y,job.z=V.street_spot(me,r.place)
                end
                if job.x then
                    local success,taken=pcall(V.create_ped,OFFICER,job.x,job.y,job.z+0.4,0)
                    job.spawned=success and taken==1
                end
            end
        end
        if job.t>=10 then
            M.log("supervisor: local officer unavailable, briefing by radio")
            takeover(job,me)
        end
    end
    local function requested(cop)
        return V.supervision and V.supervision.cop==cop
    end
    local function managed(cop)
        for _,b in V.backups do if b.ped==cop then return b end end
        return nil
    end
    function V.field_cop(cop)
        return cop~=V.tick_me and live(cop) and not (V.ghost and cop==V.ghost.ped)
            and (requested(cop) or managed(cop)~=nil or V.response_owns(cop)
                or cop==V.group_ped or M.cop(cop))
    end
    function V.friendly_cop(me,cop)
        if not M.duty() or not V.field_cop(cop) then return end
        local ok,hostile=M.call("PED::IS_PED_IN_COMBAT","h,h->b",cop,me)
        if ok and hostile==true then
            M.call("TASK::CLEAR_PED_TASKS","h,b->",cop,true)
            M.call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",cop,true)
            V.calmed[cop]=true
            M.log("supervisor: officer recognized on-duty player")
        end
    end
    function V.field_range(me,cop)
        if not M.duty() or not me or not V.field_cop(cop) then return false end
        local car=M.vehicle(cop)
        local mine=M.vehicle(me)
        if mine and (car==mine or M.speed(mine)>2) then return false end
        if car and M.speed(car)>2 then return false end
        return M.distance(me,cop)<=(if mine or car then 7 else 4.5)
    end
    function V.prefer_officer(me,cop)
        if not V.field_range(me,cop) then return false end
        if requested(cop) and not V.supervision.assisting then return true end
        if V.searching or V.threat then return false end
        local d=M.distance(me,cop)
        if M.vehicle(me) then return true end
        local s=M.stop()
        if s and live(s.driver) and M.distance(me,s.driver)<=d then return false end
        if V.talk_stop and d>2.5 then return false end
        local citizen=V.near_citizen
        if not s and live(citizen) and M.distance(me,citizen)<math.min(2.9,d) then return false end
        return true
    end
    local function report(cop)
        local job=V.supervision
        if requested(cop) then return brief(job.call) end
        local backup=managed(cop)
        if backup then return backup.unit.." on "..backup.task.." duty. Status: "..backup.phase.."." end
        local s=M.stop()
        if V.od then return "Officer distress call. Help us secure the scene and check the wounded." end
        for _,other in V.nearby_peds(V.tick_me) do
            if other~=cop and other~=V.tick_me and live(other) then
                local ok,fight=M.call("PED::IS_PED_IN_COMBAT","h,h->b",cop,other)
                if ok and fight==true then
                    return "I'm dealing with a hostile subject about "..math.floor(M.distance(V.tick_me,other)).." metres from you."
                end
            end
        end
        if V.scene then return "Traffic accident. Speak to the drivers, check injuries and establish fault." end
        if s then
            local state=if s.cuffed then "Cuffed, awaiting custody." elseif s.stage=="pursuit" then "In pursuit."
                elseif s.record.checked then "ID checked." else "Identity still needs checking."
            return (s.kind.title or "Stop").." / "..s.record.name..". "..state
        end
        if V.inc then return "An incident is open. Talk to the people marked at the scene." end
        if orders[cop] then return "Following your order to "..orders[cop].label.."." end
        if V.response_owns(cop) then return "Responding to an officer under attack. We're securing the area." end
        if V.respond then return "Dispatch has you responding to "..V.respond.kind.title.." at "..V.respond.place.name.."." end
        local car=M.vehicle(cop)
        if car then
            local ok,lights=M.call("VEHICLE::IS_VEHICLE_SIREN_ON","h->b",car)
            if ok and lights then return "Emergency lights are on. No incident details have come through dispatch yet." end
        end
        return "No active incident reported here. We're on routine patrol."
    end
    local function order(cop,mode,label)
        local target=if mode=="watch" then M.stop() and M.stop().driver else V.tick_me
        if not live(target) then return end
        local sent
        if mode=="hold" then sent=hold(cop)
        else sent=V.ai("field_walk","TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",cop,target,30000,3.0,1.7) end
        if not sent then M.hint("OFFICER","Unable to carry out that order.",4) return end
        orders[cop]={mode=mode,label=label,target=target,left=60,check=2}
        V.dispatch.transmit("Unit","Copy, I'll "..label..".")
    end
    function V.finish_order(cop) orders[cop]=nil end
    function V.field_directed(cop)
        return orders[cop]~=nil
    end
    function V.field_tick(me,dt)
        local job=V.supervision
        if job and job.support and M.stop() and live(job.cop) and live(M.stop().driver) then
            job.support=false
            if not orders[job.cop] then order(job.cop,"watch","watch the suspect") end
        end
        if job and job.assisting and not M.stop() and not V.search and not V.sp and not V.inc and not V.scene then
            V.clear_supervisor()
        end
        for cop,o in orders do
            o.left-=dt
            o.check-=dt
            if not live(cop) or o.left<=0 or M.distance(me,cop)>120 or not live(o.target)
                or (o.mode=="watch" and (not M.stop() or M.stop().driver~=o.target)) then
                orders[cop]=nil
                if live(cop) and not M.vehicle(cop) then M.call("TASK::CLEAR_PED_TASKS","h,b->",cop,true) end
            elseif o.check<=0 then
                o.check=2
                if o.mode~="hold" and M.distance(cop,o.target)>5 then
                    V.ai("field_walk","TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",cop,o.target,30000,3.0,1.7)
                end
            end
        end
    end
    function V.release_orders()
        V.clear_supervisor()
        for cop in orders do
            if live(cop) and not M.vehicle(cop) then M.call("TASK::CLEAR_PED_TASKS","h,b->",cop,true) end
        end
        table.clear(orders)
    end
    function V.field_actions(cop,rows,acts)
        local function add(label,action)
            table.insert(rows,label)
            table.insert(acts,action)
        end
        local job=V.supervision
        add("What's going on?",function()
            local text=report(cop)
            M.hint("OFFICER BRIEFING",text,9)
        end)
        if requested(cop) and not job.assisting then
            add("Assist with the investigation",function() takeover(job,V.tick_me,true) end)
            add("Take over the call",function() takeover(job,V.tick_me) end)
            add("Have the unit handle it",function() V.cancel_respond("Unit retained the call. You're available.") end)
            return true
        end
        local partner=V.partner and cop==V.partner.ped
        local backup=managed(cop)
        local assigned=backup or V.response_owns(cop) or requested(cop)
        local car=M.vehicle(cop)
        if V.senior() and not partner then
            if backup then
                add("Clear scene and resume patrol",function()
                    if managed(cop)==backup then V.release_backup("supervisor released unit",false,backup) end
                end)
            elseif car and not assigned then
                add("Step out for a briefing",function()
                    V.ai("leave","TASK::TASK_LEAVE_ANY_VEHICLE","h,i32,i32->",cop,car,0,0)
                    M.hint("OFFICER","Speak to me once I'm out.",4)
                end)
            elseif not car then
                add("Hold this position",function() order(cop,"hold","hold this position") end)
                add("Come with me",function() order(cop,"follow","follow you") end)
                if M.stop() and live(M.stop().driver) then
                    add("Watch the suspect",function() order(cop,"watch","watch the suspect") end)
                end
                if orders[cop] then
                    add("Cancel my order",function()
                        orders[cop]=nil
                        M.call("TASK::CLEAR_PED_TASKS","h,b->",cop,true)
                        M.hint("OFFICER","Standing down.",4)
                    end)
                end
            end
            if not assigned and (not car or M.driver(car)==cop) then
                add("Assign solo patrol",function() orders[cop]=nil V.solo_order(cop) end)
            end
        end
        if M.stop() and V.can_secure(M.stop()) and V.senior() then
            add("Request traffic control",function() V.request_backup(V.tick_me,"lane") end)
        end
        return assigned or car~=nil or M.vehicle(V.tick_me)~=nil
    end
end
