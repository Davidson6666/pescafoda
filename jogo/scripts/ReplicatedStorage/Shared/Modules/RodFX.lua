-- RodFX: a magia de cada vara. Quanto mais avançada, mais viva: parada, mirando, lançando, caindo na água, fisgando e brigando.
-- fx=RodFX.new(modelo) ; fx:Step(tensao,dt,rodRig) ; fx:Evento("Mira"|"Lance"|"Agua"|"Fisgou"|"Pegou"|"Rompeu",posicao) ; fx.oculto=true ; fx:Destroy()
-- Só visual, só no cliente. Respeita o modo leve (C.Particulas) e desliga sozinho longe da câmera.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local M={} local F={} F.__index=F
local V,C,NS,NK,NR,V2=Vector3.new,Color3.fromRGB,NumberSequence.new,NumberSequenceKeypoint.new,NumberRange.new,Vector2.new local CS=ColorSequence.new
local TOPO=8.6 -- altura da ponta na vara
-- nivel: 1 (simples) a 6. a/b: cores principais. Neon: cores entre as quais o brilho da vara respira
M.Tipos={
	Rod_Bamboo={nivel=1,a=C(170,214,96),b=C(236,246,190)},
	Rod_Fiberglass={nivel=2,a=C(64,224,214),b=C(255,138,120)},
	Rod_Misty={nivel=3,a=C(80,246,220),b=C(170,220,255),Neon={C(34,170,156),C(120,255,236)},LuzY=1.62,LuzZ=1.04,Orbitas=2},
	Rod_Glacial={nivel=4,a=C(150,226,255),b=C(240,252,255),Neon={C(70,176,240),C(196,244,255)},LuzY=2,LuzZ=0,Orbitas=0},
	Rod_Volcanic={nivel=5,a=C(255,122,30),b=C(255,208,96),Neon={C(190,40,6),C(255,150,44)},LuzY=1.6,LuzZ=-0.5,Orbitas=0},
	Rod_Abyssal={nivel=6,a=C(92,232,255),b=C(176,112,255),Neon={C(60,206,255),C(170,104,255)},LuzY=2.6,LuzZ=0.9,Orbitas=3},
}
local function cfgC() return require(RS.Shared.FishingConfig) end
function M.new(m)
	if not Run:IsClient() then return nil end local t=M.Tipos[m.Name=="VaraVisual" and m:GetAttribute("Id") or m.Name] if not t then return nil end
	local s=setmetatable({m=m,t=t,n=t.nivel,cfg=cfgC(),I=cfgC().Img,rel=0,carga=0,mira=false,flash=0,arco=0,rastro=0,prox=1+math.random()*2,sonar=2,ps={},orb={},vivo=true},F)
	local w=Instance.new("Part") w.Name="RodFX" w.Anchored=true w.CanCollide=false w.CanQuery=false w.CanTouch=false w.Transparency=1 w.Size=V(0.2,0.2,0.2) w.Parent=workspace:FindFirstChild("FishingVFX") or workspace s.w=w
	s.bri=m:FindFirstChild("Brilho") s.pt=s:Att() s.ag=s:Att()
	if t.LuzY then local a=Instance.new("Attachment") a.Position=V(0,t.LuzY,t.LuzZ) a.Parent=m.PrimaryPart local l=Instance.new("PointLight") l.Color=t.a l.Range=8 l.Brightness=0.7 l.Shadows=false l.Parent=a s.luz=l s.luzA=a end
	s:Monta() m.Destroying:Connect(function() s:Destroy() end) return s
end
function F:Att(p) local a=Instance.new("Attachment") if p then a.Position=p end a.Parent=self.w return a end
function F:Emi(par,t) local e=Instance.new("ParticleEmitter") e.Rate=0 e.LightInfluence=0 e.LightEmission=0.35 e.Brightness=1.7 e.SpreadAngle=V2(180,180) for k,v in t do e[k]=v end local g=self.n>=3 and 1.7 or 1.35 local q={} for i,k in e.Size.Keypoints do q[i]=NK(k.Time,k.Value*(t.Texture==self.I.Nevoa and 1.15 or g)) end e.Size=NS(q) e.Parent=par return e end
function F:Dose(n) return math.max(1,math.floor(n*self.cfg.Particulas+0.5)) end
function F:Rastro(a,b,vida,cor,larg) local r=Instance.new("Trail") r.Attachment0=a r.Attachment1=b r.Lifetime=vida r.Color=cor r.Transparency=NS({NK(0,0),NK(0.55,0.35),NK(1,1)}) r.WidthScale=NS(larg or 1,0) r.LightEmission=0.35 r.Brightness=1.7 r.LightInfluence=0 r.FaceCamera=true r.MinLength=0.04 r.Enabled=false r.Parent=self.w return r end
function F:Monta()
	local t,I,n=self.t,self.I,self.n local ca,cb,cab=CS(t.a),CS(t.b),CS(t.a,t.b)
	-- ponta: faísca do lançamento e da fisgada
	self.eP=self:Emi(self.pt,{Texture=n==1 and I.Gota or n==4 and I.Floco or I.Brilho,Lifetime=NR(0.3,0.65),Speed=NR(1.5+n*0.5,3+n*1.4),Drag=3,Size=NS({NK(0,0.10+n*0.045),NK(0.6,0.08+n*0.03),NK(1,0)}),Transparency=NS(0.1,1),Color=cab,Rotation=NR(0,360),RotSpeed=NR(-120,120)})
	-- fita de luz que a ponta desenha no ar ao lançar
	self.r0,self.r1=self:Att(),self:Att() self.fita=self:Rastro(self.r0,self.r1,0.16+n*0.05,cab)
	-- na água, onde o anzol cai ou o peixe morde
	self.eA=self:Emi(self.ag,{Texture=I.Anel,LightEmission=0.1,Brightness=2.6,Lifetime=NR(0.9+n*0.08),Speed=NR(0.01),SpreadAngle=V2(0,0),EmissionDirection=Enum.NormalId.Top,Orientation=Enum.ParticleOrientation.VelocityPerpendicular,Size=NS(0.4,2+n*1.25),Transparency=NS({NK(0,0),NK(0.6,0.3),NK(1,1)}),Color=ca,Rotation=NR(0,360)})
	self.eG=self:Emi(self.ag,{LightEmission=0.1,Brightness=2.4,Texture=(n==4 and I.Floco) or (n<=2 and I.Gota) or I.Brilho,Lifetime=NR(0.5,1),Speed=NR(4+n,8+n*1.6),SpreadAngle=V2(34,34),EmissionDirection=Enum.NormalId.Top,Acceleration=V(0,n==3 and -4 or n==6 and -2 or -20,0),Drag=1,Size=NS({NK(0,0.14+n*0.035),NK(1,0)}),Transparency=NS(0.1,1),Color=cab,Rotation=NR(0,360)})
	if n>=2 then -- cometa que corre pela vara
		self.eC=nil self.cometas={} for i=1,(n>=5 and 3 or 2) do local a=self:Att() local e=self:Emi(a,{Texture=I.Brilho,Lifetime=NR(0.14+n*0.02),Speed=NR(0),Size=NS(0.30+n*0.06,0),Transparency=NS(0.15,1),Color=i%2==0 and cb or ca}) self.cometas[i]={a=a,e=e,livre=true} end end
	if n>=3 then local a=self:Att() self.nev=self:Emi(a,{Texture=I.Nevoa,Lifetime=NR(1,1.7),Speed=NR(0.2,0.6),Acceleration=V(0,n==5 and 1.6 or n==4 and -0.9 or 0.1,0),Size=NS(0.35,n==5 and 1.5 or 1.2),Transparency=NS({NK(0,1),NK(0.3,0.74),NK(1,1)}),LightEmission=n==5 and 0.1 or 0.5,LightInfluence=n==5 and 0.9 or 0.3,Rotation=NR(0,360),RotSpeed=NR(-30,30),Color=n==5 and CS(C(150,128,124)) or ca}) self.nevA=a end
	if n==4 or n==5 then self.sol={} for i=1,3 do local a=self:Att() self.sol[i]={a=a,y=2.4+i*1.8,e=self:Emi(a,{Texture=n==4 and I.Cintilar or I.Brilho,Lifetime=n==4 and NR(0.6,1.1) or NR(0.7,1.4),Speed=NR(0.2,0.7),Acceleration=V(0,n==4 and -1.1 or 2.2,0),Size=n==4 and NS({NK(0,0),NK(0.4,0.26),NK(1,0)}) or NS({NK(0,0.13),NK(1,0)}),Color=cab})} end end
	if n==5 then self.esc={} for i,x in {0.3,-0.3} do local a=Instance.new("Attachment") a.Position=V(x,2.4,0.38) a.Parent=self.m.PrimaryPart self.esc[i]={v=self:Emi(a,{Texture=I.Nevoa,Lifetime=NR(0.5,1),Speed=NR(2,3.6),SpreadAngle=V2(14,14),EmissionDirection=Enum.NormalId.Top,Size=NS(0.18,1.1),Transparency=NS(0.5,1),LightEmission=0,LightInfluence=0.9,Color=CS(C(196,186,186))}),f=self:Emi(a,{Texture=I.Brilho,Lifetime=NR(0.12,0.24),Speed=NR(5,9),SpreadAngle=V2(9,9),EmissionDirection=Enum.NormalId.Top,Size=NS(0.42,0),Color=CS(C(255,226,130),C(255,90,20))})} end end
	for i=1,t.Orbitas or 0 do local a,b=self:Att(),self:Att() local e=self:Emi(a,{Texture=I.Brilho,Lifetime=NR(0.12),Speed=NR(0),Size=NS(n==6 and 0.34 or 0.26,0.1),Transparency=NS(0.1,0.6),Color=i%2==0 and cb or ca,Rate=0}) self.orb[i]={a=a,b=b,e=e,r=self:Rastro(a,b,n==6 and 0.5 or 0.4,i%2==0 and cb or ca),f=(i-1)/t.Orbitas*6.283} end
	if n>=3 then local a=self:Att() self.eS=self:Emi(a,{Texture=I.Anel,Lifetime=NR(0.75),Speed=NR(0),SpreadAngle=V2(0,0),Size=NS(0.2,n==6 and 2.6 or 1.9),Transparency=NS({NK(0,0.25),NK(1,1)}),Color=ca}) self.sA=a end
	if n==6 then self.fio={} for i=1,8 do local a=self:Att() self.ps[i]={a=a,y=1.6+(i-1)} end for i=1,7 do local b=Instance.new("Beam") b.Attachment0=self.ps[i].a b.Attachment1=self.ps[i+1].a b.Width0=0.2 b.Width1=0.2 b.Brightness=2 b.FaceCamera=true b.Segments=6 b.LightEmission=0.5 b.LightInfluence=0 b.Color=i%2==0 and CS(C(206,150,255),t.b) or CS(C(150,244,255),t.a) b.Enabled=false b.Parent=self.w self.fio[i]=b end end
end
-- cometa: sai de y0, chega em y1 em dur segundos
function F:Corre(y0,y1,dur,forte) if not self.cometas or self.oculto then return end for _,c in self.cometas do if c.livre then c.livre=false c.t=0 c.d=dur c.y0=y0 c.y1=y1 c.k=forte and 1 or 0.6 return end end end
function F:Evento(q,pos)
	if not self.vivo or self.oculto or self.longe then return end local n=self.n
	if q=="Mira" then self.mira=true return end self.mira=false
	if q=="Lance" then self.rastro=0.38+n*0.03 self.flash=0.7 self.eP:Emit(self:Dose(2+n*3)) self:Corre(1.6,TOPO,0.16,true) if n>=3 then self.sPonta=true self.eS:Emit(1) end if n==5 then for _,e in self.esc do e.f:Emit(self:Dose(7)) e.v:Emit(self:Dose(4)) end end if n==6 then self.arco=0.22 end
	elseif q=="Agua" and pos then self.ag.Position=V(pos.X,0.72,pos.Z) if n>=2 then for i=1,math.min(3,n-1) do task.delay((i-1)*0.18,function() if self.vivo then self.eA:Emit(n>=3 and 4 or 2) end end) end end self.eG:Emit(self:Dose(n*3)) if n==5 then self:Vapor(pos,7) elseif n==3 then self:Vapor(pos,4) end
	elseif q=="Fisgou" then self.flash=1 self.eP:Emit(self:Dose(3+n*4)) self:Corre(TOPO,1.4,0.2,true) if n>=3 then task.delay(0.1,function() if self.vivo then self:Corre(1.4,TOPO,0.24,true) end end) self.sPonta=true self.eS:Emit(n>=5 and 2 or 1) end
		if pos then self.ag.Position=V(pos.X,0.72,pos.Z) if n>=2 then self.eA:Emit(n>=3 and 4 or 2) task.delay(0.12,function() if self.vivo and n>=4 then self.eA:Emit(4) end end) end self.eG:Emit(self:Dose(4+n*4)) if n==5 then self:Vapor(pos,9) end end
		if n==5 then for _,e in self.esc do e.f:Emit(self:Dose(16)) e.v:Emit(self:Dose(8)) end end if n==4 then for _,e in self.sol do e.e:Emit(self:Dose(7)) end end if n==6 then self.arco=0.55 end
	elseif q=="Pegou" then self.flash=0.8 self.eP:Emit(self:Dose(2+n*3)) self:Corre(1.4,TOPO,0.35,true) if n==6 then self.arco=0.3 end
	elseif q=="Rompeu" then self.flash=0 self.eP:Emit(self:Dose(2+n)) end
end
function F:Vapor(pos,k) if not self.eV then self.vA=self:Att() self.eV=self:Emi(self.vA,{Texture=self.I.Nevoa,Lifetime=NR(0.8,1.5),Speed=NR(1.5,4),SpreadAngle=V2(35,35),EmissionDirection=Enum.NormalId.Top,Drag=1,Size=NS(0.9,3.4),Transparency=NS({NK(0,0.45),NK(1,1)}),LightEmission=self.n==5 and 0.1 or 0.5,LightInfluence=0.7,Rotation=NR(0,360),Color=self.n==5 and CS(C(255,214,180),C(226,226,230)) or CS(self.t.a)}) end self.vA.Position=V(pos.X,0.8,pos.Z) self.eV:Emit(self:Dose(k)) end
local function some(self) if self.apagado then return end self.apagado=true for _,d in self.w:GetDescendants() do if d:IsA("Trail") or d:IsA("Beam") then d.Enabled=false elseif d:IsA("ParticleEmitter") then d.Rate=0 end end for _,e in self.esc or {} do e.v.Rate=0 end if self.luz then self.luz.Enabled=false end end
function F:Step(x,dt,rig)
	if not self.vivo then return end self.rel+=dt local T,n,t=self.rel,self.n,self.t local root=rig.root local lev=self.cfg.Particulas<0.6
	self.longe=(root.Position-workspace.CurrentCamera.CFrame.Position).Magnitude>85 if self.longe or self.oculto then some(self) return end if self.apagado then self.apagado=false if self.luz then self.luz.Enabled=true end end
	local briga=math.max(0,x) self.carga+=((self.mira and 1 or 0)-self.carga)*math.min(1,dt*(self.mira and 1.8 or 8)) self.flash=math.max(0,self.flash-dt*2.6) local E=math.clamp(self.carga*0.7+self.flash+math.max(0,briga-0.3)*0.7,0,1.3)
	local ponta=rig:Ponto(TOPO) self.pt.Position=ponta.Position
	-- fita do lançamento
	local l=0.08+n*0.06 self.r0.Position=(ponta*CFrame.new(0,l,0)).Position self.r1.Position=(ponta*CFrame.new(0,-l*1.6,0)).Position self.rastro-=dt self.fita.Enabled=self.rastro>0
	-- mirando: energia sobe pela vara cada vez mais depressa. Parada: um brilho de vez em quando
	self.prox-=dt*(1+self.carga*7+(briga>0.55 and 1.6 or 0)) if self.prox<=0 then self.prox=({9,5,3.6,3.2,2.4,1.25})[n]*(0.8+math.random()*0.4) if n>=2 then self:Corre(1.6,TOPO,(n==6 and 0.8 or 1)*(1-self.carga*0.55),self.carga>0.3) end end
	for _,c in self.cometas or {} do if not c.livre then c.t+=dt local k=c.t/c.d if k>=1 then c.livre=true c.e.Rate=0 else c.a.Position=rig:Ponto(c.y0+(c.y1-c.y0)*k).Position c.e.Rate=(lev and 26 or 60)*c.k end end end
	-- brilho da vara respira
	if self.bri and t.Neon then local k=n==6 and 0.5+0.5*math.sin(T*1.3) or 0.5+0.5*math.sin(T*(n==5 and 2.1+briga*5 or 1.7)) self.bri.Color=t.Neon[1]:Lerp(t.Neon[2],math.clamp(k*0.75+E*0.5,0,1)):Lerp(Color3.new(1,1,1),math.min(0.55,self.flash*0.5)) end
	if self.luz then self.luz.Brightness=0.5+0.15*math.sin(T*2.3)+E*0.6 self.luz.Range=7+E*4 end
	if self.nev then local y=n==3 and 1.5+(T*0.9%1)*4 or n==4 and TOPO-1 or 2.2 self.nevA.Position=rig:Ponto(y).Position self.nev.Rate=(1.6+E*7)*(lev and 0.4 or 1) end
	if self.sol then for _,q in self.sol do q.a.Position=rig:Ponto(q.y).Position q.e.Rate=((n==5 and 1.8 or 1.5)+E*9)*(lev and 0.4 or 1) end end
	if self.esc then for _,e in self.esc do e.v.Rate=briga>0.45 and 11 or self.carga>0.4 and 5 or 0.7 end end
	-- luzinhas em volta: na Nebulosa rondam a lanterna, na Abissal sobem em espiral pela vara
	for i,o in self.orb do local on=not (lev and i>1) local p if n==3 then local c=root.CFrame*CFrame.new(0,t.LuzY,t.LuzZ) local r=0.55+0.12*math.sin(T*1.1+i) p=(c*CFrame.new(math.cos(T*1.9+o.f)*r,math.sin(T*2.6+o.f)*0.35,math.sin(T*1.9+o.f)*r)).Position else local h=(T*0.13+(i-1)/3)%1 local r=(0.5+E*0.25)*math.sin(h*math.pi)^0.5+0.05 local g=T*(2.6+E*3)+o.f p=(rig:Ponto(1.6+h*6.8)*CFrame.new(math.cos(g)*r,0,math.sin(g)*r)).Position if h<(o.h or 0) then o.pula=2 end o.h=h end
		o.a.Position=p o.b.Position=p+V(0,0.17,0) if o.pula then o.pula-=1 if o.pula<=0 then o.pula=nil end end o.r.Enabled=on and not o.pula o.e.Rate=on and 28 or 0 end
	-- anéis: na ponta (lançar e fisgar) ou no sonar da Abissal
	if self.eS then if self.sPonta then self.sA.Position=ponta.Position self.sT=0.3 self.sPonta=nil elseif self.sT then self.sT-=dt if self.sT<=0 then self.sT=nil end elseif n==6 then self.sA.Position=(root.CFrame*CFrame.new(0,2.5,1)).Position self.sonar-=dt if self.sonar<=0 then self.sonar=3 self.eS:Emit(1) end end end
	-- raios da Abissal: na fisgada e quando a linha está quase no limite
	if self.fio then self.arco-=dt if briga>0.8 and self.arco<-0.5 and math.random()<dt*2 then self.arco=0.2 end local on=self.arco>0 if on then for i,q in self.ps do local j=0.42 q.a.Position=(rig:Ponto(q.y)*CFrame.new((math.random()-0.5)*j*2,0,(math.random()-0.5)*j*2)).Position end end self.troca=(self.troca or 0)-dt if self.troca<=0 or not on then self.troca=0.05 for _,b in self.fio do b.Enabled=on and math.random()<0.75 b.CurveSize0=(math.random()-0.5)*1.4 b.CurveSize1=(math.random()-0.5)*1.4 end end end
end
function F:Destroy() if not self.vivo then return end self.vivo=false self.w:Destroy() end
return M
