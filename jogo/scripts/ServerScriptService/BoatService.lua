-- BoatService: compra, escolha e chamada do barco de cada jogador. Um barco por pessoa no mar.
local RS=game:GetService("ReplicatedStorage") local Players=game:GetService("Players") local CS=game:GetService("CollectionService")
local B=require(RS.Shared.BoatConfig) local Q=require(RS.Shared.QuestConfig) local DS=require(script.Parent.DataService) local EC=require(script.Parent.EconomyService) local EQ=require(script.Parent.EquipmentService) local EV=require(script.Parent.Eventos)
local S={} local meu={} local MOD=game:GetService("ServerStorage"):WaitForChild("Assets"):WaitForChild("Boats") local mar=workspace:WaitForChild("World"):WaitForChild("Boats") local V=Vector3.new
-- missões da ilha feitas = o estaleiro libera a venda
function S.Liberado(d,b) return d.Ilhas.Descobertas[b.Ilha]==true and not b.EmBreve and (b.Preco<=0 or Q.IlhaCompleta(b.Ilha,d)) end
function S.Comprar(pl,id)
	local d,b=DS.Perfil(pl),B.Barco[id] if not b or b.Preco<=0 then return {ok=false,motivo="invalido"} end if d.Boats.Meus[id] then return {ok=false,motivo="tem"} end if not S.Liberado(d,b) then return {ok=false,motivo="trancado"} end
	if not EC.Debitar(pl,b.Preco,"barco") then return {ok=false,motivo="moedas"} end
	d.Boats.Meus[id]=true d.Boats.Atual=id local nova=b.Rota and not d.Ilhas.Rotas[b.Rota] if nova then d.Ilhas.Rotas[b.Rota]=true end DS.Mudou(pl,true) S.Guardar(pl)
	if nova then RS.Remotes.JourneyUpdated:FireClient(pl,{rota=b.Rota,barco=id}) end EV.Disparar(pl,"mudou") return {ok=true,rota=nova and b.Rota or nil}
end
function S.Equipar(pl,id) local d=DS.Perfil(pl) if not B.Barco[id] or not d.Boats.Meus[id] then return {ok=false,motivo="invalido"} end if d.Boats.Atual~=id then S.Guardar(pl) end d.Boats.Atual=id DS.Mudou(pl) EV.Disparar(pl,"mudou") return {ok=true} end
function S.Guardar(pl) local m=meu[pl] meu[pl]=nil if m then m:Destroy() end end
function S.Meu(pl) return meu[pl] end
local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude
local function doca(pl,pos) -- a doca livre mais perto
	local d=DS.Perfil(pl) local best,bd,il op.FilterDescendantsInstances={pl.Character,meu[pl]}
	for _,i in B.Ilhas do if i.Docas and d.Ilhas.Descobertas[i.Id] then for _,p in i.Docas do local q=(V(p.X,0,p.Z)-V(pos.X,0,pos.Z)).Magnitude if q<=B.DistanciaDoca and (not bd or q<bd) and #workspace:GetPartBoundsInBox(CFrame.new(p+V(0,3,0))*CFrame.Angles(0,i.DocaOlha,0),V(9,8,24),op)==0 then best,bd,il=p,q,i end end end end return best,il
end
function S.Chamar(pl)
	local d=DS.Perfil(pl) local ch=pl.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local h=ch and ch:FindFirstChildOfClass("Humanoid") if not r or not h or h.Health<=0 then return {ok=false,motivo="invalido"} end
	if not EQ.Livre(pl) then return {ok=false,motivo="pescando"} end if d.Tutorial.Estado~="Completed" then return {ok=false,motivo="trancado"} end
	local id=d.Boats.Atual local mo=MOD:FindFirstChild(id) if not d.Boats.Meus[id] or not mo then return {ok=false,motivo="invalido"} end
	local p,il=doca(pl,r.Position) if not p then return {ok=false,motivo="longe"} end
	h.Sit=false S.Guardar(pl) local m=mo:Clone() m:SetAttribute("Dono",pl.UserId) m:SetAttribute("DonoNome",pl.DisplayName) m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
	for _,x in m:GetDescendants() do if x:IsA("BasePart") then x.Anchored=true end end m:PivotTo(CFrame.new(p.X,-(m:GetAttribute("LinhaDagua") or 1),p.Z)*CFrame.Angles(0,il.DocaOlha,0)) m.Parent=mar meu[pl]=m
	local seat=m:WaitForChild("DriverSeat") seat:GetPropertyChangedSignal("Occupant"):Connect(function() local o=seat.Occupant local q=o and Players:GetPlayerFromCharacter(o.Parent) if q and q~=pl then task.defer(function() o.Sit=false end) end end)
	CS:AddTag(m,"Barco") CS:AddTag(m,"BarcoPilotavel") pcall(function() pl:RequestStreamAroundAsync(p,3) end) task.wait(0.25)
	if ch.Parent and m.Parent then ch:PivotTo(seat.CFrame*CFrame.new(0,3,0)) task.wait(0.1) if m.Parent and h.Health>0 then seat:Sit(h) end end return {ok=true}
end
-- barcos públicos voltam sozinhos para o píer; barco próprio esquecido longe é guardado
local casa={} for _,m in CS:GetTagged("BarcoPilotavel") do if not m:GetAttribute("Dono") then casa[m]={cf=m:GetPivot(),t=0} end end
task.spawn(function() while true do task.wait(5) for m,c in casa do local s=m:FindFirstChild("DriverSeat") if s and not s.Occupant and (m:GetPivot().Position-c.cf.Position).Magnitude>30 then c.t+=5 if c.t>=75 then c.t=0 local _,y=c.cf:ToOrientation() m:SetAttribute("NovoRumo",y) m:PivotTo(c.cf) end else c.t=0 end end
	for pl,m in meu do local s=m:FindFirstChild("DriverSeat") local r=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") if not s then meu[pl]=nil elseif not s.Occupant and r and (r.Position-s.Position).Magnitude>420 then S.Guardar(pl) end end end end)
Players.PlayerRemoving:Connect(S.Guardar)
return S
