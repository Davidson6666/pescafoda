-- MarinaPessoal: a coleção. Todo barco que o jogador já conquistou fica ancorado na marina do Porto. Só ele vê os dele.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local S=require(script.Parent:WaitForChild("ProgressoEstado")) local W=require(RS.Shared.Config.WorldConfig) local BC=require(RS.Shared.BoatConfig) local V=Vector3.new
local MOD=RS:WaitForChild("Assets"):WaitForChild("BoatPreview") local CENTRO=V(20,0,300)
local LUGAR={Boat_01_WoodenSkiff={10,274},Boat_02_CoralBoat={31,276},Boat_Mist={2,324},Boat_03_Icebreaker={22,329},Boat_04_VolcanicVessel={60,346},Boat_05_AbyssSubmarine={-25,336}}
local LINHA={Boat_01_WoodenSkiff=0.1,Boat_02_CoralBoat=0.55,Boat_Mist=0.7,Boat_03_Icebreaker=1.4,Boat_04_VolcanicVessel=2.4,Boat_05_AbyssSubmarine=5.5}
local pasta=Instance.new("Folder") pasta.Name="MinhaMarina" pasta.Parent=workspace local vivos={}
local function atualiza() for id,l in LUGAR do local tem=S.Boats.Meus[id] if tem and not vivos[id] and MOD:FindFirstChild(id) then local m=MOD[id]:Clone() local cf=CFrame.new(l[1],-LINHA[id],l[2])*CFrame.Angles(0,math.pi,0) m:PivotTo(cf) for _,p in m:GetChildren() do if p.Name=="Detalhe" or p.Name=="Cordame" then p.CastShadow=false end end
	-- plaquinha com o nome
	local a=Instance.new("Attachment") a.Position=V(0,math.min(16,m:GetExtentsSize().Y*0.55)+5,0) a.Parent=m.PrimaryPart local g=Instance.new("BillboardGui") g.Size=UDim2.fromOffset(170,34) g.MaxDistance=70 g.LightInfluence=0 g.Adornee=a g.Parent=a local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1) t.Font=Enum.Font.GothamBold t.TextSize=17 t.TextColor3=Color3.fromRGB(255,236,190) t.TextStrokeTransparency=0.35 t.Text=BC.Barco[id].Nome t.Parent=g
	m.Parent=pasta vivos[id]={m=m,cf=cf,k=math.random()*6,b=BC.Barco[id].Balanco} elseif not tem and vivos[id] then vivos[id].m:Destroy() vivos[id]=nil end end end
S.Mudou:Connect(atualiza) atualiza()
local t,hz=0,0 Run.Heartbeat:Connect(function(dt) t+=dt hz+=dt if hz<1/30 then return end hz=0 if (workspace.CurrentCamera.CFrame.Position-CENTRO).Magnitude>230 then return end for _,x in vivos do local q=t+x.k x.m:PivotTo(x.cf*CFrame.new(0,math.sin(q*1.2)*0.16*x.b,0)*CFrame.Angles(math.sin(q)*0.016*x.b,0,math.cos(q*0.8)*0.022*x.b)) end end)
