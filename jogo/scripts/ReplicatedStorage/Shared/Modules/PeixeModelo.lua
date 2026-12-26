-- PeixeModelo: cria o peixe já com a evolução visual do exemplar.
-- Normal > Grande > Gigante > Troféu > Lendário > Mítico. Gigante para cima usa outra malha (Assets.FishGigantes):
-- dorso mais alto, nadadeiras maiores, cicatrizes, manchas e filete dourado. Aura só em Lendário e Mítico.
local RS=game:GetService("ReplicatedStorage") local L=game:GetService("Lighting")
local C=require(RS.Shared.FishingConfig) local I=C.Img local P={}
local NK,NS,NR=NumberSequenceKeypoint.new,NumberSequence.new,NumberRange.new
local ORD={Normal=1,Grande=2,Gigante=3,["Troféu"]=4,["Lendário"]=5,["Mítico"]=6}
P.Ordem=ORD
local COR={["Lendário"]=Color3.fromRGB(255,196,70),["Mítico"]=Color3.fromRGB(64,240,226)}
local TEMA={fantasma=Color3.fromRGB(110,190,255),imperatriz=Color3.fromRGB(214,130,255),leviata=Color3.fromRGB(60,232,255)}
local function noite() local h=L.ClockTime return h>=18.3 or h<5.9 end
local function emissor(p,t) local e=Instance.new("ParticleEmitter") e.LightEmission=1 e.LightInfluence=0 e.Speed=NR(0.1,0.5) e.SpreadAngle=Vector2.new(180,180) e.Shape=Enum.ParticleEmitterShape.Box e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume for k,v in t do e[k]=v end e.Rate*=C.Particulas e.Parent=p return e end
-- procura o modelo. forma "Gigante" usa a malha especial se existir
function P.Fonte(modelo,categoria) if not modelo then return nil end local g=(ORD[categoria] or 1)>=3 and RS.Assets:FindFirstChild("FishGigantes") return (g and g:FindFirstChild(modelo)) or RS.Assets.Fish:FindFirstChild(modelo,true) end
-- uma peça invisível do tamanho do corpo, só para as partículas nascerem em volta do peixe
local function volume(m) local r=m.PrimaryPart local _,e=m:GetBoundingBox() local v=Instance.new("Part") v.Name="Volume" v.Transparency=1 v.CanCollide=false v.CanQuery=false v.CanTouch=false v.Massless=true v.CastShadow=false v.Size=Vector3.new(math.max(0.3,e.X*0.55),math.max(0.3,e.Y*0.55),e.Z*0.8) v.CFrame=r.CFrame local w=Instance.new("Weld") w.Part0=r w.Part1=v w.Parent=v v.Parent=m return v,e end
-- detalhes vivos da espécie: névoa do fantasma, luz do cavalo-marinho e rastro da enguia só no escuro
function P.Vida(m,forca)
	local est=m:GetAttribute("Estilo") if not forca and not noite() then return end local v
	if est=="fantasma" then local e v,e=volume(m) local t=e.Z emissor(v,{Name="Nevoa",Texture=I.Nevoa,Rate=9,Lifetime=NR(1.6,2.8),Color=ColorSequence.new(Color3.fromRGB(120,190,255)),Size=NS({NK(0,t*0.10),NK(1,t*0.28)}),Transparency=NS({NK(0,1),NK(0.3,0.78),NK(1,1)}),LightEmission=0.5,RotSpeed=NR(-20,20),Rotation=NR(0,360)})
	elseif est=="cavalo" then local e v,e=volume(m) emissor(v,{Name="Luzinhas",Texture=I.Brilho,Rate=5,Lifetime=NR(1.2,2),Color=ColorSequence.new(Color3.fromRGB(120,250,255)),Size=NS({NK(0,0),NK(0.4,e.Y*0.05),NK(1,0)}),Acceleration=Vector3.new(0,0.5,0)})
	elseif est=="enguia" then local ml=m:FindFirstChild("Malha") local b=ml and ml:FindFirstChild("Tail_Base",true) if b then local h=m:GetScale()*0.35 local a0,a1=Instance.new("Attachment"),Instance.new("Attachment") a0.Position=Vector3.new(0,0,h) a1.Position=Vector3.new(0,0,-h) a0.Parent=b a1.Parent=b local tr=Instance.new("Trail") tr.Name="Rastro" tr.Attachment0=a0 tr.Attachment1=a1 tr.Lifetime=0.7 tr.LightEmission=1 tr.LightInfluence=0 tr.Color=ColorSequence.new(Color3.fromRGB(80,245,255),Color3.fromRGB(150,90,255)) tr.Transparency=NS(0.35,1) tr.WidthScale=NS(1,0) tr.Parent=ml end end
end
-- partículas e brilho conforme a categoria do exemplar
function P.Evoluir(m,categoria,raridade)
	local n=ORD[categoria] or 1 local topo=raridade=="Lendário" and 5 or raridade=="Mítico" and 6 or 0 local est=m:GetAttribute("Estilo") m:SetAttribute("Categoria",categoria)
	for _,d in m:GetDescendants() do if d:IsA("MeshPart") then if d.Name=="Malha" then d.Reflectance=({0.02,0.03,0.045,0.06,0.07,0.08})[math.max(n,topo)] elseif d.Name=="Brilho" and n>=2 then d.Color=d.Color:Lerp(Color3.new(1,1,1),math.min(0.35,n*0.06)) end end end
	if n<4 and topo==0 then return end local v,e=volume(m) local t=math.max(e.X,e.Y,e.Z)
	if n==4 then emissor(v,{Name="Ouro",Texture=I.Cintilar,Rate=7,Lifetime=NR(0.5,0.9),Color=ColorSequence.new(Color3.fromRGB(255,226,130)),Size=NS({NK(0,0),NK(0.5,t*0.055),NK(1,0)})}) end
	local k=math.max(n>=5 and n or 0,topo) if k>=5 then local cor=TEMA[est] or COR[k==6 and "Mítico" or "Lendário"]
		emissor(v,{Name="Aura",Texture=I.Brilho,Rate=k==6 and 12 or 8,Lifetime=NR(1,1.7),Color=ColorSequence.new(cor),Size=NS({NK(0,0),NK(0.4,t*0.05),NK(1,0)}),Acceleration=Vector3.new(0,1.2,0)})
		emissor(v,{Name="Faisca",Texture=I.Cintilar,Rate=k==6 and 8 or 5,Lifetime=NR(0.5,0.9),Color=ColorSequence.new(cor:Lerp(Color3.new(1,1,1),0.5)),Size=NS({NK(0,0),NK(0.5,t*0.05),NK(1,0)})})
		local l=Instance.new("PointLight") l.Name="LuzAura" l.Color=cor l.Range=math.clamp(t*1.3,8,24) l.Brightness=noite() and 1 or 0.35 l.Shadows=false l.Parent=v end
end
-- baixa malha e textura das duas formas enquanto o peixe ainda está lutando, para nunca aparecer cinza na captura
local prontos={} function P.Preparar(modelo) if not modelo or prontos[modelo] then return end prontos[modelo]=true task.spawn(function() local l={} for _,c in {"Normal","Gigante"} do local s=P.Fonte(modelo,c) if s then for _,d in s:GetDescendants() do if d:IsA("MeshPart") then l[#l+1]=d end end end end pcall(function() game:GetService("ContentProvider"):PreloadAsync(l) end) end) end
-- clone pronto para cena: tamanho certo, sem colisão, com evolução. devolve modelo e escala usada
function P.Criar(modelo,comp,categoria,raridade,simples)
	local src=P.Fonte(modelo,categoria) if not src then return nil,1 end local m=src:Clone() local _,e=m:GetBoundingBox() local k=comp/math.max(e.X,e.Y,e.Z) m:ScaleTo(k) for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.CanCollide=false d.CanQuery=false d.CanTouch=false end end
	if not simples then P.Evoluir(m,categoria or "Normal",raridade) P.Vida(m) end return m,k
end
return P
