-- FishingCameraController: tremor, campo de visão e cenas. Fora das cenas a câmera continua do jogador.
local Run=game:GetService("RunService") local C=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FishingConfig"))
local K={fov=70,alvo=70,tr=0,t=0,cena=nil,soco=0,volta=0}
local function cam() return workspace.CurrentCamera end
function K.Tremer(x) K.tr=math.min(1.4,math.max(K.tr,x*C.Tremor)) end
function K.FOV(x) K.alvo=x or 70 end
function K.Soco(x) K.soco=x end -- pulo curto no campo de visão
-- fn(t,dt) -> CFrame, FOV
function K.Cena(fn) local c=cam() if not K.cena then K.antes=c.CFrame end K.cena=fn K.tc=0 c.CameraType=Enum.CameraType.Scriptable end
function K.Sair(t) if not K.cena then return end K.cena=nil local c=cam() K.de=c.CFrame K.deF=c.FieldOfView K.dur=t or 0.4 K.volta=K.dur c.CameraType=Enum.CameraType.Custom end
Run:BindToRenderStep("PescaCamera",Enum.RenderPriority.Camera.Value+5,function(dt)
	local c=cam() if not c then return end K.t+=dt
	if K.cena then K.tc+=dt local ok,cf,f=pcall(K.cena,K.tc,dt) if ok and cf then c.CFrame=cf c.FieldOfView=f or 70 K.fov=f or 70 end
	else
		K.fov+=(K.alvo-K.fov)*math.min(1,dt*7) K.soco*=math.exp(-dt*9)
		if math.abs(K.fov-70)>0.05 or math.abs(K.soco)>0.05 or K.volta>0 then c.FieldOfView=K.fov+K.soco elseif c.FieldOfView~=70 then c.FieldOfView=70 end
		if K.volta>0 then K.volta-=dt local a=math.clamp(K.volta/K.dur,0,1) a=a*a*(3-2*a) c.CFrame=c.CFrame:Lerp(K.de,a) c.FieldOfView=c.FieldOfView+(K.deF-c.FieldOfView)*a end
	end
	if K.tr>0.002 then local a=K.tr*K.tr local t=K.t*24 c.CFrame*=CFrame.new(math.noise(t,1)*a*0.9,math.noise(t,7)*a*0.9,0)*CFrame.Angles(math.noise(t,13)*a*0.045,math.noise(t,19)*a*0.045,math.noise(t,29)*a*0.06) K.tr=math.max(0,K.tr-dt*1.9) end
end)
return K
