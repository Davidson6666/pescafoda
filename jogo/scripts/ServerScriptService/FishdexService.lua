-- FishdexService: livro permanente. Vender um peixe nunca apaga nada daqui.
local RS=game:GetService("ReplicatedStorage") local DSS=game:GetService("DataStoreService") local Run=game:GetService("RunService") local Players=game:GetService("Players")
local FD=require(RS.Shared.FishDatabase) local DS=require(script.Parent.DataService) local X={}
-- recordes globais: atributos <Id>_kg e <Id>_nome nesta pasta, que replica sozinha para todos
local G=RS:FindFirstChild("RecordesGlobais") or Instance.new("Folder") G.Name="RecordesGlobais" G.Parent=RS
local STUDIO=Run:IsStudio()
local function topo(id,kg,nome) if kg>(G:GetAttribute(id.."_kg") or 0) then G:SetAttribute(id.."_kg",kg) G:SetAttribute(id.."_nome",nome) return true end return false end
-- devolve {nova,recPeso,recTamanho,anterior,novaCategoria}
function X.Registrar(pl,p)
	local d=DS.Perfil(pl) local a=d.Fishdex[p.SpeciesId] local r={nova=a==nil,anterior=a and a.MaxWeight}
	if not a then a={Captures=0,MaxWeight=0,MaxSize=0,BestCategory=p.Category,Categories={},Regions={},FirstCaught=p.CaughtAt} d.Fishdex[p.SpeciesId]=a end
	r.recPeso=not r.nova and p.WeightKg>a.MaxWeight r.recTamanho=not r.nova and p.SizeMeters>a.MaxSize r.novaCategoria=not a.Categories[p.Category]
	a.Captures+=1 a.MaxWeight=math.max(a.MaxWeight,p.WeightKg) a.MaxSize=math.max(a.MaxSize,p.SizeMeters) a.Categories[p.Category]=true a.Regions[p.CaughtRegion]=true
	if (FD.OrdemCategoria[p.Category] or 1)>(FD.OrdemCategoria[a.BestCategory] or 1) then a.BestCategory=p.Category end
	local rec=d.Records if not rec.Heaviest or p.WeightKg>rec.Heaviest.WeightKg then rec.Heaviest={SpeciesId=p.SpeciesId,WeightKg=p.WeightKg,At=p.CaughtAt} end if not rec.Longest or p.SizeMeters>rec.Longest.SizeMeters then rec.Longest={SpeciesId=p.SpeciesId,SizeMeters=p.SizeMeters,At=p.CaughtAt} end if not rec.MostValuable or p.SellValue>rec.MostValuable.SellValue then rec.MostValuable={SpeciesId=p.SpeciesId,SellValue=p.SellValue,At=p.CaughtAt} end
	DS.Mudou(pl,r.nova) RS.Remotes.FishdexUpdated:FireClient(pl,p.SpeciesId,a) return r
end
local function tenta(f) for i=1,3 do local ok,r=pcall(f) if ok then return true,r end task.wait(i) end return false end
-- recorde global por espécie. Pode demorar: chame em task.spawn. devolve {global,pos}
local mem={}
function X.Global(pl,id,kg)
	local v=math.floor(kg*100+0.5) local uid=tostring(pl.UserId)
	if STUDIO then local m=mem[id] or {} mem[id]=m local novo=topo(id,kg,pl.DisplayName) m[uid]=math.max(m[uid] or 0,v) local pos=1 for u,x in m do if u~=uid and x>m[uid] then pos+=1 end end return {global=novo,pos=pos} end
	local ods if not pcall(function() ods=DSS:GetOrderedDataStore("Recorde_"..id) end) then return nil end
	local lida,pag=tenta(function() return ods:GetSortedAsync(false,100):GetCurrentPage() end) if not lida then return nil end
	local t=pag[1] and pag[1].value or 0 local meu=v for _,x in pag do if x.key==uid then meu=math.max(meu,x.value) end end
	if not tenta(function() ods:UpdateAsync(uid,function(a) return math.max(a or 0,v) end) end) then return nil end
	if v>t then topo(id,kg,pl.DisplayName) end local pos=1 for _,x in pag do if x.key~=uid and x.value>meu then pos+=1 end end return {global=v>t,pos=pos<=100 and pos or nil}
end
-- atualiza os líderes aos poucos, uma espécie por vez
if not STUDIO then task.spawn(function() local ids={} for id in FD.Especies do ids[#ids+1]=id end while true do for _,id in ids do if #Players:GetPlayers()>0 then local ok,p=pcall(function() return DSS:GetOrderedDataStore("Recorde_"..id):GetSortedAsync(false,1):GetCurrentPage()[1] end) if ok and p then local n="?" pcall(function() n=Players:GetNameFromUserIdAsync(tonumber(p.key)) end) topo(id,p.value/100,n) end end task.wait(12) end end end) end
return X
