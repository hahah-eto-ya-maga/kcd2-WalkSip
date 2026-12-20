local function sideLook(p,view)
  local x,y
  if p.GetWorldAngles then
    local ok,a=pcall(p.GetWorldAngles,p)
    if ok and a and a.z then x,y=math.cos(a.z),math.sin(a.z) end
  end
  if not x then
    local l=p:GetBonePos("LeftUpLeg")
    local r=p:GetBonePos("RightUpLeg")
    x,y=r.x-l.x,r.y-l.y
  end
  local span=math.sqrt((x*x+y*y)*(view.x*view.x+view.y*view.y))
  if span<.001 then return nil end
  local side=(x*view.x+y*view.y)/span
  local amount=math.max(0,math.min(1,(math.abs(side)-.070)/.56))
  return side<0 and -amount or amount
end
local function walkFollow(job,target,goal,dt)
  local p=job.actor
  local phase=job.grid
  local old=job.strip
  if old then
    phase=(p:GetAnimationTime(0,layer)*job.frames-job.base-3751-old*41+61)/150
    if phase<.41 or phase>.67 then phase=job.grid old=nil end
  end
  local u=math.min(phase,1.08-phase)
  local down=phase>=.54
  if target>u+.004 then down=false elseif target<u-.004 then down=true end
  local yaw=job.walkYaw or job.yaw or 0
  yaw=yaw+math.max(-dt*3,math.min(dt*3,(goal-yaw)*(1-math.exp(-dt*10))))
  job.walkYaw=yaw
  local index=40+math.max(-40,math.min(40,yaw*50))
  local strip=old
  if not strip or math.abs(index-strip)>.8 then strip=math.floor(index+.5) end
  local nextPhase=down and 1.08-u or u
  if strip~=old or math.abs(nextPhase-phase)>.0001 then
    local pos=3751+strip*41+150*nextPhase-61
    if p:SetAnimationTime(0,layer,(job.base+pos)/job.frames)==false then error("walking turn failed") end
    job.seeks=(job.seeks or 0)+1
  end
  local speed=math.max(.002,math.min(.77,(down and u-target or target-u)*36))
  if p:SetAnimationSpeed(0,layer,speed)==false then error("walking speed failed") end
  job.grid,job.strip,job.yaw=u,strip,(strip-40)/50
  if job.n%48==0 then log(string.format("walk yaw=%.2f height=%.3f seeks=%d",job.yaw,u,job.seeks)) end
  return true
end

local function steer(job,t,target,held,view)
  local p=job.actor
  local ok,goal=pcall(sideLook,p,view)
  if not ok or not goal then goal=job.yaw or 0 end
  local dt=math.max(.001,math.min(.08,_time-(job.turnTime or (_time-.04))))
  job.turnTime=_time
  -- The body can rotate with the camera. Include recent camera turn while moving.
  local span=math.sqrt(view.x*view.x+view.y*view.y)
  local motion=0
  if span>.18 then
    local x,y=view.x/span,view.y/span
    if job.previousX and job.previousX*x+job.previousY*y>.7 then
      local cross=x*job.previousY-y*job.previousX
      motion=math.max(-.55,math.min(.55,cross*.24/dt))
    end
    job.previousX,job.previousY=x,y
  else
    job.previousX=nil
  end
  local moving=not job.seat and p.GetSpeed and p:GetSpeed()>.15
  job.lead=(job.lead or 0)*math.exp(-dt*8)+ (moving and motion or 0)*(1-math.exp(-dt*8))
  if moving then job.walkUntil=_time+.24 end
  if job.walkUntil and _time<job.walkUntil then
    moving=true
    local lead=math.max(0,math.abs(job.lead)-.065)*1.12
    goal=math.max(-.94,math.min(.94,goal+(job.lead<0 and -lead or lead)))
  end
  if held>4.42 then goal=goal*math.max(0,(4.72-held)/.30) end
  goal=goal*(job.seat and WS_SEATED_YAW or WS_STANDING_YAW)
  job.goal=(job.goal or 0)+(goal-(job.goal or 0))*(1-math.exp(-dt*19))
  goal=job.goal
  local depth=job.depth or 0
  local want=moving and held<4.42 and WS_WALK_DEPTH or 0
  depth=depth+math.max(-dt*20,math.min(dt*20,want-depth))
  job.depth=depth
  if not job.grid and ((math.abs(goal)<.07 and depth<.5) or held>=4.65) then return false end
  -- Each row is a continuous left-right-left sweep. Let the engine advance it.
  local yaw=0
  local reset=false
  if job.strip then
    if depth>=4.5 then return walkFollow(job,target,goal,dt) end
    yaw=job.yaw
    job.strip,job.walkYaw,job.row=nil,nil,nil
    reset=true
  elseif job.grid then
    local offset=p:GetAnimationTime(0,layer)*job.frames-job.base-151-job.row*5
    yaw=job.reverse and 3-offset or offset-1
    if math.abs(yaw)>.96 then
      yaw=job.yaw
      reset=true
    end
  end
  job.yaw=yaw
  local u=job.grid or math.max(.44,math.min(.529,math.min(t,1.08-t)))
  u=u+math.max(-dt*.16,math.min(dt*.16,(target-u)*(1-math.exp(-dt*9))))
  if held>=WS_HOLD_SECONDS or (depth<.5 and math.abs(goal)<.024 and math.abs(yaw)<.026) then
    local back=held>=WS_HOLD_SECONDS or target<u
    local phase=back and 1.08-u or u
    if p:SetAnimationTime(0,layer,(job.base+phase*150)/job.frames)==false then error("center failed") end
    job.grid=nil
    job.row=nil
    job.down=back
    job.last=phase
    job.yaw=0
    if held>=WS_HOLD_SECONDS then job.released=true end
    if p:SetAnimationSpeed(0,layer,job.released and 1 or .002)==false then error("resume failed") end
    return true
  end
  if depth>=4.5 then
    job.grid=u
    return walkFollow(job,target,goal,dt)
  end
  local height=(u-.44)*119/.089
  local bank=math.floor(depth+.5)
  if not job.row or math.abs(height-job.row%120)>.7 or math.floor(job.row/120)~=bank then
    job.row=120*bank+math.max(0,math.min(119,math.floor(height+.5)))
    reset=true
  end
  local diff=goal-yaw
  if not job.grid or (job.reverse and diff>.018) or (not job.reverse and diff<-.018) then
    job.reverse=diff<0
    reset=true
  end
  if reset then
    local pos=151+5*job.row+(job.reverse and 3-yaw or 1+yaw)
    if p:SetAnimationTime(0,layer,(job.base+pos)/job.frames)==false then error("turn failed") end
    job.seeks=(job.seeks or 0)+1
  end
  local distance=job.reverse and -diff or diff
  local speed=math.max(.002,math.min(.115,distance*.32))
  if p:SetAnimationSpeed(0,layer,speed)==false then error("turn speed failed") end
  job.grid=u
  if job.n%48==0 then log(string.format("follow yaw=%.2f target=%.2f height=%.3f lead=%.2f seeks=%d depth=%.2f",yaw,goal,u,job.lead,job.seeks,depth)) end
  return true
end

