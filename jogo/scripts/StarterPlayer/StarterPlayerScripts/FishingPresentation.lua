-- FishingPresentation: cenas de captura dos níveis 1 a 5 (RarityPresentationConfig). O nível 6 (mítico) fica em FishingMythicScene.
local RS=game:GetService("ReplicatedStorage") local L=game:GetService("Lighting") local TS=game:GetService("TweenService") local Run=game:GetService("RunService")
local P=require(RS.Shared.RarityPresentationConfig) local D=require(RS.Shared.FishDatabase) local FA=require(RS.Shared.Modules.FishAnimator)
local PM=require(RS.Shared.Modules:WaitForChild("PeixeModelo")) local X=require(script.Parent:WaitForChild("FishingVFXController")) local K=require(script.Parent:WaitForChild("FishingCameraController")) local U=require(script.Parent:WaitForChild("FishingUIController")) local E=require(script.Parent.FishingInputController)
local V,UP=Vector3.new,Vector3.yAxis local M={}
local function flat(v) v=V(v.X,0,v.Z) return v.Magnitude>0.01 and v.Unit or V(0,0,-1) end
local function sm(a) a=math.clamp(a,0,1) return a*a*(3-2*a) end
local function tw(o,t,p,s) TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad),p):Play() end
local function clona(o,comp) local m=PM.Criar(o.modelo,comp,o.categoria,o.raridade) m.Parent=X.Pasta return m end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.RespectCanCollide=true rp.IgnoreWater=true
local function livre(de,para) local r=workspace:Raycast(de,para-de,rp) if r then return de+(r.Position-de)*0.9 end return para end
-- procura mar aberto para o salto do mítico não atravessar píer, barco ou ilha
local function vao(de,para,raio) return workspace:Spherecast(de,raio,para-de,rp)==nil end
-- gira a cena de pose até achar um lado sem barril, poste ou parede na frente da câmera
local function poseLivre(h,f,comp,sentado)
	local dist=(comp<3.2 and 7.6 or (comp<7 and 9.5 or 9+comp*(comp>10 and 0.62 or 0.85)))*1.08+(sentado and 3.5 or 0) local alvo=h+UP*1.5 local melhor,nota=f,-1
	for _,g in (sentado and {0,30,-30,60,-60} or {0,25,-25,50,-50,80,-80,115,-115,150,-150,180}) do local d=CFrame.Angles(0,math.rad(g),0):VectorToWorldSpace(f) local n=0
		for _,a in {-24,-8,8,24,42} do local q=CFrame.Angles(0,math.rad(a),0):VectorToWorldSpace(d) local de=alvo+q*2.5 for _,al in {sentado and 6.5 or 0.9,sentado and 5 or -0.6} do if vao(de,h+q*dist+UP*al,1.1) then n+=1 end end end
		if n==10 then return d end if n>nota then melhor,nota=d,n end end
	return melhor
end
local JING={{12,16,19},{12,16,19,24},{7,12,16,19,24},{5,9,12,17,21,24},{4,7,12,16,19,24,28},{0,7,12,15,19,24,27,31}}
-- câmera de pose: gira de a0 até a1 graus em volta da frente do pescador
local alto=0 -- peixe alto vai para cima da cabeça, para não tapar o rosto do pescador
local noBarco=false -- sentado no barco a câmera sobe, senão a proa tampa tudo
local function camPose(h,f,comp,a0,a1,t,dur,alt)
	if noBarco then alt=6.5 a0*=1.3 a1*=1.3 end
	local a=math.rad(a0+(a1-a0)*sm(t/dur)) local dist=(comp<3.2 and 7.6 or (comp<7 and 9.5 or 9+comp*(comp>10 and 0.62 or 0.85)))*(1.08-0.1*sm(t/dur))+(noBarco and 3.5 or 0) local dir=CFrame.Angles(0,a,0):VectorToWorldSpace(f)
	if comp>=7 then dist*=1.12 elseif comp>=3.2 then dist*=1.08+math.clamp((alto-2.5)*0.14,0,0.35) end local alvo=h+UP*(comp<3.2 and 0.7 or (comp<7 and 1.5+alto*0.26 or 1.5+(comp-7)*0.28)) local pos=livre(alvo,h+dir*dist+UP*(alt or 0.9)) if pos.Y<1.6 then pos=V(pos.X,1.6,pos.Z) end
	return CFrame.lookAt(pos,alvo-UP*dist*0.13)
end
-- a: ator local; o: resultado do servidor; pronto(): devolve o controle ao jogador
function M.Rodar(a,o,pronto)
	noBarco=a.rig.hum.Sit
	local cfg=P.Tier[o.nivel] local cor,cor2=P.Cores[o.raridade],P.Cores2[o.raridade] local r,hk=a.rig,a.hook local hrp=r.hrp
	rp.FilterDescendantsInstances={a.ch,X.Pasta}
	local comp=D.NaMao(o.metros,o.categoria) local m=clona(o,comp) local an=FA.new(m) an:Play("Struggle") local agua=V(hk.pos.X,0.4,hk.pos.Z) local f=flat(agua-hrp.Position) local R=f:Cross(UP)
	hk:SemSombra() r.comp=comp r.altura=m:GetExtentsSize().Y local ex=m:GetExtentsSize() alto=ex.Y r.chato=ex.X>ex.Y*2.2 r.anim="Hookset" r:Tranco("lean",-150) r:Tranco("pit",220) if r.rod then r.rod:Kick(9) end
	local fp=cfg.Cam=="livre" and f or poseLivre(hrp.Position,f,comp,noBarco) local mit=cfg.Cam=="mitica" local vivo=true local limpar={} local fase="salto" local u,t,tp=0,0,0 local raios,selo,luz
	local cc if cfg.Barras then cc=Instance.new("ColorCorrectionEffect") cc.Name="PescaCena" cc.Parent=L limpar[#limpar+1]=function() tw(cc,0.5,{Brightness=0,Contrast=0,Saturation=0,TintColor=Color3.new(1,1,1)}) game:GetService("Debris"):AddItem(cc,0.6) end end
	if cfg.Raios then raios=X.Raios(cor,math.max(comp*2.1,9)) limpar[#limpar+1]=raios.Fim end
	if cfg.Luz then local b=X.Base(hrp.Position) luz=Instance.new("PointLight") luz.Color=cor:Lerp(Color3.new(1,1,1),0.45) luz.Range=26 luz.Brightness=0 luz.Parent=b limpar[#limpar+1]=function() b:Destroy() end end
	if cfg.Barras then U.Barras(true) end local pt=U.G.Teste.Visible U.G.Teste.Visible=false limpar[#limpar+1]=function() U.G.Teste.Visible=pt end
	if cfg.Musica then X.Som(cfg.Musica,{fixo=true,some=mit and 8 or 6}) end
	local cartao,mostrado
	local function carta() if mostrado then return end mostrado=true cartao=U.Cartao(o,cfg,function(i) if i==0 then X.Notas(JING[o.nivel],0.075,0.42) if cfg.Etapas then K.Tremer(0.45) X.Som("Grave",{vol=0.45,dur=4}) end else X.Notas({12+i*4},0,cfg.Etapas and 0.5 or 0.18) if cfg.Etapas then K.Tremer(0.16) E.Vibrar("UIClick") end end end) end
	local pose=false
	local function entraPose() -- peixe nas mãos
		pose=true fase="pose" tp=0 r.anim="Catch" an:Play(o.nivel>=5 and "LegendaryReveal" or "Caught") task.delay(o.nivel>=5 and 3.4 or 1.15,function() if vivo then an:Play("ShowcasePose") end end) hk:Visivel(false) if comp>=3.2 or o.nivel>=3 then r:VaraVisivel(false) end X.Som("Impacto2",{vol=0.8}) E.Vibrar("GameplayCollision")
		local q=r:Pegada().Position if cfg.Particulas then X.Faiscas(q,cor,cor2,cfg.Particulas,6+o.nivel*2,comp*0.6) end if o.nivel>=4 and not mit then X.Splash(hrp.Position+f*7,cfg.Splash*0.5,20) K.Tremer(0.4) U.Clarao(0.35,0.35,cor:Lerp(Color3.new(1,1,1),0.6)) end
		task.delay(cfg.Cartao,function() if vivo then carta() end end)
	end
	local fimF
	local virar if cfg.Cam~="livre" then virar=fp end
	local con con=Run.RenderStepped:Connect(function(dt)
		t+=dt an:Step(dt) if fase=="pose" then tp+=dt end
		if pose then
			local p=r:Pegada() local a2=math.min(1,tp/0.12) local alvo=p.Rotation*CFrame.Angles(0,-math.pi/2,0)*CFrame.Angles(math.sin(t*2)*0.05,0,math.sin(t*1.3)*0.04)+p.Position m:PivotTo(m:GetPivot():Lerp(alvo,a2))
			if virar and not r.hum.Sit then hrp.CFrame=hrp.CFrame:Lerp(CFrame.lookAt(hrp.Position,hrp.Position+virar),math.min(1,dt*13)) end
			if raios then local c=workspace.CurrentCamera.CFrame.Position local q=m:GetPivot().Position raios.Step(q+(q-c).Unit*(1.5+comp*0.35),(cfg.Raios or 0)*(mit and 0.55 or 1)*sm(tp/0.3),t) end
			if luz then luz.Parent.Position=hrp.Position+f*5+UP*3 luz.Brightness=(L.ClockTime>18 or L.ClockTime<6.2) and 1.5*sm(tp/0.3) or 0.25 end
		end
	end)
	limpar[#limpar+1]=function() con:Disconnect() end
	local function trilha(q) -- pingos que caem do peixe
		local b=m.PrimaryPart X.Emissor(b,{Texture=X.Gota or require(RS.Shared.FishingConfig).Img.Gota,Rate=12+comp*3,Enabled=true,Lifetime=NumberRange.new(0.35,0.7),Speed=NumberRange.new(1,4),SpreadAngle=Vector2.new(180,180),Acceleration=V(0,-46,0),Size=NumberSequence.new(0.11+comp*0.012,0),Transparency=NumberSequence.new(0.1,0.6),LightInfluence=0.7,LightEmission=0.2,Orientation=Enum.ParticleOrientation.VelocityParallel}).Name="Pingos" end
	if not mit then
		-- ===== peixe salta da água até as mãos =====
		trilha() X.Splash(agua,cfg.Splash,cfg.Gotas,o.nivel>=3 and cor or nil) X.Som(o.nivel>=3 and "SplashG" or "Impacto",{pos=agua,vol=o.nivel>=3 and 1 or 1.3}) X.Bolhas(agua,8) K.Tremer(0.12+o.nivel*0.1) E.Vibrar(o.nivel>=4 and "GameplayExplosion" or "GameplayCollision")
		if o.nivel>=4 then X.Coluna(agua,3+comp*1.1,2+comp*0.42,1) U.Clarao(0.22,0.3) end for i=1,cfg.Aneis or 0 do task.delay(i*0.16,function() X.Onda(agua,9+i*5,1.1,1.1) end) end
		if cc then tw(cc,0.4,{Contrast=0.12,Saturation=0.08,Brightness=-0.03,TintColor=Color3.new(1,1,1):Lerp(cor,0.12)}) end
		if cfg.Cam=="livre" then K.Soco(-5) K.FOV(cfg.FOV) virar=flat(workspace.CurrentCamera.CFrame.Position-hrp.Position)
		else
			local c0=workspace.CurrentCamera.CFrame local lado=1 local pl=hrp.Position+R*6 if (livre(hrp.Position+UP,pl+UP)-pl-UP).Magnitude>1 then lado=-1 end
			K.Cena(function(tc,dt)
				local q=m:GetPivot().Position
				if fase=="salto" then local cf,fv
					if cfg.Cam=="baixa" then local w=agua+R*lado*(8+comp*0.7)-f*(3+comp*0.3) w=V(w.X,1.7+u*1.4,w.Z) w=livre(agua+UP*2,w) cf=CFrame.lookAt(w,q:Lerp(hrp.Position+UP*2,0.18)) fv=78-30*sm(u*1.5)
					else local w=hrp.Position-f*(4.5+comp*0.35)+R*lado*(4+comp*0.4)+UP*(2.2+(noBarco and 4.5 or 0)+(cfg.Cam=="giro" and -0.6 or 0.8)) w=livre(hrp.Position+UP*2,w) cf=CFrame.lookAt(w,q:Lerp(hrp.Position+UP*1.5,0.32)) fv=74-14*sm(u*1.3) end
					local e=sm(tc/0.28) return c0:Lerp(cf,e),70+(fv-70)*e
				end
				local d=cfg.Pose+cfg.Fecha local a0,a1=34*lado,8*lado if cfg.Cam=="giro" then a0,a1=62*lado,-14*lado elseif cfg.Cam=="baixa" then a0,a1=48*lado,-20*lado end
				return camPose(hrp.Position,fp,comp,a0,a1,tp,d,cfg.Cam=="baixa" and -0.8 or 0.9),cfg.FOV+(cfg.Cam=="perto" and 0 or 14*(1-sm(tp/0.35)))
			end)
		end
		local de=agua-UP*1.2 local lento=cfg.Lento
		while u<1 do local dt=Run.RenderStepped:Wait() local jan=u>0.4 and u<0.62 and lento>0 u+=dt/cfg.Salto*(jan and (0.22*cfg.Salto)/(0.22*cfg.Salto+lento) or 1) if pose then break end
			local para=r:Pegada().Position if u>0.55 and r.anim~="Catch" then r.anim="Catch" if comp>=3.2 or o.nivel>=3 then r:VaraVisivel(false) end hk:Visivel(false) end
			if u<0.55 then para=hrp.Position+f*1.6+UP*(comp<3.2 and 1.2 or 2) end
			local e=math.min(u,1) local function em(x) return de:Lerp(para,x*(0.75+0.25*x))+UP*math.sin(x*math.pi)*cfg.Altura end
			local q,q2=em(e),em(math.min(e+0.03,1.03)) local dir=q2-q dir=dir.Magnitude>0.01 and dir.Unit or f
			m:PivotTo(CFrame.lookAt(q,q+dir)*CFrame.Angles(0,0,math.sin(e*7)*0.7*(o.nivel<=3 and 1 or 0.35)))
			if hk.modo~="doca" and u<0.55 then hk.modo="parado" hk.pos=q+dir*comp*0.5 end
			if jan and raios then local c=workspace.CurrentCamera.CFrame.Position raios.Step(q+(q-c).Unit*3,cfg.Raios*0.8,t) end
		end
		entraPose() task.wait(cfg.Pose)
	end
	-- fim: níveis altos esperam o toque, os outros devolvem o controle na hora
	local esp=o.nivel>=4 local aperta=false
	if esp then U.PodeContinuar() local c1=U.Continuar:Connect(function() aperta=true end) local c2=E.Apertou:Connect(function() aperta=true end) local t0=os.clock() while not aperta and os.clock()-t0<cfg.Fecha do task.wait() end c1:Disconnect() c2:Disconnect() end
	vivo=false if cfg.Barras then U.Barras(false) end K.Sair(0.45) K.FOV(70) for _,fn in limpar do pcall(fn) end m:Destroy() an:Destroy()
	if esp then U.CartaoFim(cartao) else task.delay(cfg.Fecha-cfg.Pose,function() U.CartaoFim(cartao) end) end
	pronto()
end
return M
