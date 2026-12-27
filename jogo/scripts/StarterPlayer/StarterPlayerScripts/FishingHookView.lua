-- FishingHookView: linha (Beam), anzol, boia e sombra do peixe de um pescador.
local RS=game:GetService("ReplicatedStorage") local X=require(script.Parent:WaitForChild("FishingVFXController"))
local C=require(RS.Shared.FishingConfig) local T=require(RS.Shared.Modules.Trajectory) local FA=require(RS.Shared.Modules.FishAnimator) local D=require(RS.Shared.FishDatabase)
local H={} H.__index=H local V=Vector3.new local Y=0.46
local function solta(m) for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.CanCollide=false d.CanQuery=false d.CanTouch=false end end end
function H.new()
	local s=setmetatable({modo="doca",t=0,pos=V(0,0,0),vel=V(0,0,0),dy=0,vy=0,tensao=0,frouxa=0.5,rot=CFrame.identity,vis=1,af=0},H)
	local m=RS.Assets.FishingGear.HookRoot:Clone() solta(m)
	local b=RS.Assets.FishingGear.Baits:FindFirstChild("Bait_Worm") local isca=b and b:FindFirstChild("Isca",true)
	if isca then local i=isca:Clone() for _,q in i:GetChildren() do q:Destroy() end i.Name="BaitModel" i.Anchored=false i.Massless=true i.Size*=0.62 i.CFrame=CFrame.new(0,-1.72,0.02) i.CanCollide=false i.CanQuery=false i.Parent=m local w=Instance.new("Weld") w.Part0=m.PrimaryPart w.Part1=i w.C0=m.PrimaryPart.CFrame:ToObjectSpace(i.CFrame) w.Parent=i end
	m.Parent=X.Pasta s.m=m s.trail=m.PrimaryPart.Trail
	local p=X.Base(V(0,0,0)) s.p=p s.a=Instance.new("Attachment") s.a.Parent=p s.b=Instance.new("Attachment") s.b.Parent=p
	local l=Instance.new("Beam") l.Width0=0.06 l.Width1=0.085 l.FaceCamera=true l.LightInfluence=0.35 l.LightEmission=0.35 l.Segments=22 l.Transparency=NumberSequence.new(0.08) l.Color=ColorSequence.new(Color3.fromRGB(245,250,255)) l.Attachment0=s.a l.Attachment1=s.b l.Parent=p s.l=l
	return s
end
-- cada vara tem a sua linha: clara, azul, violeta...
function H:Vara(id) local v=require(RS.Shared.LojaConfig).Vara[id] local c=v and v.Linha if not c then return end self.cor=Color3.fromRGB(c[1],c[2],c[3]) self.r=nil local tr=self.trail if tr and v.Forca>=25 then tr.Color=ColorSequence.new(self.cor) tr.LightEmission=v.Forca>=45 and 1 or 0.5 tr.Lifetime=0.3+v.Forca*0.004 end self.l.LightEmission=v.Forca>=45 and 0.9 or 0.35 self.l.LightInfluence=v.Forca>=45 and 0 or 0.35 end
function H:Voar(o,v,tempo,ponto,agua,fim) self.modo="voo" self.t=0 self.o=o self.v=v self.dur=tempo self.fimP=ponto self.agua=agua self.fim=fim self.de=self.pos self.trail.Enabled=true end
function H:Pousar(p) self.modo="agua" self.t=0 self.base=V(p.X,Y,p.Z) self.vy=-7 self.dy=0 self.trail.Enabled=false self.dx=V(0,0,0) self.vx=V(0,0,0) end
function H:Beliscar(f) self.vy=-(3.6+f) local a=math.random()*6.28 self.vx=(self.vx or V(0,0,0))+V(math.cos(a),0,math.sin(a))*(2.2+f) end
function H:Afundar(lado) self.modo="fundo" self.t=0 self.lado=lado or 0 end
function H:Lutar(modelo,metros,char) self.modo="luta" self.t=0 self.prog=0 self.ld=0 self.pux=false self:Sombra(modelo,metros) self.char=char end
function H:Sombra(modelo,metros)
	self:SemSombra() local src=modelo and RS.Assets.Fish:FindFirstChild(modelo,true) if not src then return end
	local m=src:Clone() solta(m) local _,e=m:GetBoundingBox() m:ScaleTo(D.Tela(metros or 0.5)*1.05/math.max(e.X,e.Y,e.Z))
	for _,d in m:GetDescendants() do if d:IsA("MeshPart") then if d.Name~="Brilho" then d.TextureID="" d.Color=Color3.fromRGB(12,44,74) d.Material=Enum.Material.SmoothPlastic end d.Transparency=0.22 d.CastShadow=false end end
	m.Parent=X.Pasta self.so=m self.sa=FA.new(m) self.sa:Play("Struggle") self.sd=V(0,0,1)
end
function H:SemSombra() if self.so then self.so:Destroy() self.sa:Destroy() self.so=nil self.sa=nil end end
-- o peixe foge: a sombra corre para longe e some
function H:Fugir() local so,sa=self.so,self.sa if not so then return end self.so=nil self.sa=nil sa:Play("Escape") local p,d=so:GetPivot(),self.dirFuga or V(1,0,0)
	task.spawn(function() local t=0 while t<0.9 do local dt=task.wait() t+=dt sa:Step(dt) so:PivotTo(CFrame.lookAt(p.Position+d*(t*t*34+t*8)-V(0,t*3,0),p.Position+d*400-V(0,20,0))) for _,x in so:GetDescendants() do if x:IsA("MeshPart") then x.Transparency=0.22+t*0.85 end end end so:Destroy() sa:Destroy() end) end
function H:Recolher(dur,fim) if self.modo=="doca" then return end self.modo="volta" self.t=0 self.dur=dur or 0.5 self.de=self.pos self.fim=fim self.trail.Enabled=false end
function H:Doca() self.modo="doca" self.trail.Enabled=false self:SemSombra() end
function H:Visivel(b) self.oculto=not b for _,d in self.m:GetDescendants() do if d:IsA("MeshPart") then d.LocalTransparencyModifier=b and 0 or 1 end end self.l.Enabled=b end
function H:Step(dt,tip,frente)
	self.t+=dt local t=self.t self.af+=dt local prev=self.pos local modo=self.modo local fr=0.5
	if modo=="doca" then
		local alvo=tip-V(0,1.55,0) self.vel+=((alvo-self.pos)*90-self.vel*9)*dt self.pos+=self.vel*dt local d=self.pos-tip if d.Magnitude>1.7 or d.Magnitude<0.9 then self.pos=tip+(d.Magnitude>0.01 and d.Unit or -Vector3.yAxis)*math.clamp(d.Magnitude,0.9,1.7) end
		if (self.pos-alvo).Magnitude>6 then self.pos=alvo self.vel=V(0,0,0) end
		self.rot=CFrame.fromMatrix(Vector3.zero,(tip-self.pos).Unit:Cross(V(0,0,1)).Unit,(tip-self.pos).Unit) fr=0
	elseif modo=="voo" then
		local a=math.min(t,self.dur) local q=T.Em(self.o,self.v,a) self.pos=self.de:Lerp(q,math.min(1,t/0.14)) local d=self.pos-prev if d.Magnitude>0.02 then self.rot=self.rot:Lerp(CFrame.fromMatrix(Vector3.zero,(-d.Unit):Cross(V(0,0.01,1)).Unit,-d.Unit),math.min(1,dt*14)) end
		fr=0.12+0.1*math.sin(t*9)
		if t>=self.dur then self.pos=self.fimP if self.agua then self:Pousar(self.fimP) else self.modo="parado" self.trail.Enabled=false end local f=self.fim self.fim=nil if f then f() end end
	elseif modo=="agua" then
		self.vy+=(-self.dy*95-self.vy*5.2)*dt self.dy+=self.vy*dt self.vx+=(-self.dx*60-self.vx*5)*dt self.dx+=self.vx*dt
		local b=self.base self.pos=b+self.dx+V(math.sin(t*0.7)*0.12,math.sin(t*1.9)*0.09+math.sin(t*3.3)*0.03+math.max(self.dy,-1.5),math.cos(t*0.6)*0.12)
		self.rot=CFrame.Angles(math.sin(t*1.7)*0.12+self.dx.Z*0.5,0,math.cos(t*1.4)*0.12-self.dx.X*0.5) fr=0.62+math.sin(t*0.9)*0.08
	elseif modo=="fundo" or modo=="luta" then
		local L=frente and V(-frente.Z,0,frente.X) or V(1,0,0) local alvo
		if modo=="fundo" then alvo=self.base+L*self.lado*2.6*math.min(1,t*4)-V(0,1.7,0)
		else
			self.ld+=((self.ladoAlvo or 0)-self.ld)*math.min(1,dt*3.5) local c=self.centro or self.base local perto=c+(self.base-c).Unit*8.5 perto=V(perto.X,Y,perto.Z)
			local k=(self.prog or 0)/100 k=k*k*0.35+k*0.55 local amp=5+3*(self.tier or 1)*0.4
			alvo=self.base:Lerp(perto,k)+L*self.ld*amp+(frente or V(0,0,0))*(self.pux and 2.4 or 0)+V(math.sin(t*3.1)*0.4,-0.95+math.sin(t*2.3)*0.22,math.cos(t*2.7)*0.4)
		end
		self.pos=self.pos:Lerp(alvo,math.min(1,dt*(modo=="fundo" and 13 or 6))) self.rot=CFrame.Angles(0.5,0,self.ld and self.ld*0.5 or 0) fr=0.5*(1-math.min(1,self.tensao*1.9))
		if self.so then
			local d=self.pos-prev d=V(d.X,0,d.Z) if d.Magnitude>0.004 then self.sd=self.sd:Lerp(d.Unit,math.min(1,dt*5)) end local sd=self.sd.Magnitude>0.05 and self.sd.Unit or V(0,0,1) self.dirFuga=sd
			self.sa:Step(dt) self.so:PivotTo(CFrame.lookAt(V(self.pos.X,-0.75,self.pos.Z)-sd*0.8,V(self.pos.X,-0.75,self.pos.Z)+sd*4)*CFrame.Angles(0,0,math.sin(t*7)*0.25*(self.pux and 1.4 or 0.6)))
		end
		self.vel=(self.pos-prev)/math.max(dt,1e-3)
	elseif modo=="volta" then
		local a=math.min(1,t/self.dur) local e=a*a*(3-2*a) self.pos=self.de:Lerp(tip-V(0,1.5,0),e)+V(0,math.sin(a*math.pi)*3.2,0) self.rot=CFrame.Angles(t*13,0,t*9) fr=0.15
		if a>=1 then self:Doca() self.vel=V(0,0,0) local f=self.fim self.fim=nil if f then f() end end
	end
	-- a boia cresce um pouco na água para ser vista de longe no celular
	local ea=(modo=="agua" or modo=="voo") and 1.9 or 1 self.esc=(self.esc or 1)+(ea-(self.esc or 1))*math.min(1,dt*8) if math.abs(self.esc-(self.escA or 1))>0.02 then self.escA=self.esc self.m:ScaleTo(self.esc) end
	self.m:PivotTo(CFrame.new(self.pos)*self.rot)
	-- linha
	local A,B=tip,(CFrame.new(self.pos)*self.rot*CFrame.new(0,1.2*(self.esc or 1),0)).Position if modo=="luta" or modo=="fundo" then B=self.pos end
	self.frouxa+=(fr-self.frouxa)*math.min(1,dt*7) local d=B-A local len=d.Magnitude if len>0.05 then
		local u=d.Unit local down=-Vector3.yAxis*self.frouxa local vib=self.tensao>0.7 and V(math.noise(self.af*38)*0.03,math.noise(self.af*41,3)*0.05,0)*(self.tensao-0.6) or V(0,0,0)
		local x0,x1=(u+down+vib),(u-down-vib) local function q(x) x=x.Unit local z=math.abs(x.Y)>0.98 and V(1,0,0) or Vector3.yAxis return CFrame.fromMatrix(Vector3.zero,x,x:Cross(z).Unit) end
		self.a.WorldCFrame=q(x0)+A self.b.WorldCFrame=q(x1)+B self.l.CurveSize0=len*0.33*x0.Magnitude self.l.CurveSize1=len*0.33*x1.Magnitude
	end
	local r=math.clamp((self.tensao-0.6)/0.35,0,1) if self.modo~="luta" then r=0 end if r~=self.r then self.r=r self.l.Color=ColorSequence.new((self.cor or Color3.fromRGB(245,250,255)):Lerp(Color3.fromRGB(255,84,70),r)) self.l.Width1=0.085+r*0.05 end
end
function H:Destroy() self:SemSombra() self.m:Destroy() self.p:Destroy() end
return H
