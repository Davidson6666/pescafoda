-- FishDatabase: espécies. Para criar um peixe, copie um bloco e aponte Modelo para um modelo em Assets.Fish.
-- Kg/Metros: faixa de um exemplar normal. O servidor pode sortear exemplares maiores (ver Categorias).
local D={}
-- Padrão de luta por raridade. Qualquer espécie pode trocar só o que quiser em Luta={...}
local BASE={
	Comum    ={PullStrength=0.55,PullDuration=0.45,PullInterval=0.85,DirectionChangeRate=1.6,EscapeRate=5, TensionTolerance=46,FightDuration=3.2, RarityMultiplier=1,  PresentationTier=1,Resposta=11,Fases=1,Janela=0.95},
	Incomum  ={PullStrength=0.75,PullDuration=0.60,PullInterval=0.90,DirectionChangeRate=1.4,EscapeRate=6, TensionTolerance=42,FightDuration=4.6, RarityMultiplier=1.6,PresentationTier=2,Resposta=9, Fases=1,Janela=0.95},
	Raro     ={PullStrength=0.95,PullDuration=0.80,PullInterval=0.95,DirectionChangeRate=1.1,EscapeRate=7, TensionTolerance=39,FightDuration=6.4, RarityMultiplier=3,  PresentationTier=3,Resposta=8, Fases=1,Janela=0.90},
	["Épico"]={PullStrength=1.15,PullDuration=1.00,PullInterval=1.00,DirectionChangeRate=0.9,EscapeRate=7, TensionTolerance=37,FightDuration=8.6, RarityMultiplier=6,  PresentationTier=4,Resposta=7, Fases=2,Janela=0.90},
	["Lendário"]={PullStrength=1.30,PullDuration=1.30,PullInterval=1.10,DirectionChangeRate=0.7,EscapeRate=7,TensionTolerance=35,FightDuration=11.5,RarityMultiplier=14,PresentationTier=5,Resposta=6,Fases=3,Janela=0.85},
	["Mítico"]={PullStrength=1.45,PullDuration=1.55,PullInterval=1.15,DirectionChangeRate=0.6,EscapeRate=7,TensionTolerance=34,FightDuration=14,RarityMultiplier=40,PresentationTier=6,Resposta=5.5,Fases=3,Janela=0.85},
}
D.PesoDaRaridade={Comum=100,Incomum=42,Raro=15,["Épico"]=4.5,["Lendário"]=0.7,["Mítico"]=0.04}
-- Míticos têm sorteio próprio, antes dos outros peixes. Só conta como tentativa o lance que cumpre as condições da espécie:
-- mar certo e fundo o bastante, noite OU clima da lista, vara com força mínima e, se estiver embarcado, barco com capacidade mínima (o píer vale).
-- Chance base = 1 em e.Mitico.Chance, multiplicada pelo clima e pela isca certa. O contador escondido protege do azar:
-- depois de ComecaEm tentativas válidas sem Mítico a chance sobe devagar até Teto, chegando lá em ChegaEm. Zera só quando captura.
D.Mitico={ComecaEm=400,ChegaEm=1200,Teto=0.02}
D.OrdemRaridade={"Comum","Incomum","Raro","Épico","Lendário","Mítico"}
D.Categorias={{1.25,"Normal",1},{1.7,"Grande",1.2},{2.2,"Gigante",1.5},{2.6,"Troféu",2},{99,"Lendário",3}} -- {até esta razão de peso, nome, multiplicador do valor}
D.OrdemCategoria={Normal=1,Grande=2,Gigante=3,["Troféu"]=4,["Lendário"]=5,["Mítico"]=6}

local VILA,SOLAR={"MarDaVila","Transicao"},{"RecifeSolar","Transicao"}
D.Especies={
	Sardinha ={Nome="Sardinha-prateada",Modelo="Sardinha_prateada",Raridade="Comum",Mares=VILA,Kg={0.1,0.3},Metros={0.14,0.24},Valor=8,XP=6},
	Palhaco  ={Nome="Peixe-palhaço",Modelo="Peixe_palhaco",Raridade="Comum",Mares=VILA,Kg={0.1,0.25},Metros={0.09,0.16},Valor=10,XP=7,Luta={PullInterval=0.7,DirectionChangeRate=2}},
	Borboleta={NoRecife=true,Nome="Peixe-borboleta",Modelo="Peixe_borboleta",Raridade="Comum",Mares=SOLAR,Kg={0.15,0.4},Metros={0.12,0.22},Valor=14,XP=9},
	Papagaio ={NoRecife=true,Nome="Peixe-papagaio",Modelo="Peixe_papagaio",Raridade="Comum",Mares=SOLAR,Kg={1.2,4},Metros={0.3,0.55},Valor=18,XP=10},
	Caranguejo={Nome="Caranguejo-azul",Modelo="Caranguejo_azul",Raridade="Incomum",Mares=VILA,Kg={0.4,1.1},Metros={0.18,0.3},Valor=26,XP=14,Luta={PullStrength=0.6,Resposta=7}},
	Baiacu   ={Nome="Baiacu-lua",Modelo="Baiacu_lua",Raridade="Incomum",Mares=VILA,Kg={0.8,2.4},Metros={0.22,0.4},Valor=30,XP=15,Hora="noite"},
	Barracuda={Nome="Barracuda-coral",Modelo="Barracuda_Coral",Raridade="Incomum",Mares=SOLAR,Kg={4,12},Metros={0.8,1.4},Valor=42,XP=20,Luta={PullStrength=1,PullDuration=0.4,Resposta=12}},
	RaiaDourada={Nome="Raia-dourada",Modelo="Raia_dourada",Raridade="Raro",Mares={"MarDaVila","Transicao","RecifeSolar"},Kg={9,28},Metros={0.8,1.5},Valor=120,XP=45},
	Cavalo   ={Nome="Cavalo-marinho luminoso",Modelo="Cavalo_marinho_luminoso",Raridade="Raro",Mares=SOLAR,Kg={0.2,0.6},Metros={0.2,0.4},Valor=135,XP=48,Hora="noite",Luta={Resposta=11,PullDuration=0.45,PullInterval=0.7}},
	Polvo    ={Nome="Polvo-de-recife",Modelo="Polvo_de_recife",Raridade="Raro",Mares=SOLAR,Kg={3,11},Metros={0.6,1.2},Valor=140,XP=50,Luta={PullStrength=1.05,DirectionChangeRate=0.6}},
	Enguia   ={Nome="Enguia-neon",Modelo="Enguia_neon",Raridade="Épico",Mares={"MarDaVila","Transicao","RecifeSolar"},Kg={6,18},Metros={1.4,2.4},Valor=380,XP=110,Hora="noite",Luta={Resposta=11,PullDuration=0.6,PullInterval=0.7,DirectionChangeRate=1.6}},
	TubaraoCoral={Nome="Tubarão-de-coral",Modelo="Tubarao_de_coral",Raridade="Épico",Mares=SOLAR,Kg={60,180},Metros={1.8,2.8},Valor=460,XP=130},
	TubaraoFantasma={Nome="Tubarão-fantasma",Modelo="Tubarao_Fantasma",Raridade="Lendário",Mares=VILA,Kg={320,900},Metros={3.6,5.6},Valor=2600,XP=420,Clima={Neblina=5,Tempestade=2.5},Tema="Fantasma",Epiteto="Quem o viu jura que ele não fazia sombra"},
	RaiaImperatriz={Nome="Raia Imperatriz",Modelo="Raia_Imperatriz",Raridade="Lendário",Mares=SOLAR,Kg={420,1100},Metros={4,6.5},Valor=3000,XP=460,LuaCheia=6,Tema="Celestial",Epiteto="Só sobe quando a lua chama"},
	Leviata  ={Nome="Leviatã da Maré",Modelo="Leviata_da_Mare",Raridade="Mítico",Mares={"MarDaVila","Transicao","RecifeSolar"},Kg={8200,15000},Metros={18,27},Valor=25000,XP=2500,ProfMin=12,Tema="Mare",Epiteto="O oceano se curva diante de sua passagem.",
		Mitico={Chance=1000000,Noite=true,Climas={Tempestade=6,Neblina=2},Isca="Bait_Abyssal",IscaVale=5,VaraForca=40,BarcoCapacidade=40}}, -- regras explicadas em D.Mitico
}
-- textos do Fishdex: descrição, habitat e quando pescar
D.Livro={
	Sardinha={"Anda em cardume e brilha como prata. É a primeira amiga de todo pescador.","Águas rasas perto do píer","Qualquer hora, tempo bom"},
	Palhaco={"Pequeno, teimoso e muito brigão para o tamanho dele.","Anêmonas do Mar da Vila","De dia"},
	Borboleta={"Dizem que as cores mudam conforme o humor do mar.","Jardins de coral do Recife Solar","De dia, com sol"},
	Papagaio={"Passa o dia roendo coral e devolvendo areia branca para as praias.","Paredões do Recife Solar","De dia"},
	Caranguejo={"Segura a linha com as duas pinças e não larga por nada.","Fundo de areia do Mar da Vila","Qualquer hora"},
	Baiacu={"Infla quando se assusta e reflete a lua como um farolete.","Mar da Vila","À noite"},
	Barracuda={"Uma flecha com dentes. Dá arrancadas curtas e violentas.","Correntes do Recife Solar","Qualquer hora"},
	RaiaDourada={"Plana rente ao fundo. Velhos mapas a usam como símbolo de sorte.","Fundos de areia de todos os mares","Melhor em água funda"},
	Cavalo={"Acende luzes pelo corpo para conversar no escuro.","Algas do Recife Solar","À noite"},
	Polvo={"Esperto o bastante para tentar soltar o próprio anzol.","Tocas do Recife Solar","Água funda, com chuva"},
	Enguia={"Deixa um rastro de luz na água. A linha chega a formigar.","Fendas do Mar da Vila e do Recife Solar","À noite"},
	TubaraoCoral={"O corpo é coberto de corais vivos. Um recife que nada.","Fundo do Recife Solar","Água funda, com chuva"},
	TubaraoFantasma={"Aparece junto com a neblina e some antes dela.","Alto-mar da Vila","Neblina ou tempestade"},
	RaiaImperatriz={"Sobe à superfície quando a lua cheia chama.","Santuário do Recife Solar","Lua cheia"},
	Leviata={"O oceano se curva diante de sua passagem.","Abismos de todos os mares","À noite, tempestade ou neblina, com isca abissal"},
}
for id,e in D.Especies do
	e.Id=id
	local l=table.clone(BASE[e.Raridade]) for k,v in e.Luta or {} do l[k]=v end e.Luta=l
end
-- comprimento na tela (studs): exagerado para o peixe pequeno aparecer bem no celular
-- exemplar especial aparece ainda maior na mão: um comum Troféu tem que impressionar
D.EscalaCategoria={Normal=1,Grande=1.18,Gigante=1.5,["Troféu"]=1.8,["Lendário"]=2.05,["Mítico"]=1}
function D.NaMao(metros,categoria) return math.min(D.Tela(metros)*(D.EscalaCategoria[categoria] or 1),12.5) end
function D.Tela(metros) return math.clamp(3.9*metros^0.47,2.5,17) end
-- ícones da Fishdex: folha 4x4 de 256 px. local img,pos,tam=D.Icone("Peixe_palhaco","Troféu")  -> Image, ImageRectOffset, ImageRectSize
D.FolhaDeIcones={"rbxassetid://82131441539470","rbxassetid://78157884159230"} -- normal, gigante
D.OrdemIcone={"Sardinha_prateada","Peixe_palhaco","Peixe_borboleta","Peixe_papagaio","Baiacu_lua","Caranguejo_azul","Cavalo_marinho_luminoso","Enguia_neon","Barracuda_Coral","Polvo_de_recife","Raia_dourada","Tubarao_de_coral","Tubarao_Fantasma","Raia_Imperatriz","Leviata_da_Mare"}
function D.Icone(modelo,categoria) local i=(table.find(D.OrdemIcone,modelo) or 1)-1 return D.FolhaDeIcones[(D.OrdemCategoria[categoria] or 1)>=3 and 2 or 1],Vector2.new(i%4*256,i//4*256),Vector2.new(256,256) end
return D
