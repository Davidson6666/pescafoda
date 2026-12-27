-- FightSim: a luta em passos fixos de 1/60 s com sorteio por semente.
-- O servidor manda no resultado. O cliente roda a mesma conta para responder na hora ao dedo.
local C=require(script.Parent.Parent.FishingConfig).Luta
local S={} S.__index=S
-- p: parâmetros da espécie. o: {semente, forca (vara), tamanho (razão de peso), bonus}
function S.new(p,o)
	local s=setmetatable({p=p,r=Random.new(o.semente),t=0,ac=0,tensao=C.Inicio,vel=0,prog=o.bonus or 0,fase=1,puxando=false,troca=0.55,lado=0,alvoLado=0,trocaLado=0.4,alto=0,baixo=0,hold=false,fim=nil,n=0},S)
	s.tam=math.clamp(o.tamanho or 1,0.6,2.8)
	s.larg=p.TensionTolerance+math.clamp((o.forca or 0)/150,0,1)*12
	s.min=C.Centro-s.larg/2 s.max=C.Centro+s.larg/2
	s.dur=p.FightDuration*(0.88+0.12*s.tam)/(1+math.clamp((o.forca or 0)/150,0,1)*0.25)
	s.forca=p.PullStrength*(0.9+0.1*s.tam)
	return s
end
function S:Zona() if self.tensao>self.max then return "alta" elseif self.tensao<self.min then return "baixa" end return "segura" end
function S:passo()
	local p,dt=self.p,C.Passo self.t+=dt self.n+=1
	-- fases: peixe lendário e mítico muda de jeito conforme cansa
	local f=math.min(p.Fases,1+math.floor(self.prog/100*p.Fases)) if f>self.fase then self.fase=f self.troca=0.5 self.puxando=false end
	local kF=self.fase==2 and 1.12 or 1 local kD=self.fase==2 and 0.6 or (self.fase==3 and 1.25 or 1) local kI=self.fase==2 and 0.65 or (self.fase==3 and 1.1 or 1)
	self.troca-=dt
	if self.troca<=0 then self.puxando=not self.puxando self.troca=(self.puxando and p.PullDuration*kD or p.PullInterval*kI)*self.r:NextNumber(0.75,1.3) end
	self.trocaLado-=dt if self.trocaLado<=0 then self.trocaLado=self.r:NextNumber(0.6,1.4)/p.DirectionChangeRate self.alvoLado=self.r:NextNumber(-1,1) end
	self.lado+=(self.alvoLado-self.lado)*math.min(1,dt*(self.puxando and 3.2 or 1.4))
	local px=self.puxando and self.forca*kF or 0
	local alvo=self.hold and C.Sobe*(p.KSobe or 1)*(0.85+px*0.75) or -C.Desce*(p.KDesce or 1)*(1-math.min(px*0.42,0.75))
	self.vel+=(alvo-self.vel)*math.min(1,dt*p.Resposta)
	self.tensao=math.clamp(self.tensao+self.vel*dt,0,100)
	local z=self:Zona() local g=100/self.dur
	if z=="segura" then self.prog+=g*(self.hold and C.GanhoSegurando or C.GanhoSoltando)*dt
	elseif z=="alta" then self.prog+=g*C.GanhoFora*dt
	else self.prog=math.max(0,self.prog-p.EscapeRate*dt) end
	self.alto=self.tensao>=99.5 and self.alto+dt or math.max(0,self.alto-dt*2)
	self.baixo=self.tensao<=C.LimiteFuga and self.baixo+dt or math.max(0,self.baixo-dt*2)
	if self.prog>=100 then self.prog=100 self.fim="Capturado"
	elseif self.alto>=(p.Arrebenta or C.Arrebenta) then self.fim="Arrebentou"
	elseif self.baixo>=(p.Fuga or C.Fuga) or self.t>=C.TempoMax then self.fim="Escapou" end
end
function S:Step(dt) self.ac+=math.min(dt,0.25) while self.ac>=C.Passo and not self.fim do self.ac-=C.Passo self:passo() end end
return S
