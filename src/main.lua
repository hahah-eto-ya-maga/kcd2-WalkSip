local function startMonitor()
  connectMenu()
  generation=generation+1
  local token=generation
  state={}
  local errors=0
  local function tick()
    if token~=generation then return end
    local ok,err=pcall(pollBeer)
    if not ok then
      state={}
      if errors==0 then log("beer monitor error "..tostring(err)) end
      errors=errors+1
    else errors=0 end
    Script.SetTimer(errors>0 and 1500 or 250,tick)
  end
  Script.SetTimer(250,tick)
end
WalkSipBeerEvents={}
function WalkSipBeerEvents:OnGameplayStarted()
  log("beer gameplay started")
  startMonitor()
end
function WalkSipBeerEvents:OnGameplayEnded()
  if active and active.fallTicks then detach(active) active=nil end
  generation=generation+1
  state={}
end
if UIAction and UIAction.RegisterEventSystemListener then
  for _,e in ipairs({"OnGameplayStarted","OnGameplayEnded"}) do
    local ok,err=pcall(UIAction.RegisterEventSystemListener,WalkSipBeerEvents,"",e,e)
    if not ok then log("beer event "..e.." "..tostring(err)) end
  end
end
startMonitor()

function WalkSipStop()
  state.queue=nil
  state.waiting=nil
  if not active then detach(pending) return end
  local ok,err = pcall(finish,active,"manual")
  if not ok then log(err) log("Stop failed") end
end
log("loaded 0.16.5")
-- Developer controls disabled for the public build.
--[[
pcall(function() System.AddCCommand("ws_audio","WalkSipAudio()","Toggle WalkSip OGG / game audio") end)
pcall(function() log("ca_UseIMG_CAF="..tostring(System.GetCVar("ca_UseIMG_CAF"))) end)
local function bind(key,cmd,fn)
  local ok,err = pcall(function()
    System.AddCCommand(cmd,fn .. "()", "WalkSip test")
    System.ExecuteCommand("bind " .. key .. " " .. cmd)
  end)
  if not ok then
    log(err)
    System.ExecuteCommand("bind " .. key .. " #" .. fn .. "()")
  end
end
bind("f6","ws_next","WalkSipNext")
bind("f7","ws_sip","WalkSipTry")
bind("f8","ws_stop","WalkSipStop")
log("F6 mode / F7 test / F8 stop")

]]
