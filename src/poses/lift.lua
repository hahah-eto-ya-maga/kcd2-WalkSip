local function drive(job,t)
  if t<.34 or job.released then return end
  local p=job.actor
  if not job.begin then job.begin=_time-5*t end
  local elapsed=_time-job.begin
  if not job.contact and t>=.435 and elapsed>=WS_CONTACT_SECONDS then
    job.contact=elapsed
    if job.useFile then
      playSip(job)
    else
      sound(p,"f_ge_drinking_sip")
    end
  end
  local held=elapsed-(job.contact or elapsed)
  local release=held>=WS_HOLD_SECONDS
  local viewDir=System.GetViewCameraDir()
  local z=viewDir.z
  local target=WS_CENTER+WS_LIFT*math.max(-1,math.min(1,z/WS_LOOK_RANGE))
  if job.tip then
    -- Reserve the last part of the continuous lift for the sip.
    local progress=math.min(1,held/WS_TIP_SECONDS)
    target=.44+(target-.44)*.065/.088+WS_TIP_LIFT*progress*progress*(3-2*progress)
  end
  if job.desk and z>0 then target=WS_CENTER+WS_TABLE_LIFT*math.min(1,z/WS_TABLE_RANGE) end
  if not job.useFile and held>=4.32 and not job.swallow then
    job.swallow=true
    sound(p,"f_ge_drinking_swallow")
  end
  if job.contact and steer(job,t,target,held,viewDir) then return end
  local speed=1
  if t>=.54 then job.down=true end
  if job.down and not release and t>=.54 and t<=.70 and target>1.08-t+.004 then
    local mirror=1.08-t
    if p:SetAnimationTime(0,layer,(job.base+mirror*150)/job.frames)==false then error("lift failed") end
    job.last=mirror
    job.down=false
    t=mirror
    log("rising again")
  end
  local margin=.004
  if not job.down and (release or (t>target+margin and elapsed>2.25)) then
    -- Switch direction between identical poses without restarting the clip.
    job.down=true
    local mirror=1.08-t
    if p:SetAnimationTime(0,layer,(job.base+mirror*150)/job.frames)==false then error("return failed") end
    log(string.format("return %.3f to %.3f",t,mirror))
    t=mirror
  end
  if release or t>=.70 then
    job.released=true
  else
    local distance=job.down and (1.08-target-t) or (target-t)
    speed=math.max(.002,math.min(job.contact and .77 or 1.35,distance*36))
  end
  if p:SetAnimationSpeed(0,layer,speed)==false then error("speed failed") end
  if job.n%6==0 then log(string.format("drive t=%.3f goal=%.3f speed=%.3f",t,target,speed)) end

end

