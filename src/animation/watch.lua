local function watch(job)
  if job ~= active then return end
  local p = job.actor
  if actor() ~= p then detach(job) active = nil return end
  if unconscious(p) then releaseArm(job) return end
  watchSipPause(job)
  job.n = job.n + 1
  if not job.grid then job.baseTicks=(job.baseTicks or 0)+1 end
  if not running(p) then
    if job.last or job.n >= 5 then
      detach(job)
      active = nil
      log("L7 inactive") if not job.last then log("No clip") end
      return
    end
  else
    local t = p:GetAnimationTime(0,layer)
    if job.bridge then
      if _time<job.bridge.untilTime then
        showAle(job,job.bridge.t)
        Script.SetTimer(10,function()
          local ok,err=pcall(watch,job)
          if not ok then log(err) pcall(finish,job,"blend error") end
        end)
        return
      end
      t=land(job)
    elseif job.live then t=job.grid or (t*job.frames-job.base)/150 end
    if job.last and not job.grid and t + 0.02 < job.last then
      detach(job)
      active = nil
      log("L7 changed; leaving new animation alone")
      return
    end
    if not followPose(job,t) then finish(job,"pose transfer failed") return end
    if not job.bridge then
    job.last=t
    if job.desk and t>=WS_TABLE_PICKUP and not job.picked and t<.80 then
      job.picked=true
      mount(job)
    end
    if job.desk and t>=.70 and not job.putting then
      job.putting=true
      p:SetAnimationSpeed(0,layer,.52)
    end
    if job.desk and t>=WS_TABLE_RELEASE and job.attached then
      detach(job)
      p:SetAnimationSpeed(0,layer,.82)
      sample(p,"table release")
    end
    if job.desk and t>=WS_TABLE_RETURN and not job.rested then
      job.rested=true
      sample(p,"table rest")
    end
    if job.live then
      local ok,err=pcall(drive,job,t)
      if not ok then log(err) finish(job,"drive failed") return end
    end
    end
    showAle(job,t)
    if job.custom and not job.live then
      if not job.sip and t>=0.48 then job.sip=true sound(p,"f_ge_drinking_sip") end
      if not job.swallow and (not job.live or job.released) and t>=0.61 then job.swallow=true sound(p,"f_ge_drinking_swallow") end
    end
    if job.n%(job.grid and 48 or job.stride)==0 then
      sample(p,"playing")
      if job.mug then
        pcall(function()
          local v=job.mug:GetWorldPos()
          local q=p:GetWorldPos()
          log(string.format("cup_origin=%.4f,%.4f,%.4f",v.x-q.x,v.y-q.y,v.z-q.z))
        end)
      end
    end
    if t >= job.limit then finish(job,"end " .. tostring(t)) return end
  end
  if (job.baseTicks or 0) >= job.timeout or job.n>=6000 then finish(job,"timeout") return end
  Script.SetTimer(job.grid and 1 or job.ms,function()
    local ok,err = pcall(watch,job)
    if not ok then log(err) pcall(finish,job,"watch error") end
  end)
end
