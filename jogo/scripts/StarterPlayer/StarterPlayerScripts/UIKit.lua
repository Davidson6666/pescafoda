-- UIKit: peças comuns das telas (escala para celular, ícones, cartão de peixe, lista leve, menus, janelas).
local TS=game:GetService("TweenService") local RS=game:GetService("ReplicatedStorage") local UIS=game:GetService("UserInputService") local pl=game:GetService("Players").LocalPlayer
local FD=require(RS:WaitForChild("Shared"):WaitForChild("FishDatabase")) local PC=require(RS.Shared.RarityPresentationConfig) local IC=require(RS.Shared.InventoryConfig)
local X=require(script.Parent:WaitForChild("FishingVFXController"))
local K={PG=pl:WaitForChild("PlayerGui"),S=1}
K.GOLD,K.TEAL,K.SUAVE,K.LINHA=Color3.fromRGB(255,202,92),Color3.fromRGB(52,222,206),Color3.fromRGB(172,208,234),Color3.fromRGB(70,150,210) K.CHIP=Color3.fromRGB(24,70,128)
function K.tw(o,t,p,s,d) local x=TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quart,d or Enum.EasingDirection.Out),p) x:Play() return x end
function K.num(x,c) local s=string.format("%."..(c or 0).."f",x) local i,d=s:match("^(%d+)%.?(%d*)$") i=i:reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","") return d~="" and i..","..d or i end
function K.kg(x) return K.num(x,x<100 and 2 or 1).." kg" end function K.m(x) return K.num(x,2).." m" end
local AC={["ã"]="Ã",["á"]="Á",["à"]="À",["â"]="Â",["é"]="É",["ê"]="Ê",["í"]="Í",["ó"]="Ó",["ô"]="Ô",["õ"]="Õ",["ú"]="Ú",["ç"]="Ç"}
function K.mai(s) s=s:upper() for a,b in AC do s=s:gsub(a,b) end return s end
K.Vara={Rod_Bamboo=0,Rod_Fiberglass=1,Rod_Misty=2,Rod_Glacial=3,Rod_Volcanic=4,Rod_Abyssal=5} K.Isca={Bait_Worm=9,Bait_Shrimp=10,Bait_TropicalFruit=11,Bait_GlowLarva=12,Bait_Frozen=13,Bait_Ember=14,Bait_Abyssal=15}
function K.Icone(im,i) im.ImageRectOffset=Vector2.new(i%4*256,i//4*256) end
-- ícone de qualquer folha: 1 = varas, bolsa, moeda e iscas; 2 = missões, mapa, engrenagem e barcos
K.Folhas=require(RS.Shared:WaitForChild("NPCConfig")).Folha -- varas (folha 1, 0 a 5) e barcos (folha 2, 3 em diante) moram na folha 4
local NAVAL={[3]=8,[4]=9,[8]=10,[5]=11,[6]=12,[7]=13}
function K.Ic(im,folha,i) if folha==1 and i<6 then folha=4 elseif folha==2 and NAVAL[i] then folha=4 i=NAVAL[i] end im.Image=K.Folhas[folha] if folha==3 then im.ImageRectSize=Vector2.new(128,128) im.ImageRectOffset=Vector2.new(i%4*128,i//4*128) return end im.ImageRectSize=Vector2.new(256,256) K.Icone(im,i) end
function K.Simbolo(im,i) im.ImageRectOffset=Vector2.new(i%4*128,i//4*128) end
function K.FotoPeixe(im,id,cat) local a,b,c=FD.Icone(FD.Especies[id].Modelo,cat) im.Image=a im.ImageRectOffset=b im.ImageRectSize=c end
function K.Cor(r) return PC.Cores[r] or K.SUAVE end
-- clique com resposta visual
function K.Toque(b,fn) local p=b:FindFirstChild("Pulo") b.Activated:Connect(function() if p then p.Scale=0.9 K.tw(p,0.22,{Scale=1},Enum.EasingStyle.Back) end X.Som("Beliscada",{vol=0.35,tom=1.6,dur=2}) fn(b) end) end
-- escala: no celular a janela ocupa quase a tela toda e o texto continua grande
local janelas,alvos={},{}
local function medir()
	local v=workspace.CurrentCamera.ViewportSize K.S=math.clamp(math.min(v.X/1280,v.Y/720),0.7,1.35)
	for _,j in janelas do local a=j.gui.AbsoluteSize if a.X<10 then a=v end local sim=game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TelaTeste") if sim then a=sim*(K.S/0.7) end j.f.Escala.Scale=K.S j.f.Size=UDim2.fromOffset(math.min(1240,a.X/K.S-16),math.min(690,a.Y/K.S-14)) end
	-- celular pequeno: as fileiras de abas e filtros encolhem um pouco para não entrar embaixo do painel do lado
	for _,j in janelas do local lado=j.f:FindFirstChild("Detalhe") or j.f:FindFirstChild("Balcao") if lado then local livre=j.f.Size.X.Offset-lado.Size.X.Offset-44 for _,b in {j.f:FindFirstChild("Abas"),j.f:FindFirstChild("Filtros"),j.f:FindFirstChild("PagPeixes") and j.f.PagPeixes.Filtros} do if b then
		local n,q=0,0 for _,c in b:GetChildren() do if c:IsA("GuiObject") then n+=c.Size.X.Offset q+=1 end end local l=b:FindFirstChildOfClass("UIListLayout") n+=math.max(0,q-1)*(l and l.Padding.Offset or 6) local e=b:FindFirstChild("Ajuste") or Instance.new("UIScale") e.Name="Ajuste" e.Scale=math.min(1,livre/math.max(1,n)) e.Parent=b end end end end
	for _,e in alvos do e.Scale=K.S end
end
K.Medir=medir
function K.Escala(e) alvos[#alvos+1]=e e.Scale=K.S end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() task.defer(medir) end)
-- janelas: só uma aberta por vez; aberta, a vara não lança
local aberta K.Mudou=Instance.new("BindableEvent")
function K.Janela(nome,abrir) local g=K.PG:WaitForChild(nome) local j={gui=g,f=g.Janela,abrir=abrir,nome=nome} janelas[#janelas+1]=j
	function j.Fechar() if aberta~=j then return end aberta=nil pl:SetAttribute("JanelaAberta",nil) K.FechaMenu() X.Som("Lance",{vol=0.3,tom=1.3,dur=2}) K.tw(g.Sombra,0.14,{BackgroundTransparency=1}) K.tw(j.f.Escala,0.14,{Scale=K.S*0.9},Enum.EasingStyle.Quart,Enum.EasingDirection.In) task.delay(0.14,function() if aberta~=j then g.Enabled=false end end) K.Mudou:Fire() end
	function j.Abrir(...) if pl:GetAttribute("CenaAtiva") then return end if aberta and aberta~=j then aberta.gui.Enabled=false end aberta=j pl:SetAttribute("JanelaAberta",nome) g.Enabled=true medir() g.Sombra.BackgroundTransparency=1 K.tw(g.Sombra,0.2,{BackgroundTransparency=0.4}) j.f.Escala.Scale=K.S*0.86 K.tw(j.f.Escala,0.26,{Scale=K.S},Enum.EasingStyle.Back) X.Som("Lance",{vol=0.4,tom=0.9,dur=2}) if abrir then abrir(...) end K.Mudou:Fire() end
	function j.Alterna() if aberta==j then j.Fechar() else j.Abrir() end end
	K.Toque(j.f.Topo.Fechar,j.Fechar) g.Sombra.Activated:Connect(j.Fechar) return j end
function K.Aberta() return aberta end function K.FechaTudo() if aberta then aberta.Fechar() end end
UIS.InputBegan:Connect(function(i) if aberta and i.KeyCode==Enum.KeyCode.ButtonB then aberta.Fechar() end end)
pl:GetAttributeChangedSignal("CenaAtiva"):Connect(function() if pl:GetAttribute("CenaAtiva") then K.FechaTudo() end end)
-- menu de opções que abre embaixo de um botão
local menu function K.FechaMenu() if menu then menu:Destroy() menu=nil end end
function K.Menu(j,bt,ops,atual,fn)
	if menu and menu:GetAttribute("De")==bt.Name then K.FechaMenu() return end K.FechaMenu() local f=j.f local e=f.Escala.Scale local p=(bt.AbsolutePosition-f.AbsolutePosition)/e local w=math.max(190,bt.AbsoluteSize.X/e)
	local m=Instance.new("TextButton") m.Text="" m.AutoButtonColor=false m:SetAttribute("De",bt.Name) m.BackgroundTransparency=1 m.Size=UDim2.fromScale(1,1) m.ZIndex=50 m.Parent=f m.Activated:Connect(K.FechaMenu)
	local alt=math.min(#ops*46+12,f.AbsoluteSize.Y/e-p.Y-66) local s=Instance.new("ScrollingFrame") s.Position=UDim2.fromOffset(p.X,p.Y+48) s.Size=UDim2.fromOffset(w,alt) s.CanvasSize=UDim2.fromOffset(0,#ops*46+12) s.ScrollBarThickness=5 s.BorderSizePixel=0 s.BackgroundColor3=Color3.fromRGB(8,26,58) s.ZIndex=51 s.Parent=m local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,14) u.Parent=s local b=Instance.new("UIStroke") b.Color=K.GOLD b.Thickness=2 b.Parent=s
	for i,o in ops do local t=Instance.new("TextButton") t.AutoButtonColor=false t.BorderSizePixel=0 t.Position=UDim2.fromOffset(6,6+(i-1)*46) t.Size=UDim2.new(1,-12,0,42) t.BackgroundColor3=o[1]==atual and K.GOLD or K.CHIP t.BackgroundTransparency=o[1]==atual and 0 or 0.4 t.TextColor3=o[1]==atual and Color3.fromRGB(50,30,4) or Color3.new(1,1,1) t.Font=Enum.Font.GothamBold t.TextSize=16 t.Text=o[2] t.ZIndex=52 local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,10) c.Parent=t t.Parent=s t.Activated:Connect(function() K.FechaMenu() fn(o[1]) end) end
	menu=m
end
function K.Marca(b,on) b.BackgroundColor3=on and K.GOLD or K.CHIP b.BackgroundTransparency=on and 0 or 0.25 b.T.TextColor3=on and Color3.fromRGB(50,30,4) or Color3.new(1,1,1) end
-- filtros e ordem
K.OrdemR=FD.OrdemRaridade K.OrdemC={"Normal","Grande","Gigante","Troféu","Lendário","Mítico"}
local PESOS={leve={0,1},medio={1,20},pesado={20,200},gigante={200,1e9}}
K.Ops={Raridade={{false,"Todas"}},Categoria={{false,"Todas"}},Regiao={{false,"Todas"}},Peso={{false,"Todos"},{"leve","Até 1 kg"},{"medio","1 a 20 kg"},{"pesado","20 a 200 kg"},{"gigante","Mais de 200 kg"}},Ordenar={{"recente","Mais recentes"},{"valor","Maior valor"},{"peso","Maior peso"},{"tamanho","Maior tamanho"}}}
for _,r in K.OrdemR do table.insert(K.Ops.Raridade,{r,r}) end for _,r in K.OrdemC do table.insert(K.Ops.Categoria,{r,r}) end for _,r in IC.OrdemMares do table.insert(K.Ops.Regiao,{r,IC.Mares[r]}) end
local ROT={Raridade="Raridade",Categoria="Categoria",Regiao="Região",Peso="Peso",Ordenar="Ordem"} local CUR={recente="Recentes",valor="Valor",peso="Peso",tamanho="Tamanho",leve="até 1 kg",medio="1-20 kg",pesado="20-200 kg",gigante="+200 kg"}
function K.Filtros(j,barra,muda) local F={Ordenar="recente"}
	local function rot(n) local b=barra:FindFirstChild(n) if not b then return end local v=F[n] b.T.Text=v and (n=="Ordenar" and "Ordem: "..CUR[v] or CUR[v] or IC.Mares[v] or v) or ROT[n] if n~="Ordenar" then K.Marca(b,v and true) end end
	for n,ops in K.Ops do local b=barra:FindFirstChild(n) if b then rot(n) K.Toque(b,function() K.Menu(j,b,ops,F[n] or false,function(v) F[n]=v or nil if n=="Ordenar" then F[n]=v end rot(n) muda() end) end) end end return F end
local CMP={recente=function(a,b) if a.CaughtAt~=b.CaughtAt then return a.CaughtAt>b.CaughtAt end return a.UniqueId<b.UniqueId end,valor=function(a,b) if a.SellValue~=b.SellValue then return a.SellValue>b.SellValue end return a.UniqueId<b.UniqueId end,peso=function(a,b) if a.WeightKg~=b.WeightKg then return a.WeightKg>b.WeightKg end return a.UniqueId<b.UniqueId end,tamanho=function(a,b) if a.SizeMeters~=b.SizeMeters then return a.SizeMeters>b.SizeMeters end return a.UniqueId<b.UniqueId end}
function K.Filtra(peixes,F) local l={} for _,x in peixes do local p=F.Peso and PESOS[F.Peso] if (not F.Raridade or x.Rarity==F.Raridade) and (not F.Categoria or x.Category==F.Categoria) and (not F.Regiao or x.CaughtRegion==F.Regiao) and (not p or (x.WeightKg>=p[1] and x.WeightKg<p[2])) then l[#l+1]=x end end table.sort(l,CMP[F.Ordenar]) return l end
-- preenche o cartão de peixe
function K.Cartao(c,x)
	local cor=K.Cor(x.Rarity) c.Borda.Color=cor c.Halo.BackgroundColor3=cor K.FotoPeixe(c.Peixe,x.SpeciesId,x.Category) c.Nome.Text=x.SpeciesName c.Categoria.Text=K.mai(x.Category==x.Rarity and x.Category or x.Rarity.." · "..x.Category) c.Categoria.TextColor3=cor c.Medidas.Text=K.kg(x.WeightKg).."  ·  "..K.m(x.SizeMeters) c.Valor.T.Text=K.num(x.SellValue)
	K.Simbolo(c.Estrela.Simbolo,x.IsFavorite and 0 or 1) c.Estrela.Simbolo.ImageColor3=x.IsFavorite and K.GOLD or Color3.fromRGB(190,214,236) c.Selos.Escudo.Visible=x.IsProtected c.Selos.Aquario.Visible=x.DisplaySlot~=nil
end
-- lista leve: só existem os cartões que cabem na tela, mesmo com 300 peixes
function K.Lista(sf,modelo,preenche,toca,estrela)
	local L={d={}} local pool={} local cw,ch,gap=172,206,10
	function L.Pinta()
		if sf.AbsoluteSize.X<2 then return end local e=K.S local w,h=sf.AbsoluteSize.X/e,sf.AbsoluteSize.Y/e
		local cols=math.max(1,math.floor((w-10+gap)/(cw+gap))) local sob=math.floor((w-10-(cols*(cw+gap)-gap))/2) local lin=math.ceil(#L.d/cols) sf.CanvasSize=UDim2.fromOffset(0,lin*(ch+gap)+6)
		local l0=math.max(0,math.floor(sf.CanvasPosition.Y/e/(ch+gap))) local n=(math.ceil(h/(ch+gap))+1)*cols
		for k=1,math.max(n,#pool) do local i=l0*cols+k local x=k<=n and L.d[i] or nil local q=pool[k]
			if x then
				if not q then q={c=modelo:Clone()} q.c.Parent=sf pool[k]=q q.c.Activated:Connect(function() if q.x then toca(q.x,q.c) end end) K.Toque(q.c.Estrela,function() if q.x then estrela(q.x) end end) end
				q.x=x q.c.Position=UDim2.fromOffset(sob+((i-1)%cols)*(cw+gap),3+((i-1)//cols)*(ch+gap)) preenche(q.c,x) q.c.Visible=true
			elseif q then q.c.Visible=false q.x=nil end end
	end
	function L.Dados(d,topo) L.d=d if topo then sf.CanvasPosition=Vector2.zero end L.Pinta() end
	sf:GetPropertyChangedSignal("CanvasPosition"):Connect(L.Pinta) sf:GetPropertyChangedSignal("AbsoluteSize"):Connect(L.Pinta) return L
end
return K
