-- TerrainGen: gera o relevo inteiro (ilhas, recifes e fundo do mar) por fórmula.
-- Só roda no modo de edição. Nível do mar = Y 0. Leste (+X) = Recife Solar.
-- Regerar: require(game.ServerStorage.WorldBuilder.TerrainGen:Clone()).run()
local G={}
local noise=math.noise
local M=Enum.Material
G.X0,G.X1,G.Z0,G.Z1=-960,2880,-1152,960

local function smooth(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
local function lerp(a,b,t) return a+(b-a)*t end
local function fbm(x,z,s,seed)
	return noise(x/s,z/s,seed)+0.5*noise(x/s*2,z/s*2,seed+7)+0.25*noise(x/s*4,z/s*4,seed+13)
end

-- Perfil da costa: s = distância até a praia (positivo = terra, negativo = mar)
local function coast(s,plateau,shelf)
	if s<-(shelf+110) then return -200 end
	if s<-shelf then return lerp(-7,-46,smooth((-s-shelf)/110)) end      -- queda para o azul profundo
	if s<0 then return lerp(-0.6,-7,(-s/shelf)^0.8) end                   -- água rasa turquesa
	if s<34 then return lerp(-0.6,4.2,s/34) end                           -- praia larga
	if s<62 then return lerp(4.2,plateau,smooth((s-34)/28)) end
	return plateau
end

-- Ilhas: centro, raio, platô, largura da plataforma rasa
G.Islands={
	{n="Porto",    x=0,   z=0,   r=262,p=9, shelf=85, rough=46,seed=1.5},
	{n="Coralina", x=1900,z=0,   r=228,p=9, shelf=135,rough=52,seed=9.2},
	{n="IlhotaA",  x=640, z=-110,r=52, p=8, shelf=40, rough=20,seed=3.1},
	{n="IlhotaB",  x=950, z=130, r=66, p=9, shelf=50, rough=24,seed=4.7},
	{n="IlhotaC",  x=1290,z=-60, r=48, p=7, shelf=60, rough=18,seed=6.3},
	{n="IlhotaD",  x=1420,z=210, r=40, p=7, shelf=55, rough=16,seed=8.8},
	{n="CavAzul",  x=1540,z=-420,r=92, p=12,shelf=45, rough=24,seed=12.4},
}
-- Morros: x,z,raio,altura,forma (maior = mais íngreme)
G.Hills={
	{x=165,z=-190,r=92,h=40,k=2.4},   -- costão do Farol Antigo
	{x=-185,z=-165,r=105,h=52,k=2.2}, -- morro da Caverna da Maré
	{x=-120,z=20,r=95,h=16,k=1.2},    -- colina das casas
	{x=1870,z=-120,r=105,h=66,k=1.7}, -- mirante da Coralina
	{x=1765,z=-60,r=70,h=24,k=1.4},
	{x=1540,z=-425,r=98,h=58,k=2.6},  -- rochedo da Caverna Azul
	{x=950,z=135,r=46,h=20,k=1.6},
	{x=640,z=-112,r=34,h=13,k=1.6},
}
-- Recifes: x,z,raio,profundidade do topo
G.Reefs={
	{x=330,z=330,r=130,d=-5,n="Recifes Rasos"},
	{x=1900,z=430,r=200,d=-5,n="Jardim de Corais"},
	{x=2330,z=-300,r=120,d=-9,n="Naufragio"},
	{x=2050,z=-840,r=150,d=-7,n="Santuario"},
	{x=1180,z=330,r=90,d=-8,n="Banco"},
}
-- Áreas planas para construir: x,z,meia-largura x,z,altura
G.Pads={ {x=70,z=0,hx=125,hz=92,y=9},{x=1925,z=55,hx=110,hz=70,y=9} }

-- Cavernas: x1,y1,z1,r1, x2,y2,z2,r2 (cápsulas escavadas; abaixo do nível do mar viram água)
G.Caves={
	{-268,3,-256,17, -215,4,-195,14},{-215,4,-195,14, -178,8,-150,26},   -- Caverna da Maré
	{1545,3,-318,16, 1536,4,-372,14},{1536,4,-372,14, 1540,10,-428,31},  -- Caverna Azul
}
local function caveDist(x,y,z)
	local best=1e9
	for _,c in G.Caves do
		local dx,dy,dz=c[5]-c[1],c[6]-c[2],c[7]-c[3]
		local t=math.clamp(((x-c[1])*dx+(y-c[2])*dy+(z-c[3])*dz)/(dx*dx+dy*dy+dz*dz),0,1)
		local r=c[4]+(c[8]-c[4])*t+noise(x/13,y/13,z/13)*3
		local d=math.sqrt((x-c[1]-dx*t)^2+(y-c[2]-dy*t)^2+(z-c[3]-dz*t)^2)-r
		if d<best then best=d end
	end
	return best
end
-- Rampas a pé: x1,z1,y1, x2,z2,y2, meia-largura
G.Ramps={
	{95,-88,9, 112,-150,24,5},{112,-150,24, 160,-172,47,5},   -- subida do farol
	{1960,-20,9, 1968,-110,34,5},{1968,-110,34, 1905,-150,62,5}, -- subida do mirante
}
-- Caminhos (só pintura): x1,z1,x2,z2,meia-largura
G.Paths={
	{-46,-44,-14,-44,8.5},{140,31,154,31,2.5},{118,-46,138,-46,8},{14,-30,60,-30,3.5},{-14,-32,14,-22,3.5}, -- áreas de piso (sem grama)
	{-20,0,228,0,7},{60,-60,60,60,4.5},{120,-34,120,34,5},{0,-46,0,46,4},{-20,0,-95,30,4},{-95,30,-140,-10,3.5},{60,-60,95,-88,4},{60,60,205,112,4.5},{60,60,20,150,4},{20,150,-60,205,4},
	{1700,20,2090,20,6},{1925,20,1925,100,5},{1960,20,1960,-20,4},{1850,20,1850,90,4},{1925,100,1925,190,4},
}
local function seg(x,z,x1,z1,x2,z2)
	local dx,dz=x2-x1,z2-z1
	local t=math.clamp(((x-x1)*dx+(z-z1)*dz)/(dx*dx+dz*dz),0,1)
	return math.sqrt((x-x1-dx*t)^2+(z-z1-dz*t)^2),t
end
function G.path(x,z)
	for _,r in G.Ramps do if seg(x,z,r[1],r[2],r[4],r[5])<r[7]-0.5 then return true end end
	for _,p in G.Paths do if seg(x,z,p[1],p[2],p[3],p[4])<p[5] then return true end end
	return false
end

function G.height(x,z)
	local h=-46+fbm(x,z,190,20)*9
	-- fossas escuras em alto-mar
	h-=smooth((fbm(x,z,420,33)-0.15)*2)*14
	local reef,isl=0,-1e9
	for _,r in G.Reefs do
		local d=math.sqrt((x-r.x)^2+(z-r.z)^2)+fbm(x,z,60,r.x)*34
		if d<r.r*1.5 then
			local t=smooth((r.r*1.5-d)/(r.r*0.75))
			local top=r.d+noise(x/17,z/17,3)*3.2
			local nh=lerp(h,top,t)
			if nh>h then h=nh reef=math.max(reef,t) end
		end
	end
	for _,i in G.Islands do
		local dx,dz=x-i.x,z-i.z
		local d=math.sqrt(dx*dx+dz*dz)
		if d<i.r+i.shelf+200 then
			local s=i.r-d+fbm(x,z,i.r*0.62,i.seed)*i.rough
			isl=math.max(isl,s)
			h=math.max(h,coast(s,i.p,i.shelf))
		end
	end
	if isl>8 then
		local add=0
		for _,k in G.Hills do
			local d=math.sqrt((x-k.x)^2+(z-k.z)^2)+fbm(x,z,40,k.x)*12
			if d<k.r then
				local t=1-d/k.r
				t=math.clamp(t*k.k,0,1)
				add=math.max(add,smooth(t)*k.h*(1+0.10*noise(x/22,z/22,k.z)))
			end
		end
		h+=add*smooth((isl-8)/26)
		if h>5 then h+=noise(x/46,z/46,5)*1.3 end
	end
	for _,p in G.Pads do
		local ex=math.max(math.abs(x-p.x)-p.hx,0) local ez=math.max(math.abs(z-p.z)-p.hz,0)
		local e=math.sqrt(ex*ex+ez*ez)
		if e<24 and h>4 then h=lerp(p.y,h,smooth(e/24)) end
	end
	if isl>8 then for _,r in G.Ramps do
		local d,t=seg(x,z,r[1],r[2],r[4],r[5])
		if d<r[7]+15 then h=lerp(lerp(r[3],r[6],t),h,smooth((d-r[7])/15)) end
	end end
	return h,reef,isl
end

function G.run(ix0,ix1)
	local T=workspace.Terrain
	local C=32 -- colunas por bloco
	local S=C*4
	local V=Vector3.new
	local n=0
	for bx=ix0 or G.X0,(ix1 or G.X1)-1,S do
		for bz=G.Z0,G.Z1-1,S do
			local H,R,I={}, {}, {}
			local hmin,hmax=1e9,-1e9
			for i=0,C+1 do H[i]={} R[i]={} I[i]={}
				for k=0,C+1 do
					local a,b,c=G.height(bx+(i-0.5)*4,bz+(k-0.5)*4)
					H[i][k]=a R[i][k]=b I[i][k]=c
					if a<hmin then hmin=a end if a>hmax then hmax=a end
				end
			end
			local y0=math.floor((hmin-10)/4)*4
			local y1=math.max(4,math.ceil((hmax+4)/4)*4)
			local ny=(y1-y0)/4
			local hasCave=false
			for _,c in G.Caves do local cx,cz=(c[1]+c[5])/2,(c[3]+c[7])/2 if math.abs(cx-bx-S/2)<S/2+80 and math.abs(cz-bz-S/2)<S/2+80 then hasCave=true end end
			local mat,occ,liq={}, {}, {}
			for i=1,C do
				mat[i]={} occ[i]={} liq[i]={}
				for j=1,ny do mat[i][j]=table.create(C,M.Air) occ[i][j]=table.create(C,0) liq[i][j]=table.create(C,0) end
				for k=1,C do
					local h=H[i][k]
					local gx=(H[i+1][k]-H[i-1][k])/8 local gz=(H[i][k+1]-H[i][k-1])/8
					local sl=math.sqrt(gx*gx+gz*gz)
					local wx,wz=bx+(i-0.5)*4,bz+(k-0.5)*4
					local jit=noise(wx/14,wz/14,9)
					local mt
					if h<4.6+jit*0.8 then
						mt=M.Sand
						if h<-28 then mt=(jit>0.1) and M.Ground or M.Sand end
						if R[i][k]>0.45 and jit>-0.05 then mt=(jit>0.28) and M.Limestone or M.Sandstone end
						if sl>1.0 and h<-6 and I[i][k]>-150 then mt=M.Rock end
						if sl>1.15 and h>0 then mt=M.Rock end
					elseif sl>0.95+jit*0.2 then mt=M.Rock
					elseif sl>0.6 and jit>0.1 then mt=M.LeafyGrass
					else mt=(jit>0.25) and M.LeafyGrass or M.Grass end
					if h>4.2 and G.path(wx,wz) then mt=M.Mud end
					for j=1,ny do
						local yb=y0+(j-1)*4
						local o=math.clamp((h-yb)/4+0.0,0,1)
						if o>0 and hasCave then
							local cd=caveDist(wx,yb+2,wz)
							if cd<2 then o=math.min(o,math.clamp(cd/4+0.5,0,1)) if mt==M.Grass or mt==M.LeafyGrass or mt==M.Sand then mt=(yb>-4) and M.Rock or M.Sand end end
						end
						if o>0.02 then mat[i][j][k]=mt occ[i][j][k]=o end
						if yb<0 and o<1 then liq[i][j][k]=1 end
					end
				end
			end
			local reg=Region3.new(V(bx,y0,bz),V(bx+S,y1,bz+S))
			T:WriteVoxelChannels(reg,4,{SolidMaterial=mat,SolidOccupancy=occ,LiquidOccupancy=liq})
			n+=1
			task.wait()
		end
	end
	return n
end
return G
