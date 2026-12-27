-- RodRig: curva a vara conforme a tensão (0 a 1) na direção da linha, gira a carretilha. Só visual, no cliente.
-- local r=RodRig.new(modelo); r:SetTension(0.7); r:SetBend(direçãoMundo); r:SetReel(velocidade); r:Step(dt)
local R={} R.__index=R
function R.new(model)
	local s=setmetatable({m=model,alvo=0,v=0,x=0,giro=0,vel=0,b={},t=0,dir=Vector3.new(0,0,-1),d=Vector3.new(0,0,-1),imp=0},R)
	s.root=model.PrimaryPart
	local rc=s.root.CFrame
	for _,n in {"Rod_Base","Rod_Mid","Rod_Tip"} do local b=model:FindFirstChild(n,true) s.b[#s.b+1]={b=b,rel=rc:ToObjectSpace(b.WorldCFrame),inv=rc:ToObjectSpace(b.WorldCFrame).Rotation:Inverse()} end
	s.reel=model:FindFirstChild("ReelJoint",true) s.tip=model:FindFirstChild("LineAttachment",true)
	s.tipOff=s.tip and s.tip.CFrame or CFrame.identity
	s.flex=model:GetAttribute("Flex") or 1 s.fase=math.random()*6 s.fx=require(script.Parent.RodFX).new(model)
	return s
end
function R:SetTension(x) self.alvo=math.clamp(x,-0.4,1.15) end
function R:SetReel(v) self.vel=v end
-- direção (mundo) para onde a linha puxa a ponta
function R:SetBend(w) local l=self.root.CFrame:VectorToObjectSpace(w) l=Vector3.new(l.X,0,l.Z) if l.Magnitude>0.05 then self.dir=l.Unit end end
function R:Kick(v) self.v+=v end
function R:Break() self.v=-11 self.alvo=0 end
function R:Step(dt)
	dt=math.min(dt,1/20) self.t+=dt
	local a=(self.alvo-self.x)*130-self.v*11 self.v+=a*dt self.x+=self.v*dt
	self.d=self.d:Lerp(self.dir,math.min(1,dt*9))
	-- parada, a ponta respira um pouquinho
	local calma=1-math.min(1,math.abs(self.x)*3) local sx,sz=math.sin(self.t*1.7+self.fase)*0.018*calma*self.flex,math.sin(self.t*1.1+self.fase)*0.012*calma*self.flex
	local tre=self.x>0.72 and math.sin(self.t*58)*0.016*(self.x-0.5)*2 or 0
	local eixo=Vector3.yAxis:Cross(self.d) if eixo.Magnitude<0.01 then eixo=Vector3.xAxis end eixo=eixo.Unit
	for i,q in self.b do q.T=CFrame.fromAxisAngle((q.inv*eixo).Unit,self.x*({0.13,0.46,0.62})[i]*(i==1 and 1 or 0.7+0.3*self.flex)+tre*i)*CFrame.Angles(sx*i,0,sz*i) q.b.Transform=q.T end
	self.giro+=self.vel*dt if self.reel then self.reel.Transform=CFrame.Angles(self.giro,0,0) end if self.fx then self.fx:Step(self.x,dt,self) end
end
-- ponto da vara (altura y, de -1 a 8.6) já com a curva, em CFrame do mundo
function R:Ponto(y) local a,b,c=self.b[1],self.b[2],self.b[3] local I=CFrame.identity local f=self.root.CFrame*a.rel*(a.T or I) if y<2.6 then return f*CFrame.new(0,y+1.1,0) end f=f*b.b.CFrame*(b.T or I) if y<5.6 then return f*CFrame.new(0,y-2.6,0) end return f*c.b.CFrame*(c.T or I)*CFrame.new(0,y-5.6,0) end
function R:Evento(q,pos) if self.fx then self.fx:Evento(q,pos) end end
-- posição animada da ponta. Usa a curva guardada: o motor zera Bone.Transform entre quadros
function R:Tip() local a,b,c=self.b[1],self.b[2],self.b[3] local I=CFrame.identity return (self.root.CFrame*a.rel*(a.T or I)*b.b.CFrame*(b.T or I)*c.b.CFrame*(c.T or I)*self.tipOff).Position end
return R
