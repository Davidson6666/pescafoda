-- InventoryConfig: regras da Bolsa de Pesca, da venda e da coleção.
local I={}
I.Capacidade=300        -- peixes na bolsa; cheia, a vara não lança
I.VagasAquario=6        -- peixes marcados com "Exibir no aquário"
I.LoteMaximo=300        -- peixes por venda
I.DistanciaVenda=26     -- distância máxima do vendedor (conferida no servidor)
I.ProtegeRaridade={["Lendário"]=true,["Mítico"]=true}                    -- entram na bolsa já protegidos
I.ProtegeCategoria={["Lendário"]=true,["Mítico"]=true}
I.EspecialCategoria={["Troféu"]=true,["Lendário"]=true,["Mítico"]=true}  -- pedem confirmação forte e nunca entram na venda rápida
I.VendaRapida={Comum=true}                                                -- raridades do botão "Vender comuns não favoritos"
function I.NasceProtegido(f) return I.ProtegeRaridade[f.Rarity]==true or I.ProtegeCategoria[f.Category]==true end
function I.Especial(f) return f.IsFavorite or f.IsProtected or f.DisplaySlot~=nil or I.ProtegeRaridade[f.Rarity]==true or I.EspecialCategoria[f.Category]==true end
function I.PodeVendaRapida(f) return I.VendaRapida[f.Rarity]==true and not I.Especial(f) end
I.Mares={MarDaVila="Mar da Vila",Transicao="Rota dos Recifes",RecifeSolar="Recife Solar"}
I.OrdemMares={"MarDaVila","Transicao","RecifeSolar"}
return I
