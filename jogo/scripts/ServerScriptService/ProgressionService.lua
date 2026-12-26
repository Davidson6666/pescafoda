-- ProgressionService: ilhas descobertas, bloqueio das rotas, viagem rápida e coleta das peças. Sem parede invisível: a correnteza devolve o barco errado.
local RS=game:GetService("ReplicatedStorage") local Players=game:GetService("Players") local CS=game:GetService("CollectionService")
local B=require(RS.Shared.BoatConfig) local Q=require(RS.Shared.QuestConfig) local DS=require(script.Parent.DataService) local BS=require(script.Parent.BoatService) local QS=require(script.Parent.QuestService) local EQ=require(script.Parent.EquipmentService) local EV=require(script.Parent.Eventos)
local S={} local V=Vector3.new local J=RS.Remotes.JourneyUpdated local aviso={}
local function chega(pl,il) pcall(function() pl:RequestStreamAroundAsync(il.Chegada,4) end) local ch=pl.Character if ch and ch.Parent then local h=ch:FindFirstChildOfClass("Humanoid") if h then h.Sit=false end task.wait() ch:PivotTo(CFrame.new(il.Chegada+V(math.random(-4,4),2,math.random(-4,4)))) end end
function S.Viajar(pl,id)
	local d,il=DS.Perfil(pl),B.Ilha[id] if not il or not il.Chegada then return {ok=false,motivo="invalido"} end if not d.Ilhas.Descobertas[id] then return {ok=false,motivo="trancado"} end if not EQ.Livre(pl) then return {ok=false,motivo="pescando"} end
	BS.Guardar(pl) chega(pl,il) d.Ilhas.Atual=id DS.Mudou(pl) EV.Disparar(pl,"mudou") return {ok=true} end
local function renasce(pl,ch) ch:WaitForChild("HumanoidRootPart",10) local t=0 while not DS.Pronto(pl) and t<20 do t+=task.wait(0.2) end local d=DS.Perfil(pl) if not d or not ch.Parent then return end local il=B.Ilha[d.Ilhas.Atual] if il and il.Id~="PortoMareBaixa" and il.Chegada then task.wait(0.3) if pl.Character==ch then chega(pl,il) end end end
local function liga(pl) pl.CharacterAdded:Connect(function(c) renasce(pl,c) end) if pl.Character then task.spawn(renasce,pl,pl.Character) end end
Players.PlayerAdded:Connect(liga) for _,p in Players:GetPlayers() do liga(p) end Players.PlayerRemoving:Connect(function(p) aviso[p]=nil end)
local function avisa(pl,m) local t=os.clock() if t-(aviso[pl] or -9)>5 then aviso[pl]=t J:FireClient(pl,m) end end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace:WaitForChild("World"):WaitForChild("Boats")}
local function abordo(ch,r) local h=ch:FindFirstChildOfClass("Humanoid") return (h and h.SeatPart~=nil) or workspace:Raycast(r.Position,V(0,-9,0),rp)~=nil end
task.spawn(function() while true do task.wait(0.4)
	for _,m in CS:GetTagged("BarcoPilotavel") do local s=m:FindFirstChild("DriverSeat") if s then local x=s.Position.X local volta=m:GetAttribute("Volta")
		for id,ro in B.Rotas do
			if x>ro.X0 and x<ro.X1 then local pl=s.Occupant and Players:GetPlayerFromCharacter(s.Occupant.Parent) local d=pl and DS.Perfil(pl)
				if pl and not volta and not (d and d.Ilhas.Rotas[id] and B.Aguenta(m.Name,id)) then m:SetAttribute("Volta",x<(ro.X0+ro.X1)/2 and -1 or 1) avisa(pl,{bloqueio=id}) end
			elseif volta and (x<ro.X0-55 or x>ro.X1+55) then m:SetAttribute("Volta",nil) end end end end
	for _,pl in Players:GetPlayers() do local d=DS.Perfil(pl) local ch=pl.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") if d and r and DS.Pronto(pl) then local p=r.Position
		for id,ro in B.Rotas do if not d.Ilhas.Rotas[id] and p.X>ro.X0+70 and p.X<ro.X1-70 and not abordo(ch,r) then avisa(pl,{correnteza=true}) chega(pl,B.Ilha[d.Ilhas.Atual]) end end
		for _,il in B.Ilhas do if il.Centro and (V(p.X,0,p.Z)-il.Centro).Magnitude<il.Raio then
			if not d.Ilhas.Descobertas[il.Id] then for id,ro in B.Rotas do if ro.Para==il.Id and d.Ilhas.Rotas[id] then d.Ilhas.Descobertas[il.Id]=true d.Ilhas.Atual=il.Id DS.Mudou(pl,true) J:FireClient(pl,{descobriu=il.Id}) EV.Disparar(pl,"mudou") end end
			elseif d.Ilhas.Atual~=il.Id then d.Ilhas.Atual=il.Id DS.Mudou(pl) EV.Disparar(pl,"mudou") end end end
		if d.Tutorial.Estado=="Completed" and p.X<460 and p.Z>200 then for i,q in Q.Pecas do if (V(p.X,0,p.Z)-q).Magnitude<=Q.RaioPeca and p.Y<30 then QS.PegarPeca(pl,i) end end end
	end end end end)
return S
