-- DataService: dono do perfil de cada jogador. Carrega ao entrar, salva ao sair e de tempos em tempos.
-- Proteções: trava de sessão (dois servidores nunca salvam o mesmo perfil), só salva o que conseguiu carregar,
-- junta o que foi pescado enquanto carregava e tenta de novo quando o DataStore falha.
local Players=game:GetService("Players") local Run=game:GetService("RunService") local DSS=game:GetService("DataStoreService")
local EC=require(game.ReplicatedStorage.Shared.EconomyConfig)
local D={} local perfis={} local STUDIO=Run:IsStudio()
local NOME=STUDIO and "PerfilStudio_v1" or "Perfil_v1" -- testes no Studio nunca tocam no perfil de verdade
local AUTOSAVE,MINIMO,SESSAO=90,8,200
local store,antigo pcall(function() store=DSS:GetDataStore(NOME) if not STUDIO then antigo=DSS:GetDataStore("Pesca_v1") end end)
local eu=(game.JobId~="" and game.JobId) or "studio"

local function novo() return {Versao=2,Tutorial={Estado="NotStarted"},Quests={P={},Feitas={},Pecas={}},Daily={Dia=0,P={},Feitas={}},Ilhas={Atual="PortoMareBaixa",Descobertas={PortoMareBaixa=true},Rotas={}},Boats={Meus={Boat_01_WoodenSkiff=true},Atual="Boat_01_WoodenSkiff"},Coins=EC.MoedasIniciais,FishingXP=0,Captures=0,SemMitico=0,InventoryFish={},Fishdex={},Records={},Collection={},Equipment={Rod="",Rods={},Bait="Bait_Worm",Baits={Bait_Worm=-1},Items={}},Settings={}} end
D.Novo=novo
local function completa(d)
	-- perfis de antes do tutorial: quem já pescou fica com a vara e pula as etapas
	if (d.Versao or 1)<2 then d.Versao=2 if (d.Captures or 0)>0 then d.Tutorial={Estado="Completed"} else d.Equipment=nil end end
	for k,v in novo() do if d[k]==nil then d[k]=v end end return d end -- campos criados em versões novas
local function deAntigo(a) local d=novo() d.Coins=a.Moedas or 0 d.FishingXP=a.XP or 0 d.Captures=a.Capturas or 0 d.SemMitico=a.SemMitico or 0 if d.Captures>0 then d.Tutorial.Estado="Completed" d.Equipment.Rod="Rod_Bamboo" d.Equipment.Rods.Rod_Bamboo=true end for id,x in a.Dex or {} do d.Fishdex[id]={Captures=x.n or 1,MaxWeight=x.kg or 0,MaxSize=x.m or 0,BestCategory="Normal",Categories={Normal=true},Regions={}} end return d end
-- soma ao perfil salvo o que aconteceu enquanto ele carregava
local function junta(d,x)
	for _,n in {"Coins","FishingXP","Captures","SemMitico"} do d[n]+=x[n] end d.Coins-=EC.MoedasIniciais
	for uid,f in x.InventoryFish do d.InventoryFish[uid]=f end
	for id,b in x.Fishdex do local a=d.Fishdex[id] if not a then d.Fishdex[id]=b else a.Captures+=b.Captures a.MaxWeight=math.max(a.MaxWeight,b.MaxWeight) a.MaxSize=math.max(a.MaxSize,b.MaxSize) for c in b.Categories do a.Categories[c]=true end for c in b.Regions do a.Regions[c]=true end end end
	return d
end
local function placar(pl,d)
	local l=pl:FindFirstChild("leaderstats") if not l then l=Instance.new("Folder") l.Name="leaderstats" l.Parent=pl end
	for n,k in {Moedas="Coins",Capturas="Captures"} do local v=l:FindFirstChild(n) or Instance.new("IntValue") v.Name=n v.Value=d[k] v.Parent=l end
	pl:SetAttribute("Moedas",d.Coins)
end
function D.Perfil(pl) local p=perfis[pl] return p and p.d end
function D.Pronto(pl) local p=perfis[pl] return p~=nil and p.pronto end
-- marca que mudou. urgente: salva assim que o limite do DataStore permitir
function D.Mudou(pl,urgente) local p=perfis[pl] if not p then return end p.sujo=true if urgente then p.urg=true end placar(pl,p.d) end

local function carrega(pl,p)
	local chave="u"..pl.UserId local lido,velho,preso
	for i=1,9 do
		preso=false
		local ok,r=pcall(function() return store:UpdateAsync(chave,function(a)
			a=a or {} local s=a.Sessao if s and s.job~=eu and os.time()-s.t<SESSAO and i<9 then preso=true return nil end
			preso=false a.Sessao={job=eu,t=os.time()} return a end) end)
		if ok and not preso and r then lido=r break end
		if not ok then p.erro=tostring(r) if STUDIO and p.erro:find("403") then break end end
		task.wait(preso and 6 or math.min(2^i,12)) if not perfis[pl] then return false end
	end
	if not lido then return false end
	if not lido.Dados and antigo then local ok,a=pcall(function() return antigo:GetAsync(chave) end) if ok and a then velho=deAntigo(a) elseif not ok then return false end end
	if not perfis[pl] then return false end
	local d=completa(lido.Dados or velho or novo()) p.d=junta(d,p.d) p.salva=true return true
end
local function salva(pl,p,sair)
	if not p.salva or p.salvando then return end p.salvando=true p.sujo=false p.urg=false local perdeu=false
	local ok,err for i=1,sair and 4 or 2 do
		ok,err=pcall(function() store:UpdateAsync("u"..pl.UserId,function(a) if a and a.Sessao and a.Sessao.job~=eu then perdeu=true return nil end return {Dados=p.d,Sessao=not sair and {job=eu,t=os.time()} or nil} end) end)
		if ok then break end task.wait(1.5*i) end
	p.ultimo=os.clock() p.salvando=false if not ok then p.sujo=true warn("[Dados] não salvou",pl.Name,err) end
	if perdeu then p.salva=false warn("[Dados] o perfil abriu em outro servidor; este parou de salvar",pl.Name) end return ok
end
D.AoCarregar=Instance.new("BindableEvent") -- (jogador)
function D.Entrar(pl)
	if perfis[pl] then return end
	local p={d=novo(),salva=false,pronto=false,ultimo=0} perfis[pl]=p placar(pl,p.d)
	if store and carrega(pl,p) then else
		if not perfis[pl] then return end
		if STUDIO then print("[Dados] Studio sem acesso ao DataStore: progresso só na memória deste teste. Para testar o salvamento, ligue Studio Access to API Services em Game Settings > Security.")
		else pl:SetAttribute("DadosFalha",true) task.spawn(function() while perfis[pl]==p and not p.salva do task.wait(25) if perfis[pl]~=p then return end if carrega(pl,p) then pl:SetAttribute("DadosFalha",nil) placar(pl,p.d) D.AoCarregar:Fire(pl) end end end) end
	end
	p.pronto=true pl:SetAttribute("DadosProntos",true) placar(pl,p.d) D.AoCarregar:Fire(pl)
end
function D.Sair(pl) local p=perfis[pl] if not p then return end while p.salvando do task.wait() end salva(pl,p,true) perfis[pl]=nil end
function D.SalvarAgora(pl) local p=perfis[pl] return p and p.salva and salva(pl,p) or false end
task.spawn(function() while true do task.wait(2) for pl,p in perfis do local t=os.clock()-p.ultimo if p.salva and not p.salvando and ((p.urg and t>MINIMO) or t>AUTOSAVE) then task.spawn(salva,pl,p) end end end end)
game:BindToClose(function() local n=0 for pl,p in perfis do n+=1 task.spawn(function() D.Sair(pl) n-=1 end) end local t=0 while n>0 and t<25 do t+=task.wait() end end)
return D
