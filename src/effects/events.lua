local function sound(p,name)
  local ok,result=pcall(function()
    local id=AudioUtils.LookupTriggerID(name)
    if not id then return "unknown" end
    return p:ExecuteAudioTrigger(id,p:GetAllAuxAudioProxiesID())
  end)
  log(name.." "..tostring(ok).." "..tostring(result))
end
