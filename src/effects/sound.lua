local useFile=true
-- wh_snd_playfile plays a line on the player. A bark may start on resume.
-- Watch only the raise. Never retry a suppressed sound later in the sip.
local function watchSipPause(job)
  if not job.useFile or job.contact or job.skipSip or gain==0 then return end
  local now
  if System.GetCurrAsyncTime then
    local ok,v=pcall(System.GetCurrAsyncTime)
    if ok and type(v)=="number" then now=v end
  end
  local wall=os and os.time and os.time()
  if (now and job.lastAsync and now-job.lastAsync>.20)
    or (wall and job.lastWall and wall-job.lastWall>=2) then
    job.skipSip=true
    log("sip skipped after pause")
  end
  job.lastAsync,job.lastWall=now,wall
end
local function playSip(job)
  if job.skipSip then return end
  local human=job.actor.human
  if human and human.IsInDialog then
    local ok,v=pcall(human.IsInDialog)
    if ok and (v==true or v==1) then log("sip skipped in dialog") return end
  end
  local level=math.floor(gain/5+.5)*5
  if level==0 then return end
  local path="Localization/dialog/walksip/sip_"..level
  local ok,res=pcall(System.ExecuteCommand,"wh_snd_playfile "..path)
  if ok and res~=false then
    job.file=true
    log("sip request "..level.." "..path)
  else
    log("sip command failed "..tostring(res))
    job.useFile=false
    sound(job.actor,"f_ge_drinking_sip")
  end
end
function WalkSipAudio()
  useFile=not useFile
  log(useFile and "OGG next" or "Game audio next")
end
