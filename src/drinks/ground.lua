local function nearbyBeer(p)
  local found={}
  local list=System.GetEntitiesInSphere(p:GetWorldPos(),3.0)
  for _,e in pairs(list or {}) do
    local item=e.item
    if item and item.GetUIName and e.id then
      local ok,name=pcall(item.GetUIName,item)
      if ok and type(name)=="string" and name:lower():gsub("^@","")=="ui_nm_beer" then
        found[tostring(e.id)]=true
      end
    end
  end
  return found
end
local function sampleGround(p,b,delta)
  if b.scanError or not System.GetEntitiesInSphere then return end
  if delta<=0 and not b.waiting and b.ground and b.age%3~=0 then return end
  local ok,current=pcall(nearbyBeer,p)
  if not ok then
    if not b.scanError then log("ground scan unavailable "..tostring(current)) b.scanError=true end
    b.ground=nil
    return
  end
  if b.ground then
    for id in pairs(current) do
      if not b.ground[id] then
        b.dropAt=b.age
        log("new ground beer age="..b.age)
      end
    end
  end
  b.ground=current
end

