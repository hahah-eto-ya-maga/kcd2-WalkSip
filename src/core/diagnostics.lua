local function log(s) System.LogAlways("[WalkSip] " .. tostring(s)) end
local function view(p)
  local pos = p:GetWorldPos()
  local function vec(v,base)
    if not v or not v.x then return "?" end
    if base then
      return string.format("%.4f,%.4f,%.4f",v.x-base.x,v.y-base.y,v.z-base.z)
    end
    return string.format("%.4f,%.4f,%.4f",v.x,v.y,v.z)
  end
  local cam = vec(System.GetViewCameraPos(),pos)
  local dir = vec(System.GetViewCameraDir())
  local function bone(name)
    if not p.GetBonePos then return "?" end
    local ok,v = pcall(function() return vec(p:GetBonePos(name),pos) end)
    return ok and v or "?"
  end
  return "cam=" .. cam .. " dir=" .. dir .. " head=" .. bone("Head") .. " neck=" .. bone("Neck1") .. " cameraBone=" .. bone("camera") .. " hand=" .. bone("RightHand") .. " left=" .. bone("LeftHand") .. " hip=" .. bone("Hips") .. " lf=" .. bone("LeftFoot") .. " rf=" .. bone("RightFoot") .. " lt=" .. bone("LeftToeBase") .. " rt=" .. bone("RightToeBase") .. " elbow=" .. bone("LeftForeArm")
end
local function sample(p, label)
  local out = {label}
  for _, layer in ipairs({0,6,7}) do
    local ok, running = pcall(function() return p:IsAnimationRunning(0, layer) end)
    local state = ok and tostring(running) or "?"
    if ok and running and running ~= 0 then
      local got, t = pcall(function() return p:GetAnimationTime(0, layer) end)
      if got then state = state .. "/" .. tostring(t) end
    end
    out[#out+1] = "L" .. layer .. "=" .. state
  end
  local ok, v = pcall(function() return p:GetSpeed() end)
  if ok then out[#out+1] = "speed=" .. tostring(v) end
  local got, data = pcall(view,p)
  out[#out+1] = got and data or "camera unavailable"
  log(table.concat(out, " "))
end

