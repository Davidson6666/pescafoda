-- FishingService: máquina de estados da pesca. O cliente só pede; quem decide é aqui.
local Players=game:GetService("Players") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
local C=require(RS.Shared.FishingConfig) local FS=require(RS.Shared.Modules.FightSim) local P=require(RS.Shared.RarityPresentationConfig) local D=require(RS.Shared.FishDatabase)
local A=require(script.Parent.AntiExploitFishingService) local CV=require(script.Parent.CastValidator) local Roll=require(script.Parent.FishRollService) local Rew=require(script.Parent.RewardService)
local TU=require(script.Parent.TutorialService) local EQ=require(script.Parent.EquipmentService) local TC=require(RS.Shared.TutorialConfig).Pesca local R=RS.Remotes local STUDIO=Run:IsStudio()
local ses={} local rng=Random.new()
local TRAVA={Casting=true,ProjectileFlight=true,InvalidCast=true,WaterImpact=true,WaitingForBite=true,Nibble=true,Hooked=true,Fighting=true,Caught=true,Escaped=true,ReelingBack=true}

local function estado(pl,s,e)
	s.estado=e s.desde=os.clock()
	local ch=pl.Character if not ch then return end
	ch:SetAttribute("PescaEstado",e)
	local h=ch:FindFirstChildOfClass("Humanoid") if not h then return end
	if TRAVA[e] and not s.trava then s.trava={h=h,w=h.WalkSpeed,j=h.JumpPower,k=h.JumpHeight} h.WalkSpeed=0 h.JumpPower=0 h.JumpHeight=0
	elseif not TRAVA[e] and s.trava then local t=s.trava s.trava=nil if t.h.Parent then t.h.WalkSpeed=t.w t.h.JumpPower=t.j t.h.JumpHeight=t.k end end
end
local function vivo(pl,s,tok) return ses[pl]==s and s.token==tok end
local function livre(pl,s) local t=CV.Vara(pl.Character) estado(pl,s,t and "Equipped" or "Idle") end
local function esfria(pl,s,t) local tok=s.token estado(pl,s,"Cooldown") task.delay(t,function() if vivo(pl,s,tok) then livre(pl,s) end end) end
-- cancela tudo (guardou a vara, morreu, barco foi embora)
local function cancela(pl,s,motivo)
	if s.estado=="Idle" or s.estado=="Equipped" then return end
	s.token+=1 s.sim=nil s.peixe=nil R.FishingEvent:FireClient(pl,"Cancel",s.token,{motivo=motivo}) livre(pl,s)
end
local function falha(pl,s,motivo)
	local tok=s.token local xp=C.XPConsolo[motivo] or 0 local f=s.peixe s.sim=nil s.peixe=nil
	estado(pl,s,"Escaped") if s.ensino then TU.Passo(pl,"FishingIntro_Cast") end Rew.Consolo(pl,xp)
	R.FishingOutcome:FireClient(pl,{token=tok,tipo=motivo,xp=xp,forca=s.forca})
	task.delay(1.15,function() if vivo(pl,s,tok) then esfria(pl,s,C.Lance.Cooldown) end end)
end
-- capacidade do barco em que o pescador está; nil = em terra ou no píer
local pb=RaycastParams.new() pb.FilterType=Enum.RaycastFilterType.Exclude
local function embarcado(ch) local h=ch:FindFirstChildOfClass("Humanoid") local r=ch:FindFirstChild("HumanoidRootPart") local p=h and h.SeatPart if not p and r then pb.FilterDescendantsInstances={ch} local q=workspace:Raycast(r.Position,Vector3.new(0,-7,0),pb) p=q and q.Instance end while p and p~=workspace do if p:HasTag("BarcoPilotavel") then return p:GetAttribute("Capacidade") or 0 end p=p.Parent end return nil end
local function captura(pl,s)
	local tok=s.token local f=s.peixe s.sim=nil s.peixe=nil
	-- recompensa registrada antes de o cliente mostrar qualquer coisa
	local r=Rew.Conceder(pl,f,s.mar) local e=f.especie local nivel=P.Nivel(e.Luta.PresentationTier,f.categoria) if e.Mitico then Rew.GuardaSorte(pl,0) end
	local ch=pl.Character if ch then ch:SetAttribute("PescaModelo",e.Modelo) ch:SetAttribute("PescaMetros",f.metros) ch:SetAttribute("PescaCategoria",f.categoria) ch:SetAttribute("PescaRaridade",e.Raridade) ch:SetAttribute("PescaTier",nivel) end
	estado(pl,s,"Caught")
	R.FishingOutcome:FireClient(pl,{token=tok,tipo="Capturado",id=f.id,nome=e.Nome,modelo=e.Modelo,raridade=e.Raridade,categoria=f.categoria,metros=f.metros,kg=f.kg,valor=f.valor,xp=f.xp,novo=r.novo,recorde=r.recorde,recPeso=r.recPeso,recTamanho=r.recTamanho,uid=r.uid,protegido=r.protegido,anterior=r.anterior,nivel=nivel,tema=e.Tema,epiteto=e.Epiteto,chance=e.Mitico and "1 EM "..tostring(e.Mitico.Chance):reverse():gsub("(%d%d%d)","%1."):reverse():gsub("^%.","") or nil})
	if nivel<6 and (r.novo or r.recPeso) then task.spawn(Rew.Recorde,pl,f) end
	if nivel>=6 then s.palco=true s.temaP={tema=e.Tema,modelo=e.Modelo,nome=e.Nome} task.spawn(function() local g=Rew.Recorde(pl,f) if g and ses[pl]==s then R.FishingEvent:FireClient(pl,"Recorde",tok,g) if g.global then for _,o in Players:GetPlayers() do if o~=pl then R.FishingEvent:FireClient(o,"Aviso",0,{quem=pl.DisplayName,nome=e.Nome,raridade=e.Raridade,kg=f.kg,global=true}) end end end end end) end
	if P.Tier[nivel].Aviso then for _,o in Players:GetPlayers() do if o~=pl then R.FishingEvent:FireClient(o,"Aviso",0,{quem=pl.DisplayName,nome=e.Nome,raridade=e.Raridade,kg=f.kg}) end end end
	s.podeSair=os.clock()+P.Tier[nivel].Travado
	task.delay(P.Tier[nivel].Limite or P.Tier[nivel].Travado+8,function() if vivo(pl,s,tok) and s.estado=="Caught" then esfria(pl,s,C.Lance.Cooldown) end end)
end
local function mordida(pl,s,tok)
	if s.ensino then -- primeiro peixe: sempre igual e sem pressa. Perdeu a fisgada, ele morde de novo
		for _=1,TC.Tentativas do
			for i=1,TC.Beliscadas do estado(pl,s,"Nibble") R.FishingEvent:FireClient(pl,"Nibble",tok,{n=i}) task.wait(TC.Intervalo) if not vivo(pl,s,tok) then return end end
			estado(pl,s,"WaitingForBite") task.wait(TC.Antes) if not vivo(pl,s,tok) then return end
			estado(pl,s,"Hooked") s.fisgou=os.clock() R.FishingEvent:FireClient(pl,"Hooked",tok,{janela=TC.Apresentacao+TC.Janela,forca=0.4,lado=0,nivel=1,ensino=true})
			task.wait(TC.Apresentacao+TC.Janela+math.min(pl:GetNetworkPing()*2,C.Fisgada.FolgaPing)+0.1) if not vivo(pl,s,tok) or s.estado~="Hooked" then return end
			estado(pl,s,"WaitingForBite") R.FishingEvent:FireClient(pl,"Quase",tok,{}) task.wait(1.6) if not vivo(pl,s,tok) then return end
		end falha(pl,s,"Escapou") return
	end
	local f=s.peixe local p=f.especie.Luta
	for i=1,rng:NextInteger(C.Espera.Beliscadas[1],C.Espera.Beliscadas[2]) do
		estado(pl,s,"Nibble") R.FishingEvent:FireClient(pl,"Nibble",tok,{n=i}) task.wait(rng:NextNumber(0.55,0.95)) if not vivo(pl,s,tok) then return end
	end
	estado(pl,s,"WaitingForBite") task.wait(rng:NextNumber(C.Espera.MinDepoisDaBeliscada,C.Espera.MaxDepoisDaBeliscada)) if not vivo(pl,s,tok) then return end
	estado(pl,s,"Hooked") s.fisgou=os.clock()
	local jan=math.max(p.Janela or C.Fisgada.Total,C.Fisgada.Perfeita+0.3)
	R.FishingEvent:FireClient(pl,"Hooked",tok,{janela=jan,forca=p.PullStrength,lado=rng:NextNumber(-1,1),nivel=p.PresentationTier})
	task.wait(jan+math.min(pl:GetNetworkPing()*2,C.Fisgada.FolgaPing)+0.1)
	if vivo(pl,s,tok) and s.estado=="Hooked" then falha(pl,s,"Escapou") end
end

R.RequestCast.OnServerEvent:Connect(function(pl,dir,forca,pos)
	local s=ses[pl] if not s or not A.Pode(pl,"Lance") then return end
	if s.estado~="Idle" and s.estado~="Equipped" then R.CastResult:FireClient(pl,{negado=true}) return end
	if Rew.Cheia(pl) then R.CastResult:FireClient(pl,{negado=true,motivo="cheia"}) livre(pl,s) return end
	local v=CV.Validar(pl,dir,forca,pos) if not v then R.CastResult:FireClient(pl,{negado=true}) livre(pl,s) return end
	s.ensino=not s.teste and TU.EmPesca(pl) s.mar=v.zona and v.zona:GetAttribute("Mar")
	s.token+=1 local tok=s.token s.ponto=v.ponto s.forca=v.vara:GetAttribute("Forca") or 0 s.hold=false
	local ch=pl.Character ch:SetAttribute("PescaPonto",v.ponto) ch:SetAttribute("PescaOrigem",v.o) ch:SetAttribute("PescaVel",v.v) ch:SetAttribute("PescaTensao",0)
	estado(pl,s,"Casting")
	R.CastResult:FireClient(pl,{token=tok,ok=v.ok,motivo=v.motivo,ponto=v.ponto,tempo=v.tempo,o=v.o,v=v.v,dir=v.dir})
	task.wait(C.Lance.Solta) if not vivo(pl,s,tok) then return end estado(pl,s,"ProjectileFlight")
	task.wait(v.tempo) if not vivo(pl,s,tok) then return end
	if not v.ok then
		estado(pl,s,"InvalidCast") task.wait(0.2) if not vivo(pl,s,tok) then return end
		estado(pl,s,"ReelingBack") task.wait(0.55) if vivo(pl,s,tok) then esfria(pl,s,C.Lance.CooldownInvalido) end return
	end
	estado(pl,s,"WaterImpact") task.wait(0.5) if not vivo(pl,s,tok) then return end
	estado(pl,s,"WaitingForBite") if s.ensino then TU.Passo(pl,"FishingIntro_Hook") end
	local forc=s.teste or TU.Forcado(pl)
	local sorte=not forc and Rew.Sorte(pl) or nil
	s.peixe=Roll.Sortear({ajuda=Rew.Ajuda(pl),sorte=sorte,barco=embarcado(ch),mar=v.zona:GetAttribute("Mar"),tipo=v.zona:GetAttribute("Tipo"),prof=v.prof,forca=s.forca,isca=ch:GetAttribute("Isca")},forc) if sorte then Rew.GuardaSorte(pl,sorte.n) end
	if not s.peixe then falha(pl,s,"Escapou") return end EQ.UsarIsca(pl)
	task.wait(forc and rng:NextNumber(1.2,2) or rng:NextNumber(C.Espera.Min,C.Espera.Max)) if not vivo(pl,s,tok) then return end
	mordida(pl,s,tok)
end)

R.FishingInput.OnServerEvent:Connect(function(pl,tipo,tok,x)
	local s=ses[pl] if not s or not A.Pode(pl,"Entrada") then return end
	if tipo=="Teste" then if STUDIO and typeof(x)=="string" and x:sub(1,4)=="tam:" then workspace:SetAttribute("TesteRazao",tonumber(x:sub(5))) return end if STUDIO then s.teste=(typeof(x)=="string" and D.Especies[x]) and x or nil end return end
	if tok~=s.token then return end
	if tipo=="Hold" then s.hold=x==true if s.sim then s.sim.hold=s.hold end
	elseif tipo=="Hook" and s.estado=="Hooked" then
		local reac=os.clock()-s.fisgou-pl:GetNetworkPing()*2 local perf=reac<=C.Fisgada.Perfeita+0.06
		local f=s.peixe local p=f.especie.Luta local sem=rng:NextInteger(1,2^30)
		local o={semente=sem,forca=s.forca,tamanho=f.razao,bonus=perf and C.Fisgada.BonusPerfeita or C.Fisgada.Bonus} if s.ensino then p=TC.Luta o.tamanho=1 perf=false TU.Passo(pl,"FishingIntro_Fight") end
		s.sim=FS.new(p,o) s.hold=true s.sim.hold=true s.env=0 estado(pl,s,"Fighting")
		pl.Character:SetAttribute("PescaTier",p.PresentationTier)
		-- a espécie vai só como silhueta: nome, peso e raridade ficam no servidor até a captura
		R.StartFishingFight:FireClient(pl,{token=tok,p=p,o=o,perfeita=perf,silhueta=f.especie.Modelo,metros=f.metros})
	elseif tipo=="Cancel" and (s.estado=="WaitingForBite" or s.estado=="Nibble") then
		s.token+=1 local t=s.token s.peixe=nil estado(pl,s,"ReelingBack") R.FishingEvent:FireClient(pl,"Reel",t,{})
		task.wait(0.55) if vivo(pl,s,t) then esfria(pl,s,C.Lance.Cooldown) end
	elseif tipo=="Palco" and s.estado=="Caught" and s.palco then
		-- o cliente escolhe onde há mar aberto; o servidor só confere a distância e avisa quem está perto
		s.palco=nil local ch=pl.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") if not r or not A.Vec(x) or (x-r.Position).Magnitude>95 then return end
		local m=Vector3.new(x.X,0,x.Z) for _,o in Players:GetPlayers() do local h=o~=pl and o.Character and o.Character:FindFirstChild("HumanoidRootPart") if h and (h.Position-m).Magnitude<320 then R.FishingEvent:FireClient(o,"MiticoPerto",0,{centro=m,origem=r.Position,tema=s.temaP.tema,modelo=s.temaP.modelo}) end end
		for _,b in game:GetService("CollectionService"):GetTagged("BarcoPilotavel") do local rb=b:FindFirstChild("Boat_Root") if rb and (rb.Position-m).Magnitude<200 then b:SetAttribute("Agito",workspace:GetServerTimeNow()) end end
	elseif tipo=="Done" and s.estado=="Caught" and os.clock()>=(s.podeSair or 0)-0.6 then esfria(pl,s,0.15) end
end)

Run.Heartbeat:Connect(function(dt)
	for pl,s in ses do
		local ch=pl.Character
		if s.sim then
			local m=s.sim m:Step(dt) s.env-=dt
			if s.env<=0 or m.fim then s.env=C.Luta.Envio R.UpdateFightState:FireClient(pl,s.token,m.t,m.tensao,m.vel,m.prog,m.fase,m.puxando,m.lado)
				if ch then ch:SetAttribute("PescaTensao",math.floor(m.tensao)) ch:SetAttribute("PescaPuxa",m.puxando) ch:SetAttribute("PescaHold",m.hold) ch:SetAttribute("PescaLado",math.floor(m.lado*20)/20) ch:SetAttribute("PescaProg",math.floor(m.prog)) end end
			if m.fim=="Capturado" then captura(pl,s) elseif m.fim then falha(pl,s,m.fim) end
		end
		if TRAVA[s.estado] and s.estado~="Caught" and ch then
			local r=ch:FindFirstChild("HumanoidRootPart") if r and s.ponto and (r.Position-s.ponto).Magnitude>C.Lance.LinhaMax then cancela(pl,s,"longe") end
		end
	end
end)

local function personagem(pl,ch)
	local s=ses[pl] if not s then return end s.trava=nil s.token+=1 s.sim=nil s.peixe=nil estado(pl,s,"Idle")
	ch.ChildAdded:Connect(function(t) if t:IsA("Tool") and t:GetAttribute("Vara") and s.estado=="Idle" then ch:SetAttribute("PescaVara",t:GetAttribute("Vara")) estado(pl,s,"Equipped") end end)
	ch.ChildRemoved:Connect(function(t) if t:IsA("Tool") and t:GetAttribute("Vara") then cancela(pl,s,"guardou") if not CV.Vara(ch) then estado(pl,s,"Idle") end end end)
	local h=ch:WaitForChild("Humanoid",10) if h then h.Died:Connect(function() cancela(pl,s,"morreu") end) end
end
local function entra(pl) if ses[pl] then return end ses[pl]={estado="Idle",token=0} pl.CharacterAdded:Connect(function(c) personagem(pl,c) end) if pl.Character then task.spawn(personagem,pl,pl.Character) end Rew.Entrar(pl) end
Players.PlayerAdded:Connect(entra) for _,p in Players:GetPlayers() do task.spawn(entra,p) end
Players.PlayerRemoving:Connect(function(pl) ses[pl]=nil Rew.Sair(pl) end)
