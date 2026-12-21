-- A stopped car can outlive its driver's stop. Prisoners, passengers and the
-- car keep separate records and only the driver owns the vehicle evidence.
return function(M: any)
    local V, C, call, valid = M.V, M.C, M.call, M.valid
    local distance, vehicle, hint = M.distance, M.vehicle, M.hint
    local cars, patrol, exitJob = {}, nil, nil
    C.PASSENGER = { id = "passenger", title = "Passenger", on_foot = true, warrant = 0.08, contraband = 0.2 }
    local function live(ped)
        return valid(ped) and not M.dead(ped)
    end
    local function held(ped)
        for _, p in M.prisoners() do
            if p.ped == ped then return true end
        end
        return false
    end

    -- Reserve the seat on the same tick that the enter task starts. The game's
    -- free-seat flag can remain true for several seconds while someone walks up.
    local function available(car, p)
        local taken, count = {}, 0
        for _, other in M.prisoners() do
            if other ~= p and live(other.ped) then
                local assigned = other.car == car and (other.stage == "boarding" or other.stage == "loading")
                if assigned or vehicle(other.ped) == car then
                    count += 1
                    if other.seat then taken[other.seat] = true end
                end
            end
        end
        if count >= 2 then return nil end
        for _, seat in {1, 2} do
            if not taken[seat] and M.free(car, seat) then return seat end
        end
        return nil
    end

    local function reset(p)
        p.stage, p.timer, p.task_timer, p.car, p.seat = "cuffed", 0, 99, nil, nil
        p.retry = 2
    end
    local function board(p, car, manual)
        if not valid(car) or cars[car] or not live(p.ped) or p.stage ~= "cuffed"
            or V.cuffs_busy(p.ped) or vehicle(p.ped) or distance(p.ped, car) > 30 then return end
        local seat = available(car, p)
        if not seat then
            if manual or not p.full then
                hint("PRISONER", "No rear seat available. Call prisoner transport for " .. p.name .. ".", 5)
            end
            p.full, p.retry = true, 2
            return
        end
        p.full, p.car, p.seat, p.timer = nil, car, seat, 0
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", p.ped, false)
        if M.task("TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32->", p.ped, car, 15000, seat, 2.0, 1) then
            p.stage = "boarding"
        elseif M.free(car, seat) then
            call("PED::SET_PED_INTO_VEHICLE", "h,h,i32->", p.ped, car, seat)
            p.stage = "loading"
        else
            reset(p)
            return
        end
        M.log("custody: rear seat " .. seat .. " reserved for " .. p.name)
        hint("PRISONER", p.name .. " is getting into the rear seat.", 3)
    end

    function V.board_tick(p, me, myCar, dt)
        local seated = vehicle(p.ped)
        if seated and seated == p.car then
            local ok, inside = call("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", p.ped, false, false, false)
            if ok and inside then
                p.stage, p.timer = "in_car", 0
                M.log("custody: seated " .. p.name .. " in rear seat " .. tostring(p.seat))
                hint("PRISONER", p.name .. " is secured. Return to the stopped car or drive to the station.", 6)
                return
            end
        end
        if p.stage == "cuffed" then
            p.retry = math.max(0, (p.retry or 0) - dt)
            p.task_timer = (p.task_timer or 0) + dt
            if myCar and p.retry == 0 and M.driver(myCar) == me and distance(me, p.ped) < 30 then
                board(p, myCar, false)
            elseif not myCar and not V.tasks_broken and p.task_timer > 2.5 and distance(me, p.ped) < 60 then
                p.task_timer = 0
                M.follow(p, me)
            end
            return
        end
        if not valid(p.car) or not p.seat or (myCar and myCar ~= p.car)
            or (p.stage == "loading" and p.timer > 1.5) then
            reset(p)
        elseif p.stage == "boarding" and p.timer >= 15 then
            -- Never use a different car or displace an occupant on timeout.
            if not seated and M.free(p.car, p.seat) and distance(p.ped, p.car) < 12 and M.speed(p.car) < 1 then
                call("PED::SET_PED_INTO_VEHICLE", "h,h,i32->", p.ped, p.car, p.seat)
                p.stage, p.timer = "loading", 0
            else
                reset(p)
            end
        end
    end

    local function passengers(scene, me)
        local occupants = {}
        local function include(ped)
            if ped == me or ped == scene.driver or not live(ped) or held(ped) or M.cop(ped)
                or vehicle(ped) ~= scene.vehicle or table.find(occupants, ped) then return end
            table.insert(occupants, ped)
        end
        local car = scene.vehicle
        local ok, n = call("VEHICLE::GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS", "h->i32", car)
        if ok and type(n) == "number" then
            for seat = 0, math.min(n, 12) - 1 do
                if not M.free(car, seat) then
                    local found, ped = call("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32,b->h", car, seat, false)
                    if found and ped then include(ped) end
                end
            end
        end
        for _, ped in V.nearby_peds(me) do
            if live(ped) and vehicle(ped) == car then include(ped) end
        end
        return occupants
    end

    function V.retain_car(s, p)
        if s.foot or s.impounded or not valid(s.vehicle) then return end
        local scene = { vehicle=s.vehicle, driver=s.driver, record=s.record, driver_out=true, cuffed=true,
            prisoner=p, occupants={}, retained=true }
        cars[s.vehicle] = scene
        p.evidence = scene
        V.last_arrest_car = s.vehicle
        call("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", s.vehicle, 1)
        M.lock(s.vehicle)
        M.log("custody: retaining vehicle for " .. p.name)
    end
    function V.case_car(car)
        return cars[car]
    end
    local function forget(scene)
        local car = scene.vehicle
        cars[car] = nil
        if V.last_arrest_car == car then V.last_arrest_car = nil end
        if V.searching and V.searching.s == scene then V.searching = nil end
        if scene.prisoner then scene.prisoner.evidence = nil end
        if not scene.impounded and valid(car) then
            call("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", car, false)
            call("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED", "buf->", M.buffer(car))
        end
    end
    function V.release_cases()
        for _, scene in cars do forget(scene) end
        exitJob, patrol = nil, nil
    end

    -- Passengers start an ordinary on-foot encounter after they actually exit.
    -- Never assign the driver's warrant, stolen plate or contraband to them.
    local function contact(me, scene, ped)
        if M.stop() or exitJob or not live(ped) or held(ped) or vehicle(ped) ~= scene.vehicle
            or M.speed(scene.vehicle) > 1 or distance(me, scene.vehicle) > 6 then return end
        call("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", scene.vehicle, 1)
        if not V.ai("leave", "TASK::TASK_LEAVE_ANY_VEHICLE", "h,i32,i32->", ped, 0, 0) then
            hint("PASSENGER", "Unable to get this passenger out.", 4)
            return
        end
        exitJob = {ped=ped, scene=scene, t=0}
        hint("PASSENGER", "Wait for the passenger to step out.", 4)
    end
    local function finish_exit(me, dt)
        local job = exitJob
        if not job then return end
        local ped, car = job.ped, job.scene.vehicle
        job.t += dt
        if M.stop() or not live(ped) or not valid(car) or not cars[car] or distance(me, car) > 10 or job.t > 10 then
            exitJob = nil
            return
        end
        if vehicle(ped) or job.t < 0.6 then return end
        exitJob = nil
        M.begin(C.PASSENGER, ped, ped, "locate")
        local s = M.stop()
        s.foot, s.driver_out, s.twist_done, s.mood = true, true, true, "comply"
        V.foot_record(s.record, C.PASSENGER)
        s.record.contraband = nil
        V.foot_contact(s, me)
        M.log("custody: passenger contact " .. s.record.name)
    end

    local function open(title, scope, actions)
        local rows = {}
        for _, a in actions do table.insert(rows, {text=a[1], enabled=a[3] ~= false}) end
        table.insert(rows, "Back")
        local ok, err = M.ui.menu(rows, {
            title=title, scope=scope,
            on_select=function(i)
                V.talk_open = false
                if actions[i] and actions[i][3] ~= false then actions[i][2]() end
            end,
            on_cancel=function() V.talk_open = false end,
        })
        if ok then V.talk_open = true else M.log("custody menu: " .. tostring(err)) end
    end

    local function ticket_action(actions,p)
        if not p or not p.tickets or not table.find(M.prisoners(),p) or p.stage=="transport" then return end
        table.insert(actions,{"Cite "..p.name,function()
            V.menu_next=function() V.citation_menu(p.tickets,p) end
        end})
    end

    local function car_menu(me, scene)
        local car, r = scene.vehicle, scene.record
        if not valid(car) or cars[car] ~= scene or M.stop() or scene.impounded then return end
        local actions = {}
        for i, ped in passengers(scene, me) do
            table.insert(actions, {"Stop passenger " .. i, function()
                if valid(car) and cars[car] == scene then contact(me, scene, ped) end
            end})
        end
        local empty = #actions == 0 and M.driver(car) == nil
        local area, door = V.search_area(scene, me)
        if area and not r.searched then
            local checked = r.areas and r.areas[area]
            local label = if not empty then "Search (remove occupants first)"
                elseif V.senior() then "Search entire vehicle"
                else (if checked then "Checked " else "Search ") .. C.SEARCH_AREAS[area].name
            table.insert(actions, {label, function()
                if cars[car] == scene and valid(car) and M.speed(car) < 1 and distance(me,car) <= C.SEARCH_CAR_M
                    and not vehicle(me) and not M.driver(car) and #passengers(scene, me) == 0
                    and V.search_area(scene, me) == area and not V.searching then
                    V.search_vehicle(scene, me, area, door)
                else
                    hint("SEARCH", "Move next to the empty vehicle and try again.", 4)
                end
            end, empty and not checked})
        end
        table.insert(actions, {"Review evidence", function()
            local left = {}
            for _, key in C.SEARCH_ORDER do
                if not (r.areas and r.areas[key]) then table.insert(left, C.SEARCH_AREAS[key].name) end
            end
            hint("EVIDENCE", if r.searched then (if r.contraband then "Found: " .. r.contraband.text else "Vehicle clear.")
                else "Still to check: " .. table.concat(left, ", "), 7)
        end})
        if V.x_impound then
            table.insert(actions, {"Impound vehicle", function()
                if cars[car] and valid(car) and not M.driver(car) and #passengers(scene, me) == 0 then V.impound(scene) end
            end, empty})
        end
        ticket_action(actions,scene.prisoner)
        open("Stopped vehicle", scene, actions)
    end

    local function nearby(me)
        if vehicle(me) or V.talk_open or V.ui_busy or V.menu_next or M.ui.is_menu_open()
            or V.searching or exitJob or V.show or V.bk or V.inc or M.stop() then return nil end
        local target, d = nil, C.SEARCH_CAR_M + 0.01
        for car, scene in cars do
            if not scene.impounded and valid(car) then
                local gap = distance(me, car)
                if gap < d then target, d = scene, gap end
            end
        end
        local squad = if valid(patrol) then patrol else V.my_car
        if valid(squad) and not cars[squad] and distance(me, squad) < d and M.speed(squad) < 1 then
            local actions = {}
            for _, p in M.prisoners() do
                if p.stage == "cuffed" and live(p.ped) and not V.cuffs_busy(p.ped) and distance(me,p.ped) <= 12 then
                    table.insert(actions, {"Seat " .. p.name, function()
                        if table.find(M.prisoners(),p) and valid(squad) and distance(me,squad) < 5 and M.speed(squad) < 1 then
                            board(p,squad,true)
                        end
                    end})
                end
            end
            local seating=#actions>0
            for _,p in M.prisoners() do
                if live(p.ped) and (vehicle(p.ped)==squad or (p.stage=="cuffed" and distance(me,p.ped)<=12)) then
                    ticket_action(actions,p)
                end
            end
            if #actions > 0 then
                return if seating then "Seat prisoner" else "Prisoner citations", function() open("Patrol car", actions, actions) end
            end
        end
        if target then return "Stopped vehicle", function() car_menu(me,target) end end
        return nil
    end
    function V.custody_key(me)
        if exitJob or V.searching then return true end
        local _, action = nearby(me)
        if not action then return false end
        action()
        return true
    end

    function V.update_custody(me, dt)
        local current = vehicle(me)
        if current and not cars[current] and M.driver(current) == me then patrol = current end
        finish_exit(me, dt)
        for car, scene in cars do
            if not valid(car) or distance(me, car) > 160 then
                forget(scene)
            elseif V.searching and V.searching.s == scene then
                V.search_tick(scene, me, dt, if current or M.speed(car) > 1 then math.huge else distance(me,car))
                if not V.searching and scene.record.searched and scene.prisoner and scene.prisoner.case then
                    scene.prisoner.case = V.make_case(scene.record)
                    M.log("custody: evidence updated for " .. scene.record.name)
                end
            end
        end
        if M.stop() or V.threat then return end
        local title, action = nearby(me)
        V.talk_stop = action ~= nil
        if action then V.talk_label, V.open_talk = title, action end
    end
end
