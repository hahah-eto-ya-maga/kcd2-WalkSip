local function seated(p)
  local moving=p:GetSpeed()>0.15
  local h=p:GetBonePos("Hips").z
  local a=h-p:GetBonePos("LeftFoot").z
  local b=h-p:GetBonePos("RightFoot").z
  if moving and math.max(a,b)>.50 then return false end
  return a>0.28 and b>0.28 and a<0.58 and b<0.58
end
local function crouched(p)
  local hip=p:GetBonePos("Hips")
  local l,r=p:GetBonePos("LeftFoot"),p:GetBonePos("RightFoot")
  local dx,dy=l.x-r.x,l.y-r.y
  local rise=p:GetBonePos("Head").z-hip.z
  return rise<.55 and dx*dx+dy*dy>.39*.39 and math.abs(l.z-r.z)>.035
end
local function atTable(p)
  local h=p:GetBonePos("Hips").z
  local l=p:GetBonePos("LeftHand").z-h
  local r=p:GetBonePos("RightHand").z-h
  local e=p:GetBonePos("LeftForeArm").z-h
  return l>.17 and r>.17 and math.abs(l-r)<.115 and e>.145 and e<.42
end
local function choose(seat,highMode,current)
  local base=seat and "ws_seat" or "ws_leftsip"
  local prefix=seat and "ws_seat" or "ws_pose"
  local ok,z=pcall(function() return System.GetViewCameraDir().z end)
  if not ok or type(z)~="number" then return current or base end
  local hi=highMode and 0.02 or 0.15
  local lo=seat and -0.32 or -0.24
  if current==prefix.."high" then hi=hi-0.09 end
  if current==prefix.."low" then lo=lo+0.08 end
  if z>hi then return prefix.."high" end
  if z<lo then return prefix.."low" end
  return base
end
