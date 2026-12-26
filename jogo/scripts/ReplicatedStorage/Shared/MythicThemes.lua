-- MythicThemes: como o mundo reage a cada criatura mítica. A espécie escolhe com Tema="Abissal" no FishDatabase.
-- Clima: lista de reações: aurora, estrelas, chuva, raios, neve, cinzas, brasas, vapor, luz, nevoa
local C=Color3.fromRGB
local function ceu(t) local b={amb=C(60,70,110),out=C(84,96,150),bri=1.2,exp=0.12,atm=C(90,120,180),dec=C(40,40,100),den=0.32,haze=1.6,glare=0,cc=C(226,236,255),sat=0.14,con=0.1,agua=C(10,60,110),nuvens=0.4,dens=0.5,nuvem=C(140,150,200),hora=19.4} for k,v in t do b[k]=v end return b end
return {
	Mare={cor=C(64,240,226),cor2=C(190,90,255),fundo=C(4,14,34),olho=C(120,255,240),Clima={"aurora","estrelas"},
		Ceu=ceu{amb=C(58,78,120),out=C(82,112,166),atm=C(70,130,170),dec=C(96,40,150),agua=C(6,72,112),nuvem=C(130,110,190),hora=19.2}},
	Abissal={cor=C(168,92,255),cor2=C(60,120,255),fundo=C(6,2,20),olho=C(214,150,255),Clima={"nevoa","estrelas"},
		Ceu=ceu{amb=C(48,40,88),out=C(66,56,122),bri=0.8,atm=C(70,48,130),dec=C(30,12,70),den=0.38,cc=C(222,212,255),agua=C(16,10,54),nuvens=0.75,dens=0.8,nuvem=C(64,48,110),hora=21}},
	Glacial={cor=C(130,226,255),cor2=C(150,255,214),fundo=C(8,28,52),olho=C(220,250,255),Clima={"aurora","neve","nevoa"},
		Ceu=ceu{amb=C(86,106,138),out=C(120,150,190),bri=1.4,atm=C(150,196,226),dec=C(70,120,170),haze=2.2,cc=C(230,246,255),sat=0.06,agua=C(40,120,160),nuvem=C(190,214,236),hora=19.8}},
	Vulcanico={cor=C(255,132,40),cor2=C(255,60,40),fundo=C(30,6,2),olho=C(255,206,90),Clima={"cinzas","brasas","vapor"},
		Ceu=ceu{amb=C(112,58,48),out=C(150,84,66),bri=1.3,atm=C(214,104,64),dec=C(120,24,16),den=0.4,haze=2.8,cc=C(255,226,206),agua=C(110,34,20),nuvens=0.9,dens=0.9,nuvem=C(92,54,52),hora=18.1}},
	Fantasma={cor=C(110,170,255),cor2=C(186,214,255),fundo=C(8,14,30),olho=C(210,232,255),Clima={"nevoa","raios"},
		Ceu=ceu{amb=C(66,80,108),out=C(90,108,146),bri=0.9,atm=C(130,154,196),dec=C(50,66,110),den=0.46,haze=3.2,cc=C(218,230,255),sat=-0.12,agua=C(26,48,80),nuvens=0.9,dens=0.9,nuvem=C(96,110,140),hora=20}},
	Celestial={cor=C(255,214,110),cor2=C(255,250,214),fundo=C(24,20,50),olho=C(255,244,190),Clima={"luz","estrelas"},
		Ceu=ceu{amb=C(110,96,120),out=C(158,138,160),bri=1.8,atm=C(255,206,150),dec=C(120,80,170),glare=0.5,cc=C(255,244,222),agua=C(40,90,150),nuvens=0.55,dens=0.4,nuvem=C(255,224,184),hora=18.5}},
	Tempestuoso={cor=C(120,190,255),cor2=C(255,240,130),fundo=C(6,10,20),olho=C(255,250,170),Clima={"chuva","raios"},
		Ceu=ceu{amb=C(54,64,84),out=C(74,88,112),bri=0.7,atm=C(90,106,128),dec=C(36,44,60),den=0.42,haze=2.8,cc=C(214,224,240),sat=-0.1,con=0.14,agua=C(18,44,66),nuvens=1,dens=1,nuvem=C(62,70,88),hora=17.6}},
}
