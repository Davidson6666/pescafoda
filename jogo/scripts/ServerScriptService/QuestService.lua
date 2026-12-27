-- QuestService: conta o progresso das missões e entrega cada recompensa uma única vez.
local RS=game:GetService("ReplicatedStorage") local Q=require(RS.Shared.QuestConfig) local DS=require(script.Parent.DataService) local EC=require(script.Parent.EconomyService) local EQ=require(script.Parent.EquipmentService) local EV=require(script.Parent.Eventos)
local S={}
local function dia(d) local h=Q.Dia(os.time()) if d.Daily.Dia~=h then d.Daily={Dia=h,P={},Feitas={}} end end
local function ativa(q,d)
	if d.Tutorial.Estado~="Completed" then return false end
	if q.Grupo=="Principais" then return d.Ilhas.Descobertas[q.Ilha]==true end
	if q.Grupo=="Diarias" then dia(d) for _,x in Q.DoDia(d.Daily.Dia) do if x.Id==q.Id then return true end end return false end return true
end
S.Ativa=ativa S.Dia=dia
-- quanto um acontecimento vale para a missão
local function vale(q,tipo,x)
	if tipo=="pescou" then
		if q.Mar and x.CaughtRegion~=q.Mar then return 0 end
		if q.Tipo=="pescar" then return 1 elseif q.Tipo=="raridade" then return q.Lista[x.Rarity] and 1 or 0 elseif q.Tipo=="categoria" then return q.Lista[x.Category] and 1 or 0 elseif q.Tipo=="especie" then return table.find(q.Lista,x.SpeciesId) and 1 or 0 elseif q.Tipo=="peso" then return x.WeightKg>=q.Min and 1 or 0 end
	elseif tipo=="vendeu" then if q.Tipo=="vendermar" then return x.npc==q.NPC and x.mares and x.mares[q.Mar] or 0 elseif q.Tipo=="vender" then return x.n elseif q.Tipo=="ganhar" then return x.total end end return 0
end
local prontas={} -- já avisadas nesta sessão
local function confere(pl,d) local a=prontas[pl] or {} prontas[pl]=a for id,q in Q.Todas do if not a[id] and ativa(q,d) and not Q.Feita(q,d) and Q.Progresso(q,d)>=q.Alvo then a[id]=true RS.Remotes.ObjectiveUpdated:FireClient(pl,{pronta=id}) end end end
EV.Ouvir(function(pl,tipo,x)
	local d=DS.Perfil(pl) if not d then return end
	if tipo=="pescou" or tipo=="vendeu" then for id,q in Q.Todas do if ativa(q,d) and not Q.Feita(q,d) then local v=vale(q,tipo,x) if v>0 then local p=q.Grupo=="Diarias" and d.Daily.P or d.Quests.P p[id]=math.min(q.Alvo,(p[id] or 0)+v) end end end if tipo=="pescou" then local s=d.Quests.Seco or {} d.Quests.Seco=s for id,q in Q.Todas do if q.Ajuda and ativa(q,d) and Q.Falou(q,d) and not Q.Feita(q,d) then s[id]=table.find(q.Lista,x.SpeciesId) and 0 or (s[id] or 0)+1 end end end DS.Mudou(pl) confere(pl,d) EV.Disparar(pl,"mudou")
	elseif tipo=="peca" then confere(pl,d) end
end)
-- o jogador ouviu a história da missão (perto do NPC certo)
function S.Ouviu(pl,q) local d=DS.Perfil(pl) if not ativa(q,d) or Q.Falou(q,d) then return end local f=d.Quests.Falou or {} d.Quests.Falou=f f[q.Id]=true if q.Isca then if (d.Equipment.Baits[q.Isca] or 0)<=0 then EQ.DarIsca(pl,q.Isca,3) end EQ.EquiparIsca(pl,q.Isca) end DS.Mudou(pl,true) confere(pl,d) EV.Disparar(pl,"mudou") end
function S.PegarPeca(pl,i) local d=DS.Perfil(pl) local q=Q.Todas.P1_PecasDoEstaleiro local k=tostring(i) if not d or not DS.Pronto(pl) or not Q.Pecas[i] or d.Quests.Pecas[k] or not ativa(q,d) or Q.Feita(q,d) then return false end d.Quests.Pecas[k]=true DS.Mudou(pl,true) RS.Remotes.ObjectiveUpdated:FireClient(pl,{peca=i,n=Q.Progresso(q,d),alvo=q.Alvo}) EV.Disparar(pl,"peca") EV.Disparar(pl,"mudou") return true end
function S.Receber(pl,id)
	local d,q=DS.Perfil(pl),Q.Todas[id] if not q or not ativa(q,d) then return {ok=false,motivo="invalido"} end if Q.Feita(q,d) then return {ok=false,motivo="feita"} end if Q.Progresso(q,d)<q.Alvo then return {ok=false,motivo="falta"} end
	local f=q.Grupo=="Diarias" and d.Daily.Feitas or d.Quests.Feitas f[id]=true DS.Mudou(pl,true) -- marca antes de pagar
	local p=q.Premio if p.XP then d.FishingXP+=p.XP end for i,n in p.Iscas or {} do EQ.DarIsca(pl,i,n) end if p.Coins then EC.Creditar(pl,p.Coins,"missao") end
	EV.Disparar(pl,"mudou") return {ok=true,ilha=q.Grupo=="Principais" and Q.IlhaCompleta(q.Ilha,d) and q.Ilha or nil}
end
game:GetService("Players").PlayerRemoving:Connect(function(p) prontas[p]=nil end)
return S
