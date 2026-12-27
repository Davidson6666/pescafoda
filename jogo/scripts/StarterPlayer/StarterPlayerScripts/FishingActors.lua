-- FishingActors: junta corpo, vara e linha de cada pescador. O jogador local é comandado pelo
-- FishingClientController; os outros seguem os atributos que o servidor escreve no personagem.
local Players=game:GetService("Players") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
local Rig=require(RS:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("FisherRig")) local HV=require(script.Parent:WaitForChild("FishingHookView")) local X=require(script.Parent.FishingVFXController)
local C=require(RS.Shared.FishingConfig) local D=require(RS.Shared.FishDatabase) local FA=require(RS.Shared.Modules.FishAnimator) local PM=require(RS.Shared.Modules:WaitForChild("PeixeModelo"))
local M={lista={},Lento=1} local eu=Players.LocalPlayer
local Act={} Act.__index=Act
local function vara(ch) local t=ch:FindFirstChildWhichIsA("Tool") return t and t:GetAttribute("Vara") end
function Act:Estado(e,d)
	self.estado=e d=d or {} local r,h=self.rig,self.hook if not h then return end r.fase=1 local function fx(q,p) if r.rod then r.rod:Evento(q,p) if self.pl==eu and r.rod.fx then X.SomVara(r.rod.fx.n,q) end end end
	if e=="Aiming" then fx("Mira") elseif e=="WaterImpact" then fx("Agua",h.pos) elseif e=="Hooked" then fx("Fisgou",h.pos) elseif e=="Caught" then fx("Pegou") elseif e=="Escaped" and d.tipo~="Escapou" then fx("Rompeu") elseif e=="Idle" or e=="Equipped" or e=="InvalidCast" then fx("Solta") end
	if e=="Aiming" then r.anim="Aim"
	elseif e=="Casting" then r.anim="CastRod" r.puxando=false r.hold=false local k=(self.ck or 0)+1 self.ck=k
		task.delay(C.Lance.Solta,function() if self.ck==k and self.hook==h and self.estado~="Idle" then if r.rod then r.rod:Kick(-7) end fx("Lance") h:Voar(d.o,d.v,d.tempo,d.ponto,d.ok,d.fim) end end)
		task.delay(C.Lance.Solta+0.28,function() if self.ck==k and r.anim=="CastRod" then r.anim="Wait" end end)
	elseif e=="WaterImpact" or e=="WaitingForBite" then r.anim="Wait"
	elseif e=="Nibble" then r.anim="Nibble" h:Beliscar(1) if r.rod then r.rod:Kick(5) end
	elseif e=="Hooked" then h:Afundar(d.lado or 0) r.anim="Nibble" r.tensao=0.7 r:Tranco("lean",120) r:Tranco("gz",-5) if r.rod then r.rod:Kick(12) end
	elseif e=="Fighting" then self.ck=(self.ck or 0)+1 r.tier=d.tier or 1 r.anim="Hookset" h.tier=r.tier h:Lutar(d.modelo,d.metros,self.ch) local k=self.ck task.delay(0.3,function() if self.ck==k and self.estado=="Fighting" then r.anim=Rig.Luta[r.tier] or Rig.Luta[2] end end)
	elseif e=="Escaped" then h:Fugir() r.anim=d.tipo=="Escapou" and "ReelBack" or "LineBreak" r.hold=false r.puxando=false if r.rod and d.tipo~="Escapou" then r.rod:Break() end h:Recolher(0.6) r.tensao=0
	elseif e=="ReelingBack" or e=="InvalidCast" then r.anim="ReelBack" r.hold=false if e=="ReelingBack" then h:Recolher(0.5) end
	elseif e=="Caught" then h:SemSombra() r.tensao=0 r.hold=false r.puxando=false
	else self.ck=(self.ck or 0)+1 r.anim="Hold" r.tensao=0 r.hold=false r.puxando=false r:VaraVisivel(true) h:Visivel(true) if h.modo~="doca" and h.modo~="volta" then h:Recolher(0.35) end if self.peixe then self.peixe:Destroy() self.peixe=nil end end
end
local function novo(pl,ch)
	local a=setmetatable({pl=pl,ch=ch,rig=Rig.new(ch),estado="Idle",con={}},Act) M.lista[ch]=a
	local function troca() local n=vara(ch) a.rig:Vara(n) if n and not a.hook then a.hook=HV.new() a.rig.anim="Hold" elseif not n and a.hook then a.hook:Destroy() a.hook=nil a.estado="Idle" end if n and a.hook then a.hook:Vara(n) end end
	a.con[1]=ch.ChildAdded:Connect(function(c) if c:IsA("Tool") then troca() end end) a.con[2]=ch.ChildRemoved:Connect(function(c) if c:IsA("Tool") then troca() end end) troca()
	a.con[3]=ch.DescendantAdded:Connect(function(d) if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then a.refaz=0.4 end end)
	if pl~=eu then a.con[4]=ch:GetAttributeChangedSignal("PescaEstado"):Connect(function()
		local e=ch:GetAttribute("PescaEstado") local p=ch:GetAttribute("PescaPonto")
		if e=="Casting" and p then a:Estado(e,{o=ch:GetAttribute("PescaOrigem"),v=ch:GetAttribute("PescaVel"),ponto=p,ok=true,tempo=math.max(0.2,(Vector3.new(p.X-ch:GetAttribute("PescaOrigem").X,0,p.Z-ch:GetAttribute("PescaOrigem").Z)).Magnitude/math.max(1,Vector3.new(ch:GetAttribute("PescaVel").X,0,ch:GetAttribute("PescaVel").Z).Magnitude)),fim=function() X.Splash(p,1,10) end})
		elseif e=="Hooked" then X.Splash(p,1.6,16) a:Estado(e)
		elseif e=="Fighting" then a:Estado(e,{tier=ch:GetAttribute("PescaTier")})
		elseif e=="Caught" then a:Estado(e) M.Mostrar(a,ch:GetAttribute("PescaModelo"),ch:GetAttribute("PescaMetros"))
		elseif e=="ProjectileFlight" then return else a:Estado(e) end end) end
	return a
end
-- peixe na mão (outros jogadores veem uma versão simples)
function M.Mostrar(a,modelo,metros)
	local comp=D.NaMao(metros or 0.5,a.ch:GetAttribute("PescaCategoria")) local m=modelo and PM.Criar(modelo,comp,a.ch:GetAttribute("PescaCategoria"),a.ch:GetAttribute("PescaRaridade")) if not m then return end a.pa=FA.new(m) a.pa:Play("Caught")
	m.Parent=X.Pasta a.peixe=m a.rig.comp=comp a.rig.altura=m:GetExtentsSize().Y a.rig.anim="Catch" if comp>=3.2 then a.rig:VaraVisivel(false) end a.hook:Visivel(false)
end
local function liga(pl) local function f(ch) task.spawn(function() if not ch:WaitForChild("HumanoidRootPart",15) then return end pcall(function() if not ch:HasAppearanceLoaded() and pl==eu then pl.CharacterAppearanceLoaded:Wait() end end) if ch.Parent then novo(pl,ch) end end) end pl.CharacterAdded:Connect(f) if pl.Character then f(pl.Character) end
	pl.CharacterRemoving:Connect(function(ch) local a=M.lista[ch] if a then for _,c in a.con do c:Disconnect() end a.rig:Destroy() if a.hook then a.hook:Destroy() end if a.peixe then a.peixe:Destroy() end M.lista[ch]=nil end end) end
Players.PlayerAdded:Connect(liga) for _,p in Players:GetPlayers() do liga(p) end
function M.Eu() return eu.Character and M.lista[eu.Character] end
Run.PreSimulation:Connect(function(dt)
	local c=workspace.CurrentCamera.CFrame.Position
	for ch,a in M.lista do if a.hook then
		if a.refaz then a.refaz-=dt if a.refaz<=0 then a.refaz=nil a.rig:Juntas() end end
		if a.pl==eu or (a.rig.hrp.Position-c).Magnitude<180 then a.rig:PreSim(a.pl==eu and dt*M.Lento or dt) end end end
end)
Run:BindToRenderStep("PescaAtores",Enum.RenderPriority.Camera.Value+8,function(dt0)
	for ch,a in M.lista do local dt=a.pl==eu and dt0*M.Lento or dt0 local h,r=a.hook,a.rig if h and r.hrp.Parent then
		if a.pl~=eu then r.tensao=(ch:GetAttribute("PescaTensao") or 0)/100 r.hold=ch:GetAttribute("PescaHold")==true and a.estado=="Fighting" r.puxando=ch:GetAttribute("PescaPuxa")==true and a.estado=="Fighting" r.lado=ch:GetAttribute("PescaLado") or 0 h.prog=ch:GetAttribute("PescaProg") or 0 h.ladoAlvo=r.lado h.pux=r.puxando end
		local lut=a.estado=="Fighting" h.tensao=(lut or a.estado=="Hooked") and r.tensao or 0 h.centro=r.hrp.Position
		local tip=r:Tip() if not tip then continue end
		local f=h.modo~="doca" and Vector3.new(h.pos.X-r.hrp.Position.X,0,h.pos.Z-r.hrp.Position.Z) or r.hrp.CFrame.LookVector f=f.Magnitude>0.1 and f.Unit or Vector3.zAxis
		h:Step(dt,tip,f) r.alvo=(h.modo=="agua" or h.modo=="fundo" or h.modo=="luta" or h.modo=="voo") and h.pos or nil
		local fo=r.curva or (lut and 0.18+r.tensao*0.85) or (a.estado=="Hooked" and 0.75) or (h.modo=="agua" and 0.12) or (h.modo=="voo" and 0.1) or (r.anim=="Aim" and -0.12-(r.forca or 0)*0.2) or 0.05
		r:Render(dt,h.pos,fo)
		if a.peixe then if a.pa and a.pl~=eu then a.pa:Step(dt) end local rf=r.hrp.CFrame.Rotation a.peixe:PivotTo((r:Pegada()).Rotation*CFrame.Angles(0,-math.pi/2,0)+r:Pegada().Position) end
	end end
end)
return M
