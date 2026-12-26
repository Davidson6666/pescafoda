-- TutorialConfig: as 3 etapas do começo. Textos curtos, um objetivo por vez.
local T={}
T.Ordem={"GetStarterRod","CatchFirstFish","SellFirstFish","Completed"}
T.Margem=Vector3.new(260,1,34)   -- beira do mar usada na etapa 2 (TutorialTargets.StarterFishingShore)
T.PertoDaAgua=34
T.PeixesFaceis={"Sardinha","Palhaco"} -- primeiro peixe: sempre um fácil de puxar
T.Premio={Coins=100}
T.Etapas={
	GetStarterRod={n=1,Titulo="Pegue sua vara grátis",Texto="Fale com o Capitão Dário.",NPC="CaptainDario",Folha=1,Icone=0},
	CatchFirstFish={n=2,Titulo="Pesque um peixe",Texto="Vá até a beira do mar e lance sua vara.",Perto="Toque em LANÇAR para jogar o anzol na água.",PertoPC="Segure e solte o clique para jogar o anzol na água.",Folha=3,Icone=15},
	SellFirstFish={n=3,Titulo="Venda seu peixe",Texto="Fale com Nilo no Mercado de Peixes.",NPC="NiloFishMerchant",Folha=1,Icone=8},
}
T.Falas={
	Vara="Todo pescador precisa de uma vara.\nEsta é sua. Vá testar no mar!",BotaoVara="PEGAR VARA GRÁTIS",
	Peixe="Você pescou um peixe!\nVenda-o aqui para ganhar moedas.",BotaoPeixe="VENDER PEIXE",
	Pescou="Você pescou seu primeiro peixe!\nAgora leve-o ao mercado.",Terra="Lance o anzol na água!",
}
return T
