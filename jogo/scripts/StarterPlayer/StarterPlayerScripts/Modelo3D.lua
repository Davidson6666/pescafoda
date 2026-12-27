-- Modelo3D: barco ou vara girando dentro de uma tela. local m=Modelo3D.novo(pai,{Size=...,Position=...}); m.Mostrar("Barcos",id); m.Parar()
-- Dá para girar com o dedo ou o mouse. Só trabalha enquanto está visível.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local V=Vector3.new
local A=RS:WaitForChild("Assets") local M={}
function M.novo(pai,props)
	local vp=Instance.new("ViewportFrame") vp.Name="Modelo3D" vp.BackgroundTransparency=1 vp.Ambient=Color3.fromRGB(196,206,222) vp.LightColor=Color3.fromRGB(255,246,230) vp.LightDirection=V(-0.6,-1,-0.7) vp.Active=true for k,v in props do vp[k]=v end vp.Parent=pai
	local cam=Instance.new("Camera") cam.FieldOfView=26 cam.Parent=vp vp.CurrentCamera=cam
	local s={vp=vp} local mod,centro,raio,vara,con,tam local a,vel,puxa=0,0.7,nil
	local function passo(dt) if not mod or not vp.Visible then return end if not puxa then a+=vel*dt vel+=((vel>=0 and 0.7 or -0.7)-vel)*math.min(1,dt*1.5) end
		local asp=vp.AbsoluteSize.X/math.max(1,vp.AbsoluteSize.Y) local rr=vara and raio or math.max(raio,tam.Z*0.5/math.max(asp,0.6)) local d=rr/math.tan(math.rad(13))+(vara and 0 or tam.Z*0.22) if vara then d*=asp<1 and 1/asp or asp>1.8 and 0.78 or 1 end
		if vara then cam.CFrame=CFrame.new(centro)*CFrame.Angles(0,a,0)*CFrame.Angles(-0.08,0,0)*CFrame.new(0,0,d)*CFrame.Angles(0,0,math.rad(asp>1.5 and 58 or 40))
		else cam.CFrame=CFrame.new(centro)*CFrame.Angles(0,a,0)*CFrame.Angles(-0.34,0,0)*CFrame.new(0,0,d) end end
	function s.Mostrar(tipo,id)
		if s.id==id and mod then vp.Visible=true return true end if mod then mod:Destroy() mod=nil end vara=tipo=="Varas"
		local src=vara and A.FishingGear.Rods:FindFirstChild(id) or A:WaitForChild("BoatPreview"):FindFirstChild(id) if not src then vp.Visible=false s.id=nil return false end
		mod=src:Clone() mod:PivotTo(CFrame.new()) mod.Parent=vp for _,q in mod:GetDescendants() do if q:IsA("BasePart") and q.Name=="LanternGroup" then q.Material=Enum.Material.Neon end end
		local cf,sz=mod:GetBoundingBox() centro=cf.Position tam=sz raio=vara and 3.5 or sz.Y*0.5+sz.Z*0.09 if vara then centro=V(0,2.9,0) end a=vara and 2.4 or 2.45 vel=0.7 vp.ImageTransparency=0 vp.ImageColor3=Color3.new(1,1,1) vp.Visible=true s.id=id passo(0) if not con then con=Run.RenderStepped:Connect(passo) end return true end
	function s.Trancado(b) vp.ImageColor3=b and Color3.fromRGB(120,140,170) or Color3.new(1,1,1) end
	function s.Parar() vp.Visible=false if mod then mod:Destroy() mod=nil end s.id=nil if con then con:Disconnect() con=nil end end
	vp.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then puxa=i.Position.X end end)
	vp.InputChanged:Connect(function(i) if puxa and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position.X-puxa puxa=i.Position.X a-=d*0.012 vel=math.clamp(-d*0.5,-5,5) end end)
	vp.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then puxa=nil end end) vp.MouseLeave:Connect(function() puxa=nil end)
	return s
end
return M
