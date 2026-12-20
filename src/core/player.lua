local function visible()
  if not UIAction or not UIAction.IsVisible then return nil end
  local ok,v=pcall(UIAction.IsVisible,"ApseInventoryList",0)
  if not ok or v==nil then return nil end
  return v==true or v==1
end
local function readSkill(s,fn)
  if not s[fn] then return nil end
  local ok,v=pcall(s[fn],s,"drinking")
  if ok then return tonumber(v) end
end
local function intoxication(s)
  if not s.GetDerivedStat then return nil end
  local ok,v=pcall(s.GetDerivedStat,s,"dru")
  if ok then return tonumber(v) end
end
