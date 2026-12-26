-- FishingConfig: todos os números da pesca ficam aqui.
local C={}
C.Estados={"Idle","Equipped","Aiming","Casting","ProjectileFlight","InvalidCast","WaterImpact","WaitingForBite","Nibble","Hooked","Fighting","Caught","Escaped","ReelingBack","Cooldown"}

C.Lance={
	VelMin=27, VelMax=64,        -- studs/s: força mínima (toque rápido) e máxima (segurar)
	Angulo=38, Gravidade=70,
	ForcaToque=0.45,             -- força de um toque rápido
	TempoCarga=1.0,              -- segundos para encher a força
	Solta=0.24,                  -- instante da animação em que o anzol sai da ponta
	Saida=Vector3.new(0.6,4.6,-3.4), -- ponto de saída em relação ao corpo
	ProfMin=1.2,                 -- água mais rasa que isso não vale
	DistMax=105, FolgaPosicao=9, -- validação do servidor
	Cooldown=0.35, CooldownInvalido=0.45,
	LinhaMax=125,                -- barco se afastou demais: recolhe sozinho
}
C.Espera={Min=2.4,Max=6.5,MinDepoisDaBeliscada=0.35,MaxDepoisDaBeliscada=0.9,Beliscadas={1,2}}
-- Fisgada: até "Perfeita" segundos dá bônus. A janela total é maior para não ser injusta no celular.
C.Fisgada={Perfeita=0.3,Total=0.95,BonusPerfeita=14,Bonus=4,FolgaPing=0.3}
C.Luta={
	Passo=1/60,
	Sobe=40, Desce=44,           -- quanto a tensão anda por segundo ao segurar e ao soltar
	Centro=54, Inicio=46,
	Arrebenta=0.32,              -- segundos com tensão no máximo até a linha romper
	Fuga=1.35, LimiteFuga=6,     -- segundos com a linha frouxa até o peixe fugir
	GanhoSegurando=1.12, GanhoSoltando=0.86, GanhoFora=0.35,
	TempoMax=75, Envio=1/12,
}
C.XPConsolo={Arrebentou=4,Escapou=3}
C.Botao={Teclado={Enum.KeyCode.MouseLeftButton,Enum.KeyCode.F},Controle=Enum.KeyCode.ButtonR2} -- troque aqui o botão de ação
C.Tremor=1      -- 0 desliga o tremor de câmera
C.Clarao=1      -- 0 desliga os clarões
C.Particulas=1  -- 0.35 = modo leve (o jogador muda no botão FX)
C.Img={Gota="rbxassetid://86761924878607",Raios="rbxassetid://82210475754991",Selo="rbxassetid://109496848832593",Anel="rbxassetid://93581899757067",Brilho="rbxassetid://96883483802203",Nevoa="rbxassetid://121519160442097",Cintilar="rbxassetid://138028795401859",
	Rompe="rbxassetid://118318114901973",Foge="rbxassetid://128527453983767",Seguro="rbxassetid://89119815665527",Carretilha="rbxassetid://97038401924852",Anzol="rbxassetid://137016002902549",Peixe="rbxassetid://108981212093611",Redemoinho="rbxassetid://124133510481285",Vortice="rbxassetid://119307909259103",OlhoMitico="rbxassetid://106929252372124",Linhas="rbxassetid://127978245591595",Aurora="rbxassetid://128286487707327",Relampago="rbxassetid://85199432131033",Floco="rbxassetid://105720674757059",FaixaNome="rbxassetid://84397419175987",Lua="rbxassetid://125281324823320",Reflexo="rbxassetid://124700082657420"}
C.Som={
	Lance={9120972321,0.7},Impacto={9125703162,0.55},Impacto2={9125702803,0.5},SplashG={9120585252,0.8},
	Carretilha={9114454025,0.35},Corrida={9114452629,0.35},Rangido={9125405369,0.3},Rompe={18854165813,0.8},
	Bolhas={9125409816,0.3},Beliscada={9120310416,0.55},Fisgou={5789211405,0.4},Mar={9113665498,0.18},
	Grave={1843025595,0.7},Drone={9043355570,0.6},Lendario={1836077274,0.55},Mitico={1836077107,0.6},
	Subida={1843027982,0.7},Subida2={1843519412,0.55},Trovao={9120032392,0.7},Raio={9116282646,0.6},Rugido={9113973520,3},Moedas={9113849162,1.4},Epico={1839314492,0.7},
}
return C
