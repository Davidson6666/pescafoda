-- CastValidator: confere vara, posição e força, e refaz a trajetória no servidor.
local RS=game:GetService("ReplicatedStorage") local CS=game:GetService("CollectionService")
local C=require(RS.Shared.FishingConfig) local T=require(RS.Shared.Modules.Trajectory) local A=require(script.Parent.AntiExploitFishingService)
local V={}
function V.Vara(char)
	local t=char and char:FindFirstChildWhichIsA("Tool") local n=t and t:GetAttribute("Vara")
	local m=n and RS.Assets.FishingGear.Rods:FindFirstChild(n) if m then return t,m end
end
-- zona pescável com maior prioridade no ponto (parts com a tag ZonaPesca)
function V.Zona(p)
	local best,bp for _,z in CS:GetTagged("ZonaPesca") do local r=z:GetAttribute("Raio") or z.Size.X/2 local d=(z.Position.X-p.X)^2+(z.Position.Z-p.Z)^2 local pr=z:GetAttribute("Prioridade") or 0 if d<r*r and (not best or pr>bp) then best,bp=z,pr end end
	return best
end
function V.Validar(pl,dir,forca,pos)
	if not (A.Vec(dir) and A.Num(forca) and A.Vec(pos)) then return nil end
	local ch=pl.Character local h=ch and ch:FindFirstChildOfClass("Humanoid") local r=ch and ch:FindFirstChild("HumanoidRootPart")
	if not r or not h or h.Health<=0 then return nil end
	local tool,modelo=V.Vara(ch) if not tool then return nil end
	if (r.Position-pos).Magnitude>C.Lance.FolgaPosicao then return nil end
	local d=Vector3.new(dir.X,0,dir.Z) if d.Magnitude<0.5 then return nil end d=d.Unit
	local s=T.Simular(pos,d,math.clamp(forca,0,1),T.Ignorar(ch)) s.dir=d s.vara=modelo
	if s.ok then
		if (s.ponto-r.Position).Magnitude>C.Lance.DistMax then s.ok=false s.motivo="longe" end
		s.zona=V.Zona(s.ponto) if not s.zona then s.ok=false s.motivo="semzona" end
	end
	return s
end
return V
