-- ObjectiveNavigationController: um objetivo por vez. Texto, marcador no mundo, seta na borda, distância, brilho no alvo e, só quando o jogador pede, uma linha curta até lá.
-- Alvo: {chave,titulo,texto,folha,icone,pos,npc,agua,n,alvo}. Quem quiser pode mandar um destino temporário com N.IrPara(npcId).
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local PF=game:GetService("PathfindingService") local pl=game:GetService("Players").LocalPlayer local P=script.Parent
local K=require(P:WaitForChild("UIKit")) local E=require(P:WaitForChild("InventarioEstado")) local S=require(P:WaitForChild("ProgressoEstado")) local X=require(P:WaitForChild("FishingVFXController")) local LJ=require(P:WaitForChild("LojaUI")) local IN=require(P:WaitForChild("FishingInputController"))
local TC=require(RS.Shared.TutorialConfig) local Q=require(RS.Shared.QuestConfig) local NC=require(RS.Shared.NPCConfig) local B=require(RS.Shared.BoatConfig) local C=require(RS.Shared.FishingConfig)
local FD=require(RS.Shared.FishDatabase) local WC=require(RS.Shared.Config.WorldConfig) local LG=game:GetService("Lighting") local N={} local V=Vector3.new local g=K.PG:WaitForChild("TutorialUI") local ob,mk=g.ObjectiveTracker,g.WorldMarkerTemplate K.Escala(ob.Escala) K.Escala(mk.Escala)
local CIANO=Color3.fromRGB(52,222,206) local desvio local atual local ultimaChave
local function hrp() return pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") end
local function flat(a,b) return ((a.X-b.X)^2+(a.Z-b.Z)^2)^0.5 end
local function npc(id) for _,i in workspace.World.Islands:GetChildren() do local n=i:FindFirstChild("NPCs") n=n and n:FindFirstChild(id) if n then return n end end end
local function sentado() local h=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid") return h and h.SeatPart~=nil end
local function comNPC(o,id) local c=NC.NPC[id] o.npc=id o.pos=c.Pos+(id=="NiloFishMerchant" and V(0,13,9) or V(0,10.8,0)) return o end
local function icone(o,x) o.folha,o.icone=x.Folha,x.Icone return o end
-- ===== qual é o objetivo agora =====
local function il0(i) return i=="PortoMareBaixa" end -- a margem do tutorial fica no Porto
-- minutos de verdade até anoitecer; nil se já é noite
local function faltaNoite() local h=LG.ClockTime if h>=18.3 or h<5.9 then return nil end return math.max(1,math.ceil((18.3-h)/24*WC.DuracaoDoDia/60)) end
local function esperaNoite() local m=faltaNoite() return m and "Anoitece em "..m.." min. " or nil end
-- missões da Ilha Coralina: o que fazer agora e onde
local function recife(q,o,p) local il=B.Ilha[q.Ilha] local lugar=not pl:GetAttribute("AguaPerto") and flat(p,il.Pesca)>16 and il.Pesca+V(0,6,0) or nil
	if q.Tipo=="vendermar" then local b=0 for _,x in E.Fish do if x.CaughtRegion==q.Mar then b+=1 end end if b>0 and o.n+b>=q.Alvo then o.chave=q.Id.."_vender" o.n=nil o.texto="Agora venda os peixes do recife ao "..NC.NPC[q.NPC].DisplayName.."." return comNPC(o,q.NPC) end o.n=math.min(q.Alvo,o.n+b) o.texto="Pesque peixes do Recife Solar." o.pos=lugar
	elseif q.Tipo=="registrar" then local l={} local soNoite=true for _,id in q.Lista do if not E.Fishdex[id] then local e=FD.Especies[id] l[#l+1]=e.Nome:gsub("^Peixe%-",""):gsub(" luminoso$",""):lower() if e.Hora~="noite" then soNoite=false end end end o.texto=soNoite and (esperaNoite() or "").."Falta: "..table.concat(l,", ").."." or "Falta: "..table.concat(l,", ").."." o.pos=lugar
	elseif q.Tipo=="especie" then local n=FD.Especies[q.Lista[1]].Hora=="noite" and esperaNoite() o.n=nil o.texto=n and n..q.Dica or q.Texto if q.Fundo then if flat(p,q.Fundo)<45 then o.texto="Lance aqui! Ele vive nesta água funda." else o.texto=q.Dica o.pos=q.Fundo+V(0,8,0) o.agua=true end else o.pos=lugar end end return o end
local function base()
	local r=hrp() if not r or not S.pronto then return nil end local p=r.Position
	local t=TC.Etapas[S.Tutorial] if t then local o={chave=S.Tutorial,titulo=t.n.."/3 — "..t.Titulo,texto=t.Texto,folha=t.Folha,icone=t.Icone} if t.NPC then return comNPC(o,t.NPC) end
		o.pos=TC.Margem+V(0,5,0) o.margem=true if flat(p,TC.Margem)<TC.PertoDaAgua or pl:GetAttribute("AguaPerto") then o.texto=IN.Toque and t.Perto or t.PertoPC o.pos=nil o.agora=true end return o end
	if desvio then local c=NC.NPC[desvio] if flat(p,c.Pos)<14 then desvio=nil else return comNPC({chave="ir"..desvio,titulo="Fale com "..c.DisplayName,texto=c.Subtitle,folha=c.Folha,icone=c.Icone},desvio) end end
	local q=S.Principal()
	if q then local n=S.Progresso(q) local o=icone({chave=q.Id,titulo=q.Nome,n=n,alvo=q.Alvo},q) if n>=q.Alvo then o.chave=q.Id.."_ok" o.n=nil o.texto="Pronto! Receba o prêmio com "..NC.NPC[q.NPC].DisplayName.."." return comNPC(o,q.NPC) end
		if not Q.Falou(q,S.Dados()) then local c=NC.NPC[q.NPC] o.chave=q.Id.."_ini" o.n=nil o.texto="Fale com "..c.DisplayName..". Tem um pedido para você." return comNPC(o,q.NPC) end if q.Ilha=="IlhaCoralina" then return recife(q,o,p) end
		o.texto=q.Texto if q.Tipo=="pecas" then local bd for i,x in Q.Pecas do if not S.Quests.Pecas[tostring(i)] then local d=flat(p,x) if not bd or d<bd then bd=d o.pos=x+V(0,8,0) end end end o.agua=true elseif q.Tipo=="pescar" and not pl:GetAttribute("AguaPerto") then o.pos=TC.Margem+V(0,5,0) elseif q.Tipo=="especies" then o.texto=q.Dica if il0(S.Ilhas.Atual) and not pl:GetAttribute("AguaPerto") then o.pos=TC.Margem+V(0,5,0) end end return o end
	local il=B.Ilha[S.Ilhas.Atual] local b=il and il.Barco and B.Barco[il.Barco] if not b or b.EmBreve or not Q.IlhaCompleta(il.Id,S.Dados()) then return nil end local px=B.Ilha[il.Proximo]
	if S.Ilhas.Descobertas[px.Id] then return nil end
	if not S.Boats.Meus[b.Id] then local o={chave="barco"..b.Id,titulo="Rumo à "..px.Nome,folha=2,icone=b.Icone} if E.Coins>=b.Preco then o.chave..="_ok" o.texto="Compre a "..b.Nome.." com a Luma." return comNPC(o,"LumaMechanic") end o.texto="Junte moedas para a "..b.Nome.."." o.n=math.min(E.Coins,b.Preco) o.alvo=b.Preco return o end
	if not B.Aguenta(S.Boats.Atual,il.Rota) then return comNPC({chave="trocar"..b.Id,titulo="Rumo à "..px.Nome,texto="Fale com a Luma e escolha a "..b.Nome..".",folha=2,icone=b.Icone},"LumaMechanic") end
	return {chave="viagem"..px.Id,titulo="Navegue até a "..px.Nome,texto="Siga o marcador para o leste.",folha=2,icone=1,pos=px.Docas[1]+V(0,8,0),agua=true}
end
local function calcula() local o=base() N.PodeBarco=false if o and o.agua and not sentado() and o.pos then local p=hrp().Position local mb=workspace.World.Boats:GetChildren() for _,b in mb do if b:GetAttribute("Dono")==pl.UserId and b.PrimaryPart and (b.PrimaryPart.Position-p).Magnitude<45 then local s=b:FindFirstChild("DriverSeat") if s then o.texto="Volte ao comando do seu barco." o.pos=s.Position+V(0,7,0) return o end end end if flat(p,o.pos)>45 then local bd,bp for _,i in B.Ilhas do if i.Docas and S.Ilhas.Descobertas[i.Id] then for _,d in i.Docas do local q=flat(p,d) if not bd or q<bd then bd,bp=q,d end end end end if bd then o.folha,o.icone=2,3 if S.Boats.Atual~="" and B.Barco[S.Boats.Atual] then o.icone=B.Barco[S.Boats.Atual].Icone end if bd<B.DistanciaDoca-15 then o.pos=nil o.barco=true o.texto="Chame seu barco para ir pelo mar." else o.pos=bp+V(0,6,0) o.texto="Vá até o píer e chame seu barco." end end end end return o end
-- ===== brilho no alvo e na beira do mar =====
local hi=Instance.new("Highlight") hi.Name="AlvoObjetivo" hi.FillColor=CIANO hi.OutlineColor=CIANO hi.FillTransparency=0.92 hi.OutlineTransparency=0.05 hi.DepthMode=Enum.HighlightDepthMode.Occluded hi.Enabled=false hi.Parent=g
local function anel(nome,w) local p=X.Base(V(0,-80,0)) p.Name=nome local a,b=Instance.new("Attachment",p),Instance.new("Attachment",p) local q=Instance.new("Beam") q.Texture=C.Img.Anel q.TextureMode=Enum.TextureMode.Stretch q.TextureSpeed=0 q.FaceCamera=false q.LightEmission=0.7 q.LightInfluence=0 q.Segments=1 q.Color=ColorSequence.new(CIANO) q.Attachment0=a q.Attachment1=b q.Enabled=false q.Parent=p return {p=p,a=a,b=b,q=q} end
local a1,a2=anel("AnelMargem"),anel("AnelAgua") a1.q.Texture=C.Img.Brilho local function poe(n,pos,r,rot,tr) n.q.Enabled=true n.p.CFrame=CFrame.new(pos) local d=V(math.cos(rot),0,math.sin(rot)) local c=CFrame.fromMatrix(Vector3.zero,d,d:Cross(Vector3.yAxis)) n.a.CFrame=c+(-d*r) n.b.CFrame=c+(d*r) n.q.Width0=r*2 n.q.Width1=r*2 n.q.Transparency=NumberSequence.new(tr) end
-- ===== linha do caminho: aparece ao tocar no cartão, dura pouco e some perto do alvo =====
local LMAX,LPASSO=56,4 local lp=X.Base(V(0,-90,0)) lp.Name="LinhaDoCaminho" local la,lb={},{} for i=1,LMAX/LPASSO+1 do la[i]=Instance.new("Attachment") la[i].Parent=lp end
for i=1,#la-1 do local b=Instance.new("Beam") b.Attachment0=la[i] b.Attachment1=la[i+1] b.Segments=1 b.FaceCamera=true b.Width0=0.34 b.Width1=0.34 b.LightEmission=0.35 b.LightInfluence=0 b.Color=ColorSequence.new(Color3.fromRGB(214,255,248)) b.Enabled=false b.Parent=lp lb[i]=b end
local cam={} local ate=0 local pedindoCam=false local forca=0 local rp=RaycastParams.new() rp.IgnoreWater=false
-- só caminho de verdade: se não der para ir a pé, não desenha nada (nunca corta casa, árvore ou água)
local function caminho(de,para) if pedindoCam then return end pedindoCam=true task.spawn(function() local pa=PF:CreatePath({AgentRadius=2.6,AgentHeight=5,AgentCanJump=false,WaypointSpacing=4,Costs={Water=math.huge}}) local ok=pcall(function() pa:ComputeAsync(de,para) end) local l={} if ok and pa.Status==Enum.PathStatus.Success then for _,w in pa:GetWaypoints() do l[#l+1]=w.Position end end
	-- estica: corta os zigue-zagues sempre que dá para andar reto
	if #l>2 then rp.FilterDescendantsInstances={pl.Character,workspace:FindFirstChild("FishingVFX")} local function reto(a,b) local d=b-a if d.Magnitude>70 then return false end if workspace:Blockcast(CFrame.lookAt(a+V(0,2.6,0),b+V(0,2.6,0)),V(3.4,2.6,0.4),d,rp) then return false end for k=1,math.floor(d.Magnitude/5) do local q=a+d.Unit*k*5 local h=workspace:Raycast(q+V(0,6,0),V(0,-14,0),rp) if not h or h.Material==Enum.Material.Water or math.abs(h.Position.Y-q.Y)>2.4 then return false end end return true end
		local n={l[1]} local i=1 while i<#l do local j=#l while j>i+1 and not reto(l[i],l[j]) do j-=1 end n[#n+1]=l[j] i=j end
		local m={n[1]} for i=2,#n do local d=n[i]-n[i-1] local c=math.max(1,math.floor(d.Magnitude/6)) for k=1,c do local q=n[i-1]+d*(k/c) local h=workspace:Raycast(q+V(0,6,0),V(0,-14,0),rp) m[#m+1]=h and h.Position or q end end l=m end
	for _=1,2 do if #l>2 then local n={l[1]} for i=1,#l-1 do n[#n+1]=l[i]:Lerp(l[i+1],0.25) n[#n+1]=l[i]:Lerp(l[i+1],0.75) end n[#n+1]=l[#l] l=n end end cam=l pedindoCam=false end) end
local function linha(dt,r) local quer=(os.clock()<ate and #cam>1) and 1 or 0 forca+=(quer-forca)*math.min(1,dt*7) if forca<0.02 then if lb[1].Enabled then for _,b in lb do b.Enabled=false end end return end if #cam<2 or not r then return end
	local pe=r.Position-V(0,2.6,0) local k,bd=1,1e9 for i,p in cam do local d=(p-pe).Magnitude if d<bd then k,bd=i,d end end
	local i=k local pos=cam[k] local n=0 la[1].WorldPosition=pos+V(0,0.55,0) local resto=LPASSO
	for q=2,#la do local falta=LPASSO while i<#cam and falta>0 do local d=(cam[i+1]-pos).Magnitude if d<=falta then falta-=d pos=cam[i+1] i+=1 else pos=pos:Lerp(cam[i+1],falta/d) falta=0 end end la[q].WorldPosition=pos+V(0,0.55,0) if falta<LPASSO then n=q-1 end end
	for q,b in lb do b.Enabled=q<=n local function tr(x) local z=x/LMAX*LPASSO return 1-forca*math.clamp(math.min(x/1.5,(#lb-x)/5),0,1)*(0.72+0.2*math.sin(os.clock()*5-x*0.9)) end if b.Enabled then b.Transparency=NumberSequence.new(tr(q-1),tr(q)) end end end
-- ===== texto =====
local function pintaTexto(o) ob.Visible=o~=nil if not o then return end ob.Titulo.Text=o.titulo ob.Texto.Text=o.texto or "" K.Ic(ob.Icone,o.folha,o.icone) local b=o.n~=nil ob.Barra.Visible=b if b then K.tw(ob.Barra.Cheio,0.3,{Size=UDim2.fromScale(math.max(0.02,o.n/o.alvo),1)}) ob.Barra.T.Text=K.num(o.n).." de "..K.num(o.alvo) end ob.Mostrar.Visible=not b and o.pos~=nil ob.Mostrar.Text="Toque para ver o caminho" ob.Barco.Visible=o.barco==true end
local troca=0 -- segura a etapa cumprida na tela por um instante
local function atualiza() if os.clock()<troca then return end local o=calcula() local ch=o and o.chave
	if ultimaChave and ch~=ultimaChave and not (ultimaChave:sub(1,2)=="ir") then local boa=atual and (TC.Etapas[ultimaChave] or ch==ultimaChave.."_ok") if boa then troca=os.clock()+1.3 ob.Visible=true ob.Titulo.Text="Objetivo concluído!" ob.Texto.Text="Muito bem!" ob.Barra.Visible=false ob.Mostrar.Visible=false ob.Barco.Visible=false ob.Borda.Color=K.GOLD K.Ic(ob.Icone,1,8) X.Notas({12,16,19,24},0.07,0.4) atual=nil cam={} ultimaChave=ch return end end
	ob.Borda.Color=CIANO if ch~=ultimaChave then cam={} ate=0 end ultimaChave=ch atual=o pintaTexto(o) end
-- ===== laços: contas a 5 Hz, desenho por quadro só do marcador =====
local ocluso=false local acum=0 local hiAlvo
local function passo5() atualiza() local r=hrp() local o=atual local pos=o and o.pos hiAlvo=o and o.npc and npc(o.npc) or nil hi.Adornee=hiAlvo hi.Enabled=hiAlvo~=nil
	if not r or not pos then ocluso=false return end local cp=workspace.CurrentCamera.CFrame.Position rp.FilterDescendantsInstances={pl.Character,hiAlvo,workspace:FindFirstChild("FishingVFX")} local h=workspace:Raycast(cp,pos-cp,rp) ocluso=h~=nil and (h.Position-pos).Magnitude>6
	local d=(pos-r.Position).Magnitude mk.Dist.Text=K.num(math.max(1,math.floor(flat(pos,r.Position)*0.28+0.5))).." m"
	ob.Mostrar.Text="Toque para ver o caminho  ·  "..mk.Dist.Text
	if os.clock()<ate and flat(pos,r.Position)<15 then ate=0 end end
local t=0
Run.RenderStepped:Connect(function(dt) t+=dt acum+=dt if acum>=0.2 then acum=0 passo5() end
	local ch=pl.Character local est=ch and ch:GetAttribute("PescaEstado") local limpo=not pl:GetAttribute("CenaAtiva") and not pl:GetAttribute("JanelaAberta") and not pl:GetAttribute("Festa") g.Enabled=limpo and est~="Hooked" and est~="Fighting" and est~="Caught" and not K.PG.FishingUI.FailurePresentation.Visible
	-- aviso grande na tela: o cartão espera a vez (e, no tutorial, o marcador também)
	local av=K.PG.HUD.Avisos.Cartao.Visible if av then ob.Visible=false elseif atual or os.clock()<troca then ob.Visible=true end
	local o=atual local pos=g.Enabled and o and o.pos mk.Visible=pos~=nil and pos~=false and not (av and S.Tutorial~="Completed") and not (o.npc and hrp() and flat(pos,hrp().Position)<13) -- colado no NPC, o botão de conversa já basta
	if mk.Visible then local c=workspace.CurrentCamera local vs=g.AbsoluteSize local ins=g.AbsolutePosition local q,vis=c:WorldToScreenPoint(pos) K.Ic(mk.Bola.Icone,o.folha,o.icone) local mx,my=70*K.S,74*K.S local x,y=q.X-ins.X,q.Y-ins.Y
		if vis and x>mx and x<vs.X-mx and y>my*1.4 and y<vs.Y-my then local b=math.sin(t*4)*6*K.S mk.Position=UDim2.fromOffset(x,y+b) mk.Ponta.Position=UDim2.new(0.5,0,1,2) mk.Ponta.Rotation=45
			local k=ocluso and 0.45 or 0 mk.Bola.BackgroundTransparency=k mk.Bola.Icone.ImageTransparency=k mk.Ponta.BackgroundTransparency=k mk.Bola.Borda.Transparency=k
		else local l=c.CFrame:PointToObjectSpace(pos) local d=Vector2.new(l.X,-l.Y) if l.Z>0 then d=Vector2.new(l.X,math.abs(l.X)*0.35) end d=d.Magnitude>0.01 and d.Unit or Vector2.new(0,1) local cx,cy=vs.X/2,vs.Y/2 local ex,ey=cx-mx*1.1,cy-my*1.5 local k=math.min(ex/math.max(0.001,math.abs(d.X)),ey/math.max(0.001,math.abs(d.Y))) local pu=1+math.sin(t*5)*0.02 local bx,by=cx+d.X*k*pu,cy+d.Y*k*pu if ob.Visible then local q0=ob.AbsolutePosition-ins local q1=q0+ob.AbsoluteSize if bx<q1.X+mx*0.7 and by<q1.Y+my then by=q1.Y+my*1.25 end end mk.Position=UDim2.fromOffset(bx,by) mk.Ponta.Position=UDim2.new(0.5,d.X*34,0.5,d.Y*34) mk.Ponta.Rotation=45+math.deg(math.atan2(d.Y,d.X)) for _,z in {mk.Bola,mk.Ponta} do z.BackgroundTransparency=0 end mk.Bola.Icone.ImageTransparency=0 mk.Bola.Borda.Transparency=0 end end
	if hi.Enabled then hi.FillTransparency=0.92+0.05*math.sin(t*3) end
	-- lugar de pescar: um anel discreto na água e um brilho leve na beira
	if g.Enabled and o and o.margem and mk.Visible then local M=TC.Margem local k=(t*0.35)%1 poe(a2,V(M.X+24,0.62,M.Z),3+k*6,t*0.15,0.35+0.65*k) poe(a1,V(M.X+4,0.7,M.Z),9,0,0.62+0.08*math.sin(t*2)) elseif a1.q.Enabled then a1.q.Enabled=false a2.q.Enabled=false end
	linha(dt,g.Enabled and hrp())
end)
-- onde o cliente fica: na frente do NPC, do lado de fora do balcão
local function frente(o) local m=o.npc and npc(o.npc) local h=m and m:FindFirstChild("HumanoidRootPart") if h then return NC.NPC[o.npc].Pos+h.CFrame.LookVector*(o.npc=="NiloFishMerchant" and 15 or 6) end return o.npc and NC.NPC[o.npc].Pos or o.pos-V(0,4,0) end
local function pede() local r,o=hrp(),atual if not r or not o or not o.pos or o.agua or sentado() then return end ate=os.clock()+9 caminho(r.Position-V(0,2.8,0),frente(o)) end
function N.Mostrar() pede() ob.Escala.Scale=K.S*1.08 K.tw(ob.Escala,0.4,{Scale=K.S},Enum.EasingStyle.Back) mk.Escala.Scale=K.S*1.5 K.tw(mk.Escala,0.5,{Scale=K.S},Enum.EasingStyle.Back) end
function N.IrPara(id) desvio=id task.delay(0.4,pede) end function N.Atual() return atual end
K.Toque(ob,N.Mostrar) K.Toque(ob.Barco,function() LJ.ChamarBarco() end) S.Mudou:Connect(function() acum=1 end)
return N
