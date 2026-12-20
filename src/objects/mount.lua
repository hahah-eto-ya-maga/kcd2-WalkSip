local function mount(job)
  local p=job.actor
  assert(p.CreateBoneAttachment and p.DestroyAttachment and p.SetAttachmentObject and p.SetAttachmentPos,"missing attachment API")
  assert(System.SpawnEntity and System.RemoveEntity and ENTITY_FLAG_NO_SAVE,"missing temporary entity API")
  local angle=math.pi/2
  local c,s=math.cos(angle),math.sin(angle)
  local pos={x=0.066-c*0.09+s*0.0054,y=-0.013-s*0.09-c*0.0054,z=-0.101}
  local e=System.SpawnEntity({class="BasicEntity",name=prop,position=p:GetWorldPos(),flags=ENTITY_FLAG_NO_SAVE,
    properties={object_Model=model,Physics={bPhysicalize=false,bRigidBody=false,bPushableByPlayers=false}}})
  assert(e,"spawn failed")
  job.mug=e
  assert(e:SetSlotAngles(0,{x=0,y=0,z=angle})~=false,"slot rotation failed")
  if job.live and e.LoadObject then
    local ok,err=pcall(primeAle,job)
    if not ok then
      clearAle(job)
      log("ale preload failed "..tostring(err))
    end
  end
  assert(p:CreateBoneAttachment(0,"LeftHand",prop,false)~=false,"create failed")
  job.attached=true
  assert(p:SetAttachmentObject(0,prop,e.id,-1,0)~=false,"binding failed")
  assert(p:SetAttachmentPos(0,prop,pos)~=false,"position failed")
  log("entity cup "..label().." radians="..angle.." x="..pos.x.." y="..pos.y)
  if e.GetSlotAngles then
    local ok,z=pcall(function() return e:GetSlotAngles(0).z end)
    log("slot angle readback "..tostring(ok).." "..tostring(z))
  end
end
