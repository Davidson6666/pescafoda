-- BoatConfig: barcos, ilhas e rotas. A regra: missões principais + moedas + barco certo = próxima ilha.
local V=Vector3.new
local B={}
B.Lista={
	{Id="Boat_01_WoodenSkiff",Nome="Bote de Madeira",Preco=0,Ilha="PortoMareBaixa",Mares="Mar da Vila",Texto="Seu primeiro barco. Fica no Mar da Vila.",Icone=3},
	{Id="Boat_02_CoralBoat",Nome="Lancha Coral",Preco=8000,Ilha="PortoMareBaixa",Rota="RouteToCoralina",Mares="Mar da Vila e Recife Solar",Texto="Casco forte: aguenta a rota dos recifes.",Icone=4},
	{Id="Boat_Mist",Nome="Barco da Neblina",Preco=20000,Ilha="IlhaCoralina",Rota="RouteToBreu",Mares="Até o Mangue Nebuloso",Texto="Enxerga dentro da neblina.",Icone=3,EmBreve=true},
	{Id="Boat_03_Icebreaker",Nome="Quebra-Gelo",Preco=45000,Ilha="VilaDoBreu",Rota="RouteToGelo",Mares="Até o Mar Glacial",Texto="Abre caminho no gelo.",Icone=5,EmBreve=true},
	{Id="Boat_04_VolcanicVessel",Nome="Nave Vulcânica",Preco=90000,Ilha="PortoCongelado",Rota="RouteToCinza",Mares="Até o Mar Vulcânico",Texto="Não derrete em água quente.",Icone=6,EmBreve=true},
	{Id="Boat_05_AbyssSubmarine",Nome="Submarino Pesqueiro",Preco=160000,Ilha="IlhaDaCinza",Rota="RouteToAbissal",Mares="Todos os mares",Texto="Desce onde ninguém desce.",Icone=7,EmBreve=true},
}
B.Barco={} for i,b in B.Lista do b.n=i B.Barco[b.Id]=b end
-- ilhas em ordem. Missoes = quantas principais; Bloqueio = o que segura o caminho até a PRÓXIMA ilha
B.Ilhas={
	{Id="PortoMareBaixa",Nome="Porto Maré Baixa",Mar="MarDaVila",Proximo="IlhaCoralina",Barco="Boat_02_CoralBoat",Rota="RouteToCoralina",Bloqueio="Recifes perigosos",Missoes=3,Centro=V(0,0,0),Raio=330,Chegada=V(196,12,0),
		Docas={V(268,0,128),V(282,0,104),V(300,0,-15)},DocaOlha=-math.pi/2},
	{Id="IlhaCoralina",Nome="Ilha Coralina",Mar="RecifeSolar",Proximo="VilaDoBreu",Barco="Boat_Mist",Rota="RouteToBreu",Bloqueio="Neblina intensa",Missoes=4,Centro=V(1900,0,0),Raio=390,Chegada=V(1765,13,20),
		Docas={V(1620,0,34),V(1604,0,6),V(1622,0,-16)},DocaOlha=math.pi/2},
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
