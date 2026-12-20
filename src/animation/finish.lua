local function actor() return player or g_localActor end
local function running(p)
  local v = p:IsAnimationRunning(0, layer)
  return v and v ~= 0
end
local function finish(job,reason)
  if active ~= job then return end
  if job.fallTicks then detach(job) active=nil return end
  local p = job.actor
  if job.walk then active=nil log("walk end") return end
  if actor() ~= p then detach(job) active = nil return end
  detach(job)
  latest = job
  log(reason)
  if running(p) then
    if job.live then pcall(function() p:SetAnimationSpeed(0,layer,1) end) end
    local result = p:StopAnimation(0,layer)
    log("StopAnimation L7 returned " .. tostring(result))
  end
  active = nil
  log("Stop requested")
  Script.SetTimer(450,function()
    if actor() == p and not active and latest == job then
      pcall(sample,p,"after stop")
      if running(p) and p:GetAnimationTime(0,layer) >= 0.999 then
        active = {actor=p}
        log("Still held - F8")
      elseif not running(p) then
        log("Released")
      end
    end
  end)
end
