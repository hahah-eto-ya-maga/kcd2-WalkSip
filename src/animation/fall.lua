local state={}
local function unconscious(p)
  local a=p and p.actor
  if not a or not a.IsUnconscious then return false end
  local ok,v=pcall(a.IsUnconscious,a)
  return ok and (v==true or v==1)
end
local function fallWithCup(job)
  if active~=job then return end
  local p=job.actor
  if actor()~=p or not unconscious(p) or job.fallTicks>=50 then
    detach(job)
    active=nil
    log("fall cleanup")
    return
  end
  job.fallTicks=job.fallTicks+1
  Script.SetTimer(100,function() fallWithCup(job) end)
end
local function releaseArm(job)
  local p=job.actor
  job.fallTicks=0
  state={}
  log("blackout, release arm, cup="..tostring(job.attached))
  if running(p) then
    if p.SetAnimationBlendOut then pcall(p.SetAnimationBlendOut,p,0,layer,.12) end
    pcall(p.SetAnimationSpeed,p,0,layer,1)
    pcall(p.StopAnimation,p,0,layer)
  end
  unmask(job)
  fallWithCup(job)
end
