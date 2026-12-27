-- FishingUIController: liga os dados da pesca nas telas de StarterGui.FishingUI.
local TS=game:GetService("TweenService") local RS=game:GetService("ReplicatedStorage") local pl=game:GetService("Players").LocalPlayer
local C=require(RS:WaitForChild("Shared"):WaitForChild("FishingConfig")) local P=require(RS.Shared.RarityPresentationConfig) local E=require(script.Parent:WaitForChild("FishingInputController"))
local G=pl:WaitForChild("PlayerGui"):WaitForChild("FishingUI") local U={G=G}
local cp,ha,tm,ca,fa=G.CastPrompt,G.HookedAlert,G.TensionMinigame,G.CapturePresentation,G.FailurePresentation
local TEAL,GOLD,CORAL,AZUL=Color3.fromRGB(52,222,206),Color3.fromRGB(255,202,92),Color3.fromRGB(255,102,86),Color3.fromRGB(130,180,255)
local BO,BI,QO,LI=Enum.EasingStyle.Back,Enum.EasingDirection.In,Enum.EasingStyle.Quart,Enum.EasingStyle.Linear
local function tw(o,t,p,s,d) local x=TS:Create(o,TweenInfo.new(t,s or QO,d or Enum.EasingDirection.Out),p) x:Play() return x end
local S,SB=1,1
local mp=G.MythicPresentation
local alvos={mp.Painel,mp.Pular,mp.Foto,G.Opcoes,cp.Dica,cp.Forca,ha.Centro,tm.Painel,ca.Cartao,fa.Cartao,G.Toast,G.Aviso,G.Teste}
local function medir()
	local v=workspace.CurrentCamera.ViewportSize S=math.clamp(math.min(v.X/1280,v.Y/720),0.7,1.25) SB=math.clamp(S*1.05,0.86,1.12)
	for _,a in alvos do a.Escala.Scale=S end cp.Botao.Escala.Scale=SB tm.Recolher.Escala.Scale=SB
	tm.Recolher.Position=E.Toque and UDim2.new(1,-150,1,-96) or UDim2.new(0.5,(285+92)*S,1,-90*S)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(medir) game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() task.defer(medir) end) medir()
local function pop(f,de,t) f.Escala.Scale=S*(de or 0.6) tw(f.Escala,t or 0.28,{Scale=S},BO) end
local vers={} local function versao(k) vers[k]=(vers[k] or 0)+1 return vers[k] end
local function num(x,c) local s=string.format("%."..(c or 0).."f",x) local i,d=s:match("^(%d+)%.?(%d*)$") i=i:reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","") return d~="" and i..","..d or i end
U.Num=num
local AC={["ã"]="Ã",["á"]="Á",["à"]="À",["â"]="Â",["é"]="É",["ê"]="Ê",["í"]="Í",["ó"]="Ó",["ô"]="Ô",["õ"]="Õ",["ú"]="Ú",["ç"]="Ç"}
local function mai(s) s=s:upper() for a,b in AC do s=s:gsub(a,b) end return s end
-- lançar
function U.Lancar(modo) -- nil esconde; "pegar", "lancar"
	cp.Visible=modo~=nil if not modo then return end
	cp.Botao.Visible=E.Toque cp.Botao.Texto.Text=modo=="pegar" and "PEGAR" or "LANÇAR"
	cp.Dica.Visible=(not E.Toque or modo=="recolher") and not ((U.Ensino or pl:GetAttribute("Tutorial")=="SellFirstFish") and modo=="lancar")
	local t=E.Controle and "R2" or "clique"
	cp.Dica.Texto.Text=modo=="pegar" and (E.Controle and "Pegue a vara para pescar" or "Aperte 1 para pegar a vara") or ("Segure o "..t.." para mirar")
end
function U.Forca(x) cp.Forca.Visible=x~=nil if x then cp.Forca.Cheio.Size=UDim2.fromScale(math.max(0.08,x),1) end end
function U.Botao(ap) local b=tm.Visible and tm.Recolher or cp.Botao tw(b.Escala,0.09,{Scale=SB*(ap and 0.9 or 1)}) end
-- fisgou
function U.Fisgou(jan,ensino)
	local k=versao("f") ha.Visible=true local c=ha.Centro c.Comando.Visible=not ensino c.Tempo.Visible=true local t=c.Titulo c.Escala.Scale=S t.Pulo.Scale=2.1 t.TextTransparency=0.4 t.UIStroke.Transparency=0.6 t.Rotation=-4
	tw(t.Pulo,0.16,{Scale=1},QO) tw(t,0.12,{TextTransparency=0,Rotation=0}) tw(t.UIStroke,0.12,{Transparency=0.25})
	c.Brilho.ImageTransparency=0.1 tw(c.Brilho,0.5,{ImageTransparency=0.6}) c.Raios.ImageTransparency=0.25 c.Raios.Rotation=0 tw(c.Raios,1.1,{ImageTransparency=1,Rotation=50})
	c.Comando.Texto.Text=E.Toque and "SEGURE PARA RECOLHER" or (E.Controle and "SEGURE R2 PARA RECOLHER" or "SEGURE PARA RECOLHER") c.Comando.Size=UDim2.fromOffset(330,46)
	c.Tempo.Cheio.Size=UDim2.fromScale(1,1) tw(c.Tempo.Cheio,jan,{Size=UDim2.fromScale(0,1)},LI)
	-- o botão grande já aparece para o dedo achar o lugar
	tm.Visible=true tm.Painel.Visible=false tm.Recolher.Visible=true tm.Recolher.Escala.Scale=SB*0.7 tw(tm.Recolher.Escala,0.2,{Scale=SB},BO) return k
end
-- o comando some na hora; o título termina a animação sozinho
function U.FisgouFim(ja) local k=versao("f") if ja then ha.Visible=false return end ha.Centro.Comando.Visible=false ha.Centro.Tempo.Visible=false task.delay(0.42,function() if vers.f==k then tw(ha.Centro.Titulo.Pulo,0.16,{Scale=0.01},QO,BI).Completed:Wait() if vers.f==k then ha.Visible=false end end end) end
-- luta
local vp=tm.Painel.Peixe.Vista local lutaT=0
function U.Luta(modelo,larg,centro)
	tm.Visible=true local p=tm.Painel p.Visible=true tm.Recolher.Visible=true pop(p,0.75) lutaT=0
	vp:ClearAllChildren() local src=RS.Assets.Fish:FindFirstChild(modelo,true)
	if src then local w=Instance.new("WorldModel") w.Parent=vp local m=src:Clone() for _,d in m:GetDescendants() do if d:IsA("MeshPart") then d.TextureID="" d.Color=Color3.fromRGB(28,66,96) d.Material=Enum.Material.SmoothPlastic end end m:PivotTo(CFrame.new()) m.Parent=w
		local cf,e=m:GetBoundingBox() local c=Instance.new("Camera") c.FieldOfView=30 local L=math.max(e.Y,e.Z) c.CFrame=CFrame.lookAt(cf.Position+Vector3.new(1,0.28,-0.35).Unit*L*2.15,cf.Position) c.Parent=vp vp.CurrentCamera=c end
	local b=p.Barra b.Perigo.Size=UDim2.fromScale(1-(centro+larg/2)/100,1) b.Frouxa.Size=UDim2.fromScale((centro-larg/2)/100,1)
	local z=p.Barra.Zona z.Position=UDim2.fromScale(centro/100,0.5) z.Size=UDim2.fromScale(larg/100,1)
end
local EST={alta={"TENSÃO ALTA! SOLTE",CORAL,C.Img.Rompe},baixa={"LINHA FROUXA! SEGURE",AZUL,C.Img.Foge},puxa={"ELE ESTÁ PUXANDO!",GOLD,C.Img.Peixe},segura={"BOA! CONTINUE ASSIM",TEAL,C.Img.Seguro}}
local ult
function U.LutaPasso(dt,s,hold)
	lutaT+=dt local p=tm.Painel local z=s:Zona() local k=(z=="segura" and s.puxando) and "puxa" or z
	if k~=ult then ult=k local e=EST[k] p.Estado.Text=e[1] p.Estado.TextColor3=e[2] p.IconeEstado.Image=e[3] p.IconeEstado.ImageColor3=e[2] p.Borda.Color=e[2] p.Barra.Marca.Brilho.ImageColor3=e[2] end
	local urg=(z=="alta" and math.clamp((s.tensao-s.max)/(100-s.max),0,1)) or (z=="baixa" and math.clamp((s.min-s.tensao)/s.min,0,1)) or 0
	local tr=z=="alta" and math.sin(lutaT*70)*(0.004+0.008*urg) or 0
	p.Barra.Marca.Position=UDim2.fromScale(math.clamp(s.tensao/100+tr,0.015,0.985),0.5) p.Barra.Marca.Brilho.ImageTransparency=0.35+math.sin(lutaT*(6+urg*14))*0.2
	p.Barra.Zona.BackgroundTransparency=z=="segura" and 0.02+0.06*math.sin(lutaT*8) or 0.4
	p.Position=UDim2.new(0.5,z=="alta" and math.noise(lutaT*30)*14*urg or 0,1,-22+(z=="baixa" and math.sin(lutaT*5)*4*urg or 0)) p.Borda.Thickness=3+urg*3*(0.5+0.5*math.sin(lutaT*16))
	p.IconeEstado.Rotation=z=="alta" and math.sin(lutaT*40)*14 or (z=="segura" and 0 or math.sin(lutaT*6)*8)
	p.Barra.IcoAlto.Size=UDim2.fromOffset(24+(z=="alta" and 8*math.abs(math.sin(lutaT*12)) or 0),24+(z=="alta" and 8*math.abs(math.sin(lutaT*12)) or 0)) p.Barra.IcoBaixo.Size=UDim2.fromOffset(24+(z=="baixa" and 8*math.abs(math.sin(lutaT*8)) or 0),24+(z=="baixa" and 8*math.abs(math.sin(lutaT*8)) or 0))
	local g=s.prog/100 p.Progresso.Cheio.Size=UDim2.fromScale(math.max(g,0.03),1) p.Progresso.Ico.Position=UDim2.fromScale(math.clamp(g,0.03,1),0.5) p.Progresso.Ico.Rotation=math.sin(lutaT*(s.puxando and 22 or 7))*(s.puxando and 14 or 5) p.Pct.Text=math.floor(s.prog).."%"
	vp.Rotation=math.sin(lutaT*(s.puxando and 13 or 4))*(s.puxando and 9 or 3)
	tm.Recolher.Icone.Rotation+=dt*(hold and 420 or (s.puxando and -160 or 0)) tm.Recolher.Aro.UIStroke.Transparency=hold and 0.05 or 0.45 tm.Recolher.Aro.UIStroke.Color=EST[k][2]
end
function U.LutaFim() ult=nil tm.Visible=false U.FisgouFim(true) end
-- avisos curtos
function U.Aviso(txt,icone,cor,dur)
	local k=versao("t") local t=G.Toast t.Visible=true t.Texto.Text=txt t.Icone.Image=icone or C.Img.Anzol t.Icone.ImageColor3=cor or TEAL t.UIStroke.Color=cor or TEAL t.Size=UDim2.fromOffset(game:GetService("TextService"):GetTextSize(txt,19,Enum.Font.GothamBold,Vector2.new(900,50)).X+76,44) pop(t,0.7,0.2)
	task.delay(dur or 1.3,function() if vers.t==k then tw(t.Escala,0.14,{Scale=0.01},QO,BI).Completed:Wait() if vers.t==k then t.Visible=false end end end)
end
function U.Global(d) local k=versao("g") local a=G.Aviso a.Visible=true a.Texto.Text=string.format(d.global and "NOVO RECORDE GLOBAL! %s: %s de %s kg" or "%s pescou %s de %s kg!",d.quem,d.nome,num(d.kg,1)) a.Texto.TextColor3=P.Cores[d.raridade] or GOLD a.UIStroke.Color=P.Cores[d.raridade] or GOLD pop(a,0.8) task.delay(4.5,function() if vers.g==k then a.Visible=false end end) end
function U.Falha(o,txt)
	local k=versao("x") local r=o.tipo=="Arrebentou" local c=fa.Cartao fa.Visible=true c.Titulo.Text=r and "A linha arrebentou!" or "O peixe escapou!" c.Size=UDim2.fromOffset(txt and 520 or 440,txt and 124 or 104) c.Dica.Size=UDim2.new(1,-120,0,txt and 40 or 20) c.Dica.TextWrapped=txt~=nil c.XP.Visible=txt==nil if txt then c.Titulo.Text="Quase lá! Tente de novo" end c.Dica.Text=txt or r and ((o.forca or 0)<45 and "Uma vara mais forte aguenta mais tensão" or "Solte quando a barra ficar vermelha") or "Não deixe a linha ficar frouxa"
	c.XP.Text="+"..o.xp.." XP pela tentativa" c.Icone.Image=r and C.Img.Rompe or C.Img.Foge c.Icone.ImageColor3=r and CORAL or AZUL c.Borda.Color=r and CORAL or AZUL c.Icone.Rotation=r and -30 or 0 tw(c.Icone,0.5,{Rotation=0},Enum.EasingStyle.Elastic) c.Position=UDim2.fromScale(0.5,0.26) pop(c,0.6,0.25)
	task.delay(txt and 4 or 2.1,function() if vers.x==k then tw(c.Escala,0.16,{Scale=0.01},QO,BI).Completed:Wait() if vers.x==k then fa.Visible=false end end end)
end
function U.Clarao(a,dur,cor) if C.Clarao<=0 then return end local f=G.Clarao f.BackgroundColor3=cor or Color3.new(1,1,1) f.BackgroundTransparency=1-a*C.Clarao tw(f,dur or 0.3,{BackgroundTransparency=1}) end
-- durante a cena de captura some com chat, lista de jogadores, mochila e nomes; volta tudo no fim
local escondeu={} local SG=game:GetService("StarterGui") local Pls=game:GetService("Players")
local function limpaTela(quem,on)
	local antes=next(escondeu)~=nil escondeu[quem]=on or nil local agora=next(escondeu)~=nil if antes==agora then return end
	pcall(function() for _,k in {"Chat","PlayerList"} do SG:SetCoreGuiEnabled(Enum.CoreGuiType[k],not agora) end end) G.Opcoes.Visible=not agora pl:SetAttribute("CenaAtiva",agora or nil)
	for _,p in Pls:GetPlayers() do local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid") if h then if agora then h:SetAttribute("NomeAntes",h.DisplayDistanceType.Name) h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None else local v=h:GetAttribute("NomeAntes") if v then h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType[v] h:SetAttribute("NomeAntes",nil) end end end end
end
function U.Barras(on,t) limpaTela("barras",on) ca.Visible=true tw(ca.BarraCima,t or 0.35,{Position=UDim2.fromScale(0,on and 0 or -0.12)}) tw(ca.BarraBaixo,t or 0.35,{Position=UDim2.fromScale(0,on and 1 or 1.12)}) end
-- cartão de captura. etapas: revela nome, tamanho, peso e valor um por vez. som(i) toca a cada revelação
function U.Cartao(o,cfg,som)
	local k=versao("c") ca.Visible=true local c=ca.Cartao c.Visible=true local cor,cor2=P.Cores[o.raridade],P.Cores2[o.raridade] c.Borda.Color=cor c.Faixa.Cor.Color=ColorSequence.new(cor2,cor) c.Faixa.BackgroundTransparency=cfg.Fundo and 0.15 or 0.55 c.Fundo.Color=ColorSequence.new(cfg.Fundo and cor2:Lerp(Color3.fromRGB(12,34,60),0.62) or Color3.fromRGB(26,62,96),Color3.fromRGB(8,24,46))
	c.Nome.Text=mai(o.nome) c.Etiquetas.Raridade.Text=mai(o.raridade) c.Etiquetas.Raridade.TextColor3=cor c.Etiquetas.Categoria.Text=mai(o.categoria) c.Etiquetas.Categoria.Visible=o.categoria~="Normal" and o.categoria~=o.raridade
	local sl=c.Etiquetas.Selo sl.Visible=o.novo or o.recorde or false sl.Text=o.novo and "NOVO NA FISHDEX" or "NOVO RECORDE!" sl.TextColor3=GOLD
	local v={{c.Tamanho,o.metros," m",2},{c.Peso,o.kg," kg",o.kg<10 and 2 or 1},{c.Valor,o.valor,"",0}} for _,q in v do q[1].V.Text="-" q[1].Visible=not cfg.Etapas q[1].Pulo.Scale=1 end c.Continuar.Visible=false
	c.Position=UDim2.new(0.5,0,1,240) tw(c,0.38,{Position=UDim2.new(0.5,0,1,-26)},BO) c.Escala.Scale=S c.Nome.Pulo.Scale=cfg.Etapas and 2.4 or 1.4 c.Nome.TextTransparency=0.6 tw(c.Nome.Pulo,0.3,{Scale=1},QO) tw(c.Nome,0.2,{TextTransparency=0}) if som then som(0) end
	task.spawn(function() if cfg.Etapas then task.wait(0.42) end
		for i,q in v do if vers.c~=k then return end q[1].Visible=true q[1].Pulo.Scale=cfg.Etapas and 1.7 or 1.15 tw(q[1].Pulo,0.22,{Scale=1},QO) if som then som(i) end
			task.spawn(function() local t0=os.clock() local d=cfg.Etapas and 0.32 or 0.22 while true do local a=math.min(1,(os.clock()-t0)/d) if vers.c~=k then return end q[1].V.Text=num(q[2]*(1-(1-a)^3),q[4])..q[3] if a>=1 then break end task.wait() end end)
			task.wait(cfg.Etapas and 0.36 or 0.06) end end)
	return k
end
function U.PodeContinuar() ca.Cartao.Continuar.Visible=true ca.Cartao.Continuar.Text=E.Toque and "toque para continuar" or (E.Controle and "R2 para continuar" or "clique para continuar") ca.Toque.Visible=true end
function U.CartaoFim(k) if k and vers.c~=k then return end local n=versao("c") ca.Toque.Visible=false tw(ca.Cartao,0.22,{Position=UDim2.new(0.5,0,1,260)},QO,BI) task.delay(0.24,function() if vers.c==n then ca.Cartao.Visible=false end end) end
U.Continuar=ca.Toque.Activated
-- ===== captura mítica =====
function U.Mitico(on) limpaTela("mitico",on) mp.Visible=on mp.Pular.Visible=false mp.Foto.Visible=false mp.NomeTela.Visible=false mp.Linhas.ImageTransparency=1 mp.Escuro.BackgroundTransparency=1 mp.Painel.Veu.BackgroundTransparency=1
	for _,b in mp.Painel:GetChildren() do if b:IsA("GuiObject") and b.Name~="Veu" then b.Visible=false end end
end
function U.Escuro(a,t) tw(mp.Escuro,t or 0.3,{BackgroundTransparency=1-a}) end
function U.Linhas(a,t,cor) if C.Clarao<=0 then a*=0.4 end mp.Linhas.ImageColor3=cor or Color3.new(1,1,1) mp.Linhas.ImageTransparency=1-a mp.Linhas.Rotation=math.random(0,1)*180 tw(mp.Linhas,t or 0.4,{ImageTransparency=1},LI) end
-- nome em tela cheia: letras caem uma a uma, depois se abrem e somem
function U.NomeTela(nome,ep,cor,cor2,dur)
	local n=mp.NomeTela n.Visible=true local v=workspace.CurrentCamera.ViewportSize local txt=mai(nome) local tot=utf8.len(txt) local h=math.min(v.Y*0.17,v.X*0.92/(tot*0.62)) for _,l in n.Letras:GetChildren() do if l:IsA("TextLabel") then l:Destroy() end end
	n.Faixa.ImageTransparency=1 tw(n.Faixa,0.18,{ImageTransparency=0.22}) n.Epiteto.Text=ep or "" n.Epiteto.TextSize=math.clamp(v.Y*0.032,13,28) n.Epiteto.TextTransparency=1 n.Epiteto.UIStroke.Transparency=1
	for _,r in {n.RiscoE,n.RiscoD} do r.BackgroundColor3=cor r.Size=UDim2.new(0,0,0,3) r.BackgroundTransparency=0 tw(r,0.5,{Size=UDim2.new(0.36,0,0,3)}) end
	local ls={} local i=0
	for _,c in utf8.codes(txt) do i+=1 local ch=utf8.char(c) local caixa=Instance.new("TextLabel") caixa.BackgroundTransparency=1 caixa.LayoutOrder=i caixa.Font=Enum.Font.FredokaOne caixa.Text=ch caixa.TextSize=h caixa.TextTransparency=1 caixa.ZIndex=5 local lw=ch==" " and h*0.3 or game:GetService("TextService"):GetTextSize(ch,h,Enum.Font.FredokaOne,Vector2.new(999,999)).X+h*0.035 caixa.Size=UDim2.new(0,lw,1,0) caixa.Parent=n.Letras
		local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.AnchorPoint=Vector2.new(0.5,0.5) l.Position=UDim2.fromScale(0.5,0.5) l.Size=UDim2.fromScale(1,1) l.Font=caixa.Font l.Text=ch l.TextSize=h l.TextColor3=Color3.new(1,1,1) l.TextTransparency=1 l.ZIndex=6 l.Parent=caixa local g=Instance.new("UIGradient") g.Rotation=90 g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,1,1)),ColorSequenceKeypoint.new(0.45,Color3.new(1,1,1)),ColorSequenceKeypoint.new(1,cor)}) g.Parent=l local s=Instance.new("UIStroke") s.Color=cor2:Lerp(Color3.fromRGB(4,10,30),0.45) s.Thickness=math.max(1.5,h*0.03) s.Transparency=1 s.Parent=l local u=Instance.new("UIScale") u.Scale=2.6 u.Parent=l ls[i]={l,s,u}
		task.delay((i-1)*0.028,function() if l.Parent then tw(l,0.1,{TextTransparency=0}) tw(s,0.12,{Transparency=0.15}) tw(u,0.24,{Scale=1},QO) end end) end
	task.delay(0.55,function() tw(n.Epiteto,0.35,{TextTransparency=0.05}) tw(n.Epiteto.UIStroke,0.35,{Transparency=0.4}) end)
	task.delay(dur,function() for k,q in ls do local d=(k-(#ls+1)/2)/#ls tw(q[1],0.3,{TextTransparency=1,Position=UDim2.new(0.5,d*h*3,0.5,0)}) tw(q[2],0.25,{Transparency=1}) end tw(n.Faixa,0.35,{ImageTransparency=1}) tw(n.Epiteto,0.25,{TextTransparency=1}) tw(n.Epiteto.UIStroke,0.25,{Transparency=1}) for _,r in {n.RiscoE,n.RiscoD} do tw(r,0.3,{BackgroundTransparency=1}) end task.wait(0.4) n.Visible=false end)
end
-- revela uma linha do painel. conta: número que sobe contando
function U.Linha(nome,txt,conta,cor)
	local p=mp.Painel local b=p[nome] b.Visible=true local l=b:IsA("TextLabel") and b or b:FindFirstChild("T") if cor and l and nome=="Nome" then l.TextColor3=cor end
	if nome=="Topo" then tw(p.Veu,0.6,{BackgroundTransparency=0.12}) p.Risco.Visible=true p.Risco.Size=UDim2.fromOffset(0,3) tw(p.Risco,0.7,{Size=UDim2.fromOffset(330,3)}) end
	b.Pulo.Scale=(nome=="Nome" or nome=="Global") and 1.9 or 1.4 tw(b.Pulo,0.26,{Scale=1},QO)
	if not conta then if l then l.Text=nome=="Nome" and mai(txt) or txt end return end
	task.spawn(function() local t0=os.clock() while l.Parent do local a=math.min(1,(os.clock()-t0)/0.6) l.Text=num(conta[1]*(1-(1-a)^3),conta[2])..conta[3] if a>=1 then break end task.wait() end end)
end
function U.Pular(on,a) mp.Pular.Visible=on if on then mp.Pular.Cheio.Size=UDim2.fromScale(math.clamp(a or 0,0,1),1) mp.Pular.T.Text=E.Controle and "Segure R2 para pular" or "Segure para pular" end end
function U.ContinuarMitico(on) mp.Pular.Visible=on mp.Pular.Cheio.Size=UDim2.fromScale(0,1) mp.Pular.T.Text=E.Toque and "Toque para continuar" or "Clique para continuar" mp.Foto.Visible=on end
U.Foto=mp.Foto.Activated
-- cartão compartilhável: esconde os botões, fotografa e abre a janela do Roblox para salvar
function U.SalvarCartao()
	local CS=game:GetService("CaptureService") mp.Foto.Visible=false mp.Pular.Visible=false task.wait(0.1)
	local ok=pcall(function() CS:CaptureScreenshot(function(id) mp.Foto.Visible=mp.Visible mp.Pular.Visible=mp.Visible pcall(function() CS:PromptSaveCapturesToGallery({id},function() end) end) end) end)
	if not ok then mp.Foto.Visible=true mp.Pular.Visible=true end
end
-- opções de conforto
do local op=G.Opcoes local leve={Clarao=0,Tremor=0.25,Particulas=0.35} op.Botao.Activated:Connect(function() op.Lista.Visible=not op.Lista.Visible end)
	for n,v in leve do local b=op.Lista[n] b.Activated:Connect(function() local on=C[n]==1 C[n]=on and v or 1 b.Text=b:GetAttribute("Rotulo")..(on and ": SIM" or ": NÃO") b.BackgroundColor3=on and Color3.fromRGB(24,140,132) or Color3.fromRGB(34,60,90) end) end end
ca.Cartao.Visible=false
return U
