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
    draw={round_rect=function() end,rect=function() end},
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
