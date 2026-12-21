-- Standalone Luau test for the interaction menu, including the UI focus lifecycle.
local down, held = {}, {}
local focused, native, calls, cancels, selected, last = nil,nil,0,0,nil,nil
local real = {
    menu = function(rows, opts)
        assert(#rows <= 12)
        native={rows=rows,opts=opts}
        return true
    end,
    close_menu = function() native=nil end,
    is_menu_open = function() return native ~= nil end,
}
local ui = {
    input = {pressed=function(k) return down[k] end, held=function(k) return held[k] end},
    focus=function(p) assert(focused==nil) focused=p end,
    unfocus=function(p) assert(focused==p) focused=nil p:_closed() end,
    busy=function() return focused~=nil end,
    draw={width=function() return 3840 end,height=function() return 1080 end,round_rect=function() end,rect=function() end},
}
local V={UI=ui,ui_ready=true,block_controls=function() end,put=function() end,
    record_list=function(p,_,paint) paint(p) end}
local opts={title="Stop on foot",on_select=function(i,text)
    calls+=1 selected=i last=text
end,on_cancel=function() cancels+=1 end}
local vise = {log=print}
-- MODULES
require("leonida_patrol_interaction")({GameUI=real,V=V,C={}})
local function tick(keys)
    held,down=keys or {},keys or {}
    if focused then
        if focused:update(0.03) then focused:draw(true) else ui.unfocus(focused) end
    end
    V.sync_list_tick()
end
-- The row under the mouse is authoritative even if a controller selected another one.
local mouse,clicked=nil,nil
V.mouse=function() local m=mouse mouse=nil return m end
assert(real.menu({"One",{text="Locked",enabled=false},"Three"},{title="Mouse",on_select=function(i) clicked=i end}))
tick()
mouse={x=1200,y=535,left=true}
tick()
assert(not clicked and focused)
mouse={x=1200,y=570,left=true}
tick()
assert(clicked==3 and not focused)
V.mouse=nil
local rows={"Ask for ID",{text="Not available",enabled=false},"Ask questions","Frisk","Tests","Follow","Call","Wait","Citation","Arrest","Release","Transport","Uncuff"}
assert(real.menu(rows,opts))
assert(real.is_menu_open())
tick({accept=true})
tick({accept=true})
assert(calls==0)
tick()
tick({down=true})
assert(focused.visible==3)
for i=1,6 do tick({down=true}) end
assert(focused.visible==9)
tick({down=true,accept=true})
assert(calls==0 and focused.visible==10)
tick({up=true})
tick({accept=true})
assert(calls==1 and selected==9 and last=="Citation" and not real.is_menu_open())
tick()
assert(calls==1)
assert(real.menu(rows,opts))
tick()
tick()
tick({up=true})
assert(focused.visible==13)
tick({accept=true})
assert(selected==13 and last=="Uncuff")
assert(real.menu(rows,opts))
tick()
tick()
tick({back=true,accept=true})
assert(cancels==1 and calls==2)
assert(real.menu(rows,opts))
tick()
real.close_menu()
tick()
assert(cancels==1 and calls==2 and not real.is_menu_open())
-- Returning from a submenu restores the action, even if rows moved.
local citizen = {}
local kept, presses = nil, 0
local function selectRow(i, _, stay)
    presses += 1
    kept = stay
end
local main = {title="Traffic stop",scope=citizen,on_select=selectRow}
local tests = {title="Tests",scope=citizen,in_place="Done",on_select=selectRow}
local choices = {"Breath", "Drug", "Inspect", "Back"}
assert(real.menu({"ID","Tests","Arrest"},main))
tick()
tick({down=true})
tick({accept=true})
assert(not focused and not kept)
assert(real.menu(choices,tests))
tick({accept=true})
tick({down=true})
tick({accept=true})
assert(kept and focused and focused.row==2 and focused.history.marks.Drug=="Done")
tick({accept=true})
assert(presses==2, "held A repeated a test")
tick({down=true})
tick({accept=true})
assert(presses==3 and focused.visible==3 and focused.history.marks.Inspect=="Done")
tick({down=true})
tick({accept=true})
assert(not focused and not kept)
assert(real.menu({"ID","Plate","Tests","Arrest"},main))
tick()
assert(focused.visible==3, "parent lost the selected action")
tick({back=true})
assert(real.menu(choices,tests))
tick()
assert(focused.visible==3 and focused.history.marks.Drug=="Done")
tick({back=true})
tests.scope={}
assert(real.menu(choices,tests))
tick()
assert(focused.visible==1 and next(focused.history.marks)==nil)
tick({back=true})
assert(real.menu({{text="ID",in_place="Done"},"Tests"},main))
tick()
assert(focused.row==2)
tick({up=true})
tick({accept=true})
assert(focused and kept and focused.history.marks.ID=="Done")
tick({back=true})
assert(not focused)
-- Follow a real stop through ID, tests, questions, citations and back.
local stop = {stage="stopped",record={name="Example"},driver_out=true}
local GameUI, C, log = real, {QUESTIONS={"First","Second"},OFFENSES={{text="One",fine=15,applies=function() return true end},{text="Two",fine=20,applies=function() return true end}}}, print
local function hint() end
local function finish_with_citation(s,o) s.ticket=o end
V.hex = tostring
V.follow_label = function() return "Follow me" end
V.breath_test = function(r) r.breath=true end
V.drug_test = function(r) r.drug=true end
V.answer = function(r,k,i) r.answer=i return "OK" end
V.id_text = function() return "ID" end
V.radio_id, V.show_license = hint, hint
V.x_impound = true
-- TALK
local function press(action)
    tick({[action]=true})
    if V.menu_next then
        local nextMenu = V.menu_next
        V.menu_next = nil
        nextMenu()
    end
    tick()
end
open_talk_menu()
tick()
press("accept")
assert(stop.record.checked and V.talk_open and focused.row==1)
for _=1,3 do press("down") end
press("accept")
press("accept")
press("down")
press("accept")
assert(stop.record.breath and stop.record.drug and focused.row==2 and V.talk_open)
press("back")
assert(focused.row==4)
press("accept")
assert(focused.row==2)
press("back")
press("up")
press("accept")
press("down")
press("accept")
assert(stop.record.answer==2 and focused.row==2 and V.talk_open)
press("back")
assert(focused.row==3)
-- The driver is outside, so navigation skips the disabled Order out row.
for _=1,5 do press("down") end
assert(focused.row==9)
press("accept")
press("down")
press("accept")
assert(stop.ticket==C.OFFENSES[2] and focused.row==2 and V.talk_open)
press("back")
assert(focused.row==9)
press("back")
assert(not V.talk_open)
V.ui_ready=false
assert(real.menu(rows,opts))
local first=native
native=nil
first.opts.on_select(11)
V.menu_next()
assert(native.rows[3]=="Uncuff")
native.opts.on_select(3)
assert(calls==3 and selected==13)
print("Interaction checks passed")
