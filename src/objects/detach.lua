local pending
local function detach(job)
  if not job then return end
  if job.file then log("sip end") job.file=false end
  unmask(job)
  if job.attached then
    local ok,res=pcall(function() return job.actor:DestroyAttachment(0,prop) end)
    if ok and res~=false then job.attached=false end
  end
  if job.mug then
    local ok,res=pcall(function() return System.RemoveEntity(job.mug.id) end)
    if ok and res~=false then job.mug=nil end
  end
  if job.mug or job.attached then pending=job log("cup cleanup failed")
  else pending=nil log("cup removed") end
end
