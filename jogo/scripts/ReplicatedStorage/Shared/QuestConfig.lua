-- QuestConfig: missões. Tipo: pescar, especies, pecas, vender (peixes vendidos), ganhar (moedas em vendas), raridade, categoria, peso.
-- vendermar (peixes do mar pedido vendidos ao NPC da missão), registrar (espécies da Lista no Fishdex), especie (pescar uma da Lista).
-- Isca: entra no anzol quando o jogador aceita a missão; se não tiver nenhuma, ganha 3.
-- Inicio: o que o NPC conta quando a missão começa. Depois: missão que precisa estar feita para o peixe pedido aparecer mais (Ajuda = quantas vezes mais).
-- Mar, Min e Lista são filtros opcionais. O progresso é contado só no servidor.
local Q={}
Q.Principais={
	{Id="P1_PrimeiraMare",Ilha="PortoMareBaixa",Nome="Primeira Maré",NPC="CaptainDario",Texto="Pesque 3 peixes no Mar da Vila.",Dica="Lance a vara na beira do mar.",Tipo="pescar",Mar="MarDaVila",Alvo=3,Folha=1,Icone=0,Premio={Coins=150,XP=40,Iscas={Bait_Shrimp=5}},Fim="Muito bem, pescador!"},
	{Id="P1_ColecaoDaVila",Ilha="PortoMareBaixa",Nome="Coleção da Vila",NPC="NiloFishMerchant",Texto="Registre 5 espécies no Fishdex.",Dica="Os Recifes Rasos têm peixes novos. De noite também!",Tipo="especies",Alvo=5,Folha=1,Icone=7,Premio={Coins=400,XP=80,Iscas={Bait_Shrimp=10}},Fim="Que coleção bonita!"},
	{Id="P1_PecasDoEstaleiro",Ilha="PortoMareBaixa",Nome="Peças do Estaleiro",NPC="LumaMechanic",Texto="Encontre 5 peças enferrujadas nos Recifes Rasos.",Dica="Vá de barco e passe perto delas.",Tipo="pecas",Alvo=5,Folha=2,Icone=2,Premio={Coins=700,XP=120,Iscas={Bait_Shrimp=10}},Fim="Era disso que eu precisava!"},
	{Id="P2_BoasVindas",Ilha="IlhaCoralina",Nome="Boas-vindas do Recife",NPC="KaiFishMerchant",Inicio="Opa, cara nova na ilha!\nMe traga 5 peixes do Recife Solar e eu apresento você para todo mundo.",Texto="Pesque 5 peixes do Recife Solar e venda ao Kai.",Dica="Qualquer peixe do Recife Solar serve.",Tipo="vendermar",Mar="RecifeSolar",Alvo=5,Folha=1,Icone=8,Premio={Coins=600,XP=120,Iscas={Bait_TropicalFruit=10}},Fim="Agora você é de casa! Leve estas frutas: a Nalu ensina a usar."},
	{Id="P2_CoresDoRecife",Ilha="IlhaCoralina",Nome="Cores do Recife",NPC="NaluBaitSeller",Inicio="Os peixes coloridos adoram fruta. Já pus no seu anzol!\nRegistre três: borboleta, papagaio e cavalo-marinho.",Texto="Registre o peixe-borboleta, o peixe-papagaio e o cavalo-marinho.",Dica="Use a fruta tropical. O cavalo-marinho só sai à noite.",Isca="Bait_TropicalFruit",Tipo="registrar",Lista={"Borboleta","Papagaio","Cavalo"},Alvo=3,Ajuda=2.5,Folha=1,Icone=11,Premio={Coins=1500,XP=200,Iscas={Bait_GlowLarva=10}},Fim="Que cores lindas! Estas larvas brilham no escuro. Guarde para a noite."},
	{Id="P2_NoiteNoRecife",Ilha="IlhaCoralina",Nome="Noite no Recife",NPC="KaiFishMerchant",Inicio="De noite tem uma luz correndo embaixo do píer.\nÉ a enguia-neon! Pus a larva luminosa no seu anzol.",Texto="Pesque uma enguia-neon à noite.",Dica="Use a larva luminosa que a Nalu deu.",Isca="Bait_GlowLarva",Tipo="especie",Lista={"Enguia"},Alvo=1,Depois="P2_CoresDoRecife",Ajuda=6,Folha=1,Icone=12,Premio={Coins=3000,XP=300,Iscas={Bait_TropicalFruit=10}},Fim="Uma enguia-neon de verdade! O Seu Jonas precisa saber disso."},
	{Id="P2_GiganteDoCoral",Ilha="IlhaCoralina",Nome="O Gigante do Coral",NPC="JonasMechanic",Inicio="Um bicho coberto de coral vive batendo\nnos meus barcos. Ele mora na água funda.\nVocê tem coragem?",Texto="Pesque o tubarão-de-coral na água funda.",Dica="Vá de barco até a água funda.",Tipo="especie",Lista={"TubaraoCoral"},Alvo=1,Depois="P2_CoresDoRecife",Ajuda=8,Fundo=Vector3.new(1470,0,30),Folha=2,Icone=4,Premio={Coins=6000,XP=500,Iscas={Bait_GlowLarva=10}},Fim="Ele existe mesmo! Com um pescador desses, já posso desenhar meu próximo barco."},
}
Q.Secundarias={
	{Id="S_PesoPesado",Nome="Peso Pesado",Texto="Pesque um peixe com mais de 5 kg.",Tipo="peso",Min=5,Alvo=1,Folha=1,Icone=1,Premio={Coins=200,XP=40}},
	{Id="S_CoisaRara",Nome="Coisa Rara",Texto="Pesque 1 peixe Raro ou melhor.",Tipo="raridade",Lista={Raro=true,["Épico"]=true,["Lendário"]=true,["Mítico"]=true},Alvo=1,Folha=1,Icone=2,Premio={Coins=250,XP=60,Iscas={Bait_Shrimp=5}}},
	{Id="S_BomCliente",Nome="Bom Freguês",Texto="Venda 25 peixes.",Tipo="vender",Alvo=25,Folha=1,Icone=8,Premio={Coins=300,XP=50}},
	{Id="S_LivroCheio",Nome="Livro Cheio",Texto="Registre 10 espécies no Fishdex.",Tipo="especies",Alvo=10,Folha=1,Icone=7,Premio={Coins=800,XP=150,Iscas={Bait_TropicalFruit=10}}},
}
-- 3 por dia, sorteadas pela data (iguais para todo mundo)
Q.PorDia=3
Q.Diarias={
	{Id="D_Pescar8",Nome="Pesca do Dia",Texto="Pesque 8 peixes.",Tipo="pescar",Alvo=8,Folha=1,Icone=0,Premio={Coins=120,XP=30}},
	{Id="D_Vender10",Nome="Banca Cheia",Texto="Venda 10 peixes.",Tipo="vender",Alvo=10,Folha=1,Icone=8,Premio={Coins=120,XP=30}},
	{Id="D_Grandes",Nome="Só os Grandes",Texto="Pesque 2 peixes Grandes ou maiores.",Tipo="categoria",Lista={Grande=true,Gigante=true,["Troféu"]=true,["Lendário"]=true,["Mítico"]=true},Alvo=2,Folha=1,Icone=1,Premio={Coins=180,XP=40}},
	{Id="D_Incomuns",Nome="Diferentões",Texto="Pesque 3 peixes Incomuns ou melhores.",Tipo="raridade",Lista={Incomum=true,Raro=true,["Épico"]=true,["Lendário"]=true,["Mítico"]=true},Alvo=3,Folha=1,Icone=2,Premio={Coins=180,XP=40}},
	{Id="D_Ganhar",Nome="Dia de Lucro",Texto="Ganhe 200 moedas vendendo peixes.",Tipo="ganhar",Alvo=200,Folha=1,Icone=8,Premio={Coins=150,XP=30,Iscas={Bait_Shrimp=5}}},
}
Q.Todas={} for _,l in {"Principais","Secundarias","Diarias"} do for _,q in Q[l] do q.Grupo=l Q.Todas[q.Id]=q end end
function Q.Dia(t) return math.floor(t/86400) end
function Q.DoDia(dia) local r=Random.new(dia*7919+13) local l=table.clone(Q.Diarias) for i=#l,2,-1 do local j=r:NextInteger(1,i) l[i],l[j]=l[j],l[i] end local o={} for i=1,math.min(Q.PorDia,#l) do o[i]=l[i] end return o end
function Q.DaIlha(ilha) local o={} for _,q in Q.Principais do if q.Ilha==ilha then o[#o+1]=q end end return o end
-- quanto falta. d = {Quests,Daily,Fishdex}: a mesma conta no servidor e na tela
function Q.Progresso(q,d) local n
	if q.Tipo=="especies" then n=0 for _ in d.Fishdex do n+=1 end elseif q.Tipo=="registrar" then n=0 for _,id in q.Lista do if d.Fishdex[id] then n+=1 end end elseif q.Tipo=="pecas" then n=0 for _ in d.Quests.Pecas do n+=1 end
	else n=(q.Grupo=="Diarias" and d.Daily.P or d.Quests.P)[q.Id] or 0 end return math.min(n,q.Alvo) end
function Q.Feita(q,d) return (q.Grupo=="Diarias" and d.Daily.Feitas or d.Quests.Feitas)[q.Id]==true end
-- o jogador já ouviu a história desta missão?
function Q.Falou(q,d) return not q.Inicio or (d.Quests.Falou or {})[q.Id]==true end
-- espécies que aparecem mais por causa das missões abertas: {especie=vezes}. Cada lance sem achar aumenta um pouco
function Q.PesoDasMissoes(d) local o for _,q in Q.Principais do if q.Ajuda and d.Ilhas.Descobertas[q.Ilha] and Q.Falou(q,d) and not d.Quests.Feitas[q.Id] and Q.Progresso(q,d)<q.Alvo and (not q.Depois or d.Quests.Feitas[q.Depois]) then o=o or {} for _,id in q.Lista do if q.Tipo~="registrar" or not d.Fishdex[id] then o[id]=q.Ajuda*(1+0.12*math.min(40,(d.Quests.Seco or {})[q.Id] or 0)) end end end end return o end
function Q.IlhaCompleta(ilha,d) local l=Q.DaIlha(ilha) if #l==0 then return false end for _,q in l do if not d.Quests.Feitas[q.Id] then return false end end return true end
-- peças enferrujadas (posição na água, perto dos Recifes Rasos)
Q.Pecas={Vector3.new(285,0,262),Vector3.new(345,0,268),Vector3.new(402,0,330),Vector3.new(352,0,392),Vector3.new(262,0,384)}
Q.RaioPeca=20
return Q
