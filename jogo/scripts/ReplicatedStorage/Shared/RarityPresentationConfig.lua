-- RarityPresentationConfig: como cada nível de captura é mostrado (1 comum ... 6 mítico). Tempos em segundos.
local C=Color3.fromRGB
local P={}
P.Cores={Comum=C(214,230,238),Incomum=C(96,214,130),Raro=C(74,168,255),["Épico"]=C(184,104,255),["Lendário"]=C(255,190,60),["Mítico"]=C(64,240,226)}
P.Cores2={Comum=C(150,180,196),Incomum=C(40,150,96),Raro=C(40,100,220),["Épico"]=C(110,50,210),["Lendário"]=C(240,110,30),["Mítico"]=C(150,80,255)}
P.Tier={
	-- Salto: peixe sai da água. Pose: pescador mostra o peixe. Cam: enquadramento. Lento: câmera lenta no auge.
	{Salto=0.62,Pose=1.0, Altura=5,  Cam="livre", FOV=66,Splash=1.0,Gotas=14,Lento=0,   Cartao=0.35,Fecha=2.2,Travado=0.9},
	{Salto=0.70,Pose=1.3, Altura=6,  Cam="livre", FOV=62,Splash=1.3,Gotas=20,Lento=0,   Cartao=0.4, Fecha=2.6,Travado=1.1,Particulas=12},
	{Salto=0.85,Pose=1.7, Altura=7.5,Cam="perto", FOV=54,Splash=1.8,Gotas=28,Lento=0.2, Cartao=0.35,Fecha=3.2,Travado=2.2,Particulas=26,Raios=0.35,Luz=true},
	{Salto=1.15,Pose=2.0, Altura=10, Cam="giro",  FOV=52,Splash=2.6,Gotas=40,Lento=0.45,Cartao=0.4, Fecha=4,  Travado=2.9,Particulas=44,Raios=0.6,Luz=true,Fundo=true,Barras=true},
	{Salto=1.65,Pose=2.2, Altura=14, Cam="baixa", FOV=50,Splash=3.8,Gotas=60,Lento=0.7, Cartao=0.35,Fecha=5,  Travado=3.7,Particulas=60,Raios=0.8,Luz=true,Fundo=true,Barras=true,Etapas=true,Aneis=3,Aviso=true,Musica="Lendario"},
	{Salto=3.05,Pose=1.9, Altura=26, Cam="mitica",FOV=50,Splash=6.5,Gotas=90,Lento=1.1, Cartao=0.3, Fecha=14, Travado=10.5,Limite=80,Particulas=90,Raios=1,Luz=true,Fundo=true,Barras=true,Etapas=true,Aneis=5,Aviso=true,Musica="Mitico",Selo=true},
}
-- Exemplar muito grande sobe de nível: um comum Troféu ganha cena de épico
function P.Nivel(base,categoria)
	local min=({Gigante=3,["Troféu"]=4,["Lendário"]=5,["Mítico"]=6})[categoria] or 1
	return math.max(base,min)
end
return P
