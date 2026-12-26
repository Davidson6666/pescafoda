-- EconomyConfig: todos os números do dinheiro. Só configuração; quem calcula e paga é o EconomyService, no servidor.
-- Valor do peixe = Base da espécie x Raridade x Categoria x Peso x Tamanho
local E={}
E.Base={Sardinha=8,Palhaco=10,Borboleta=14,Papagaio=18,Caranguejo=17,Baiacu=20,Barracuda=28,RaiaDourada=40,Cavalo=45,Polvo=47,Enguia=63,TubaraoCoral=77,TubaraoFantasma=217,RaiaImperatriz=250,Leviata=200}
E.BasePadrao=10 -- espécie nova que ainda não está na lista
E.Raridade={Comum=1,Incomum=1.5,Raro=3,["Épico"]=6,["Lendário"]=12,["Mítico"]=25}
E.Categoria={Normal=1,Grande=1.35,Gigante=2,["Troféu"]=4,["Lendário"]=12,["Mítico"]=100}
-- peso e tamanho comparados com a média da espécie: (valor/média)^Expoente, dentro dos limites
E.Peso={Expoente=0.5,Min=0.6,Max=2.5}
E.Tamanho={Expoente=0.5,Min=0.8,Max=1.5}
E.ValorMinimo=1 E.MoedasMaximas=1e9
E.MoedasIniciais=0
return E
