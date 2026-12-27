-- FishRollService: sorteia espécie, peso, tamanho e categoria. Só o servidor chama.
local RS=game:GetService("ReplicatedStorage") local L=game:GetService("Lighting")
local D=require(RS.Shared.FishDatabase) local EC=require(script.Parent.EconomyService) local LJ=require(RS.Shared.LojaConfig)
local F={} local rng=Random.new()
local function noite() local h=L.ClockTime return h>=18.3 or h<5.9 end
-- chance (0..1) de um Mítico neste lance; 0 = condições não cumpridas. n: tentativas válidas sem Mítico
function F.ChanceMitico(e,ctx,n)
	local q=e.Mitico if not q or not table.find(e.Mares,ctx.mar) or (e.ProfMin and ctx.prof<e.ProfMin) then return 0 end
	local cl=q.Climas and q.Climas[workspace:GetAttribute("Clima")] if not cl and not (q.Noite and noite()) then return 0 end
	if (ctx.forca or 0)<(q.VaraForca or 0) or (ctx.barco and ctx.barco<(q.BarcoCapacidade or 0)) then return 0 end
	local p=(cl or 1)*(ctx.isca==q.Isca and q.IscaVale or 1)/q.Chance local M=D.Mitico
	return math.min(1,p+M.Teto*math.clamp(((n or 0)-M.ComecaEm)/(M.ChegaEm-M.ComecaEm),0,1)^3)
end
function F.Peso(e,ctx)
	if e.Mitico then return 0 end
	if not table.find(e.Mares,ctx.mar) and not (e.NoRecife and ctx.tipo=="Recife") then return 0 end
	if e.Hora=="noite" and not noite() then return 0 end
	if e.ProfMin and ctx.prof<e.ProfMin then return 0 end
	local w=D.PesoDaRaridade[e.Raridade]
	local cl=workspace:GetAttribute("Clima") if e.Clima and e.Clima[cl] then w*=e.Clima[cl] end
	if e.LuaCheia and workspace:GetAttribute("LuaCheia") then w*=e.LuaCheia end
	local i=table.find(D.OrdemRaridade,e.Raridade)
	if i>=3 then w*=1+math.clamp((ctx.forca or 0)/150,0,1)*0.8 if ctx.prof>18 then w*=1.35 end if cl=="Chuva" then w*=1.2 end end
	local q=ctx.isca and LJ.Isca[ctx.isca] if q and q.Atrai and q.Atrai[e.Id] then w*=LJ.BonusIsca end if ctx.ajuda then w*=ctx.ajuda[e.Id] or 1 end
	return w
end
function F.Sortear(ctx,forcado)
	local e=forcado and D.Especies[forcado]
	-- Mítico primeiro. ctx.sorte={n=contador}: o serviço guarda e zera na captura
	if not e then local s=ctx.sorte local valeu=false for _,x in D.Especies do local p=F.ChanceMitico(x,ctx,s and s.n) if p>0 then valeu=true if rng:NextNumber()<p then e=x break end end end if valeu and s then s.n+=1 end end
	if not e then
		local l,tot={},0 for _,x in D.Especies do local w=F.Peso(x,ctx) if w>0 then l[#l+1]={x,w} tot+=w end end if tot==0 then return nil end
		table.sort(l,function(a,b) return a[1].Id<b[1].Id end)
		local r=rng:NextNumber()*tot for _,q in l do r-=q[2] if r<=0 then e=q[1] break end end e=e or l[#l][1]
	end
	local raz=0.6+2.2*rng:NextNumber()^6
	if game:GetService("RunService"):IsStudio() then raz=workspace:GetAttribute("TesteRazao") or raz end -- painel de teste: tamanho forçado
	local cat,mult for _,c in D.Categorias do if raz<=c[1] then cat,mult=c[2],c[3] break end end
	if e.Raridade=="Mítico" then cat,mult="Mítico",1.5 elseif e.Raridade=="Lendário" and cat=="Lendário" then cat,mult="Mítico",4 end
	local kg=(e.Kg[1]+e.Kg[2])/2*raz*rng:NextNumber(0.92,1.08) local m=(e.Metros[1]+e.Metros[2])/2*raz^(1/3)*rng:NextNumber(0.97,1.03)
	kg=kg<10 and math.floor(kg*100+0.5)/100 or math.floor(kg*10+0.5)/10 m=math.floor(m*100+0.5)/100
	return {id=e.Id,especie=e,razao=raz,categoria=cat,kg=math.max(kg,0.01),metros=math.max(m,0.02),valor=EC.Valor(e.Id,cat,kg,m),xp=math.floor(e.XP*(0.8+0.2*raz)*(1+(mult-1)*0.4)+0.5)}
end
return F
