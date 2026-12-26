-- FishInventoryService: os peixes individuais de cada jogador. Todo peixe nasce e morre aqui, no servidor.
local RS=game:GetService("ReplicatedStorage") local Http=game:GetService("HttpService")
local IC=require(RS.Shared.InventoryConfig) local DS=require(script.Parent.DataService) local R=RS.Remotes
local F={}
function F.Quantos(pl) local d=DS.Perfil(pl) local n=0 if d then for _ in d.InventoryFish do n+=1 end end return n end
function F.Cheia(pl) return F.Quantos(pl)>=IC.Capacidade end
function F.Pegar(pl,uid) local d=DS.Perfil(pl) return d and typeof(uid)=="string" and d.InventoryFish[uid] or nil end
-- f: resultado do FishRollService. mar: região onde a isca caiu
function F.Criar(pl,f,mar)
	local d=DS.Perfil(pl) if not d then return nil end local e=f.especie
	local x={UniqueId=Http:GenerateGUID(false),SpeciesId=f.id,SpeciesName=e.Nome,Rarity=e.Raridade,Category=f.categoria,SizeMeters=f.metros,WeightKg=f.kg,SellValue=f.valor,CaughtAt=os.time(),CaughtRegion=mar or "MarDaVila",IsFavorite=false,IsProtected=false}
	x.IsProtected=IC.NasceProtegido(x) d.InventoryFish[x.UniqueId]=x DS.Mudou(pl,x.IsProtected) R.InventoryUpdated:FireClient(pl,{add={x}}) return x
end
local function avisa(pl,x) DS.Mudou(pl) R.InventoryUpdated:FireClient(pl,{mod={x}}) end
function F.Favorito(pl,uid) local x=F.Pegar(pl,uid) if not x then return nil end x.IsFavorite=not x.IsFavorite avisa(pl,x) return x.IsFavorite end
function F.Protegido(pl,uid) local x=F.Pegar(pl,uid) if not x then return nil end x.IsProtected=not x.IsProtected avisa(pl,x) return x.IsProtected end
-- coleção: base do futuro aquário pessoal. Collection["1"]={UniqueId,DisplaySlot,SpeciesId,SizeMeters,WeightKg,ShowcaseScale}
local function tiraVitrine(d,x) if x.DisplaySlot then d.Collection[tostring(x.DisplaySlot)]=nil x.DisplaySlot=nil end end
function F.Exibir(pl,uid)
	local x=F.Pegar(pl,uid) if not x then return nil end local d=DS.Perfil(pl)
	if x.DisplaySlot then tiraVitrine(d,x) avisa(pl,x) return false end
	for i=1,IC.VagasAquario do local k=tostring(i) if not d.Collection[k] then x.DisplaySlot=i d.Collection[k]={UniqueId=uid,DisplaySlot=i,SpeciesId=x.SpeciesId,SizeMeters=x.SizeMeters,WeightKg=x.WeightKg,ShowcaseScale=1} avisa(pl,x) return true end end
	return "cheio"
end
-- tira vários de uma vez, sem esperar nada no meio: é isto que impede vender o mesmo peixe duas vezes
function F.Remover(pl,uids) local d=DS.Perfil(pl) local fora={} for _,u in uids do local x=d.InventoryFish[u] if x then tiraVitrine(d,x) d.InventoryFish[u]=nil fora[#fora+1]=x end end if #fora>0 then local l={} for i,x in fora do l[i]=x.UniqueId end DS.Mudou(pl,true) R.InventoryUpdated:FireClient(pl,{rem=l}) end return fora end
return F
