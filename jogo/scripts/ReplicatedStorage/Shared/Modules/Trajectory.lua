-- Trajectory: a mesma conta roda no cliente (previsão) e no servidor (verdade).
local W=workspace
local C=require(script.Parent.Parent.FishingConfig) local L=C.Lance
local T={}
local function filtro(ign,agua) local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances=ign rp.IgnoreWater=not agua rp.RespectCanCollide=true return rp end
-- ignorar: personagens e o barco em que a pessoa está
function T.Ignorar(char)
	local t={} for _,p in game:GetService("Players"):GetPlayers() do if p.Character then t[#t+1]=p.Character end end
	local h=char and char:FindFirstChildOfClass("Humanoid") local s=h and h.SeatPart
	local b=s and s:FindFirstAncestorOfClass("Model") while b do if game:GetService("CollectionService"):HasTag(b,"Barco") then t[#t+1]=b break end b=b:FindFirstAncestorOfClass("Model") end
	if not b and char then -- em pé no convés também conta
		local r=char:FindFirstChild("HumanoidRootPart") local rp=filtro(t,false) local x=r and W:Raycast(r.Position,Vector3.new(0,-7,0),rp)
		local m=x and x.Instance:FindFirstAncestorOfClass("Model") while m do if game:GetService("CollectionService"):HasTag(m,"Barco") then t[#t+1]=m break end m=m:FindFirstAncestorOfClass("Model") end
	end
	local v=W:FindFirstChild("FishingVFX") if v then t[#t+1]=v end
	return t
end
function T.Origem(pos,dir) local r=CFrame.lookAt(pos,pos+dir) return (r*CFrame.new(L.Saida)).Position end
function T.Vel(dir,forca) local v=L.VelMin+(L.VelMax-L.VelMin)*math.clamp(forca,0,1) local a=math.rad(L.Angulo) return dir*math.cos(a)*v+Vector3.yAxis*math.sin(a)*v end
function T.Em(o,v,t) return o+v*t-Vector3.yAxis*(L.Gravidade*0.5*t*t) end
-- devolve {ok, motivo, ponto, tempo, prof}
function T.Simular(pos,dir,forca,ign)
	local o=T.Origem(pos,dir) local v=T.Vel(dir,forca) local rp,rs=filtro(ign,true),filtro(ign,false)
	-- parede entre o corpo e a ponta da vara
	local h=W:Raycast(pos+Vector3.yAxis*1.5,o-pos-Vector3.yAxis*1.5,rs) if h then return {ok=false,motivo="obstaculo",ponto=h.Position,tempo=0.12,o=o,v=v} end
	local a,dt=o,1/40
	for i=1,160 do
		local b=T.Em(o,v,i*dt) local r=W:Raycast(a,b-a,rp)
		if r then
			local t=(i-1)*dt+dt*((r.Position-a).Magnitude/math.max((b-a).Magnitude,0.01))
			if r.Material==Enum.Material.Water then
				local f=W:Raycast(r.Position+Vector3.yAxis*0.5,Vector3.new(0,-80,0),rs) local prof=f and r.Position.Y-f.Position.Y or 80
				if prof<L.ProfMin then return {ok=false,motivo="raso",ponto=r.Position,tempo=t,o=o,v=v} end
				return {ok=true,ponto=Vector3.new(r.Position.X,0,r.Position.Z),tempo=t,prof=prof,o=o,v=v}
			end
			return {ok=false,motivo=r.Instance:IsA("Terrain") and "terra" or "obstaculo",ponto=r.Position,tempo=t,o=o,v=v}
		end
		a=b if b.Y<-6 then break end
	end
	return {ok=false,motivo="longe",ponto=a,tempo=1.5,o=o,v=v}
end
return T
