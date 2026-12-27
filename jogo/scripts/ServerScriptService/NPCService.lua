-- NPCService: prepara os NPCs do NPCConfig (botão, dados, animação) e responde quem está perto de quem.
local RS=game:GetService("ReplicatedStorage") local CS=game:GetService("CollectionService") local N=require(RS.Shared.NPCConfig)
local S={} S.Modelos={}
local ANIM={Calmo="rbxassetid://507766388",Alegre="rbxassetid://507766666",Sabia="rbxassetid://507766951"}
local ilhas=workspace:WaitForChild("World"):WaitForChild("Islands")
for id,c in N.NPC do
	local m=ilhas:FindFirstChild(c.Ilha) m=m and m:FindFirstChild("NPCs") m=m and m:FindFirstChild(id)
	if not m then warn("[NPC] falta o modelo",id) continue end S.Modelos[id]=m
	m:SetAttribute("NPCId",id) m:SetAttribute("DisplayName",c.DisplayName) m:SetAttribute("Subtitle",c.Subtitle) m:SetAttribute("Role",c.Servico) m:SetAttribute("InteractionRange",N.Distancia) m:SetAttribute("MapIcon",c.Icone)
	local h=m:WaitForChild("HumanoidRootPart") local p=h:FindFirstChild("Conversa") or Instance.new("ProximityPrompt") p.Name="Conversa" p.ActionText=c.Acao p.ObjectText=c.DisplayName p.Style=Enum.ProximityPromptStyle.Custom p.KeyboardKeyCode=Enum.KeyCode.E p.GamepadKeyCode=Enum.KeyCode.ButtonX p.HoldDuration=0 p.RequiresLineOfSight=false p.MaxActivationDistance=N.Distancia p.Exclusivity=Enum.ProximityPromptExclusivity.OneGlobally p.Parent=h
	CS:AddTag(m,"NPC") if c.Servico=="Peixes" then CS:AddTag(m,"VendedorDePeixes") end
	if m:FindFirstChild("Visual") then continue end -- os do porto têm movimento próprio (NPCVida, no cliente)
	task.spawn(function() local hum=m:FindFirstChildOfClass("Humanoid") local an=hum and hum:FindFirstChildOfClass("Animator") if not an then return end local a=Instance.new("Animation") a.AnimationId=ANIM[c.Idle] or ANIM.Calmo local ok,t=pcall(function() return an:LoadAnimation(a) end) if ok then t.Looped=true t.Priority=Enum.AnimationPriority.Idle t:Play(0.2,1,0.9+math.random()*0.2) end end)
end
local function pos(pl) local r=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") return r and r.Position end
function S.PertoDe(pl,id,dist) local p,c=pos(pl),N.NPC[id] return p~=nil and c~=nil and (p-c.Pos).Magnitude<=(dist or N.DistanciaCompra) end
function S.Perto(pl,servico) for id,c in N.NPC do if c.Servico==servico and S.PertoDe(pl,id) then return id,c end end return nil end
return S
