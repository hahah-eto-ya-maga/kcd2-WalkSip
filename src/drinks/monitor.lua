local function pollBeer()
  local p=actor()
  if not p or unconscious(p) or not p.inventory or not p.soul or
    (Game and Game.IsLoadingEngineSaveGame and Game.IsLoadingEngineSaveGame()) then
    state={} return
  end
  local count=tonumber(p.inventory:GetCountOfClass(beerId))
  if not count then state={} return end
  local level=readSkill(p.soul,"GetSkillLevel")
  local xp=readSkill(p.soul,"GetSkillProgress")
  local dru=intoxication(p.soul)
  local b=state
  if b.player~=p then
    state={player=p,count=count,dru=dru,xp=xp,level=level,age=0,seen=-100}
    log("beer ready count="..count.." drinking="..tostring(level).." progress="..tostring(xp))
    return
  end
  b.age=b.age+1
  if b.queue and not active and not visible() then
    local queued=b.queue
    b.queue=nil
    if b.age-queued.age<100 then playConfirmed(p,queued.reason) end
  end
  local delta=b.count-count
  if count>0 or delta>0 or b.waiting then sampleGround(p,b,delta) end
  -- Ignore an existing upward trend from a previous drink.
  local rise=dru and b.dru and (dru-b.dru) or 0
  -- Compare with the trend before the inventory paused the game.
  local resume=(b.rise or 0)<=.00001 and (b.lastGrowth or -100)>=b.age-5
  local previousRate=resume and b.lastRate or 0
  if rise>.00001 then b.lastGrowth,b.lastRate=b.age,rise end
  local baseline=math.max(b.rise or 0,b.prior or 0,0)
  if rise>math.max(.00001,baseline*1.5) then b.alcoholAt=b.age end
  -- A sustained increase can be smaller than a single spike at high intoxication.
  local mean=(math.max(0,b.prior or 0)+math.max(0,b.rise or 0))*.5
  -- At the drunk threshold a drink can restore the pre-menu rate without exceeding it.
  local resumed=dru and dru>=.32 and baseline>.00001 and (b.rise or 0)<baseline*.4
  b.prior,b.rise,b.dru=b.rise,rise,dru
  local up=(xp and b.xp and xp>b.xp) or (level and b.level and level>b.level)
  if up then b.seen=b.age end
  if delta~=0 or up then
    local menuStatus=visible()
    log("beer count="..b.count.."->"..count.." level="..tostring(level).." xp="..tostring(b.xp).."->"..tostring(xp).." ui="..tostring(menuStatus))
  end
  b.count,b.level,b.xp=count,level,xp
  if delta~=0 then
    b.waiting=nil
    -- Decide at inventory change, before menu closure and delayed confirmation.
    local phase=active and (active.last or 0) or 1
    -- A single poll can cover multiple beers. Confirm once for the whole batch.
    if delta>0 and phase>=WS_QUEUE_PHASE and not b.queue then
      b.waiting={start=b.age,clear=0,resumeRate=resumed and baseline or nil,steady=0,previousRate=previousRate,threshold=math.max(.00001,baseline*1.09,mean*1.35),hits=0}
      if active then log("beer pending during sip") end
    else b.seen,b.alcoholAt=-100,nil end
  end
  local w=b.waiting
  if not w then return end
  if w.resumeRate and b.age-w.start<=6 then
    w.steady=rise>w.resumeRate*.70 and w.steady+1 or 0
    if w.steady>=5 then w.confirmed="resumed" end
  end
  w.hits=rise>w.threshold and w.hits+1 or 0
  if w.hits>=2 and b.age-w.start<=3 and not w.confirmed then
    w.confirmed="sustained"
  end
  if b.seen>=w.start-2 then w.confirmed="skill"
  elseif b.alcoholAt and b.alcoholAt>=w.start-1 and b.age-w.start<=12 then
    w.confirmed="dru"
  end
  if b.age-w.start>120 or (not w.confirmed and b.age-w.start>12) then
    log("beer skipped confirmed="..tostring(w.confirmed))
    b.waiting=nil return
  end
  if w.confirmed~="skill" and b.dropAt and b.dropAt>=w.start-1 then
    log("beer skipped ground bottle")
    b.waiting=nil b.alcoholAt=nil b.dropAt=nil
    return
  end
  if w.previousRate>0 and w.confirmed~="skill" and not w.checked then
    if b.age-w.start<4 then return end
    w.checked=true
    if rise<=w.previousRate*.75 then
      log("beer skipped fading after pause")
      b.waiting=nil b.alcoholAt=nil
      return
    end
  end
  if visible() then w.clear=0 return end
  w.clear=w.clear+1
  if not w.confirmed or w.clear<3 then return end
  b.waiting=nil b.seen=-100 b.alcoholAt=nil
  if active then
    b.queue={reason=w.confirmed,age=b.age}
    log("beer queued "..w.confirmed)
  else
    playConfirmed(p,w.confirmed)
  end
end
