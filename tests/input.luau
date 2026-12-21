local hits,focus,legacy={},false,false
local V={UI={busy=function() return focus end}}
local C={}
local GameUI={is_menu_open=function() return legacy end}
local vise={joaat=function(name) return name end,native={available=function() return true end}}
local function call(name,signature,group,h,disable)
    assert(name=="PAD::DISABLE_CONTROL_ACTION" and group==0 and disable)
    hits[h]=true
end
-- CONTROLS
local function frame(expected)
    table.clear(hits)
    V.input_frame=true
    V.finish_input_frame()
    if expected then
        assert(hits[0x9469BE68] and hits[0xAC4BD4F1] and hits.input_select_weapon)
        assert(hits.input_veh_accelerate and hits[0x07CE1E61])
        assert(not hits[0x43DBF61F] and not hits[0x308588E6])
    else
        assert(next(hits)==nil)
    end
end
V.talk_open=true
frame(false)
focus=true
frame(true)
V.menu_at_start=V.has_menu()
focus=false
frame(true)
frame(false)
legacy=true
frame(true)
legacy=false
for _,key in {"show","bk"} do
    V[key]={}
    frame(true)
    V[key]=nil
    frame(false)
end
focus=true
V.finish_input_frame()
assert(next(hits)==nil)
print("PASS: modal input, closing frame, stale flags and stopped main handler")
