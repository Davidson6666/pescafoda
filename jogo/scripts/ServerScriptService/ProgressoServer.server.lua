-- ProgressoServer: liga os pedidos de tutorial, lojas, missões e barcos aos serviços e envia o progresso para a tela.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local R=RS.Remotes local P=script.Parent
local DS=require(P.DataService) local AE=require(P.AntiExploitFishingService) local EV=require(P.Eventos) local NP=require(P.NPCService) local EQ=require(P.EquipmentService) local TS=require(P.TutorialService) local QS=require(P.QuestService) local BS=require(P.BoatService) local PS=require(P.ProgressionService)
local function retrato(pl) local d=DS.Perfil(pl) if not d then return nil end QS.Dia(d) return {pronto=DS.Pronto(pl),Tutorial=d.Tutorial.Estado,Quests=d.Quests,Daily=d.Daily,Ilhas=d.Ilhas,Boats=d.Boats,Equipment=d.Equipment,XP=d.FishingXP} end
local sujo={} EV.Ouvir(function(pl,tipo) if tipo=="mudou" and not sujo[pl] then sujo[pl]=true task.delay(0.08,function() sujo[pl]=nil if pl.Parent then local t=retrato(pl) if t then R.ObjectiveUpdated:FireClient(pl,{tudo=t}) end end end) end end)
DS.AoCarregar.Event:Connect(function(pl) EV.Disparar(pl,"mudou") end)
R.RequestQuestData.OnServerInvoke=function(pl) if not AE.Pode(pl,"Prog") then return nil end return retrato(pl) end
-- todo pedido: limite por segundo, perfil carregado, um de cada vez e, nas lojas, estar perto do NPC certo
local ocup={}
local function liga(nome,servico,fn) R[nome].OnServerInvoke=function(pl,a)
	if ocup[pl] or not AE.Pode(pl,"Loja") then return {ok=false,motivo="espera"} end if not DS.Pronto(pl) then return {ok=false,motivo="carregando"} end if a~=nil and typeof(a)~="string" then return {ok=false,motivo="invalido"} end
	if servico and not NP.Perto(pl,servico) then return {ok=false,motivo="longe"} end
	ocup[pl]=true local ok,r=pcall(fn,pl,a) ocup[pl]=nil if not ok then warn("[Progresso]",nome,r) return {ok=false,motivo="erro"} end return r end end
liga("RequestNPCInteraction",nil,function(pl,id) local q=require(RS.Shared.QuestConfig).Todas[id] if q and q.NPC then if not NP.PertoDe(pl,q.NPC) then return {ok=false,motivo="longe"} end QS.Ouviu(pl,q) return {ok=true} end return {ok=id~=nil and NP.PertoDe(pl,id)} end)
liga("RequestClaimStarterRod",nil,TS.PegarVara) liga("RequestSellTutorialFish","Peixes",TS.VenderPrimeiro)
liga("RequestBuyRod",nil,function(pl,id) if not (NP.Perto(pl,"Varas") or NP.PertoDe(pl,"NaluBaitSeller")) then return {ok=false,motivo="longe"} end return EQ.ComprarVara(pl,id) end)
liga("RequestEquipRod",nil,EQ.EquiparVara) liga("RequestBuyBait","Iscas",EQ.ComprarIsca) liga("RequestEquipBait",nil,EQ.EquiparIsca)
liga("RequestBuyBoat","Barcos",BS.Comprar) liga("RequestEquipBoat",nil,BS.Equipar) liga("RequestCallBoat",nil,BS.Chamar) liga("RequestDive",nil,BS.Mergulhar) liga("RequestFastTravel",nil,PS.Viajar) liga("RequestClaimQuestReward",nil,QS.Receber)
game:GetService("Players").PlayerRemoving:Connect(function(p) ocup[p]=nil sujo[p]=nil end)
-- só no Studio: atalhos de teste
if Run:IsStudio() then local EC=require(P.EconomyService) local T=R:WaitForChild("TesteStudio",20) if T then T.OnServerEvent:Connect(function(pl,a,x) local d=DS.Perfil(pl) if not d then return end
	if a=="moedas" then EC.Creditar(pl,math.clamp(tonumber(x) or 1000,0,1e6),"teste") elseif a=="tutorial" and typeof(x)=="string" then if x~="GetStarterRod" and not d.Equipment.Rods.Rod_Bamboo then EQ.DarVara(pl,"Rod_Bamboo") end TS.Ir(pl,x)
	elseif a=="missoes" then for _,q in require(RS.Shared.QuestConfig).DaIlha("PortoMareBaixa") do d.Quests.P[q.Id]=q.Alvo if x=="tudo" then d.Quests.Feitas[q.Id]=true end end EV.Disparar(pl,"mudou") elseif a=="barco" and require(RS.Shared.BoatConfig).Barco[x] then d.Boats.Meus[x]=true d.Boats.Atual=x BS.Guardar(pl) EV.Disparar(pl,"mudou") elseif a=="vara" and require(RS.Shared.LojaConfig).Vara[x] then EQ.DarVara(pl,x) elseif a=="ilha" and require(RS.Shared.BoatConfig).Ilha[x] then d.Ilhas.Descobertas[x]=true d.Ilhas.Rotas.RouteToCoralina=true PS.Viajar(pl,x) elseif a=="zerar" then task.wait(0.1) BS.Guardar(pl) EQ.Entregar(pl) TS.Retomar(pl) end end) end end
