local modes={"Auto","Fixed","Seat","Follow","Stool"}
local index=1
local function label() return index.."/5 "..modes[index] end
function WalkSipNext()
  if active then log("F8 to stop first") return end
  index=index%5+1
  log(label())
end
