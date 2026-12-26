-- EconomyService: calcula o valor dos peixes e é o único lugar que mexe em moedas.
local RS=game:GetService("ReplicatedStorage") local EC=require(RS.Shared.EconomyConfig) local FD=require(RS.Shared.FishDatabase) local DS=require(script.Parent.DataService)
local E={}
local function fator(c,x,faixa) local m=(faixa[1]+faixa[2])/2 return math.clamp((x/m)^c.Expoente,c.Min,c.Max) end
function E.Valor(id,categoria,kg,metros)
	local e=FD.Especies[id] local v=(EC.Base[id] or EC.BasePadrao)*(EC.Raridade[e.Raridade] or 1)*(EC.Categoria[categoria] or 1)*fator(EC.Peso,kg,e.Kg)*fator(EC.Tamanho,metros,e.Metros)
	return math.max(EC.ValorMinimo,math.floor(v+0.5))
end
function E.Saldo(pl) local d=DS.Perfil(pl) return d and d.Coins or 0 end
local function valido(n) return typeof(n)=="number" and n==n and n>=0 and n<=EC.MoedasMaximas and n%1==0 end
function E.Creditar(pl,n,motivo) local d=DS.Perfil(pl) if not d or not valido(n) then return false end d.Coins=math.min(EC.MoedasMaximas,d.Coins+n) DS.Mudou(pl,true) RS.Remotes.CoinsUpdated:FireClient(pl,d.Coins,n,motivo) return true end
-- para as lojas de varas, iscas e barcos
function E.Debitar(pl,n,motivo) local d=DS.Perfil(pl) if not d or not valido(n) or d.Coins<n then return false end d.Coins-=n DS.Mudou(pl,true) RS.Remotes.CoinsUpdated:FireClient(pl,d.Coins,-n,motivo) return true end
return E
