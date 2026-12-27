-- BoatService: compra, escolha e chamada do barco de cada jogador. Um barco por pessoa no mar.
local RS=game:GetService("ReplicatedStorage") local Players=game:GetService("Players") local CS=game:GetService("CollectionService")
local B=require(RS.Shared.BoatConfig) local Q=require(RS.Shared.QuestConfig) local DS=require(script.Parent.DataService) local EC=require(script.Parent.EconomyService) local EQ=require(script.Parent.EquipmentService) local EV=require(script.Parent.Eventos)
local S={} local meu={} local MOD=game:GetService("ServerStorage"):WaitForChild("Assets"):WaitForChild("Boats") local mar=workspace:WaitForChild("World"):WaitForChild("Boats") local V=Vector3.new
-- missões da ilha feitas = o estaleiro libera a venda
function S.Liberado(d,b) return d.Ilhas.Descobertas[b.Ilha]==true and not b.EmBreve and (b.Preco<=0 or Q.IlhaCompleta(b.Ilha,d)) end
function S.Comprar(pl,id)
	local d,b=DS.Perfil(pl),B.Barco[id] if not b or b.Preco<=0 then return {ok=false,motivo="invalido"} end if d.Boats.Meus[id] then return {ok=false,motivo="tem"} end if not S.Liberado(d,b) then return {ok=false,motivo="trancado"} end
	if not EC.Debitar(pl,b.Preco,"barco") then return {ok=false,motivo="moedas"} end
	d.Boats.Meus[id]=true local nova=b.Rota and not d.Ilhas.Rotas[b.Rota] if nova then d.Ilhas.Rotas[b.Rota]=true end DS.Mudou(pl,true)
	if nova then RS.Remotes.JourneyUpdated:FireClient(pl,{rota=b.Rota,barco=id}) end EV.Disparar(pl,"mudou") return {ok=true,rota=nova and b.Rota or nil}
end
function S.Equipar(pl,id) local d=DS.Perfil(pl) if not B.Barco[id] or not d.Boats.Meus[id] then return {ok=false,motivo="invalido"} end if d.Boats.Atual~=id then S.Guardar(pl) end d.Boats.Atual=id DS.Mudou(pl) EV.Disparar(pl,"mudou") return {ok=true} end
function S.Guardar(pl) local m=meu[pl] meu[pl]=nil if m then m:Destroy() end end
function S.Meu(pl) return meu[pl] end
local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude
local function doca(pl,pos,b,mo) -- a doca livre mais perto
	local d=DS.Perfil(pl) local best,bd,il op.FilterDescendantsInstances={pl.Character,meu[pl]} local tam=mo:GetExtentsSize() local cx=V(math.max(9,(b.Larg or 8)+1),8,math.max(24,tam.Z-2)) local lim=b.Grande and 420 or B.DistanciaDoca
	for _,i in B.Ilhas do if i.Docas and d.Ilhas.Descobertas[i.Id] then for _,p in (b.Grande and i.DocasGrandes or i.Docas) do if b.Grande then p+=V(0,0,(p.Z<0 and -1 or 1)*(b.Larg/2+1)) end local q=(V(p.X,0,p.Z)-V(pos.X,0,pos.Z)).Magnitude if q<=lim and (not bd or q<bd) and #workspace:GetPartBoundsInBox(CFrame.new(p+V(0,3,0))*CFrame.Angles(0,i.DocaOlha,0),cx,op)==0 then best,bd,il=p,q,i end end end end return best,il
end
-- submarino: entra pela escotilha de cima e, ao levantar, sai no convés
function S.Embarque(m,dono) if not m:GetAttribute("SaiPorCima") then return end local root=m.PrimaryPart local st=root:FindFirstChild("PlayerStand") local a=Instance.new("Attachment") a.Name="Escotilha" a.Position=V(0,13.6,1) a.Parent=root
	local pp=Instance.new("ProximityPrompt") pp.ActionText="Entrar" pp.ObjectText="Escotilha" pp.MaxActivationDistance=11 pp.RequiresLineOfSight=false pp.KeyboardKeyCode=Enum.KeyCode.E pp.GamepadKeyCode=Enum.KeyCode.ButtonX pp.Parent=a
	local seats={} for _,s in m:GetDescendants() do if s:IsA("Seat") or s:IsA("VehicleSeat") then seats[#seats+1]=s end end
	pp.Triggered:Connect(function(q) local h=q.Character and q.Character:FindFirstChildOfClass("Humanoid") if not h or h.Health<=0 or h.SeatPart then return end local d=m.DriverSeat if q==dono and not d.Occupant then d:Sit(h) return end for _,s in seats do if s~=d and not s.Occupant then s:Sit(h) return end end end)
	for _,s in seats do local ult s:GetPropertyChangedSignal("Occupant"):Connect(function() local o=s.Occupant if o then ult=o elseif ult then local c=ult.Parent ult=nil task.delay(0.05,function() if c and c.Parent and m.Parent and st then c:PivotTo(st.WorldCFrame*CFrame.new(math.random(-1,1),3.2,0)) end end) end end) end end
-- mergulhar e subir: só o dono, sentado no comando, em água funda
function S.Mergulhar(pl) local m=meu[pl] local h=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid") if not m or not m:GetAttribute("Mergulha") or not h or h.SeatPart~=m:FindFirstChild("DriverSeat") then return {ok=false,motivo="invalido"} end if m:GetAttribute("Mergulho") then m:SetAttribute("Mergulho",nil) return {ok=true,fundo=false} end
	local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true local p=m:GetPivot().Position local q=workspace:Raycast(V(p.X,20,p.Z),V(0,-120,0),rp) if q and q.Position.Y>-15 then return {ok=false,motivo="raso"} end m:SetAttribute("Mergulho",true) return {ok=true,fundo=true} end
function S.Chamar(pl)
	local d=DS.Perfil(pl) local ch=pl.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local h=ch and ch:FindFirstChildOfClass("Humanoid") if not r or not h or h.Health<=0 then return {ok=false,motivo="invalido"} end
	if not EQ.Livre(pl) then return {ok=false,motivo="pescando"} end if d.Tutorial.Estado~="Completed" then return {ok=false,motivo="trancado"} end
	local id=d.Boats.Atual local mo=MOD:FindFirstChild(id) if not d.Boats.Meus[id] or not mo then return {ok=false,motivo="invalido"} end
	local p,il=doca(pl,r.Position,B.Barco[id],mo) if not p then return {ok=false,motivo="longe"} end
	h.Sit=false S.Guardar(pl) local m=mo:Clone() m:SetAttribute("Dono",pl.UserId) m:SetAttribute("DonoNome",pl.DisplayName) m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
	for _,x in m:GetDescendants() do if x:IsA("BasePart") then x.Anchored=true end end m:PivotTo(CFrame.new(p.X,-(m:GetAttribute("LinhaDagua") or 1),p.Z)*CFrame.Angles(0,il.DocaOlha,0)) m.Parent=mar meu[pl]=m
	local seat=m:WaitForChild("DriverSeat") seat:GetPropertyChangedSignal("Occupant"):Connect(function() local o=seat.Occupant local q=o and Players:GetPlayerFromCharacter(o.Parent) if q and q~=pl then task.defer(function() o.Sit=false end) end end)
	S.Embarque(m,pl) CS:AddTag(m,"Barco") CS:AddTag(m,"BarcoPilotavel") pcall(function() pl:RequestStreamAroundAsync(p,3) end) task.wait(0.25)
	if ch.Parent and m.Parent then ch:PivotTo(seat.CFrame*CFrame.new(0,3,0)) task.wait(0.1) if m.Parent and h.Health>0 then seat:Sit(h) end end return {ok=true}
end
-- barcos públicos voltam sozinhos para o píer; barco próprio esquecido longe é guardado
local casa={} for _,m in CS:GetTagged("BarcoPilotavel") do if not m:GetAttribute("Dono") then casa[m]={cf=m:GetPivot(),t=0} end end
task.spawn(function() while true do task.wait(5) for m,c in casa do local s=m:FindFirstChild("DriverSeat") if s and not s.Occupant and (m:GetPivot().Position-c.cf.Position).Magnitude>30 then c.t+=5 if c.t>=75 then c.t=0 local _,y=c.cf:ToOrientation() m:SetAttribute("NovoRumo",y) m:PivotTo(c.cf) end else c.t=0 end end
	for pl,m in meu do local s=m:FindFirstChild("DriverSeat") local r=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") if not s then meu[pl]=nil elseif not s.Occupant and r and (r.Position-s.Position).Magnitude>420 then S.Guardar(pl) end end end end)
Players.PlayerRemoving:Connect(S.Guardar)
return S
