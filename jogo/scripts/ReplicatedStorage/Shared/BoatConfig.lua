-- BoatConfig: barcos, ilhas e rotas. A regra: missões principais + moedas + barco certo = próxima ilha.
local V=Vector3.new
local B={}
-- Vel: velocidade. Giro: curva. Balanco: quanto as ondas mexem com ele (menor = mais firme). Zoom: distância da câmera. Visual: efeitos do BoatEffects.
B.Lista={
	{Id="Boat_01_WoodenSkiff",Nome="Bote de Madeira",Preco=0,Ilha="PortoMareBaixa",Mares="Mar da Vila",Texto="Seu primeiro barco. Fica no Mar da Vila.",Icone=3,Vel=26,Giro=1,Balanco=1.15,Zoom=16,Larg=7,Lugares=3,
		Visual={Espuma=0.55,Som=0,Neon={255,205,110}}},
	{Id="Boat_02_CoralBoat",Nome="Lancha Coral",Preco=8000,Ilha="PortoMareBaixa",Rota="RouteToCoralina",Mares="Mar da Vila e Recife Solar",Texto="Casco forte: aguenta a rota dos recifes.",Icone=4,Vel=44,Giro=1.15,Balanco=0.9,Zoom=21,Larg=8,Lugares=3,
		Visual={Espuma=1.15,Som=1.35}},
	{Id="Boat_Mist",Nome="Cortador Nebuloso",Preco=20000,Ilha="IlhaCoralina",Rota="RouteToBreu",Mares="Até o Mangue Nebuloso",Texto="Seu farol abre caminho na neblina.",Icone=8,EmBreve=true,Vel=52,Giro=1.05,Balanco=0.85,Zoom=26,Larg=9,Lugares=3,
		Visual={Espuma=0.9,Som=0.9,Neon={70,240,214},Farol={90,3,26,0.55},Vagalumes=true,AbreNeblina=true}},
	{Id="Boat_03_Icebreaker",Nome="Quebra-Gelo Aurora",Preco=45000,Ilha="VilaDoBreu",Rota="RouteToGelo",Mares="Até o Mar Glacial",Texto="Quebra o gelo e balança pouco na tempestade.",Icone=5,EmBreve=true,Vel=50,Giro=0.8,Balanco=0.45,Zoom=32,Larg=13,Lugares=3,Grande=true,
		Visual={Espuma=1.7,Som=0.62,Neon={150,238,255},Farol={70,3,20,0.72},Fumaca=1,Gelo=true}},
	{Id="Boat_04_VolcanicVessel",Nome="Galeão da Cinza",Preco=90000,Ilha="PortoCongelado",Rota="RouteToCinza",Mares="Até o Mar Vulcânico",Texto="Navio de expedição: não teme água fervendo.",Icone=6,EmBreve=true,Vel=46,Giro=0.6,Balanco=0.35,Zoom=62,Larg=20,Lugares=5,Grande=true,
		Visual={Espuma=2.4,Som=0.45,Neon={255,160,66},Farol={80,3,22,0.75},Fumaca=2,Vapor=true,Magma=true}},
	{Id="Boat_05_AbyssSubmarine",Nome="Submarino Abissal",Preco=160000,Ilha="IlhaDaCinza",Rota="RouteToAbissal",Mares="Todos os mares",Texto="Mergulha onde nenhum barco chega.",Icone=7,EmBreve=true,Vel=48,Giro=0.8,Balanco=0.4,Zoom=34,Larg=14,Lugares=3,Grande=true,
		Visual={Espuma=1.4,Som=0.55,Neon={150,236,255},Pulsa=true,Farol={80,3,24,0.6},Bolhas=true,Sonar=true}},
}
B.Barco={} for i,b in B.Lista do b.n=i b.Tipo="Barco" B.Barco[b.Id]=b end
-- ilhas em ordem. Missoes = quantas principais; Bloqueio = o que segura o caminho até a PRÓXIMA ilha
B.Ilhas={
	{Id="PortoMareBaixa",Nome="Porto Maré Baixa",Mar="MarDaVila",Proximo="IlhaCoralina",Barco="Boat_02_CoralBoat",Rota="RouteToCoralina",Bloqueio="Recifes perigosos",Missoes=3,Centro=V(0,0,0),Raio=330,Chegada=V(196,12,0),
		Docas={V(268,0,128),V(282,0,104),V(300,0,-15)},DocasGrandes={V(378,0,-14),V(378,0,14)},DocaOlha=-math.pi/2},
	{Id="IlhaCoralina",Nome="Ilha Coralina",Mar="RecifeSolar",Proximo="VilaDoBreu",Barco="Boat_Mist",Rota="RouteToBreu",Bloqueio="Neblina intensa",Missoes=4,Pesca=V(1584,8,20),Centro=V(1900,0,0),Raio=390,Chegada=V(1765,13,20),
		Docas={V(1620,0,34),V(1604,0,6),V(1622,0,-16)},DocasGrandes={V(1540,0,-34),V(1538,0,-70)},DocaOlha=math.pi/2},
	{Id="VilaDoBreu",Nome="Vila do Breu",Proximo="PortoCongelado",Barco="Boat_03_Icebreaker",Rota="RouteToGelo",Bloqueio="Gelo",Missoes=4,EmBreve=true},
	{Id="PortoCongelado",Nome="Porto Congelado",Proximo="IlhaDaCinza",Barco="Boat_04_VolcanicVessel",Rota="RouteToCinza",Bloqueio="Águas quentes",Missoes=5,EmBreve=true},
	{Id="IlhaDaCinza",Nome="Ilha da Cinza",Proximo="EstacaoAbissal",Barco="Boat_05_AbyssSubmarine",Rota="RouteToAbissal",Bloqueio="Profundidade extrema",Missoes=5,EmBreve=true},
	{Id="EstacaoAbissal",Nome="Estação Abissal",Missoes=0,EmBreve=true},
}
B.Ilha={} for i,x in B.Ilhas do x.n=i B.Ilha[x.Id]=x end
-- faixa de mar que só o barco certo atravessa (eixo X). Barco errado é devolvido pela correnteza
B.Rotas={RouteToCoralina={X0=700,X1=1480,De="PortoMareBaixa",Para="IlhaCoralina"}}
B.DistanciaDoca=210
function B.Aguenta(barco,rota) local b=B.Barco[barco] if not b then return false end for i=1,b.n do if B.Lista[i].Rota==rota then return true end end return false end
return B
