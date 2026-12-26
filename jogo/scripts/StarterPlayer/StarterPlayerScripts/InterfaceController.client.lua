-- InterfaceController: junta HUD, Bolsa, Fishdex e Mercado.
local P=script.Parent local K=require(P:WaitForChild("UIKit")) local H=require(P:WaitForChild("HudUI")) local B=require(P:WaitForChild("BolsaUI")) local D=require(P:WaitForChild("FishdexUI")) require(P:WaitForChild("MercadoUI"))
H.Liga(B.Janela,D.Janela) K.Medir()
local RS=game:GetService("ReplicatedStorage") local l={} for _,g in {"HUD","FishingInventoryUI","FishdexUI","FishMarketUI"} do for _,d in K.PG[g]:GetDescendants() do if d:IsA("ImageLabel") or d:IsA("ImageButton") then l[#l+1]=d end end end
for _,i in require(RS.Shared.FishDatabase).FolhaDeIcones do local q=Instance.new("ImageLabel") q.Image=i l[#l+1]=q end task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(l) end) end)
-- aviso honesto quando o perfil não carregou
local pl=game:GetService("Players").LocalPlayer pl:GetAttributeChangedSignal("DadosFalha"):Connect(function() if pl:GetAttribute("DadosFalha") then require(P.FishingUIController).Aviso("Seu progresso ainda está carregando. Tentando de novo...",nil,Color3.fromRGB(255,190,110),5) end end)
-- botões de teste: só no Studio
if game:GetService("RunService"):IsStudio() then local te=K.PG:WaitForChild("FishingUI").Teste local R=RS.Remotes:WaitForChild("TesteStudio",10) if R then for i,q in {{"Dar 12 peixes","peixes"},{"Zerar perfil","zerar"}} do local b=te.Tam:Clone() b.Name="Dado"..i b.Text=q[1] b:SetAttribute("Acao",true) b.LayoutOrder=90+i b.Parent=te b.Activated:Connect(function() R:FireServer(q[2],12) end) end end end
