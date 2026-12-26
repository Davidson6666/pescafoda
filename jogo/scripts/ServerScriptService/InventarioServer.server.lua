-- InventarioServer: liga os pedidos dos jogadores aos serviços. Todo pedido tem limite por segundo.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local R=RS.Remotes
local DS=require(script.Parent.DataService) local IV=require(script.Parent.FishInventoryService) local MK=require(script.Parent.FishMarketService) local AE=require(script.Parent.AntiExploitFishingService)
local function lista(t) local l={} for _,x in t do l[#l+1]=x end return l end
local function retrato(pl) local d=DS.Perfil(pl) if not d then return nil end return {pronto=DS.Pronto(pl),Coins=d.Coins,FishingXP=d.FishingXP,Captures=d.Captures,Fish=lista(d.InventoryFish),Fishdex=d.Fishdex,Records=d.Records,Equipment=d.Equipment,Collection=d.Collection} end
R.RequestInventoryData.OnServerInvoke=function(pl) if not AE.Pode(pl,"Dados") then return nil end return retrato(pl) end
R.RequestSellFish.OnServerInvoke=function(pl,modo,uids,forte) return MK.Vender(pl,modo,uids,forte) end
local function alterna(rem,fn) rem.OnServerInvoke=function(pl,uid) if not AE.Pode(pl,"Marca") or typeof(uid)~="string" then return nil end return fn(pl,uid) end end
alterna(R.RequestToggleFavorite,IV.Favorito) alterna(R.RequestToggleProtection,IV.Protegido) alterna(R.RequestToggleDisplay,IV.Exibir)
DS.AoCarregar.Event:Connect(function(pl) if pl.Parent then R.InventoryUpdated:FireClient(pl,{tudo=retrato(pl)}) end end)

-- ===== só no Studio: dar peixes de teste e zerar. Em produção este bloco nem cria o Remote =====
if Run:IsStudio() then
	local T=Instance.new("RemoteEvent") T.Name="TesteStudio" T.Parent=R
	local Roll=require(script.Parent.FishRollService) local Rew=require(script.Parent.RewardService) local FD=require(RS.Shared.FishDatabase) local EC=require(script.Parent.EconomyService)
	T.OnServerEvent:Connect(function(pl,acao,n)
		local d=DS.Perfil(pl) if not d then return end
		if acao=="peixes" then local ids={} for id in FD.Especies do ids[#ids+1]=id end local mares={"MarDaVila","Transicao","RecifeSolar"}
			for i=1,math.clamp(tonumber(n) or 12,1,300) do if IV.Cheia(pl) then break end local e=FD.Especies[ids[math.random(#ids)]] if i%3~=0 then e=FD.Especies[({"Sardinha","Palhaco","Borboleta","Papagaio","Caranguejo"})[math.random(5)]] end local f=Roll.Sortear({},e.Id) Rew.Conceder(pl,f,e.Mares[math.random(#e.Mares)]) end
		elseif acao=="zerar" then for _,w in {pl.Character,pl.Backpack} do for _,t in w:GetChildren() do if t:IsA("Tool") then t:Destroy() end end end local z=DS.Novo() for k in d do d[k]=nil end for k,v in z do d[k]=v end DS.Mudou(pl,true) R.InventoryUpdated:FireClient(pl,{tudo=retrato(pl)}) R.CoinsUpdated:FireClient(pl,d.Coins,0,"teste") end
	end)
end
