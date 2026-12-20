local defaultGain=WS_VOLUME
local gain=defaultGain
local loaded=false
local serial=0
local function config(op)
  if not System.GetCVar or not System.SetCVar or not System.GetCVar("cfgie_ver") then return nil end
  local data=op=="r" and "walksip" or ("walksip|ws_setting|volume="..gain..";")
  serial=serial+1
  if System.GetCVar("cfgie_cmd")==op..serial then serial=serial+1 end
  System.SetCVar("cfgie_data",data)
  System.SetCVar("cfgie_cmd",op..serial)
  return System.GetCVar("cfgie_data")
end
local function loadGain()
  if loaded then return end
  local ok,res=pcall(config,"r")
  if not ok or type(res)~="string" or res=="walksip" then return end
  local v=tonumber(string.match(res,"^volume=(%d+);?$"))
  if v and v<=100 then gain=v end
  loaded=true
  log("config volume "..gain)
end
local connected=false
local function changeVolume(id,v)
  if id~="volume" or type(v)~="number" or v~=v then return end
  gain=math.max(0,math.min(100,math.floor(v+0.5)))
  loaded=true
  log("volume "..gain)
  local ok,res=pcall(config,"w")
  if not ok or type(res)~="string" or res:sub(1,3)~="OK:" then log("volume save failed "..tostring(res)) end
end
local function buildSettings()
  loadGain()
  MCM.AddMod("walksip","WalkSip")
  MCM.AddSlider("walksip","volume","Sip volume","Applies to the next drink. 0% = mute.",0,100,5,defaultGain,"%")
  if MCM.SetValue then MCM.SetValue("walksip","volume",gain) end
end
local function connectMenu()
  loadGain()
  if connected or not MCM then return end
  local ok,err=pcall(function()
    MCM.RegisterValueChangeListener("walksip",changeVolume)
    MCM.RegisterBuildSettingsListener(buildSettings)
  end)
  connected=ok
  if ok then log("MCM ready") else log("MCM "..tostring(err)) end
end
connectMenu()
