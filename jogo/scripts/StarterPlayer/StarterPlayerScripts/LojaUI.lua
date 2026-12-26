-- LojaUI: uma tela só para varas, iscas e barcos. A compra é um pedido; preço e requisitos são conferidos no servidor.
local RS=game:GetService("ReplicatedStorage") local P=script.Parent local K=require(P:WaitForChild("UIKit")) local E=require(P:WaitForChild("InventarioEstado")) local S=require(P:WaitForChild("ProgressoEstado")) local T=require(P:WaitForChild("TutorialUIController")) local X=require(P:WaitForChild("FishingVFXController"))
local L=require(RS.Shared.LojaConfig) local B=require(RS.Shared.BoatConfig) local Q=require(RS.Shared.QuestConfig)
local M={} local g=K.PG:WaitForChild("LojaUI") local f=g.Janela local det=f.Detalhe local tipo,sel,fala="Varas",nil,"" local cards={} local pedindo=false local erro
local TIT={Varas={"LOJA DE VARAS",1,0},Iscas={"LOJA DE ISCAS",1,10},Barcos={"ESTALEIRO",2,4}}
local MOT={longe="Chegue mais perto do balcão.",moedas="Faltam moedas. Venda mais peixes!",trancado="Ainda não está liberado.",pescando="Guarde a linha primeiro.",espera="Calma, um de cada vez!",cheio="Você já tem muitas dessas.",carregando="Seu progresso ainda está carregando...",tem="Você já tem este."}
local function nomeIlha(i) return B.Ilha[i] and B.Ilha[i].Nome or i end
-- situação de cada item: {tem,uso,livre,motivo}
local function est(x)
	if tipo=="Varas" then return {tem=E.Equipment.Rods[x.Id],uso=E.Equipment.Rod==x.Id,livre=S.Ilhas.Descobertas[x.Ilha] and x.Preco>0,por=x.Preco<=0 and "Fale com o Dário" or nomeIlha(x.Ilha)}
	elseif tipo=="Iscas" then local n=E.Equipment.Baits[x.Id] return {tem=n~=nil and n~=0,n=n,uso=E.Equipment.Bait==x.Id,livre=S.Ilhas.Descobertas[x.Ilha] and x.Qtd>0,por=nomeIlha(x.Ilha)}
	else local feito=x.EmBreve~=true and S.Ilhas.Descobertas[x.Ilha] and Q.IlhaCompleta(x.Ilha,S.Dados()) return {tem=S.Boats.Meus[x.Id],uso=S.Boats.Atual==x.Id,livre=feito,por=x.EmBreve and "Em breve" or "Faça as missões"} end end
local function lista() return tipo=="Varas" and L.Varas or tipo=="Iscas" and L.Iscas or B.Lista end
local function linha(i,simb,t) local l=det["L"..i] l.Visible=t~=nil if t then K.Simbolo(l.Simbolo,simb) l.T.Text=t end end
local usar=det.Botao:Clone() usar.Name="Usar" usar.Position=UDim2.new(0,14,0,256) usar.Size=UDim2.new(1,-28,0,42) usar.T.TextSize=17 usar.T.Text="USAR ESTA ISCA" usar.Visible=false usar.Parent=det
local function detalhe() local x=sel if not x then return end local s=est(x) K.Ic(det.Icone,tipo=="Barcos" and 2 or 1,x.Icone) det.Icone.ImageTransparency=(s.tem or s.livre) and 0 or 0.35 det.Nome.Text=x.Nome det.Fala.Text=erro or fala det.Fala.TextColor3=erro and Color3.fromRGB(255,170,120) or K.SUAVE
	usar.Visible=tipo=="Iscas" and s.tem and not s.uso
	if tipo=="Varas" then linha(1,9,"Força "..x.Forca) linha(2,0,x.Habilidade) linha(3,12,nomeIlha(x.Ilha)) elseif tipo=="Iscas" then linha(1,15,x.Texto) linha(2,s.tem and 4 or 12,s.tem and (s.n==-1 and "Nunca acaba" or "Você tem "..s.n) or x.Onde) linha(3,4,s.uso and "Em uso" or nil) else linha(1,12,x.Mares) linha(2,4,x.Texto) linha(3,8,not (s.tem or s.livre) and (x.EmBreve and "Chega com "..nomeIlha(x.Ilha) or "Complete as missões de "..nomeIlha(x.Ilha)) or nil) end
	for i=1,3 do local l=det["L"..i] l.T.TextSize=#l.T.Text>34 and 13 or 15 end
	local b=det.Botao local txt,on="",true local compra=false
	if tipo~="Iscas" and s.tem then if s.uso then txt=tipo=="Barcos" and "CHAMAR BARCO" or "EM USO" on=tipo=="Barcos" else txt="USAR" end
	elseif not s.livre then txt=x.Preco<=0 and "SUA" or s.por:upper() if tipo=="Iscas" and x.Qtd<0 then txt=s.uso and "EM USO" or "SUA" end on=false else compra=true txt=E.Coins>=x.Preco and (tipo=="Iscas" and "COMPRAR "..x.Qtd or "COMPRAR") or "FALTAM "..K.num(x.Preco-E.Coins) on=E.Coins>=x.Preco end
	b.T.Text=K.mai(txt) b.BackgroundTransparency=on and 0 or 0.6 b.T.TextTransparency=on and 0 or 0.25 det.Preco.Visible=x.Preco>0 and (tipo=="Iscas" or not s.tem) det.Preco.T.Text=K.num(x.Preco) det.Preco.T.TextColor3=E.Coins>=x.Preco and K.GOLD or Color3.fromRGB(255,140,110) b:SetAttribute("On",on) b:SetAttribute("Compra",compra) end
local function pinta() local w=f.Lista.AbsoluteSize.X/K.S local cols=math.max(1,math.floor((w-6)/182)) local sob=math.max(4,math.floor((w-10-cols*182)/2)) f.Topo.Saldo.T.Text=K.num(E.Coins)
	for i,x in lista() do local c=cards[i] if not c then c=g.Modelos.Cartao:Clone() c.Visible=true c.Parent=f.Lista cards[i]=c K.Toque(c,function() sel=lista()[i] erro=nil pinta() end) end local s=est(x) c.Visible=true c.Position=UDim2.fromOffset(sob+((i-1)%cols)*182,4+((i-1)//cols)*216)
		K.Ic(c.Peixe,tipo=="Barcos" and 2 or 1,x.Icone) local ab=s.tem or s.livre c.Peixe.ImageTransparency=ab and 0 or 0.45 c.Nome.Text=x.Nome c.Nome.TextSize=#x.Nome>17 and 14 or 16 c.Categoria.Text=tipo=="Varas" and "FORÇA "..x.Forca or tipo=="Iscas" and (x.Qtd>0 and "VEM "..x.Qtd or "INFINITA") or K.mai(x.Mares) c.Categoria.TextSize=#c.Categoria.Text>22 and 9 or 12 c.Categoria.TextColor3=K.TEAL c.Medidas.Text=s.tem and (s.n and s.n>0 and "Você tem "..s.n or "Sua coleção") or s.livre and "Liberado" or s.por
		c.Cadeado.Visible=not ab c.EmUso.Visible=s.uso==true c.Valor.Visible=x.Preco>0 and (tipo=="Iscas" or not s.tem) c.Valor.T.Text=K.num(x.Preco) c.Marcado.Visible=sel==x c.Marcado.Bola.Visible=false c.Borda.Color=s.uso and K.TEAL or ab and K.GOLD or K.LINHA c.Halo.BackgroundColor3=ab and K.GOLD or K.LINHA end
	for i=#lista()+1,#cards do cards[i].Visible=false end f.Lista.CanvasSize=UDim2.fromOffset(0,math.ceil(#lista()/cols)*216+8) detalhe() end
local j=K.Janela("LojaUI",function() local t=TIT[tipo] f.Topo.Titulo.Text=t[1] K.Ic(f.Topo.Icone,t[2],t[3]) pinta() end) M.Janela=j
local pinta0=pinta
function M.Abrir(t,frase,foco) tipo=t fala=frase or "" erro=nil sel=nil for _,x in lista() do local s=est(x) if x.Id==foco or (not foco and s.livre and not s.tem and not sel) then sel=x end end sel=sel or lista()[1] f.Lista.CanvasPosition=Vector2.zero j.Abrir() task.defer(pinta0) end
local function pede(nome,id) if pedindo then return end pedindo=true local r=S.Chamar(nome,id) pedindo=false erro=not r.ok and (MOT[r.motivo] or "Deu ruim aqui. Tente de novo.") or nil if erro then X.Som("Beliscada",{vol=0.6,tom=0.7}) end return r end
function M.ChamarBarco() local r=pede("RequestCallBoat") if r and r.ok then K.FechaTudo() elseif r then local m=r.motivo=="longe" and "Chegue mais perto do píer ou do estaleiro." or erro erro=nil require(P.FishingUIController).Aviso(m or "Tente de novo.",nil,Color3.fromRGB(255,190,110),2.4) end return r end
K.Toque(det.Botao,function(b) if not sel or not b:GetAttribute("On") then return end local x=sel local tc=b:GetAttribute("Compra")
	if tc then local r=pede(tipo=="Varas" and "RequestBuyRod" or tipo=="Iscas" and "RequestBuyBait" or "RequestBuyBoat",x.Id) if r and r.ok then X.Som("Moedas",{vol=0.8}) if tipo~="Iscas" and not r.rota then T.Festa({titulo="VOCÊ COMPROU!",folha=tipo=="Barcos" and 2 or 1,icone=x.Icone,nome=x.Nome,extra=tipo=="Varas" and "Já está na sua mão. Boa pesca!" or x.Texto,botao="OBA!"}) end end
	elseif tipo=="Varas" then pede("RequestEquipRod",x.Id) elseif est(x).uso then M.ChamarBarco() else pede("RequestEquipBoat",x.Id) end pinta() end)
K.Toque(usar,function() if sel then pede("RequestEquipBait",sel.Id) pinta() end end)
local function muda() if g.Enabled then pinta() end end S.Mudou:Connect(muda) E.Mudou:Connect(muda) f.Lista:GetPropertyChangedSignal("AbsoluteSize"):Connect(muda)
return M
