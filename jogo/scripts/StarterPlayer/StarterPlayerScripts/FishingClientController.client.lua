-- FishingClientController: máquina de estados do jogador local. Prevê na hora, o servidor confirma.
local Players=game:GetService("Players") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage") local GS=game:GetService("GuiService") local CS=game:GetService("CollectionService")
local pl=Players.LocalPlayer local Sh=RS:WaitForChild("Shared") local C=require(Sh:WaitForChild("FishingConfig")) local T=require(Sh.Modules:WaitForChild("Trajectory")) local FS=require(Sh.Modules:WaitForChild("FightSim"))
local E=require(script.Parent:WaitForChild("FishingInputController")) local U=require(script.Parent:WaitForChild("FishingUIController")) local X=require(script.Parent:WaitForChild("FishingVFXController")) local K=require(script.Parent:WaitForChild("FishingCameraController")) local AT=require(script.Parent:WaitForChild("FishingActors")) local PR=require(script.Parent:WaitForChild("FishingPresentation")) local MS=require(script.Parent:WaitForChild("FishingMythicScene"))
local EN=require(script.Parent:WaitForChild("FishingIntroController")) local R=RS:WaitForChild("Remotes") local V=Vector3.new
local est,tok,seq="Idle",0,0 local sim,luta,hold=nil,nil,false local mira=nil local res=nil
local PRENDE={Aiming=true,Casting=true,WaterImpact=true,WaitingForBite=true,Nibble=true,Hooked=true,Fighting=true,Caught=true,Escaped=true,InvalidCast=true,ReelingBack=true}
local function ator() return AT.Eu() end
local function hrp() local a=ator() return a and a.rig.hrp end
local function flat(v) v=V(v.X,0,v.Z) return v.Magnitude>0.01 and v.Unit or V(0,0,-1) end
local laco={} for _,n in {"Carretilha","Corrida","Mar"} do laco[n]=X.Laco(n) end
local function vol(n,x,tom,dt) local s=laco[n] if x>0.01 and not s.IsPlaying then s:Play() end s.Volume+=(x*s:GetAttribute("V")-s.Volume)*math.min(1,dt*10) if tom then s.PlaybackSpeed=tom end if s.Volume<0.004 and x<=0.01 and s.IsPlaying then s:Stop() end end
local walk
local function muda(e,d)
	est=e seq+=1 local a=ator() if a then a:Estado(e,d) local h=a.rig.hum
		h.AutoRotate=not PRENDE[e] if PRENDE[e] and h.WalkSpeed>0 then walk=h.WalkSpeed h.WalkSpeed=0 elseif not PRENDE[e] and h.WalkSpeed==0 and walk and a.ch:GetAttribute("PescaEstado")~="Caught" then h.WalkSpeed=walk end end
	pcall(function() GS.TouchControlsEnabled=not PRENDE[e] end)
	return seq
end
local function perto() local r=hrp() if not r then return false end for _,z in CS:GetTagged("ZonaPesca") do local q=z:GetAttribute("Raio") or 0 if (z.Position.X-r.Position.X)^2+(z.Position.Z-r.Position.Z)^2<(q+30)^2 then return true end end return false end
local aguaPerto=false
task.spawn(function() local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}
	while true do task.wait(0.4) local r=hrp() local ok=false if r and perto() then for i=0,7 do for _,d in {10,24,40} do local a=i*math.pi/4 local h=workspace:Raycast(r.Position+V(math.cos(a)*d,12,math.sin(a)*d),V(0,-60,0),rp) if h and h.Material==Enum.Material.Water then ok=true break end end if ok then break end end end aguaPerto=ok pl:SetAttribute("AguaPerto",ok or nil) end end)

-- ===== mira: pontinhos do arco e alvo na água =====
local guia={} do for i=1,16 do local p=X.Base(V(0,-50,0)) p.Shape=Enum.PartType.Ball p.Material=Enum.Material.Neon p.Transparency=1 p.CastShadow=false guia[i]=p end
	local p=X.Base(V(0,-50,0)) local a,b=Instance.new("Attachment",p),Instance.new("Attachment",p) local q=Instance.new("Beam") q.Texture=C.Img.Anel q.TextureMode=Enum.TextureMode.Stretch q.TextureSpeed=0 q.FaceCamera=false q.LightEmission=0.6 q.LightInfluence=0 q.Segments=1 q.ZOffset=4 q.Attachment0=a q.Attachment1=b q.Enabled=false q.Parent=p guia.alvo={p=p,a=a,b=b,q=q} end
local function guiaFora() for i=1,16 do guia[i].Transparency=1 end guia.alvo.q.Enabled=false end
local function guiaStep(s,t)
	local cor=s.ok and Color3.fromRGB(120,255,236) or Color3.fromRGB(255,130,110)
	for i=1,16 do local k=(i-1+(t*2.2)%1)/16 local p=guia[i] p.CFrame=CFrame.new(T.Em(s.o,s.v,s.tempo*k)) local z=0.34*(0.45+0.55*math.sin(k*math.pi)) p.Size=V(z,z,z) p.Color=cor p.Transparency=0.15+0.35*k end
	local g=guia.alvo local r=1.9+math.sin(t*6)*0.15 local dir=V(math.cos(t),0,math.sin(t)) local rot=CFrame.fromMatrix(Vector3.zero,dir,dir:Cross(Vector3.yAxis)) g.p.CFrame=CFrame.new(s.ponto+V(0,s.ok and 0.75 or 0.15,0)) g.a.CFrame=rot+(-dir*r) g.b.CFrame=rot+(dir*r) g.q.Width0=r*2 g.q.Width1=r*2 g.q.Color=ColorSequence.new(cor) g.q.Transparency=NumberSequence.new(0.1) g.q.Enabled=true
end

local function equipado() local a=ator() return a and a.hook end
local MOT={raso="Aqui é raso demais",longe="Lance mais perto",semzona="Aqui não tem peixe"}
local function volta(t) local k=seq task.delay(t,function() if seq==k then K.FOV(70) muda(equipado() and "Equipped" or "Idle") end end) end
local function invalido(m)
	muda("InvalidCast") U.Aviso(MOT[m] or "Lance o anzol na água!",C.Img.Anzol,Color3.fromRGB(255,190,110)) X.Som("Beliscada",{vol=0.7}) E.Vibrar("UIClick")
	local k=seq task.delay(0.2,function() if seq==k then muda("ReelingBack") X.Som("Corrida",{vol=0.8,tom=1.3}) volta(0.6) end end)
end
local function chegou() -- o anzol tocou em alguma coisa
	local r=res if not r or est~="Casting" then return end
	if not r.ok then invalido(r.motivo) return end
	local p=r.ponto muda("WaterImpact") X.Splash(p,1.45,16) X.Bolhas(p,7) X.Som(math.random()<0.5 and "Impacto" or "Impacto2",{pos=p,vol=1.6}) K.Tremer(0.2) K.Soco(-1.6) E.Vibrar("UIClick")
	local k=seq task.delay(0.5,function() if seq==k then muda("WaitingForBite") end end)
end
local function lancar()
	local a=ator() if not a or not mira then return end local m=mira mira=nil guiaFora() U.Forca(nil) U.Lancar(nil)
	local forca=m.t<0.16 and C.Lance.ForcaToque or m.f local h=a.rig.hrp local dir=m.dir
	local s=T.Simular(h.Position,dir,forca,T.Ignorar(a.ch)) res={ok=s.ok,motivo=s.motivo,ponto=s.ponto,previsto=true}
	muda("Casting",{o=s.o,v=s.v,tempo=s.tempo,ponto=s.ponto,ok=s.ok,fim=chegou}) X.Som("Rangido",{vol=0.35,tom=1.5}) task.delay(C.Lance.Solta*0.6,function() X.Som("Lance",{vol=1+forca*0.4,tom=1.1-forca*0.2}) end) K.Soco(3+forca*3)
	local k=seq task.spawn(function() -- espera curta se o servidor ainda está esfriando
		local t=0 while a.ch:GetAttribute("PescaEstado")~="Equipped" and t<0.8 do t+=task.wait() end if seq==k then R.RequestCast:FireServer(dir,forca,h.Position) end end)
end
R.CastResult.OnClientEvent:Connect(function(r)
	if r.negado then if r.motivo=="cheia" then U.Aviso("Bolsa cheia! Venda peixes com o Nilo",C.Img.Peixe,Color3.fromRGB(255,190,110),2.2) end if est=="Casting" or est=="WaterImpact" then muda("ReelingBack") volta(0.55) end return end
	tok=r.token if est~="Casting" and est~="WaterImpact" and est~="InvalidCast" then return end
	local a=ator() local h=a and a.hook if not h then return end
	res=r if h.modo=="voo" and (h.fimP-r.ponto).Magnitude>1.5 then h.fimP=r.ponto h.dur=r.tempo h.agua=r.ok h.v=r.v h.o=r.o end if h.modo=="voo" then h.agua=r.ok end
	if est=="WaterImpact" and not r.ok then invalido(r.motivo) end
end)
R.FishingEvent.OnClientEvent:Connect(function(tipo,k,d)
	if tipo=="Aviso" then U.Global(d) return end
	if tipo=="MiticoPerto" then task.spawn(MS.Perto,d) return end
	if tipo=="Recorde" then if k==tok and MS.AoRecorde then MS.AoRecorde(d) end return end
	if tipo=="Cancel" then tok=k sim=nil luta=nil U.LutaFim() if est~="Idle" and est~="Equipped" then if d.motivo=="longe" then U.Aviso("Você se afastou demais",C.Img.Foge) end muda(equipado() and "ReelingBack" or "Idle") if equipado() then volta(0.5) end end return end
	if tipo=="Reel" then tok=k return end
	if k~=tok then return end local a=ator() if not a or not a.hook then return end local p=a.hook.pos
	if tipo=="Nibble" then muda("Nibble") X.Anel(p,3.2,0.8,2) X.Bolhas(p,5) X.Som("Beliscada",{pos=p,vol=1.4}) E.Vibrar("UIClick") K.FOV(59) task.delay(0.24,function() if est=="Nibble" then a.hook:Beliscar(0.4) X.Som("Beliscada",{pos=p,vol=0.8,tom=1.2}) end end) task.delay(0.6,function() if est=="Nibble" then muda("WaitingForBite") end end)
	elseif tipo=="Quase" then U.LutaFim() a.hook:Pousar(p) muda("WaitingForBite") U.Aviso(EN.Txt.Quase,C.Img.Peixe,Color3.fromRGB(255,210,100),1.5)
	elseif tipo=="Hooked" then
		muda("Hooked",{lado=d.lado}) X.Splash(p,1.7+d.forca*0.5,24) X.Bolhas(p,14) X.Som("Fisgou",{vol=1.2,tom=0.8}) X.Som("SplashG",{pos=p,vol=0.8,tom=1.35}) X.Som("Corrida",{vol=1.3}) X.Notas({12,24},0.05,0.5) K.Tremer(0.42+d.forca*0.12) K.Soco(-7) K.FOV(58) E.Vibrar("GameplayCollision") U.Fisgou(d.janela,d.ensino) if d.ensino then EN.Mordeu(a.hook) end
	end
end)
R.StartFishingFight.OnClientEvent:Connect(function(d)
	if d.token~=tok then return end require(RS.Shared.Modules.PeixeModelo).Preparar(d.silhueta) sim=FS.new(d.p,d.o) sim.hold=E.Apertado hold=E.Apertado luta={d=d,t=0,fase=1,rang=0,pux=false}
	muda("Fighting",{tier=d.p.PresentationTier,modelo=d.silhueta,metros=d.metros}) U.Luta(d.silhueta,sim.larg,C.Luta.Centro) X.Som("Rangido",{vol=0.8}) if d.perfeita then local k=seq X.Notas({19,24},0.07,0.35) task.delay(0.6,function() if seq==k then U.Aviso("Fisgada perfeita!",C.Img.Seguro,Color3.fromRGB(255,210,100),0.9) end end) end
	if not E.Apertado then R.FishingInput:FireServer("Hold",tok,false) end
end)
R.UpdateFightState.OnClientEvent:Connect(function(k,t,ten,vel,prog,fase,pux,lado)
	if k~=tok or not sim then return end local dt=math.clamp(pl:GetNetworkPing(),0,0.25) local alvo=math.clamp(ten+vel*dt,0,100) local e=alvo-sim.tensao
	sim.tensao+=e*(math.abs(e)>16 and 0.8 or 0.16) local ep=prog-sim.prog sim.prog+=ep*(math.abs(ep)>8 and 1 or 0.2) if fase~=sim.fase then sim.fase=fase end if math.abs(t-sim.t)>0.35 then sim.t=t sim.puxando=pux end
end)
R.FishingOutcome.OnClientEvent:Connect(function(o)
	if o.token~=tok then return end sim=nil luta=nil hold=false U.LutaFim() K.FOV(70) local a=ator() if not a then return end local p=a.hook and a.hook.pos or a.rig.hrp.Position
	if o.tipo~="Capturado" then
		muda("Escaped",{tipo=o.tipo}) X.Splash(p,1.8,22) X.Som("SplashG",{pos=p,vol=0.8,tom=1.2}) if o.tipo=="Arrebentou" then X.Som("Rompe",{vol=1.2}) K.Tremer(0.6) K.Soco(5) E.Vibrar("GameplayCollision") else X.Som("Bolhas",{vol=1.4}) end X.Notas({7,3},0.12,0.3) U.Falha(o,EN.Ativo() and EN.Txt[o.tipo] or nil) volta(1.35)
	else muda("Caught") local k=tok local function rodar(a,o,fim) if o.nivel>=6 then MS.Rodar(a,o,function(m) R.FishingInput:FireServer("Palco",k,m) end,fim) else PR.Rodar(a,o,fim) end end
		local ok,err=xpcall(rodar,debug.traceback,a,o,function() R.FishingInput:FireServer("Done",k) pl:SetAttribute("PescaFim",os.clock()) muda(equipado() and "Equipped" or "Idle") end) if not ok then warn("[Pesca] cena:",err) K.Sair(0.2) U.Barras(false) U.CartaoFim() R.FishingInput:FireServer("Done",k) muda("Equipped") end end
end)

-- ===== botão =====
local segura=0
E.Apertou:Connect(function()
	U.Botao(true)
	if pl:GetAttribute("JanelaAberta") then return end -- com a Bolsa, o Fishdex ou o Mercado abertos a vara não age
	if est=="Equipped" then
		if not aguaPerto or os.clock()-(pl:GetAttribute("PescaFim") or 0)<0.6 then return end -- o toque que fecha a cena não lança a vara
		local a=ator() if not a or not a.hook or a.rig.hum.Health<=0 then return end mira={t=0,f=0.15,n=0} muda("Aiming") X.Som("Corrida",{vol=0.4,tom=0.8})
	elseif est=="Idle" and E.Toque and aguaPerto then local h=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid") for _,t in pl.Backpack:GetChildren() do if t:IsA("Tool") and t:GetAttribute("Vara") then h:EquipTool(t) break end end
	elseif est=="WaitingForBite" then segura=os.clock()
	elseif est=="Nibble" then U.Aviso("Calma... espere afundar!",C.Img.Peixe,nil,0.8)
	elseif est=="Hooked" then R.FishingInput:FireServer("Hook",tok) U.FisgouFim() local a=ator() if a then a.rig.anim="Hookset" end K.Soco(4)
	elseif est=="Fighting" and sim then hold=true sim.hold=true R.FishingInput:FireServer("Hold",tok,true) end
end)
E.Soltou:Connect(function()
	U.Botao(false)
	if est=="Aiming" then lancar()
	elseif est=="WaitingForBite" and segura>0 then if os.clock()-segura<0.45 and not EN.Ativo() then U.Aviso("Segure para recolher a linha",C.Img.Carretilha,nil,1) end
	elseif est=="Fighting" and sim then hold=false sim.hold=false R.FishingInput:FireServer("Hold",tok,false) end segura=0
end)

local tempo=0
Run:BindToRenderStep("PescaCliente",Enum.RenderPriority.Camera.Value+2,function(dt)
	tempo+=dt local a=ator() if not a then return end local r,h=a.rig,a.hook
	if h and est=="Idle" then muda("Equipped") elseif not h and est~="Idle" and est~="Caught" then mira=nil guiaFora() U.Forca(nil) muda("Idle") end
	-- frente do corpo
	local dir
	if est=="Aiming" and mira then dir=flat(workspace.CurrentCamera.CFrame.LookVector) elseif (est=="WaitingForBite" or est=="Nibble" or est=="Hooked" or est=="Fighting") and h then dir=flat(h.pos-r.hrp.Position) elseif PRENDE[est] and est~="Caught" and h then dir=r.dirL end
	if dir then r.dirL=dir if r.hum.Sit then local l=r.hrp.CFrame:VectorToObjectSpace(dir) r.yawOff+=(math.clamp(math.atan2(-l.X,-l.Z),-1.5,1.5)-r.yawOff)*math.min(1,dt*9) else r.yawOff=0 local p=r.hrp.Position r.hrp.CFrame=r.hrp.CFrame:Lerp(CFrame.lookAt(p,p+dir),math.min(1,dt*(est=="Aiming" and 14 or 5))) end elseif est=="Equipped" or est=="Idle" then r.yawOff*=1-math.min(1,dt*6) end
	-- mira
	if est=="Aiming" and mira then
		mira.t+=dt mira.f=math.min(1,0.15+0.85*mira.t/C.Lance.TempoCarga) mira.dir=dir r.forca=mira.f mira.n-=dt if mira.n<=0 then mira.n=1/30 mira.s=T.Simular(r.hrp.Position,dir,mira.f,T.Ignorar(a.ch)) end
		if mira.t>0.12 then guiaStep(mira.s,tempo) U.Forca(mira.f) end
	end
	-- luta
	if est=="Fighting" and sim then
		luta.t+=dt sim:Step(dt) if sim.fim then sim.fim=nil end r.tensao=sim.tensao/100 r.hold=hold r.puxando=sim.puxando r.lado=sim.lado r.fase=sim.fase h.prog=sim.prog h.ladoAlvo=sim.lado h.pux=sim.puxando U.LutaPasso(dt,sim,hold)
		local I=math.clamp((r.tier-1)/5,0,1) local z=sim:Zona()
		if sim.puxando~=luta.pux then luta.pux=sim.puxando if sim.puxando then K.Tremer(0.14+0.3*I) r:Tranco("lean",60+90*I) if r.rod then r.rod:Kick(3+4*I) end X.Splash(h.pos,0.9+1.6*I,10+math.floor(16*I)) X.Som("Corrida",{vol=0.7+0.5*I,tom=1.15-0.4*I}) E.Vibrar("UIClick") end end
		if sim.fase>luta.fase then luta.fase=sim.fase K.Tremer(0.7) K.Soco(-9) X.Splash(h.pos,3.2,40) X.Som("SplashG",{vol=1}) X.Som("Grave",{vol=0.6}) U.Aviso(sim.fase==3 and "Última força! Aguente!" or "Ele mudou de ritmo!",C.Img.Peixe,Color3.fromRGB(255,200,90),1.1) E.Vibrar("GameplayCollision") end
		if math.random()<dt*(2.2+4*I) then X.Anel(h.pos,2.4+3*I,0.7,1) if math.random()<0.4 then X.Bolhas(h.pos,4) end end
		luta.rang-=dt if z=="alta" and luta.rang<=0 then luta.rang=0.5 X.Som("Rangido",{vol=1.1,tom=0.9+sim.tensao/160}) K.Tremer(0.2) E.Vibrar("UIClick") end
		K.FOV(63-6*I-(z=="alta" and 3 or 0)) vol("Carretilha",hold and 1 or 0,0.85+sim.tensao/140,dt)
	else vol("Carretilha",est=="ReelingBack" and 1 or 0,1.5,dt) end
	vol("Corrida",0,1,dt) vol("Mar",aguaPerto and (est=="WaitingForBite" or est=="Nibble") and 1.5 or (aguaPerto and 0.8 or 0),est=="Nibble" and 0.85 or 1,dt)
	-- espera viva
	if est=="WaitingForBite" and h then K.FOV(63) if math.random()<dt*0.7 then X.Anel(h.pos,2.2,1.3,1) end if math.random()<dt*0.4 then X.Bolhas(h.pos+V(math.random()*3-1.5,0,math.random()*3-1.5),4) end
		if segura>0 and os.clock()-segura>0.45 and not EN.Ativo() then segura=0 R.FishingInput:FireServer("Cancel",tok) muda("ReelingBack") volta(0.65) end end
	U.Lancar(not pl:GetAttribute("JanelaAberta") and (((est=="Equipped" or (est=="Aiming" and mira)) and aguaPerto and "lancar") or (est=="Idle" and aguaPerto and pl:FindFirstChild("Backpack") and pl.Backpack:FindFirstChildWhichIsA("Tool") and "pegar") or nil) or nil)
	EN.Passo(dt,est,sim,hold,aguaPerto)
end)
-- piloto de teste (só no Studio): player:SetAttribute("Robo","bom" | "arrebenta" | "foge") pesca sozinho
if Run:IsStudio() then task.spawn(function() local ap=false local function b(x) if x~=ap then ap=x E.Simular(x) end end local desde,ant=0,""
	while true do local dt=task.wait() local m=pl:GetAttribute("Robo") if est~=ant then ant=est desde=0 end desde+=dt pl:SetAttribute("PescaLocal",est)
		if not m then if ap then b(false) end continue end
		if est=="Equipped" then b(desde>0.8 and not pl:GetAttribute("RoboPausa")) elseif est=="Aiming" then b(desde<(pl:GetAttribute("RoboForca") or 0.5)) elseif est=="Hooked" then b(desde>0.25)
		elseif est=="Fighting" and sim then if m=="arrebenta" then b(true) elseif m=="foge" then b(false) else local v=sim.tensao+sim.vel*0.12 if ap and v>58 then b(false) elseif not ap and v<50 then b(true) end end
		elseif est~="Caught" then b(false) else b(false) end end end) end
-- painel de teste: só existe dentro do Studio
if Run:IsStudio() then local te=U.G.Teste te.Visible=true 	local DB=require(RS.Shared.FishDatabase) local ids={} for _,mo in DB.OrdemIcone do for id,e in DB.Especies do if e.Modelo==mo then ids[#ids+1]=id end end end local ie,it=0,1 local tam={{"sorteio",nil},{"Normal",1},{"Grande",1.5},{"Gigante",2},{"Troféu",2.4},{"Lendário",2.8}}
	te.Especie.Activated:Connect(function() ie=ie%#ids+1 te.Especie.Text=DB.Especies[ids[ie]].Nome R.FishingInput:FireServer("Teste",0,ids[ie]) end)
	te.Tam.Activated:Connect(function() it=it%#tam+1 te.Tam.Text="Tamanho: "..tam[it][1] R.FishingInput:FireServer("Teste",0,"tam:"..tostring(tam[it][2] or "")) end)
	for _,b in te:GetChildren() do if b:IsA("TextButton") and not b:GetAttribute("Acao") then b.Activated:Connect(function() R.FishingInput:FireServer("Teste",0,b:GetAttribute("Id")~="" and b:GetAttribute("Id") or false) for _,x in te:GetChildren() do if x:IsA("TextButton") and not x:GetAttribute("Acao") then x.BackgroundTransparency=x==b and 0 or 0.55 end end end) end end end
