local before=starts
local staleBeer=timers[250]
WalkSipBeerEvents:OnGameplayStarted()
poll(2)
beer=4 poll(15) assert(starts==before)
beer=5 poll(1) menu=true beer=4 xp=.25 poll(6)
assert(starts==before)
menu=false poll(4) assert(starts==before+1 and cup and calls[#calls]=="ws_trackseat")
WalkSipStop() poll(8) assert(starts==before+1 and not cup)
beer=3 poll(1) xp=.3 poll(3) assert(starts==before+2) WalkSipStop()
beer=2 level=5 xp=0 combat=true poll(4) assert(starts==before+2)
combat=false beer=1 xp=.2 poll(1) WalkSipBeerEvents:OnGameplayEnded()
staleBeer() WalkSipBeerEvents:OnGameplayStarted() poll(5)
assert(starts==before+2)
beer=0 xp=nil poll(16) assert(starts==before+2)
for _,fn in ipairs({function() end,function() return nil end,function() error("unknown menu") end,function() return false end}) do
 UIAction.IsVisible=fn beer=0 xp=.46875 level=15 WalkSipBeerEvents:OnGameplayStarted() poll(2)
 local n=starts
 beer=2 poll(3) assert(starts==n)
 beer=1 xp=.492188 poll(6) assert(starts==n+1 and cup and calls[#calls]=="ws_trackseat")
 WalkSipStop() poll(8) assert(starts==n+1 and not cup)
end

-- Two inventory actions can arrive together on the first tick after a pause.
do
 local n=starts
 local oldScan,oldDru=System.GetEntitiesInSphere,player.soul.GetDerivedStat
 local ground,d={},.25
 System.GetEntitiesInSphere=function() return ground end
 player.soul.GetDerivedStat=function() return d end
 beer=10 level=15 xp=.515625 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 beer=8 xp=.570312 poll(6)
 assert(starts==n+1 and cup,"10 to 8 with skill gain")
 WalkSipStop() poll(6) assert(starts==n+1 and not cup)
 beer=6 poll(16) assert(starts==n+1,"batch without confirmation")
 ground[1]={id=42,item={GetUIName=function() return "ui_nm_beer" end}}
 beer=0 d=.28 poll(16) assert(starts==n+1,"batch dropped during intoxication")
 beer=4 poll(4) beer=3 xp=.59 poll(6)
 assert(starts==n+2 and cup,"next single drink")
 WalkSipStop() poll(6)
 System.GetEntitiesInSphere,player.soul.GetDerivedStat=oldScan,oldDru
end

-- Interrupt the raise before contact, then verify the next sip is audible.
do
 local clock=10
 local human=player.human
 System.GetCurrAsyncTime=function() return clock end
 for _,mode in ipairs({"pause","dialog","normal"}) do
  local first=#keys
  player.human={IsInDialog=function() return mode=="dialog" end}
  WalkSipTry()
  assert(busy)
  for i=1,320 do
   if not busy then break end
   if mode=="pause" and i==32 then clock=clock+3 end
   clock=clock+.04 _time=_time+.04 t=t+.008*speed timers[40]()
  end
  assert(not busy and not cup)
  local count=0
  for i=first+1,#keys do if keys[i]:find("wh_snd_playfile",1,true) then count=count+1 end end
  assert(count==(mode=="normal" and 1 or 0),mode.." sounds "..count)
 end
 player.human=human
 System.GetCurrAsyncTime=nil
end
