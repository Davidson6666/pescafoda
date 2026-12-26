-- ObjectiveNavigationController: um objetivo por vez. Texto, marcador no mundo, seta na borda, distância, brilho no alvo e trilha no chão.
-- Alvo: {chave,titulo,texto,folha,icone,pos,npc,agua,n,alvo}. Quem quiser pode mandar um destino temporário com N.IrPara(npcId).
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local PF=game:GetService("PathfindingService") local pl=game:GetService("Players").LocalPlayer local P=script.Parent
local K=require(P:WaitForChild("UIKit")) local E=require(P:WaitForChild("InventarioEstado")) local S=require(P:WaitForChild("ProgressoEstado")) local X=require(P:WaitForChild("FishingVFXController")) local LJ=require(P:WaitForChild("LojaUI")) local IN=require(P:WaitForChild("FishingInputController"))
local TC=require(RS.Shared.TutorialConfig) local Q=require(RS.Shared.QuestConfig) local NC=require(RS.Shared.NPCConfig) local B=require(RS.Shared.BoatConfig) local C=require(RS.Shared.FishingConfig)
local N={} local V=Vector3.new local g=K.PG:WaitForChild("TutorialUI") local ob,mk=g.ObjectiveTracker,g.WorldMarkerTemplate K.Escala(ob.Escala) K.Escala(mk.Escala)
local CIANO=Color3.fromRGB(52,222,206) local desvio local atual local ultimaChave local mostrar=0
local function hrp() return pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") end
local function flat(a,b) return ((a.X-b.X)^2+(a.Z-b.Z)^2)^0.5 end
local function npc(id) for _,i in workspace.World.Islands:GetChildren() do local n=i:FindFirstChild("NPCs") n=n and n:FindFirstChild(id) if n then return n end end end
local function sentado() local h=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid") return h and h.SeatPart~=nil end
local function comNPC(o,id) local c=NC.NPC[id] o.npc=id o.pos=c.Pos+(id=="NiloFishMerchant" and V(0,13,9) or V(0,10.8,0)) return o end
local function icone(o,x) o.folha,o.icone=x.Folha,x.Icone return o end
-- ===== qual é o objetivo agora =====
local function base()
	local r=hrp() if not r or not S.pronto then return nil end local p=r.Position
	local t=TC.Etapas[S.Tutorial] if t then local o={chave=S.Tutorial,titulo=t.n.."/3 — "..t.Titulo,texto=t.Texto,folha=t.Folha,icone=t.Icone} if t.NPC then return comNPC(o,t.NPC) end
		o.pos=TC.Margem+V(0,5,0) o.margem=true if flat(p,TC.Margem)<TC.PertoDaAgua or pl:GetAttribute("AguaPerto") then o.texto=IN.Toque and t.Perto or t.PertoPC o.pos=nil o.agora=true end return o end
	if desvio then local c=NC.NPC[desvio] if flat(p,c.Pos)<14 then desvio=nil else return comNPC({chave="ir"..desvio,titulo="Fale com "..c.DisplayName,texto=c.Subtitle,folha=c.Folha,icone=c.Icone},desvio) end end
	local q=S.Principal()
	if q then local n=S.Progresso(q) local o=icone({chave=q.Id,titulo=q.Nome,n=n,alvo=q.Alvo},q) if n>=q.Alvo then o.chave=q.Id.."_ok" o.n=nil o.texto="Pronto! Receba o prêmio com "..NC.NPC[q.NPC].DisplayName.."." return comNPC(o,q.NPC) end
		o.texto=q.Texto if q.Tipo=="pecas" then local bd for i,x in Q.Pecas do if not S.Quests.Pecas[tostring(i)] then local d=flat(p,x) if not bd or d<bd then bd=d o.pos=x+V(0,8,0) end end end o.agua=true elseif q.Tipo=="pescar" and not pl:GetAttribute("AguaPerto") then o.pos=TC.Margem+V(0,5,0) elseif q.Tipo=="especies" then o.texto=q.Dica end return o end
	local il=B.Ilha[S.Ilhas.Atual] local b=il and il.Barco and B.Barco[il.Barco] if not b or b.EmBreve or not Q.IlhaCompleta(il.Id,S.Dados()) then return nil end local px=B.Ilha[il.Proximo]
	if S.Ilhas.Descobertas[px.Id] then return nil end
	if not S.Boats.Meus[b.Id] then local o={chave="barco"..b.Id,titulo="Rumo à "..px.Nome,folha=2,icone=b.Icone} if E.Coins>=b.Preco then o.chave..="_ok" o.texto="Compre a "..b.Nome.." com a Luma." return comNPC(o,"LumaMechanic") end o.texto="Junte moedas para a "..b.Nome.."." o.n=math.min(E.Coins,b.Preco) o.alvo=b.Preco return o end
	return {chave="viagem"..px.Id,titulo="Navegue até a "..px.Nome,texto="Siga o marcador para o leste.",folha=2,icone=1,pos=px.Docas[1]+V(0,8,0),agua=true}
end
local function calcula() local o=base() N.PodeBarco=false if o and o.agua and not sentado() and o.pos then local p=hrp().Position if flat(p,o.pos)>45 then local bd,bp for _,i in B.Ilhas do if i.Docas and S.Ilhas.Descobertas[i.Id] then for _,d in i.Docas do local q=flat(p,d) if not bd or q<bd then bd,bp=q,d end end end end if bd then o.folha,o.icone=2,3 if S.Boats.Atual~="" and B.Barco[S.Boats.Atual] then o.icone=B.Barco[S.Boats.Atual].Icone end if bd<B.DistanciaDoca-15 then o.pos=nil o.barco=true o.texto="Chame seu barco para ir pelo mar." else o.pos=bp+V(0,6,0) o.texto="Vá até o píer e chame seu barco." end end end end return o end
-- ===== brilho no alvo e na beira do mar =====
local hi=Instance.new("Highlight") hi.Name="AlvoObjetivo" hi.FillColor=CIANO hi.OutlineColor=CIANO hi.FillTransparency=0.72 hi.OutlineTransparency=0.05 hi.DepthMode=Enum.HighlightDepthMode.Occluded hi.Enabled=false hi.Parent=g
local function anel(nome,w) local p=X.Base(V(0,-80,0)) p.Name=nome local a,b=Instance.new("Attachment",p),Instance.new("Attachment",p) local q=Instance.new("Beam") q.Texture=C.Img.Anel q.TextureMode=Enum.TextureMode.Stretch q.TextureSpeed=0 q.FaceCamera=false q.LightEmission=0.7 q.LightInfluence=0 q.Segments=1 q.Color=ColorSequence.new(CIANO) q.Attachment0=a q.Attachment1=b q.Enabled=false q.Parent=p return {p=p,a=a,b=b,q=q} end
local a1,a2=anel("AnelMargem"),anel("AnelAgua") local function poe(n,pos,r,rot,tr) n.q.Enabled=true n.p.CFrame=CFrame.new(pos) local d=V(math.cos(rot),0,math.sin(rot)) local c=CFrame.fromMatrix(Vector3.zero,d,d:Cross(Vector3.yAxis)) n.a.CFrame=c+(-d*r) n.b.CFrame=c+(d*r) n.q.Width0=r*2 n.q.Width1=r*2 n.q.Transparency=NumberSequence.new(tr) end
-- ===== trilha no chão =====
local pontos={} for i=1,16 do local p=X.Base(V(0,-80,0)) p.Shape=Enum.PartType.Ball p.Material=Enum.Material.Neon p.Color=CIANO p.Size=V(0.7,0.35,0.7) p.CastShadow=false p.Transparency=1 pontos[i]=p end
local cam={} local pedindoCam=false local rp=RaycastParams.new() rp.IgnoreWater=false
local function caminho(de,ate) if pedindoCam then return end pedindoCam=true task.spawn(function() local pa=PF:CreatePath({AgentRadius=2.2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=8,Costs={Water=6}}) local ok=pcall(function() pa:ComputeAsync(de,ate) end) local l={} if ok and pa.Status==Enum.PathStatus.Success then for _,w in pa:GetWaypoints() do l[#l+1]=w.Position end else local n=math.floor((ate-de).Magnitude/8) for i=0,n do local q=de:Lerp(ate,i/math.max(1,n)) rp.FilterDescendantsInstances={pl.Character,workspace:FindFirstChild("FishingVFX")} local h=workspace:Raycast(V(q.X,de.Y+30,q.Z),V(0,-90,0),rp) l[#l+1]=h and h.Position or q end end cam=l pedindoCam=false end) end
local function pontosFora() for _,p in pontos do p.Transparency=1 end end
-- ===== texto =====
local function pintaTexto(o) ob.Visible=o~=nil if not o then return end ob.Titulo.Text=o.titulo ob.Texto.Text=o.texto or "" K.Ic(ob.Icone,o.folha,o.icone) local b=o.n~=nil ob.Barra.Visible=b if b then K.tw(ob.Barra.Cheio,0.3,{Size=UDim2.fromScale(math.max(0.02,o.n/o.alvo),1)}) ob.Barra.T.Text=K.num(o.n).." de "..K.num(o.alvo) end ob.Mostrar.Visible=not b and o.pos~=nil ob.Barco.Visible=o.barco==true end
local troca=0 -- segura a etapa cumprida na tela por um instante
local function atualiza() if os.clock()<troca then return end local o=calcula() local ch=o and o.chave
	if ultimaChave and ch~=ultimaChave and not (ultimaChave:sub(1,2)=="ir") then local boa=atual and (TC.Etapas[ultimaChave] or ch==ultimaChave.."_ok") if boa then troca=os.clock()+1.3 ob.Visible=true ob.Titulo.Text="Objetivo concluído!" ob.Texto.Text="Muito bem!" ob.Barra.Visible=false ob.Mostrar.Visible=false ob.Barco.Visible=false ob.Borda.Color=K.GOLD K.Ic(ob.Icone,1,8) X.Notas({12,16,19,24},0.07,0.4) atual=nil cam={} ultimaChave=ch return end end
	ob.Borda.Color=CIANO if ch~=ultimaChave then cam={} mostrar=os.clock()+7 end ultimaChave=ch atual=o pintaTexto(o) end
-- ===== laços: contas a 5 Hz, desenho por quadro só do marcador =====
local ocluso=false local ultCam=0 local acum=0 local hiAlvo
local function passo5() atualiza() local r=hrp() local o=atual local pos=o and o.pos hiAlvo=o and o.npc and npc(o.npc) or nil hi.Adornee=hiAlvo hi.Enabled=hiAlvo~=nil
	if not r or not pos then ocluso=false return end local cp=workspace.CurrentCamera.CFrame.Position rp.FilterDescendantsInstances={pl.Character,hiAlvo,workspace:FindFirstChild("FishingVFX")} local h=workspace:Raycast(cp,pos-cp,rp) ocluso=h~=nil and (h.Position-pos).Magnitude>6
	local d=(pos-r.Position).Magnitude mk.Dist.Text=K.num(math.max(1,math.floor(flat(pos,r.Position)*0.28+0.5))).." m"
	if not o.agua and not sentado() and (d>75 or os.clock()<mostrar) and d>16 then if os.clock()-ultCam>2.6 then ultCam=os.clock() local pe=r.Position-V(0,2.8,0) caminho(pe,o.npc and NC.NPC[o.npc].Pos or pos-V(0,4,0)) end else cam={} end end
local t=0
Run.RenderStepped:Connect(function(dt) t+=dt acum+=dt if acum>=0.2 then acum=0 passo5() end
	local ch=pl.Character local est=ch and ch:GetAttribute("PescaEstado") local limpo=not pl:GetAttribute("CenaAtiva") and not pl:GetAttribute("JanelaAberta") and not pl:GetAttribute("Festa") g.Enabled=limpo and est~="Hooked" and est~="Fighting" and est~="Caught"
	local o=atual local pos=g.Enabled and o and o.pos mk.Visible=pos~=nil and pos~=false
	if mk.Visible then local c=workspace.CurrentCamera local vs=g.AbsoluteSize local ins=g.AbsolutePosition local q,vis=c:WorldToScreenPoint(pos) K.Ic(mk.Bola.Icone,o.folha,o.icone) local mx,my=70*K.S,74*K.S local x,y=q.X-ins.X,q.Y-ins.Y
		if vis and x>mx and x<vs.X-mx and y>my*1.4 and y<vs.Y-my then local b=math.sin(t*4)*6*K.S mk.Position=UDim2.fromOffset(x,y+b) mk.Ponta.Position=UDim2.new(0.5,0,1,2) mk.Ponta.Rotation=45
			local k=ocluso and 0.45 or 0 mk.Bola.BackgroundTransparency=k mk.Bola.Icone.ImageTransparency=k mk.Ponta.BackgroundTransparency=k mk.Bola.Borda.Transparency=k
		else local l=c.CFrame:PointToObjectSpace(pos) local d=Vector2.new(l.X,-l.Y) if l.Z>0 then d=Vector2.new(l.X,math.abs(l.X)*0.35) end d=d.Magnitude>0.01 and d.Unit or Vector2.new(0,1) local cx,cy=vs.X/2,vs.Y/2 local ex,ey=cx-mx*1.1,cy-my*1.5 local k=math.min(ex/math.max(0.001,math.abs(d.X)),ey/math.max(0.001,math.abs(d.Y))) local pu=1+math.sin(t*5)*0.02 mk.Position=UDim2.fromOffset(cx+d.X*k*pu,cy+d.Y*k*pu) mk.Ponta.Position=UDim2.new(0.5,d.X*34,0.5,d.Y*34) mk.Ponta.Rotation=45+math.deg(math.atan2(d.Y,d.X)) for _,z in {mk.Bola,mk.Ponta} do z.BackgroundTransparency=0 end mk.Bola.Icone.ImageTransparency=0 mk.Bola.Borda.Transparency=0 end end
	if hi.Enabled then hi.FillTransparency=0.76+0.12*math.sin(t*3) end
	-- margem do tutorial
	if g.Enabled and o and o.margem then local M=TC.Margem local z=0.35+0.25*math.sin(t*3) poe(a1,V(M.X,M.Y+0.35,M.Z),4.4+math.sin(t*2)*0.3,t*0.5,z) poe(a2,V(M.X+30,0.6,M.Z),6+math.sin(t*2+1)*0.6,-t*0.4,z) elseif a1.q.Enabled then a1.q.Enabled=false a2.q.Enabled=false end
	-- trilha: pontos andando até o alvo
	local r=hrp() if g.Enabled and r and #cam>1 then local L,tot={0},0 for i=2,#cam do tot+=(cam[i]-cam[i-1]).Magnitude L[i]=tot end local i=2 for k=1,16 do local s=((k-1)*4.5+(t*7)%4.5) local p=pontos[k] if s>=tot then p.Transparency=1 else while i<#cam and L[i]<s do i+=1 end local u=(s-L[i-1])/math.max(0.01,L[i]-L[i-1]) p.CFrame=CFrame.new(cam[i-1]:Lerp(cam[i],math.clamp(u,0,1))+V(0,0.45,0)) p.Transparency=math.clamp(0.15+s/72*0.75,0,1) end end elseif pontos[1].Transparency<1 then pontosFora() end
end)
function N.Mostrar() mostrar=os.clock()+14 ultCam=0 ob.Escala.Scale=K.S*1.08 K.tw(ob.Escala,0.4,{Scale=K.S},Enum.EasingStyle.Back) mk.Escala.Scale=K.S*1.5 K.tw(mk.Escala,0.5,{Scale=K.S},Enum.EasingStyle.Back) end
function N.IrPara(id) desvio=id mostrar=os.clock()+14 end function N.Atual() return atual end
K.Toque(ob,N.Mostrar) K.Toque(ob.Barco,function() LJ.ChamarBarco() end) S.Mudou:Connect(function() acum=1 end)
return N
