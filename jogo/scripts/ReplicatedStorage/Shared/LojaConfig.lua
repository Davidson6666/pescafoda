-- LojaConfig: varas e iscas à venda. Preço, força e ilha ficam aqui; a compra é conferida no servidor.
local L={}
L.Varas={
	{Id="Rod_Bamboo",Mares="Mar da Vila",Linha={240,240,225},Nome="Vara de Bambu",Preco=0,Forca=10,Ilha="PortoMareBaixa",Habilidade="Presente do Capitão Dário",Icone=0},
	{Id="Rod_Fiberglass",Mares="Mar da Vila e Recife Solar",Linha={255,255,255},Nome="Vara de Fibra Coral",Preco=2500,Forca=25,Ilha="PortoMareBaixa",Habilidade="Aguenta mais tensão na luta",Icone=1},
	{Id="Rod_Misty",Mares="Mangue Nebuloso",Linha={150,255,232},Nome="Vara Nebulosa",Preco=8000,Forca=45,Ilha="IlhaCoralina",Habilidade="Mais chance de peixe raro",Icone=2},
	{Id="Rod_Glacial",Mares="Mar Glacial",Linha={150,222,255},Nome="Vara Glacial",Preco=18000,Forca=70,Ilha="PortoCongelado",Habilidade="Feita para peixes gigantes",Icone=3},
	{Id="Rod_Volcanic",Mares="Mar Vulcânico",Linha={255,190,120},Nome="Vara Vulcânica",Preco=35000,Forca=100,Ilha="IlhaDaCinza",Habilidade="Não teme puxão nenhum",Icone=4},
	{Id="Rod_Abyssal",Mares="Oceano Abissal",Linha={176,140,255},Nome="Vara Abissal",Preco=75000,Forca=150,Ilha="EstacaoAbissal",Habilidade="A mais forte dos mares",Icone=5},
}
-- Qtd: quantas vêm por compra. Atrai: espécies com chance 3x maior enquanto a isca está em uso
L.Iscas={
	{Id="Bait_Worm",Nome="Minhoca comum",Preco=0,Qtd=-1,Ilha="PortoMareBaixa",Texto="Serve para tudo e nunca acaba.",Onde="Qualquer mar",Icone=9},
	{Id="Bait_Shrimp",Nome="Camarão fresco",Preco=60,Qtd=5,Ilha="PortoMareBaixa",Texto="Raias, caranguejos e barracudas adoram.",Onde="Porto e recifes",Icone=10,Atrai={Caranguejo=true,Barracuda=true,RaiaDourada=true,Polvo=true}},
	{Id="Bait_TropicalFruit",Nome="Fruta tropical",Preco=90,Qtd=5,Ilha="IlhaCoralina",Texto="Atrai os peixes coloridos do recife.",Onde="Recife Solar",Icone=11,Atrai={Borboleta=true,Papagaio=true,Cavalo=true,Polvo=true}},
	{Id="Bait_GlowLarva",Nome="Larva luminosa",Preco=150,Qtd=5,Ilha="VilaDoBreu",Texto="Brilha para os peixes da noite.",Onde="De noite",Icone=12,Atrai={Baiacu=true,Enguia=true,Cavalo=true}},
	{Id="Bait_Frozen",Nome="Isca congelada",Preco=250,Qtd=5,Ilha="PortoCongelado",Texto="Para criaturas do gelo.",Onde="Mar Glacial",Icone=13},
	{Id="Bait_Ember",Nome="Isca ígnea",Preco=400,Qtd=5,Ilha="IlhaDaCinza",Texto="Para peixes de águas quentes.",Onde="Mar Vulcânico",Icone=14},
	{Id="Bait_Abyssal",Nome="Isca abissal",Preco=900,Qtd=3,Ilha="EstacaoAbissal",Texto="Chama as lendas do fundo.",Onde="Oceano Abissal",Icone=15},
}
L.BonusIsca=3 L.MaximoIsca=999
L.Vara,L.Isca={},{} for _,v in L.Varas do L.Vara[v.Id]=v end for _,v in L.Iscas do L.Isca[v.Id]=v end
return L
