-- PescaClient (LocalScript) em StarterPlayer/StarterPlayerScripts
-- Interface, entradas e feedback (visual, sonoro e háptico). Não decide nada: mostra o que o servidor manda.
-- Entradas: toque/clique no botão grande, barra de espaço ou botão A do controle.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HapticService = game:GetService("HapticService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local RS = game:GetService("ReplicatedStorage")

local Config = require(RS.Pesca.Config)
local Remotes = RS.Pesca.Remotes
local CastRE, HookRE, HoldRE = Remotes.Cast, Remotes.Hook, Remotes.Hold
local StateRE, SnapshotRE, ResultRE = Remotes.State, Remotes.Snapshot, Remotes.Result

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local BASE_FOV = camera.FieldOfView

-- ===== Helpers =====

local function make(className, props, parent)
	local o = Instance.new(className)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function corner(parent, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, parent)
end

-- Vibração: só funciona onde o aparelho ou controle expõe o motor. Falha em silêncio se não houver.
local function vibrate(duration)
	for _, input in ipairs({ Enum.UserInputType.Gamepad1, Enum.UserInputType.Touch }) do
		pcall(function()
			if HapticService:IsMotorSupported(input, Enum.VibrationMotor.Small) then
				HapticService:SetMotor(input, Enum.VibrationMotor.Small, 1)
				task.delay(duration, function()
					HapticService:SetMotor(input, Enum.VibrationMotor.Small, 0)
				end)
			end
		end)
	end
end

local function getWaterY()
	return 0.5 -- nível do mar do mundo
end

-- ===== Interface =====

local gui = make("ScreenGui", { Name = "PescaUI", ResetOnSpawn = false, IgnoreGuiInset = true }, player:WaitForChild("PlayerGui"))

local statusLabel = make("TextLabel", {
	Position = UDim2.new(0.05, 0, 0.03, 0), Size = UDim2.new(0.9, 0, 0, 40), BackgroundTransparency = 1,
	Text = "Toque em LANÇAR", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true,
}, gui)

-- Grupo da luta: aparece só durante o minijogo
local fightGroup = make("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, gui)

local dangerLabel = make("TextLabel", {
	Position = UDim2.new(0.05, 0, 0.09, 0), Size = UDim2.new(0.9, 0, 0, 34), BackgroundTransparency = 1,
	Text = "", TextColor3 = Color3.fromRGB(255, 150, 60), Font = Enum.Font.GothamBlack, TextScaled = true,
	TextTransparency = 1, ZIndex = 5,
}, fightGroup)

-- Banner grande de fisgada e de captura
local banner = make("TextLabel", {
	Position = UDim2.new(0.05, 0, 0.36, 0), Size = UDim2.new(0.9, 0, 0, 90), BackgroundTransparency = 1,
	Text = "", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextScaled = true,
	TextTransparency = 1, ZIndex = 10,
}, gui)
make("UIStroke", { Thickness = 3, Color = Color3.new(0, 0, 0) }, banner)

local phaseLabel = make("TextLabel", {
	Position = UDim2.new(0.05, 0, 0.16, 0), Size = UDim2.new(0.9, 0, 0, 30), BackgroundTransparency = 1,
	Text = "", TextColor3 = Color3.fromRGB(220, 230, 255), Font = Enum.Font.GothamBold, TextScaled = true,
}, fightGroup)

local tensionTitle = make("TextLabel", {
	Position = UDim2.new(0.1, 0, 0.21, 0), Size = UDim2.new(0.8, 0, 0, 24), BackgroundTransparency = 1,
	Text = "TENSÃO   (verde = zona segura)", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true,
}, fightGroup)

local tensionBar = make("Frame", {
	Position = UDim2.new(0.1, 0, 0.26, 0), Size = UDim2.new(0.8, 0, 0, 46),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40), BorderSizePixel = 0,
}, fightGroup)
corner(tensionBar, 8)

local tensionFill = make("Frame", {
	Size = UDim2.new(0.4, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 200, 60), BorderSizePixel = 0, ZIndex = 2,
}, tensionBar)
corner(tensionFill, 8)

local zoneFrame = make("Frame", {
	Position = UDim2.new(0.4, 0, 0, 0), Size = UDim2.new(0.2, 0, 1, 0),
	BackgroundColor3 = Color3.fromRGB(80, 210, 120), BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 3,
}, tensionBar)
make("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1) }, zoneFrame)

make("TextLabel", {
	Position = UDim2.new(0.1, 0, 0.32, 0), Size = UDim2.new(0.4, 0, 0, 20), BackgroundTransparency = 1,
	Text = "← frouxa: peixe escapa", TextColor3 = Color3.fromRGB(150, 200, 255), Font = Enum.Font.Gotham, TextScaled = true,
}, fightGroup)
make("TextLabel", {
	Position = UDim2.new(0.5, 0, 0.32, 0), Size = UDim2.new(0.4, 0, 0, 20), BackgroundTransparency = 1,
	Text = "esticada: linha arrebenta →", TextColor3 = Color3.fromRGB(255, 160, 90), Font = Enum.Font.Gotham,
	TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right,
}, fightGroup)

make("TextLabel", {
	Position = UDim2.new(0.1, 0, 0.42, 0), Size = UDim2.new(0.8, 0, 0, 24), BackgroundTransparency = 1,
	Text = "PROGRESSO DA CAPTURA", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true,
}, fightGroup)
local progBar = make("Frame", {
	Position = UDim2.new(0.1, 0, 0.47, 0), Size = UDim2.new(0.8, 0, 0, 26),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40), BorderSizePixel = 0,
}, fightGroup)
corner(progBar, 8)
local progFill = make("Frame", {
	Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(80, 170, 255), BorderSizePixel = 0,
}, progBar)
corner(progFill, 8)

-- Botão principal: LANÇAR / AGUARDE / FISGAR! / RECOLHER / CONTINUAR
local actionBtn = make("TextButton", {
	Name = "AcaoPrincipal", Position = UDim2.new(0.2, 0, 0.8, 0), Size = UDim2.new(0.6, 0, 0, 90),
	BackgroundColor3 = Color3.fromRGB(40, 120, 200), TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBlack, TextScaled = true, Text = "LANÇAR", AutoButtonColor = false,
}, gui)
corner(actionBtn, 16)

-- Cartão de resultado
local card = make("Frame", {
	Position = UDim2.new(0.1, 0, 0.3, 0), Size = UDim2.new(0.8, 0, 0, 280),
	BackgroundColor3 = Color3.fromRGB(20, 25, 40), BackgroundTransparency = 1, Visible = false, ZIndex = 20,
}, gui)
corner(card, 16)
local cardTitle = make("TextLabel", {
	Position = UDim2.new(0.05, 0, 0.04, 0), Size = UDim2.new(0.9, 0, 0, 44), BackgroundTransparency = 1,
	Text = "", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextScaled = true, ZIndex = 21,
}, card)
local cardBody = make("TextLabel", {
	Position = UDim2.new(0.05, 0, 0.22, 0), Size = UDim2.new(0.9, 0, 0.74, 0), BackgroundTransparency = 1,
	Text = "", TextColor3 = Color3.fromRGB(230, 235, 245), Font = Enum.Font.GothamMedium, TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 21,
}, card)

local toastLabel = make("TextLabel", {
	Position = UDim2.new(0.1, 0, 0.62, 0), Size = UDim2.new(0.8, 0, 0, 40), BackgroundTransparency = 1,
	Text = "", TextColor3 = Color3.fromRGB(255, 230, 150), Font = Enum.Font.GothamBold, TextScaled = true,
	TextTransparency = 1,
}, gui)

local function setStatus(text)
	statusLabel.Text = text
end

local function setAction(text, color)
	actionBtn.Text = text
	actionBtn.BackgroundColor3 = color or Color3.fromRGB(40, 120, 200)
end

local function showBanner(text, color)
	banner.Text = text
	banner.TextColor3 = color or Color3.new(1, 1, 1)
	banner.TextTransparency = 0
	banner.Size = UDim2.new(0.6, 0, 0, 70)
	TweenService:Create(banner, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0.9, 0, 0, 90),
	}):Play()
	task.delay(0.9, function()
		TweenService:Create(banner, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
	end)
end

local function showToast(text)
	toastLabel.Text = text
	toastLabel.TextTransparency = 0
	task.delay(2, function()
		TweenService:Create(toastLabel, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
	end)
end

local function punchCamera()
	TweenService:Create(camera, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { FieldOfView = BASE_FOV - 10 }):Play()
	task.delay(0.1, function()
		TweenService:Create(camera, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { FieldOfView = BASE_FOV }):Play()
	end)
end

local function hideCard()
	card.Visible = false
end

-- ===== Mundo: boia e linha (só visual, local) =====

local bobber, line
local bobberBase = Vector3.new()
local bobberOffset, bobberTarget = 0, 0
local shaking = false

local function ripple(pos)
	local r = make("Part", {
		Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1, 1, 1), Anchored = true,
		CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 0.3,
		Color = Color3.fromRGB(200, 235, 255), Material = Enum.Material.Glass,
		CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)),
	}, workspace)
	TweenService:Create(r, TweenInfo.new(0.8), { Size = Vector3.new(0.1, 9, 9), Transparency = 1 }):Play()
	Debris:AddItem(r, 1)
end

local function clearWorld()
	if bobber then
		bobber:Destroy()
		bobber = nil
	end
	if line then
		line:Destroy()
		line = nil
	end
	shaking = false
	bobberOffset, bobberTarget = 0, 0
end

local function makeWorld(castPos)
	clearWorld()
	bobberBase = castPos
	bobber = make("Part", {
		Shape = Enum.PartType.Ball, Size = Vector3.new(1.1, 1.1, 1.1), Anchored = true, CanCollide = false,
		CanQuery = false, CanTouch = false, Color = Color3.fromRGB(230, 60, 60), Material = Enum.Material.SmoothPlastic,
		Position = castPos + Vector3.new(0, 0.6, 0),
	}, workspace)
	line = make("Part", {
		Size = Vector3.new(0.05, 0.05, 1), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
		Color = Color3.fromRGB(235, 235, 235), Material = Enum.Material.SmoothPlastic,
	}, workspace)
end

-- ===== Estado do cliente =====

local clientState = "idle" -- idle, waiting, prebite, bite, hooking, fight, result
local holding = false
local lastSnap = nil
local shownTension, shownProgress = 40, 0

local function resetUi()
	fightGroup.Visible = false
	dangerLabel.TextTransparency = 1
	lastSnap = nil
	shownTension, shownProgress = 40, 0
end

-- ===== Entradas =====

local function getCastPoint()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end
	local look = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
	if look.Magnitude < 0.01 then
		look = hrp.CFrame.LookVector
	end
	look = look.Unit
	local p = hrp.Position + look * Config.Cast.ForwardDistance
	return Vector3.new(p.X, getWaterY(), p.Z)
end

local function actionDown()
	if clientState == "idle" then
		local castPos = getCastPoint()
		if castPos then
			CastRE:FireServer(castPos)
			setStatus("Lançando...")
		end
	elseif clientState == "waiting" or clientState == "prebite" then
		HookRE:FireServer() -- fisgou cedo: o servidor cancela e avisa
	elseif clientState == "bite" then
		clientState = "hooking"
		HookRE:FireServer()
		vibrate(0.15)
	elseif clientState == "fight" then
		holding = true
		HoldRE:FireServer(true)
	elseif clientState == "result" then
		hideCard()
		clientState = "idle"
		setStatus("Toque em LANÇAR")
		setAction("LANÇAR")
	end
end

local function actionUp()
	if holding then
		holding = false
		HoldRE:FireServer(false)
	end
end

actionBtn.MouseButton1Down:Connect(actionDown)
actionBtn.MouseButton1Up:Connect(actionUp)

UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
		actionDown()
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
		actionUp()
	end
end)

-- ===== Mensagens do servidor =====

StateRE.OnClientEvent:Connect(function(kind, data)
	if kind == "toast" or kind == "cancel" then
		if kind == "cancel" then
			clearWorld()
			resetUi()
			clientState = "idle"
			setStatus("Toque em LANÇAR")
			setAction("LANÇAR")
		end
		showToast(data)
	elseif kind == "waiting" then
		clientState = "waiting"
		makeWorld(data)
		setStatus("Aguardando mordida...")
		setAction("AGUARDE", Color3.fromRGB(90, 90, 110))
	elseif kind == "prebite" then
		clientState = "prebite"
		shaking = true
		setStatus("Algo se mexe...")
		ripple(bobberBase)
		task.delay(0.5, function()
			if clientState == "prebite" then ripple(bobberBase) end
		end)
	elseif kind == "bite" then
		clientState = "bite"
		shaking = false
		bobberTarget = -0.9
		setStatus("MORDIDA!")
		setAction("FISGAR!", Color3.fromRGB(230, 90, 40))
		showBanner("PEIXE FISGOU!", Color3.fromRGB(255, 220, 80))
		vibrate(0.25)
		ripple(bobberBase)
	elseif kind == "fight" then
		clientState = "fight"
		holding = false
		resetUi()
		fightGroup.Visible = true
		setStatus("Segure RECOLHER para puxar, solte para afrouxar")
		setAction("RECOLHER", Color3.fromRGB(40, 150, 90))
		phaseLabel.Text = "Silhueta desconhecida · Fase 1/" .. tostring(data.PhaseCount)
		punchCamera()
		vibrate(0.12)
	elseif kind == "phase" then
		phaseLabel.Text = string.format("Fase %d/%d · %s", data.PhaseIndex, data.PhaseCount, data.PhaseName)
		showBanner("PRÓXIMA FASE", Color3.fromRGB(150, 220, 255))
	end
end)

SnapshotRE.OnClientEvent:Connect(function(snap)
	if clientState ~= "fight" then return end
	lastSnap = snap
	phaseLabel.Text = string.format("Fase %d/%d · %s · %.0fs", snap.PhaseIndex, snap.PhaseCount, snap.PhaseName, snap.TimeLeft)
	if snap.Danger then
		dangerLabel.Text = "! " .. snap.Danger
		dangerLabel.TextTransparency = 0
	else
		dangerLabel.TextTransparency = 1
	end
end)

ResultRE.OnClientEvent:Connect(function(r)
	clearWorld()
	resetUi()
	clientState = "result"
	setAction("CONTINUAR", Color3.fromRGB(70, 70, 90))
	card.Visible = true
	card.BackgroundTransparency = 1
	TweenService:Create(card, TweenInfo.new(0.3), { BackgroundTransparency = 0.1 }):Play()
	if r.Success then
		setStatus("Pescaria concluída!")
		cardTitle.Text = "PEIXE CAPTURADO!"
		cardTitle.TextColor3 = Color3.fromRGB(255, 220, 80)
		cardBody.Text = string.format(
			"%s\nRaridade-base: %s\nCategoria: %s\nTamanho: %.2f m\nPeso: %.1f kg\nValor: %d moedas\nXP: +%d%s",
			r.Name, r.Rarity, r.Faixa, r.Size, r.Weight, r.Value, r.XP,
			r.NewRecord and "\n★ Novo recorde pessoal!" or ""
		)
		showBanner("CAPTURADO!", Color3.fromRGB(120, 255, 160))
		punchCamera()
	else
		setStatus("O peixe escapou")
		cardTitle.Text = "O PEIXE ESCAPOU"
		cardTitle.TextColor3 = Color3.fromRGB(255, 150, 120)
		cardBody.Text = string.format("%s\n\nXP de consolação: +%d", r.Reason, r.XP)
	end
end)

-- ===== Atualização por quadro =====

RunService.RenderStepped:Connect(function(dt)
	-- Boia: sobe e desce, treme na pré-fisgada, afunda na mordida
	if bobber then
		local t = os.clock()
		local target = bobberTarget
		if clientState == "waiting" then
			target = math.sin(t * 2) * 0.08
		end
		bobberOffset += (target - bobberOffset) * math.min(1, dt * 10)
		local jitter = shaking and Vector3.new((math.random() - 0.5) * 0.12, 0, (math.random() - 0.5) * 0.12) or Vector3.zero
		bobber.Position = bobberBase + Vector3.new(0, 0.6 + bobberOffset, 0) + jitter
	end

	-- Linha: do cabo da vara até a boia
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if line and bobber and hrp then
		local a = hrp.Position + Vector3.new(0, 1.8, 0) + hrp.CFrame.LookVector * 1.5
		local b = bobber.Position
		local len = (b - a).Magnitude
		if len > 0.05 then
			line.Size = Vector3.new(0.05, 0.05, len)
			line.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	-- Barras da luta: suavizadas para não tremer com o envio de 10 vezes por segundo
	if clientState == "fight" and lastSnap then
		local k = math.min(1, dt * 14)
		shownTension += (lastSnap.Tension - shownTension) * k
		local targetProg = lastSnap.Need > 0 and lastSnap.Progress / lastSnap.Need or 0
		shownProgress += (targetProg - shownProgress) * k

		tensionFill.Size = UDim2.new(math.clamp(shownTension / 100, 0, 1), 0, 1, 0)
		progFill.Size = UDim2.new(math.clamp(shownProgress, 0, 1), 0, 1, 0)

		if lastSnap.Kind == "Fight" then
			zoneFrame.Visible = true
			local half = lastSnap.Tolerance
			zoneFrame.Position = UDim2.new(math.clamp((lastSnap.Center - half) / 100, 0, 1), 0, 0, 0)
			zoneFrame.Size = UDim2.new(math.clamp(half * 2 / 100, 0, 1), 0, 1, 0)
		else
			zoneFrame.Visible = false
		end

		-- Cor e borda mudam com o perigo, mas o texto de aviso já diz o problema (não depende só de cor)
		if lastSnap.Tension >= Config.Tension.DangerHigh then
			tensionFill.BackgroundColor3 = Color3.fromRGB(255, 100, 40)
		elseif lastSnap.Tension <= Config.Tension.DangerLow then
			tensionFill.BackgroundColor3 = Color3.fromRGB(110, 185, 255)
		else
			tensionFill.BackgroundColor3 = Color3.fromRGB(255, 200, 60)
		end
		if line then
			line.Color = (lastSnap.Danger and Color3.fromRGB(255, 120, 80)) or Color3.fromRGB(235, 235, 235)
		end
	end
end)

resetUi()
print("[Pesca] cliente pronto")

-- Mostra a interface só quando dá para pescar ali (perto da água e com o barco parado)
do
	local rpw = RaycastParams.new()
	rpw.FilterType = Enum.RaycastFilterType.Include
	rpw.FilterDescendantsInstances = { workspace.Terrain }
	rpw.IgnoreWater = false
	task.spawn(function()
		while true do
			local show = clientState ~= "idle"
			if not show then
				local p = getCastPoint()
				local hit = p and workspace:Raycast(Vector3.new(p.X, 12, p.Z), Vector3.new(0, -24, 0), rpw)
				local char = player.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local moving = hum and hum.SeatPart and hum.SeatPart.AssemblyLinearVelocity.Magnitude > 4
				show = hit ~= nil and hit.Material == Enum.Material.Water and not moving
			end
			gui.Enabled = show
			task.wait(0.3)
		end
	end)
end
