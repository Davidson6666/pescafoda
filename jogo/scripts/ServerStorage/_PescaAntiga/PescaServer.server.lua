-- PescaServer (Script) em ServerScriptService
-- Autoridade do minijogo. Valida lançamento, decide a mordida, simula a tensão e entrega recompensas.
-- O cliente só envia intenções (lançar, fisgar, segurar). Ele nunca envia peso, raridade ou recompensa.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")

local Config = require(RS.Pesca.Config)
local Remotes = RS.Pesca.Remotes
local CastRE, HookRE, HoldRE = Remotes.Cast, Remotes.Hook, Remotes.Hold
local StateRE, SnapshotRE, ResultRE = Remotes.State, Remotes.Snapshot, Remotes.Result

-- Lista ordenada de espécies, para a escolha aleatória ser estável
local SPECIES_LIST = {}
for name, sp in pairs(Config.Species) do
	sp.Name = name
	table.insert(SPECIES_LIST, sp)
end
table.sort(SPECIES_LIST, function(a, b) return a.Name < b.Name end)

local sessions = {}    -- [Player] = sessão de pesca
local holdWindow = {}  -- [Player] = { count, start } para o anti-spam
local fishdex = {}     -- [Player] = { [nome] = maior peso }. Só em memória nesta versão

local finishFail -- declarado antes, definido mais abaixo

local function now()
	return os.clock()
end

local function randRange(a, b)
	return a + (b - a) * math.random()
end

local function clamp(v, lo, hi)
	return math.max(lo, math.min(hi, v))
end

local function pickWeighted(list, getWeight)
	local total = 0
	for _, item in ipairs(list) do
		total += getWeight(item)
	end
	local r = math.random() * total
	for _, item in ipairs(list) do
		r -= getWeight(item)
		if r <= 0 then return item end
	end
	return list[#list]
end

local function faixaFor(ratio)
	for _, f in ipairs(Config.Faixas) do
		if ratio <= f.MaxRatio then return f end
	end
	return Config.Faixas[#Config.Faixas]
end

local function getSession(player)
	local s = sessions[player]
	if not s then
		s = { state = "idle", token = 0, lastCast = 0, lastSnap = 0, holding = false }
		sessions[player] = s
	end
	return s
end

local function getHRP(player)
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

-- Água válida: o ponto precisa cair na água do terreno (vale para o mundo inteiro)
local waterParams = RaycastParams.new()
waterParams.FilterType = Enum.RaycastFilterType.Include
waterParams.FilterDescendantsInstances = { workspace.Terrain }
waterParams.IgnoreWater = false
local function isOnWater(pos)
	if math.abs(pos.Y) > 8 then return false end
	local hit = workspace:Raycast(Vector3.new(pos.X, 12, pos.Z), Vector3.new(0, -24, 0), waterParams)
	return hit ~= nil and hit.Material == Enum.Material.Water
end

local function addStat(player, name, amount)
	local ls = player:FindFirstChild("leaderstats")
	local v = ls and ls:FindFirstChild(name)
	if v then v.Value += amount end
end

-- Volta ao estado parado e invalida timers antigos (token)
local function resetToIdle(s)
	s.token += 1
	s.state = "idle"
	s.holding = false
	s.castPos = nil
	s.species = nil
	s.phase = nil
end

-- Sorteia espécie, peso, tamanho e faixa no servidor, logo na mordida (o cliente não vê)
local function rollCatch(s)
	local sp = pickWeighted(SPECIES_LIST, function(x) return x.SpawnWeight end)
	local u = math.random()
	local w1, w2 = sp.WeightRange[1], sp.WeightRange[2]
	local z1, z2 = sp.SizeRange[1], sp.SizeRange[2]
	-- proporção em relação à média: quase sempre normal, raramente Troféu (2,2x) ou Lendário (2,6x)
	local ratio = 0.6 + 2.2 * u ^ 6
	local weight = (w1 + w2) / 2 * ratio
	local size = (z1 + z2) / 2 * ratio ^ (1 / 3)
	local faixa = faixaFor(ratio)
	if sp.ForceFaixa then
		for _, f in ipairs(Config.Faixas) do
			if f.Name == sp.ForceFaixa then faixa = f end
		end
	end
	s.species = sp
	s.faixa = faixa
	s.weight = math.floor(weight * 10 + 0.5) / 10
	s.size = math.floor(size * 100 + 0.5) / 100
end

local function initPhase(s)
	local p = s.phases[s.phaseIdx]
	s.phase = p
	s.phaseTime = 0
	s.progress = 0
	s.pullT = p.PullInterval or 999
	s.offset = 0
	s.center = 50
	s.slack = 0
	if p.Kind == "Fight" then
		s.tension = Config.Tension.Start
	end
end

local function startBite(player, s)
	s.state = "bite"
	s.token += 1
	local token = s.token
	rollCatch(s)
	s.hookDeadline = now() + Config.Timing.HookWindow + Config.Timing.HookLatencyGrace
	StateRE:FireClient(player, "bite")
	task.delay(Config.Timing.HookWindow + Config.Timing.HookLatencyGrace + 0.05, function()
		if s.token == token and s.state == "bite" then
			finishFail(player, s, "O peixe fugiu antes da fisgada.")
		end
	end)
end

local function startFight(player, s)
	s.state = "fight"
	s.token += 1
	s.holding = false
	s.phases = s.species.Phases
	s.phaseIdx = 1
	initPhase(s)
	s.lastSnap = 0
	StateRE:FireClient(player, "fight", { PhaseCount = #s.phases })
end

-- ===== Entradas do cliente =====

local function handleCast(player, castPos)
	if typeof(castPos) ~= "Vector3" then return end
	local s = getSession(player)
	local t = now()
	if s.state ~= "idle" then return end
	if t - s.lastCast < Config.Timing.CastCooldown then return end

	local hrp = getHRP(player)
	if not hrp then return end
	if (hrp.Position - castPos).Magnitude > Config.Cast.MaxDistance then
		StateRE:FireClient(player, "toast", "Ponto de lançamento longe demais.")
		return
	end
	if not isOnWater(castPos) then
		StateRE:FireClient(player, "toast", "Esse ponto não é água.")
		return
	end

	s.lastCast = t
	s.state = "waiting"
	s.castPos = castPos
	s.token += 1
	local token = s.token
	local wait = math.max(Config.Timing.MinWaitBeforeBite,
		randRange(Config.Timing.BiteWaitMin, Config.Timing.BiteWaitMax))

	StateRE:FireClient(player, "waiting", castPos)
	task.delay(math.max(0, wait - Config.Timing.PreBiteTime), function()
		if s.token == token and s.state == "waiting" then
			StateRE:FireClient(player, "prebite")
		end
	end)
	task.delay(wait, function()
		if s.token == token and s.state == "waiting" then
			startBite(player, s)
		end
	end)
end

local function handleHook(player)
	local s = sessions[player]
	if not s then return end
	if s.state == "waiting" then
		-- fisgou cedo demais: cancela sem recompensa, mas com aviso claro
		resetToIdle(s)
		StateRE:FireClient(player, "cancel", "Fisgou cedo demais! Espere a boia afundar.")
	elseif s.state == "bite" then
		if now() <= s.hookDeadline then
			startFight(player, s)
		else
			finishFail(player, s, "Você demorou para fisgar.")
		end
	end
end

local function handleHold(player, flag)
	if typeof(flag) ~= "boolean" then return end
	local t = now()
	local w = holdWindow[player]
	if not w or t - w.start >= 1 then
		w = { count = 0, start = t }
		holdWindow[player] = w
	end
	w.count += 1
	if w.count > Config.Input.MaxHoldEventsPerSecond then return end
	local s = sessions[player]
	if s and s.state == "fight" then
		s.holding = flag
	end
end

-- ===== Simulação da luta (só no servidor) =====

local function simulate(player, s, dt)
	local p = s.phase
	s.phaseTime += dt

	if p.Kind == "Track" then
		if s.holding then
			s.progress += (p.InRate or Config.Progress.InZoneRate) * dt
		else
			s.progress = math.max(0, s.progress - (p.EscapeRate or Config.Progress.DefaultEscapeRate) * dt)
		end
	else
		local T = Config.Tension
		s.tension = clamp(s.tension + (s.holding and T.HoldRise or -T.ReleaseFall) * dt, T.Min, T.Max)

		s.pullT -= dt
		if s.pullT <= 0 then
			s.tension = math.min(T.Max, s.tension + p.PullStrength)
			s.pullT = p.PullInterval
			local dir = (math.random() < 0.5) and -1 or 1
			s.offset = clamp(s.offset + dir * T.DirectionStep, -T.DirectionMax, T.DirectionMax)
		end

		s.center = clamp(50 + s.offset + p.DriftAmplitude * math.sin(s.phaseTime * p.DirectionChangeRate), 0, 100)
		local inZone = math.abs(s.tension - s.center) <= p.TensionTolerance
		if inZone then
			s.progress += Config.Progress.InZoneRate * dt
		else
			s.progress = math.max(0, s.progress - (p.EscapeRate or Config.Progress.DefaultEscapeRate) * dt)
		end

		if s.tension <= T.Min then
			s.slack += dt
		else
			s.slack = 0
		end
		if s.slack >= T.SlackTime then
			return "fail", "O peixe se soltou: a linha ficou frouxa demais."
		end
		if s.tension >= T.Max then
			return "fail", "A linha arrebentou!"
		end
	end

	if s.progress >= p.Need then
		if s.phaseIdx < #s.phases then
			s.phaseIdx += 1
			initPhase(s)
			StateRE:FireClient(player, "phase", { PhaseIndex = s.phaseIdx, PhaseCount = #s.phases, PhaseName = s.phase.Name })
			return "phase"
		end
		return "success"
	end
	if s.phaseTime >= p.FightDuration then
		return "fail", "O tempo acabou, o peixe escapou!"
	end
	return nil
end

local function sendSnapshot(player, s)
	local p = s.phase
	local danger
	if p.Kind == "Fight" then
		if s.tension >= Config.Tension.DangerHigh then
			danger = "LINHA QUASE ARREBENTANDO!"
		elseif s.tension <= Config.Tension.DangerLow then
			danger = "O PEIXE ESTÁ ESCAPANDO!"
		end
	end
	SnapshotRE:FireClient(player, {
		Kind = p.Kind,
		Tension = s.tension or 0,
		Center = s.center or 50,
		Tolerance = p.TensionTolerance or 0,
		Progress = s.progress,
		Need = p.Need,
		PhaseName = p.Name,
		PhaseIndex = s.phaseIdx,
		PhaseCount = #s.phases,
		TimeLeft = math.max(0, p.FightDuration - s.phaseTime),
		Danger = danger,
	})
end

-- ===== Fim da pescaria =====

finishFail = function(player, s, reason)
	local sp = s.species
	local xp = math.max(1, math.floor(sp.BaseXP * sp.RarityMultiplier * Config.FailXPFraction))
	addStat(player, "XP", xp)
	ResultRE:FireClient(player, { Success = false, Reason = reason, XP = xp })
	resetToIdle(s)
end

local function finishSuccess(player, s)
	local sp, f = s.species, s.faixa
	local value = math.floor(sp.BaseValue * f.Multiplier)
	local xp = math.floor(sp.BaseXP * sp.RarityMultiplier * f.Multiplier)

	local dex = fishdex[player] or {}
	fishdex[player] = dex
	local best = dex[sp.Name]
	local newRecord = best == nil or s.weight > best
	if newRecord then dex[sp.Name] = s.weight end

	addStat(player, "Moedas", value)
	addStat(player, "XP", xp)
	addStat(player, "Capturas", 1)

	ResultRE:FireClient(player, {
		Success = true, Name = sp.Name, Rarity = sp.Rarity, Faixa = f.Name,
		Size = s.size, Weight = s.weight, Value = value, XP = xp, NewRecord = newRecord,
	})
	resetToIdle(s)
end

-- ===== Ligações =====

CastRE.OnServerEvent:Connect(handleCast)
HookRE.OnServerEvent:Connect(handleHook)
HoldRE.OnServerEvent:Connect(handleHold)

RunService.Heartbeat:Connect(function(dt)
	local t = now()
	for player, s in pairs(sessions) do
		if s.state == "fight" then
			local hrp = getHRP(player)
			if not hrp or (hrp.Position - s.castPos).Magnitude > Config.Cast.MaxDistance + Config.Cast.MaxDriftFromCast then
				finishFail(player, s, "Você se afastou demais: a linha se rompeu.")
			else
				local result, reason = simulate(player, s, dt)
				if result == "success" then
					finishSuccess(player, s)
				elseif result == "fail" then
					finishFail(player, s, reason)
				elseif s.state == "fight" and t - s.lastSnap >= Config.Snapshot then
					s.lastSnap = t
					sendSnapshot(player, s)
				end
			end
		end
	end
end)

Players.PlayerAdded:Connect(function(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	for _, name in ipairs({ "Moedas", "XP", "Capturas" }) do
		local v = Instance.new("IntValue")
		v.Name = name
		v.Parent = ls
	end
	ls.Parent = player
end)

Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
	holdWindow[player] = nil
end)

print("[Pesca] servidor pronto")
