-- TutorialService: as 3 etapas do começo. O estado fica no perfil e só avança quando a ação aconteceu de verdade no servidor.
local RS=game:GetService("ReplicatedStorage") local T=require(RS.Shared.TutorialConfig) local DS=require(script.Parent.DataService) local EQ=require(script.Parent.EquipmentService) local EC=require(script.Parent.EconomyService) local MK=require(script.Parent.FishMarketService) local NP=require(script.Parent.NPCService) local EV=require(script.Parent.Eventos)
local S={}
function S.Estado(pl) local d=DS.Perfil(pl) return d and d.Tutorial.Estado end
-- primeira pesca: passo a passo dentro da etapa 2/3
function S.EmPesca(pl) return S.Estado(pl)=="CatchFirstFish" end
function S.Passo(pl,x) local d=DS.Perfil(pl) if not d or d.Tutorial.Pesca==x then return end d.Tutorial.Pesca=x pl:SetAttribute("IntroPesca",x) DS.Mudou(pl) end
local function vai(pl,novo,extra) local d=DS.Perfil(pl) if not d or d.Tutorial.Estado==novo then return end d.Tutorial.Estado=novo pl:SetAttribute("Tutorial",novo) if novo=="CatchFirstFish" then S.Passo(pl,"FishingIntro_Cast") end DS.Mudou(pl,true) RS.Remotes.TutorialStateUpdated:FireClient(pl,novo,extra) EV.Disparar(pl,"mudou") end
S.Ir=vai
local function vazia(d) return next(d.InventoryFish)==nil end
-- ao carregar: retoma na mesma etapa; se o peixe sumiu, volta uma casa em vez de travar
function S.Retomar(pl) local d=DS.Perfil(pl) if not d then return end local e=d.Tutorial.Estado
	if e=="NotStarted" then d.Tutorial.Estado="GetStarterRod" elseif e=="SellFirstFish" and vazia(d) then d.Tutorial.Estado="CatchFirstFish" end
	if d.Tutorial.Estado~="Completed" and d.Tutorial.Estado~="GetStarterRod" and not d.Equipment.Rods.Rod_Bamboo then d.Tutorial.Estado="GetStarterRod" end
	pl:SetAttribute("Tutorial",d.Tutorial.Estado) if d.Tutorial.Estado=="CatchFirstFish" then d.Tutorial.Pesca=nil S.Passo(pl,"FishingIntro_Cast") end RS.Remotes.TutorialStateUpdated:FireClient(pl,d.Tutorial.Estado,{retomou=true}) EV.Disparar(pl,"mudou") end
-- uma vara por jogador, só perto do Dário
function S.PegarVara(pl) local d=DS.Perfil(pl) if not NP.PertoDe(pl,"CaptainDario") then return {ok=false,motivo="longe"} end if d.Equipment.Rods.Rod_Bamboo then return {ok=false,motivo="tem"} end
	EQ.DarVara(pl,"Rod_Bamboo") if d.Tutorial.Estado=="GetStarterRod" or d.Tutorial.Estado=="NotStarted" then vai(pl,"CatchFirstFish") end return {ok=true} end
-- primeiro peixe: fácil e rápido
function S.Forcado(pl) if S.Estado(pl)=="CatchFirstFish" then return T.PeixesFaceis[math.random(#T.PeixesFaceis)] end end
-- venda simples: o servidor escolhe o primeiro peixe pescado
function S.VenderPrimeiro(pl) local d=DS.Perfil(pl) if d.Tutorial.Estado~="SellFirstFish" then return {ok=false,motivo="invalido"} end
	local m,me for _,x in d.InventoryFish do if not m or x.CaughtAt<m.CaughtAt then m=x end end if not m then vai(pl,"CatchFirstFish") return {ok=false,motivo="vazio"} end
	return MK.Vender(pl,"lista",{m.UniqueId},true) end
EV.Ouvir(function(pl,tipo)
	local e=S.Estado(pl)
	if tipo=="pescou" and e=="CatchFirstFish" then S.Passo(pl,"FishingIntro_Complete") vai(pl,"SellFirstFish")
	elseif tipo=="vendeu" and e=="SellFirstFish" then local d=DS.Perfil(pl) local p=not d.Tutorial.Premio d.Tutorial.Premio=true if p then EC.Creditar(pl,T.Premio.Coins,"tutorial") end vai(pl,"Completed",{premio=p and T.Premio.Coins or 0}) end
end)
DS.AoCarregar.Event:Connect(function(pl) if pl.Parent then S.Retomar(pl) end end) for _,p in game:GetService("Players"):GetPlayers() do if DS.Pronto(p) then S.Retomar(p) end end
return S
