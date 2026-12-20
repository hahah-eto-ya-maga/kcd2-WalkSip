local allowed={"LeftShoulder","LeftArm","LeftArmRoll","LeftArmRoll1","LeftForeArm","LeftForeArmRoll","LeftForeArmRoll1","LeftForeArmRoll2","LeftElbow","LeftHand","LeftInHandRing","LeftInHandPinky"}
for _,digit in ipairs({"Index","Middle","Ring","Pinky","Thumb"}) do
  for i=1,4 do allowed[#allowed+1]="LeftHand"..digit..i end
end
local function unmask(job)
  if not job.masked then return end
  local ok,res=pcall(function() return job.actor:EnableBoneAnimationAll(0,layer,true) end)
  if ok and res~=false then job.masked=false else log("mask restore failed") end
end
local function mask(job)
  local p=job.actor
  if not (p.EnableBoneAnimationAll and p.EnableBoneAnimation) then return false end
  job.masked=true
  if p:EnableBoneAnimationAll(0,layer,false)==false then return false end
  for _,joint in ipairs(allowed) do
    if p:EnableBoneAnimation(0,layer,joint,true)==false then return false end
  end
  log("requested L7 arm mask")
  return true
end
