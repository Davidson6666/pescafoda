-- BarcosServer: navegação básica. Qualquer Model com a tag "BarcoPilotavel" flutua e obedece ao VehicleSeat.
local CS=game:GetService("CollectionService") local Run=game:GetService("RunService")
local W=require(game.ReplicatedStorage.Shared.Config.WorldConfig)
local BC=require(game.ReplicatedStorage.Shared.BoatConfig)
local fundoP=RaycastParams.new() fundoP.FilterType=Enum.RaycastFilterType.Include fundoP.FilterDescendantsInstances={workspace.Terrain} fundoP.IgnoreWater=true
local boats={}
local function dir0(y) return CFrame.Angles(0,y,0).LookVector end
-- sentar é por botão, não por encostar: assim dá para pescar de pé no convés sem ser puxado para o banco
local function botoes(m) local alto=m:GetAttribute("SaiPorCima") for _,s in m:GetDescendants() do if s:IsA("Seat") or s:IsA("VehicleSeat") then s.CanTouch=false if alto then continue end local dir=s:IsA("VehicleSeat") local p=Instance.new("ProximityPrompt") p.Name="Sentar" p.ActionText=dir and "Pilotar" or "Sentar" p.ObjectText=BC.Barco[m.Name] and BC.Barco[m.Name].Nome or "Barco" p.KeyboardKeyCode=Enum.KeyCode.E p.GamepadKeyCode=Enum.KeyCode.ButtonX p.MaxActivationDistance=dir and 8 or 5 p.RequiresLineOfSight=false p.Parent=s
	local function v() p.Enabled=s.Occupant==nil end s:GetPropertyChangedSignal("Occupant"):Connect(v) v() p.Triggered:Connect(function(pl) local h=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid") if h and h.Health>0 and not h.SeatPart and not s.Occupant then if dir and m:GetAttribute("Dono") and m:GetAttribute("Dono")~=pl.UserId then return end s:Sit(h) end end) end end end
local function setup(m)
	local root=m:WaitForChild("Boat_Root") local seat=m:WaitForChild("DriverSeat")
	botoes(m) local att=Instance.new("Attachment") att.Name="Controle" att.Parent=root
	local lv=Instance.new("LinearVelocity") lv.Attachment0=att lv.RelativeTo=Enum.ActuatorRelativeTo.World lv.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector lv.Parent=root
	local ao=Instance.new("AlignOrientation") ao.Mode=Enum.OrientationAlignmentMode.OneAttachment ao.Attachment0=att ao.Responsiveness=12 ao.Parent=root
	for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.Anchored=false end end
	local mass=root.AssemblyMass lv.MaxForce=mass*260 ao.MaxTorque=mass*9000
	local _,y=root.CFrame:ToOrientation()
	boats[m]={root=root,seat=seat,lv=lv,ao=ao,yaw=y,sp=0,max=m:GetAttribute("Velocidade") or 26,wl=m:GetAttribute("LinhaDagua") or 1,bal=(BC.Barco[m.Name] or {}).Balanco or 1,giro=(BC.Barco[m.Name] or {}).Giro or 1,prof=0,tf=0}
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
			b.yaw-=st*b.giro*dt*(0.35+0.75*math.min(1,math.abs(b.sp)/b.max))*(b.sp<-1 and -1 or 1)
			local p=b.root.Position local ph=p.X*0.03+p.Z*0.04
			local y=W.NivelDoMar-b.wl+math.sin(t*1.3+ph)*(0.12+0.7*onda)*b.bal
			local pitch=math.sin(t*1.1+ph)*(0.012+0.05*onda)*b.bal+b.sp/b.max*0.055*math.min(1,b.bal+0.2) local roll=math.sin(t*0.9+ph*1.7)*(0.018+0.07*onda)*b.bal+st*b.sp/b.max*0.12
			-- captura mítica por perto: o mar empurra os barcos por uns 20 s
			local ag=m:GetAttribute("Agito") if ag then local q=workspace:GetServerTimeNow()-ag if q>24 then m:SetAttribute("Agito",nil) else local f=math.min(q/3,1)*math.clamp((24-q)/6,0,1) y+=math.sin(t*2.1+ph*2)*1.1*f pitch+=math.sin(t*1.9+ph)*0.11*f roll+=math.sin(t*1.6+ph*1.3)*0.17*f end end
			-- submarino: desce até perto do fundo, sem encostar; sozinho, sempre volta à tona
			if m:GetAttribute("Mergulha") then if m:GetAttribute("Mergulho") and not b.seat.Occupant then m:SetAttribute("Mergulho",nil) end b.tf-=dt if b.tf<=0 then b.tf=0.3 local mx=99 for _,k in {-14,0,14,26} do local q=p+dir0(b.yaw)*k local h=workspace:Raycast(Vector3.new(q.X,20,q.Z),Vector3.new(0,-120,0),fundoP) mx=math.min(mx,h and -h.Position.Y-7 or 60) end b.alvoP=m:GetAttribute("Mergulho") and math.clamp(mx,0,22) or 0 if m:GetAttribute("Mergulho") and mx<5 then m:SetAttribute("Mergulho",nil) end end
				b.prof+=((b.alvoP or 0)-b.prof)*math.min(1,dt*0.8) y-=b.prof end
			local dir=CFrame.Angles(0,b.yaw,0).LookVector
			b.lv.VectorVelocity=Vector3.new(dir.X*b.sp,math.clamp((y-p.Y)*4,-14,14),dir.Z*b.sp)
			b.ao.CFrame=CFrame.Angles(0,b.yaw,0)*CFrame.Angles(pitch,0,-roll)
		end
	end
end)
