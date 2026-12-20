local capacities={19,19,18,17,16,15,14,13,11,9,7,5,3,2,1,0}
local function clearAle(job)
  for slot=1,2 do
    if job.layers and job.layers[slot] then
      pcall(job.mug.FreeSlot,job.mug,slot)
      job.layers[slot]=nil
    end
  end
end
local function primeAle(job)
  local e=job.mug
  local result=e:LoadObject(1,"objects/walksip/a0_16.cgf")
  assert(result~=false and result~=-1,"initial ale mesh failed")
  job.layers={[1]=0}
  assert(e:SetSlotPos(1,{x=-.0052,y=.0045,z=0})~=false,"initial ale offset failed")
  assert(e:SetSlotAngles(1,{x=0,y=0,z=0})~=false,"initial ale angle failed")
  job.front,job.level,job.tilt=1,16,0
  log("ale primed before attachment")
end
local function updateAle(job,t)
  local e=job.mug
  if job.empty or not e or not job.attached or not job.live then return end
  if job.aleTick and _time<job.aleTick then return end
  job.aleTick=_time+WS_LIQUID_INTERVAL
  if not job.desk and t<.16 then return end
  local a=e:GetWorldAngles()
  local up=math.cos(a.x)*math.cos(a.y)
  local degrees=math.deg(math.acos(math.max(-1,math.min(1,up))))
  local held=job.contact and _time-job.begin-job.contact or 0
  local remaining=math.max(0,math.ceil(16*(1-held/WS_DRAIN_SECONDS)))
  if remaining==0 or job.released or t>=.7 or (degrees>=WS_EMPTY_ANGLE and held>.25) then
    job.empty=true
    clearAle(job)
    log(string.format("ale empty tilt=%.1f held=%.2f",degrees,held))
    return
  end
  -- Limit early visual drainage on the standing raise, where the wrist
  -- starts out nearly horizontal. Ease back to the real tilt during the sip.
  local visual=degrees
  if not job.seat then
    local blend=math.min(1,held/3.8)
    visual=math.min(degrees,54+34*blend, degrees*(.78+.22*blend))
  end
  job.filtered=(job.filtered or visual)*.55+visual*.45
  local tilt=job.tilt
  if not tilt or math.abs(job.filtered-tilt*6)>4.8 then
    tilt=math.min(15,math.floor(job.filtered/6+.5))
  end
  local level=math.min(job.level or 16,remaining,math.max(1,capacities[tilt+1]))
  local az=math.atan2(math.sin(a.x)*math.cos(a.y),-math.sin(a.y))
  job.layers=job.layers or {}
  if job.retire and _time>=job.retire then
    local old=3-job.front
    if job.hidden then
      e:DrawSlot(job.front,1)
      job.hidden=nil
    end
    e:FreeSlot(old)
    job.layers[old]=nil
    job.retire=nil
  end
  if not job.retire and (job.tilt~=tilt or job.level~=level) then
    local path="objects/walksip/a"..tilt.."_"..level..".cgf"
    local slot=job.front==1 and 2 or 1
    local result=e:LoadObject(slot,path)
    assert(result~=false and result~=-1,"ale mesh failed "..path)
    job.layers[slot]=tilt
    assert(e:SetSlotPos(slot,{x=-.0052,y=.0045,z=0})~=false,"ale offset failed")
    if job.front then
      if e.DrawSlot then
        local ok,res=pcall(e.DrawSlot,e,slot,0)
        job.hidden=ok and res~=false
      end
      job.retire=_time+(job.hidden and .145 or .17)
    end
    job.front=slot
    job.level,job.tilt=level,tilt
    log(string.format("ale level=%d tilt=%.1f mesh=%d held=%.2f slot=%d load=%s",level,degrees,tilt,held,slot,tostring(result)))
  end
  for slot,angle in pairs(job.layers) do
    assert(e:SetSlotAngles(slot,{x=0,y=0,z=angle>0 and az or 0})~=false,"ale angle failed")
  end
end
local function showAle(job,t)
  if job.empty or not job.mug then return end
  local ok,err=pcall(updateAle,job,t)
  if not ok then
    job.empty=true
    clearAle(job)
    log("ale disabled "..tostring(err))
  end
end

