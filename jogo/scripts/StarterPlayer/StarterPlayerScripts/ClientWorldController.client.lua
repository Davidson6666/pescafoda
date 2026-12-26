-- ClientWorldController: luz por horário + clima + zona, luzes noturnas, farol e chuva.
-- Um único laço a 10 Hz para a luz; o farol gira por quadro só quando está perto e é noite.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local CS=game:GetService("CollectionService") local L=game:GetService("Lighting") local Players=game:GetService("Players")
local W=require(RS.Shared.Config.WorldConfig)
local pl=Players.LocalPlayer local T=workspace.Terrain
local function fx(c,n) local o=L:FindFirstChildOfClass(c) if not o then o=Instance.new(c) o.Parent=L end if n then o.Name=n end return o end
local atm,cc,bloom,rays=fx("Atmosphere"),fx("ColorCorrectionEffect"),fx("BloomEffect"),fx("SunRaysEffect")
bloom.Intensity=0.35 bloom.Size=22 bloom.Threshold=1.6 rays.Intensity=0.05 rays.Spread=0.6
local clouds=T:FindFirstChildOfClass("Clouds") or Instance.new("Clouds") clouds.Parent=T
-- ao nascer, a câmera já olha para onde o personagem olha (o mar)
local function mira(ch) local r=ch:WaitForChild("HumanoidRootPart",10) if r then task.wait(0.15) local c=workspace.CurrentCamera c.CFrame=CFrame.lookAt(r.Position-r.CFrame.LookVector*14+Vector3.new(0,5,0),r.Position+Vector3.new(0,2,0)) end end
pl.CharacterAdded:Connect(mira) if pl.Character then task.spawn(mira,pl.Character) end
local cur={} -- valores correntes suavizados
local function nl(a,b,t) return a+(b-a)*t end
local function amostra(h)
	for i=1,#W.Horas-1 do local a,b=W.Horas[i],W.Horas[i+1] if h>=a.h and h<=b.h then
		local t=(h-a.h)/(b.h-a.h) local o={} for k,v in a do o[k]=typeof(v)=="Color3" and v:Lerp(b[k],t) or nl(v,b[k],t) end return o end end
	return table.clone(W.Horas[1])
end
local function suav(k,v,a) local c=cur[k] if c==nil then cur[k]=v return v end local r=typeof(v)=="Color3" and c:Lerp(v,a) or nl(c,v,a) cur[k]=r return r end
-- Luzes noturnas (postes, janelas, lanternas): só mudam ao anoitecer/amanhecer
local noite=nil
local function luz(p)
	if not p:IsA("BasePart") then return end
	local on=noite==true
	p.Material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic
	local pt=p:FindFirstChild("Luzinha")
	if on and p:GetAttribute("SemLuz")~=true then
		if not pt and p.Size.Magnitude<9 then pt=Instance.new("PointLight") pt.Name="Luzinha" pt.Color=p.Color pt.Range=24 pt.Brightness=1.5 pt.Shadows=false pt.Parent=p end
	end
	if pt then pt.Enabled=on end
end
CS:GetInstanceAddedSignal("LuzNoturna"):Connect(function(p) task.defer(luz,p) end)
-- Farol: dois feixes que giram
local farol local feixe=Instance.new("Part") feixe.Name="FeixeDoFarol" feixe.Anchored=true feixe.CanCollide=false feixe.CanQuery=false feixe.CanTouch=false feixe.Transparency=1 feixe.Size=Vector3.new(1,1,1)
local bs={} for i,s in {1,-1} do local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Position=Vector3.new(0,0,-3*s) b.Position=Vector3.new(0,-6,-230*s) a.Parent=feixe b.Parent=feixe
	local bm=Instance.new("Beam") bm.Attachment0=a bm.Attachment1=b bm.Width0=4 bm.Width1=46 bm.FaceCamera=true bm.LightEmission=1 bm.LightInfluence=0 bm.Color=ColorSequence.new(Color3.fromRGB(255,236,180)) bm.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.55),NumberSequenceKeypoint.new(1,1)}) bm.Enabled=false bm.Parent=feixe bs[i]=bm end
feixe.Parent=workspace
feixe.CFrame=CFrame.new(168,116,-186)
task.spawn(function() local f=workspace:WaitForChild("World"):WaitForChild("Islands"):WaitForChild("PortoMareBaixa"):WaitForChild("Construcoes"):WaitForChild("Farol",30) local g=f and f:WaitForChild("Luz",10) if g then farol=g feixe.CFrame=CFrame.new(168,g.Position.Y+0,-186) end end)
-- Chuva: um emissor preso à câmera
local rain=Instance.new("Part") rain.Name="Chuva" rain.Anchored=true rain.CanCollide=false rain.CanQuery=false rain.CanTouch=false rain.Transparency=1 rain.Size=Vector3.new(90,1,90) rain.Parent=workspace
local re=Instance.new("ParticleEmitter") re.Texture=W.Img.Brilho re.EmissionDirection=Enum.NormalId.Bottom re.Speed=NumberRange.new(95,115) re.Lifetime=NumberRange.new(0.55,0.75) re.Rate=0 re.Size=NumberSequence.new(0.22) re.Squash=NumberSequence.new(3) re.Orientation=Enum.ParticleOrientation.VelocityParallel re.Transparency=NumberSequence.new(0.45) re.Color=ColorSequence.new(Color3.fromRGB(200,226,245)) re.LightInfluence=1 re.Parent=rain
local pingo=Instance.new("Part") pingo.Name="PingosNaAgua" pingo.Anchored=true pingo.CanCollide=false pingo.CanQuery=false pingo.CanTouch=false pingo.Transparency=1 pingo.Size=Vector3.new(120,0.2,120) pingo.Parent=workspace
local pe=Instance.new("ParticleEmitter") pe.Texture=W.Img.Anel pe.Speed=NumberRange.new(0.01) pe.Orientation=Enum.ParticleOrientation.VelocityPerpendicular pe.EmissionDirection=Enum.NormalId.Top pe.Lifetime=NumberRange.new(0.5,0.9) pe.Size=NumberSequence.new(0.2,2.4) pe.Transparency=NumberSequence.new(0.35,1) pe.Rate=0 pe.LightInfluence=1 pe.Parent=pingo
local Ceu=require(RS.Shared.Modules:WaitForChild("CeuCena")) local hReal,hPosto
-- a hora chega do servidor de tempos em tempos: durante o evento ela é guardada e a da cena volta na mesma hora
L:GetPropertyChangedSignal("ClockTime"):Connect(function() if hPosto and math.abs(L.ClockTime-hPosto)>0.002 then hReal=L.ClockTime L.ClockTime=hPosto end end)
local acc,ang=0,0
local raio=0
Run.Heartbeat:Connect(function(dt)
	acc+=dt
	local cam=workspace.CurrentCamera
	if noite and farol then ang+=dt*0.5 feixe.CFrame=CFrame.new(feixe.Position)*CFrame.Angles(0,ang,0) end
	-- durante o evento mítico atualiza todo quadro, para o céu mudar sem degrau
	if Ceu.peso~=Ceu.alvo then local d=Ceu.alvo-Ceu.peso Ceu.peso+=math.clamp(d,-dt*Ceu.vel,dt*Ceu.vel) end
	local cena=Ceu.tema and Ceu.peso>0 and Ceu.tema.Ceu
	if acc<0.1 and not (cena and Ceu.peso~=Ceu.ult) then return end Ceu.ult=Ceu.peso
	local st=acc acc=0
	local h=L.ClockTime if hPosto then h=hReal else hReal=h end local a=amostra(h) local c=W.Clima[workspace:GetAttribute("Clima") or "Limpo"] or W.Clima.Limpo
	local z=W.Zonas[pl:GetAttribute("TipoZona") or "Porto"] or W.Zonas.Porto
	local k=1-math.exp(-st*1.1) if cur.bri==nil then k=1 end
	local esc=suav("escuro",c.escuro,k)
	L.Ambient=suav("amb",a.amb,k) L.OutdoorAmbient=suav("out",a.out,k):Lerp(Color3.fromRGB(70,84,100),esc*0.5)
	L.Brightness=suav("bri",a.bri,k)*(1-esc*0.75) L.ExposureCompensation=suav("exp",a.exp,k)-esc*0.25
	atm.Color=suav("atm",a.atm,k):Lerp(Color3.fromRGB(120,134,150),esc) atm.Decay=suav("dec",a.dec,k):Lerp(Color3.fromRGB(90,104,124),esc)
	atm.Density=math.min(0.62,suav("den",a.den+c.den+z.den,k)) atm.Haze=suav("haze",a.haze+c.haze,k) atm.Glare=suav("glare",a.glare*(1-c.escuro),k)
	cc.TintColor=suav("cc",a.cc,k) cc.Saturation=suav("sat",a.sat+c.sat,k) cc.Contrast=suav("con",a.con,k)
	clouds.Cover=suav("cov",c.nuvens,k) clouds.Density=suav("cd",c.dens,k) clouds.Color=Color3.new(1,1,1):Lerp(Color3.fromRGB(96,104,118),math.min(1,esc*1.6))
	T.WaterColor=suav("agua",a.agua:Lerp(z.agua,z.mix*((h>6 and h<18.5) and 1 or 0.35)),k):Lerp(Color3.fromRGB(38,62,78),esc*0.8)
	T.WaterWaveSize=math.min(0.22,suav("onda",c.onda,k)) -- acima disso a água do terreno fura a superfície colorida; a onda forte aparece no balanço dos barcos e boias
	 T.WaterWaveSpeed=suav("vel",c.vel,k)
	workspace.GlobalWind=Vector3.new(6,0,2.5)*suav("vento",c.vento,k)
	if cena then
		local w=Ceu.peso w=w*w*(3-2*w) local function m(o,k,v) o[k]=typeof(v)=="Color3" and o[k]:Lerp(v,w) or nl(o[k],v,w) end
		m(L,"Ambient",cena.amb) m(L,"OutdoorAmbient",cena.out) m(L,"Brightness",cena.bri) m(L,"ExposureCompensation",cena.exp) m(atm,"Color",cena.atm) m(atm,"Decay",cena.dec) m(atm,"Density",cena.den) m(atm,"Haze",cena.haze) m(atm,"Glare",cena.glare)
		m(cc,"TintColor",cena.cc) m(cc,"Saturation",cena.sat) m(cc,"Contrast",cena.con) m(clouds,"Cover",cena.nuvens) m(clouds,"Density",cena.dens) m(clouds,"Color",cena.nuvem) m(T,"WaterColor",cena.agua) workspace.GlobalWind=workspace.GlobalWind:Lerp(Vector3.new(26,0,12),w)
		if cena.hora then local alvo=cena.hora if alvo-hReal>12 then alvo-=24 elseif alvo-hReal<-12 then alvo+=24 end hPosto=(hReal+(alvo-hReal)*w)%24 L.ClockTime=hPosto end
	elseif hPosto then hPosto=nil L.ClockTime=hReal end
	-- noite
	local n=(h>=18.3 or h<5.9) if n~=noite then noite=n for i,p in CS:GetTagged("LuzNoturna") do luz(p) if i%60==0 then task.wait() end end for _,b in bs do b.Enabled=n end end
	-- chuva segue a câmera e para debaixo d'água
	local cp=cam.CFrame.Position local ch=suav("chuva",c.chuva,k) local seco=cp.Y>0.5
	rain.CFrame=CFrame.new(cp+Vector3.new(0,38,0)) re.Rate=seco and ch*260 or 0
	pingo.CFrame=CFrame.new(cp.X,0.7,cp.Z) pe.Rate=(seco and cp.Y<70) and ch*90 or 0
	-- relâmpago raro na tempestade: um clarão só, sem piscar
	if workspace:GetAttribute("Clima")=="Tempestade" then raio-=st if raio<=0 then raio=math.random(9,20) cc.Brightness=0.14 task.delay(0.12,function() cc.Brightness=0.04 end) task.delay(0.5,function() cc.Brightness=0 end) end end
end)
