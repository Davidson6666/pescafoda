-- RewardService: ponte entre a pesca e o perfil. Captura vira peixe na bolsa, registro no Fishdex e XP. Moeda só vem da venda.
local DS=require(script.Parent.DataService) local IV=require(script.Parent.FishInventoryService) local DX=require(script.Parent.FishdexService)
local QC=require(game:GetService("ReplicatedStorage").Shared.QuestConfig) local EV=require(script.Parent.Eventos) local R={}
R.Entrar=DS.Entrar R.Sair=DS.Sair
function R.Consolo(pl,xp) local d=DS.Perfil(pl) if d then d.FishingXP+=xp DS.Mudou(pl) end end
-- contador escondido de lances válidos sem Mítico (nunca mostrado ao jogador)
function R.Sorte(pl) local d=DS.Perfil(pl) return d and {n=d.SemMitico} end
function R.GuardaSorte(pl,n) local d=DS.Perfil(pl) if d then d.SemMitico=n end end
-- peixes que as missões abertas fazem aparecer mais
function R.Ajuda(pl) local d=DS.Perfil(pl) return d and QC.PesoDasMissoes(d) end
function R.Cheia(pl) return IV.Cheia(pl) end
-- devolve {novo,recorde,anterior,uid,protegido}
function R.Conceder(pl,f,mar)
	local d=DS.Perfil(pl) if not d then return {} end
	local p=IV.Criar(pl,f,mar) local x=DX.Registrar(pl,p) d.FishingXP+=f.xp d.Captures+=1 DS.Mudou(pl) EV.Disparar(pl,"pescou",p)
	return {novo=x.nova,recorde=x.recPeso or x.recTamanho,recPeso=x.recPeso,recTamanho=x.recTamanho,anterior=x.anterior,uid=p.UniqueId,protegido=p.IsProtected}
end
function R.Recorde(pl,f) return DX.Global(pl,f.id,f.kg) end
return R
