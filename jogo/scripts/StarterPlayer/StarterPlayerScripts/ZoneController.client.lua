-- ZoneController: descobre em qual zona o jogador está (4x por segundo, por distância, sem .Touched).
-- Publica em atributos do jogador: Zona, TipoZona, Mar. O minimapa futuro lê daqui e de "Descobertas".
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage") local TS=game:GetService("TweenService") local CS=game:GetService("CollectionService")
local W=require(RS.Shared.Config.WorldConfig)
local pl=Players.LocalPlayer
-- As zonas são copiadas uma vez: continuam valendo mesmo quando o streaming descarrega a peça
local zonas={}
local function add(p) zonas[p.Name]={n=p.Name,x=p.Position.X,z=p.Position.Z,r=p:GetAttribute("Raio") or p.Size.X/2,t=p:GetAttribute("Tipo"),m=p:GetAttribute("Mar"),pr=p:GetAttribute("Prioridade") or 0} end
for _,p in CS:GetTagged("ZonaMaritima") do add(p) end CS:GetInstanceAddedSignal("ZonaMaritima"):Connect(add)
local gui=Instance.new("ScreenGui") gui.Name="NomeDaZona" gui.ResetOnSpawn=false gui.DisplayOrder=2 gui.Parent=pl:WaitForChild("PlayerGui")
local box=Instance.new("Frame") box.AnchorPoint=Vector2.new(0.5,0) box.Position=UDim2.fromScale(0.5,0.13) box.Size=UDim2.new(0.8,0,0,84) box.BackgroundTransparency=1 box.Parent=gui
local function lab(y,h,font,color) local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Position=UDim2.fromOffset(0,y) l.Size=UDim2.new(1,0,0,h) l.Font=font l.TextColor3=color l.TextScaled=true l.Parent=box local s=Instance.new("UIStroke") s.Thickness=2 s.Color=Color3.fromRGB(12,40,70) s.Transparency=1 s.Parent=l l.TextTransparency=1 return l end
local l1=lab(0,50,Enum.Font.FredokaOne,Color3.new(1,1,1)) local l2=lab(52,24,Enum.Font.GothamBold,Color3.fromRGB(190,240,255))
local function fade(v,t) for _,l in {l1,l2} do TS:Create(l,TweenInfo.new(t),{TextTransparency=v}):Play() TS:Create(l:FindFirstChildOfClass("UIStroke"),TweenInfo.new(t),{Transparency=math.max(v,0.25)}):Play() end end
local atual,tk=nil,0
local function mostra(z)
	tk+=1 local k=tk l1.Text=z.n l2.Text=(W.Zonas[z.t] or {}).titulo or ""
	fade(0,0.5)
	task.delay(3.2,function() if tk==k then fade(1,0.8) end end)
end
while true do
	local cam=workspace.CurrentCamera local ch=pl.Character local root=ch and ch:FindFirstChild("HumanoidRootPart")
	local p=root and root.Position or cam.CFrame.Position
	local best for _,z in zonas do local d=(p.X-z.x)^2+(p.Z-z.z)^2 if d<z.r*z.r and (not best or z.pr>best.pr) then best=z end end
	if best and best.n~=atual then
		atual=best.n pl:SetAttribute("Zona",best.n) pl:SetAttribute("TipoZona",best.t) pl:SetAttribute("Mar",best.m)
		pl:SetAttribute("Desc_"..best.n:gsub("[^%w]",""),true)
		local tu=pl:GetAttribute("Tutorial") if tu==nil or tu=="Completed" then mostra(best) end -- no tutorial o nome da região não disputa a tela
	end
	task.wait(0.25)
end
