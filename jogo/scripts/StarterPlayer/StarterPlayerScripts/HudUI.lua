-- HudUI: botões da Bolsa e do Fishdex, moedas, botão da vara (no lugar da barra padrão) e avisos de captura.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local UIS=game:GetService("UserInputService") local SG=game:GetService("StarterGui") local pl=game:GetService("Players").LocalPlayer
local K=require(script.Parent:WaitForChild("UIKit")) local E=require(script.Parent:WaitForChild("InventarioEstado")) local X=require(script.Parent:WaitForChild("FishingVFXController")) local IC=require(RS.Shared.InventoryConfig)
local H={} local g=K.PG:WaitForChild("HUD") local ln,sl,av=g.Linha,g.FishingToolSlot,g.Avisos K.Escala(ln.Escala) K.Escala(av.Escala)
-- ===== vara =====
task.spawn(function() for _=1,20 do if pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false) end) then break end task.wait(0.5) end end)
local function vara() local ch=pl.Character local t=ch and ch:FindFirstChildWhichIsA("Tool") if t and t:GetAttribute("Vara") then return t,true end for _,q in pl:WaitForChild("Backpack"):GetChildren() do if q:IsA("Tool") and q:GetAttribute("Vara") then return q,false end end end
local ult=0 local escS=1
function H.AlternaVara() if os.clock()-ult<0.25 then return end ult=os.clock() local h=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid") if not h or h.Health<=0 then return end local t,on=vara() if not t then return end escS=0.86 X.Som("Rangido",{vol=0.5,tom=on and 1.2 or 1.7,dur=2}) if on then h:UnequipTools() else h:EquipTool(t) end end
sl.MouseButton1Down:Connect(function() escS=0.88 end) sl.Activated:Connect(H.AlternaVara)
UIS.InputBegan:Connect(function(i,gp) if (i.KeyCode==Enum.KeyCode.One or i.KeyCode==Enum.KeyCode.KeypadOne) and not UIS:GetFocusedTextBox() or i.KeyCode==Enum.KeyCode.DPadUp and not gp then H.AlternaVara() end if gp then return end if i.KeyCode==Enum.KeyCode.B then H.AbreBolsa() elseif i.KeyCode==Enum.KeyCode.L then H.AbreDex() elseif i.KeyCode==Enum.KeyCode.M then H.AbreMissoes() elseif i.KeyCode==Enum.KeyCode.J then H.AbreJornada() end end)
local ESC={Hooked=true,Fighting=true,Caught=true,Escaped=true} local cur,brilho,tt=1,0,0
Run.RenderStepped:Connect(function(dt)
	tt+=dt local ch=pl.Character local t,on=vara() local est=ch and ch:GetAttribute("PescaEstado") g.Enabled=not pl:GetAttribute("CenaAtiva")
	sl.Visible=t~=nil and not ESC[est] and not pl:GetAttribute("JanelaAberta") ln.Visible=not ESC[est] or est=="Escaped"
	-- no começo só moedas; os outros botões chegam quando o tutorial termina
	local tu=pl:GetAttribute("Tutorial") local livre=tu=="Completed" for _,n in {"Bolsa","Fishdex","Missoes","Jornada"} do ln[n].Visible=livre end local chama=tu=="CatchFirstFish" and t~=nil and not on
	if t then K.Icone(sl,K.Vara[t:GetAttribute("Vara")] or 0) end
	escS+=((on and 1.1 or 1)-escS)*math.min(1,dt*14) sl.Escala.Scale=K.S*escS brilho+=((on and 1 or 0)-brilho)*math.min(1,dt*10)
	sl.Brilho.Luz.Transparency=1-brilho*(0.85+0.15*math.sin(tt*3)) sl.Brilho.Luz2.Transparency=1-brilho*(0.22+0.08*math.sin(tt*3)) sl.ImageColor3=Color3.new(1,1,1):Lerp(Color3.fromRGB(176,196,220),1-brilho) if chama then local k=0.5+0.5*math.sin(tt*6) sl.Escala.Scale=K.S*(1.06+0.1*k) sl.ImageColor3=Color3.new(1,1,1) sl.Brilho.Luz.Transparency=0.1+0.5*k end sl.Tecla.Visible=UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
end)
-- ===== moedas: contam subindo =====
local mostra,alvo=0,0 local function conta() alvo=E.Coins local de=mostra local t0=os.clock() task.spawn(function() local meu=alvo while meu==alvo do local a=math.min(1,(os.clock()-t0)/0.8) mostra=de+(alvo-de)*(1-(1-a)^3) ln.Moedas.T.Text=K.num(math.floor(mostra+0.5)) if a>=1 then break end task.wait() end end) end
E.Mudou:Connect(function(q,d) if q=="tudo" or q=="moedas" then conta() if q=="moedas" and d and d>0 then ln.Moedas.Pulo.Scale=1.25 K.tw(ln.Moedas.Pulo,0.4,{Scale=1},Enum.EasingStyle.Back) end end end)
-- ===== botões =====
local bolsaNova,dexNova=0,false
local function selos() local cheia=E.Quantos()>=IC.Capacidade bolsaNova=math.min(bolsaNova,E.Quantos()) local a=ln.Bolsa.Aviso a.Visible=bolsaNova>0 or cheia a.T.Text=cheia and "!" or (bolsaNova>99 and "99" or tostring(bolsaNova)) ln.Fishdex.Aviso.Visible=dexNova end
local function soDepois(fn) return function() if pl:GetAttribute("Tutorial")=="Completed" and not pl:GetAttribute("Festa") then fn() end end end
function H.LigaMais(mi,jo) H.AbreMissoes=soDepois(mi.Janela.Alterna) H.AbreJornada=soDepois(jo.Janela.Alterna) K.Toque(ln.Missoes,H.AbreMissoes) K.Toque(ln.Jornada,H.AbreJornada) local S=require(script.Parent:WaitForChild("ProgressoEstado")) local function b() local n=mi.Prontas() ln.Missoes.Aviso.Visible=n>0 ln.Missoes.Aviso.T.Text=tostring(n) ln.Jornada.Aviso.Visible=false end b() S.Mudou:Connect(b) end
function H.Liga(bolsa,dex) H.AbreBolsa=soDepois(function() bolsaNova=0 selos() bolsa.Alterna() end) H.AbreDex=soDepois(function() dexNova=false selos() dex.Alterna() end) K.Toque(ln.Bolsa,H.AbreBolsa) K.Toque(ln.Fishdex,H.AbreDex) end
E.Mudou:Connect(selos)
-- ===== avisos: um de cada vez, só depois que a cena da captura termina =====
local fila,rodando={},false
local function livre() local ch=pl.Character return ch and ch:GetAttribute("PescaEstado")~="Caught" and not pl:GetAttribute("CenaAtiva") and not pl:GetAttribute("Festa") end
local function passa()
	if rodando then return end rodando=true
	while #fila>0 do while not livre() do task.wait(0.15) end
		local a=table.remove(fila,1) if a.vale and not a.vale() then continue end local c=av.Cartao c.Borda.Color=a.cor or K.GOLD c.Titulo.Text=a.titulo c.Titulo.TextColor3=a.cor or K.GOLD c.Nome.Text=a.nome c.Extra.Text=a.extra or "" if a.folha then K.Ic(c.Peixe,a.folha,a.icone) else K.FotoPeixe(c.Peixe,a.id,a.cat or "Normal") end
		c.Position=UDim2.new(0,0,0,-190) c.Visible=true K.tw(c,0.35,{Position=UDim2.new()},Enum.EasingStyle.Back) X.Notas(a.notas or {12,19},0.07,0.3) local t=a.dur or 2.3 local t0=os.clock() while os.clock()-t0<t and livre() do task.wait() end K.tw(c,0.22,{Position=UDim2.new(0,0,0,-190)},Enum.EasingStyle.Quart,Enum.EasingDirection.In) task.wait(0.26) c.Visible=false end
	rodando=false
end
function H.Aviso(a) if #fila>8 then return end fila[#fila+1]=a task.spawn(passa) end
local dados={}
E.Pescou:Connect(function(x) bolsaNova+=1 selos() dados[x.UniqueId]=x end)
RS.Remotes.FishingOutcome.OnClientEvent:Connect(function(o) if o.tipo~="Capturado" or not o.uid then return end local x=dados[o.uid] or E.Fish[o.uid] table.clear(dados)
	if pl:GetAttribute("Tutorial")~="Completed" then return end -- no tutorial só uma mensagem por vez
	local cor=K.Cor(o.raridade) H.Aviso({id=o.id,cat=o.categoria,cor=cor,titulo="ADICIONADO AO INVENTÁRIO",nome=o.nome..(o.categoria~="Normal" and " — "..o.categoria or ""),extra=K.kg(o.kg)..(o.protegido and "  ·  protegido automaticamente" or "  ·  vale "..K.num(o.valor).." moedas")})
	if o.novo then dexNova=true selos() H.Aviso({id=o.id,cat=o.categoria,titulo="NOVA ESPÉCIE DESCOBERTA!",nome=o.nome,extra="Veja os detalhes no Fishdex.",notas={12,16,19,24},dur=2.8})
	elseif o.recPeso or o.recTamanho then H.Aviso({id=o.id,cat=o.categoria,titulo="NOVO RECORDE PESSOAL!",nome=(o.recPeso and "Mais pesado: " or "Maior: ")..o.nome,extra=o.recPeso and K.kg(o.kg) or K.m(o.metros),notas={16,19,24},dur=2.6}) end end)
return H
