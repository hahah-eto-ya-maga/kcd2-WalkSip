import ctypes as c, pathlib as p, sys, os
lua=c.CDLL(os.getenv('LUA51_DLL',r'C:\Program Files\obs-studio\bin\64bit\lua51.dll'))
P=c.c_void_p
lua.luaL_newstate.restype=P
L=P(lua.luaL_newstate());lua.luaL_openlibs(L)
lua.lua_tolstring.restype=c.c_char_p
def run(src):
 if lua.luaL_loadstring(L,src) or lua.lua_pcall(L,0,0,0):raise RuntimeError(lua.lua_tolstring(L,-1,None))
src=(p.Path(__file__).resolve().parents[1]/"dist/walksip.lua").read_bytes()
run(b"""
keys={} calls={} timers={} logs={}
System={LogAlways=function(s) table.insert(logs,s) end, AddCCommand=function() error("test command") end,ExecuteCommand=function(s) if s:find("wh_snd_playfile",1,true) then assert(s=="wh_snd_playfile Localization/dialog/walksip/sip_35") end table.insert(keys,s) end}
Script={SetTimer=function(ms,f) timers[ms]=f if ms==1 or ms==10 then timers[40]=f end end}
Game={SendInfoText=function() end}
""")
run(src)
run(b"""
assert(#keys==0)
local build,change,shown
local vars={cfgie_ver=1}
local disk=nil
System.GetCVar=function(k) return vars[k] end
System.SetCVar=function(k,v)
 vars[k]=v
 if k=="cfgie_cmd" then
  if v:sub(1,1)=="r" then vars.cfgie_data=disk or "ERR:no config file found"
  else disk=vars.cfgie_data:match("volume=%d+;") vars.cfgie_data="OK:mock" end
 end
end
MCM={RegisterValueChangeListener=function(id,f) assert(id=="walksip") change=f end,
 RegisterBuildSettingsListener=function(f) build=f end,
 AddMod=function() end, AddSlider=function(m,id,label,t,lo,hi,step,d,suffix) assert(lo==0 and hi==100 and step==5 and d==80) end,
 SetValue=function(m,id,v) shown=v end}
WalkSipBeerEvents:OnGameplayStarted()
build() assert(shown==80)
change("volume",-4) build() assert(shown==0)
change("volume",115) build() assert(shown==100)
change("volume",35) build() assert(shown==35 and disk=="volume=35;")

WalkSipTry()

local busy,t,starts,stops=false,0,0,0
System.GetViewCameraPos=function() return {x=100,y=100,z=101.7} end
System.GetViewCameraDir=function() return {x=0,y=1,z=0} end
local cup=false
local positions={} local angle
ENTITY_FLAG_NO_SAVE=16
local spawned=false
System.SpawnEntity=function(params)
 assert(not spawned and params.flags==16 and params.properties.Physics.bPhysicalize==false)
 spawned=true
 return {id=71,SetSlotAngles=function(self,slot,v) angle=v.z end}
end
System.RemoveEntity=function(id) assert(id==71 and spawned) spawned=false end
player={
CreateBoneAttachment=function(self,slot,bone,name) assert(not cup and bone=="LeftHand") cup=true end,
SetAttachmentObject=function(self,slot,name,id,objSlot) assert(cup and spawned and id==71 and objSlot==-1) end,
SetAttachmentPos=function(self,slot,name,v)
 local c,s=math.cos(angle),math.sin(angle)
 assert(math.abs(v.x+c*0.09-s*0.0054-0.066)<0.00001)
 assert(math.abs(v.y+s*0.09+c*0.0054+0.013)<0.00001)
 positions[angle]=true
end,
DestroyAttachment=function(self,slot,name) assert(cup and name=="walksip_08_mug") cup=false end,
SetAnimationBlendOut=function(self,slot,l,s) assert(l==7 and s==0.55) end,
GetWorldPos=function() return {x=100,y=100,z=100} end,
GetBonePos=function() error("unknown") end,
StartAnimation=function(self,slot,name,layer) assert(slot==0 and layer==7) table.insert(calls,name) starts=starts+1 busy=true t=0 return true end,
IsAnimationRunning=function(self,slot,l) return l==7 and busy end,
GetAnimationTime=function() return t end,
StopAnimation=function(self,slot,l) assert(l==7 and slot==0) stops=stops+1 busy=false end}
WalkSipTry() WalkSipTry() assert(starts==1)
timers[100]() t=0.97 timers[100]() assert(stops==0)
assert(table.concat(logs):find("cam=0.0000,0.0000,1.7000",1,true))
System.GetViewCameraPos=nil
t=1 timers[100]() timers[450]() assert(stops==1)
WalkSipTry() local stale=timers[100] WalkSipStop() WalkSipTry() stale()
assert(starts==3 and stops==2)
t=0.6 timers[100]() t=0.1 timers[100]() WalkSipStop() WalkSipTry()
assert(stops==2 and starts==3)
busy=false WalkSipTry() local saved=player player=nil timers[100]() assert(stops==2 and starts==4)
player=saved busy=false
assert(not cup and not spawned)
assert(calls[1]=="ws_mid")
_time=0
local pitch=0
local peak=0
local sitting=false
System.GetViewCameraDir=function() return {x=0,y=1,z=pitch} end
player.GetSpeed=function() return 0 end
player.GetBonePos=function(self,n) return {z=n=="Hips" and (sitting and .52 or .95) or .08} end
local function trial(z,clip)
 pitch=z
 WalkSipTry() assert(calls[#calls]==clip and cup)
 pitch=-z
 for i=1,50 do t=i/50 timers[100]() end
 assert(not busy and not cup and not spawned)
end
trial(-.5,"ws_mid") trial(0,"ws_mid") trial(.5,"ws_mid")
sitting=true
trial(-.30,"ws_stool") trial(0,"ws_stool") trial(.5,"ws_stool") trial(-.5,"ws_stool")
WalkSipNext() trial(.6,"ws_leftsip")
WalkSipNext() trial(-.6,"ws_seat")
WalkSipNext() trial(-.6,"ws_stool")
WalkSipNext() trial(.5,"ws_stool")
WalkSipNext()
sitting=false
local seeks,speed=0,1
local function scale() return 150/25612 end
player.GetAnimationTime=function() return calls[#calls]=="ws_stool" and t or t*scale() end
player.SetAnimationTime=function(self,slot,l,v)
 v=v/scale() assert(slot==0 and l==7 and math.abs(v+t-1.08)<.001)
 seeks=seeks+1 t=v
end
player.SetAnimationSpeed=function(self,slot,l,v) assert(slot==0 and l==7) speed=v end

sitting=false
for case=1,16 do
 sitting=(case-1)%8>=4
 if case==9 then WalkSipNext() WalkSipNext() WalkSipNext() end
 player.GetSpeed=function() return 0 end
 local old=starts
 seeks=0 pitch=-.55 WalkSipTry()
 assert(calls[#calls]==(sitting and "ws_trackseat" or "ws_track"))
 local first=#logs+1 local startTime=_time
 for i=1,300 do
  if not busy then break end
  if case%4~=1 then
   if i==69 or i==126 then pitch=.62 end
   if i==98 or i==154 then pitch=-.55 end
   if i==95 or i==152 then assert(math.min(t,1.08-t)>(sitting and (i==95 and .508 or .524) or .524) and cup and starts==old+1,"missed lift "..case.." "..i) end
   if i==124 then assert(math.min(t,1.08-t)<(sitting and .462 or .445) and cup) end
  end
  _time=_time+.04 t=t+.008*speed timers[40]()
  if case%4==0 and i==59 then WalkSipStop() timers[40]() end
 end
 local plays,ends=0,0
 for j=first,#logs do
  if logs[j]:find("sip request") then assert(logs[j]:find("sip request 35")) plays=plays+1 end
  if logs[j]:find("sip end") then ends=ends+1 end
  assert(not logs[j]:find("timeout") and not logs[j]:find("f_ge_drinking"))
 end
 assert(plays==1 and ends==1)
 if case%4~=0 then assert(_time-startTime>8.5 and _time-startTime<10) end
 assert(starts==old+1 and not busy and not spawned and not cup and speed==1 and seeks<=4)
end
WalkSipNext() trial(-.6,"ws_stool")
WalkSipNext()
local beer,level,xp,menu=5,4,.2,false
local combat=false
player.inventory={GetCountOfClass=function(self,guid) assert(guid=="52afd6fa-9377-457c-83a2-b5b39321a4dc") return beer end}
player.soul={GetSkillLevel=function() return level end,GetSkillProgress=function() return xp end, IsInCombatMode=function() return combat end}
UIAction={IsVisible=function() return menu end}
local function poll(n) for i=1,n do timers[250]() assert(not timers[1500],logs[#logs]) end end
""" + (p.Path(__file__).parent / (sys.argv[1]+'.lua')).read_bytes() + b"""
local orig=player.GetBonePos
player.GetBonePos=function(self,n)
 local heights={Hips=.5126,LeftFoot=.1147,RightFoot=.1003,LeftHand=.7697,RightHand=.7757,LeftForeArm=.7873}
 return {z=heights[n] or 0}
end
local initial=starts pitch=-.55 WalkSipTry() assert(calls[#calls]=="ws_table" and not cup)
for i=1,300 do
 if not busy then break end
 if i==69 or i==126 then pitch=.62 end
 if i==98 or i==154 then pitch=-.55 end
 if i==95 or i==152 then assert(math.min(t,1.08-t)>(sitting and (i==95 and .508 or .524) or .524) and cup and starts==initial+1) end
 if i==124 then assert(math.min(t,1.08-t)<(sitting and .462 or .445) and cup) end
 _time=_time+.04 t=t+.008*speed timers[40]()
 if t<.115 or t>=.80 then assert(not cup) else assert(cup) end
end
assert(not busy and not spawned)
assert(speed==1)
local yaw,body=0,0
player.GetWorldAngles=function() return {z=body} end
System.GetViewCameraDir=function() return {x=math.sin(yaw-body),y=math.cos(yaw-body),z=pitch} end
player.SetAnimationTime=function(self,slot,l,v)
 assert(v>=0 and v<=1)
 t=v/scale()
end
for n=1,5 do
 if n>1 then player.GetBonePos=orig sitting=n==2 end
 player.GetSpeed=function() return n==5 and 2 or 0 end local old=starts local first=#logs+1
 WalkSipTry()
 local right,left=false,false
 for i=1,305 do
  if not busy then break end
  body=n==5 and (i<95 and -i*.09 or (i-190)*.09) or i*.017
  yaw=n>=4 and 0 or (i<95 and .9 or (i<127 and -.9 or .7))
  pitch=i<96 and -.5 or .62
  _time=_time+.04 t=t+.008*speed timers[40]()
  if t>1 then
   assert(n~=4 and cup)
   local frame=t*150 local off=(frame-151)%5 local side=off<=2 and off-1 or 3-off if n==5 then side=(math.floor((frame-3751)/41)-40)/50 end
   if i==90 then right=side>.32 and (n==5 or (frame-151)%600<((calls[#calls]=='ws_trackseat' or calls[#calls]=='ws_zlow') and 55 or 5)) end
   if i==123 then left=side<-.32 and (n==5 or (frame-151)%600>=((calls[#calls]=='ws_trackseat' or calls[#calls]=='ws_zlow') and 525 or 585)) end
  end
 end
 local sounds=0
 for i=first,#logs do
  if logs[i]:find("sip request") then sounds=sounds+1 end
  assert(not logs[i]:find("timeout") and not logs[i]:find("failed"))
 end
 assert((n==4 or (right and left)) and starts==old+1 and sounds==1 and not cup and not busy and not spawned and speed==1,"yaw case "..n.." "..tostring(right).." "..tostring(left).." "..sounds)
end
player.GetBonePos=orig
player.soul=nil

player.SetAttachmentObject=function() return false end
WalkSipTry() assert(not cup and not spawned) WalkSipStop()
player.StartAnimation=function() return false end
WalkSipTry() assert(not cup and not busy)
""")
for v in [0,5,75,100,150]:
 run(('System.GetCVar=function(k) if k=="cfgie_ver" then return 1 elseif k=="cfgie_data" then return "volume='+str(v)+';" end end; MCM.AddSlider=function()end; MCM.SetValue=function(m,k,v) saved=v end; MCM.RegisterBuildSettingsListener=function(f) f() end').encode())
 run(src)
 run(('assert(saved=='+str(v if v<=100 else 80)+')').encode())
lua.lua_close(L)
print("Lua 5.1 mock tests passed")
