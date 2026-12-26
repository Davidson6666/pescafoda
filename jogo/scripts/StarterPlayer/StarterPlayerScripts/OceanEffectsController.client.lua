-- OceanEffectsController: vida do mar perto do jogador (espuma, cardumes, sombras, gaivotas, bioluminescência),
-- balanço das palmeiras, boias e peças móveis dos barcos. Tudo local e limitado por WorldConfig.Limites.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local CS=game:GetService("CollectionService") local L=game:GetService("Lighting") local Players=game:GetService("Players")
local W=require(RS.Shared.Config.WorldConfig) local FA=require(RS.Shared.Modules.FishAnimator) local PM=require(RS.Shared.Modules:WaitForChild("PeixeModelo"))
local Lim=W.Limites local pl=Players.LocalPlayer
local FX=workspace:FindFirstChild("RuntimeEffects") or Instance.new("Folder") FX.Name="RuntimeEffects" FX.Parent=workspace
local fish=RS:WaitForChild("Assets"):WaitForChild("Fish")
local function V(x,y,z) return Vector3.new(x,y,z) end
local function pos() local c=workspace.CurrentCamera return c.CFrame.Position end
local function foco() local ch=pl.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") return r and r.Position or pos() end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local function fundo(x,z) local r=workspace:Raycast(V(x,6,z),V(0,-90,0),rp) return r and r.Position.Y or -60 end
local function noite() local h=L.ClockTime return h>=18.3 or h<5.9 end

-- ===== brilho do sol e plâncton: dois emissores que seguem o jogador =====
local plano=Instance.new("Part") plano.Name="Superficie" plano.Anchored=true plano.CanCollide=false plano.CanQuery=false plano.CanTouch=false plano.Transparency=1 plano.Size=V(260,0.2,260) plano.Parent=FX
local gl=Instance.new("ParticleEmitter") gl.Texture=W.Img.Cintilar gl.Rate=60 gl.Lifetime=NumberRange.new(0.5,1.1) gl.Speed=NumberRange.new(0) gl.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.5,1.2),NumberSequenceKeypoint.new(1,0)}) gl.LightEmission=1 gl.LightInfluence=0 gl.Transparency=NumberSequence.new(0.25) gl.Parent=plano
local bio=Instance.new("ParticleEmitter") bio.Texture=W.Img.Brilho bio.Rate=0 bio.Lifetime=NumberRange.new(2,4) bio.Speed=NumberRange.new(0.2,0.6) bio.SpreadAngle=Vector2.new(180,180) bio.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.4,1.6),NumberSequenceKeypoint.new(1,0)}) bio.LightEmission=1 bio.LightInfluence=0 bio.Color=ColorSequence.new(Color3.fromRGB(70,240,255),Color3.fromRGB(120,110,255)) bio.Transparency=NumberSequence.new(0.3) bio.Parent=plano
local nev=Instance.new("ParticleEmitter") nev.Texture=W.Img.Nevoa nev.Rate=0 nev.Lifetime=NumberRange.new(9,13) nev.Speed=NumberRange.new(1,2.5) nev.Size=NumberSequence.new(34,52) nev.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.4,0.82),NumberSequenceKeypoint.new(1,1)}) nev.RotSpeed=NumberRange.new(-6,6) nev.Rotation=NumberRange.new(0,360) nev.LightInfluence=1 nev.Parent=plano

-- ===== cardumes =====
local shoals={}
local function novoCardume(p)
	local mar=pl:GetAttribute("Mar") or "MarDaVila" local lst=W.Cardumes[mar] or W.Cardumes.MarDaVila
	for _=1,8 do
		local a,d=math.random()*6.283,60+math.random()*90 local x,z=p.X+math.cos(a)*d,p.Z+math.sin(a)*d local f=fundo(x,z)
		if f<-4 then
			local nome=lst[math.random(#lst)] local src=fish:FindFirstChild(nome,true) if not src then return end
			local s={c=V(x,math.max(f+2,-3.4),z),ang=math.random()*6.28,r=9+math.random()*8,dir=math.random()<0.5 and 1 or -1,f={}}
			local n=nome=="Raia_dourada" and 1 or Lim.PeixesPorCardume
			for i=1,n do local m=src:Clone() m:ScaleTo(0.75+math.random()*0.35) PM.Vida(m) m.Parent=FX s.f[i]={m=m,a=FA.new(m),o=V((math.random()-.5)*7,(math.random()-.5)*1.6,(math.random()-.5)*7),fase=math.random()*6} end
			shoals[#shoals+1]=s return
		end
	end
end
-- ===== sombras grandes e ondulações =====
local sombras={}
local anel=Instance.new("Part") anel.Anchored=true anel.CanCollide=false anel.CanQuery=false anel.CanTouch=false anel.Transparency=1 anel.Size=V(1,0.2,1) anel.Name="Ondulacao" anel.Parent=FX
local an=Instance.new("ParticleEmitter") an.Texture=W.Img.Anel an.Rate=0 an.Speed=NumberRange.new(0.01) an.EmissionDirection=Enum.NormalId.Top an.Orientation=Enum.ParticleOrientation.VelocityPerpendicular an.Lifetime=NumberRange.new(1.8,2.4) an.Size=NumberSequence.new(1,11) an.Transparency=NumberSequence.new(0.35,1) an.LightInfluence=1 an.Parent=anel
-- ===== gaivotas =====
local gaiv={} local gsrc=RS.Assets:FindFirstChild("Gaivota")
local ninhos={V(345,24,0),V(1600,26,20),V(-140,26,250),V(330,22,330),V(2330,30,-300),V(168,120,-186)}
-- ===== palmeiras próximas =====
local palmas,todas={}, {}
local function addP(m) task.defer(function() local f=m:FindFirstChild("Folhas") or m:WaitForChild("Folhas",10) if f then todas[m]={f=f,cf=f.CFrame,k=(f.Position.X+f.Position.Z)*0.05} end end) end
for _,m in CS:GetTagged("Palmeira") do addP(m) end CS:GetInstanceAddedSignal("Palmeira"):Connect(addP) CS:GetInstanceRemovedSignal("Palmeira"):Connect(function(m) todas[m]=nil end)
-- ===== boias =====
local boias={}
local function addB(m) boias[m]={cf=m:GetPivot(),k=math.random()*6} end
for _,m in CS:GetTagged("BoiaFlutuante") do addB(m) end CS:GetInstanceAddedSignal("BoiaFlutuante"):Connect(addB) CS:GetInstanceRemovedSignal("BoiaFlutuante"):Connect(function(m) boias[m]=nil end)
-- ===== barcos: hélice, leme, bandeira, motor, espuma =====
local barcos={}
local function addBoat(m)
	local root=m:WaitForChild("Boat_Root",10) if not root then return end
	local b={m=m,root=root,seat=m:WaitForChild("DriverSeat",5),j={},g=0}
	for _,n in {"Propeller","Propeller_2","Rudder","Flag_or_Sail","Motor","Sonar"} do local p=m:FindFirstChild(n) b.j[n]=p and p:FindFirstChildWhichIsA("Motor6D") end
	local wl,wr=root:FindFirstChild("WakeLeft"),root:FindFirstChild("WakeRight")
	if wl and wr then
		local function esp(at) local e=Instance.new("ParticleEmitter") e.Texture=W.Img.Nevoa e.Rate=0 e.Lifetime=NumberRange.new(1.2,2.2) e.Speed=NumberRange.new(1,3) e.SpreadAngle=Vector2.new(40,40) e.Size=NumberSequence.new(1.4,5.5) e.Transparency=NumberSequence.new(0.25,1) e.LightInfluence=1 e.Rotation=NumberRange.new(0,360) e.Parent=at return e end
		b.e={esp(wl),esp(wr),esp(root:FindFirstChild("Bow"))}
		local tr=Instance.new("Trail") tr.Attachment0=wl tr.Attachment1=wr tr.Lifetime=2.6 tr.Texture=W.Img.Espuma tr.TextureMode=Enum.TextureMode.Wrap tr.TextureLength=16 tr.Transparency=NumberSequence.new(0.35,1) tr.LightInfluence=1 tr.WidthScale=NumberSequence.new(1,3) tr.Enabled=false tr.Parent=root b.t=tr
	end
	barcos[m]=b
end
for _,m in CS:GetTagged("Barco") do task.spawn(addBoat,m) end CS:GetInstanceAddedSignal("Barco"):Connect(addBoat) CS:GetInstanceRemovedSignal("Barco"):Connect(function(m) barcos[m]=nil end)

local t,lento,hz,ult=0,9,0,0
Run.RenderStepped:Connect(function(dt)
	t+=dt lento+=dt hz+=dt local p=foco() local cl=W.Clima[workspace:GetAttribute("Clima") or "Limpo"] or W.Clima.Limpo local vento=cl.vento local nt=noite()
	-- tarefas lentas (1 Hz): escolher o que fica ativo
	if lento>=1 then lento=0
		plano.CFrame=CFrame.new(p.X,0.8,p.Z) gl.Rate=nt and 8 or 46*(1-cl.escuro) local tz=pl:GetAttribute("TipoZona")
		bio.Rate=(tz=="Secreta" or tz=="Lendario") and 40 or (nt and 26 or 0) nev.Rate=(workspace:GetAttribute("Clima")=="Neblina" and 5) or (nt and 1.2 or 0)
		table.clear(palmas) for _,q in todas do local d=(q.cf.Position-p).Magnitude if d<Lim.DistanciaPalmeira then palmas[#palmas+1]={d,q} elseif q.mov then q.f.CFrame=q.cf q.mov=nil end end
		table.sort(palmas,function(a,b) return a[1]<b[1] end) for i=#palmas,Lim.Palmeiras+1,-1 do palmas[i]=nil end
		for i=#shoals,1,-1 do local s=shoals[i] if (s.c-p).Magnitude>210 then for _,f in s.f do f.a:Destroy() f.m:Destroy() end table.remove(shoals,i) end end
		if #shoals<Lim.Cardumes then novoCardume(p) end
		if #sombras<Lim.Sombras and fundo(p.X,p.Z)<-14 and math.random()<0.12 then
			local a=math.random()*6.28 local fan=nt and math.random()<0.45 local src=fish:FindFirstChild(fan and "Tubarao_Fantasma" or math.random()<0.5 and "Tubarao_de_coral" or "Raia_dourada",true)
			if src then local m=src:Clone() m:ScaleTo(fan and 1.1 or math.random()*1.2+2) local pe=nil if fan then PM.Vida(m) pe={} for _,d in m:GetDescendants() do if d:IsA("MeshPart") then pe[d]=d.Transparency d.Transparency=1 end end else for _,d in m:GetDescendants() do if d:IsA("MeshPart") then d.TextureID="" d.Color=Color3.fromRGB(10,40,72) if d.Name=="Brilho" then d.Transparency=1 end end end end m.Parent=FX sombras[#sombras+1]={pe=pe,m=m,a=FA.new(m),p=V(p.X+math.cos(a)*130,-5,p.Z+math.sin(a)*130),d=a+math.pi+(math.random()-.5)*0.8,t=0} end
		end
		for i=#sombras,1,-1 do local s=sombras[i] if s.t>34 then s.a:Destroy() s.m:Destroy() table.remove(sombras,i) end end
		for i=#gaiv,1,-1 do if (gaiv[i].c-p).Magnitude>330 then gaiv[i].m:Destroy() table.remove(gaiv,i) end end
		if gsrc and #gaiv<Lim.Gaivotas and not nt and cl.vento<2 then for _,n in ninhos do if (n-p).Magnitude<240 then local m=gsrc:Clone() m.Parent=FX gaiv[#gaiv+1]={m=m,c=n+V((math.random()-.5)*40,math.random()*14,(math.random()-.5)*40),r=16+math.random()*26,a=math.random()*6.28,v=(0.25+math.random()*0.2)*(math.random()<.5 and 1 or -1),e=m:FindFirstChild("AsaE"),d=m:FindFirstChild("AsaD"),co=m.PrimaryPart} break end end end
		if math.random()<0.5 then local a,d=math.random()*6.28,20+math.random()*60 local x,z=p.X+math.cos(a)*d,p.Z+math.sin(a)*d if fundo(x,z)<-2 then anel.CFrame=CFrame.new(x,0.75,z) an:Emit(2) end end
	end
	-- 30 Hz: palmeiras e boias
	if hz>=1/30 then hz=0
		local ps,cs={}, {} for i,q in palmas do local u=q[2] local s=vento*(0.6+0.4*math.sin(t*0.37+u.k)) ps[i]=u.f cs[i]=u.cf*CFrame.Angles(math.sin(t*1.5+u.k)*0.035*s+0.02*s,math.sin(t*2.3+u.k*2)*0.03*s,math.cos(t*1.8+u.k)*0.035*s) u.mov=true end
		if #ps>0 then workspace:BulkMoveTo(ps,cs,Enum.BulkMoveMode.FireCFrameChanged) end
		for m,b in boias do if (b.cf.Position-p).Magnitude<420 then m:PivotTo(b.cf*CFrame.new(0,math.sin(t*1.2+b.k)*(0.25+cl.onda),0)*CFrame.Angles(math.sin(t+b.k)*(0.07+cl.onda*0.12),0,math.cos(t*0.8+b.k)*(0.07+cl.onda*0.12))) end end
	end
	for _,s in shoals do s.ang+=dt*0.32*s.dir local cx,cz=math.cos(s.ang)*s.r,math.sin(s.ang)*s.r local perto=(s.c-p).Magnitude<90
		for _,f in s.f do local q=s.c+V(cx,math.sin(t*0.8+f.fase)*0.4,cz)+f.o local tg=V(-math.sin(s.ang)*s.dir,math.cos(t*0.8+f.fase)*0.05,math.cos(s.ang)*s.dir) f.m:PivotTo(CFrame.lookAt(q,q+tg)) if perto then f.a:Step(dt) end end end
	for _,s in sombras do s.t+=dt s.d+=math.sin(s.t*0.4)*dt*0.12 local d=V(math.cos(s.d),0,math.sin(s.d)) s.p+=d*dt*9 s.m:PivotTo(CFrame.lookAt(s.p,s.p+d)) s.a:Step(dt)
		-- o tubarão-fantasma surge devagar, chega perto em silêncio e se desfaz
		if s.pe then local v=math.clamp(math.min((s.t-4)/5,(27-s.t)/5),0,1) for q,b in s.pe do q.Transparency=1-(1-b)*v end end end
	for _,g in gaiv do g.a+=dt*g.v local q=g.c+V(math.cos(g.a)*g.r,math.sin(t*0.6+g.r)*2.5,math.sin(g.a)*g.r) local s=g.v>0 and 1 or -1 local cf=CFrame.lookAt(q,q+V(-math.sin(g.a)*s,0,math.cos(g.a)*s))*CFrame.Angles(0,0,-0.3*s) g.co.CFrame=cf
		local bat=math.sin(t*7+g.r)*(math.sin(t*0.5+g.r)>0 and 0.5 or 0.08) if g.e then g.e.CFrame=cf*CFrame.Angles(0,0,-bat)*g.e:GetAttribute("Off") g.d.CFrame=cf*CFrame.Angles(0,0,bat)*g.d:GetAttribute("Off") end end
	for _,b in barcos do if (b.root.Position-p).Magnitude<Lim.DistanciaBarco then
		local v=b.root.AssemblyLinearVelocity local sp=V(v.X,0,v.Z).Magnitude local on=b.seat and b.seat.Occupant~=nil b.g+=dt*(on and 5 or 0)+dt*sp*1.1
		local j=b.j if j.Propeller then j.Propeller.Transform=CFrame.Angles(0,0,b.g) end if j.Propeller_2 then j.Propeller_2.Transform=CFrame.Angles(0,0,-b.g) end
		local st=b.seat and b.seat.SteerFloat or 0 b.st=(b.st or 0)+(st-(b.st or 0))*math.min(1,dt*6)
		if j.Rudder then j.Rudder.Transform=CFrame.Angles(0,b.st*0.6,0) end if j.Motor then j.Motor.Transform=CFrame.Angles(0,b.st*0.45,on and math.sin(t*60)*0.006 or 0) end
		if j.Flag_or_Sail then j.Flag_or_Sail.Transform=CFrame.Angles(0,math.sin(t*(3+vento*2)+b.root.Position.X)*(0.14+vento*0.08+sp*0.003),0) end if j.Sonar then j.Sonar.Transform=CFrame.Angles(0,t*1.4,0) end
		if b.e then local m=math.clamp(sp/22,0,1) b.e[1].Rate=m*16 b.e[2].Rate=m*16 b.e[3].Rate=m>0.35 and m*14 or 0 b.t.Enabled=sp>3 end
	end end
end)
-- luz das lanternas dos barcos acompanha a noite
task.spawn(function() while true do task.wait(2) local n=noite() for _,b in barcos do for _,d in b.root:GetDescendants() do if d.Name=="LuzBarco" then d.Brightness=n and 1.8 or 0 end end end end end)
-- runas do santuário acendem na lua cheia
local function runas() local on=workspace:GetAttribute("LuaCheia")==true for _,r in CS:GetTagged("RunaSantuario") do r.Material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic r.Color=on and Color3.fromRGB(190,120,255) or Color3.fromRGB(96,80,130) end end
workspace:GetAttributeChangedSignal("LuaCheia"):Connect(runas) CS:GetInstanceAddedSignal("RunaSantuario"):Connect(function() task.defer(runas) end) runas()
