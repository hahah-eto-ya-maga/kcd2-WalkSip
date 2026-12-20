local function playConfirmed(p,reason)
  if p.actor and p.actor.IsDead and p.actor:IsDead() then return end
  if p.soul.IsInCombatMode and p.soul:IsInCombatMode() then return end
  log("beer confirmed; auto sip via "..reason)
  local previous=index
  index=1
  WalkSipTry()
  index=previous
end
