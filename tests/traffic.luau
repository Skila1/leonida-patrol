local function noop() end
local stop={vehicle="car",stage="locate",mood="comply"}
local held,locked,plate,attempts=0,0,0,0
local function hold_vehicle() held+=1 end
local function lock_vehicle() locked+=1 end
local function dist_between() return 4 end
local function speed() return 0 end
local function pos() return 0,0 end
local function call() return true,0,1 end
local log,hint=noop,noop
local C={PULLOVER_RANGE_M=40,PULL_WAIT_S=10}
local V={
    pull_aside=function() attempts+=1 return false end,
    run_plate=function() plate+=1 end,radio_stop=noop,
    pull_blocked=noop,lateral=function() return 0 end,
}
-- TRAFFIC
try_pull_over("me")
assert(stop.stage=="halting" and held==1 and plate==1)
advance(stop,0.1)
assert(stop.stage=="stopped" and locked==1)
stop.stage="locate"
V.pull_aside=function(s)
    attempts+=1
    s.pull={tx=4,ty=20,fx=0,fy=1,x=0,y=0}
    return true
end
try_pull_over("me")
for i=1,5 do
    stop.timer+=0.25
    advance(stop,0.25)
end
assert(stop.stage=="stopped" and locked==2 and attempts==2)
print("PASS: missing shoulder and stationary driver short of target both allow contact")
