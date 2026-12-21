-- On-duty rapid response. Independent from the manually requested pursuit/traffic units.
return function(M)
    local V,C,call,pos=M.V,M.C,M.call,M.pos
    local RIOT="0x0BB9FDEFC4BDE3DB" -- vise-validate: model-hash
    local MAV="0x58FC7079F9A30ABA" -- vise-validate: model-hash
    local SWAT="0xE30935864A8FDB5A" -- vise-validate: model-hash
    local scene,scan,hp,player=nil,0,nil,nil
    local function live(h)
        return h and M.valid(h) and not M.dead(h)
    end
    function V.response_owns(h)
        return scene~=nil and scene.owned[h]==true
    end
    local function excluded(h)
        if h==player or V.response_owns(h) or (V.partner and V.partner.ped==h)
            or (V.ghost and V.ghost.ped==h) then return true end
        local s=M.stop()
        if s and s.driver==h and s.cuffed then return true end
        for _,p in M.prisoners() do if p.ped==h then return true end end
        for _,b in V.backups do if b.ped==h then return true end end
        return false
    end
    local function threats(me,peds)
        local _,health=call("ENTITY::GET_ENTITY_HEALTH","h->i32",me)
        local _,armor=call("PED::_GET_PED_TOTAL_ARMOUR","h->f32",me)
        local now=if type(health)=="number" then health+(tonumber(armor) or 0) else nil
        local hurt=hp and now and now<hp
        hp=now
        local targets={}
        for _,h in peds do
            if not excluded(h) and live(h) then
                local ok,attack=call("PED::IS_PED_IN_COMBAT","h,h->b",h,me)
                if hurt and not (ok and attack) then
                    ok,attack=call("ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY","h,h,b,b->b",me,h,true,true)
                end
                if ok and attack==true then table.insert(targets,h) end
            end
        end
        return targets
    end
    local function start(me,peds,targets)
        local senior=V.senior()
        local e={age=0,quiet=0,arm=0,targets=targets,vehicles={},members={},owned={},known={},spots={},
            requested={},queue={},pending={},dress={},goal=if senior then 5 else 3,arrived=0}
        scene=e
        for _,h in peds do e.known[h]=true end
        for _,h in V.nearby_vehicles(me) do e.known[h]=true end
        local function request(model)
            if not e.requested[model] then
                call("STREAMING::REQUEST_MODEL","u64->",model)
                e.requested[model]=true
            end
        end
        local function unit(role,model)
            request(model)
            table.insert(e.queue,{role=role,model=model,index=#e.queue+1,car=true})
        end
        request(C.GHOST_MODEL)
        for i=1,e.goal do unit("patrol",C.PATROL_CARS[(i-1)%#C.PATROL_CARS+1]) end
        if senior then
            request(SWAT)
            unit("swat",RIOT)
            unit("air",MAV)
        end
        V.dispatch.transmit("Dispatch",if senior then "Officer under attack! Five patrol cars, SWAT and air support responding."
            else "Officer under attack! Three patrol cars responding.")
        M.log("rapid response: "..#targets.." attackers, "..e.goal.." squads, tactical="..tostring(senior))
    end
    local function clear(e,me,x,y,z,radius)
        for _,pt in e.spots do
            if (x-pt[1])^2+(y-pt[2])^2<81 then return false end
        end
        local ok,taken=call("MISC::IS_POSITION_OCCUPIED","v3,f32,b,b,b,b,b,h,b->b",
            x,y,z,radius,false,true,true,false,false,me,false)
        return ok and taken==false
    end
    local function place(e,w,me)
        local x,y,z=pos(me)
        if not x then return false end
        -- Try different approaches without scanning every road node in one frame.
        w.probes=(w.probes or 0)+1
        local a=w.index*2.4+w.probes*0.72
        local r=17+((w.index*7+w.probes*5)%19)
        local ax,ay=x+math.cos(a)*r,y+math.sin(a)*r
        if w.role=="air" then
            r=18
            ax,ay=x+r*math.cos(a),y+r*math.sin(a)
            local az=z+30
            if not clear(e,me,ax,ay,az,8) then return false end
            w.x,w.y,w.z,w.h=ax,ay,az,a+math.pi
            return true
        end
        local node=V.road_node(ax,ay,z)
        local az,heading
        if node and math.abs(node[3]-z)<5 and w.probes%4~=0 then
            ax,ay,az,heading=node[1],node[2],node[3],math.rad(node[4])
        elseif w.probes>=4 then
            az=V.ground_z(ax,ay,z)
            heading=math.atan2(ax-x,y-ay)
        end
        if not az or math.abs(az-z)>5 then return false end
        local d2=(ax-x)^2+(ay-y)^2
        if d2<144 or d2>1600 or not clear(e,me,ax,ay,az,5) then return false end
        w.x,w.y,w.z,w.h=ax,ay,az+0.4,heading
        return true
    end
    local function spawn(e,me)
        local w=table.remove(e.queue,1)
        if not w then return end
        local ok,loaded=call("STREAMING::HAS_MODEL_LOADED","u64->b",w.model)
        if not ok or not loaded or (w.car and not place(e,w,me)) then
            table.insert(e.queue,w)
            return
        end
        local success,taken
        if w.car then
            success,taken=pcall(vise.native.call,"VISE::_CREATE_VEHICLE","u64,v3,f32->i32",w.model,w.x,w.y,w.z,w.h)
        else
            success,taken=pcall(V.create_ped,w.model,w.x,w.y,w.z,w.h)
        end
        if success and taken==1 then
            if w.car and w.role~="air" then table.insert(e.spots,{w.x,w.y}) end
            w.at=e.age
            table.insert(e.pending,w)
        else
            table.insert(e.queue,w)
        end
    end
    local function crew(e,w,h)
        local x,y,z=pos(h)
        if not x then return end
        local air=w.role=="air"
        local function add(role,model,side,seat)
            local px,py,pz=x+side*math.cos(w.h),y+side*math.sin(w.h),z
            if air then
                local mx,my,mz=pos(player)
                if not mx then return end
                px,py,pz=mx+side,my+2,mz+0.3
            end
            table.insert(e.queue,{role=role,model=model,x=px,y=py,z=pz,h=w.h,ride=h,seat=seat})
        end
        if air then
            add("pilot",C.GHOST_MODEL,-2,-1)
            add("gunner",SWAT,2,1)
        elseif w.role=="swat" then
            add("tactical",SWAT,-2.2)
            add("tactical",SWAT,2.2)
        else
            add("officer",C.GHOST_MODEL,-2)
        end
    end
    local function claim(e,w,h)
        e.owned[h]=true
        call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",h,true,true)
        w.handle=h
        if w.car then
            table.insert(e.vehicles,w)
            if w.role=="air" then
                -- Hold a stable hover while the pilot and gunner stream in.
                call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",h,true)
                call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",h,w.x,w.y,w.z,false,false,false,0.0)
                V.engine_on(h)
                call("VEHICLE::SET_HELI_BLADES_FULL_SPEED","h->",h)
            else
                call("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY","h,b,i32,b->b",h,false,0,false)
                call("VEHICLE::SET_VEHICLE_HANDBRAKE","h,b->",h,true)
                V.engine_on(h)
                if w.role=="patrol" then
                    e.arrived+=1
                    V.shop_touched[h]=true
                    local ok,job=pcall(V.shop_dress_fast,h,w.model)
                    if ok and job then table.insert(e.dress,job) end
                end
                call("VEHICLE::_SET_VEHICLE_SPECIAL_LIGHTS","h,b->",h,true)
                call("VEHICLE::SET_VEHICLE_HAS_MUTED_SIRENS","h,b->",h,true)
            end
            crew(e,w,h)
            M.log(string.format("rapid response: %s arrived at %.2f s (%d/%d)",w.role,e.age,e.arrived,e.goal))
        else
            table.insert(e.members,w)
            V.calmed[h]=true
            V.keep_driver(h,true)
            if w.seat and M.valid(w.ride) then
                call("PED::SET_PED_INTO_VEHICLE","h,h,i32->",h,w.ride,w.seat)
            end
            if w.role~="pilot" then
                w.weapon=if w.role=="officer" then "pistol" else "rifle"
                w.next=0
            end
        end
    end
    local function identify(e,me)
        if #e.pending==0 then return end
        local cars,peds=V.nearby_vehicles(me),V.nearby_peds(me)
        for i=#e.pending,1,-1 do
            local w=e.pending[i]
            local best,dist=nil,if w.car then 100 else 16
            for _,h in (if w.car then cars else peds) do
                if h~=me and not e.known[h] and not e.owned[h] and M.valid(h) then
                    local x,y=pos(h)
                    local d=if x then (x-w.x)^2+(y-w.y)^2 else math.huge
                    if d<dist then
                        local ok,model=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
                        if ok and type(model)=="string" and string.upper(model)==string.upper(w.model)
                            and (if w.car then not M.driver(h) and M.vehicle(me)~=h else not M.vehicle(h)) then
                            best,dist=h,d
                        end
                    end
                end
            end
            if best then
                table.remove(e.pending,i)
                claim(e,w,best)
            end
        end
    end
    local function respond(e,dt)
        e.arm-=dt
        local job=e.dress[1]
        if job then
            local ok,done=pcall(V.shop_dress_fast_step,job,1)
            if not ok or done then table.remove(e.dress,1) end
        end
        for i,w in e.members do
            local h=w.handle
            if not w.weapon or not live(h) then continue end
            if not w.issued and e.arm<=0 and V.loadout_wait==nil and #V.native_jobs==0 then
                e.arm=0.45
                w.issued=V.native_give(h,w.weapon,{timeout=1.3,on_done=function()
                    if scene==e then w.next=0 end
                end})
            end
            local target=if #e.targets>0 then e.targets[1+(i-1)%#e.targets] else nil
            if not target or not live(target) or excluded(target) then
                if w.target then
                    call("TASK::CLEAR_PED_TASKS","h,b->",h,true)
                    w.target=nil
                end
            elseif w.target~=target or e.age>=w.next then
                w.target,w.next=target,e.age+4
                if w.role=="gunner" then
                    if M.valid(w.ride) and M.vehicle(h)==w.ride and w.issued then
                        V.ai("air_cover","TASK::TASK_VEHICLE_SHOOT_AT_PED","h,h,f32->",h,target,20.0)
                    end
                else
                    V.ai("combat","TASK::TASK_COMBAT_PED","h,h,u32,i32,i32,i32->",h,target,0,16,5000,0)
                end
            end
        end
    end
    function V.clear_response()
        local e=scene
        scene,player,hp,scan=nil,nil,nil,0
        if not e then return end
        for _,j in e.dress do pcall(V.shop_dress_cancel,j) end
        for _,w in e.members do
            V.calmed[w.handle]=nil
            if M.valid(w.handle) then V.delete_entity(w.handle) end
        end
        for _,w in e.vehicles do
            local h=w.handle
            if M.valid(h) then
                if w.role=="air" then call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",h,false) end
                if V.tick_me and M.vehicle(V.tick_me)==h then
                    call("VEHICLE::SET_VEHICLE_HANDBRAKE","h,b->",h,false)
                    call("ENTITY::SET_VEHICLE_AS_NO_LONGER_NEEDED","buf->",M.buffer(h))
                else
                    V.delete_entity(h)
                end
            end
        end
        M.log("rapid response: cleared")
    end
    function V.response_tick(me,dt)
        if not M.duty() or not live(me) then
            if player then V.clear_response() end
            return
        end
        if player~=me then V.clear_response() player=me end
        local e=scene
        scan-=dt
        if scan<=0 then
            scan=0.2
            local peds=V.nearby_peds(me)
            local targets=threats(me,peds)
            if #targets>0 and not e then
                start(me,peds,targets)
                e=scene
            end
            if e then
                e.targets=targets
                if #targets>0 then e.quiet=0 end
            end
        end
        if not e then return end
        e.age+=dt
        e.quiet+=dt
        if e.quiet>=15 then V.clear_response() return end
        if e.age<=12 and #e.queue>0 then spawn(e,me) end
        if e.age<=16 then identify(e,me) end
        if e.age>=10 and not e.reported then
            e.reported=true
            M.log(string.format("rapid response: 10s checkpoint %d/%d squads, %d crew, %d pending, %d queued",
                e.arrived,e.goal,#e.members,#e.pending,#e.queue))
        end
        respond(e,dt)
    end
end
