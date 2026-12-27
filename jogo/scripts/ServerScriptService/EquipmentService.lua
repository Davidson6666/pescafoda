-- EquipmentService: varas e iscas. A ferramenta na mão do jogador só nasce aqui.
local RS=game:GetService("ReplicatedStorage") local Players=game:GetService("Players")
local L=require(RS.Shared.LojaConfig) local DS=require(script.Parent.DataService) local EC=require(script.Parent.EconomyService) local EV=require(script.Parent.Eventos)
local E={} local LIVRE={Idle=true,Equipped=true,Cooldown=true}
function E.Livre(pl) local e=pl.Character and pl.Character:GetAttribute("PescaEstado") return e==nil or LIVRE[e]==true end
local function tira(pl) for _,w in {pl:FindFirstChildOfClass("Backpack"),pl.Character} do for _,t in w:GetChildren() do if t:IsA("Tool") and t:GetAttribute("Vara") then t:Destroy() end end end end
-- põe a vara certa na mochila; naMao: já equipa
function E.Entregar(pl,naMao)
	local d=DS.Perfil(pl) local ch=pl.Character local mo=pl:FindFirstChildOfClass("Backpack") if not d or not ch or not mo or not DS.Pronto(pl) then return end
	local v=L.Vara[d.Equipment.Rod] if not v or not d.Equipment.Rods[v.Id] then tira(pl) return end
	local tem for _,w in {mo,ch} do for _,t in w:GetChildren() do if t:IsA("Tool") and t:GetAttribute("Vara")==v.Id then tem=t end end end
	if not tem then tira(pl) tem=Instance.new("Tool") tem.Name=v.Nome tem.RequiresHandle=false tem.CanBeDropped=false tem.ToolTip=v.Nome tem.TextureId="rbxassetid://92026069655272" tem:SetAttribute("Vara",v.Id) tem.Parent=mo end
	ch:SetAttribute("Isca",d.Equipment.Bait)
	if naMao then local h=ch:FindFirstChildOfClass("Humanoid") if h and h.Health>0 and tem.Parent~=ch then h:EquipTool(tem) end end
end
function E.DarVara(pl,id) local d=DS.Perfil(pl) if not d or not L.Vara[id] then return false end d.Equipment.Rods[id]=true d.Equipment.Rod=id DS.Mudou(pl,true) E.Entregar(pl,true) EV.Disparar(pl,"mudou") return true end
function E.ComprarVara(pl,id)
	local d,v=DS.Perfil(pl),L.Vara[id] if not v then return {ok=false,motivo="invalido"} end if d.Equipment.Rods[id] then return {ok=false,motivo="tem"} end
	if v.Preco<=0 or not d.Ilhas.Descobertas[v.Ilha] then return {ok=false,motivo="trancado"} end if not E.Livre(pl) then return {ok=false,motivo="pescando"} end
	if not EC.Debitar(pl,v.Preco,"vara") then return {ok=false,motivo="moedas"} end d.Equipment.Rods[id]=true DS.Mudou(pl,true) EV.Disparar(pl,"mudou") return {ok=true} -- quem escolhe se já usa é o jogador
end
function E.EquiparVara(pl,id) local d=DS.Perfil(pl) if not d.Equipment.Rods[id] or not L.Vara[id] then return {ok=false,motivo="invalido"} end if not E.Livre(pl) then return {ok=false,motivo="pescando"} end d.Equipment.Rod=id DS.Mudou(pl) E.Entregar(pl,true) EV.Disparar(pl,"mudou") return {ok=true} end
-- iscas
function E.DarIsca(pl,id,n) local d=DS.Perfil(pl) if not d or not L.Isca[id] then return end local b=d.Equipment.Baits if b[id]~=-1 then b[id]=math.min(L.MaximoIsca,(b[id] or 0)+n) end DS.Mudou(pl) EV.Disparar(pl,"mudou") end
function E.ComprarIsca(pl,id) local d,v=DS.Perfil(pl),L.Isca[id] if not v or v.Qtd<=0 then return {ok=false,motivo="invalido"} end if not d.Ilhas.Descobertas[v.Ilha] then return {ok=false,motivo="trancado"} end if (d.Equipment.Baits[id] or 0)+v.Qtd>L.MaximoIsca then return {ok=false,motivo="cheio"} end
	if not EC.Debitar(pl,v.Preco,"isca") then return {ok=false,motivo="moedas"} end E.DarIsca(pl,id,v.Qtd) return {ok=true} end
function E.EquiparIsca(pl,id) local d=DS.Perfil(pl) local n=d.Equipment.Baits[id] if not L.Isca[id] or not n or n==0 then return {ok=false,motivo="invalido"} end d.Equipment.Bait=id DS.Mudou(pl) if pl.Character then pl.Character:SetAttribute("Isca",id) end EV.Disparar(pl,"mudou") return {ok=true} end
-- gasta uma isca quando um peixe morde; acabou, volta para a minhoca
function E.UsarIsca(pl) local d=DS.Perfil(pl) if not d then return end local q=d.Equipment local n=q.Baits[q.Bait] if n==-1 then return end n=(n or 0)-1 q.Baits[q.Bait]=n>0 and n or nil if n<=0 then q.Bait="Bait_Worm" if pl.Character then pl.Character:SetAttribute("Isca","Bait_Worm") end end DS.Mudou(pl) EV.Disparar(pl,"mudou") end
local function liga(pl) pl.CharacterAdded:Connect(function(ch) ch:WaitForChild("Humanoid",10) pl:WaitForChild("Backpack",10) task.wait() E.Entregar(pl) end) if pl.Character then task.spawn(E.Entregar,pl) end end
Players.PlayerAdded:Connect(liga) for _,p in Players:GetPlayers() do liga(p) end DS.AoCarregar.Event:Connect(function(pl) if pl.Parent then E.Entregar(pl) end end)
return E
