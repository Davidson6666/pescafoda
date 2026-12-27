-- Config (ModuleScript) em ReplicatedStorage/Pesca/Config
-- Todos os números do minijogo ficam aqui. Ajuste sem mexer em código.
-- Servidor e cliente leem o mesmo arquivo, então nada diverge.

local Config = {}

Config.Timing = {
	CastCooldown = 1.0,       -- segundos entre dois lançamentos
	MinWaitBeforeBite = 4,    -- nenhuma mordida antes disso
	BiteWaitMin = 5,          -- espera aleatória mínima até a mordida
	BiteWaitMax = 12,         -- espera aleatória máxima até a mordida
	PreBiteTime = 1.2,        -- pré-fisgada visual (boia treme) antes da mordida
	HookWindow = 0.3,         -- janela de reação para fisgar (ajustar no teste de celular)
	HookLatencyGrace = 0.15,  -- folga de latência aceita pelo servidor além da janela
}

Config.Tension = {
	Start = 40,
	Max = 100,                -- chegou aqui: a linha arrebenta
	Min = 0,                  -- ficou aqui por SlackTime: o peixe se solta
	HoldRise = 22,            -- sobe por segundo enquanto o jogador segura
	ReleaseFall = 18,         -- desce por segundo ao soltar
	SlackTime = 1.5,          -- segundos com linha frouxa antes do peixe escapar
	DangerHigh = 80,          -- acima disto: aviso "LINHA QUASE ARREBENTANDO!"
	DangerLow = 15,           -- abaixo disto: aviso "O PEIXE ESTÁ ESCAPANDO!"
	DirectionStep = 6,        -- quanto a zona segura se desloca a cada puxão
	DirectionMax = 14,        -- limite do deslocamento lateral acumulado
}

Config.Progress = {
	InZoneRate = 22,          -- progresso por segundo com a tensão dentro da zona
	DefaultEscapeRate = 8,    -- progresso perdido por segundo fora da zona (se a fase não define)
}

Config.Input = {
	MaxHoldEventsPerSecond = 20, -- anti-spam: eventos de segurar aceitos por segundo
}

Config.Cast = {
	MaxDistance = 60,         -- distância máxima entre o jogador e o ponto de lançamento
	ForwardDistance = 35,     -- distância usada pelo cliente para escolher o ponto
	MaxDriftFromCast = 25,    -- quanto o jogador pode se afastar durante a luta
}

Config.Snapshot = 0.1       -- intervalo, em segundos, do envio de estado da luta ao cliente
Config.FailXPFraction = 0.1 -- XP de consolação em falhas (fração do XP da espécie)

-- Faixas do exemplar: pela proporção do peso em relação à média da espécie
Config.Faixas = {
	{ Name = "Normal",   MaxRatio = 1.2,      Multiplier = 1 },
	{ Name = "Grande",   MaxRatio = 1.6,      Multiplier = 1.5 },
	{ Name = "Gigante",  MaxRatio = 2.2,      Multiplier = 2.5 },
	{ Name = "Troféu",   MaxRatio = 2.6,      Multiplier = 5 },
	{ Name = "Lendário", MaxRatio = math.huge, Multiplier = 12 },
}

-- Espécies.
-- SpawnWeight: chance relativa de aparecer.
-- Phases: lista de fases. Kind "Fight" = tensão e progresso; "Track" = segurar para seguir o rastro.
Config.Species = {
	["Sardinha-prateada"] = {
		Rarity = "Comum", SpawnWeight = 55, BaseValue = 10, BaseXP = 1, RarityMultiplier = 1,
		WeightRange = { 0.2, 0.8 }, SizeRange = { 0.15, 0.35 },
		Phases = {
			{ Kind = "Fight", Name = "Disputa", FightDuration = 15, Need = 60,
				TensionTolerance = 10, DriftAmplitude = 8, DirectionChangeRate = 0.6,
				PullStrength = 25, PullInterval = 6, EscapeRate = 8 },
		},
	},
	["Robalo-do-Recife"] = {
		Rarity = "Incomum", SpawnWeight = 27, BaseValue = 25, BaseXP = 2, RarityMultiplier = 1.5,
		WeightRange = { 1.0, 4.0 }, SizeRange = { 0.4, 0.8 },
		Phases = {
			{ Kind = "Fight", Name = "Disputa", FightDuration = 15, Need = 70,
				TensionTolerance = 10, DriftAmplitude = 10, DirectionChangeRate = 0.8,
				PullStrength = 25, PullInterval = 4, EscapeRate = 8 },
		},
	},
	["Raia Dourada"] = {
		Rarity = "Raro", SpawnWeight = 12, BaseValue = 60, BaseXP = 4, RarityMultiplier = 3,
		WeightRange = { 10, 60 }, SizeRange = { 1.2, 2.2 },
		Phases = {
			{ Kind = "Fight", Name = "Disputa", FightDuration = 20, Need = 100,
				TensionTolerance = 8, DriftAmplitude = 14, DirectionChangeRate = 1.0,
				PullStrength = 30, PullInterval = 3, EscapeRate = 8 },
		},
	},
	["Enguia-neon"] = {
		Rarity = "Épico", SpawnWeight = 5, BaseValue = 150, BaseXP = 8, RarityMultiplier = 6,
		WeightRange = { 2, 8 }, SizeRange = { 0.8, 1.5 },
		Phases = {
			{ Kind = "Fight", Name = "Disputa", FightDuration = 25, Need = 120,
				TensionTolerance = 6, DriftAmplitude = 18, DirectionChangeRate = 1.6,
				PullStrength = 30, PullInterval = 2.5, EscapeRate = 10 },
		},
	},
	["Leviatã da Maré"] = {
		Rarity = "Lendário", SpawnWeight = 1, BaseValue = 600, BaseXP = 16, RarityMultiplier = 12,
		WeightRange = { 80, 300 }, SizeRange = { 4, 8 }, ForceFaixa = "Lendário",
		Phases = {
			{ Kind = "Track", Name = "Rastro", FightDuration = 12, Need = 100,
				InRate = 25, EscapeRate = 12 },
			{ Kind = "Fight", Name = "Combate", FightDuration = 25, Need = 150,
				TensionTolerance = 5, DriftAmplitude = 20, DirectionChangeRate = 1.2,
				PullStrength = 30, PullInterval = 2, EscapeRate = 12 },
			{ Kind = "Fight", Name = "Captura final", FightDuration = 25, Need = 200,
				TensionTolerance = 5, DriftAmplitude = 12, DirectionChangeRate = 2.0,
				PullStrength = 35, PullInterval = 1.5, EscapeRate = 14 },
		},
	},
}

return Config
