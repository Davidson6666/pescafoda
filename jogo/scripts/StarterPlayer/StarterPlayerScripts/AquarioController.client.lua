-- AquarioController: dá vida ao aquário do museu com todas as espécies (mesmo módulo de animação do mar).
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService")
local FA=require(RS.Shared.Modules.FishAnimator)
local tanque=workspace:WaitForChild("World"):WaitForChild("Islands"):WaitForChild("PortoMareBaixa"):WaitForChild("Aquario",60) if not tanque then return end
local agua=tanque:WaitForChild("Agua",60) if not agua then return end
local pasta=Instance.new("Folder") pasta.Name="PeixesDoAquario" pasta.Parent=workspace
local list={} local i=0
for _,g in RS:WaitForChild("Assets"):WaitForChild("Fish"):GetChildren() do for _,f in g:GetChildren() do
	local m=f:Clone() for _,d in m:GetDescendants() do if d.Name=="Veu" then d.Transparency=0 end end local s=m:GetExtentsSize() local L=math.max(s.X,s.Y,s.Z) m:ScaleTo(math.clamp(L^0.5*1.35,2,6.2)/L) m.Parent=pasta
	i+=1 local chao=f.Name=="Caranguejo_azul" or f.Name=="Polvo_de_recife"
	list[i]={m=m,a=FA.new(m),x=(math.random()-.5)*0.8,dir=i%2==0 and 1 or -1,z=((i*0.37)%1-.5),y=chao and -0.40 or ((i*0.61)%1-.45)*0.62,v=chao and 1 or 2.2+math.random()*1.8,f=math.random()*6,yaw=0}
end end
local t=0
Run.RenderStepped:Connect(function(dt)
	if not agua.Parent then return end
	local c=workspace.CurrentCamera.CFrame.Position if (c-agua.Position).Magnitude>170 then return end
	t+=dt local S=agua.Size
	for _,q in list do
		q.x+=q.dir*q.v*dt/S.X if q.x>0.40 then q.dir=-1 elseif q.x<-0.40 then q.dir=1 end
		local alvo=q.dir>0 and -math.pi/2 or math.pi/2 q.yaw+=(alvo-q.yaw)*math.min(1,dt*3)
		q.m:PivotTo(agua.CFrame*CFrame.new(q.x*S.X,q.y*S.Y+math.sin(t*0.7+q.f)*0.35,q.z*S.Z*0.72)*CFrame.Angles(0,q.yaw,0)) q.a:Step(dt)
	end
end)
