-- FishingInputController: um único botão de ação para mouse, teclado, controle e toque (Input Action System).
local UIS=game:GetService("UserInputService") local pl=game:GetService("Players").LocalPlayer
local C=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FishingConfig"))
local E={Toque=false,Apertado=false}
local gui=pl:WaitForChild("PlayerGui"):WaitForChild("FishingUI")
local ctx=Instance.new("InputContext") ctx.Name="PescaContexto" ctx.Priority=1500
local function acao(n) local a=Instance.new("InputAction") a.Name=n a.Type=Enum.InputActionType.Bool a.Parent=ctx return a end
local function liga(a,k) local b=Instance.new("InputBinding") if typeof(k)=="Instance" then b.UIButton=k else b.KeyCode=k end b.Parent=a end
local mouse,outro=acao("Clique"),acao("Agir")
for _,k in C.Botao.Teclado do liga(k==Enum.KeyCode.MouseLeftButton and mouse or outro,k) end liga(outro,C.Botao.Controle)
liga(outro,gui.CastPrompt.Botao) liga(outro,gui.TensionMinigame.Recolher)
ctx.Parent=gui
local ap,so=Instance.new("BindableEvent"),Instance.new("BindableEvent") E.Apertou=ap.Event E.Soltou=so.Event
local function em() E.Apertado=true ap:Fire() end local function fora() if E.Apertado then E.Apertado=false so:Fire() end end
outro.Pressed:Connect(em) outro.Released:Connect(fora)
-- clique em cima de um botão da interface não lança a vara
mouse.Pressed:Connect(function()
	if UIS.PreferredInput==Enum.PreferredInput.Touch then return end
	local p=UIS:GetMouseLocation() local ins=game:GetService("GuiService"):GetGuiInset() for _,g in pl.PlayerGui:GetGuiObjectsAtPosition(p.X-ins.X,p.Y-ins.Y) do if g:IsA("GuiButton") and g.Visible and g~=gui.CapturePresentation.Toque then return end end
	em() end) mouse.Released:Connect(fora)
E.Simular=function(b) if b then em() else fora() end end -- usado pelo piloto de teste
local function pref() local t=UIS.PreferredInput E.Toque=t==Enum.PreferredInput.Touch E.Controle=t==Enum.PreferredInput.Gamepad if game:GetService("RunService"):IsStudio() and workspace:GetAttribute("ToqueTeste") then E.Toque=true E.Controle=false end end -- ToqueTeste: ver os botões de celular no Studio
pref() UIS:GetPropertyChangedSignal("PreferredInput"):Connect(pref) UIS.WindowFocusReleased:Connect(fora)
-- vibração do celular ou do controle
local hap={} function E.Vibrar(tipo) pcall(function() local h=hap[tipo] if not h then h=Instance.new("HapticEffect") h.Type=Enum.HapticEffectType[tipo] h.Parent=workspace hap[tipo]=h end h:Play() end) end
return E
