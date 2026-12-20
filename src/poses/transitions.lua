local function nextPose(job)
  local p=job.actor
  local h=p:GetBonePos("Hips").z
  local a=h-p:GetBonePos("LeftFoot").z
  local b=h-p:GetBonePos("RightFoot").z
  if math.max(a,b)>.63 then return "ws_track" end
  if not seated(p) then return job.clip end
  local ok,low=pcall(crouched,p)
  if ok and low then return "ws_zlow" end
  -- Only the right hand is still driven by the chair animation.
  local r=p:GetBonePos("RightHand").z-h
  if r>(job.desk and .155 or .19) and r<.42 then return "ws_table" end
  return "ws_trackseat"
end

local poses={ws_track=0,ws_trackseat=1,ws_table=2,ws_zlow=3}
local bases={[0]=7072,14144,14895,15646}
local function transfer(job,t,clip)
  local p=job.actor
  local a,b=poses[job.clip],poses[clip]
  local pair=a*3+b-(b>a and 1 or 0)
  local sample=math.floor(t*150+.5)
  if job.grid then
    local h=math.max(0,math.min(14,math.floor((job.grid-.44)*14/.089+.5)))
    local y=math.max(-4,math.min(4,math.floor((job.yaw or 0)/.195+.5)))
    sample=121+h*9+y+4
  end
  local frame=16397+3*(256*pair+sample)
  if p:SetAnimationTime(0,layer,frame/job.frames)==false then return false end
  if p:SetAnimationSpeed(0,layer,1/8.4)==false then return false end
  job.bridge={clip=clip,t=t,untilTime=_time+.28,frame=frame}
  log(string.format("blend %s -> %s phase=%.3f frame=%d",job.clip,clip,t,frame))
  return true
end
local function land(job)
  local p=job.actor
  local clip,t=job.bridge.clip,job.bridge.t
  local frame=t*150
  local row
  if job.grid then
    row=math.max(0,math.min(119,math.floor((job.grid-.44)*119/.089+.5)))
    job.yaw=math.max(-.78,math.min(.78,job.yaw or 0))
    frame=151+5*row+(job.reverse and 3-job.yaw or 1+job.yaw)
  end
  job.base=bases[poses[clip]]
  assert(p:SetAnimationTime(0,layer,(job.base+frame)/job.frames)~=false)
  assert(p:SetAnimationSpeed(0,layer,1)~=false)
  job.bridge=nil
  job.clip,job.seat,job.desk=clip,clip~="ws_track",clip=="ws_table"
  job.tip=clip=="ws_trackseat" or clip=="ws_zlow"
  job.picked,job.putting=job.attached,nil
  job.strip,job.walkYaw,job.walkUntil,job.depth,job.lead=nil,nil,nil,0,0
  job.row,job.last=row,t
  if not job.desk and not job.mug then mount(job) end
  job.nextPose=_time+.10
  log("landed "..clip)
  return t
end
local function followPose(job,t)
  if not job.live or t>=.80 or _time<(job.nextPose or 0) then return true end
  job.nextPose=_time+.04
  local ok,clip=pcall(nextPose,job)
  if not ok or clip==job.clip then job.candidate=nil return true end
  if job.candidate~=clip then
    job.candidate,job.since=clip,_time
    return true
  end
  if _time-job.since<(clip=="ws_table" and .42 or .14) then return true end
  job.candidate=nil
  return transfer(job,t,clip)
end
