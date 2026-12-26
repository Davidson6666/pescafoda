-- BarcosServer: navegação básica. Qualquer Model com a tag "BarcoPilotavel" flutua e obedece ao VehicleSeat.
local CS=game:GetService("CollectionService") local Run=game:GetService("RunService")
local W=require(game.ReplicatedStorage.Shared.Config.WorldConfig)
local boats={}
local function setup(m)
	local root=m:WaitForChild("Boat_Root") local seat=m:WaitForChild("DriverSeat")
	local att=Instance.new("Attachment") att.Name="Controle" att.Parent=root
	local lv=Instance.new("LinearVelocity") lv.Attachment0=att lv.RelativeTo=Enum.ActuatorRelativeTo.World lv.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector lv.Parent=root
	local ao=Instance.new("AlignOrientation") ao.Mode=Enum.OrientationAlignmentMode.OneAttachment ao.Attachment0=att ao.Responsiveness=12 ao.Parent=root
	for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.Anchored=false end end
	local mass=root.AssemblyMass lv.MaxForce=mass*260 ao.MaxTorque=mass*9000
	local _,y=root.CFrame:ToOrientation()
	boats[m]={root=root,seat=seat,lv=lv,ao=ao,yaw=y,sp=0,max=m:GetAttribute("Velocidade") or 26,wl=m:GetAttribute("LinhaDagua") or 1}
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local h=seat.Occupant local pl=h and game.Players:GetPlayerFromCharacter(h.Parent)
		if root:IsDescendantOf(workspace) and not root.Anchored then root:SetNetworkOwner(pl) end
	end)
end
for _,m in CS:GetTagged("BarcoPilotavel") do task.spawn(setup,m) end
CS:GetInstanceAddedSignal("BarcoPilotavel"):Connect(setup) CS:GetInstanceRemovedSignal("BarcoPilotavel"):Connect(function(m) boats[m]=nil end)
local t=0
Run.Heartbeat:Connect(function(dt)
	t+=dt local onda=(W.Clima[workspace:GetAttribute("Clima") or "Limpo"] or W.Clima.Limpo).onda
	for m,b in boats do
		if b.root.Parent then
			local thr=b.seat.Occupant and b.seat.ThrottleFloat or 0 local st=b.seat.Occupant and b.seat.SteerFloat or 0
			local alvo=thr*b.max*(thr<0 and 0.4 or 1)
			local nr=m:GetAttribute("NovoRumo") if nr then m:SetAttribute("NovoRumo",nil) b.yaw=nr b.sp=0 end
			-- rota bloqueada: a correnteza vira a proa e leva o barco de volta (-1 oeste, 1 leste)
			local vo=m:GetAttribute("Volta") if vo then st=0 alvo=24 local q=(vo<0 and math.pi/2 or -math.pi/2)-b.yaw q=(q+math.pi)%(2*math.pi)-math.pi b.yaw+=q*math.min(1,dt*2.2) end
			b.sp+=(alvo-b.sp)*math.min(1,dt*(math.abs(alvo)>math.abs(b.sp) and 0.9 or 0.6))
			b.yaw-=st*dt*(0.35+0.75*math.min(1,math.abs(b.sp)/b.max))*(b.sp<-1 and -1 or 1)
			local p=b.root.Position local ph=p.X*0.03+p.Z*0.04
			local y=W.NivelDoMar-b.wl+math.sin(t*1.3+ph)*(0.12+0.7*onda)
			local pitch=math.sin(t*1.1+ph)*(0.012+0.05*onda)+b.sp/b.max*0.055 local roll=math.sin(t*0.9+ph*1.7)*(0.018+0.07*onda)+st*b.sp/b.max*0.12
			-- captura mítica por perto: o mar empurra os barcos por uns 20 s
			local ag=m:GetAttribute("Agito") if ag then local q=workspace:GetServerTimeNow()-ag if q>24 then m:SetAttribute("Agito",nil) else local f=math.min(q/3,1)*math.clamp((24-q)/6,0,1) y+=math.sin(t*2.1+ph*2)*1.1*f pitch+=math.sin(t*1.9+ph)*0.11*f roll+=math.sin(t*1.6+ph*1.3)*0.17*f end end
			local dir=CFrame.Angles(0,b.yaw,0).LookVector
			b.lv.VectorVelocity=Vector3.new(dir.X*b.sp,math.clamp((y-p.Y)*4,-14,14),dir.Z*b.sp)
			b.ao.CFrame=CFrame.Angles(0,b.yaw,0)*CFrame.Angles(pitch,0,-roll)
		end
	end
end)
