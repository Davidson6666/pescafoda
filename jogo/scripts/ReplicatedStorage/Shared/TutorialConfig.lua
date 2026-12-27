-- TutorialConfig: as 3 etapas do começo. Textos curtos, um objetivo por vez.
local T={}
T.Ordem={"GetStarterRod","CatchFirstFish","SellFirstFish","Completed"}
T.Margem=Vector3.new(260,1,34)   -- beira do mar usada na etapa 2 (TutorialTargets.StarterFishingShore)
T.PertoDaAgua=34
T.PeixesFaceis={"Sardinha","Palhaco"} -- primeiro peixe: sempre um fácil de puxar
T.Premio={Coins=100}
-- primeira pesca (dentro da etapa 2/3): FishingIntro_Cast > FishingIntro_Hook > FishingIntro_Fight > FishingIntro_Complete
T.Pesca={
	Beliscadas=2, Intervalo=0.8, Antes=0.55,  -- a boia sempre treme do mesmo jeito
	Apresentacao=1.0, Janela=1.4,             -- câmera lenta só na tela do jogador; tempo para tocar
	Tentativas=6,                             -- perdeu a fisgada? o peixe morde de novo, sem relançar
	Luta={TensionTolerance=60,PullStrength=0.25,PullDuration=0.4,PullInterval=1.6,FightDuration=7,EscapeRate=1.5,Resposta=7,DirectionChangeRate=1,Fases=1,PresentationTier=1,KSobe=0.8,KDesce=0.6,Arrebenta=1,Fuga=3.5}, -- zona segura larga, peixe calmo
}
T.TextosPesca={
	PC={"SEGURE O CLIQUE PARA MIRAR","SOLTE PARA LANÇAR"},Toque={"SEGURE LANÇAR PARA MIRAR","SOLTE PARA LANÇAR"},Controle={"SEGURE R2 PARA MIRAR","SOLTE PARA LANÇAR"},
	Espera={"ESPERE O PEIXE MORDER","Fique de olho na boia"},
	Agora="TOQUE AGORA!",AgoraPC="Clique com o botão esquerdo",AgoraToque="Aperte RECOLHER",AgoraControle="Aperte R2",
	Segure={"SEGURE PARA RECOLHER","Isso puxa o peixe e estica a linha"},Solte={"SOLTE PARA ALIVIAR A LINHA","Não deixe a barra chegar no vermelho"},
	Quase="Quase! Ele vai morder de novo...",
	Arrebentou="A linha ficou esticada demais.\nTente segurar e soltar para manter a barra no meio.",Escapou="A linha ficou frouxa demais.\nTente segurar e soltar para manter a barra no meio.",
}
T.Etapas={
	GetStarterRod={n=1,Titulo="Pegue sua vara grátis",Texto="Fale com o Capitão Dário.",NPC="CaptainDario",Folha=1,Icone=0},
	CatchFirstFish={n=2,Titulo="Pesque um peixe",Texto="Vá até a beira do mar e lance sua vara.",Perto="Lance o anzol na água.",PertoPC="Lance o anzol na água.",Folha=3,Icone=15},
	SellFirstFish={n=3,Titulo="Venda seu peixe",Texto="Fale com Nilo no Mercado de Peixes.",NPC="NiloFishMerchant",Folha=1,Icone=8},
}
T.Falas={
	Vara="Todo pescador precisa de uma vara.\nEsta é sua. Vá testar no mar!",BotaoVara="PEGAR VARA GRÁTIS",
	Peixe="Você pescou um peixe!\nVenda-o aqui para ganhar moedas.",BotaoPeixe="VENDER PEIXE",
	Pescou="Você pescou seu primeiro peixe!\nAgora leve-o ao mercado.",Terra="Lance o anzol na água!",
}
return T
