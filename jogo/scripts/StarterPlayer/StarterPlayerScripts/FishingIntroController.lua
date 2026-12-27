-- FishingIntroController: ensina a primeira pesca dentro da etapa 2/3 do tutorial. Uma instrução por vez.
-- Lançar > esperar > fisgar (câmera lenta só nesta tela) > segurar > soltar. O servidor guarda o passo em IntroPesca.
local RS=game:GetService("ReplicatedStorage") local TS=game:GetService("TweenService") local pl=game:GetService("Players").LocalPlayer local P=script.Parent
local C=require(RS:WaitForChild("Shared"):WaitForChild("FishingConfig")) local TC=require(RS.Shared:WaitForChild("TutorialConfig")) local E=require(P:WaitForChild("FishingInputController")) local U=require(P:WaitForChild("FishingUIController")) local K=require(P:WaitForChild("FishingCameraController")) local AT=require(P:WaitForChild("FishingActors")) local X=require(P:WaitForChild("FishingVFXController"))
local EN={Txt=TC.TextosPesca} local X1=EN.Txt local g=U.G:WaitForChild("Ensino") local ca,se,an=g.Cartao,g.Seta,g.Anel local cp,tm=U.G.CastPrompt,U.G.TensionMinigame
local TEAL,GOLD,BR=Color3.fromRGB(52,222,206),Color3.fromRGB(255,202,92),Color3.new(1,1,1) local CORAL=Color3.fromRGB(255,120,100)
local function tw(o,t,p,s) TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quart),p):Play() end
function EN.Ativo() return pl:GetAttribute("Tutorial")=="CatchFirstFish" end
local t,atual,licao,seg,solto=0,nil,1,0,0 local zoom,lento=false,0
local function S() return cp.Dica.Escala.Scale end
-- cartão: troca com um pulinho; nil esconde
local function cartao(ch,a,b,forte,pos)
	if not ch then ca.Visible=false end if ch==atual then return end local tinha=atual~=nil atual=ch if not ch then ca.Visible=false return end
	ca.Visible=true ca.L1.Text=a ca.L2.Text=b or "" local dois=(b or "")~="" ca.L1.Position=UDim2.fromOffset(98,dois and 15 or 29)
	ca.L1.TextColor3=forte==2 and Color3.fromRGB(150,180,205) or (ch=="agora" and GOLD or BR) ca.L2.TextColor3=forte==2 and GOLD or TEAL ca.L1.TextSize=ch=="agora" and 27 or 21
	ca.Borda.Color=(ch=="agora" or ch=="solte") and GOLD or TEAL ca.AnchorPoint=Vector2.new(0.5,ch=="agora" and 0 or 1) ca.Position=pos(S())
	local ge=ch~="espera" ca.Icone.Olho.Visible=not ge ca.Icone.Mouse.Visible=ge and not E.Toque and not E.Controle ca.Icone.Dedo.Visible=ge and E.Toque ca.Icone.R2.Visible=ge and E.Controle==true
	ca.Escala.Scale=S()*(tinha and 0.92 or 0.7) tw(ca.Escala,0.26,{Scale=S()*(ch=="agora" and 1.12 or 1)},Enum.EasingStyle.Back)
end
local function alvo(o,seta,anel) -- aponta para um botão de qualquer tela
	if not o or not o.Visible then se.Visible=false an.Visible=false return end local s=S() local p=o.AbsolutePosition-g.AbsolutePosition local z=o.AbsoluteSize local cx,cy=p.X+z.X/2,p.Y+z.Y/2
	se.Visible=seta if seta then se.Escala.Scale=s*1.05 se.Position=UDim2.fromOffset(cx,p.Y-8*s-math.abs(math.sin(t*5))*16*s) end
	an.Visible=anel if anel then local k=(t*0.9)%1 local d=math.max(z.X,z.Y)*(1.02+0.32*k) an.Size=UDim2.fromOffset(d,d) an.Position=UDim2.fromOffset(cx,cy) an.Linha.Transparency=0.25+0.75*k end
end
local embaixo=function(s) return UDim2.new(0.5,0,1,-128*s) end local meio=function(s) return UDim2.new(0.5,0,0.27,88*s) end local naLuta=function(s) return UDim2.new(0.5,0,1,-172*s) end
-- ===== mordida: tudo desacelera por um instante e a câmera chega perto da boia =====
local function normal() if lento>0 then lento=0 AT.Lento=1 for _,e in X.Pasta:GetDescendants() do if e:IsA("ParticleEmitter") then e.TimeScale=1 end end end end
function EN.Mordeu(h)
	lento=TC.Pesca.Apresentacao AT.Lento=0.35 task.defer(function() for _,e in X.Pasta:GetDescendants() do if e:IsA("ParticleEmitter") then e.TimeScale=0.4 end end end)
	if C.Tremor<1 then K.FOV(60) return end -- movimento reduzido: sem mexer a câmera
	local de=workspace.CurrentCamera.CFrame zoom=true
	K.Cena(function(q) local a=math.clamp(q/0.38,0,1) a=1-(1-a)^3 local p=h.pos+Vector3.new(0,1.1,0) local o=de.Position:Lerp(p,0.42)+Vector3.new(0,0.6,0) return de:Lerp(CFrame.lookAt(o,p+Vector3.new(0,(p-o).Magnitude*0.16,0)),a),70-14*a end)
end
function EN.Passo(dt,est,sim,hold,agua)
	local on=EN.Ativo() U.Ensino=on t+=dt
	if lento>0 then lento-=dt if lento<=0 then lento=0.001 normal() end end
	if est~="Hooked" then normal() if zoom then zoom=false K.Sair(0.4) end end
	local livre=on and not pl:GetAttribute("JanelaAberta") and not pl:GetAttribute("CenaAtiva") and not pl:GetAttribute("Festa") g.Visible=livre if not livre then cp.Forca.Position=UDim2.new(0.5,0,1,-172) atual=nil ca.Visible=false return end
	if est~="Fighting" then licao,seg,solto=1,0,0 end
	cp.Forca.Position=UDim2.new(0.5,0,1,-232*S()) local tx=E.Toque and X1.Toque or (E.Controle and X1.Controle or X1.PC)
	if est=="Equipped" and agua and not U.G.FailurePresentation.Visible then cartao("mirar",tx[1],tx[2],1,embaixo) if E.Toque then alvo(cp.Botao,true,true) else local h=pl.PlayerGui:FindFirstChild("HUD") alvo(h and h.FishingToolSlot,false,true) end
	elseif est=="Aiming" then cartao("soltar",tx[1],tx[2],2,embaixo) alvo(E.Toque and cp.Botao or nil,false,true)
	elseif est=="WaitingForBite" or est=="Nibble" then cartao("espera",X1.Espera[1],X1.Espera[2],1,embaixo) alvo(nil)
	elseif est=="Hooked" then cartao("agora",X1.Agora,E.Toque and X1.AgoraToque or (E.Controle and X1.AgoraControle or X1.AgoraPC),1,meio) alvo(tm.Recolher,true,true)
	elseif est=="Fighting" and sim then
		if licao==1 then seg=hold and seg+dt or seg cartao("segure",X1.Segure[1],X1.Segure[2],1,naLuta) alvo(tm.Recolher,not hold,not hold) if seg>0.7 and sim.tensao>62 then licao=2 X.Notas({16,19},0.07,0.3) end
		elseif licao==2 then solto=hold and 0 or solto+dt cartao("solte",X1.Solte[1],X1.Solte[2],1,naLuta) alvo(tm.Painel.Barra.Perigo,true,false) if solto>0.8 then licao=3 X.Notas({16,19,24},0.07,0.3) end
		else cartao(nil) alvo(nil) end
	else cartao(nil) alvo(nil) end
	if ca.Visible then -- ícone mostra o gesto: apertar e soltar
		local ap=(atual=="soltar" or atual=="solte") and 0 or (atual=="agora" and (math.sin(t*16)>0 and 1 or 0)) or math.clamp(math.sin(t*3.2)*3,0,1) ca.Icone.Pulo.Scale=1-0.12*ap ca.Icone.Onda.Visible=ap>0.4 and atual~="espera" ca.Icone.Visible=true
		local lg=ca.Icone.Mouse.Lado lg.Offset=ap>0.4 and Vector2.zero or Vector2.new(-0.6,0) end
end
return EN
