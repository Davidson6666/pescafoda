-- Layout: posiciona construções, objetos, vegetação, espuma e zonas em Workspace.World.
-- Só roda no modo de edição: require(game.ServerStorage.WorldBuilder.Layout:Clone()).run()
-- Todos os modelos têm a frente em +Z e o pivô na base.
local CS=game:GetService("CollectionService")
local A=game.ServerStorage.Assets
local G=require(script.Parent and script.Parent:FindFirstChild("TerrainGen") or game.ServerStorage.WorldBuilder.TerrainGen)
local V,C3=Vector3.new,Color3.fromRGB
local L={}
local ES="rbxassetid://84667111166323"
local function fold(p,n) local f=p:FindFirstChild(n) or Instance.new("Folder") f.Name=n f.Parent=p return f end
local lib={}
local function index() for _,d in A:GetDescendants() do if (d:IsA("Model") or d:IsA("MeshPart")) and not d.Parent:IsA("Model") then lib[d.Name]=d end end end
local function yawTo(dx,dz) return math.atan2(dx,dz) end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local function ground(x,z) local r=workspace:Raycast(V(x,220,z),V(0,-400,0),rp) if r then return r.Position.Y,r.Normal,r.Material end return -60,V(0,1,0),Enum.Material.Sand end
L.ground=ground
local taken={} -- círculos ocupados: x,z,r
local function put(parent,name,x,z,yaw,y,scale,tag,tilt)
	local src=assert(lib[name],name)
	local c=src:Clone()
	if scale and scale~=1 then
		if c:IsA("Model") then c:ScaleTo(scale) else local off=c.PivotOffset c.Size*=scale c.PivotOffset=CFrame.new(off.Position*scale) end
	end
	y=y or ground(x,z)
	c:PivotTo(CFrame.new(x,y,z)*CFrame.Angles(0,yaw or 0,0)*(tilt or CFrame.identity))
	c.Parent=parent
	if tag then CS:AddTag(c,tag) end
	if name:match("^Palma") then CS:AddTag(c,"Palmeira") end
	return c
end
L.put=put
local function part(parent,name,size,cf,color,mat,tr,col)
	local p=Instance.new("Part") p.Name=name p.Size=size p.CFrame=cf p.Color=color or C3(255,255,255) p.Material=mat or Enum.Material.SmoothPlastic
	p.Transparency=tr or 0 p.Anchored=true p.CanCollide=col or false p.CanTouch=false p.CanQuery=col or false p.CastShadow=(tr or 0)<0.5 p.Parent=parent return p
end
local function build(parent,name,x,z,tx,tz,y,scale)
	local c=put(parent,name,x,z,yawTo(tx-x,tz-z),y,scale)
	local _,s if c:IsA("Model") then _,s=c:GetBoundingBox() else s=c.Size end
	taken[#taken+1]={x,z,math.max(s.X,s.Z)/2+3}
	local lz=c:FindFirstChild("Luz") if lz then CS:AddTag(lz,"LuzNoturna") end
	return c
end
local function found(parent,x,z,w,d,yaw,y) -- fundação de pedra para terreno inclinado
	part(parent,"Fundacao",V(w,14,d),CFrame.new(x,y-7+0.05,z)*CFrame.Angles(0,yaw,0),C3(196,186,164),Enum.Material.Slate,0,true)
end
local function lamps(parent,list) for _,l in list do build(parent,"Poste",l[1],l[2],l[3] or l[1],l[4] or l[2]-1) taken[#taken][3]=2 end end

function L.porto(W)
	local I=fold(fold(W,"Islands"),"PortoMareBaixa") I:ClearAllChildren()
	local B,P=fold(I,"Construcoes"),fold(I,"Objetos")
	build(B,"Podio",48,0,200,0,9)
	build(B,"Museu",-22,0,200,0,9)
	build(B,"Mercado",128,-46,128,0,9)
	build(B,"LojaVaras",128,44,128,0,9)
	build(B,"Sobrado",80,-50,80,0,9) build(B,"Sobrado",176,44,176,0,9)
	build(B,"Casa_A",84,50,84,0,9) build(B,"Casa_B",176,-44,176,0,9)
	build(B,"Casa_C",20,54,20,0,9) build(B,"Casa_A",20,-54,20,0,9)
	for _,h in {{"Casa_B",-86,58,-95,30},{"Casa_C",-128,34,-100,25},{"Casa_A",-152,-34,-138,-12},{"Casa_C",-100,-34,-120,8}} do
		local y=ground(h[2],h[3])+1.2 local c=build(B,h[1],h[2],h[3],h[4],h[5],y) found(B,h[2],h[3],19,18,yawTo(h[4]-h[2],h[5]-h[3]),y)
	end
	local ye=4.4 build(B,"Estaleiro",208,124,300,190,ye)
	build(B,"Farol",168,-186,100,-186,ground(168,-186)-1)
	taken[#taken+1]={-42,-44,17} taken[#taken+1]={-18,-44,17} taken[#taken+1]={147,30,9} taken[#taken+1]={128,-22,12} taken[#taken+1]={132,22,14}
	-- píer principal: aponta para o Recife Solar (leste)
	local pier=fold(I,"PierPrincipal")
	for i=0,8 do put(pier,"Pier_Trecho",222+i*16,0,0,6.2) end
	put(pier,"Pier_Ponta",371,0,0,6.2)
	part(pier,"Rampa",V(18,1,9.6),CFrame.new(209,7.5,0)*CFrame.Angles(0,0,math.rad(-9)),C3(196,152,104),Enum.Material.WoodPlanks,0,true)
	put(pier,"Pier_Escada",352,-5,0,6.2,1).PivotOffset=lib.Pier_Escada.PivotOffset
	taken[#taken+1]={300,0,20} 
	for i,x in {232,264,296,328,360} do build(pier,"Poste",x,(i%2==0) and 4.4 or -4.4,x,0,6.3) end
	for _,o in {{"Barril",362,8.5},{"Barril",365,9.4},{"Caixote",381,-8,0.4},{"CaixaPeixe_A",376,-8.6},{"Corda",381,8.4},{"CaixaPeixe_B",240,3},{"Corda",280,-3.4}} do put(pier,o[1],o[2],o[3],o[4] or 0,6.4) end
	put(pier,"Banco",366,0,math.pi/2,6.4)
	-- marina pessoal (reservada) ao sul
	local mar=fold(I,"MarinaPessoal")
	for i=0,3 do put(mar,"Pier_Trecho",20,258+i*16,math.pi/2,4.6) end
	for i=-1,1,2 do put(mar,"Pier_Trecho",20+i*13,300,0,4.6) end
	put(mar,"Placa",30,236,math.pi) taken[#taken+1]={20,250,16}
	-- objetos espalhados na vila
	lamps(P,{{64,-9,64,0},{64,9,64,0},{100,-9,100,0},{100,9,100,0},{148,-9,148,0},{148,9,148,0},{196,-9,196,0},{196,9,196,0},{4,-14,4,0},{4,14,4,0},{-92,20,-95,30},{98,-94,95,-88},{112,-158,112,-150},{150,84,140,86},{30,128,35,130}})
	for _,o in {{"Banco",66,-14,0},{"Banco",66,14,math.pi},{"Banco",36,-16,0},{"Banco",36,16,math.pi},{"VasoPlanta",106,30},{"VasoPlanta",150,30},{"VasoPlanta",2,-20},{"VasoPlanta",2,20},
		{"Barril",146,-34},{"Barril",148,-31.5},{"Caixote",108,-32,0.3},{"CaixaPeixe_B",105,-35,0.8},{"CaixaPeixe_A",149,-38,0.2},{"Placa",194,16,-math.pi/2},{"Placa",52,66,0.6},{"Ancora",200,-18,-0.6},{"RedeSecando",214,60,-1.2},{"RedeSecando",222,-52,-1.9},
		{"ArmadilhaCaranguejo",224,40,0.4},{"ArmadilhaCaranguejo",226,44,1.1},{"Caixote",190,98,0.2},{"Barril",187,103},{"Corda",232,24}} do put(P,o[1],o[2],o[3],o[4]) taken[#taken+1]={o[2],o[3],3} end
	for i=0,3 do for _,z in {-9.5,9.5} do put(P,"Bandeirinhas",84+i*32,z,0,17.5) end end
	-- Praia do Casco: casco velho, pesca inicial
	local pc=fold(I,"PraiaDoCasco")
	put(pc,"Naufragio_Popa",-140,214,2.4,ground(-140,214)-1.5,0.8) taken[#taken+1]={-140,214,20}
	for _,o in {{"RedeSecando",-96,212,0.4},{"Barril",-116,206},{"MadeiraFlutuante_A",-82,226,0.7},{"MadeiraFlutuante_B",-168,205,2},{"ArmadilhaCaranguejo",-108,216,0.5},{"Placa",-66,204,2.6},{"Ancora",-124,226,1}} do put(pc,o[1],o[2],o[3],o[4]) taken[#taken+1]={o[2],o[3],4} end
	-- Caverna da Maré: entrada fechada por pedras e grade, com luz escapando de dentro
	local cv=fold(I,"CavernaDaMare")
	for _,r in {{"Rochedo_C",-286,-236,0.4,-9,1},{"Rochedo_A",-252,-272,1.2,-7,1.1},{"Rochedo_C",-246,-284,2.2,-10,0.8},{"Rochedo_A",-300,-252,2,-8,0.8}} do put(cv,r[1],r[2],r[3],r[4],r[5],r[6]) end
	local gate=Instance.new("Model") gate.Name="Grade" gate.Parent=cv
	local cf=CFrame.lookAt(V(-238,5,-222),V(-215,5,-195))
	for i=-7,7 do part(gate,"Viga",V(1.3,30,1.3),cf*CFrame.new(i*2.4,0,0),C3(92,58,40),Enum.Material.Wood,0,true) end
	for _,y in {-2,5,12} do part(gate,"Travessa",V(38,1.6,1.8),cf*CFrame.new(0,y,-0.6),C3(74,46,34),Enum.Material.Wood,0,true) end
	CS:AddTag(gate,"AreaBloqueada") gate:SetAttribute("Requisito","Missao_VelhaMara")
	for i,p in {V(-196,-1,-176),V(-172,0,-160),V(-186,6,-132)} do local c=part(cv,"Cristal",V(3,7,3),CFrame.new(p)*CFrame.Angles(0.3*i,i,0.4),C3(70,240,210),Enum.Material.Neon,0) local l=Instance.new("PointLight") l.Color=c.Color l.Range=34 l.Brightness=2.2 l.Parent=c end
	-- Recifes Rasos: rochas aparentes e boia
	local rr=fold(fold(W,"Landmarks"),"RecifesRasos") rr:ClearAllChildren()
	for _,r in {{"Rochedo_A",372,300,0,-7,0.7},{"Rochedo_C",300,372,1,-8,0.6},{"PedraMusgo_B",330,310,2,-4,1.6},{"Rochedo_A",268,340,2.2,-7,0.55}} do put(rr,r[1],r[2],r[3],r[4],r[5],r[6]) end
	return "porto"
end

function L.coralina(W)
	local I=fold(fold(W,"Islands"),"IlhaCoralina") I:ClearAllChildren()
	local B,P=fold(I,"Construcoes"),fold(I,"Objetos")
	build(B,"LojaEquipamentos",1880,-10,1880,20,9) build(B,"LojaIscasTropicais",1930,-14,1930,20,9)
	build(B,"CabanaTropical_A",1836,52,1880,30,8.2) build(B,"CabanaTropical_B",1884,58,1884,20,8.2) build(B,"CabanaTropical_C",1968,56,1955,20,8.2)
	build(B,"CabanaTropical_A",2020,58,2005,20,8.2) build(B,"CabanaTropical_B",2014,-22,2005,20,8.2) build(B,"CabanaTropical_C",1820,-18,1845,20,8.2)
	build(B,"Reparo",1745,62,1690,80,ground(1745,62)+0.3) build(B,"Mirante",1886,-150,1905,-150,(ground(1886,-150)))
	local pier=fold(I,"PortoDeChegada") -- a oeste: recebe quem vem do Mar da Vila
	for i=0,6 do put(pier,"Pier_Trecho",1692-i*16,20,0,6) end
	put(pier,"Pier_Ponta",1576,20,0,6)
	part(pier,"Rampa",V(22,1,9.6),CFrame.new(1710,7.2,20)*CFrame.Angles(0,0,math.rad(7)),C3(196,152,104),Enum.Material.WoodPlanks,0,true)
	for i,x in {1580,1612,1644,1676} do build(pier,"Poste",x,(i%2==0) and 24.4 or 15.6,x,20,6.1) end
	for _,o in {{"Barril",1570,12},{"CaixaPeixe_B",1568,27},{"Corda",1584,28}} do put(pier,o[1],o[2],o[3],0,6.2) end
	lamps(P,{{1760,11,1760,20},{1810,29,1810,20},{1860,11,1860,20},{1905,29,1905,20},{1950,11,1950,20},{1995,29,1995,20},{2050,11,2050,20},{1966,-80,1960,-80},{1933,150,1925,150}})
	for _,o in {{"Placa",1728,32,math.pi/2},{"Placa",1950,30,0.4},{"Banco",1908,34,math.pi},{"Banco",1940,34,math.pi},{"VasoPlanta",1866,8},{"VasoPlanta",1896,8},{"VasoPlanta",1916,6},{"VasoPlanta",1946,6},{"RedeSecando",1722,96,-1.2},{"Barril",1766,48},{"Caixote",1764,52,0.4},{"ArmadilhaCaranguejo",1716,60,0.8},{"Ancora",1758,86,0.6}} do put(P,o[1],o[2],o[3],o[4]) taken[#taken+1]={o[2],o[3],3} end
	for i=0,4 do for _,z in {12,28} do put(P,"Bandeirinhas",1790+i*42,z,0,17) end end
	local LM=fold(W,"Landmarks")
	-- Naufrágio Dourado
	local n=fold(LM,"NaufragioDourado") n:ClearAllChildren()
	put(n,"Naufragio_Proa",2350,-292,2.2,-9.5,1.15) put(n,"Naufragio_Popa",2306,-318,2.7,-9,1.15) put(n,"BauTesouro",2330,-276,0.6,-8.4,1.3) put(n,"BauTesouro",2368,-326,2.6,-9.4)
	for i=1,7 do local a=i*0.9+0.3 local r=78+((i*37)%26) put(n,({"Rochedo_A","Rochedo_C","Rochedo_B"})[i%3+1],2332+math.cos(a)*r,-302+math.sin(a)*r,a*2,-11,0.55+0.07*(i%4)) end
	-- Santuário da Raia
	local s=fold(LM,"SantuarioDaRaia") s:ClearAllChildren()
	for i=0,8 do local a=i/9*math.pi*2 local x,z=2050+math.cos(a)*62,-840+math.sin(a)*62 local c=put(s,"Menir_"..({"A","B","C"})[i%3+1],x,z,yawTo(2050-x,-840-z),-4,1.1) CS:AddTag(c.Luz,"RunaSantuario") end
	put(s,"ArcoRocha",2050,-748,0,-5,1.15)
	-- Caverna Azul
	local ca=fold(LM,"CavernaAzul") ca:ClearAllChildren()
	for i=1,9 do local a=i*0.72 local p=V(1540+math.cos(a)*27,-3+(i%3)*4,-428+math.sin(a)*25) local c=part(ca,"Cristal",V(2.4+i%2,6+i%4*1.5,2.4+i%2),CFrame.new(p)*CFrame.Angles(math.sin(i)*0.6,i,math.cos(i)*0.6),(i%3==0) and C3(170,110,255) or C3(60,210,255),Enum.Material.Neon,0) if i%3==1 then local l=Instance.new("PointLight") l.Color=c.Color l.Range=46 l.Brightness=2.6 l.Parent=c end end
	for _,r in {{"Rochedo_C",1572,-318,0.3,-9,0.8},{"Rochedo_C",1510,-322,1.7,-9,0.75}} do put(ca,r[1],r[2],r[3],r[4],r[5],r[6]) end
	return "coralina"
end

-- Horizonte: destinos futuros. Persistentes (não somem com streaming) e sem colisão.
function L.horizonte(W)
	local h=fold(W,"Landmarks"):FindFirstChild("Horizonte") if h then h:Destroy() end
	h=Instance.new("Model") h.Name="Horizonte" h.ModelStreamingMode=Enum.ModelStreamingMode.Persistent h.Parent=fold(W,"Landmarks")
	for _,o in {{"Horizonte_Glacial",300,-2900,0},{"Horizonte_Vulcao",500,2900,2.6},{"Horizonte_Mangue",-2500,100,1.4}} do
		local c=put(h,o[1],o[2],o[3],o[4],-4,1.35) for _,d in c:IsA("Model") and c:GetChildren() or {c} do if d:IsA("BasePart") then d.CanCollide=false d.CanQuery=false d.CastShadow=false end end
	end
end

function L.oceano(W)
	local o=W:FindFirstChild("Ocean") if o then o:Destroy() end
	o=Instance.new("Folder") o.Name="Ocean" o.Parent=W
	local s=Instance.new("Model") s.Name="Superficie" s.ModelStreamingMode=Enum.ModelStreamingMode.Persistent s.Parent=o
	for _,d in game.ServerStorage._raw.Oceano:GetDescendants() do if d:IsA("MeshPart") then
		local n=d.Name:match("(%d%d)$") local i,j=tonumber(n:sub(1,1)),tonumber(n:sub(2,2))
		local p=d:Clone() p.Name="Oceano_"..n p.CFrame=CFrame.new(i*1920,0.42,-624+j*1056)*CFrame.Angles(0,math.pi,0)
		p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Material=Enum.Material.SmoothPlastic p.Transparency=0.02 p.Size=V(1921.2,p.Size.Y,1057.2) p.Parent=s
	end end
	-- anel de mar profundo até o horizonte (some na névoa); poucas peças grandes
	local ring=Instance.new("Model") ring.Name="MarDistante" ring.ModelStreamingMode=Enum.ModelStreamingMode.Persistent ring.Parent=o
	local function sheet(x0,x1,z0,z1,y,tr)
		local nx,nz=math.ceil((x1-x0)/2000),math.ceil((z1-z0)/2000) local w,d=(x1-x0)/nx,(z1-z0)/nz
		for i=0,nx-1 do for j=0,nz-1 do part(ring,"Mar",V(w,0.2,d),CFrame.new(x0+w*(i+0.5),y,z0+d*(j+0.5)),C3(12,74,146),nil,tr).CastShadow=false end end
	end
	local X0,X1,Z0,Z1=-960,2880,-1152,960
	sheet(-1984,X0,-2176,1984,0.32,0.42) sheet(X1,3904,-2176,1984,0.32,0.42) sheet(X0,X1,-2176,Z0,0.32,0.42) sheet(X0,X1,Z1,1984,0.32,0.42)
	sheet(-7000,-1984,-7000,7000,0.1,0) sheet(3904,8900,-7000,7000,0.1,0) sheet(-1984,3904,-7000,-2176,0.1,0) sheet(-1984,3904,1984,7000,0.1,0)
	-- espuma da costa: Beams animados pelo motor (nenhum script por quadro)
	local f=Instance.new("Folder") f.Name="Espuma" f.Parent=o
	for k,c0 in L.Costa do
		-- encosta cada ponto na linha d'água real (o relevo em voxels sai um pouco maior que a fórmula)
		local c={} local nn=#c0/2
		for q=1,nn do
			local function Q(i) i=(i-1)%(nn-1)+1 return V(c0[2*i-1],0,c0[2*i]) end
			local tn=(Q(q+1)-Q(q-1)).Unit local nm=tn:Cross(V(0,1,0)) local p=Q(q)
			if (ground(p.X+nm.X*14,p.Z+nm.Z*14))>(ground(p.X-nm.X*14,p.Z-nm.Z*14)) then nm=-nm end
			for st=0,44 do local pp=p+nm*st if (ground(pp.X,pp.Z))<-0.15 then p=pp+nm*4 break end end
			c[2*q-1],c[2*q]=p.X,p.Z
		end
		local n=#c/2 local host
		for i=1,n-1 do
			if (i-1)%8==0 then host=part(f,"Costa_"..k.."_"..i,V(1,1,1),CFrame.new(c[2*i-1],0,c[2*i]),nil,nil,1) CS:AddTag(host,"Espuma") end
			local function P(q) q=(q-1)%(n-1)+1 return V(c[2*q-1],0,c[2*q]) end
			local a,b,p0,p3=P(i),P(i+1),P(i-1),P(i+2)
			local t1,t2=(b-p0)/2,(p3-a)/2
			local function att(pos,tan) local at=Instance.new("Attachment") at.Parent=host at.WorldCFrame=CFrame.fromMatrix(pos+V(0,0.62,0),tan.Unit,tan.Unit:Cross(V(0,1,0))) return at end
			local bm=Instance.new("Beam") local ch=(b-a).Unit bm.Attachment0=att(a-ch*1.5,ch) bm.Attachment1=att(b+ch*1.5,ch) bm.CurveSize0=0 bm.CurveSize1=0
			bm.Texture=ES bm.TextureMode=Enum.TextureMode.Stretch bm.TextureLength=1 bm.TextureSpeed=0.02 bm.Width0=14 bm.Width1=14 bm.Segments=1 bm.LightInfluence=1 bm.LightEmission=0.2 bm.ZOffset=6 bm.Transparency=NumberSequence.new(0.05) bm.Color=ColorSequence.new(Color3.new(1,1,1)) bm.Parent=host
		end
	end
end
-- Vegetação: semente fixa, respeita construções, caminhos, inclinação e altura.
function L.natureza(W)
	local R=Random.new(77)
	local function free(x,z,r) for _,t in taken do if (x-t[1])^2+(z-t[2])^2<(t[3]+r)^2 then return false end end return not G.path(x,z) and not G.path(x+3,z) and not G.path(x-3,z) and not G.path(x,z+3) and not G.path(x,z-3) end
	local function scatter(parent,cx,cz,rad,n,names,hmin,hmax,ny,space,sc,clump,tilt,sink)
		local ok,tries=0,0 local cl={}
		while ok<n and tries<n*30 do tries+=1
			local x,z
			if clump and #cl>0 and R:NextNumber()<clump then local c=cl[R:NextInteger(1,#cl)] local a=R:NextNumber()*6.28 local d=space*(1+R:NextNumber()*1.6) x,z=c[1]+math.cos(a)*d,c[2]+math.sin(a)*d
			else local a=R:NextNumber()*6.28 local d=rad*math.sqrt(R:NextNumber()) x,z=cx+math.cos(a)*d,cz+math.sin(a)*d end
			local y,nv,mt=ground(x,z)
			if y>hmin and y<hmax and nv.Y>ny and mt~=Enum.Material.Mud then
				if (hmin<-1 or free(x,z,space*0.5)) then
					local far=true for _,c in cl do if (x-c[1])^2+(z-c[2])^2<space*space then far=false break end end
					if far then
						local nm=names[R:NextInteger(1,#names)]
						local k=R:NextNumber(sc[1],sc[2]) if hmin<-1 then local src=lib[nm] local hh=(src:IsA("Model") and src:GetExtentsSize() or src.Size).Y k=math.clamp((-y-1.4)/hh,0.35,k) end
						put(parent,nm,x,z,R:NextNumber()*6.28,y-(sink or 0.15),k,nil,tilt and CFrame.Angles((R:NextNumber()-.5)*tilt,0,(R:NextNumber()-.5)*tilt) or nil)
						cl[#cl+1]={x,z} ok+=1
					end
				end
			end
		end
		for _,c in cl do if space>=7 then taken[#taken+1]={c[1],c[2],2.5} end end
		return ok
	end
	local tot=0
	local PA={"PalmaAlta_A","PalmaAlta_B","PalmaAlta_C","PalmaAlta_A","PalmaInclinada"}
	local PP={"PalmaPequena_A","PalmaPequena_B"}
	local function isle(f,cx,cz,rad,k)
		local v=fold(f,"Vegetacao") v:ClearAllChildren()
		tot+=scatter(v,cx,cz,rad,34*k,PA,2.6,8.2,0.8,12,{0.9,1.25},0.55,0.12)   -- palmeiras na faixa de areia
		tot+=scatter(v,cx,cz,rad*0.8,30*k,PA,8.2,64,0.86,14,{0.95,1.35},0.5,0.1) -- interior
		tot+=scatter(v,cx,cz,rad,26*k,PP,3,60,0.8,9,{0.9,1.3},0.6,0.1)
		tot+=scatter(v,cx,cz,rad*0.85,46*k,{"Arbusto_A","Arbusto_B","PlantaTropical","PlantaTropical"},7,64,0.8,6,{0.8,1.5},0.6)
		tot+=scatter(v,cx,cz,rad*0.8,34*k,{"Flores_A","Flores_B"},7,64,0.85,4.5,{1,1.5},0.75)
		tot+=scatter(v,cx,cz,rad,26*k,{"CapimCosteiro","CapimCosteiro","Raizes"},3,7.5,0.8,5,{0.9,1.5},0.6)
		tot+=scatter(v,cx,cz,rad,16*k,{"PedraMusgo_A","PedraMusgo_B","PedraMusgo_C"},4,60,0.6,9,{0.8,1.6},0.3,0.5,0.5)
		tot+=scatter(v,cx,cz,rad,10*k,{"MadeiraFlutuante_A","MadeiraFlutuante_B","CoqueiroCaido"},1,3.4,0.8,18,{0.8,1.2})
		tot+=scatter(v,cx,cz,rad,14*k,{"EstrelaDoMar","Concha"},0.6,3,0.8,8,{0.9,1.5},nil,nil,0)
	end
	local IS=W.Islands
	isle(IS.PortoMareBaixa,0,0,285,2.2) isle(IS.IlhaCoralina,1900,0,255,2.2)
	for _,i in {{"IlhotaA",640,-110,60},{"IlhotaB",950,130,72},{"IlhotaC",1290,-60,54},{"IlhotaD",1420,210,46},{"RochaAzul",1540,-420,100}} do isle(fold(IS,i[1]),i[2],i[3],i[4],0.32) end
	-- corais
	local OC=W.Ocean local co=fold(OC,"Corais") co:ClearAllChildren()
	local CO={"CoralGalho_A","CoralGalho_B","CoralCerebro","CoralTubo","CoralMesa","CoralLeque","Anemona","Alga","Alga"}
	for _,c in {{1900,430,250,130},{330,330,150,60},{2330,-300,140,40},{2050,-840,140,40},{1180,330,100,26},{0,0,330,46},{1900,0,340,50}} do
		tot+=scatter(co,c[1],c[2],c[3],c[4],CO,-14,-3.4,0.55,7,{0.9,1.9},0.6,0.25,0.3)
	end
	-- rochas aparentes avisando perigo de colisão
	local dz=fold(W,"Landmarks") local ro=fold(dz,"RochasDePerigo") ro:ClearAllChildren()
	for _,c in {{2150,-180,150,9},{2430,-120,170,7},{1180,330,110,5}} do for i=1,c[4] do local a,d=R:NextNumber()*6.28,c[3]*math.sqrt(R:NextNumber()) local x,z=c[1]+math.cos(a)*d,c[2]+math.sin(a)*d if ground(x,z)<-3 then local r=put(ro,({"Rochedo_A","Rochedo_B","Rochedo_C"})[R:NextInteger(1,3)],x,z,a*3,-6.5,R:NextNumber(0.6,1.05),"RochaPerigo") tot+=1 end end end
	return tot
end
L.taken=taken L.index=index L.fold=fold L.part=part
L.Costa={{1584,-334,1559,-329,1534,-336,1509,-336,1486,-346,1468,-365,1450,-383,1446,-409,1448,-434,1456,-459,1469,-481,1490,-496,1508,-514,1532,-512,1556,-503,1581,-497,1602,-483,1620,-465,1628,-440,1637,-417,1625,-395,1614,-372,1605,-348,1584,-334},{48,248,23,254,-3,252,-29,249,-54,251,-80,253,-106,252,-131,244,-156,242,-176,228,-185,204,-203,185,-215,162,-229,141,-238,117,-254,96,-271,77,-280,53,-280,27,-277,1,-273,-24,-260,-47,-250,-71,-242,-95,-223,-113,-208,-134,-196,-157,-180,-177,-160,-193,-139,-209,-127,-231,-104,-242,-83,-257,-60,-270,-40,-286,-16,-295,7,-284,33,-279,59,-278,83,-270,107,-259,131,-250,153,-237,168,-216,186,-198,207,-182,231,-173,247,-153,256,-128,264,-104,268,-79,266,-53,263,-27,262,-1,255,24,246,48,235,71,221,93,213,118,204,142,194,166,182,189,168,211,146,224,123,235,99,244,73,242,48,248},{1888,248,1863,244,1837,243,1811,238,1789,225,1766,212,1743,201,1727,181,1721,156,1715,131,1704,108,1694,84,1692,58,1680,35,1673,10,1664,-14,1668,-39,1679,-63,1684,-88,1685,-114,1698,-137,1711,-159,1725,-181,1743,-199,1766,-198,1788,-184,1810,-193,1826,-214,1842,-234,1865,-245,1890,-251,1915,-244,1940,-241,1966,-239,1991,-232,2008,-213,2023,-192,2034,-168,2050,-148,2061,-125,2081,-108,2095,-86,2111,-66,2125,-44,2127,-19,2118,5,2111,30,2108,55,2110,81,2102,105,2086,125,2086,151,2077,175,2055,187,2029,188,2004,195,1981,206,1958,219,1934,227,1913,242,1888,248},{648,-63,623,-64,599,-76,592,-101,589,-127,608,-145,631,-157,658,-155,681,-142,692,-118,690,-92,673,-72,648,-63},{1320,-20,1294,-18,1270,-20,1246,-31,1241,-54,1247,-78,1267,-94,1287,-105,1312,-106,1330,-89,1337,-66,1333,-40,1320,-20},{952,196,928,193,908,178,893,157,891,133,884,110,901,91,920,74,944,68,969,70,992,74,997,99,1013,118,1018,138,1011,162,1000,184,975,187,952,196},{1448,241,1424,246,1399,244,1385,225,1384,200,1395,177,1418,174,1442,178,1457,197,1460,220,1448,241}}
-- Zonas: volumes invisíveis lidos pelo minimapa, pela luz e pela pesca (sem .Touched)
function L.zonas(W)
	local specs={
		-- pasta, nome, tipo, mar, x,z, raio, prioridade
		{"FishingZones","Porto Maré Baixa","Porto","MarDaVila",0,0,300,5},
		{"FishingZones","Praia do Casco","AguasRasas","MarDaVila",-150,255,70,6},
		{"FishingZones","Píer do Porto","AguasRasas","MarDaVila",345,0,75,6},
		{"FishingZones","Recifes Rasos","Recife","MarDaVila",330,330,165,6},
		{"FishingZones","Mar da Vila","MarAberto","MarDaVila",0,0,900,1},
		{"EventZones","Farol Antigo","Evento","MarDaVila",200,-300,130,7},
		{"EventZones","Caverna da Maré","Secreta","MarDaVila",-200,-180,62,8},
		{"FishingZones","Rota do Recife Solar","Rota","Transicao",1080,0,420,2},
		{"FishingZones","Ilha Coralina","Porto","RecifeSolar",1900,0,290,5},
		{"FishingZones","Jardim de Corais","Recife","RecifeSolar",1900,430,230,6},
		{"FishingZones","Mar Aberto Solar","MarAberto","RecifeSolar",2050,0,900,1},
		{"DangerZones","Naufrágio Dourado","Perigo","RecifeSolar",2335,-300,190,6},
		{"DangerZones","Recifes Cortantes","Perigo","RecifeSolar",2150,-180,130,4},
		{"EventZones","Caverna Azul","Secreta","RecifeSolar",1540,-420,110,8},
		{"EventZones","Santuário da Raia","Lendario","RecifeSolar",2050,-840,185,7},
	}
	for _,n in {"FishingZones","DangerZones","EventZones"} do fold(W,n):ClearAllChildren() end
	for _,z in specs do
		local p=part(fold(W,z[1]),z[2],V(z[7]*2,60,z[7]*2),CFrame.new(z[5],0,z[6]),C3(255,255,255),nil,1)
		p.Shape=Enum.PartType.Block p:SetAttribute("Tipo",z[3]) p:SetAttribute("Mar",z[4]) p:SetAttribute("Raio",z[7]) p:SetAttribute("Prioridade",z[8])
		CS:AddTag(p,"ZonaMaritima") if z[1]~="EventZones" then CS:AddTag(p,"ZonaPesca") end if z[1]=="DangerZones" then CS:AddTag(p,"ZonaPerigo") end
	end
	CS:AddTag(W.Islands.PortoMareBaixa,"Ilha") CS:AddTag(W.Islands.IlhaCoralina,"Ilha")
	for _,l in W.Landmarks:GetChildren() do CS:AddTag(l,"Landmark") end
	local bo=fold(W.Landmarks,"BoiasDaRota") bo:ClearAllChildren()
	for _,q in {{440,-22},{440,22},{640,0},{820,30},{1080,40},{1300,60},{1480,40},{2230,-210},{2240,-380},{2430,-250}} do local c=put(bo,"BoiaNavegacao",q[1],q[2],0,-0.4,1.3,"BoiaFlutuante") CS:AddTag(c.Luz,"LuzNoturna") for _,d in c:GetChildren() do if d:IsA("BasePart") then d.CanCollide=false end end end
end
function L.vitrines(W)
	local I=W.Islands.PortoMareBaixa local RA=game.ReplicatedStorage.Assets
	local q=fold(I,"Aquario") q:ClearAllChildren()
	local c=V(-30,9,-44)
	part(q,"Base",V(47,2,17),CFrame.new(c+V(0,0.6,0)),C3(214,203,180),Enum.Material.Slate,0,true)
	part(q,"Areia",V(44,1,14),CFrame.new(c+V(0,2,0)),C3(246,226,178),Enum.Material.Sand,0,false)
	part(q,"Fundo",V(44,12,0.4),CFrame.new(c+V(0,7.6,-7)),C3(26,96,150),nil,0,true)
	part(q,"Agua",V(44,11,14),CFrame.new(c+V(0,7.4,0)),C3(70,190,225),nil,0.82,false)
	part(q,"Vidro",V(44.6,12,14.6),CFrame.new(c+V(0,7.6,0)),C3(200,240,250),Enum.Material.Glass,0.88,true)
	part(q,"Tampa",V(47,1.4,17),CFrame.new(c+V(0,14.2,0)),C3(38,110,128),Enum.Material.WoodPlanks,0,true)
	for _,x in {-22.8,22.8} do for _,z in {-7.8,7.8} do part(q,"Coluna",V(1.6,13,1.6),CFrame.new(c+V(x,7.6,z)),C3(246,242,230),nil,0,true) end end
	for i,n in {"CoralGalho_A","CoralLeque","CoralTubo","Alga","CoralMesa","Anemona","CoralGalho_B","CoralCerebro","Alga"} do put(q,n,c.X-20+i*4.2,c.Z-3+((i*7)%5)*1.6,i,c.Y+2.4,0.75) end
	local luz=part(q,"LuzTanque",V(40,0.3,2),CFrame.new(c+V(0,13.3,4)),C3(190,240,255),nil,0,false) luz:SetAttribute("SemLuz",true) CS:AddTag(luz,"LuzNoturna")
	-- varas e iscas à mostra na loja
	local v=fold(I,"MostruarioVaras") v:ClearAllChildren()
	part(v,"Suporte",V(16,1,2.4),CFrame.new(147,9.5,31),C3(150,104,70),Enum.Material.WoodPlanks,0,true) part(v,"Barra",V(16,0.5,0.5),CFrame.new(147,14.2,31.7),C3(110,74,50),Enum.Material.WoodPlanks,0,true)
	for i,n in {"Rod_Bamboo","Rod_Fiberglass","Rod_Misty","Rod_Glacial","Rod_Volcanic","Rod_Abyssal"} do local m=RA.FishingGear.Rods[n]:Clone() m:PivotTo(CFrame.new(140+i*2.1,11.3,30.7)*CFrame.Angles(math.rad(-6),0,0)) m.Parent=v end
	for i,n in {"Bait_Worm","Bait_Shrimp","Bait_TropicalFruit","Bait_GlowLarva","Bait_Frozen","Bait_Ember","Bait_Abyssal"} do local m=RA.FishingGear.Baits[n]:Clone() m:PivotTo(CFrame.new(119.3+i*0.98,13.35,35.6)*CFrame.Angles(0,0.5,0)) m.Parent=v end
	-- réplicas no pódio
	local pd=fold(I,"PodioPeixes") pd:ClearAllChildren()
	for _,d in {{"Legendary","Tubarao_Fantasma",0,19.4,7},{"VillageSea","Raia_dourada",-6.2,17,5},{"SolarReef","Barracuda_Coral",6.2,15.8,5}} do local reg=RA.Fish[ d[1] ] local m=reg[ d[2] ]:Clone() local s=m:GetExtentsSize() m:ScaleTo(d[5]/math.max(s.X,s.Y,s.Z)) m:PivotTo(CFrame.new(48.4,d[4],d[3])) m.Parent=pd end
end
function L.barcos(W)
	local f=fold(W,"Boats") f:ClearAllChildren()
	local function b(n,x,z,yaw,pil) local c=A.Boats[n]:Clone() for _,d in c:GetDescendants() do if d:IsA("BasePart") then d.Anchored=true end end
		c:PivotTo(CFrame.new(x,-c:GetAttribute("LinhaDagua"),z)*CFrame.Angles(0,yaw,0)) c.Parent=f CS:AddTag(c,"Barco") if pil then CS:AddTag(c,"BarcoPilotavel") end c.ModelStreamingMode=Enum.ModelStreamingMode.Atomic return c end
	b("Boat_01_WoodenSkiff",330,-13,-math.pi/2,true) b("Boat_01_WoodenSkiff",306,13,-math.pi/2,true) b("Boat_02_CoralBoat",345,16,-math.pi/2,true)
	b("Boat_02_CoralBoat",1620,34,math.pi/2,true) b("Boat_01_WoodenSkiff",1648,6,math.pi/2,true)
	-- mostruário do estaleiro: os barcos que o jogador vai querer conquistar
	b("Boat_03_Icebreaker",292,196,-2.2) b("Boat_04_VolcanicVessel",256,238,-2.2) b("Boat_05_AbyssSubmarine",318,150,-2.2) b("Boat_Mist",336,190,-2.2)
end
function L.run()
	local W=fold(workspace,"World") index() table.clear(taken)
	L.porto(W) L.coralina(W) L.horizonte(W) L.oceano(W) local n=L.natureza(W) L.zonas(W) L.vitrines(W) L.barcos(W) return n
end
return L
