-- WorldConfig: tudo que controla o visual do mundo. Mude aqui, sem mexer nos controladores.
local C=Color3.fromRGB
local W={}
W.NivelDoMar=0
W.DuracaoDoDia=20*60        -- segundos reais para 24 h de jogo
W.HoraInicial=9
W.Img={Espuma="rbxassetid://84667111166323",Anel="rbxassetid://93581899757067",Brilho="rbxassetid://96883483802203",Nevoa="rbxassetid://121519160442097",Cintilar="rbxassetid://138028795401859"}

-- Luz por horário (interpola entre as horas vizinhas)
W.Horas={
	{h=0,   amb=C(38,48,88), out=C(58,76,130), bri=1.0,exp=0.22,atm=C(70,96,160), dec=C(24,34,80), den=0.33,haze=1.6,glare=0,  cc=C(196,212,255),sat=0.02,con=0.06,agua=C(8,40,92)},
	{h=5,   amb=C(46,54,92), out=C(74,86,138), bri=1.1,exp=0.18,atm=C(110,120,170),dec=C(60,60,110),den=0.33,haze=1.8,glare=0,  cc=C(214,216,255),sat=0.02,con=0.05,agua=C(10,52,104)},
	{h=6.4, amb=C(110,92,98),out=C(160,130,130),bri=2.0,exp=0.08,atm=C(255,206,170),dec=C(255,140,110),den=0.3,haze=1.9,glare=0.5,cc=C(255,236,218),sat=0.08,con=0.04,agua=C(20,100,140)},
	{h=9,   amb=C(76,88,104),out=C(128,146,164),bri=2.5,exp=0.06,atm=C(196,224,238),dec=C(110,166,196),den=0.26,haze=1.2,glare=0.2,cc=C(255,253,246),sat=0.10,con=0.05,agua=C(10,95,150)},
	{h=15.5,amb=C(76,88,104),out=C(128,146,164),bri=2.5,exp=0.06,atm=C(196,224,238),dec=C(110,166,196),den=0.26,haze=1.2,glare=0.2,cc=C(255,253,246),sat=0.10,con=0.05,agua=C(10,95,150)},
	{h=17.4,amb=C(128,104,104),out=C(190,156,146),bri=2.5,exp=0.22,atm=C(255,186,140),dec=C(255,112,90),den=0.29,haze=2.0,glare=0.7,cc=C(255,230,206),sat=0.12,con=0.06,agua=C(26,84,136)},
	{h=19,  amb=C(66,64,108), out=C(98,94,152), bri=1.2,exp=0.26,atm=C(120,104,170),dec=C(70,50,120),den=0.33,haze=1.8,glare=0,  cc=C(220,212,255),sat=0.04,con=0.06,agua=C(12,46,100)},
	{h=24,  amb=C(38,48,88), out=C(58,76,130), bri=1.0,exp=0.22,atm=C(70,96,160), dec=C(24,34,80), den=0.33,haze=1.6,glare=0,  cc=C(196,212,255),sat=0.02,con=0.06,agua=C(8,40,92)},
}
-- Clima: somado por cima do horário. onda = altura visual, vento = força nas palmeiras e bandeiras
W.Clima={
	Limpo     ={den=0,   haze=0,  escuro=0,   sat=0,    onda=0.15,vel=10,vento=0.5,chuva=0,  nuvens=0.45,dens=0.55,peso=50},
	Nublado   ={den=0.03,haze=0.6,escuro=0.18,sat=-0.06,onda=0.25,vel=13,vento=0.9,chuva=0,  nuvens=0.8, dens=0.75,peso=20},
	Chuva     ={den=0.07,haze=1.6,escuro=0.34,sat=-0.14,onda=0.4, vel=18,vento=1.5,chuva=0.6,nuvens=0.95,dens=0.9, peso=14},
	Tempestade={den=0.11,haze=2.6,escuro=0.52,sat=-0.22,onda=1.0, vel=28,vento=2.8,chuva=1,  nuvens=1,   dens=1,   peso=7},
	Neblina   ={den=0.27,haze=4.5,escuro=0.16,sat=-0.16,onda=0.08,vel=7, vento=0.3,chuva=0,  nuvens=0.7, dens=0.6, peso=9},
}
W.DuracaoClima={150,320}
-- Zonas: tinge a água e a névoa ao entrar (transição suave)
W.Zonas={
	Porto     ={agua=C(20,140,170),mix=0.5,den=0,   titulo="Porto seguro"},
	AguasRasas={agua=C(30,160,176),mix=0.6,den=0,   titulo="Águas rasas"},
	Recife    ={agua=C(18,150,150),mix=0.6,den=0,   titulo="Recife"},
	MarAberto ={agua=C(8,70,140),  mix=0.5,den=0,   titulo="Mar aberto"},
	Rota      ={agua=C(10,80,150), mix=0.4,den=0,   titulo="Rota de navegação"},
	Perigo    ={agua=C(40,74,92),  mix=0.7,den=0.06,titulo="Zona perigosa"},
	Evento    ={agua=C(24,60,120), mix=0.5,den=0.03,titulo="Lugar misterioso"},
	Secreta   ={agua=C(20,110,170),mix=0.6,den=0,   titulo="Área secreta"},
	Lendario  ={agua=C(60,40,130), mix=0.7,den=0.07,titulo="Ponto lendário"},
}
-- Cardumes decorativos por mar
W.Cardumes={
	MarDaVila={"Sardinha_prateada","Sardinha_prateada","Peixe_palhaco","Baiacu_lua"},
	RecifeSolar={"Peixe_borboleta","Peixe_papagaio","Barracuda_Coral","Raia_dourada"},
	Transicao={"Sardinha_prateada","Barracuda_Coral"},
}
-- Limites para celular
W.Limites={Palmeiras=36,Cardumes=4,PeixesPorCardume=6,Gaivotas=5,Sombras=2,DistanciaPalmeira=170,DistanciaBarco=260}
return W
