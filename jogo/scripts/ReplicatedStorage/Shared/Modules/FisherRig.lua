-- FisherRig: anima o pescador por conta (mola + IK de dois ossos) escrevendo em joint.Transform.
-- Funciona com Motor6D e com AnimationConstraint (avatar novo). Um por personagem, só no cliente.
-- Animações: Hold, Aim, CastRod, Wait, Hookset, FishingFight_(Light|Medium|Heavy|Legendary|Mythic), LineBreak, ReelBack, Catch.
-- Uso: rig.anim="Aim"; rig.tensao=0..1; rig.hold; rig.puxando; rig.lado; rig.tier; rig.alvo=Vector3; rig:PreSim(dt); rig:Render(dt)
local RS=game:GetService("ReplicatedStorage") local RodRig=require(script.Parent.RodRig)
local F={} F.__index=F
local V,CF,A=Vector3.new,CFrame.new,CFrame.Angles local rad=math.rad
F.Luta={"FishingFight_Light","FishingFight_Light","FishingFight_Medium","FishingFight_Heavy","FishingFight_Legendary","FishingFight_Mythic"}
local INT={0.42,0.52,0.68,0.88,1.05,1.18}
local NOMES={"Root","Waist","Neck","RightShoulder","RightElbow","RightWrist","LeftShoulder","LeftElbow","LeftWrist","RightHip","RightKnee","RightAnkle","LeftHip","LeftKnee","LeftAnkle"}
-- gx,gy,gz: mão direita em relação ao corpo; pit/yaw: vara; lean(+frente) twist side cr(agachar) dz st(base das pernas) wl(mão esquerda) wb(corpo travado)
local BASE={gx=0.85,gy=-0.25,gz=-1.05,pit=66,yaw=4,lean=0,twist=0,side=0,cr=0,dz=0,st=0,wl=0,wb=0,wa=1,hx=0,hy=0,hz=0,wh=0}
local POSE={
	Hold={},
	Aim={gx=0.95,gy=1.35,gz=0.15,pit=132,yaw=-6,lean=-9,twist=-24,st=0.5,cr=0.12,wl=0,wb=1},
	CastRod={gx=0.35,gy=0.75,gz=-1.85,pit=22,yaw=0,lean=19,twist=16,st=0.7,cr=0.2,dz=-0.25,wl=0,wb=1},
	Wait={gx=0.75,gy=-0.15,gz=-1.15,pit=38,yaw=13,lean=2,twist=-6,st=0.28,cr=0.05,wl=1,wb=1},
	Nibble={gx=0.7,gy=-0.05,gz=-1.2,pit=31,yaw=11,lean=9,twist=-6,st=0.45,cr=0.22,wl=1,wb=1},
	Hookset={gx=0.5,gy=0.75,gz=-0.55,pit=104,yaw=0,lean=-19,twist=-8,st=0.85,cr=0.3,dz=0.35,wl=1,wb=1},
	LineBreak={gx=0.8,gy=0.95,gz=-0.4,pit=112,yaw=-14,lean=-27,twist=-14,side=-6,st=1,cr=0.35,dz=0.6,wl=0,wb=1},
	ReelBack={gx=0.55,gy=0.1,gz=-1.1,pit=62,lean=-5,twist=-4,st=0.35,cr=0.08,wl=1,wb=1},
	CatchS={gx=1.05,gy=-0.45,gz=-0.55,pit=80,yaw=16,lean=-4,twist=12,st=0.25,wl=0,wb=1,wh=1,hx=-1.75,hy=0.45,hz=-1.15},
	CatchM={gx=0.95,gy=-0.4,gz=-1.5,pit=80,lean=-11,st=0.5,cr=0.12,dz=0.1,wl=0,wb=1,wh=2,hx=-0.95,hy=-0.4,hz=-1.5},
	CatchG={gx=0.9,gy=2.45,gz=-0.2,pit=80,lean=-5,st=0.75,cr=0.2,wl=0,wb=1,wh=2,hx=-0.9,hy=2.45,hz=-0.2},
}
-- animações da captura mítica
POSE.Mythic_HoldLine={gx=0.42,gy=0.35,gz=-0.95,pit=74,lean=-31,twist=-6,side=-4,st=1.15,cr=0.62,dz=0.45,wl=1,wb=1}
POSE.Mythic_Stagger={gx=0.35,gy=0.35,gz=-2.0,pit=14,lean=36,twist=14,side=7,st=1.0,cr=0.35,dz=-0.85,wl=1,wb=1}
POSE.Mythic_FinalPull={gx=0.5,gy=0.95,gz=-0.45,pit=112,lean=-38,twist=-12,side=-5,st=1.2,cr=0.55,dz=0.7,wl=1,wb=1}
POSE.Mythic_Awe={gx=1.05,gy=-0.45,gz=-0.8,pit=40,yaw=34,lean=-15,twist=8,side=2,st=0.8,cr=0.12,dz=0.35,wl=0.4,wb=1}
POSE.Mythic_VictoryReveal={gx=0.9,gy=0.2,gz=-0.9,pit=80,lean=10,st=0.9,cr=0.75,wl=0,wb=1,wh=2,hx=-0.9,hy=0.2,hz=-0.9}
POSE.Mythic_ShowcasePose={gx=0.9,gy=2.5,gz=-0.15,pit=80,lean=-10,st=0.95,cr=0.1,dz=0.05,wl=0,wb=1,wh=2,hx=-0.9,hy=2.5,hz=-0.15}
POSE.Mythic_Legend={gx=1.05,gy=1.7,gz=-0.45,pit=106,yaw=-6,lean=-9,twist=8,side=-2,st=1.0,cr=0.06,wl=0,wb=1,wh=1,hx=-1.15,hy=-0.55,hz=-0.1}
local function junta(char,n) for _,d in char:GetDescendants() do if d.Name==n and (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) then return d end end end
function F.new(char)
	local s=setmetatable({char=char,anim="Hold",tensao=0,hold=false,puxando=false,lado=0,tier=1,alvo=nil,yawOff=0,p={},v={},t=math.random()*9,manivela=0,J={},peso=0,comp=2,altura=1},F)
	s.hum=char:WaitForChild("Humanoid",10) s.hrp=char:WaitForChild("HumanoidRootPart",10)
	for k,x in BASE do s.p[k]=x s.v[k]=0 end
	s:Juntas() return s
end
function F:Juntas()
	self.J={} self.ok=true
	for _,n in NOMES do local j=junta(self.char,n)
		if not j then self.ok=false else
			local c0,c1 if j:IsA("Motor6D") then c0,c1=j.C0,j.C1 elseif j.Attachment0 and j.Attachment1 then c0,c1=j.Attachment0.CFrame,j.Attachment1.CFrame else self.ok=false end
			self.J[n]={j=j,c0=c0,c1=c1} end end
	local g=self.char:FindFirstChild("RightGripAttachment",true) self.gr=g and g.CFrame or CF(0,-0.15,0)*A(-math.pi/2,0,0)
	self.k=self.hrp and self.hrp.Size.Y/2 or 1
end
-- vara: modelo local preso ao corpo
function F:Vara(nome)
	if self.nome==nome and (nome==nil or self.modelo and self.modelo.Parent) then return end
	if self.modelo then self.modelo:Destroy() end self.modelo=nil self.rod=nil self.nome=nome self.peso=0
	local src=nome and RS.Assets.FishingGear.Rods:FindFirstChild(nome) if not src then return end
	local m=src:Clone() m:SetAttribute("Id",nome) m.Name="VaraVisual" for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.Anchored=false d.CanCollide=false d.CanQuery=false d.CanTouch=false d.Massless=true end end
	self.rod=RodRig.new(m)
	local w=Instance.new("Motor6D") w.Name="RodJoint" w.Part0=self.hrp w.Part1=m.PrimaryPart w.C0=CF(0.8,-0.2,-1) w.C1=CFrame.identity w.Parent=m.PrimaryPart
	self.motor=w self.modelo=m m.Parent=self.char
end
function F:Tranco(k,x) self.v[k]+=x end
function F:VaraVisivel(b) if self.rod and self.rod.fx then self.rod.fx.oculto=not b end if self.modelo then for _,d in self.modelo:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=b and 0 or 1 end end end end
function F:Tip() return self.rod and self.rod:Tip() end
function F:Pegada() -- onde o peixe fica na pose de captura (mundo)
	local b=self.hrp.CFrame*A(0,self.yawOff,0) local k,p=self.k,self.p local h=self.altura
	local giro=self.chato and A(-0.95,0,0) or CFrame.identity
	if self.mL and self.mR and (self.anim=="Catch" or self.anim:sub(1,6)=="Mythic") and self.p.wh>0.6 then -- segue as mãos de verdade (braço curto não deixa o peixe flutuar)
		local c=self.comp<3.2 and self.mL+V(-0.45,0.25+h*0.32,-0.35) or (self.mL+self.mR)/2+V(0,(self.chato and (self.noPeito and 0.35 or self.comp*0.3) or 0.1+h*(0.32+0.2*math.clamp((h-1.4)/2,0,1))),self.noPeito and -0.3 or 0) if self.comp>=3.2 then local hd=self.char:FindFirstChild("Head") if hd then local topo=self.hrp.CFrame:PointToObjectSpace(hd.Position).Y+hd.Size.Y*0.5+0.35+h*(self.chato and 0.1 or 0.24) c=V(c.X,math.clamp(topo,c.Y,c.Y+1.5),c.Z) end end return CFrame.new(self.hrp.CFrame*c)*b.Rotation*giro end
	if self.comp<3.2 then return b*CF(p.hx*k,p.hy*k+0.28+h*0.42,p.hz*k-0.1) end
	return b*CF(0,p.hy*k+0.2+h*0.42,p.hz*k-(self.noPeito and 0.25 or 0))*giro
end
local function membro(S,c1a,c0b,c1b,c0c,alvo,polo,sinal)
	local ra=c1a.Position local u=c0b.Position-ra local l=c0c.Position-c1b.Position local a,b=u.Magnitude,l.Magnitude
	local d=alvo-S local m=math.clamp(d.Magnitude,math.abs(a-b)+0.05,(a+b)*0.995) local dir=d.Magnitude>0.01 and d.Unit or -Vector3.yAxis
	local x=(a*a-b*b+m*m)/(2*m) local h=math.sqrt(math.max(a*a-x*x,0))
	local pp=polo-dir*polo:Dot(dir) pp=pp.Magnitude>0.01 and pp.Unit or dir:Cross(Vector3.xAxis).Unit
	local E=S+dir*x+pp*h local T=S+dir*m
	local ud,ld=(E-S).Unit,(T-E).Unit local eixo=ud:Cross(ld)*sinal if eixo.Magnitude<0.02 then eixo=pp:Cross(dir)*-sinal end eixo=eixo.Unit
	local function quadro(o,yw,xl,yl) -- gira o osso: eixo local yl vira yw, X local vira eixo
		local ML=CFrame.fromMatrix(Vector3.zero,(xl-yl*xl:Dot(yl)).Unit,yl) local MW=CFrame.fromMatrix(Vector3.zero,(eixo-yw*eixo:Dot(yw)).Unit,yw) return MW*ML:Inverse() end
	local RU=quadro(S,-ud,Vector3.xAxis,-u.Unit) local RL=quadro(E,-ld,Vector3.xAxis,-l.Unit)
	return RU+(S-RU*ra),RL+(E-RL*c1b.Position)
end
local function maoRot(z,d) d=d-z*d:Dot(z) d=d.Magnitude>0.05 and d.Unit or z:Cross(Vector3.xAxis).Unit local y=-d return CFrame.fromMatrix(Vector3.zero,y:Cross(-z),y,-z) end
function F:Alvos(dt)
	local t=self.t local a=self.anim local I=INT[self.tier] or 0.5 local q=table.clone(BASE)
	local ten=self.tensao local rig=70
	if a:sub(1,12)=="FishingFight" then
		local h=self.hold and 1 or 0 local pu=self.puxando and 1 or 0
		local onda=math.sin(t*(3.1-I*0.7)) local w2=math.sin(t*1.7+1)
		q.gx=0.42 q.gy=0.12+0.28*I+0.12*h q.gz=-1.15+0.28*I*h q.pit=56+14*I+9*h-20*pu*I*(1-0.4*h)+onda*3*I q.yaw=9-self.lado*20
		q.lean=-(5+19*I*(0.55+0.6*ten))-6*h*I+13*pu*I*(1-h*0.6)+onda*2.4*I
		q.twist=self.lado*17*I+w2*3*I q.side=-self.lado*9*I+w2*2.5*I q.cr=0.08+0.42*I+0.08*pu+math.abs(onda)*0.05 q.dz=0.12+0.38*I*ten-0.3*pu*I*(1-h) q.st=0.35+0.72*I q.wl=1 q.wb=1
		if ten>0.72 then local n=(ten-0.72)*3.2 q.lean+=math.noise(t*13,1)*7*n q.pit+=math.noise(t*15,5)*9*n q.gx+=math.noise(t*16,9)*0.16*n q.gy+=math.noise(t*16,13)*0.16*n end
		if self.fase==3 then q.cr+=0.12 q.st+=0.2 q.pit+=6 end
		rig=self.tier>=4 and 62 or 85
	else
		local n=a if a=="Catch" then n=self.comp<3.2 and "CatchS" or ((self.noPeito and not self.hum.Sit) and "CatchM" or "CatchG") end
		for k,x in POSE[n] or {} do q[k]=x end
		if a=="Aim" then local f=self.forca or 0 q.pit+=f*14 q.lean-=f*7 q.twist-=f*10 q.cr+=f*0.14 rig=110 if f>0.95 then q.pit+=math.sin(t*40)*1 end
		elseif a=="CastRod" then rig=330
		elseif a=="Hookset" then rig=300
		elseif a=="LineBreak" then rig=240
		elseif a:sub(1,6)=="Mythic" then
			local tr=self.esforco or 0 rig=a=="Mythic_Stagger" and 210 or (a=="Mythic_Awe" and 46 or 105)
			if tr>0 then q.lean+=math.noise(t*12,1)*9*tr q.pit+=math.noise(t*15,5)*10*tr q.gx+=math.noise(t*16,9)*0.18*tr q.gy+=math.noise(t*16,13)*0.18*tr q.side+=math.noise(t*9,21)*7*tr q.cr+=math.abs(math.noise(t*7,2))*0.2*tr end
			if a=="Mythic_ShowcasePose" then q.gy+=math.sin(t*9)*0.02 q.hy-=math.sin(t*9)*0.02 q.lean+=math.sin(t*1.5)*1.6 q.side=math.sin(t*1.7)*2.4 end
		elseif a=="Wait" then q.pit+=math.sin(t*1.2)*1.6 q.lean+=math.sin(t*1.2)*1.1 q.gy+=math.sin(t*1.2)*0.03 q.side=math.sin(t*0.5)*1.5
		elseif a=="Catch" then rig=95 q.lean+=math.sin(t*1.6)*1.4 if n=="CatchG" then local w=math.sin(t*9)*0.03 q.gy+=w q.hy-=w q.side=math.sin(t*1.9)*3 end end
	end
	for k,x in q do
		if k=="wa" then continue end
		local r=(k=="wl" or k=="wb" or k=="wh") and 130 or rig local c=2*math.sqrt(r)*0.78
		self.v[k]+=((x-self.p[k])*r-self.v[k]*c)*dt self.p[k]+=self.v[k]*dt
	end
end
function F:PreSim(dt)
	if not self.rod or not self.hrp.Parent then return end
	dt=math.min(dt,1/20) self.t+=dt
	for _=1,2 do self:Alvos(dt/2) end
	self.peso=math.min(1,self.peso+dt*5)
	local p,k,H=self.p,self.k,self.hrp.CFrame local J=self.J
	local wb=math.clamp(p.wb,0,1)*self.peso local base=A(0,self.yawOff,0)
	local sentado=self.hum.Sit
	-- vara no espaço do corpo
	local rodF=base*CF(p.gx*k,p.gy*k-(sentado and 0 or p.cr*0.6),p.gz*k+p.dz*0.6)*A(0,-rad(p.yaw),0)*A(rad(p.pit),0,0)*A(-math.pi/2,0,0)
	self.motor.Transform=(self.motor.C0:Inverse()*rodF)
	local soCorpo=p.wh>1.4
	self.vel=self.hold and 17 or (self.puxando and -9 or 0) if self.anim=="ReelBack" then self.vel=26 elseif self.anim=="Mythic_HoldLine" or self.anim=="Mythic_Stagger" then self.vel=-22 end self.manivela+=self.vel*dt self.rod:SetReel(self.vel)
	if not self.ok then return end
	local function T(n) return J[n].j.Transform end
	local function set(n,x,w) local j=J[n].j if w<0.999 then x=j.Transform:Lerp(x,w) end j.Transform=x return x end
	-- quadril
	local r=J.Root local LT
	if sentado then LT=H*r.c0*T("Root")*r.c1:Inverse()
	else
		local alvo=CF(0,-p.cr*k,p.dz*k)*A(0,rad(p.twist*0.35),0)*A(-rad(p.lean*0.42),0,rad(p.side*0.4))*r.c0*r.c1:Inverse()
		LT=H*r.c0*set("Root",r.c0:Inverse()*alvo*r.c1,wb)*r.c1:Inverse()
	end
	-- tronco
	local w=J.Waist local lt0=H:ToObjectSpace(LT)
	local gir=(sentado and base or CFrame.identity)*A(0,rad(p.twist*(sentado and 1 or 0.65)),0)*A(-rad(p.lean*(sentado and 0.8 or 0.62)),0,rad(p.side*0.6))
	local rotLT=sentado and lt0.Rotation or lt0.Rotation local rw=gir*rotLT if sentado then rw=gir end
	local tw=w.c0.Rotation:Inverse()*lt0.Rotation:Inverse()*rw*w.c1.Rotation
	local UT=LT*w.c0*set("Waist",tw,wb)*w.c1:Inverse()
	-- cabeça olha para a boia
	if self.alvo and wb>0.05 then local n=J.Neck
		local l=(H*base):PointToObjectSpace(self.alvo)-V(0,1.5*k,0) local yaw=math.clamp(math.atan2(-l.X,-l.Z),-1.05,1.05) local pt=math.clamp(math.atan2(l.Y,math.sqrt(l.X^2+l.Z^2)),-0.5,0.6)
		local Hr=(H.Rotation*base)*A(0,yaw,0)*A(pt*0.8,0,0) set("Neck",n.c0.Rotation:Inverse()*UT.Rotation:Inverse()*Hr*n.c1.Rotation,wb*0.85) end
	-- braços
	local rodW=H*rodF local ry=rodW.UpVector local pB=(H*base).Rotation
	local function alvoV(rot) return rot.UpVector end
	local function braco(L,pos,rot,wt,polo)
		if wt<0.01 then return end
		local s,e,h=J[L.."Shoulder"],J[L.."Elbow"],J[L.."Wrist"] local S=UT*s.c0
		local pulso=pos+rot*h.c1.Position
		local U,Lo=membro(S.Position,s.c1,e.c0,e.c1,h.c0,pulso,pB*polo,1)
		set(L.."Shoulder",S:Inverse()*U*s.c1,wt) set(L.."Elbow",(U*e.c0):Inverse()*Lo*e.c1,wt) self[L=="Right" and "mR" or "mL"]=H:PointToObjectSpace((Lo*h.c0).Position-(alvoV(rot))*0.3*k) set(L.."Wrist",((Lo*h.c0):Inverse()*(rot+pos)*h.c1).Rotation,wt)
	end
	local sR,sL=(UT*J.RightShoulder.c0).Position,(UT*J.LeftShoulder.c0).Position local off=self.gr.Position
	local BW=H*base
	if soCorpo then -- duas mãos no peixe
		for _,q in {{"Right",1,sR},{"Left",-1,sL}} do local alvo=(BW*CF((q[2]>0 and p.gx or p.hx)*k,p.hy*k,p.hz*k)).Position local d=(alvo-q[3]) local y=-d.Unit local x=(BW.RightVector-y*BW.RightVector:Dot(y)).Unit braco(q[1],alvo,CFrame.fromMatrix(Vector3.zero,x,y),self.peso,V(q[2]*1,-0.8,0.3)) end
	else
		local rr=maoRot(ry,rodW.Position-sR) braco("Right",rodW.Position-rr*off,rr,self.peso,V(0.75,-1,0.35))
		if p.wh>0.05 then local alvo=(BW*CF(p.hx*k,p.hy*k,p.hz*k)).Position local y=-(alvo-sL).Unit local x=(BW.RightVector-y*BW.RightVector:Dot(y)).Unit braco("Left",alvo,CFrame.fromMatrix(Vector3.zero,x,y),math.min(p.wh,1)*self.peso,V(-0.8,-1,0.2))
		elseif p.wl>0.02 then
			local c=self.manivela local alvo=(math.abs(self.vel)>1) and rodW*V(-0.55,1.25+math.cos(c)*0.3,-0.42+math.sin(c)*0.3) or rodW*V(-0.12,1.05,-0.05)
			self.mE=self.mE and self.mE:Lerp(H:PointToObjectSpace(alvo),math.min(1,dt*22)) or H:PointToObjectSpace(alvo) alvo=H*self.mE
			local rl=maoRot(ry,alvo-sL) braco("Left",alvo-rl*off,rl,math.min(p.wl,1)*self.peso,V(-0.75,-1,0.35)) end
	end
	-- pernas firmes no chão
	if not sentado and wb>0.02 then
		local r0=r.c0*r.c1:Inverse()
		for _,q in {{"Right",1},{"Left",-1}} do local h,kn,an=J[q[1].."Hip"],J[q[1].."Knee"],J[q[1].."Ankle"]
			local fr=r0*h.c0*h.c1:Inverse()*kn.c0*kn.c1:Inverse()*an.c0*an.c1:Inverse() -- pé em repouso
			local pe=H*(CF(q[2]*p.st*0.22*k,0,(q[2]>0 and 0.85 or -0.6)*p.st*k)*CF(fr.Position)*A(0,-q[2]*0.22*p.st,0)*fr.Rotation)
			local S=LT*h.c0 local U,Lo=membro(S.Position,h.c1,kn.c0,kn.c1,an.c0,pe*an.c1.Position,H.LookVector+H.RightVector*q[2]*0.25,-1)
			set(q[1].."Hip",S:Inverse()*U*h.c1,wb) set(q[1].."Knee",(U*kn.c0):Inverse()*Lo*kn.c1,wb) set(q[1].."Ankle",((Lo*an.c0):Inverse()*pe*an.c1).Rotation,wb)
		end
	end
end
-- depois da física: curva da vara apontando para a linha
function F:Render(dt,puxa,forca)
	if not self.rod then return end
	if puxa then local d=puxa-self.rod.root.Position if d.Magnitude>0.1 then self.rod:SetBend(d.Unit) end end
	self.rod:SetTension(forca or 0) self.rod:Step(dt)
end
function F:Destroy() if self.modelo then self.modelo:Destroy() end self.modelo=nil self.rod=nil end
return F
