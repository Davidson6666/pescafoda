-- FishAnimator: anima cada espécie por fórmula, movendo os ossos (sem animação para enviar ou baixar).
-- Uso: local a=FishAnimator.new(modelo); a:Play("Struggle"); a:Step(dt) a cada quadro; a:Destroy() ao fim.
-- Estados: IdleSwim FastSwim Struggle Escape Caught ShowcasePose LegendaryReveal MythicReveal
-- O jeito de nadar vem do atributo Estilo do modelo. As mesmas fórmulas geraram as animações dos arquivos .blend.
local F={} F.__index=F
local S,C,PI=math.sin,math.cos,math.pi
-- f: frequência  a: amplitude  fase: comprimento da onda  cab: quanto a cabeça balança  pf/pa: nadadeira peitoral
F.Estilos={
	sardinha={f=9,a=1,fase=3.6,cab=0.2,pf=1,pa=0.25}, palhaco={f=6.5,a=0.95,fase=2,cab=0.45,pf=1.7,pa=0.6}, borboleta={f=4.2,a=0.55,fase=1.8,cab=0.35,pf=1.3,pa=0.45,rolo=0.1},
	papagaio={f=4.6,a=0.6,fase=2.2,cab=0.25,pf=1,pa=0.8}, baiacu={f=5,a=0.5,fase=1.8,cab=0.1,pf=2.6,pa=0.6}, barracuda={f=6,a=0.7,fase=2.6,cab=0.1,pf=0.6,pa=0.12,arranca=true},
	enguia={f=4.4,a=1.55,fase=6.6,cab=0.55,pf=1.2,pa=0.35}, tubarao={f=3,a=0.85,fase=2.8,cab=0.22,pf=0.5,pa=0.08}, fantasma={f=2,a=0.8,fase=3,cab=0.2,pf=0.7,pa=0.18},
	raia={f=2.6,a=0.8,fase=1,cab=0,pf=1,pa=0.12,raia=true}, imperatriz={f=1.9,a=0.95,fase=1.1,cab=0,pf=1,pa=0.14,raia=true}, polvo={f=2.4,a=0.8,fase=1.1,cab=0,pf=1,pa=0},
	caranguejo={f=4,a=0.6,fase=0,cab=0,pf=1,pa=0}, cavalo={f=2,a=0.6,fase=1.6,cab=0.3,pf=9,pa=0.4}, leviata={f=1.9,a=0.85,fase=4.6,cab=0.3,pf=0.8,pa=0.22,vert=0.35},
}
F.Estados={
	IdleSwim       ={f=1,   a=0.16,fin=0.55,abre=0,    boca=0.02,bamp=0.03,caos=0,  infla=0,   garra=0,   curva=0},
	FastSwim       ={f=1.9, a=0.24,fin=0.35,abre=-0.25,boca=0,   bamp=0.02,caos=0,  infla=0,   garra=0.1, curva=0},
	Struggle       ={f=2.5, a=0.38,fin=1,   abre=0.25, boca=0.18,bamp=0.22,caos=1,  infla=0.75,garra=1,   curva=0},
	Escape         ={f=3.2, a=0.30,fin=0.25,abre=-0.35,boca=0.05,bamp=0.02,caos=0,  infla=0.2, garra=0,   curva=0},
	Caught         ={f=1.7, a=0.22,fin=0.9, abre=0.35, boca=0.16,bamp=0.16,caos=0.5,infla=1,   garra=0.8, curva=0.1},
	ShowcasePose   ={f=0.75,a=0.10,fin=0.55,abre=0.45, boca=0.10,bamp=0.05,caos=0,  infla=1,   garra=0.75,curva=0.16},
	LegendaryReveal={f=0.9, a=0.26,fin=0.8, abre=0.55, boca=0.10,bamp=0.05,caos=0,  infla=1,   garra=1,   curva=0.1, ruge=true},
	MythicReveal   ={f=1,   a=0.30,fin=0.9, abre=0.55, boca=0.10,bamp=0.06,caos=0,  infla=1,   garra=1,   curva=0.08,ruge=true,torce=true},
	LegendaryIntro ={f=0.9, a=0.24,fin=0.7, abre=0.35, boca=0.04,bamp=0.03,caos=0,  infla=0,   garra=0.3, curva=0}, -- palco da cena mítica
}
local CAMPOS={"f","a","fin","abre","boca","bamp","caos","infla","garra","curva"}
local PUFF={Up=Vector3.new(0,1,0),Down=Vector3.new(0,-1,0),Right=Vector3.new(1,0,0),Left=Vector3.new(-1,0,0)}
local LETRA={A=0,B=1,C=2}
local function sm(a,b,x) x=math.clamp((x-a)/(b-a),0,1) return x*x*(3-2*x) end
local function tipo(n)
	if n:match("^Spine") or n:match("^Tail") then return "corpo",0
	elseif n:match("^Wing") then return "asa",tonumber(n:match("(%d+)$"))-1
	elseif n:match("^Veil") then return "veu",n:match("^Veil2") and 1 or 0
	elseif n:match("^DorsalFin") then return "dorsal",tonumber(n:match("_(%d)$")) or 0 -- DorsalFin_1..4: placas em sequência
	elseif n:match("^Fin") then return "fin",n:match("^Fin2") and 1 or 0
	elseif n=="Jaw" then return "boca",0
	elseif n:match("^Tent") then local a,b=n:match("(%d+)_(%d+)") return "tent",tonumber(b)-1,tonumber(a)
	elseif n:match("^Leg") then local a,b=n:match("^Leg(%d)(%a)") return "perna",LETRA[b],tonumber(a)
	elseif n:match("^Paddle") then return "remo",0 elseif n:match("^Arm") then return "braco",0 elseif n:match("^Claw") then return "garra",0
	elseif n:match("^Pincer") then return "pinca",0 elseif n:match("^Eye") then return "olho",0
	elseif n:match("^Puff") then return "puff",0,PUFF[n:sub(6)] end
end
function F.new(model)
	local s=setmetatable({t=math.random()*10,st="IdleSwim",tempo=math.random()*5,cur=table.clone(F.Estados.IdleSwim),b={},boca=0,curva=0,corpo=model:GetAttribute("Corpo") or 1},F)
	local est=model:GetAttribute("Estilo") s.e=F.Estilos[est] or F.Estilos.sardinha s.est=est s.escala=model:IsA("Model") and model:GetScale() or 1
	local ref=model:IsA("Model") and model.PrimaryPart or model local ds=model:GetDescendants() if model:IsA("BasePart") then ds[#ds+1]=model end
	for _,p in ds do if p:IsA("MeshPart") then
		-- repouso de cada osso no espaço do modelo, para as fórmulas usarem sempre os mesmos eixos
		local corpo={}
		local function anda(b,R) local rot=R*b.CFrame.Rotation local n=b.Name local k,o,x=tipo(n) if k then
			local it={b,k,o,(n:match("Left")) and -1 or 1,x,rot,rot:Inverse()} s.b[#s.b+1]=it if k=="corpo" then corpo[#corpo+1]=it end
			if k=="tent" and o==0 then local v=(ref.CFrame:ToObjectSpace(p.CFrame)*b.CFrame).Position it.ang=nil it.v=v end end
			for _,c in b:GetChildren() do if c:IsA("Bone") then anda(c,rot) end end end
		local R0=ref.CFrame:ToObjectSpace(p.CFrame).Rotation for _,b in p:GetChildren() do if b:IsA("Bone") then anda(b,R0) end end
		local function ordem(n) return (n:match("^Spine") and "1" or "2")..(n=="Tail_Base" and "0" or n=="Tail_Tip" and "z" or "5")..n end
		table.sort(corpo,function(a,b) return ordem(a[1].Name)<ordem(b[1].Name) end)
		for i,it in corpo do it[3]=(i-1)/math.max(1,#corpo-1) it.i=i it.n=#corpo it.cauda=it[1].Name:sub(1,4)=="Tail" end
	end end
	-- direção de cada tentáculo, medida na ponta do primeiro osso
	for _,it in s.b do if it[2]=="tent" then local r=it[1] while r.Parent:IsA("Bone") and r.Parent.Name:sub(1,4)=="Tent" do r=r.Parent end local w=ref.CFrame:PointToObjectSpace((r:FindFirstChildWhichIsA("Bone") or r).WorldPosition) it.ang=math.atan2(w.X,-w.Z) end end
	return s
end
function F:Play(st) if F.Estados[st] and st~=self.st then self.st=st self.tempo=0 end end
local ang,cfn=CFrame.fromEulerAnglesYXZ,CFrame.new
function F:Step(dt)
	local alvo=F.Estados[self.st] local q,e=self.cur,self.e local k=math.min(1,dt*6) for _,c in CAMPOS do q[c]+=(alvo[c]-q[c])*k end
	self.tempo+=dt local T=self.tempo self.t+=dt*e.f*q.f local t=self.t local est=self.est
	local a=q.a*e.a a*=1+q.caos*0.45*S(T*5.3)*S(T*2.9+1) if self.st=="Caught" then a*=0.35+0.65*math.exp(-T/1.6) end
	if e.arranca then a*=0.35+1.1*math.max(0,S(T*(self.st=="Struggle" and 3.1 or 1.5)))^3 end
	local boca=q.boca+q.bamp*(0.5+0.5*S(T*(q.caos>0.4 and 9 or 2.2))) local torc,peito=0,0
	if alvo.ruge then local g=sm(0.35,0.9,T)*(1-sm(2.3,3,T)) boca+=0.55*g*(1+0.1*S(T*38)) peito=0.22*g if alvo.torce then torc=0.16*S(T*2.2)*sm(0,0.6,T) a*=1+0.8*sm(2.4,2.8,T)*(1-sm(3.1,3.9,T)) end end
	boca=math.max(boca,self.boca) local cv=self.curvas
	for _,it in self.b do
		local kd,o,sd,x=it[2],it[3],it[4],it[5] local p,y,r=0,0,0
		if kd=="corpo" then
			if est=="polvo" then p=0.1*S(t+o)*(0.4+q.a*3) y=0.05*S(t*0.6)
			elseif est=="caranguejo" then r=0.05*S(t) p=0.04*S(t*0.5)+q.garra*0.1
			elseif est=="cavalo" then p=a*0.5*S(t-o*e.fase)*(0.4+o)+q.caos*0.1*S(T*11-o*2) y=a*0.35*S(t*0.7-o)
			elseif e.raia then if it.cauda then y=a*0.55*S(t*0.7-o*3.2) p=a*0.35*S(t-o*3) else p=a*0.22*S(t+1.2-o) end
			else local N=it.n y=a*S(t-o*e.fase)*(e.cab+(1.25-e.cab)*o^1.3)*(8.1/(N+2))*self.corpo+q.curva*C(o*3.4)*(5.4/N) r=torc*S(o*3.1+T)
				if it.i==1 then if e.rolo then r+=e.rolo*S(T*1.1) end p+=peito elseif o<0.3 then p-=peito*0.35 end
				if e.vert then p+=e.vert*a*S(t*0.8-o*3.4+0.8)*(6/(N+2)) end end
			if cv then p-=cv[it.i] or 0 elseif self.curva~=0 then p-=self.curva end
		elseif kd=="boca" then p=-boca
		elseif kd=="asa" then r=-sd*((a*1.9+0.02)*S(t-o*0.95)*(0.55+0.32*o)+0.05*q.abre) p=a*0.55*C(t-o*0.95)*(0.4+0.3*o)
		elseif kd=="veu" then p=a*0.9*S(t-1.6-o*1.1)-0.05 y=sd*(0.05+a*0.4*S(t*0.8-o)) r=sd*a*0.4*S(t*0.9-o)
		elseif kd=="fin" then local u=t*e.pf+o*1.4 local m=e.pa*q.fin r=-sd*(m*S(u)+q.abre*0.42) y=sd*m*0.8*C(u) p=m*0.35*C(u+0.6)
		elseif kd=="dorsal" then if est=="cavalo" then y=0.3*S(T*34)*(0.5+q.fin) elseif o>0 then r=-(a*1.15+0.03)*S(t-o*1.05) p=(0.34-0.42*q.abre)+0.07*S(T*1.7-o*0.9)+q.caos*0.1*S(T*7-o) else y=-a*0.45*S(t-1.8) p=-0.14*q.abre+0.02*S(T*2) end
		elseif kd=="tent" then local u=t*0.9-o*0.85+x*1.9 local cu=(a*1.15+0.05)*S(u) y=(a*0.7+0.03)*C(u*0.8+x)
			if q.abre<0 then cu+=(o<2 and 1.4 or -0.35)*q.abre else cu+=q.abre*(0.24-0.05*o) end cu+=q.caos*0.2*S(T*3+x*2.4) p=cu*C(it.ang) r=-cu*S(it.ang)
		elseif kd=="perna" then local u=t*1.6+x*2.1+(sd>0 and 0 or PI) local lf=math.max(0,S(u)) local am=q.a*2 if o==0 then r=-sd*am*0.55*lf y=am*0.45*C(u) elseif o==1 then r=sd*am*0.4*lf else r=sd*am*0.3*lf end
		elseif kd=="remo" then p=0.25*S(t*2)*(0.3+q.a*2) y=sd*0.2*C(t*2)
		elseif kd=="braco" then local g=q.garra p=0.55*g+0.05*S(t) y=sd*(0.18*g+0.05*S(t*0.7)) r=-sd*0.25*g
		elseif kd=="garra" then local g=q.garra p=0.35*g+0.03*S(t)+q.caos*0.12*S(T*7+sd) y=-sd*0.1*g
		elseif kd=="pinca" then y=sd*(0.1+0.22*(0.5+0.5*S(T*(q.caos>0.4 and 8 or 1.7)+sd))*(0.5+q.garra))
		elseif kd=="olho" then p=0.1*S(T*1.3+sd) y=0.12*S(T*0.9+sd*0.4)
		elseif kd=="puff" then it[1].Transform=cfn(it[7]*(x*((q.infla+0.05*S(T*3))*0.336*self.escala))) continue end
		local g=kd=="corpo" and self.rumo it[1].Transform=g and it[7]*(g[it.i]*ang(p,y,-r))*it[6] or it[7]*ang(p,y,-r)*it[6]
	end
end
function F:Destroy() table.clear(self.b) end
return F
