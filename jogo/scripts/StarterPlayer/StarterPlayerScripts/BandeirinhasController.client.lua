-- BandeirinhasController: vento nas bandeirinhas. A corda balança de leve e cada bandeira ondula; na tempestade, bem mais forte.
local CS=game:GetService("CollectionService") local Run=game:GetService("RunService") local W=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("WorldConfig"))
local TAG,LONGE="VaralBandeirinhas",190 local V,UP=Vector3.new,Vector3.yAxis local lista={}
local function add(g) task.defer(function()
	local A,B,s=g:GetAttribute("A"),g:GetAttribute("B"),g:GetAttribute("Curva") local c=g:WaitForChild("Corda",20) if not A or not c then return end local L=(B-A).Magnitude local dir=(B-A).Unit local C=L/3 local sn=s/(0.75*C)
	lista[g]={g=g,A=A,B=B,dir=dir,lado=dir:Cross(UP).Unit,C=C,sn=sn,cs=math.sqrt(1-sn*sn),a0=c:WaitForChild("A0",10),a1=c:WaitForChild("A1",10),m=(A+B)/2,f={},k=A.X*0.13+A.Z*0.31} end) end
for _,g in CS:GetTagged(TAG) do add(g) end CS:GetInstanceAddedSignal(TAG):Connect(add) CS:GetInstanceRemovedSignal(TAG):Connect(function(g) lista[g]=nil end)
local t,ac,forca=0,0,0.5
Run.RenderStepped:Connect(function(dt)
	ac+=dt if ac<1/30 then return end local d=ac ac=0 local cl=W.Clima[workspace:GetAttribute("Clima") or "Limpo"] or W.Clima.Limpo forca+=(cl.vento-forca)*math.min(1,d*0.6) t+=d*(0.8+forca*0.55)
	local cam=workspace.CurrentCamera.CFrame.Position local ps,cs={},{}
	for g,q in lista do if (q.m-cam).Magnitude<LONGE and q.a0 and q.a1 then
		local raj=0.65+0.35*math.sin(t*0.43+q.k) -- rajadas
		local phi=math.clamp((0.07*forca+0.05*forca*math.sin(t*1.5+q.k))*raj,-0.9,0.9) local baixo=-UP*math.cos(phi)+q.lado*math.sin(phi) local h0,h1=q.dir*q.cs+baixo*q.sn,q.dir*q.cs-baixo*q.sn
		q.a0.WorldCFrame=CFrame.fromMatrix(q.A,h0,q.lado:Cross(h0).Unit) q.a1.WorldCFrame=CFrame.fromMatrix(q.B,h1,q.lado:Cross(h1).Unit) local p1,p2=q.A+h0*q.C,q.B-h1*q.C
		for _,f in g:GetChildren() do if f.Name=="Bandeira" then local u=f:GetAttribute("T") local w=1-u local p=q.A*(w*w*w)+p1*(3*w*w*u)+p2*(3*w*u*u)+q.B*(u*u*u)
			local ang=(0.16*forca+(0.10+0.16*forca)*math.sin(t*3.1+u*13+q.k)+0.05*forca*math.sin(t*7.3+u*31))*raj local torce=0.12*forca*math.sin(t*4.1+u*19+q.k)
			ps[#ps+1]=f cs[#cs+1]=CFrame.fromMatrix(p,q.dir,UP)*CFrame.Angles(math.clamp(ang,-1.1,1.1),torce,torce*0.5)*CFrame.new(0,-f.Size.Y/2,0) end end end end
	if #ps>0 then workspace:BulkMoveTo(ps,cs,Enum.BulkMoveMode.FireCFrameChanged) end
end)
