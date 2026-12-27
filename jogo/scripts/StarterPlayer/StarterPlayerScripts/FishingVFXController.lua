-- FishingVFXController: splash, gotas, anéis, bolhas, selo das marés e sons. Tudo local.
local RS=game:GetService("ReplicatedStorage") local TS=game:GetService("TweenService") local Deb=game:GetService("Debris") local SS=game:GetService("SoundService")
local C=require(RS:WaitForChild("Shared"):WaitForChild("FishingConfig")) local I=C.Img
local FX=RS:WaitForChild("Assets"):WaitForChild("FishingFX") local pasta=workspace:WaitForChild("FishingVFX")
local X={Pasta=pasta,Y=0.62}
local NS,NK,NR=NumberSequence.new,NumberSequenceKeypoint.new,NumberRange.new local V=Vector3.new
local function base(pos,vida) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=V(0.2,0.2,0.2) p.CFrame=CFrame.new(pos) p.Parent=pasta if vida then Deb:AddItem(p,vida) end return p end
X.Base=base
local function emi(par,t) local e=Instance.new("ParticleEmitter") e.Enabled=false e.Rate=0 for k,v in t do e[k]=v end e.Parent=par return e end
X.Emissor=emi
local function tw(o,t,p,st,dir) local x=TS:Create(o,TweenInfo.new(t,st or Enum.EasingStyle.Quad,dir or Enum.EasingDirection.Out),p) x:Play() return x end
-- pool: ondas, colunas e coroas voltam para a prateleira em vez de serem destruídas
local prat={}
function X.Pega(n) local l=prat[n] if not l then l={} prat[n]=l end local m=table.remove(l) if not m then m=FX[n]:Clone() end m.Transparency=0 m.Material=Enum.Material.SmoothPlastic m.TextureID=FX[n].TextureID m.Color=FX[n].Color m.Size=FX[n].Size m.Parent=pasta return m end
function X.Larga(m,t) local function f() if m.Parent==pasta then m.Parent=nil local l=prat[m.Name] if #l<14 then l[#l+1]=m else m:Destroy() end end end if t then task.delay(t,f) else f() end end
function X.Dose(n) return math.max(1,math.floor(n*C.Particulas+0.5)) end
local BRANCO=ColorSequence.new(Color3.fromRGB(232,250,255))

function X.Anel(pos,tam,dur,n,cor)
	local p=base(V(pos.X,X.Y,pos.Z),dur*(n or 1)+1.5)
	local e=emi(p,{Texture=I.Anel,Speed=NR(0.01),EmissionDirection=Enum.NormalId.Top,Orientation=Enum.ParticleOrientation.VelocityPerpendicular,Lifetime=NR(dur),Size=NS(tam*0.12,tam),Transparency=NS({NK(0,0.15),NK(0.6,0.55),NK(1,1)}),LightInfluence=0.6,LightEmission=0.25,Color=cor and ColorSequence.new(cor) or BRANCO,Rotation=NR(0,360)})
	for i=0,(n or 1)-1 do task.delay(i*dur*0.28,function() if e.Parent then e:Emit(1) end end) end
end
-- k: tamanho do splash (1 = anzol, 6 = leviatã)
function X.Splash(pos,k,gotas,cor)
	local P=V(pos.X,X.Y-0.1,pos.Z) local p=base(P,2.6) local s=math.sqrt(k)
	local c=cor and ColorSequence.new(cor:Lerp(Color3.new(1,1,1),0.55)) or BRANCO
	emi(p,{Texture=I.Gota,Lifetime=NR(0.45*s,0.95*s),Speed=NR(9*s,21*s),SpreadAngle=Vector2.new(26,26),EmissionDirection=Enum.NormalId.Top,Acceleration=V(0,-52,0),Size=NS({NK(0,0.11*s+0.06),NK(0.7,0.085*s+0.03),NK(1,0)}),Transparency=NS({NK(0,0.2),NK(0.75,0.35),NK(1,1)}),LightInfluence=0.7,LightEmission=0.25,Color=c,Orientation=Enum.ParticleOrientation.VelocityParallel}):Emit(X.Dose((gotas or 14)*1.5))
	emi(p,{Texture=I.Nevoa,Lifetime=NR(0.35,0.7*s),Speed=NR(2*s,6*s),SpreadAngle=Vector2.new(60,60),EmissionDirection=Enum.NormalId.Top,Acceleration=V(0,-9,0),Drag=2,Size=NS(0.7*k^0.8,2.6*k^0.8),Transparency=NS({NK(0,0.55),NK(1,1)}),LightInfluence=0.8,Color=c,Rotation=NR(0,360)}):Emit(X.Dose(3+k*1.6))
	local m=X.Pega("CoroaAgua") local r,a=0.75*k^0.85,0.62*k^0.8 m.Size=V(r*0.8,a*0.2,r*0.8) m.Transparency=0.12 m.CFrame=CFrame.new(P+V(0,a*0.1,0))*CFrame.Angles(0,math.random()*6,0) X.Larga(m,1.4*s)
	local alto=m:GetAttribute("Alt")*a local lar=r*2.6
	tw(m,0.16*s,{Size=V(lar,alto,lar),CFrame=m.CFrame+V(0,alto*0.45,0)},Enum.EasingStyle.Back)
	task.delay(0.17*s,function() if m.Parent then tw(m,0.34*s,{Size=V(lar*1.5,alto*0.12,lar*1.5),CFrame=CFrame.new(P)*m.CFrame.Rotation,Transparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In) end end)
	X.Anel(pos,4.5*k^0.8,0.9*s,k>1.5 and 3 or 2,cor)
end
function X.Coluna(pos,alt,larg,dur,cor)
	local m=X.Pega("ColunaAgua") local P=V(pos.X,X.Y-0.4,pos.Z) m.Size=V(larg*0.6,0.4,larg*0.6) m.Transparency=0.34 m.CFrame=CFrame.new(P) if cor then m.TextureID="" m.Color=cor end X.Larga(m,dur+0.1)
	tw(m,dur*0.3,{Size=V(larg,alt,larg),CFrame=CFrame.new(P+V(0,alt/2,0))*CFrame.Angles(0,1.2,0)},Enum.EasingStyle.Back)
	task.delay(dur*0.38,function() if m.Parent then tw(m,dur*0.6,{Size=V(larg*1.7,alt*0.1,larg*1.7),CFrame=CFrame.new(P)*CFrame.Angles(0,2.4,0),Transparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In) end end)
end
function X.Onda(pos,raio,dur,alt,cor)
	local m=X.Pega("OndaAnel") local P=V(pos.X,X.Y-0.15,pos.Z) m.Size=V(2,alt or 1,2) m.Transparency=0.1 m.CFrame=CFrame.new(P+V(0,(alt or 1)/2,0)) if cor then m.TextureID="" m.Color=cor m.Material=Enum.Material.Neon m.Transparency=0.35 end X.Larga(m,dur+0.1)
	tw(m,dur,{Size=V(raio*2,(alt or 1)*0.15,raio*2),CFrame=CFrame.new(P),Transparency=1},Enum.EasingStyle.Quart)
end
function X.Bolhas(pos,n)
	local p=base(V(pos.X,X.Y-0.25,pos.Z),2.4)
	emi(p,{Texture=I.Anel,Lifetime=NR(0.5,1.2),Speed=NR(0.4,1.4),SpreadAngle=Vector2.new(80,80),EmissionDirection=Enum.NormalId.Top,Drag=3,Size=NS({NK(0,0.08),NK(0.7,0.34),NK(1,0.42)}),Transparency=NS({NK(0,0.2),NK(0.8,0.3),NK(1,1)}),LightInfluence=0.6,LightEmission=0.3}):Emit(n or 6)
end
function X.Faiscas(pos,cor,cor2,n,vel,raio)
	local p=base(pos,3.2) p.Size=V(raio or 1,raio or 1,raio or 1)
	emi(p,{Texture=I.Cintilar,Lifetime=NR(0.6,1.7),Speed=NR(vel*0.3,vel),SpreadAngle=Vector2.new(180,180),Drag=2.4,Acceleration=V(0,2.5,0),Size=NS({NK(0,0),NK(0.2,0.75),NK(1,0)}),LightEmission=1,LightInfluence=0,Color=ColorSequence.new(cor,cor2 or cor),RotSpeed=NR(-140,140),Rotation=NR(0,360)}):Emit(X.Dose(n))
end
-- raios girando atrás do peixe (sempre virados para a câmera)
function X.Raios(cor,tam)
	local p=base(V(0,-50,0)) local g=Instance.new("BillboardGui") g.Size=UDim2.fromScale(tam,tam) g.LightInfluence=0 g.Brightness=1.1 g.AlwaysOnTop=false g.Adornee=p g.Parent=p
	local l={} for i=1,2 do local im=Instance.new("ImageLabel") im.BackgroundTransparency=1 im.AnchorPoint=Vector2.new(0.5,0.5) im.Position=UDim2.fromScale(0.5,0.5) im.Size=UDim2.fromScale(i==1 and 1 or 0.72,i==1 and 1 or 0.72) im.Image=I.Raios im.ImageColor3=cor im.ImageTransparency=1 im.Parent=g l[i]=im end
	local b=Instance.new("ImageLabel") b.BackgroundTransparency=1 b.AnchorPoint=Vector2.new(0.5,0.5) b.Position=UDim2.fromScale(0.5,0.5) b.Size=UDim2.fromScale(0.75,0.75) b.Image=I.Brilho b.ImageColor3=cor b.ImageTransparency=1 b.ZIndex=0 b.Parent=g
	return {Step=function(pos,a,t) p.CFrame=CFrame.new(pos) l[1].Rotation=t*16 l[2].Rotation=-t*24 l[1].ImageTransparency=1-a*0.85 l[2].ImageTransparency=1-a*0.65 b.ImageTransparency=1-a*0.5 end,Fim=function() p:Destroy() end}
end
-- selo das marés: dois discos de luz girando na água
local CP=game:GetService("ContentProvider")
function X.Selo(pos,cor,cor2)
	local pronta=CP:GetAssetFetchStatus(I.Selo)==Enum.AssetFetchStatus.Success
	local p=base(V(pos.X,X.Y+0.12,pos.Z)) local d={}
	for i=1,2 do
		local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Parent=p b.Parent=p
		local q=Instance.new("Beam") q.Texture=I.Selo q.TextureMode=Enum.TextureMode.Stretch q.TextureSpeed=0 q.TextureLength=1 q.FaceCamera=false q.LightEmission=1 q.LightInfluence=0 q.Brightness=3.2 q.Segments=1 q.ZOffset=4 q.Color=ColorSequence.new(i==1 and cor or cor2) q.Transparency=NS(1) q.Attachment0=a q.Attachment1=b q.Parent=p d[i]={a=a,b=b,q=q}
	end
	return {Step=function(r,al,t) if not pronta then pronta=CP:GetAssetFetchStatus(I.Selo)==Enum.AssetFetchStatus.Success al=0 end for i,x in d do local R=i==1 and r or r*0.58 local an=(i==1 and 0.35 or -0.6)*t local dir=V(math.cos(an),0,math.sin(an)) local y=V(0,i*0.06,0)
			local rot=CFrame.fromMatrix(Vector3.zero,dir,dir:Cross(Vector3.yAxis)) x.a.CFrame=rot+(-dir*R+y) x.b.CFrame=rot+(dir*R+y) x.q.Width0=R*2 x.q.Width1=R*2 x.q.Transparency=NS(1-al) end end,Fim=function() p:Destroy() end}
end

-- disco deitado na água com qualquer textura (redemoinho, sombra do vórtice...)
function X.Disco(tex,cor,luz,brilho,z)
	local p=base(V(0,-60,0)) local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Parent=p b.Parent=p
	local q=Instance.new("Beam") q.Texture=tex q.TextureMode=Enum.TextureMode.Stretch q.TextureSpeed=0 q.TextureLength=1 q.FaceCamera=false q.LightEmission=luz q.LightInfluence=1-luz q.Brightness=brilho or 1 q.Segments=1 q.ZOffset=z or 4 q.Color=ColorSequence.new(cor) q.Transparency=NS(1) q.Attachment0=a q.Attachment1=b q.Parent=p local ok=false
	return {q=q,Step=function(pos,r,al,an) if not ok then ok=CP:GetAssetFetchStatus(tex)==Enum.AssetFetchStatus.Success al=ok and al or 0 end p.CFrame=CFrame.new(pos) local d=V(math.cos(an),0,math.sin(an)) local rot=CFrame.fromMatrix(Vector3.zero,d,d:Cross(Vector3.yAxis)) a.CFrame=rot+(-d*r) b.CFrame=rot+(d*r) q.Width0=r*2 q.Width1=r*2 q.Transparency=NS(1-math.clamp(al,0,1)) q.Enabled=al>0.004 end,Fim=function() p:Destroy() end}
end
-- disco em SurfaceGui: para manchas escuras, que no Beam deixavam aparecer o quadrado da textura
function X.Mancha(tex,cor)
	local p=base(V(0,-60,0)) p.Transparency=1 local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Top g.Adornee=p g.LightInfluence=0 g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize g.CanvasSize=Vector2.new(512,512) g.Enabled=false g.Parent=p
	local i=Instance.new("ImageLabel") i.BackgroundTransparency=1 i.Size=UDim2.fromScale(1,1) i.Image=tex i.ImageColor3=cor i.ImageTransparency=1 i.Parent=g
	return {Step=function(pos,r,al,an) g.Enabled=al>0.004 if al>0.004 then p.Size=V(r*2,0.05,r*2) p.CFrame=CFrame.new(pos)*CFrame.Angles(0,-an,0) i.ImageTransparency=1-math.clamp(al,0,1) end end,Fim=function() p:Destroy() end}
end
-- ===== som =====
local grupo=SS:FindFirstChild("Pesca") or Instance.new("SoundGroup") grupo.Name="Pesca" grupo.Volume=1 grupo.Parent=SS
local gA=Instance.new("SoundGroup") gA.Name="Ambiente" gA.Volume=1 gA.Parent=grupo
function X.Silencio(v,t) tw(gA,t or 0.4,{Volume=v}) end
local gN=Instance.new("SoundGroup") gN.Name="Notas" gN.Volume=0.9 gN.Parent=grupo local rv=Instance.new("ReverbSoundEffect") rv.DecayTime=2.2 rv.WetLevel=-7 rv.DryLevel=0 rv.Parent=gN
function X.Som(n,o) o=o or {} local d=C.Som[n] if not d then return end
	local s=Instance.new("Sound") s.SoundId="rbxassetid://"..d[1] s.Volume=d[2]*(o.vol or 1) s.PlaybackSpeed=(o.tom or 1)*(o.fixo and 1 or 0.96+math.random()*0.08) s.SoundGroup=grupo s.RollOffMaxDistance=140 s.RollOffMinDistance=14
	if o.pos then s.Parent=base(o.pos,12) else s.Parent=grupo end s.TimePosition=o.ini or 0 s:Play() Deb:AddItem(s,o.dur or 12) if o.some then task.delay(o.some,function() if s.Parent then tw(s,1.2,{Volume=0}) end end) end return s end
-- som curto de cada nível de vara, por cima dos sons normais da pesca
local VARA={[3]={Lance={12,19},Fisgou={12,19,24}},[4]={Lance={24,28},Fisgou={24,31,36}},[5]={Lance={-5},Fisgou={-12,-5}},[6]={Lance={19,26,31},Fisgou={7,19,31}}}
function X.SomVara(n,q) local v=VARA[n] and VARA[n][q] if not v then return end X.Notas(v,0.05,0.16) if q=="Fisgou" and n==6 then X.Som("Raio",{vol=0.22,tom=1.7,some=0.2,dur=2}) elseif q=="Fisgou" and n==5 then X.Som("Bolhas",{vol=1.4,tom=0.6,dur=2}) end end
function X.Laco(n,vol) local d=C.Som[n] local s=Instance.new("Sound") s.Name=n s.SoundId="rbxassetid://"..d[1] s.Looped=true s.Volume=0 s.SoundGroup=n=="Mar" and gA or grupo s.Parent=grupo s:SetAttribute("V",d[2]*(vol or 1)) return s end
-- melodia curta feita de notas (semitons), sem depender de arquivo externo
function X.Notas(lista,passo,vol)
	for i,n in lista do task.delay((i-1)*passo,function() local s=Instance.new("Sound") s.SoundId="rbxasset://sounds/electronicpingshort.wav" s.PlaybackSpeed=2^(n/12) s.Volume=(vol or 0.4) s.SoundGroup=gN s.Parent=gN s:Play() Deb:AddItem(s,3) end) end
end
-- aquece as texturas também como Beam: só depois disso elas aparecem prontas no primeiro uso
task.spawn(function() local p=base(V(0,0,0)) local n=0 for _,k in {"Gota","Raios","Selo","Anel","Brilho","Nevoa","Cintilar","Redemoinho","Vortice","Aurora","Relampago","Floco","FaixaNome"} do local i=I[k] n+=1 local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Position=V(-0.05+n*0.012,0,0) b.Position=V(-0.045+n*0.012,0,0) a.Parent=p b.Parent=p local q=Instance.new("Beam") q.Texture=i q.Width0=0.005 q.Width1=0.005 q.FaceCamera=true q.Transparency=NS(0.985) q.Attachment0=a q.Attachment1=b q.Parent=p end
	local t=0 while t<45 do t+=game:GetService("RunService").RenderStepped:Wait() local c=workspace.CurrentCamera p.CFrame=c.CFrame*CFrame.new(0,0,-1.2) end p:Destroy() end)
task.spawn(function() local l={} for _,d in C.Som do local s=Instance.new("Sound") s.SoundId="rbxassetid://"..d[1] l[#l+1]=s end -- imagens ficam aquecidas numa tela invisível: um Beam sem textura carregada aparece como retângulo sólido
	local g=Instance.new("ScreenGui") g.Name="PescaTexturas" g.ResetOnSpawn=false g.DisplayOrder=-10 g.Parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") for _,i in I do local q=Instance.new("ImageLabel") q.BackgroundTransparency=1 q.ImageTransparency=0.995 q.Size=UDim2.fromOffset(i==I.Selo and 256 or 64,i==I.Selo and 256 or 64) q.Image=i q.Parent=g l[#l+1]=q end for _,m in FX:GetChildren() do l[#l+1]=m end pcall(function() game:GetService("ContentProvider"):PreloadAsync(l) end) end)
return X
