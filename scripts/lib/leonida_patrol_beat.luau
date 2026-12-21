-- Local street interactions. Do not turn a bystander into a suspect until
-- the decision to refuse, and do not replace an existing stop or call.
return function(M: any)
    local V,C,D=M.V,M.C,M.V.dispatch
    local controlled={}
    local citizen,scan=nil,0
    C.CIVILIAN={id="civilian",title="Civilian contact",on_foot=true,warrant=0,contraband=0}
    local function live(ped)
        return M.valid(ped) and not M.dead(ped)
    end
    local function escort(ped)
        for _,p in M.prisoners() do if p.ped==ped then return true end end
        return false
    end
    local function eligible(me,h)
        return h~=me and live(h) and not escort(h) and not M.vehicle(h) and not M.cop(h)
            and not (V.partner and V.partner.ped==h) and not (V.ghost and V.ghost.ped==h)
            and not V.calmed[h] and V.is_person(me,h,nil)
    end
    local function free()
        return not M.stop() and not V.sp and not V.search and not V.inc and not V.scene and not V.respond
            and not V.show and not V.talk_open and not V.cop_menu_open and not V.ui_busy and not V.bk
            and not V.searching and not V.threat and not M.ui.is_menu_open()
    end
    local function closest(me)
        local best,range=nil,2.9
        for _,h in V.nearby_peds(me) do
            local d=M.distance(me,h)
            if d<range and eligible(me,h) then best,range=h,d end
        end
        return best
    end
    function V.citizen_key(me)
        if not free() or M.vehicle(me) then return false end
        local person=closest(me)
        if not person then return false end
        if V.cop_near and live(V.cop_near) and M.distance(me,V.cop_near)<M.distance(me,person) then return false end
        local ok=M.ui.menu({"Move along","Never mind"},{
            title="Citizen",
            on_select=function(i)
                V.talk_open=false
                if i~=1 or M.stop() or not eligible(me,person) or M.distance(me,person)>5 then return end
                if M.rand()<0.2 then
                    M.begin(C.CIVILIAN,person,person,"locate")
                    local s=M.stop()
                    s.foot,s.driver_out,s.mood,s.twist_done=true,true,"comply",true
                    V.foot_record(s.record,C.CIVILIAN)
                    s.record.crime,s.record.crime_arrest="Refusal to move along",true
                    V.foot_contact(s,me)
                    D.record("Order refused",s.record.name.." refused a move-along order.")
                    M.hint("REFUSAL",s.record.name.." refuses to move. You can arrest them or let them go.",7)
                    V.menu_next=function() V.open_foot_menu(s) end
                else
                    M.call("TASK::CLEAR_PED_TASKS","h,b->",person,true)
                    local sent=V.ai("move_along","TASK::TASK_WANDER_STANDARD","h,f32,i32->",person,1.0,0)
                    M.hint("CITIZEN",if sent then "All right, I'm leaving." else "The person couldn't move. Try again.",4)
                end
            end,
            on_cancel=function() V.talk_open=false end,
        })
        V.talk_open=ok
        return true
    end

    function V.solo_order(cop)
        if not V.senior() or not live(cop) or not M.cop(cop) then return end
        if V.partner and cop==V.partner.ped then V.release_partner("Partner reassigned to solo patrol.") end
        if not live(cop) then return end
        local car=M.vehicle(cop)
        local ok=false
        if car and M.driver(car)==cop and car~=M.vehicle(V.tick_me) then
            ok=V.ai("solo_drive","TASK::TASK_VEHICLE_DRIVE_WANDER","h,h,f32,u32,b->",cop,car,12.0,C.STYLE_NORMAL,false)
        elseif not car then
            ok=V.ai("solo_walk","TASK::TASK_WANDER_STANDARD","h,f32,i32->",cop,1.0,0)
        end
        if ok then
            controlled[cop]=true
            D.transmit("Dispatch","Local unit, begin solo patrol in your sector.")
            D.record("Solo patrol","A local officer started "..(if car then "a vehicle patrol." else "a foot patrol."))
        end
        M.hint("PATROL",if ok then "Officer assigned to solo patrol." else "Officer unavailable. Ask again when they are on foot.",5)
    end
    function V.street_tick(me,dt)
        scan-=dt
        if scan<=0 then
            scan=0.4
            for ped in controlled do
                if not live(ped) or M.distance(me,ped)>140 or (V.partner and V.partner.ped==ped) then controlled[ped]=nil end
            end
            citizen=if free() and not M.vehicle(me) then closest(me) else nil
        end
        V.near_citizen=citizen
        local officer=V.cop_near
        if officer and not V.talk_open and not V.cop_menu_open and not V.threat and not V.searching
            and not M.vehicle(me) and V.prefer_officer(me,officer) then
            V.talk_label,V.talk_stop="Talk to officer",true
            V.open_talk=function() V.open_cop_menu(officer) end
            return
        end
        if citizen and free() and not V.talk_stop and not M.vehicle(me)
            and live(citizen) and M.distance(me,citizen)<=2.9 then
            V.talk_label,V.talk_stop="Talk to citizen",true
            V.open_talk=function() V.citizen_key(me) end
        end
    end
    function V.patrol_positions()
        local list={}
        for ped in controlled do
            if live(ped) then
                local x,y=M.pos(ped)
                if x then table.insert(list,{x=x,y=y}) end
            end
        end
        return list
    end
end
