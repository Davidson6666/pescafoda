-- FishMarketService: a venda. O cliente só diz QUAIS peixes; existência, dono, preço e proteção são conferidos aqui.
local RS=game:GetService("ReplicatedStorage") local CS=game:GetService("CollectionService")
local IC=require(RS.Shared.InventoryConfig) local DS=require(script.Parent.DataService) local IV=require(script.Parent.FishInventoryService) local EC=require(script.Parent.EconomyService) local AE=require(script.Parent.AntiExploitFishingService)
local EV=require(script.Parent.Eventos) local M={} local ocupado={}
-- devolve o NPC que compra peixes mais perto, ou nil
function M.Perto(pl) local r=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") if not r then return false end for _,v in CS:GetTagged("VendedorDePeixes") do if (v:GetPivot().Position-r.Position).Magnitude<=IC.DistanciaVenda then return v:GetAttribute("NPCId") or v.Name end end return false end
-- modo "lista": vende os uids pedidos. modo "comuns": o servidor monta a lista. forte: o jogador confirmou o aviso de peixe especial
function M.Vender(pl,modo,uids,forte)
	if ocupado[pl] or not AE.Pode(pl,"Venda") then return {ok=false,motivo="espera"} end
	if not DS.Pronto(pl) then return {ok=false,motivo="carregando"} end
	local npc=M.Perto(pl) if not npc then return {ok=false,motivo="longe"} end
	ocupado[pl]=true
	local ok,r=pcall(function()
		local d=DS.Perfil(pl) local lista,visto={},{}
		if modo=="comuns" then for u,x in d.InventoryFish do if IC.PodeVendaRapida(x) then lista[#lista+1]=u end end
		elseif modo=="lista" and typeof(uids)=="table" then
			local n=0 for _,u in uids do n+=1 if n>IC.LoteMaximo then return {ok=false,motivo="invalido"} end if typeof(u)~="string" or #u>40 then return {ok=false,motivo="invalido"} end
				if not visto[u] then visto[u]=true local x=d.InventoryFish[u] if x then if IC.Especial(x) and forte~=true then return {ok=false,motivo="confirmar"} end lista[#lista+1]=u end end end
		else return {ok=false,motivo="invalido"} end
		if #lista==0 then return {ok=false,motivo="vazio"} end
		local fora=IV.Remover(pl,lista) local tot=0 local mares={} for _,x in fora do tot+=x.SellValue local m=x.CaughtRegion or "?" mares[m]=(mares[m] or 0)+1 end -- sai da bolsa primeiro, paga depois, sem pausa no meio
		EC.Creditar(pl,tot,"venda") local r={ok=true,n=#fora,total=tot,saldo=d.Coins} EV.Disparar(pl,"vendeu",{n=#fora,total=tot,npc=npc,mares=mares}) return r
	end)
	ocupado[pl]=nil if not ok then warn("[Mercado]",r) return {ok=false,motivo="erro"} end return r
end
game:GetService("Players").PlayerRemoving:Connect(function(p) ocupado[p]=nil end)
return M
