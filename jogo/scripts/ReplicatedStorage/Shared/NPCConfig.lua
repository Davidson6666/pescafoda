-- NPCConfig: todos os NPCs do jogo. Para criar um NPC novo: ponha o modelo em Islands.<Ilha>.NPCs com o nome do NPCId e uma linha aqui.
-- Servico: Varas, Peixes, Missoes, Barcos, Iscas ou Fishdex (abre a tela certa e libera a compra perto dele).
local N={}
N.Distancia=17        -- alcance do botão de interação
N.DistanciaCompra=30  -- alcance conferido no servidor
N.NPC={
	CaptainDario={DisplayName="Capitão Dário",Subtitle="Mestre das Varas",Servico="Varas",Ilha="PortoMareBaixa",Pos=Vector3.new(147,11,25),Olha=Vector3.new(146,11,0),Folha=1,Icone=0,Acao="Ver varas",Idle="Calmo",Fala="Vara boa, peixe grande!"},
	NiloFishMerchant={DisplayName="Nilo",Subtitle="Comerciante e Colecionador",Servico="Peixes",Ilha="PortoMareBaixa",Pos=Vector3.new(128,11.2,-46),Folha=1,Icone=8,Acao="Vender peixes",Idle="Alegre",Fala="Traga seus peixes. Eu pago na hora!"},
	VelhaMara={DisplayName="Velha Mara",Subtitle="Guardadora das Marés",Servico="Missoes",Ilha="PortoMareBaixa",Pos=Vector3.new(97,11,-23),Olha=Vector3.new(96,11,0),Folha=2,Icone=0,Acao="Ver missões",Idle="Sabia",Fala="O mar sempre tem um pedido."},
	LumaMechanic={DisplayName="Luma",Subtitle="Mecânica Naval",Servico="Barcos",Ilha="PortoMareBaixa",Pos=Vector3.new(196,5.7,108),Folha=2,Icone=4,Acao="Ver barcos",Idle="Alegre",Fala="Barco certo, viagem segura!"},
	CoralBaitSeller={DisplayName="Coral",Subtitle="Especialista em Iscas",Servico="Iscas",Ilha="PortoMareBaixa",Pos=Vector3.new(119,11,29),Olha=Vector3.new(119,11,0),Folha=1,Icone=10,Acao="Ver iscas",Idle="Alegre",Fala="Cada peixe tem seu petisco!"},
	TomeColecionador={DisplayName="Tomé",Subtitle="Cuida do Museu",Servico="Fishdex",Ilha="PortoMareBaixa",Pos=Vector3.new(6,11,10),Folha=1,Icone=7,Acao="Abrir Fishdex",Idle="Calmo",Fala="Todo peixe merece um lugar no livro."},
	KaiFishMerchant={DisplayName="Kai",Subtitle="Compra Peixes",Servico="Peixes",Ilha="IlhaCoralina",Pos=Vector3.new(1905,11,6),Folha=1,Icone=8,Acao="Vender peixes",Idle="Alegre",Fala="Peixe do recife vale ouro!"},
	JonasMechanic={DisplayName="Seu Jonas",Subtitle="Estaleiro da Ilha",Servico="Barcos",Ilha="IlhaCoralina",Pos=Vector3.new(1729,9,49),Folha=2,Icone=4,Acao="Ver barcos",Idle="Calmo",Fala="Vai zarpar? Eu preparo o barco."},
	NaluBaitSeller={DisplayName="Nalu",Subtitle="Varas e Iscas Tropicais",Servico="Iscas",Ilha="IlhaCoralina",Pos=Vector3.new(1940,11,8),Folha=1,Icone=11,Acao="Ver iscas",Idle="Alegre",Fala="Aqui os peixes gostam de fruta!"},
}
-- Ícones: Folha 1 = T_IconesHUD, Folha 2 = T_IconesHUD2 (0 missões, 1 mapa, 2 engrenagem, 3 a 7 barcos)
N.Folha={"rbxassetid://110950457106815","rbxassetid://134303109002564","rbxassetid://94943157302279","rbxassetid://95316202838677"} -- 3 = símbolos brancos
return N
