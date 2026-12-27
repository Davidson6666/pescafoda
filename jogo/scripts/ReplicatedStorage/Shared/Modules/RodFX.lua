-- RodFX: efeitos leves de cada vara (só no cliente). Quase nada em repouso; aparecem na briga com o peixe.
-- RodFX.new(modelo, attachmentDaPonta) devolve uma função(tensao, dt) ou nil
local RS=game:GetService("ReplicatedStorage") local M={}
local NS,NR,V=NumberSequence.new,NumberRange.new,Vector3.new
local function emi(par,t) local e=Instance.new("ParticleEmitter") e.Rate=0 for k,v in t do e[k]=v end e.Parent=par return e end
local function att(m,p) local a=Instance.new("Attachment") a.Position=p a.Parent=m.PrimaryPart return a end
local function luz(a,c,b,r) local l=Instance.new("PointLight") l.Color=c l.Brightness=b l.Range=r l.Shadows=false l.Parent=a return l end
function M.new(m,ponta)
	if not game:GetService("RunService"):IsClient() then return nil end
	local I=require(RS.Shared.FishingConfig).Img local n=m.Name local C=Color3.fromRGB
	if n=="Rod_Misty" then
		local a=att(m,V(0,1.62,1.04)) local l=luz(a,C(95,240,220),0.9,9) local e=emi(ponta,{Texture=I.Brilho,Lifetime=NR(0.6,1.1),Speed=NR(0.2,0.6),SpreadAngle=Vector2.new(180,180),Size=NS(0.16,0),Transparency=NS(0.25,1),LightEmission=1,LightInfluence=0,Color=ColorSequence.new(C(110,255,232))}) local t=0
		return function(x,dt) t+=dt l.Brightness=0.8+0.25*math.sin(t*2.3)+math.max(0,x)*0.8 e.Rate=x>0.25 and 8 or 0 end
	elseif n=="Rod_Glacial" then
		local e=emi(ponta,{Texture=I.Nevoa,Lifetime=NR(0.6,1),Speed=NR(0.3,0.9),SpreadAngle=Vector2.new(180,180),Size=NS(0.25,0.9),Transparency=NS(0.72,1),LightInfluence=0.6,Color=ColorSequence.new(C(205,240,255))}) local f=emi(ponta,{Texture=I.Cintilar,Lifetime=NR(0.4,0.8),Speed=NR(0.4,1.2),SpreadAngle=Vector2.new(180,180),Size=NS(0.22,0),LightEmission=0.8,LightInfluence=0,Color=ColorSequence.new(C(190,240,255))})
		return function(x) e.Rate=x>0.2 and 9 or 0 f.Rate=x>0.45 and 8 or 0 end
	elseif n=="Rod_Volcanic" then
		local a=att(m,V(0.3,2.4,0.38)) local b=att(m,V(-0.3,2.4,0.38)) local c=att(m,V(0,1.3,-0.7)) local l=luz(c,C(255,130,50),0,8) local v={}
		for i,q in {a,b} do v[i]=emi(q,{Texture=I.Nevoa,Lifetime=NR(0.5,0.9),Speed=NR(1.6,2.8),SpreadAngle=Vector2.new(14,14),Size=NS(0.18,0.95),Transparency=NS(0.55,1),LightInfluence=0.8,Color=ColorSequence.new(C(196,186,186))}) end
		local z=emi(ponta,{Texture=I.Brilho,Lifetime=NR(0.5,1),Speed=NR(0.5,1.6),SpreadAngle=Vector2.new(180,180),Acceleration=V(0,1.6,0),Size=NS(0.13,0),LightEmission=1,LightInfluence=0,Color=ColorSequence.new(C(255,150,60))})
		return function(x) local f=x>0.5 for _,q in v do q.Rate=f and 10 or 0 end z.Rate=f and 9 or 0 l.Brightness=math.max(0,x)*1.6 end
	elseif n=="Rod_Abyssal" then
		local a=att(m,V(0,2.6,0.95)) local l=luz(a,C(110,232,255),0.7,8) local e=emi(ponta,{Texture=I.Anel,Lifetime=NR(0.7),Speed=NR(0.01),Size=NS(0.1,1.5),Transparency=NS(0.35,1),LightEmission=1,LightInfluence=0,Color=ColorSequence.new(C(176,140,255))}) local t=0
		return function(x,dt) t+=dt l.Brightness=0.6+0.4*math.max(0,math.sin(t*2)) e.Rate=x>0.3 and 2.5 or 0 end
	end
end
return M
