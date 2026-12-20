
do
 UIAction.IsVisible=function() return menu end
 local d=.25
 player.soul.GetDerivedStat=function(self,id) assert(id=="dru") return d end
 local function check(mode,want)
  local old=starts
  level=30 xp=1 beer=3 d=.25
  WalkSipBeerEvents:OnGameplayStarted() poll(4)
  if mode=="trend" then d=.26 poll(1) d=.27 poll(1) end
  if mode=="early" then d=.4 poll(1) end
  beer=2
  if mode=="trend" then d=.28 end
  if mode=="fall" then d=.12 end
  if mode=="late" then poll(5) d=.4 end
  if mode=="now" then d=.4 end
  if mode=="menu" then menu=true d=.4 poll(8) assert(starts==old) menu=false end
  poll(18)
  assert(starts==old+want,mode)
  WalkSipStop() poll(5)
 end
 for _,m in ipairs({"now","early","late","menu"}) do check(m,1) end
 for _,m in ipairs({"flat","fall","trend"}) do check(m,0) end
 player.soul.GetDerivedStat=function() error("missing") end
 check("now",0)
 player.soul.GetDerivedStat=nil
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0) poll(1) d=d+(0) poll(1)
 beer=2
 for _,v in ipairs({0.000993967,0.00179636,0.00179535,0.00178868,0.00178647,0.00178355,0.00178313,0.00178266}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 1")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(-7.22408e-05) poll(1) d=d+(-9.86457e-05) poll(1)
 beer=2
 for _,v in ipairs({0.00163341,0.00169218,0.00169855,0.00169146,0.00168765,0.0016855,0.0016858,0.00168329}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 2")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(-0.000184) poll(1) d=d+(-3.3617e-05) poll(1)
 beer=2
 for _,v in ipairs({-9.70364e-05,0.00153953,0.00160909,0.00160074,0.00160313,0.00158745,0.00159544,0.00159323}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 3")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00110924) poll(1) d=d+(0.000287533) poll(1)
 beer=2
 for _,v in ipairs({0.00154603,0.00151861,0.001526,0.00152075,0.00151783,0.00151664,0.00151515,0.00151402}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 4")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.000591338) poll(1) d=d+(0.000584066) poll(1)
 beer=2
 for _,v in ipairs({0.00158042,0.00145161,0.00145072,0.00145072,0.00144923,0.00144929,0.0014472,0.00144666}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 5")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.000557065) poll(1) d=d+(0.000519395) poll(1)
 beer=2
 for _,v in ipairs({0.00140208,0.00136024,0.00136167,0.00135821,0.00135845,0.00135833,0.00135398,0.00134814}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 6")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00107449) poll(1) d=d+(0) poll(1)
 beer=2
 for _,v in ipairs({0.00123101,0.00126052,0.00126386,0.00126171,0.00126064,0.00126028,0.00126034,0.00125945}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 7")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.000822783) poll(1) d=d+(0.0002442) poll(1)
 beer=2
 for _,v in ipairs({0.00133765,0.00119066,0.00117999,0.00118649,0.00118464,0.00118482,0.00118619,0.00117958}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 8")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.000761926) poll(1) d=d+(0.000402689) poll(1)
 beer=2
 for _,v in ipairs({0.00112402,0.0010919,0.00108105,0.00108689,0.00108838,0.00108856,0.00108743,0.00108552}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 9")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.000885665) poll(1) d=d+(0) poll(1)
 beer=2
 for _,v in ipairs({0.00101745,0.00100672,0.00100684,0.00100815,0.00100756,0.00100708,0.00100642,0.00100559}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 10")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.000606418) poll(1) d=d+(0.000177324) poll(1)
 beer=2
 for _,v in ipairs({0.00100148,0.000920355,0.000919759,0.0009197,0.000919044,0.000918567,0.00091809,0.000918269}) do d=d+v poll(1) end
 assert(starts==old+1,"trace 11")
 WalkSipStop() poll(4)
end

do
 local d=0 local old=starts
 player.soul.GetDerivedStat=function() return d end
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 for _,phase in ipairs({.48,.799,.8,.91}) do
  beer=4 d=0 WalkSipBeerEvents:OnGameplayStarted() poll(3)
  old=starts
  WalkSipTry() t=phase timers[40]()
  beer=3 d=.01 poll(1)
  t=.92 timers[40]() poll(4)
  assert(starts==old+1 and cup)
  if phase>=.80 then beer=2 d=.04 poll(4) end
  t=.99 timers[40]() poll(5)
  local expected=old+(phase>=.80 and 2 or 1)
  assert(starts==expected,"threshold "..phase.." got "..(starts-old))
  if phase>=.80 then t=.99 timers[40]() poll(5) end
  assert(starts==expected and not cup)
 end
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0) poll(1) d=d+(0) poll(1)
 beer=2
 for _,v in ipairs({0.00145215,0.00179869,0.00179201,0.00178915,0.00178647,0.00178629,0.00178128,0.00178057,0.00178015,0.00177509}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"drop replay 1")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.0011071) poll(1) d=d+(-3.40939e-05) poll(1)
 beer=2
 for _,v in ipairs({-0.000200033,-0.00018388,-0.000183761,-0.000184059,-0.00018394,-0.000184,-0.00018394,-0.000184,-0.00018394,-0.000184}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+0,"drop replay 2")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(-0.000187814) poll(1) d=d+(0) poll(1)
 beer=2
 for _,v in ipairs({0.000352681,0.00170094,0.00170684,0.00169897,0.00169408,0.00169218,0.00169045,0.00168896,0.00168651,0.00168669}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"drop replay 3")
 WalkSipStop() poll(4)
end

do
 local d=0
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00124872) poll(1) d=d+(0) poll(1)
 beer=2
 for _,v in ipairs({0.00152409,0.00163811,0.00163728,0.000920117,-0.00018394,-0.000184,-0.00018394,-0.00018394,-0.000183702,-0.000182629}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+0,"drop replay 4")
 WalkSipStop() poll(4)
end

do
 local d=0 local old=starts local items={}
 player.soul.GetDerivedStat=function() return d end
 System.GetEntitiesInSphere=function() return items end
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(4)
 beer=2 d=.1 poll(1)
 items[1]={item={GetUIName=function() return "@ui_nm_beer" end},id=14}
 poll(12) assert(starts==old,"late bottle")
 beer=1 d=.2 poll(5) assert(starts==old+1,"previous bottle")
 WalkSipStop() System.GetEntitiesInSphere=nil
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0-(0)-(0)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0) poll(1) d=d+(0) poll(1)
 beer=2 
 for _,v in ipairs({0,0.00175536,0.00178957,0.00179178,0.00178719,0.00178438,0.00177169,0.00178164,0.00177991}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 1")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.0706643-(0.00172687)-(0.000314653)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00172687) poll(1) d=d+(0.000314653) poll(1)
 beer=2 ground[1]={id=42,item={GetUIName=function() return "ui_nm_beer" end}}
 for _,v in ipairs({0.00117141,0.00101906,-0.000183761,-0.00018394,-0.000184,-0.000184,-0.00018388,-0.000184,-0.000184}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+0,"latest 2")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.0694091-(-6.25253e-05)-(-7.22408e-05)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(-6.25253e-05) poll(1) d=d+(-7.22408e-05) poll(1)
 beer=2 
 for _,v in ipairs({0.00136435,0.0016951,0.00169104,0.00169194,0.00168896,0.00168788,0.00168681,0.00168747,0.00167996}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 3")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.13859-(0.000383377)-(0.000811219)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.000383377) poll(1) d=d+(0.000811219) poll(1)
 beer=2 ground[1]={id=42,item={GetUIName=function() return "ui_nm_beer" end}}
 for _,v in ipairs({0.00167894,0.00163066,-7.72476e-05,-0.00018388,-0.000184,-0.00018394,-0.000184,-0.00018388,-0.000184}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+0,"latest 4")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.139041-(-0.00018394)-(-3.35574e-05)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(-0.00018394) poll(1) d=d+(-3.35574e-05) poll(1)
 beer=2 
 for _,v in ipairs({0.000151873,0.00157356,0.00159836,0.00159758,0.00159246,0.00159389,0.00159234,0.00159079,0.00158924}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 5")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.20361-(0.00101352)-(0.000269592)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00101352) poll(1) d=d+(0.000269592) poll(1)
 beer=2 
 for _,v in ipairs({0.00151724,0.00150615,0.00150764,0.00150841,0.00149971,0.00149965,0.00149792,0.00149322,0.00149059}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 6")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.266139-(0.00145805)-(0.000265956)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00145805) poll(1) d=d+(0.000265956) poll(1)
 beer=2 
 for _,v in ipairs({0.000825584,0.00133169,0.00140899,0.00141346,0.00140876,0.00141364,0.00139987,0.0013932,0.00140506}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 7")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.330902-(0.00136787)-(0.000105739)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00136787) poll(1) d=d+(0.000105739) poll(1)
 beer=2 
 for _,v in ipairs({0.00122905,0.00132531,0.00132257,0.00131792,0.00131464,0.00131303,0.00131273,0.00131178,0.00131154}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 8")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.345061-(0.000851333)-(0.000240207)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.000851333) poll(1) d=d+(0.000240207) poll(1)
 beer=2 
 for _,v in ipairs({0.00138193,0.00124902,0.00125319,0.00125241,0.00125062,0.00124788,0.00124902,0.00124609,0.00124615}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 9")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.397281-(0.00121963)-(0.000159323)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00121963) poll(1) d=d+(0.000159323) poll(1)
 beer=2 
 for _,v in ipairs({0.000838459,0.00114763,0.00116062,0.00116038,0.00115836,0.0011574,0.00115693,0.00115561,0.000271738}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 10")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.406488-(0.00115561)-(0.000271738)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00115561) poll(1) d=d+(0.000271738) poll(1)
 beer=2 
 for _,v in ipairs({0.000786304,0.0010469,0.00108612,0.00108582,0.00108492,0.00108397,0.00108337,0.00108284,0.00108278}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 11")
 WalkSipStop() poll(4)
end

do
 local ground={} System.GetEntitiesInSphere=function() return ground end
 local d=0.42555-(0.00099051)-(0)
 player.soul.GetDerivedStat=function() return d end
 local old=starts
 beer=3 WalkSipBeerEvents:OnGameplayStarted() poll(3)
 d=d+(0.00099051) poll(1) d=d+(0) poll(1)
 beer=2 
 for _,v in ipairs({0.000899374,0.00100446,0.00100106,0.00100112,0.00100118,0.00099957,0.000999272,0.00100034,0.00100011}) do d=d+v poll(1) end
 poll(5)
 assert(starts==old+1,"latest 12")
 WalkSipStop() poll(4)
end

do
 System.GetEntitiesInSphere=nil
 local origActor=player.actor
 local down=false
 player.actor={IsUnconscious=function() return down end}
 for n=1,3 do
  WalkSipTry() assert(cup and busy)
  down=true timers[40]() assert(not busy and cup and spawned)
  poll(3) WalkSipTry() assert(not busy and cup)
  if n==1 then down=false timers[100]()
  elseif n==2 then WalkSipBeerEvents:OnGameplayEnded() timers[100]()
  else for i=1,51 do timers[100]() end end
  assert(not cup and not spawned)
  down=false
 end
 player.actor=origActor
end
