-- QuestConfig: missões. Tipo: pescar, especies, pecas, vender (peixes vendidos), ganhar (moedas em vendas), raridade, categoria, peso.
-- Mar, Min e Lista são filtros opcionais. O progresso é contado só no servidor.
local Q={}
Q.Principais={
	{Id="P1_PrimeiraMare",Ilha="PortoMareBaixa",Nome="Primeira Maré",NPC="CaptainDario",Texto="Pesque 3 peixes no Mar da Vila.",Dica="Lance a vara na beira do mar.",Tipo="pescar",Mar="MarDaVila",Alvo=3,Folha=1,Icone=0,Premio={Coins=150,XP=40,Iscas={Bait_Shrimp=5}},Fim="Muito bem, pescador!"},
	{Id="P1_ColecaoDaVila",Ilha="PortoMareBaixa",Nome="Coleção da Vila",NPC="NiloFishMerchant",Texto="Registre 5 espécies no Fishdex.",Dica="Os Recifes Rasos têm peixes novos. De noite também!",Tipo="especies",Alvo=5,Folha=1,Icone=7,Premio={Coins=400,XP=80,Iscas={Bait_Shrimp=10}},Fim="Que coleção bonita!"},
	{Id="P1_PecasDoEstaleiro",Ilha="PortoMareBaixa",Nome="Peças do Estaleiro",NPC="LumaMechanic",Texto="Encontre 5 peças enferrujadas nos Recifes Rasos.",Dica="Vá de barco e passe perto delas.",Tipo="pecas",Alvo=5,Folha=2,Icone=2,Premio={Coins=700,XP=120,Iscas={Bait_Shrimp=10}},Fim="Era disso que eu precisava!"},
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
	if q.Tipo=="especies" then n=0 for _ in d.Fishdex do n+=1 end elseif q.Tipo=="pecas" then n=0 for _ in d.Quests.Pecas do n+=1 end
	else n=(q.Grupo=="Diarias" and d.Daily.P or d.Quests.P)[q.Id] or 0 end return math.min(n,q.Alvo) end
function Q.Feita(q,d) return (q.Grupo=="Diarias" and d.Daily.Feitas or d.Quests.Feitas)[q.Id]==true end
function Q.IlhaCompleta(ilha,d) local l=Q.DaIlha(ilha) if #l==0 then return false end for _,q in l do if not d.Quests.Feitas[q.Id] then return false end end return true end
-- peças enferrujadas (posição na água, perto dos Recifes Rasos)
Q.Pecas={Vector3.new(285,0,262),Vector3.new(345,0,268),Vector3.new(402,0,330),Vector3.new(352,0,392),Vector3.new(262,0,384)}
Q.RaioPeca=20
return Q
