-- On-duty rapid response. Independent from the manually requested pursuit/traffic units.
return function(M)
    local V,C,call,pos=M.V,M.C,M.call,M.pos
    local RIOT="0x0BB9FDEFC4BDE3DB" -- vise-validate: model-hash
    local MAV="0x58FC7079F9A30ABA" -- vise-validate: model-hash
    local SWAT="0xE30935864A8FDB5A" -- vise-validate: model-hash
    local BOAT="0x4788466D317AC90C" -- vise-validate: model-hash; Lure Predator
    local POLICE_BOAT=0x283E04D0
    local waterBuf=buffer.create(16)
    local function surface(x,y,z)
        local ok,found=call("WATER::GET_WATER_HEIGHT_NO_WAVES","v3,buf->b",x,y,math.max(0,z)+3,waterBuf)
        if not ok or found~=true then return nil end
        local level=buffer.readf32(waterBuf,0)
        if level==level and math.abs(level)<3000 then return level end
        return nil
    end
    function V.on_water(me)
        local car=M.vehicle(me)
        if car then
            local ok,model=call("ENTITY::GET_ENTITY_MODEL","h->u64",car)
            if ok and model then
                local _,boat=call("VEHICLE::IS_THIS_MODEL_A_BOAT","u64->b",model)
                if boat==true then return true end
            end
        end
        local _,wet=call("ENTITY::IS_ENTITY_IN_WATER","h->b",car or me)
        local _,swim=call("PED::IS_PED_SWIMMING","h->b",me)
        return wet==true or swim==true
    end
    local scenes,scan,hp,player={},0,nil,nil
    local function live(h)
        return h and M.valid(h) and not M.dead(h)
    end
    function V.response_owns(h)
        for _,e in scenes do if e.owned[h] then return true end end
        return false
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
        if hurt and V.recover_uniform then V.recover_uniform("damage") end
        local targets={}
        for _,h in peds do
            if not excluded(h) and live(h) then
                local ok,attack=call("PED::IS_PED_IN_COMBAT","h,h->b",h,me)
                if hurt and not (ok and attack) then
                    ok,attack=call("ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY","h,h,b,b->b",me,h,true,true)
                end
                if ok and attack==true then
                    if V.field_cop and V.field_cop(h) then V.friendly_cop(me,h)
                    else table.insert(targets,h) end
                end
            end
        end
        return targets
    end
    local function start(me,peds,targets)
        local senior=V.senior()
        local e={age=0,arm=0,targets=targets,vehicles={},members={},owned={},known={},spots={},
            requested={},queue={},pending={},dress={},goal=if senior then 5 else 3,arrived=0}
        e.x,e.y,e.z=pos(me)
        if not e.x then return nil end
        e.marine=V.on_water(me)
        if e.marine then e.z=surface(e.x,e.y,e.z) or e.z end
        if #targets>0 and V.recover_uniform then V.recover_uniform("attack") end
        e.away,e.inspect=0,0
        table.insert(scenes,e)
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
        for i=1,e.goal do
            if e.marine then unit("boat",BOAT) else unit("patrol",C.PATROL_CARS[(i-1)%#C.PATROL_CARS+1]) end
        end
        if senior then
            request(SWAT)
            if not e.marine then unit("swat",RIOT) end
            unit("air",MAV)
        end
        V.dispatch.transmit("Dispatch",if e.marine then
            (if senior then "Five police boats, tactical crews and air support responding." else "Three police boats responding.")
            elseif senior then "Officer under attack! Five patrol cars, SWAT and air support responding."
            else "Officer under attack! Three patrol cars responding.")
        M.log("rapid response: "..#targets.." attackers, "..e.goal..(if e.marine then " boats, tactical=" else " squads, tactical=")..tostring(senior))
        return e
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
        local x,y,z=e.x,e.y,e.z
        -- Try different approaches without scanning every road node in one frame.
        w.probes=(w.probes or 0)+1
        local a=w.index*2.4+w.probes*0.72
        local r=27+((w.index*7+w.probes*5)%13)
        local ax,ay=x+math.cos(a)*r,y+math.sin(a)*r
        if w.role=="air" then
            r=29
            ax,ay=x+r*math.cos(a),y+r*math.sin(a)
            local az=z+26
            if not clear(e,me,ax,ay,az,8) then return false end
            w.x,w.y,w.z,w.h=ax,ay,az,a+math.pi/2
            return true
        end
        if w.role=="boat" then
            local range=16+(w.probes*3+w.index*5)%13
            ax,ay=x+math.cos(a)*range,y+math.sin(a)*range
            local level=surface(ax,ay,z)
            if not level or math.abs(level-z)>5 then return false end
            for _,k in {-5,0,5} do
                local bx,by=ax+k*math.cos(a),ay+k*math.sin(a)
                local top=surface(bx,by,level)
                if not top then return false end
                local floor=V.ground_z(bx,by,top)
                if floor and floor>top-1.2 then return false end
            end
            if not clear(e,me,ax,ay,level,6) then return false end
            w.x,w.y,w.z,w.h=ax,ay,level+0.35,math.atan2(ax-x,y-ay)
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
        local water=surface(ax,ay,az)
        if water and az<water+0.35 then return false end
        local d2=(ax-x)^2+(ay-y)^2
        if d2<484 or d2>1764 or not clear(e,me,ax,ay,az,5) then return false end
        if (ax-x)*(-math.sin(heading))+(ay-y)*math.cos(heading)>0 then heading+=math.pi end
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
            if w.role=="boat" then px,py,pz=x,y,z+1.2 end
            if air then
                local mx,my,mz=e.x,e.y,e.z
                if not mx then return end
                px,py,pz=mx+side,my+2,mz+0.3
            end
            table.insert(e.queue,{role=role,model=model,x=px,y=py,z=pz,h=w.h,ride=h,unit=w,seat=seat})
        end
        if air then
            add("pilot",C.GHOST_MODEL,-2,-1)
            add("gunner",SWAT,2,1)
        elseif w.role=="boat" then
            add("skipper",C.GHOST_MODEL,0,-1)
            add("gunner",if e.goal==5 then SWAT else C.GHOST_MODEL,0,0)
        elseif w.role=="swat" then
            add("tactical",SWAT,-2.2,-1)
            add("tactical",SWAT,2.2,0)
        else
            add("officer",C.GHOST_MODEL,-2,-1)
        end
    end
    local function reveal(w)
        local h=w.handle
        if not M.valid(h) then return false end
        local ok,shown=call("ENTITY::IS_ENTITY_VISIBLE","h->b",h)
        local read,alpha=call("ENTITY::GET_ENTITY_ALPHA","h->i32",h)
        if not w.shown or not ok or shown~=true or (read and alpha~=255) then
            V.make_visible(h,false)
            ok,shown=call("ENTITY::IS_ENTITY_VISIBLE","h->b",h)
            read,alpha=call("ENTITY::GET_ENTITY_ALPHA","h->i32",h)
        end
        local visible=ok and shown==true and (not read or alpha==255)
        if w.shown~=visible then
            M.log("rapid response: "..w.role.." visible="..tostring(shown).." alpha="..tostring(alpha))
        end
        w.shown=visible
        return visible
    end
    local function protect(w,me)
        local ok,group=call("PED::GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",me)
        -- Keep hostile NPC damage enabled when the player's group is available.
        if ok and type(group)=="number" and group~=0 and
            call("ENTITY::SET_ENTITY_CAN_BE_DAMAGED_BY_RELATIONSHIP_GROUP","h,b,u32->",w.handle,false,group) then
            return
        end
        -- Older runners only expose the backup officer's invulnerability flag.
        call("ENTITY::SET_ENTITY_INVINCIBLE","h,b->",w.handle,true)
    end
    local function lights(car,mute)
        local ok,on=call("VEHICLE::IS_VEHICLE_SIREN_ON","h->b",car)
        if ok and on~=true then call("VEHICLE::_SET_VEHICLE_SPECIAL_LIGHTS","h,b->",car,true) end
        call("VEHICLE::SET_VEHICLE_HAS_MUTED_SIRENS","h,b->",car,mute)
    end
    local function deploy(e,w)
        local h=w.handle
        if not M.valid(h) then return end
        w.parked=true
        call("VEHICLE::BRING_VEHICLE_TO_HALT","h,f32,i32,b,b->",h,4.0,3,false,false)
        call("VEHICLE::SET_VEHICLE_HANDBRAKE","h,b->",h,true)
        lights(h,true)
        for _,member in e.members do
            if member.unit==w and live(member.handle) and M.vehicle(member.handle)==h then
                V.ai("leave","TASK::TASK_LEAVE_ANY_VEHICLE","h,i32,i32->",member.handle,0,0)
                member.exitAt=e.age
            end
        end
    end
    local function approach(e,w)
        local h=w.handle
        if not M.valid(h) or w.role=="air" or w.parked then return end
        local driver=w.driver
        if not live(driver) or M.vehicle(driver)~=h then
            if e.age-w.created>4 or w.started then deploy(e,w) end
            return
        end
        local x,y=pos(h)
        if not x then return end
        local dx,dy=x-e.x,y-e.y
        local gap=math.sqrt(dx*dx+dy*dy)
        if not w.started then
            w.started,w.initial=e.age,gap
            local scale=10/math.max(1,gap)
            call("VEHICLE::SET_VEHICLE_HANDBRAKE","h,b->",h,false)
            V.ai("response_drive","TASK::TASK_VEHICLE_DRIVE_TO_COORD","h,h,v3,f32,i32,u64,i32,f32,f32->",
                driver,h,e.x+dx*scale,e.y+dy*scale,e.z,10.0,1,0,C.STYLE_EMERGENCY,3.0,12.0)
        elseif gap<16 or e.age-w.started>5 or gap>w.initial+8 or e.age>=9 then
            deploy(e,w)
            M.log(string.format("rapid response: %s deployed at %.1f s, %.0f m from scene (started %.0f m)",w.role,e.age,gap,w.initial))
        end
    end
    local function claim(e,w,h)
        e.owned[h]=true
        call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",h,true,true)
        w.handle,w.created=h,e.age
        reveal(w)
        protect(w,player)
        if w.car then
            table.insert(e.vehicles,w)
            w.blip=M.mark(h,C.COLOR_WHITE,"backup")
            if w.role=="air" then
                -- Hold a stable hover while the pilot and gunner stream in.
                call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",h,true)
                call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",h,w.x,w.y,w.z,false,false,false,0.0)
                V.engine_on(h)
                call("VEHICLE::SET_HELI_BLADES_FULL_SPEED","h->",h)
            elseif w.role=="boat" then
                e.arrived+=1
                V.shop_touched[h]=true
                local ok=call("VEHICLE::_APPLY_VEHICLE_PRESET_BY_HASH","h,u32->",h,POLICE_BOAT)
                call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",h,w.x,w.y,w.z,false,false,false,0.0)
                V.engine_on(h)
                lights(h,true)
                V.make_visible(h,false)
                M.log("marine response: police preset="..tostring(ok))
            else
                call("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY","h,b,i32,b->b",h,false,0,false)
                call("VEHICLE::SET_VEHICLE_DOORS_LOCKED","h,i32->",h,1)
                V.engine_on(h)
                if w.role=="patrol" then
                    e.arrived+=1
                    V.shop_touched[h]=true
                    local ok,job=pcall(V.shop_dress_fast,h,w.model)
                    if ok and job then job.unit=w table.insert(e.dress,job) end
                end
                lights(h,false)
            end
            crew(e,w,h)
            M.log(string.format("rapid response: %s spawned at %.2f s (%d/%d)",w.role,e.age,e.arrived,e.goal))
        else
            table.insert(e.members,w)
            V.calmed[h]=true
            V.keep_driver(h,true)
            if w.seat and not w.unit.parked and M.valid(w.ride) then
                call("PED::SET_PED_INTO_VEHICLE","h,h,i32->",h,w.ride,w.seat)
                if w.seat==-1 then w.unit.driver=h end
                V.make_visible(h,false)
            end
            if w.role~="pilot" and w.role~="skipper" then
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
    local function visual_check(e)
        local cars,crew,air=0,0,false
        for _,w in e.vehicles do
            if reveal(w) then
                if w.role=="air" then air=true else cars+=1 end
            end
        end
        for _,w in e.members do
            if reveal(w) then crew+=1 end
        end
        if e.age>=10 and not e.reported then
            e.reported=true
            M.log(string.format("rapid response: 10s visibility %d surface units, air=%s, %d crew, %d pending, %d queued",
                cars,tostring(air),crew,#e.pending,#e.queue))
        end
    end
    local function respond(e,dt)
        e.arm-=dt
        e.inspect-=dt
        if e.inspect<=0 then
            visual_check(e)
            e.inspect=if e.age<10 then 0.5 else 2
        end
        -- Submit one kit per frame. The renderer can finish these jobs in parallel.
        for i=#e.dress,1,-1 do
            local job=e.dress[i]
            local first=not job.rs
            local ok,done=pcall(V.shop_dress_fast_step,job,1)
            if not ok or done then
                table.remove(e.dress,i)
                if M.valid(job.car) then
                    V.make_visible(job.car,false)
                    lights(job.car,job.unit.parked==true)
                end
            end
            if first then break end
        end
        for _,w in e.vehicles do
            if w.role=="air" then
                -- A short approach to a stable hover above the original scene.
                local t=math.min(1,(e.age-w.created)/4)
                if not w.hover and M.valid(w.handle) then
                    local f=0.48*t*t*(3-2*t)
                    local x,y=w.x+(e.x-w.x)*f,w.y+(e.y-w.y)*f
                    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",w.handle,x,y,w.z+3*t,false,false,false,0.0)
                    w.hover=t>=1
                end
            elseif w.role~="boat" and not w.parked then
                approach(e,w)
            end
        end
        for i,w in e.members do
            local h=w.handle
            if not w.weapon or not live(h) or (V.field_directed and V.field_directed(h)) then continue end
            if not w.issued and e.arm<=0 and V.loadout_wait==nil and #V.native_jobs==0 then
                e.arm=0.45
                w.issued=V.native_give(h,w.weapon,{timeout=1.3,on_done=function()
                    if not e.closed then w.next=0 end
                end})
            end
            if w.unit.role~="air" and w.unit.role~="boat" then
                if not w.unit.parked then continue end
                if M.vehicle(h)==w.ride then
                    if w.exitAt and e.age-w.exitAt>2 then
                        call("PED::_WARP_PED_OUT_OF_VEHICLE","h->",h)
                        V.make_visible(h,false)
                    end
                    continue
                end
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
    local function dispose(e)
        e.closed=true
        for _,j in e.dress do pcall(V.shop_dress_cancel,j) end
        for _,w in e.members do
            V.calmed[w.handle]=nil
            if M.valid(w.handle) then V.delete_entity(w.handle) end
        end
        for _,w in e.vehicles do
            local h=w.handle
            V.remove_blip(w.blip)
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
    local function in_range(e,h,r)
        local x,y,z=pos(h)
        return x~=nil and (x-e.x)^2+(y-e.y)^2+(z-e.z)^2<=r*r
    end
    local function retain(e)
        for i=#e.targets,1,-1 do
            local h=e.targets[i]
            if not live(h) or excluded(h) or not in_range(e,h,130)
                or (V.threat and V.threat.ped==h and V.threat.hands) then
                table.remove(e.targets,i)
            end
        end
    end
    function V.request_marine(me)
        if not M.duty() or not V.on_water(me) then return false end
        for _,e in scenes do
            if e.marine and in_range(e,me,100) then
                M.hint("MARINE PATROL","Marine units are already assigned here.",4)
                return true
            end
        end
        player=me
        start(me,V.nearby_peds(me),{})
        return true
    end
    function V.clear_response()
        player,hp,scan=nil,nil,0
        for _,e in scenes do dispose(e) end
        table.clear(scenes)
    end
    function V.response_tick(me,dt)
        if not M.duty() or not live(me) then
            if player then V.clear_response() end
            return
        end
        if player~=me then V.clear_response() player=me end
        scan-=dt
        if scan<=0 then
            scan=0.2
            for _,e in scenes do retain(e) end
            local peds=V.nearby_peds(me)
            local targets=threats(me,peds)
            local marine=V.on_water(me)
            if V.uniform_water then V.uniform_water(marine) end
            local nearby=nil
            for i=#scenes,1,-1 do
                if scenes[i].marine==marine and in_range(scenes[i],me,100) then nearby=scenes[i] break end
            end
            if #targets>0 then
                if not nearby then
                    start(me,peds,targets)
                else
                    for _,h in targets do
                        if not table.find(nearby.targets,h) then table.insert(nearby.targets,h) end
                    end
                end
            end
        end
        for i=#scenes,1,-1 do
            local e=scenes[i]
            e.age+=dt
            e.away=if in_range(e,me,300) then 0 else e.away+dt
            if e.away>20 then
                dispose(e)
                table.remove(scenes,i)
            else
                if e.age<=12 and #e.queue>0 then spawn(e,me) end
                if e.age<=16 then identify(e,me) end
                respond(e,dt)
            end
        end
    end
end
