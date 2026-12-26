-- TutorialUIController: conversa curta com NPC (FalaUI) e quadros de comemoração (FestaUI).
local RS=game:GetService("ReplicatedStorage") local pl=game:GetService("Players").LocalPlayer local P=script.Parent local K=require(P:WaitForChild("UIKit")) local X=require(P:WaitForChild("FishingVFXController")) local N=require(RS.Shared.NPCConfig)
local T={} local fa=K.PG:WaitForChild("FalaUI") local fe=K.PG:WaitForChild("FestaUI") K.Escala(fa.Quadro.Escala) K.Escala(fe.Quadro.Escala)
-- ===== conversa =====
local acao,fechou local aberta=false
local function fechaFala() if not aberta then return end aberta=false fa.Enabled=false if pl:GetAttribute("JanelaAberta")=="FalaUI" then pl:SetAttribute("JanelaAberta",nil) end acao=nil local f=fechou fechou=nil if f then f() end end T.FecharFala=fechaFala
local function retrato(id) local v=fa.Quadro.Retrato.Vista v:ClearAllChildren() local m for _,i in workspace.World.Islands:GetChildren() do m=m or (i:FindFirstChild("NPCs") and i.NPCs:FindFirstChild(id)) end if not m or not m:FindFirstChild("Head") then return end
	m.Archivable=true local c=m:Clone() for _,d in c:GetDescendants() do if d:IsA("BillboardGui") or d:IsA("ProximityPrompt") or d:IsA("Light") or d:IsA("Highlight") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true end end c.Parent=v local cam=Instance.new("Camera") cam.FieldOfView=32 cam.Parent=v v.CurrentCamera=cam local h=c.Head.Position local fr=c.HumanoidRootPart.CFrame cam.CFrame=CFrame.lookAt(h+fr.LookVector*7.4+fr.RightVector*1.3+Vector3.new(0,0.5,0),h+Vector3.new(0,-0.45,0)) end
-- o: {npc,texto,botao,peixe,fn,fechou}. fn devolve true para manter aberta
function T.Falar(o) if pl:GetAttribute("CenaAtiva") then return end K.FechaTudo() aberta=true acao=o.fn fechou=o.fechou pl:SetAttribute("JanelaAberta","FalaUI") local q=fa.Quadro q.Nome.Text=N.NPC[o.npc].DisplayName q.Texto.Text=o.texto q.Botao.T.Text=o.botao or "OK" q.Botao.BackgroundTransparency=0
	local x=o.peixe q.Peixe.Visible=x~=nil q.Texto.Size=UDim2.new(1,-226,0,x and 52 or 100) if x then K.FotoPeixe(q.Peixe.Foto,x.SpeciesId,x.Category) q.Peixe.Nome.Text=x.SpeciesName q.Peixe.Medidas.Text=K.kg(x.WeightKg).."  ·  "..K.m(x.SizeMeters) q.Peixe.Valor.Text=K.num(x.SellValue) end
	pcall(retrato,o.npc) fa.Enabled=true q.Escala.Scale=K.S*0.85 K.tw(q.Escala,0.26,{Scale=K.S},Enum.EasingStyle.Back) X.Som("Beliscada",{vol=0.5,tom=1.2,dur=2}) end
K.Toque(fa.Quadro.Botao,function() local f=acao if not f then fechaFala() return end acao=nil fa.Quadro.Botao.BackgroundTransparency=0.5 local fica=f() if fica then acao=f fa.Quadro.Botao.BackgroundTransparency=0 elseif aberta then fechaFala() end end) K.Toque(fa.Quadro.Fechar,fechaFala)
pl:GetAttributeChangedSignal("CenaAtiva"):Connect(function() if pl:GetAttribute("CenaAtiva") then fechaFala() end end)
-- ===== comemoração: uma de cada vez =====
local fila,rodando,toque={},false,nil
local function livre() local ch=pl.Character return ch and ch:GetAttribute("PescaEstado")~="Caught" and not pl:GetAttribute("CenaAtiva") end
local function mostra(o)
	local q=fe.Quadro q.Titulo.Text=o.titulo q.Titulo.TextColor3=o.cor or K.GOLD q.Borda.Color=o.cor or K.GOLD q.Botao.T.Text=o.botao or "CONTINUAR" local li=o.linhas~=nil q.Icone.Visible=not li q.Nome.Visible=not li q.Extra.Visible=not li if not li then K.Ic(q.Icone,o.folha or 1,o.icone or 0) q.Nome.Text=o.nome or "" q.Extra.Text=o.extra or "" end
	for i=1,3 do local l=q["L"..i] local d=li and o.linhas[i] l.Visible=d~=nil and d~=false if l.Visible then K.Ic(l.Icone,d[1],d[2]) l.T.Text=d[3] end end if li and o.extra then q.Extra.Visible=true q.Extra.Text=o.extra end
	pl:SetAttribute("Festa",true) fe.Enabled=true fe.Sombra.BackgroundTransparency=1 K.tw(fe.Sombra,0.2,{BackgroundTransparency=0.45}) q.Escala.Scale=K.S*0.5 K.tw(q.Escala,0.36,{Scale=K.S},Enum.EasingStyle.Back) X.Notas(o.notas or {12,16,19,24},0.08,0.4) if o.som then X.Som(o.som,{vol=1}) end
	if o.moedas then task.spawn(function() local t0=os.clock() while os.clock()-t0<0.9 do local a=math.min(1,(os.clock()-t0)/0.9) q.Nome.Text="+ "..K.num(math.floor(o.moedas*(1-(1-a)^3)+0.5)).." moedas" task.wait() end q.Nome.Text="+ "..K.num(o.moedas).." moedas" end) end
	toque=false local t0=os.clock() while not toque and (not o.auto or os.clock()-t0<o.auto) do task.wait() end K.tw(q.Escala,0.14,{Scale=K.S*0.6},Enum.EasingStyle.Quart,Enum.EasingDirection.In) task.wait(0.14) fe.Enabled=false pl:SetAttribute("Festa",nil) if o.fim then task.spawn(o.fim) end end
function T.Festa(o) fila[#fila+1]=o if rodando then return end rodando=true task.spawn(function() while #fila>0 do while not livre() do task.wait(0.15) end mostra(table.remove(fila,1)) task.wait(0.05) end rodando=false end) end
K.Toque(fe.Quadro.Botao,function() toque=true end)
game:GetService("UserInputService").InputBegan:Connect(function(i) local k=i.KeyCode if fe.Enabled and (k==Enum.KeyCode.ButtonA or k==Enum.KeyCode.Return) then toque=true elseif aberta and (k==Enum.KeyCode.ButtonB or k==Enum.KeyCode.Escape) then fechaFala() elseif aberta and k==Enum.KeyCode.ButtonA then local f=acao if f then acao=nil if not f() then fechaFala() end end end end)
function T.Aberta() return aberta end
return T
