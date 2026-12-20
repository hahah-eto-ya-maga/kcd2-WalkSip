local function probe()
  local p = actor()
  if not p or active or unconscious(p) then return end
  if p.soul and p.soul.IsInCombatDanger and p.soul:IsInCombatDanger() then return end
  if pending then detach(pending) end
  if pending then log("Cup cleanup failed") return end
  local ok,sit=pcall(seated,p)
  local seat=index==3 or ((index==1 or index==4) and ok and sit)
  local live=(index==4 or index==1) and type(_time)=="number" and p.SetAnimationSpeed~=nil and p.SetAnimationTime~=nil
  local clip=live and "ws_track" or choose(seat,index==4)
  if seat and (index==1 or index==4) then clip=live and "ws_trackseat" or "ws_stool"
  elseif index==1 and not live then clip="ws_mid" end
  if live and seat then
    local valid,desk=pcall(atTable,p)
    local known,low=pcall(crouched,p)
    if known and low then clip="ws_zlow"
    elseif valid and desk then clip="ws_table" end
  end
  if index==2 then clip="ws_leftsip" end
  if index==3 then clip="ws_seat" end
  if index==5 then clip="ws_stool" end
  log("selected " .. label() .. " clip=" .. clip)
  if p.GetAnimationLength and index==1 then
    for _,name in ipairs({"camp_wine_drink_stand_drink",clip}) do
      local ok,len=pcall(function() return p:GetAnimationLength(0,name) end)
      log("length "..name.." "..tostring(ok).." "..tostring(len))
    end
  end
  sample(p,"before")
  if running(p) then log("Layer busy") return end
  local job={actor=p,clip=clip,seat=seat,tip=clip=="ws_trackseat" or clip=="ws_zlow",base=0,frames=25612,n=0,desk=clip=="ws_table",limit=0.98,custom=true,live=live,ms=live and 40 or 100,stride=live and 12 or 5,useFile=live and useFile,timeout=live and 320 or 110}
  local ok,result=pcall(function() return p:StartAnimation(0,clip,layer,0.52,job.custom and 1 or 0.88,false) end)
  log("start "..tostring(ok).." "..tostring(result))
  if not ok or result == false then unmask(job) log(label() .. " rejected") return end
  active, latest = job, job
  watchSipPause(job)
  if index==1 then log(label().." "..clip) end
  local mounted,msg=true,nil
  if not job.desk then mounted,msg=pcall(mount,job) end
  if not mounted then
    log("mount failed "..tostring(msg))
    detach(job)
  end
  if p.SetAnimationBlendOut then
    local ok,v=pcall(function() return p:SetAnimationBlendOut(0,layer,0.55) end)
    log("blendOut request "..tostring(ok).." "..tostring(v))
  end
  Script.SetTimer(job.grid and 1 or job.ms,function()
    local ok,err = pcall(watch,job)
    if not ok then log(err) pcall(finish,job,"watch error") end
  end)
  if not mounted then log("Cup error") end
end
function WalkSipTry()
  local ok,err = pcall(probe)
  if not ok then if active then detach(active) pcall(finish,active,"error") end log(err) log("Error - see kcd.log") end
end
