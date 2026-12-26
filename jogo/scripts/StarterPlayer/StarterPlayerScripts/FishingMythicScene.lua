-- FishingMythicScene: a captura mítica como evento de 30 s, em 5 fases. Tudo local.
-- 1 o mar recua (0-6) · 2 o abismo abre (6-12) · 3 a criatura se move (12-18) · 4 ruptura da maré (18-24) · 5 pose de lenda (24+)
-- Palco: mar, abismo, céu, lua e criatura. Rodar: cena completa para quem pescou. Perto: resumo no mundo para quem está ao redor.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local UIS=game:GetService("UserInputService") local L=game:GetService("Lighting") local TS=game:GetService("TweenService") local Pls=game:GetService("Players")
local C=require(RS.Shared.FishingConfig) local D=require(RS.Shared.FishDatabase) local TEMAS=require(RS.Shared.MythicThemes) local FA=require(RS.Shared.Modules.FishAnimator) local Ceu=require(RS.Shared.Modules.CeuCena)
local X=require(script.Parent:WaitForChild("FishingVFXController")) local K=require(script.Parent:WaitForChild("FishingCameraController")) local U=require(script.Parent:WaitForChild("FishingUIController")) local E=require(script.Parent.FishingInputController)
local V,UP,CF=Vector3.new,Vector3.yAxis,CFrame.new local NS,NK,NR=NumberSequence.new,NumberSequenceKeypoint.new,NumberRange.new local I=C.Img local TER=workspace.Terrain local W3=Color3.new(1,1,1)
local M={}
local function sm(a) a=math.clamp(a,0,1) return a*a*(3-2*a) end
local function lin(t,a,b) return math.clamp((t-a)/(b-a),0,1) end
local function flat(v) v=V(v.X,0,v.Z) return v.Magnitude>0.01 and v.Unit or V(0,0,-1) end
local function gira(v,g) return CFrame.Angles(0,math.rad(g),0):VectorToWorldSpace(v) end
local function tw(o,t,p,s,d) TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),p):Play() end
local function costas(a) a=math.clamp(a,0,1)-1 return 1+2.2*a*a*a+1.2*a*a end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.RespectCanCollide=true rp.IgnoreWater=true
local ra=RaycastParams.new() ra.FilterType=Enum.RaycastFilterType.Exclude ra.RespectCanCollide=true ra.IgnoreWater=false
local function livre(de,para) local r=workspace:Raycast(de,para-de,rp) return r and de+(r.Position-de)*0.88 or para end
local function vao(de,para,r) return workspace:Spherecast(de,r,para-de,rp)==nil end
local function eAgua(p) local h=workspace:Raycast(V(p.X,60,p.Z),V(0,-80,0),ra) return h~=nil and h.Material==Enum.Material.Water end
local PM=require(RS.Shared.Modules:WaitForChild("PeixeModelo"))
local function clona(modelo,comp,simples) local m,k=PM.Criar(modelo,comp,(not simples) and "Mítico" or nil,nil,true) m.Parent=X.Pasta return m,k end
local ABRE=40 -- distância da boia até o centro do abismo

-- acha mar aberto: abismo na frente e um lado livre para a câmera
function M.Direcao(p,f)
	local melhor,nota,lm=f,-1,1
	for _,g in {0,20,-20,40,-40,60,-60,85,-85,110,-110,140,-140,170} do local d=gira(f,g) local lat=d:Cross(UP) local n=0
		for _,q in {{4,0},{14,0},{26,0},{40,0},{56,0},{74,0},{95,0},{40,24},{40,-24},{40,40},{40,-40},{20,16},{20,-16}} do if eAgua(p+d*q[1]+lat*q[2]) then n+=1 end end
		local l=1 local c1=vao(p+d*36+UP*10,p+d*6+lat*16+UP*2.4,1.2) local c2=vao(p+d*36+UP*10,p+d*6-lat*16+UP*2.4,1.2) if c1 or c2 then n+=3 l=c1 and 1 or -1 end
		n-=math.abs(g)/90 if n>=15.9 then return d,l end if n>nota then melhor,nota,lm=d,n,l end end
	return melhor,lm
end

-- caminho medido por comprimento: a criatura inteira segue a mesma linha, vértebra por vértebra
local function trilho(fn,a,b,n) n=n or 90 local p,s={},{0} for i=0,n do p[i+1]=fn(a+(b-a)*i/n) if i>0 then s[i+1]=s[i]+(p[i+1]-p[i]).Magnitude end end
	return {tot=s[n+1],em=function(d) if d<=0 then return p[1]+(p[1]-p[2]).Unit*-d end if d>=s[n+1] then return p[n+1]+(p[n+1]-p[n]).Unit*(d-s[n+1]) end local lo,hi=1,n+1 while hi-lo>1 do local m=(lo+hi)//2 if s[m]<=d then lo=m else hi=m end end return p[lo]:Lerp(p[hi],(d-s[lo])/(s[hi]-s[lo])) end}
end
local function catmull(pt,u) local n=#pt-1 local f=math.clamp(u,0,0.99999)*n local i=math.floor(f) local t=f-i local a,b,c,d=pt[math.max(1,i)],pt[i+1],pt[i+2],pt[math.min(#pt,i+3)] return 0.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t*t*t) end

-- ===================== PALCO =====================
local P={} P.__index=P
function M.Palco(tema,modelo,centro,fm,leve,origem)
	local T=TEMAS[tema] or TEMAS.Mare local s=setmetatable({T=T,M=V(centro.X,0,centro.Z),fm=fm,R=fm:Cross(UP),t=0,leve=leve,luz=0,aur=0,lua=0,refl=0,ritmo=1,modo="fora",f={},trombas={},giro=0,raio=0,prof=24,ab0=V(centro.X,0,centro.Z),molha=0,balanco=0,tremeA=0,H=V(0,-60,0),som={}},P)
	local cor,cor2=T.cor,T.cor2 s.abC=s.ab0
	s.disc={X.Disco(I.Redemoinho,W3,0.35,1.3,3),X.Disco(I.Redemoinho,cor,0.9,1.5,3.5)}
	s.raios=X.Raios(cor,120) s.negro=X.Mancha(I.Vortice,Color3.fromRGB(2,12,34))
	s.pl={} for i=1,3 do local b=X.Base(s.M) local q=Instance.new("PointLight") q.Color=cor:Lerp(W3,({0.1,0.45,0.75})[i]) q.Range=60 q.Brightness=0 q.Parent=b s.pl[i]=q end
	-- plâncton que acende e sobe da profundidade
	local b=X.Base(s.M+UP*1.5) b.Size=V(70,1,70) s.sobe=b
	s.e1=X.Emissor(b,{Texture=I.Cintilar,Enabled=true,Lifetime=NR(1.2,2.8),Speed=NR(4,15),EmissionDirection=Enum.NormalId.Top,SpreadAngle=Vector2.new(10,10),Size=NS({NK(0,0),NK(0.2,1),NK(1,0)}),LightEmission=1,LightInfluence=0,Color=ColorSequence.new(cor,cor:Lerp(W3,0.5))})
	-- espuma sugada pela borda do abismo
	local e=X.Base(s.M) s.suga=e
	s.e2=X.Emissor(e,{Texture=I.Nevoa,Enabled=true,Lifetime=NR(1.1,1.9),Speed=NR(9,17),EmissionDirection=Enum.NormalId.Top,Shape=Enum.ParticleEmitterShape.Cylinder,ShapeStyle=Enum.ParticleEmitterShapeStyle.Surface,ShapeInOut=Enum.ParticleEmitterShapeInOut.Inward,ShapePartial=0.5,Size=NS({NK(0,0.6),NK(0.5,2.6),NK(1,1.4)}),Transparency=NS({NK(0,1),NK(0.3,0.76),NK(1,1)}),LightInfluence=0.85,LightEmission=0.1,Color=ColorSequence.new(Color3.fromRGB(226,250,255)),RotSpeed=NR(-90,90),Rotation=NR(0,360)})
	-- criatura
	s.big,s.esc=clona(modelo,leve and 74 or 84) s.an=FA.new(s.big) s.an:Play("LegendaryIntro") s.big:PivotTo(CF(s.M-UP*160))
	local c=s.big.PrimaryPart local z,ultimo={},0 for _,it in s.an.b do if it[2]=="corpo" and not z[it.i] then z[it.i]=-c.CFrame:PointToObjectSpace(it[1].WorldPosition).Z ultimo=math.max(ultimo,it.i) end end
	s.zs={} for i=1,ultimo do s.zs[i]=z[1]-(z[i] or z[1]) end s.cab=z[1] or 0 s.n=ultimo>=4 and s.an.est~="polvo" and s.an.est~="caranguejo" and s.zs[ultimo]>8 and ultimo or 0
	s.brilhos={} s.gotas={} for _,d in s.big:GetDescendants() do if d:IsA("MeshPart") and d.Name=="Brilho" then s.brilhos[#s.brilhos+1]={d,d.Color} end end
	local ml=s.big:FindFirstChild("Malha") for _,n in {"Spine_02","Spine_04","Spine_06","Tail_Tip","Fin_Left","Fin_Right"} do local o=ml and ml:FindFirstChild(n,true) if o then
		local a=X.Emissor(o,{Texture=I.Gota,Enabled=true,Lifetime=NR(0.9,1.7),Speed=NR(2,9),SpreadAngle=Vector2.new(180,180),Acceleration=V(0,-46,0),Size=NS({NK(0,0.7),NK(0.7,0.45),NK(1,0)}),Transparency=NS({NK(0,0.15),NK(1,0.8)}),LightInfluence=0.5,LightEmission=0.4,Color=ColorSequence.new(Color3.fromRGB(196,244,255)),Orientation=Enum.ParticleOrientation.VelocityParallel})
		local q=X.Emissor(o,{Texture=I.Nevoa,Enabled=true,Lifetime=NR(0.6,1.2),Speed=NR(2,7),SpreadAngle=Vector2.new(180,180),Acceleration=V(0,-16,0),Size=NS(2,7),Transparency=NS({NK(0,0.7),NK(1,1)}),LightInfluence=0.7,LightEmission=0.3,Rotation=NR(0,360)}) s.gotas[#s.gotas+1]={a,70} s.gotas[#s.gotas+1]={q,12} end end
	-- a superfície pintada do mar cobre o buraco: durante a cena ela dá lugar à água do terreno, escura e quase opaca
	s.pele_mar={} local sup=workspace:FindFirstChild("World") sup=sup and sup:FindFirstChild("Ocean") sup=sup and sup:FindFirstChild("Superficie") for _,p in sup and sup:GetChildren() or {} do if p:IsA("BasePart") then s.pele_mar[#s.pele_mar+1]={p,p.Transparency} end end s.wt=TER.WaterTransparency s.mar=0
	s:Lua() s:Clima() s:Boias()
	if not leve or (origem and (origem-s.M).Magnitude>54) then s.podeFurar=true end
	Ceu.tema=T
	return s
end
-- lua própria da cena, sempre atrás da criatura, com trilha de luz no mar
function P:Lua()
	local p=X.Base(V(0,0,0)) local g=Instance.new("BillboardGui") g.LightInfluence=0 g.Brightness=1.25 g.Size=UDim2.fromScale(560,560) g.Adornee=p g.Enabled=false g.Parent=p local i=Instance.new("ImageLabel") i.BackgroundTransparency=1 i.Size=UDim2.fromScale(1,1) i.Image=I.Lua i.ImageTransparency=1 i.Parent=g self.luaG={p=p,g=g,i=i}
	local q=X.Base(V(0,0,0)) q.Size=V(150,0.05,460) local h=Instance.new("SurfaceGui") h.Face=Enum.NormalId.Top h.Adornee=q h.LightInfluence=0 h.Brightness=1.6 h.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize h.CanvasSize=Vector2.new(512,1024) h.Enabled=false h.Parent=q local j=Instance.new("ImageLabel") j.BackgroundTransparency=1 j.Size=UDim2.fromScale(1,1) j.Image=I.Reflexo j.ImageColor3=self.T.cor:Lerp(W3,0.65) j.ImageTransparency=1 j.Parent=h self.refG={p=q,g=h,i=j}
	self.luaD=gira(self.fm,-7) local sky=L:FindFirstChildOfClass("Sky") if sky then self.sky=sky self.skyM=sky.MoonAngularSize end
end
-- boias que estão sobre o abismo são engolidas (cópia local; a de verdade volta no fim)
function P:Boias() self.boias={} local vistas={} local ov=OverlapParams.new() ov.FilterDescendantsInstances={X.Pasta,TER} for _,p in workspace:GetPartBoundsInRadius(self.M,46,ov) do local m=p:FindFirstAncestorWhichIsA("Model") if m and not vistas[m] and m.Name:match("^Boia") then vistas[m]=true local c=m:Clone() for _,g in c:GetTags() do c:RemoveTag(g) end c.Parent=X.Pasta local q=m:GetPivot() self.boias[#self.boias+1]={m=m,pai=m.Parent,c=c,cf=q,d=(V(q.X,0,q.Z)-self.M),k=math.random()*0.6} m.Parent=nil end end end
function P:Clima()
	local T=self.T local tem={} for _,n in T.Clima do tem[n]=true end self.tem=tem
	local a=X.Base(V(0,0,0)) a.Size=V(110,60,110) self.ar=a
	local function arE(r,t) t.Enabled=true local e=X.Emissor(a,t) e.Rate=0 self.f[#self.f+1]={e,r} return e end
	if tem.neve then arE(70,{Texture=I.Floco,Lifetime=NR(3,5),Speed=NR(2,6),EmissionDirection=Enum.NormalId.Bottom,SpreadAngle=Vector2.new(50,50),Acceleration=V(5,-1.5,2),Size=NS({NK(0,0),NK(0.2,0.55),NK(1,0.4)}),LightEmission=0.6,RotSpeed=NR(-70,70),Rotation=NR(0,360)}) end
	if tem.cinzas then arE(46,{Texture=I.Nevoa,Lifetime=NR(3,6),Speed=NR(1,4),EmissionDirection=Enum.NormalId.Bottom,Acceleration=V(4,-1,1),Size=NS(0.3,0.5),Color=ColorSequence.new(Color3.fromRGB(70,62,62)),LightInfluence=1,RotSpeed=NR(-90,90)}) end
	if tem.brasas then arE(55,{Texture=I.Brilho,Lifetime=NR(1.6,3.4),Speed=NR(4,12),EmissionDirection=Enum.NormalId.Top,SpreadAngle=Vector2.new(40,40),Acceleration=V(3,4,0),Size=NS({NK(0,0.5),NK(1,0)}),Color=ColorSequence.new(Color3.fromRGB(255,220,120),Color3.fromRGB(255,70,20)),LightEmission=1,LightInfluence=0}) end
	if tem.chuva then arE(320,{Texture=I.Brilho,Lifetime=NR(0.5,0.7),Speed=NR(95,120),EmissionDirection=Enum.NormalId.Bottom,Size=NS(0.22),Squash=NS(3),Orientation=Enum.ParticleOrientation.VelocityParallel,Transparency=NS(0.4),Color=ColorSequence.new(Color3.fromRGB(206,228,246))}) end
	if tem.nevoa or tem.vapor then arE(9,{Texture=I.Nevoa,Lifetime=NR(5,8),Speed=NR(1,3),Size=NS(24,42),Transparency=NS({NK(0,1),NK(0.4,0.84),NK(1,1)}),Color=ColorSequence.new(T.cor:Lerp(W3,0.55)),LightEmission=0.2,Rotation=NR(0,360),RotSpeed=NR(-8,8)}) end
	if tem.luz or tem.estrelas then arE(tem.luz and 60 or 26,{Texture=I.Cintilar,Lifetime=NR(1.2,2.6),Speed=NR(0.5,2),SpreadAngle=Vector2.new(180,180),Size=NS({NK(0,0),NK(0.5,tem.luz and 0.9 or 0.6),NK(1,0)}),Color=ColorSequence.new(T.cor,T.cor2),LightEmission=1,LightInfluence=0}) end
	self.cort={}
	if tem.aurora then for i=1,4 do local p=X.Base(V(0,0,0)) local a0,b0=Instance.new("Attachment"),Instance.new("Attachment") a0.Parent=p b0.Parent=p
		local d=250+i*30 local lat=self.R*(i%2==0 and 1 or -1) local c=self.M+self.fm*d+UP*(130+i*16) local w=290+i*24
		a0.WorldCFrame=CFrame.fromMatrix(c-lat*w,(lat+self.fm*0.5).Unit,UP) b0.WorldCFrame=CFrame.fromMatrix(c+lat*w-self.fm*40,(lat-self.fm*0.5).Unit,UP)
		local q=Instance.new("Beam") q.Texture=I.Aurora q.TextureMode=Enum.TextureMode.Stretch q.TextureLength=0.5 q.TextureSpeed=0.012*(i%2==0 and 1 or -1) q.Width0=120 q.Width1=140 q.CurveSize0=w*0.8 q.CurveSize1=w*0.7 q.Segments=26 q.FaceCamera=false q.LightEmission=1 q.LightInfluence=0 q.Brightness=2 q.Color=ColorSequence.new(i%2==0 and T.cor2 or T.cor,i%2==0 and T.cor or T.cor2) q.Transparency=NS(1) q.Attachment0=a0 q.Attachment1=b0 q.Parent=p self.cort[i]={p=p,q=q,k=0.5-0.05*i} end end
	if tem.raios then local p=X.Base(V(0,0,0)) local a0,b0=Instance.new("Attachment"),Instance.new("Attachment") a0.Parent=p b0.Parent=p local q=Instance.new("Beam") q.Texture=I.Relampago q.TextureMode=Enum.TextureMode.Stretch q.TextureSpeed=0 q.Width0=46 q.Width1=46 q.FaceCamera=true q.LightEmission=1 q.LightInfluence=0 q.Brightness=5 q.Color=ColorSequence.new(T.cor2) q.Enabled=false q.Attachment0=a0 q.Attachment1=b0 q.Parent=p self.raioG={p=p,a=a0,b=b0,q=q,t=1.5} end
	-- feixes de luz que saem do fundo do abismo
	self.feixes={} for i=1,6 do local p=X.Base(V(0,0,0)) local a0,b0=Instance.new("Attachment"),Instance.new("Attachment") a0.Parent=p b0.Parent=p local q=Instance.new("Beam") q.Texture=I.FaixaNome q.TextureMode=Enum.TextureMode.Stretch q.TextureSpeed=0 q.FaceCamera=true q.Segments=1 q.LightEmission=1 q.LightInfluence=0 q.Brightness=1.6 q.Color=ColorSequence.new(T.cor) q.Transparency=NS(1) q.Attachment0=a0 q.Attachment1=b0 q.Parent=p self.feixes[i]={p=p,a=a0,b=b0,q=q,g=i*1.047} end
end
function P:Raio() local r=self.raioG if not r then return end local c=self.M+self.fm*(60+math.random()*90)+self.R*(math.random()-0.5)*190 r.a.WorldPosition=c+UP*150+self.R*(math.random()-0.5)*30 r.b.WorldPosition=c r.q.Enabled=true U.Clarao(0.16,0.35,self.T.cor2:Lerp(W3,0.5)) task.delay(0.13,function() r.q.Enabled=false end) task.delay(0.1+math.random()*0.3,function() X.Som("Trovao",{vol=0.7,dur=9}) end) end
-- onda gigante em anel saindo de um ponto
function P:Vaga(c,r0,r1,dur,alt)
	for i=0,2 do task.delay(i*dur*0.12,function() X.Onda(c,r1*(1-i*0.14),dur,alt*(0.5-0.12*i)) end) end
	local b=X.Base(V(c.X,X.Y+0.4,c.Z),dur+1.4) b.Size=V(r0*2,1,r0*2) tw(b,dur,{Size=V(r1*2,1,r1*2)},Enum.EasingStyle.Quart)
	local e=X.Emissor(b,{Texture=I.Nevoa,Rate=X.Dose(150),Enabled=true,Lifetime=NR(0.5,1),Speed=NR(1,5),EmissionDirection=Enum.NormalId.Top,Shape=Enum.ParticleEmitterShape.Cylinder,ShapeStyle=Enum.ParticleEmitterShapeStyle.Surface,Acceleration=V(0,-6,0),Size=NS({NK(0,1),NK(1,alt*0.7)}),Transparency=NS({NK(0,0.6),NK(1,1)}),LightInfluence=0.8,Rotation=NR(0,360),RotSpeed=NR(-60,60)}) task.delay(dur*0.6,function() e.Enabled=false end)
end
-- coluna de água em espiral
function P:Tromba(p,alt,dur,larg) p=V(p.X,X.Y,p.Z) local b=X.Base(p) local gs={} for i=1,5 do local a,a2=Instance.new("Attachment"),Instance.new("Attachment") a.Parent=b a2.Parent=b
		local tr=Instance.new("Trail") tr.Attachment0=a tr.Attachment1=a2 tr.Lifetime=0.75 tr.MinLength=0.05 tr.FaceCamera=false tr.LightEmission=0.25 tr.LightInfluence=0.6 tr.Color=ColorSequence.new(Color3.fromRGB(236,252,255),Color3.fromRGB(70,176,226)) tr.Transparency=NS({NK(0,0.15),NK(0.6,0.45),NK(1,1)}) tr.WidthScale=NS({NK(0,0.5),NK(0.3,1),NK(1,0.6)}) tr.Parent=b
		X.Emissor(a,{Texture=I.Gota,Enabled=true,Rate=X.Dose(46),Lifetime=NR(0.5,0.9),Speed=NR(3,9),SpreadAngle=Vector2.new(180,180),Acceleration=V(0,-34,0),Size=NS({NK(0,0.8),NK(1,0.1)}),Transparency=NS(0.15,0.7),LightInfluence=0.6,LightEmission=0.3,Color=ColorSequence.new(Color3.fromRGB(206,244,255)),Orientation=Enum.ParticleOrientation.VelocityParallel})
		X.Emissor(a,{Texture=I.Nevoa,Enabled=true,Rate=X.Dose(44),Lifetime=NR(0.4,0.8),Speed=NR(0.5,2),SpreadAngle=Vector2.new(180,180),Size=NS({NK(0,larg*0.12),NK(1,larg*0.4)}),Transparency=NS({NK(0,0.5),NK(1,1)}),LightInfluence=0.8,LightEmission=0.1,Color=ColorSequence.new(Color3.fromRGB(214,242,255)),Rotation=NR(0,360),RotSpeed=NR(-120,120)}) gs[i]={a=a,b=a2,t=tr,y=0} end
	self.trombas[#self.trombas+1]={h=alt,t=0,d=dur,w=larg or 8,b=b,gs=gs,p=p,q=0} X.Splash(p,4,24) end
-- explosão vertical
function P:Explode(p,alt,larg,dur,forca) local g=math.random()*6 local function f(h,w) return V(w,h,w),CF(p.X,X.Y-0.8+h*0.47,p.Z)*CFrame.Angles(0,g,0) end
	if forca~=0 then local m=X.Pega("Explosao") m.Transparency=0.3 m.TextureID="" m.Color=Color3.fromRGB(216,243,255) local a,b=f(1,larg*0.35) m.Size=a m.CFrame=b local c,d=f(alt,larg) tw(m,dur*0.2,{Size=c,CFrame=d},Enum.EasingStyle.Quart) task.delay(dur*0.2,function() local e,h=f(alt*0.2,larg*1.8) tw(m,dur*0.55,{Size=e,CFrame=h,Transparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In) end) X.Larga(m,dur*0.8) end
	local b=X.Base(V(p.X,X.Y,p.Z),4) b.Size=V(larg*0.35,1,larg*0.35) local v=math.sqrt(2*62*alt)
	X.Emissor(b,{Texture=I.Nevoa,Lifetime=NR(0.7,1.7),Speed=NR(v*0.25,v*0.95),SpreadAngle=Vector2.new(17,17),EmissionDirection=Enum.NormalId.Top,Acceleration=V(0,-62,0),Size=NS({NK(0,alt*0.08),NK(1,alt*0.34)}),Transparency=NS({NK(0,0.35),NK(0.5,0.6),NK(1,1)}),LightInfluence=0.7,LightEmission=0.25,Color=ColorSequence.new(Color3.fromRGB(222,246,255)),Rotation=NR(0,360),RotSpeed=NR(-80,80)}):Emit(X.Dose(46))
	X.Emissor(b,{Texture=I.Gota,Lifetime=NR(1,2),Speed=NR(v*0.4,v*1.15),SpreadAngle=Vector2.new(26,26),EmissionDirection=Enum.NormalId.Top,Acceleration=V(0,-62,0),Size=NS({NK(0,1.1),NK(0.8,0.6),NK(1,0)}),Transparency=NS(0.1,0.6),LightInfluence=0.6,LightEmission=0.35,Color=ColorSequence.new(Color3.fromRGB(210,244,255)),Orientation=Enum.ParticleOrientation.VelocityParallel}):Emit(X.Dose(120)) X.Splash(p,8,40) end
-- a criatura como vulto escuro, sem revelar cores
function P:Vulto(on) for _,d in self.big:GetDescendants() do if d:IsA("MeshPart") then if on then if not self.pele then self.pele={} end self.pele[d]=self.pele[d] or {d.TextureID,d.Color,d.Transparency} if d.Name=="Brilho" then d.Transparency=1 else d.TextureID="" d.Color=Color3.fromRGB(3,12,30) d.Transparency=0 end elseif self.pele and self.pele[d] then local q=self.pele[d] d.TextureID=q[1] d.Color=q[2] d.Transparency=q[3] end end end if not on then self.pele=nil end end

-- ---------- abismo: abre um buraco de verdade na água, só para este jogador ----------
function P:Fura(c,r)
	if not self.podeFurar then return end
	if not self.copia then local a,b=self.ab0,self.M local x0,x1=math.min(a.X,b.X)-46,math.max(a.X,b.X)+46 local z0,z1=math.min(a.Z,b.Z)-46,math.max(a.Z,b.Z)+46 local reg=Region3int16.new(Vector3int16.new(x0//4,-14,z0//4),Vector3int16.new(x1//4,3,z1//4)) self.copia=TER:CopyRegion(reg) self.canto=reg.Min end
	if self.furado then TER:PasteRegion(self.copia,self.canto,true) end self.furado=true
	local d=self.prof+5 TER:FillCylinder(CF(c.X,4-(d+4)/2,c.Z),d+4,r*0.97,Enum.Material.Air)
end
function P:Tapa() if self.furado then self.furado=false TER:PasteRegion(self.copia,self.canto,true) end end
function P:Fecha(ja) if self.fechado then return end self.fechado=true self:Tapa() local m=self.abM if m then self.abM=nil if ja then X.Larga(m) else local s=m.Size tw(m,0.55,{Size=V(s.X*0.5,0.5,s.Z*0.5),CFrame=CF(self.abC.X,X.Y-0.6,self.abC.Z)*m.CFrame.Rotation},Enum.EasingStyle.Quad,Enum.EasingDirection.In) X.Larga(m,0.55) X.Splash(self.abC,8,50) self:Vaga(self.abC,30,70,1.6,3) end end self.raio=0 end
function P:Abismo(dt)
	local r=self.raio if self.fechado or r<1 then return end
	if self.podeFurar then local m=self.abM if not m then m=X.Pega("Abismo") self.abM=m end self.giro-=dt*(0.55+7/(r+4)) local h=self.prof*1.051 m.Size=V(2.34*r,h,2.34*r) m.CFrame=CF(self.abC.X,X.Y-0.5-self.prof*0.4744,self.abC.Z)*CFrame.Angles(0,self.giro,0)
		self.tf=(self.tf or 0)-dt local dr=math.abs(r-(self.rf or 0))+(self.abC-(self.cf or V(0,900,0))).Magnitude if self.tf<=0 and dr>0.45 then self.tf=0.09 self.rf=r self.cf=self.abC self:Fura(self.abC,r) end end
end

-- ---------- criatura ----------
function P:Rota(tr,vel,ini,ref) self.modo="rota" self.tr=tr self.vel=vel self.dist=ini or 0 self.ref=ref end
function P:Linha(fn,ref) self.modo="linha" self.fio=fn self.ref=ref end
local function guia(dir) local r=dir:Cross(UP) return r.Magnitude>0.05 and r.Unit or nil end
function P:Criatura(dt)
	local an=self.an local at if self.modo=="rota" then self.dist+=self.vel*dt*self.ritmo local tr,d0=self.tr,self.dist at=function(d) return tr.em(d0-d) end else local t=self.t at=function(d) return self.fio(d,t) end end
	local n,z=self.n,self.zs local p0=at(0) self.H=p0 local q0
	if n==0 then local d=(at(0)-at(6)).Unit local r=(self.ref and self.ref(d,0)) or guia(d) or self.R q0=CFrame.lookAt(Vector3.zero,d,r:Cross(d)) an.rumo=nil
	else local R=self.rumo or {} self.rumo=R local ant,b=nil,p0
		for i=1,n do local a=b b=at(i<n and z[i+1] or z[n]+5*self.esc) local d=(a-b).Unit local r=(self.ref and self.ref(d,i,n)) or guia(d) or self.ur or self.R self.ur=r local q=CFrame.lookAt(Vector3.zero,d,r:Cross(d)) if i==1 then q0=q R[1]=self.olha or CFrame.identity ant=q*R[1] else R[i]=ant:ToObjectSpace(q) ant=q end end an.rumo=R end
	self.big:PivotTo(CF(p0)*q0*CF(0,0,self.cab)) self.frente=q0.LookVector
	an.boca+=((self.bocaA or 0.04)-an.boca)*math.min(1,dt*7) an:Step(dt*math.max(self.ritmo,0.35))
	local k=0.5+0.5*math.sin(self.t*3.2) for _,q in self.brilhos do q[1].Color=q[2]:Lerp(W3,0.1+0.45*k) end
	for _,g in self.gotas do g[1].Rate=g[2]*self.molha*C.Particulas end
	-- onde o corpo atravessa a superfície, a água reage
	if self.corta and n>0 then self.tc=(self.tc or 0)-dt if self.tc<=0 then self.tc=0.1 local b=p0+self.frente*5*self.esc for i=0,n do local a=b b=at(i<n and z[i+1] or z[n]+6*self.esc) if (a.Y-X.Y)*(b.Y-X.Y)<0 then local f=(X.Y-a.Y)/(b.Y-a.Y) local q=a:Lerp(b,f) X.Splash(q+V(math.random()*6-3,0,math.random()*6-3),3+math.random()*3,12) end end end end
end
function P:Sumir() self.modo="fora" self.big:PivotTo(CF(self.M-UP*160)) self.H=V(0,-60,0) self.raiosA=0 self.molha=0 for _,g in self.gotas do g[1].Rate=0 end end
-- salto que atravessa a tela em arco
function P:Salto(lado,meia,alt) local c,R,f=self.M,self.R*lado,self.fm local e=meia/0.88 return trilho(function(x) return c+R*x+UP*(alt*(1-(x/e)^2))-f*(13*math.sin(x/meia*2.6)) end,-meia*1.22,meia*1.5,110) end

function P:Step(dt)
	self.t+=dt local t,M0=self.t,self.M local cam=workspace.CurrentCamera local cp=cam.CFrame
	if self.podeFurar and self.mar~=self.marU then local m=self.mar self.marU=m TER.WaterTransparency=self.wt+(0.1-self.wt)*math.min(1,m*2) local k=math.clamp(m*2-1,0,1) for _,q in self.pele_mar do q[1].Transparency=q[2]+(1-q[2])*k end end
	self:Abismo(dt) local r,c=self.raio,self.abC local ab=self.fechado and 0 or math.min(1,r/6)
	self.disc[1].Step(c+UP*(X.Y+0.12),math.max(r*1.75,0.1),ab*0.5*(1-0.75*(self.negroA or 0)),-t*0.8) self.disc[2].Step(c+UP*(X.Y+0.2),math.max(r*1.4,0.1),ab*0.22*(1-(self.negroA or 0)),-t*1.3)
	self.negro.Step(c+UP*(X.Y+0.28),math.max(r*1.5,0.1),ab*(self.negroA or 0),-t*0.6)
	self.suga.Size=V(math.max(1,r*2.9),0.6,math.max(1,r*2.9)) self.suga.Position=c+UP*(X.Y+0.3) local festa=self.festa or 0 local dose=C.Particulas*(self.leve and 0.6 or 1)
	self.e2.Rate=ab*(6+r*5)*dose self.e2.Speed=NR(4+r*0.35,8+r*0.6) self.e1.Rate=self.luz*85*dose*(1+festa*1.4)
	local nt=(L.ClockTime>18 or L.ClockTime<6.2) and 0.5 or 0.28 self.pl[1].Brightness=self.luz*3*nt self.pl[1].Parent.Position=c+UP*(ab>0 and -4 or 7) self.pl[2].Brightness=self.luz*1.2*nt if self.foco then self.pl[2].Parent.Position=self.foco+self.fm*7+UP*5 end self.pl[3].Brightness=self.modo~="fora" and not self.pele and 2.4*nt*(0.4+self.luz) or 0 self.pl[3].Parent.Position=self.H-(self.frente or self.fm)*4+(cp.Position-self.H).Unit*12
	for i,f in self.feixes do local g=f.g+t*0.25 local d=V(math.cos(g),0,math.sin(g)) f.a.WorldPosition=c+d*r*0.25-UP*self.prof*0.7 f.b.WorldPosition=c+d*r*(0.9+0.1*math.sin(t+i))+UP*(26+8*math.sin(t*0.8+i)) f.q.Width0=r*0.1 f.q.Width1=r*0.45 local k=ab*(self.feixe or 0)*(0.55+0.45*math.sin(t*1.3+i*2)) f.q.Transparency=NS({NK(0,1-0.55*k),NK(1,1)}) f.q.Enabled=k>0.02 end
	self.ar.CFrame=CF(cp.Position+cp.LookVector*36+UP*8) for _,f in self.f do f[1].Rate=f[2]*Ceu.peso*dose*(1+festa) end
	for _,k in self.cort do k.q.Transparency=NS({NK(0,1),NK(0.2,1-k.k*self.aur*(0.8+0.2*math.sin(t*0.7+k.k*30))),NK(0.8,1-k.k*self.aur),NK(1,1)}) end
	if self.raioG and Ceu.peso>0.6 then self.raioG.t-=dt if self.raioG.t<=0 then self.raioG.t=3+math.random()*3 self:Raio() end end
	-- lua nasce no horizonte junto com a noite
	local lu=self.lua local g=self.luaG g.g.Enabled=lu>0.01 if lu>0.01 then g.i.ImageTransparency=1-lu local d=self.luaD local el=math.rad(-9+(self.luaAlt or 24)*sm(lu)) g.p.Position=cp.Position+(d*math.cos(el)+UP*math.sin(el))*1150 end
	if self.sky then self.sky.MoonAngularSize=0 end
	local rf=self.refG local rv=self.refl*lu*(0.85+0.15*math.sin(t*5)) rf.g.Enabled=rv>0.01 if rv>0.01 then rf.i.ImageTransparency=1-rv local o=V(cp.X,0,cp.Z)+self.luaD*((self.refl0 or 60)+230) rf.p.CFrame=CFrame.lookAt(o+UP*(X.Y+0.5),o+UP*(X.Y+0.5)+self.luaD) end
	for i=#self.trombas,1,-1 do local q=self.trombas[i] q.t+=dt local a=q.t/q.d local alto=math.max(1,q.h*sm(a/0.22))
		for k,g in q.gs do local y=(q.t*30+k*q.h/5)%alto local an=-(q.t*9+k*1.257) local ra=q.w*(0.34+0.5*(1-y/q.h)^2+0.16*(y/q.h)^3) if y<g.y then g.t.Enabled=false else g.t.Enabled=a<0.8 end g.y=y local d=V(math.cos(an)*ra,y,math.sin(an)*ra) g.a.Position=d g.b.Position=d+V(0,q.w*0.34,0) if a>0.8 then for _,e in g.a:GetChildren() do e.Enabled=false end end end
		q.q-=dt if q.q<=0 and a<0.8 then q.q=0.3 X.Splash(q.p+V(math.random()*4-2,0,math.random()*4-2),2.4,8) end if a>=1 then game:GetService("Debris"):AddItem(q.b,1) table.remove(self.trombas,i) end end
	for _,b in self.boias do local k=self.boiaK or 0 if self.podeFurar then local q=math.clamp(k*1.5-b.k,0,1) local d=b.d*(1-q) local a=q*q*9 local p=M0+CFrame.Angles(0,a,0):VectorToWorldSpace(d) b.c:PivotTo(CF(p.X,b.cf.Y-24*q^3,p.Z)*CFrame.Angles(q*1.1,a,q*0.6)) end end
	if self.modo~="fora" then self:Criatura(dt) end
	if (self.raiosA or 0)>0.01 then local h=self.raiosP or self.H self.raios.Step(h+(h-cp.Position).Unit*24,self.raiosA,t) else self.raios.Step(M0-UP*200,0,0) end
	-- objetos soltos do píer vibram
	if self.treme then local a=self.tremeA if a>0.01 or self.tremeu then self.tremeu=a>0.01 local ps,cs={},{} for i,o in self.treme do ps[i]=o[1] cs[i]=a>0.01 and o[2]*CF(math.noise(t*17,i)*0.16*a,math.abs(math.noise(t*19,i,3))*0.2*a,0)*CFrame.Angles(math.noise(t*15,i,7)*0.09*a,0,math.noise(t*14,i,9)*0.09*a) or o[2] end workspace:BulkMoveTo(ps,cs,Enum.BulkMoveMode.FireCFrameChanged) end end
end
function P:Soltos(p,fora) self.treme={} local ov=OverlapParams.new() ov.FilterDescendantsInstances=fora for _,q in workspace:GetPartBoundsInRadius(p,34,ov) do if q:IsA("BasePart") and q.Anchored and q.Size.Magnitude<8 and not q:FindFirstAncestorWhichIsA("Tool") then self.treme[#self.treme+1]={q,q.CFrame} if #self.treme>=70 then break end end end end
function P:Fim()
	self:Tapa() TER.WaterTransparency=self.wt for _,q in self.pele_mar do q[1].Transparency=q[2] end if self.treme then for _,o in self.treme do if o[1].Parent then o[1].CFrame=o[2] end end end if self.abM then X.Larga(self.abM) self.abM=nil end for _,b in self.boias do b.c:Destroy() b.m.Parent=b.pai end if self.sky then self.sky.MoonAngularSize=self.skyM end
	for _,d in self.disc do d.Fim() end self.raios.Fim() for _,q in self.pl do q.Parent:Destroy() end for _,q in {self.sobe,self.suga,self.ar,self.big,self.luaG.p,self.refG.p} do q:Destroy() end self.an:Destroy() for _,c in self.cort do c.p:Destroy() end for _,c in self.feixes do c.p:Destroy() end if self.raioG then self.raioG.p:Destroy() end for _,q in self.trombas do q.b:Destroy() end for _,d in self.sumiu or {} do d.LocalTransparencyModifier=0 end self.negro.Fim()
	if Ceu.tema==self.T then Ceu.alvo=0 Ceu.vel=0.6 end
end

-- cardume fugindo aos saltos e gaivotas se espalhando
local function fuga(s)
	local l={} local n=math.floor(14*math.max(0.5,C.Particulas)) for i=1,n do local m=clona("Sardinha_prateada",2.8,true) l[i]={m=m,a=i/n*6.283+math.random()*0.4,t=-math.random()*0.9,r=30+math.random()*12,v=22+math.random()*9} end
	local g={} local src=RS.Assets:FindFirstChild("Gaivota") if src then for i=1,10 do local m=src:Clone() m.Parent=X.Pasta local a=math.random()*6.28 g[i]={m=m,p=s.M+V(math.cos(a)*22,10+math.random()*16,math.sin(a)*22),d=V(math.cos(a),0.42,math.sin(a)).Unit,e=m:FindFirstChild("AsaE"),x=m:FindFirstChild("AsaD"),c=m.PrimaryPart,k=math.random()*6} end end
	task.spawn(function() local t=0 while t<4.6 do local dt=Run.RenderStepped:Wait() t+=dt
		for _,q in l do q.t+=dt if q.t>0 then local u=(q.t*1.35)%1 local d=V(math.cos(q.a),0,math.sin(q.a)) local r=q.r+q.v*q.t local p=s.M+d*r+UP*(math.sin(u*math.pi)*3.6-0.7) q.m:PivotTo(CFrame.lookAt(p,p+d+UP*math.cos(u*math.pi)*1.1)) if u<dt*1.4 then X.Anel(p,2.6,0.7,1) end else q.m:PivotTo(CF(s.M-UP*50)) end end
		for _,q in g do q.p+=q.d*dt*27 local cf=CFrame.lookAt(q.p,q.p+q.d) q.c.CFrame=cf local b=math.sin(t*15+q.k)*0.6 if q.e then q.e.CFrame=cf*CFrame.Angles(0,0,-b)*q.e:GetAttribute("Off") q.x.CFrame=cf*CFrame.Angles(0,0,b)*q.x:GetAttribute("Off") end end end
		for _,q in l do q.m:Destroy() end for _,q in g do q.m:Destroy() end end)
end
-- some com balões, placas e acessórios que flutuam longe do corpo (só na tela deste jogador). devolve como desfazer
local function semPlacas()
	local v={} local function apaga(d) if d:IsA("BasePart") or d:IsA("Decal") then v[#v+1]={d,"Transparency",d.Transparency} d.Transparency=1 elseif d:IsA("LayerCollector") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then v[#v+1]={d,"Enabled",d.Enabled} d.Enabled=false end end
	for _,p in Pls:GetPlayers() do local ch=p.Character local cab=ch and ch:FindFirstChild("Head") if cab then for _,a in ch:GetChildren() do if a:IsA("Accessory") then local h=a:FindFirstChild("Handle") if h then local d=cab.CFrame:PointToObjectSpace(h.Position) local alto=d.Y>1.7 and d.Y-h.Size.Y/2>0.45 local longe=V(d.X,0,d.Z).Magnitude-math.min(h.Size.X,h.Size.Z)/2>1.25 and d.Y>-0.6 if alto or longe then for _,q in a:GetDescendants() do apaga(q) end end end end end
		for _,q in ch:GetDescendants() do if q:IsA("BillboardGui") then apaga(q) end end end end
	return function() for _,q in v do if q[1].Parent then q[1][q[2]]=q[3] end end end
end

-- ===================== CENA COMPLETA =====================
M.Pose=24 -- instante da pose de lenda
function M.Rodar(a,o,avisa,pronto)
	M.vez=(M.vez or 0)+1 local r,hk=a.rig,a.hook local hrp=r.hrp local hum=r.hum rp.FilterDescendantsInstances={a.ch,X.Pasta} ra.FilterDescendantsInstances={a.ch,X.Pasta}
	local agua=V(hk.pos.X,0,hk.pos.Z) local f=flat(agua-hrp.Position) local fm,lado=M.Direcao(agua,f) local Rm=fm:Cross(UP)
	local ab=math.min(ABRE,90-(agua-V(hrp.Position.X,0,hrp.Position.Z)).Magnitude) local meio=agua+fm*math.max(ab,26)
	avisa(meio)
	local tema=o.tema or "Mare" local s=M.Palco(tema,o.modelo,meio,fm,false,hrp.Position) local T=s.T local cor,cor2=T.cor,T.cor2 local P0=hrp.Position s.foco=P0 s.ab0=agua s.abC=agua
	local sent=hum.Sit local RM=math.clamp((meio-V(P0.X,0,P0.Z)).Magnitude-16,20,34) -- o abismo nunca chega embaixo do pescador
	hk:SemSombra() if not sent then s:Soltos(P0,{a.ch,X.Pasta,TER}) end
	local volta=semPlacas()
	local cc=Instance.new("ColorCorrectionEffect") cc.Name="PescaCena" cc.Parent=L
	U.Mitico(true) U.Barras(true,0.25) local pt=U.G.Teste.Visible U.G.Teste.Visible=false
	local t,pose,tp,fim,virar=0,false,0,false,fm local rec local puxado=0
	local vivo=function() return a.hook and hrp.Parent and hum.Health>0 end
	local alt=sent and 2.4 or 0
	-- câmera da pose: olha para o mar, com o pescador pequeno na frente
	local vd,dc=fm,12 for _,g in {-14,14,0,-28,28,-42,42} do local d=gira(fm,g) local k=0 for _,q in {12,16,20,24} do if vao(P0+UP*1.8-d*2.2,P0-d*q+UP*1.4,0.9) then k=q else break end end if k>dc then vd,dc=d,k end if k>=24 then break end end
	-- lado de mar aberto para a barbatana passar rente ao píer
	local bl,bd=-lado,22 do local function cabe(l,d) local n=0 for _,q in {-34,-16,0,18,36,52} do if eAgua(P0+Rm*l*d+fm*q) then n+=1 end end return n end local m=-1 for _,l in {-lado,lado} do for _,d in {20,26,32} do local n=cabe(l,d) if n>m then m,bl,bd=n,l,d end end end end

	-- ---------- câmeras ----------
	local segue=meio+UP*4
	local C1a,C1b=P0+Rm*lado*5.8+fm*2.4+UP*(1.5+alt),P0-fm*13+Rm*lado*13+UP*(8+alt)
	local planos={
		{0,6,0.15,function(q) local e=sm(q^1.35) local w=C1a:Lerp(C1b,e)-UP*math.sin(e*math.pi)*0.6 return CFrame.lookAt(livre(P0+UP*2,w),(P0+fm*0.7+UP*0.7):Lerp(agua+fm*2,sm(q*1.1-0.05)*0.72))*CFrame.Angles(0,0,math.rad((-4+4*e)*lado)),52+12*e end},
		{6,9.4,0.5,function(q) local e=sm(q) return CFrame.lookAt(C1b:Lerp(P0-fm*34+Rm*lado*34+UP*74,e),(agua+fm*2):Lerp(meio-fm*10,sm(q*1.4))),64+6*math.sin(q*math.pi) end},
		{9.4,12,0.7,function(q) local e=sm(q) return CFrame.lookAt(P0-fm*(34-22*e)+Rm*lado*(34-26*e)+UP*(74-6*e),meio-fm*(10-4*e))*CFrame.Angles(0,0,math.rad(3*lado*e)),64-9*e end},
		-- barbatana: câmera rente à água, de frente para o píer
		{12,13.9,0,function(q) local w=P0+fm*(15-2*q)+Rm*bl*(bd-15) w=V(w.X,2.3+0.6*q,w.Z) return CFrame.lookAt(w,P0+Rm*bl*(bd*(0.55+0.2*q))-fm*(10-7*q)+UP*(6.8-P0.Y))*CFrame.Angles(0,0,math.rad(-4*bl*(1-q))),70 end},
		-- cauda ao longe, por cima do ombro
		{13.9,15.7,0,function(q) local w=livre(P0+UP*2,P0-fm*(9-q)+Rm*lado*(4.6-0.8*q)+UP*(2.2+alt)) return CFrame.lookAt(w,meio+fm*20+UP*9)*CFrame.Angles(0,0,math.rad(s.balanco)),62-5*q end},
		-- cabeça sob a superfície, câmera quase tocando a água
		{15.7,18,0,function(q) local w=meio-fm*(RM+9.5-2.5*q)+Rm*lado*(9-15*sm(q)) w=V(w.X,3.2+7*sm(q*1.2),w.Z) return CFrame.lookAt(w,meio+UP*(-3-3*math.sin(q*math.pi))+(s.H-meio)*0.22)*CFrame.Angles(0,0,math.rad(4*lado*(1-2*q))),74-8*q end},
		-- silêncio
		{18,19.25,0,function(q) local w=livre(P0+UP*2,P0-fm*(15-1.2*q)+Rm*lado*5.5+UP*(1.6+alt)) return CFrame.lookAt(w,meio+UP*9),60-3*q end},
		-- ruptura: acompanha a cabeça
		{19.25,20.55,0,function(q,_,dt) local w=P0+fm*(11-3*q)+Rm*lado*2.5 w=V(w.X,3+2.5*q,w.Z) segue=segue:Lerp(V(s.H.X,math.max(4,s.H.Y),s.H.Z),1-math.exp(-dt*9)) return CFrame.lookAt(w,segue)*CFrame.Angles(0,0,math.rad(-6*lado*q)),76-10*q end},
		-- abre para o corpo inteiro contra a lua, pescador pequeno embaixo
		{20.55,23.45,0,function(q) local e=sm(q) local w=livre(P0+UP*2,P0-fm*(9+7*e)+Rm*lado*(4+2*e)+UP*(1.4+alt+e)) return CFrame.lookAt(w,meio+UP*(25+3*e)+Rm*lado*(2+10*e)),79-3*e end},
		{23.45,24.05,0.2,function(q) local w=P0-fm*8+Rm*lado*4+UP*(3+alt) return CFrame.lookAt(w,meio+UP*8+Rm*lado*10),64+20*q*q end},
	}
	local ultima=workspace.CurrentCamera.CFrame local ultF=workspace.CurrentCamera.FieldOfView local pl,deC,deF
	K.Cena(function(tc,dt)
		local cf,fv
		if pose then local q=sm(tp/10) local d=gira(vd,(5-10*q)*lado) local di=dc*(1.12-0.12*sm(tp/1.6))-1.5*q local w=livre(P0+UP*2,P0-d*di+UP*(sent and 3 or 0.9)) if w.Y<1.8 then w=V(w.X,1.8,w.Z) end
			cf=CFrame.lookAt(w,P0+d*30+UP*(14.5-q))*CFrame.Angles(0,math.rad(10),0) fv=62+22*(1-sm(tp/0.6))
		else for i,p in planos do if t>=p[1] and t<p[2] then if pl~=i then pl=i deC,deF=ultima,ultF end cf,fv=p[4]((t-p[1])/(p[2]-p[1]),t,dt) if p[3]>0 then local e=sm((t-p[1])/p[3]) if e<1 then cf=deC:Lerp(cf,e) fv=deF+(fv-deF)*e end end break end end end
		if cf then ultima,ultF=cf,fv end return ultima,ultF
	end)
	local function para(ms) for _,q in s.som do if q.Parent then if ms then tw(q,ms,{Volume=0}) task.delay(ms,function() q:Stop() end) else q:Stop() end end end s.som={} end
	local function som(n,p) p.fixo=true local q=X.Som(n,p) if q then s.som[#s.som+1]=q end return q end

	-- ---------- pose de lenda ----------
	local function poseFinal()
		if pose then return end pose=true tp=0 K.tr=0 U.Pular(false) s:Fecha(true) s.mar=1 s.balanco=0 s.tremeA=0 s.ritmo=1 s.molha=0.35 s.corta=true s.feixe=0 s.raiosP=nil X.Silencio(0.6,1) U.Escuro(0,0.2) U.Clarao(1,0.6,cor:Lerp(W3,0.75))
		tw(cc,0.5,{Brightness=0.02,Contrast=0.12,Saturation=0.1,TintColor=W3}) hk:Visivel(false) hk:Doca() r.esforco=0 r.anim="Mythic_Legend" P0=hrp.Position s.foco=P0 s.fm=vd virar=gira(-vd,-24*lado) Ceu.alvo=0.92 Ceu.vel=0.8 s.luaD=gira(vd,-13) s.luaAlt=27 s.refl0=14 s.refl=0.85 s.lua=1
		-- corpo inteiro ondulando no ar, da cabeça (perto do pescador) até a cauda
		s.sumiu={} local ov=OverlapParams.new() ov.FilterDescendantsInstances={a.ch,X.Pasta,TER} for _,k in {1,0.55} do for _,q in workspace:GetPartBoundsInRadius(P0-vd*dc*k+UP*1.5,k==1 and 11 or 6,ov) do if q.Position.Y>P0.Y-2.8 and q.Size.Magnitude<18 then q.LocalTransparencyModifier=1 s.sumiu[#s.sumiu+1]=q end end end
		local dir=vd:Cross(UP) local base=V(P0.X,0,P0.Z) local pts={} for i,q in {{-11,20,25},{-3,26.5,30},{8,29,36},{19,23,42},{28,13,47},{37,8.5,51},{46,13,55},{54,23,58},{60,33,60}} do pts[i]=base+dir*q[1]+UP*q[2]+vd*q[3] end
		local tr=trilho(function(u) return catmull(pts,u) end,0,1,120)
		s:Linha(function(d,tt) local k=math.clamp(d/60,0,1) return tr.em(d)+UP*(1.5*math.sin(tt*0.95-d*0.075)*(0.55+k))+dir*(1.2*math.sin(tt*0.7-d*0.06))+vd*(1.8*math.sin(tt*0.8-d*0.09)*(0.3+k)) end)
		s.an:Play("MythicReveal") s.bocaA=0.6 s.luz=0.8 s.sobe.Position=base+vd*26+UP*1.2 s.sobe.Size=V(80,1,44) s.raiosA=0.35 s.abC=base+vd*34
		X.Som("Rugido",{tom=0.4,vol=1.7,fixo=true}) task.delay(1.5,function() s.bocaA=0.08 end) task.delay(4.6,function() if not fim then s.an:Play("ShowcasePose") end end)
		task.delay(0.25,function() if pose and not fim then K.Tremer(0.5) X.Onda(base+vd*22,40,1.8,1.6,cor) X.Som("Impacto2",{vol=1}) E.Vibrar("GameplayCollision") end end)
	end
	local EX=meio-Rm*lado*40
	local ev={
		-- FASE 1: o mar recua
		{0,function() r.anim="Mythic_HoldLine" r.esforco=0.7 X.Silencio(0.06,0.5) U.Clarao(0.25,0.2) X.Som("Rangido",{vol=2.2,tom=0.6}) X.Som("Grave",{vol=0.8,dur=5}) K.Tremer(0.4) E.Vibrar("GameplayCollision") tw(cc,1.2,{Contrast=0.14,Saturation=-0.12,Brightness=-0.03}) hk.modo="parado" hk.pos=V(agua.X,-0.2,agua.Z) hk:Visivel(true) for _,d in hk.m:GetDescendants() do if d:IsA("MeshPart") then d.LocalTransparencyModifier=1 end end if r.rod then r.rod:Kick(14) end end},
		{0.9,function() r.anim="Mythic_Stagger" r.esforco=0.5 r:Tranco("lean",190) r:Tranco("gz",-7) puxado=1 X.Som("Corrida",{vol=2,tom=0.5}) X.Som("Fisgou",{vol=1.2,tom=0.6}) K.Tremer(0.45) E.Vibrar("GameplayExplosion") end},
		{1.5,function() r.anim="Mythic_HoldLine" r:Tranco("lean",-130) r:Tranco("side",60) X.Som("Rangido",{vol=2,tom=0.75}) end},
		{2.0,function() r.anim="Mythic_Stagger" r:Tranco("lean",200) r:Tranco("side",-90) puxado=2 X.Som("Corrida",{vol=2,tom=0.45}) K.Tremer(0.5) E.Vibrar("GameplayCollision") end},
		{2.2,function() som("Drone",{vol=0.8,dur=16}) X.Som("Bolhas",{vol=2.6,tom=0.5}) X.Onda(agua,34,2.6,1) end},
		{2.6,function() r.anim="Mythic_HoldLine" r.esforco=1 end},
		{3.1,function() r:Tranco("lean",150) puxado=3 X.Som("Rangido",{vol=2.2,tom=0.6}) K.Tremer(0.45) X.Onda(agua,40,2.8,1.2) end},
		{3.6,function() X.Som("Bolhas",{vol=3,tom=0.4}) end},{4.3,function() X.Onda(agua,46,3,1.4) X.Som("Grave",{vol=0.7}) K.Tremer(0.35) end},
		{5.2,function() X.Som("Rangido",{vol=2.4,tom=0.5}) r:Tranco("lean",120) K.Tremer(0.4) som("Subida",{vol=0.9,ini=1.7}) end},
		-- FASE 2: o abismo abre
		{6,function() Ceu.alvo=1 Ceu.vel=0.2 X.Som("Grave",{vol=1.3}) X.Som("SplashG",{tom=0.5,vol=1.2}) K.Tremer(0.7) E.Vibrar("GameplayExplosion") tw(cc,3,{Brightness=0,Contrast=0.12,Saturation=0.08,TintColor=W3}) end},
		{6.9,function() fuga(s) s:Vaga(meio,30,96,3.6,5) X.Som("SplashG",{tom=0.6,vol=1.1}) end},
		{8.3,function() s:Vaga(meio,36,110,4,6) X.Som("Grave",{vol=0.9}) K.Tremer(0.35) end},
		{9.7,function() -- o vulto cruza o fundo, rápido demais para entender o que é
			s:Vulto(true) local d=gira(Rm*lado,-18) s:Rota(trilho(function(x) return meio+d*x+UP*(-11.5+2*math.sin(x*0.045))+fm*(5*math.sin(x*0.05)) end,-120,150,60),88,0) X.Som("Rugido",{tom=0.22,vol=0.7,fixo=true}) X.Som("Grave",{vol=1,dur=5}) end},
		{10.6,function() K.Tremer(0.5) s:Vaga(meio,34,104,3.6,5) end},{12,function() s:Sumir() s:Vulto(false) end},
		-- FASE 3: a criatura se move
		{12.02,function() r.anim="Mythic_Awe" r.esforco=0.2 hk.frouxa=0.3 s.corta=false s.molha=0.5 local z=-72 for q=0,-72,-12 do if not eAgua(P0+Rm*bl*bd+fm*q) then break end z=q-26 end s:Rota(trilho(function(x) return V(P0.X,0,P0.Z)+Rm*bl*(bd+1.5*math.sin(x*0.06))+fm*x+UP*(-8.6+1.6*math.sin((x+20)*0.05)) end,z-10,150,70),56,-40-(z-10)+3) s.rasgo=true X.Som("SplashG",{tom=0.5,vol=1.4}) X.Som("Drone",{vol=0.8,dur=6,fixo=true}) K.Tremer(0.3) end},
		{13.9,function() s.rasgo=false s.molha=1 s.corta=true local c=meio+fm*36 s:Rota(trilho(function(x) return c+Rm*lado*x+UP*(-13+27*math.exp(-(x/19)^2)) end,-90,110,110),44,140) X.Som("SplashG",{tom=0.6,vol=1.1}) end},
		{14.75,function() local c=meio+fm*36+Rm*lado*16 s:Explode(c,26,30,1.5,0) s:Vaga(c,10,100,2.4,7) X.Som("SplashG",{tom=0.45,vol=2}) X.Som("Grave",{vol=1.4}) K.Tremer(0.45) end},
		{15.25,function() s.bal=1 s.tremeA=1 K.Tremer(0.85) X.Som("Rangido",{vol=2.4,tom=0.45}) r:Tranco("side",130) r:Tranco("lean",-120) E.Vibrar("GameplayExplosion") end},
		{15.7,function() hk:Visivel(false) s.bal=0 s.corta=false s.molha=0.6 s.bocaA=0.1 local R=RM*0.41 -- nada em espiral pela parede do abismo
			s:Rota(trilho(function(g) local q=lin(g,0,6.4) return meio+(-fm*math.cos(g-3.5)+Rm*lado*math.sin(g-3.5))*R*(1+0.12*q)+UP*(-24+20.5*sm(lin(g,-0.4,3.0))-26*sm(lin(g,5.6,7.6))) end,-3.5,8.6,140),27,R*5.4,function(d) local k=guia(d) return k and CFrame.fromAxisAngle(d,-0.35*lado):VectorToWorldSpace(k) end)
			local b0=math.atan2(fm.Z,fm.X) for i,g in {0.75,-0.8,1.9,-2.0} do task.delay(0.1+i*0.12,function() if not pose then local q=b0+g s:Tromba(meio+V(math.cos(q),0,math.sin(q))*(RM+5),24+(i%2)*7,2.2,9+(i%2)*2) end end) end X.Som("SplashG",{tom=0.6,vol=1.3}) som("Subida2",{vol=0.9,ini=10}) end},
		{16.5,function() s.bocaA=0.7 X.Som("Rugido",{tom=0.3,vol=1.7,fixo=true}) X.Som("Rugido",{tom=0.22,vol=1.3,fixo=true}) X.Som("Grave",{vol=1.2}) K.Tremer(0.6) E.Vibrar("GameplayExplosion") end},
		{17.4,function() s.bocaA=0.05 end},
		-- FASE 4: mergulho, silêncio, ruptura
		{18,function() for _,q in s.trombas do q.b:Destroy() end table.clear(s.trombas) s:Sumir() s:Fecha() para(0.25) X.Som("SplashG",{tom=0.7,vol=0.9,dur=1}) r.anim="Mythic_Awe" r.esforco=0 end},
		{18.3,function() X.Silencio(0,0.1) tw(cc,0.4,{Brightness=-0.07,Saturation=-0.25,Contrast=0.1}) end},
		{19.28,function() segue=EX+UP*4 s.molha=1.6 s.corta=true s.bocaA=0.35 s:Rota(s:Salto(lado,46,43),64,3) X.Silencio(0.45,0.1) X.Som("Epico",{fixo=true,vol=1,ini=M.InicioMusica or 0,dur=44,some=22}) X.Som("SplashG",{tom=0.45,vol=2.2}) X.Som("Grave",{vol=2,fixo=true}) X.Som("Impacto2",{tom=0.5,vol=1.6}) K.Tremer(1) E.Vibrar("GameplayExplosion") tw(cc,0.2,{Brightness=-0.01,Saturation=0.08,Contrast=0.2})
			s:Explode(EX,52,46,2.1) s:Vaga(EX,14,90,2.8,10) end},
		{19.6,function() s:Explode(EX+Rm*lado*5,34,38,1.7) X.Faiscas(EX+UP*14,cor,cor:Lerp(W3,0.6),80,44,14) X.Som("Rugido",{tom=0.42,vol=2.4,fixo=true}) X.Som("Rugido",{tom=0.3,vol=2,fixo=true}) s.bocaA=0.75 end},
		{20.75,function() s.ritmo=0.16 s.raiosP=meio+UP*22 s.raiosA=0.4 U.Clarao(0.6,0.35,cor:Lerp(W3,0.35)) U.NomeTela(o.nome,o.epiteto and "“"..o.epiteto.."”" or nil,cor,cor2,1.75) X.Som("Grave",{vol=1.9,fixo=true}) X.Som("Raio",{vol=1.1}) K.Tremer(0.6) U.Linhas(0.3,0.7,cor:Lerp(W3,0.6)) E.Vibrar("GameplayExplosion") end},
		{22.65,function() s.ritmo=1.25 s.raiosA=0 s.bocaA=0.1 X.Som("Lance",{tom=0.4,vol=2.2}) end},
		{23.05,function() local c=meio+Rm*lado*44 s:Explode(c,40,44,1.6) s:Vaga(c,12,90,2,9) X.Som("SplashG",{tom=0.5,vol=2.2}) X.Som("Grave",{vol=1.3}) K.Tremer(0.9) E.Vibrar("GameplayExplosion") end},
		{M.Pose,poseFinal},
	}
	local painel={
		{0.8,function() U.Linha("Topo","CAPTURA MÍTICA") X.Notas({0,7,12},0.08,0.4) end},
		{1.4,function() U.Linha("Nome",o.nome) X.Som("Grave",{vol=0.8,dur=4}) X.Notas({12,19,24},0.06,0.5) K.Tremer(0.3) E.Vibrar("GameplayCollision") end},
		{2.2,function() U.Linha("Tamanho",nil,{o.metros,2," m"}) X.Notas({16},0,0.45) end},
		{2.9,function() U.Linha("Peso",nil,{o.kg,1," kg"}) X.Notas({19},0,0.45) end},
		{3.7,function() if o.chance then U.Linha("Chance",o.chance) X.Notas({24,31},0.06,0.5) X.Som("Grave",{vol=0.6,dur=4}) K.Tremer(0.2) end end},
		{4.6,function() s.festa=1 if rec and rec.global then U.Linha("Global","NOVO RECORDE GLOBAL") X.Som("Grave",{vol=0.8,dur=4}) X.Notas({12,16,19,24,28,31},0.06,0.5) K.Tremer(0.4) U.Clarao(0.22,0.4,Color3.fromRGB(255,230,160)) end end},
		-- só depois as recompensas
		{6.0,function() U.Linha("Valor",nil,{o.valor,0," moedas no mercado"}) X.Notas({24},0,0.4) end},
		{6.6,function() if o.novo or o.recorde then U.Linha("Pessoal",o.novo and "NOVO NA FISHDEX" or "NOVO RECORDE PESSOAL") X.Notas({24,28},0.07,0.4) end end},
		{7.1,function() if rec and rec.pos then U.Linha("Ranking","Ranking mundial: "..rec.pos.."º lugar") X.Notas({19},0,0.3) end end},
	}
	local function rodaErro(fn,...) local ok,e=pcall(fn,...) if not ok then warn("[Mítico]",e) end end
	local ie,ip=1,1 local toque=0 local cT={} local function press() toque=os.clock() end local function solta() toque=0 end
	cT[1]=E.Apertou:Connect(press) cT[2]=E.Soltou:Connect(solta) cT[3]=UIS.InputBegan:Connect(function(i,g) if i.UserInputType==Enum.UserInputType.Touch and not g then press() end end) cT[4]=UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then solta() end end) cT[5]=U.Foto:Connect(function() task.spawn(U.SalvarCartao) end)
	local pronta=false local tFim M.AoRecorde=function(d) rec=d end
	-- o peixe arrasta o pescador: até 3 passos, se houver chão na frente
	local ini=hrp.Position local foi=0 local passoMax=0 if not sent then for q=0.5,3.4,0.5 do local h=workspace:Raycast(ini+f*(q+0.8),V(0,-5,0),rp) if h and math.abs(h.Position.Y-(ini.Y-3))<2.2 and vao(ini,ini+f*(q+0.4),0.7) then passoMax=q else break end end end
	while vivo() do
		local dt=math.min(Run.RenderStepped:Wait(),0.1) t+=dt if pose then tp+=dt end
		while ie<=#ev and t>=ev[ie][1] do rodaErro(ev[ie][2]) ie+=1 end
		if not pose then
			local k=sm(lin(t,6,9.6)) if t<6 then s.raio=10*sm(lin(t,1.6,5.4))+0.4*math.sin(t*2.4)*lin(t,3,5) s.prof=13 s.abC=agua else s.raio=10+(RM-10)*k s.prof=13+13*k s.abC=agua:Lerp(meio,sm(lin(t,6,8.8))) end if s.fechado then s.raio=0 end
			s.mar=sm(lin(t,0.5,2.2)) s.negroA=0.6*sm(lin(t,1.8,3))*(1-sm(lin(t,7,9))) s.boiaK=lin(t,6.4,10) s.luz=t<18 and sm(lin(t,6.3,10)) or (t<19.25 and 0.12 or 0.9) s.feixe=sm(lin(t,8,11))*0.7+sm(lin(t,15.6,16.6))*0.3 s.aur=sm(lin(t,8.5,12))*(t<19.25 and 0.8 or 1) s.lua=sm(lin(t,8,13)) s.refl=0.7*sm(lin(t,12.5,14)) s.refl0=t<18 and (P0-meio).Magnitude+RM+14 or 22
			s.tremeA=t<6 and 0.25+0.55*lin(t,1,5) or (t<12 and 0.35 or (t<15.2 and 0.2 or (t<18 and 0.7*(1-lin(t,15.2,17)) or (t>19.25 and 0.8*(1-lin(t,19.25,21)) or 0)))) s.balanco=(s.bal==1 and 1 or 0)*7*math.sin((t-15.25)*7)*math.exp(-(t-15.25)*1.4)
			if s.rasgo then s.tr_=(s.tr_ or 0)-dt if s.tr_<=0 then s.tr_=0.07 local p=s.H-s.frente*10 for _,q in {-1,1} do X.Splash(V(p.X,0,p.Z)+s.R*q*2.4,2.2+math.random()*1.6,9) end X.Splash(V(p.X,0,p.Z)-s.frente*22,3,8) end end
			if t>2.3 and t<6 and math.random()<dt*12 then local g=math.random()*6.28 X.Bolhas(agua+V(math.cos(g),0,math.sin(g))*(s.raio+2+math.random()*3),5) end
			if t<6 then hk.pos=V(agua.X,-0.2-5*sm(lin(t,2.5,5)),agua.Z) end
			local alvo=math.min(puxado/3*3.2,passoMax) if foi<alvo-0.01 then foi=math.min(alvo,foi+dt*(3.4+3*(alvo-foi))) hrp.CFrame=hrp.CFrame.Rotation+ini+f*foi P0=hrp.Position end
		end
		rodaErro(s.Step,s,dt)
		r.tensao=(t<12) and 1.05 or 0.3 r.curva=(pose and 0.12) or (t<12 and 1.08+0.06*math.sin(t*9)) or (t<18 and 0.7) or 0.05 r.alvo=(pose and P0-vd*20+UP*4) or (t>19.25 and s.H) or (t>12 and t<13.9 and s.H+UP*6) or (t<6 and agua or meio)
		if t<12 then hk.tensao=1 hk.frouxa=0 elseif t>18 and not pose and not hk.oculto then hk:Visivel(false) end
		if virar and not sent then hrp.CFrame=hrp.CFrame:Lerp(CFrame.lookAt(hrp.Position,hrp.Position+virar),math.min(1,dt*(pose and 30 or 9))) elseif sent then local l=hrp.CFrame:VectorToObjectSpace(virar) r.yawOff+=(math.clamp(math.atan2(-l.X,-l.Z),-1.5,1.5)-r.yawOff)*math.min(1,dt*7) end
		if t<6 then K.tr=math.max(K.tr,0.1+0.08*lin(t,1,5)) elseif t<12 then K.tr=math.max(K.tr,0.12) elseif t>15.7 and t<18 then K.tr=math.max(K.tr,0.16) end
		if pose then
			while ip<=#painel and tp>=painel[ip][1] do rodaErro(painel[ip][2]) ip+=1 end
			if tp>7.2 and rec then if rec.global and not U.G.MythicPresentation.Painel.Global.Visible then rodaErro(painel[6][2]) end if rec.pos and not U.G.MythicPresentation.Painel.Ranking.Visible then rodaErro(painel[9][2]) end end
			if tp>7.6 and not pronta then pronta=true toque=0 tFim=os.clock() U.ContinuarMitico(true) end
			if pronta and (toque>tFim+0.15 or os.clock()-tFim>14) then break end
			if tp>1.2 and not pronta and toque>0 and os.clock()-toque>0.12 then toque=0 tp=math.max(tp,painel[math.min(ip,#painel)][1]) end
		else
			if t>=10 then local g=toque>0 and (os.clock()-toque)/0.7 or 0 U.Pular(true,g) if g>=1 then toque=0 U.Pular(false) t=M.Pose while ie<#ev do ie+=1 end Ceu.vel=2 Ceu.alvo=1 s.aur=1 para() if not s.fechado then X.Som("Epico",{fixo=true,vol=1,dur=40,some=14}) end end end
			if t>=M.Pose-1 then U.Pular(false) end
		end
	end
	-- ---------- volta ao jogo ----------
	fim=true r.curva=nil M.AoRecorde=nil para(0.3) for _,c in cT do c:Disconnect() end r.esforco=0 X.Silencio(1,1.5) volta() U.Mitico(false) U.Barras(false,0.45) U.Clarao(0.5,0.45,cor:Lerp(W3,0.75)) U.G.Teste.Visible=pt K.Sair(0.8) K.FOV(70)
	tw(cc,0.6,{Brightness=0,Contrast=0,Saturation=0,TintColor=W3}) game:GetService("Debris"):AddItem(cc,0.7) s:Fim() pronto()
end

-- ===================== RESUMO PARA QUEM ESTÁ PERTO =====================
local perto=false
function M.Perto(d)
	if perto or Ceu.tema and Ceu.alvo>0 then return end perto=true rp.FilterDescendantsInstances={X.Pasta} ra.FilterDescendantsInstances={X.Pasta}
	local eu=Pls.LocalPlayer.Character local pos=eu and eu:GetPivot().Position or d.origem local vez=M.vez local fm=flat(d.centro-d.origem) local s=M.Palco(d.tema or "Mare",d.modelo,d.centro,fm,true,pos) Ceu.alvo=0.8 Ceu.vel=0.1 local lado=1 local t,ie=0,1 local R=s.R
	local ev={{2,function() X.Som("Drone",{pos=s.M,vol=1,dur=9}) X.Onda(s.M,60,2.6,1.6) end},{6.9,function() s:Vaga(s.M,28,90,3.6,4) X.Som("SplashG",{pos=s.M,tom=0.6}) end},{8.3,function() s:Vaga(s.M,34,100,4,5) K.Tremer(0.2) end},
		{9.7,function() s:Vulto(true) s:Rota(trilho(function(x) return s.M+R*x+UP*-14 end,-110,140,50),80,0) end},{12.4,function() s:Vulto(false) s:Rota(trilho(function(g) return s.M+V(math.cos(g),0,math.sin(g))*15-UP*13 end,0,16,120),34,0) end},{15.8,function() for i=0,3 do s:Tromba(s.M+V(math.cos(i*1.57+0.6),0,math.sin(i*1.57+0.6))*30,22,2.2,8) end X.Som("Rugido",{pos=s.M,tom=0.3,vol=2}) end},
		{18,function() s:Sumir() s:Fecha() end},{19.25,function() s.molha=1 s.corta=true s:Rota(s:Salto(lado,42,36),56,3) local e=s.M-R*36 s:Explode(e,40,38,2) s:Vaga(e,12,80,2.8,7) X.Som("SplashG",{pos=e,tom=0.5,vol=2}) X.Som("Rugido",{pos=s.M,tom=0.38,vol=2.4}) K.Tremer(0.4) end},{23.2,function() local e=s.M+R*40 s:Explode(e,30,34,1.6) s:Vaga(e,10,70,2.2,6) end},{24.3,function() s:Sumir() end}}
	while t<27 and vez==M.vez do local dt=math.min(Run.RenderStepped:Wait(),0.1) t+=dt while ie<=#ev and t>=ev[ie][1] do pcall(ev[ie][2]) ie+=1 end
		local g=sm(lin(t,2.5,9)) local f=1-sm(lin(t,24,27)) if not s.fechado then s.raio=26*g end s.prof=22 s.mar=lin(t,1,3)*f s.boiaK=lin(t,5,9) s.luz=g*0.7*f s.aur=g*0.6*f s.lua=sm(lin(t,8,13))*f s.refl=0 s.feixe=0.6*g if t>24 then Ceu.alvo=0 Ceu.vel=0.35 end pcall(s.Step,s,dt) end
	if vez~=M.vez then local a,b=Ceu.tema,Ceu.alvo Ceu.tema=nil s:Fim() Ceu.tema=a Ceu.alvo=b else s:Fim() end perto=false
end
return M
