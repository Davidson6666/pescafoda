-- MercadoUI: a banca do Nilo. Escolhe os peixes, confirma e mostra o resultado. O preço e a venda são do servidor.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local CS=game:GetService("CollectionService") local pl=game:GetService("Players").LocalPlayer
local K=require(script.Parent:WaitForChild("UIKit")) local E=require(script.Parent:WaitForChild("InventarioEstado")) local X=require(script.Parent:WaitForChild("FishingVFXController")) local IC=require(RS.Shared.InventoryConfig) local R=RS.Remotes
local M={} local g=K.PG:WaitForChild("FishMarketUI") local f=g.Janela local ba=f.Balcao local sel={} local L,F,j local vendendo=false K.Escala(g.Confirma.Quadro.Escala) K.Escala(g.Resumo.Quadro.Escala)
local function soma(fn) local n,t,esp=0,0,false for u,x in E.Fish do if fn(x) then n+=1 t+=x.SellValue if IC.Especial(x) then esp=true end end end return n,t,esp end
local function marcado(x) return sel[x.UniqueId]==true end
local function total() for u in sel do if not E.Fish[u] then sel[u]=nil end end local n,t=soma(marcado) ba.Total.Quantos.Text=n==0 and "Nenhum peixe selecionado" or n==1 and "1 peixe selecionado" or n.." peixes selecionados" ba.Total.T.Text=K.num(t) local b=ba.Botoes b.Vender.BackgroundTransparency=n>0 and 0 or 0.55 b.Vender.T.TextTransparency=n>0 and 0 or 0.4 b.Limpar.Visible=n>0
	local nc,tc=soma(IC.PodeVendaRapida) b.Comuns.T.Text=nc>0 and "Vender comuns não favoritos\n"..nc.." por "..K.num(tc) or "Vender comuns não favoritos" b.Comuns.BackgroundTransparency=nc>0 and 0 or 0.55 end
local function lista(topo) local l=K.Filtra(E.Fish,F) L.Dados(l,topo) f.Vazio.Visible=#l==0 f.Vazio.T.Text=E.Quantos()==0 and "Sua bolsa está vazia. Pesque alguma coisa e volte aqui!" or "Nenhum peixe com esses filtros." f.Topo.Saldo.T.Text=K.num(E.Coins) total() end
local function fala(t) ba.Fala.Text=t end
-- confirmação
local resp local cf=g.Confirma local function fecha(v) cf.Visible=false local r=resp resp=nil if r then r(v) end end
K.Toque(cf.Quadro.Nao,function() fecha(false) end) K.Toque(cf.Quadro.Sim,function() fecha(true) end)
local function confirma(tit,txt,sim,forte) local q=cf.Quadro q.Titulo.Text=tit q.Texto.Text=txt q.Sim.T.Text=sim q.Borda.Color=forte and Color3.fromRGB(255,96,80) or K.GOLD q.Simbolo.ImageColor3=q.Borda.Color K.Simbolo(q.Simbolo,forte and 13 or 2) cf.Visible=true q.Escala.Scale=K.S*0.8 K.tw(q.Escala,0.24,{Scale=K.S},Enum.EasingStyle.Back) if forte then X.Som("Grave",{vol=0.35,dur=3}) end local th=coroutine.running() resp=function(v) task.spawn(th,v) end return coroutine.yield() end
-- resumo com contador
local rs=g.Resumo local function resumo(r) local q=rs.Quadro q.Quantos.Text=r.n==1 and "1 peixe vendido" or r.n.." peixes vendidos" q.Moedas.Text="+ 0 moedas" q.Saldo.Text="" rs.Visible=true q.Escala.Scale=K.S*0.7 K.tw(q.Escala,0.3,{Scale=K.S},Enum.EasingStyle.Back) X.Som("Moedas",{vol=1}) X.Notas({12,16,19,24,28},0.06,0.35)
	local t0=os.clock() local d=math.clamp(0.5+math.log10(r.total+1)*0.16,0.6,1.2) local bip=0 while rs.Visible do local a=math.min(1,(os.clock()-t0)/d) q.Moedas.Text="+ "..K.num(math.floor(r.total*(1-(1-a)^3)+0.5)).." moedas" if os.clock()-bip>0.07 and a<1 then bip=os.clock() X.Notas({20+math.floor(a*8)},0,0.12) end if a>=1 then break end Run.RenderStepped:Wait() end q.Saldo.Text="Saldo: "..K.num(r.saldo).." moedas" local fim=os.clock() while rs.Visible and os.clock()-fim<5 do task.wait() end rs.Visible=false end
rs.Activated:Connect(function() rs.Visible=false end)
local ERRO={espera="Calma, um peixe de cada vez!",longe="Chegue mais perto da banca.",carregando="Sua bolsa ainda está carregando...",vazio="Não achei nada para comprar aí.",invalido="Algo não bateu. Tente de novo.",erro="Deu ruim aqui. Tente de novo."}
local function vender(modo) if vendendo or cf.Visible then return end local fn=modo=="comuns" and IC.PodeVendaRapida or marcado local n,t,esp=soma(fn) if n==0 then fala(modo=="comuns" and "Você não tem peixes comuns soltos para vender." or "Toque nos peixes que quer vender.") return end
	local ns,esps=0,{} for _,x in E.Fish do if fn(x) and IC.Especial(x) then ns+=1 esps[#esps+1]=x end end
	local ok if esp then local quais=ns==1 and esps[1].SpeciesName.." ("..K.mai(esps[1].Category==esps[1].Rarity and esps[1].Rarity or esps[1].Rarity.." · "..esps[1].Category)..")" or ns.." capturas especiais" ok=confirma("Você tem certeza?",quais.."\n"..(ns==1 and "Este peixe é uma captura especial e será removido do inventário." or "Estes peixes são capturas especiais e serão removidos do inventário.").."\nO registro continuará salvo no Fishdex.\n\nValor da venda: "..K.num(t).." moedas","Vender mesmo assim",true)
	else ok=confirma("Vender "..(n==1 and "1 peixe" or n.." peixes").."?","Você recebe "..K.num(t).." moedas.\nO registro continua salvo no Fishdex.","Vender",false) end if not ok then return end
	vendendo=true local ids={} if modo=="lista" then for u in sel do ids[#ids+1]=u end end local s,r=pcall(function() return R.RequestSellFish:InvokeServer(modo,ids,esp) end) vendendo=false if s and r and r.ok then table.clear(sel) lista() fala("Bom negócio! Volte com mais.") resumo(r) else fala(ERRO[s and r and r.motivo or "erro"] or ERRO.erro) X.Som("Beliscada",{vol=0.6,tom=0.7}) end end
j=K.Janela("FishMarketUI",function() table.clear(sel) fala("Escolha o que quer vender. Eu pago na hora!") lista(true) end) M.Janela=j
F=K.Filtros(j,f.Filtros,function() lista(true) end) f.Filtros.Todos.T.Text="Marcar visíveis"
L=K.Lista(f.Lista,g.Modelos.Cartao,function(c,x) K.Cartao(c,x) local on=marcado(x) c.Marcado.Visible=on c.Selos.Visible=not on end,function(x) sel[x.UniqueId]=(not sel[x.UniqueId]) or nil L.Pinta() total() X.Som("Beliscada",{vol=0.3,tom=sel[x.UniqueId] and 1.9 or 1.4,dur=2}) end,function(x) R.RequestToggleFavorite:InvokeServer(x.UniqueId) end)
-- "marcar visíveis" pula tudo que é especial
K.Toque(f.Filtros.Todos,function() for _,x in K.Filtra(E.Fish,F) do if not IC.Especial(x) then sel[x.UniqueId]=true end end L.Pinta() total() end)
K.Toque(ba.Botoes.Vender,function() vender("lista") end) K.Toque(ba.Botoes.Comuns,function() vender("comuns") end) K.Toque(ba.Botoes.Limpar,function() table.clear(sel) L.Pinta() total() end)
E.Mudou:Connect(function() if g.Enabled then lista() end end)
-- NPC: a conversa abre a banca; se o jogador se afasta, ela fecha
local function liga(v) local h=v:WaitForChild("HumanoidRootPart",20) local p=h and h:WaitForChild("FishSellPrompt",20) if not p then return end local bt=K.PG:WaitForChild("HUD"):WaitForChild("Conversa") K.Escala(bt.Escala) local perto=false local UIS=game:GetService("UserInputService")
	-- botão grande próprio: aparece perto do Nilo, bom de tocar no celular
	Run.Heartbeat:Connect(function() bt.Visible=perto and not pl:GetAttribute("JanelaAberta") and not pl:GetAttribute("CenaAtiva") local kb=UIS.PreferredInput bt.Tecla.Visible=kb~=Enum.PreferredInput.Touch local tx=bt.Tecla:IsA("TextLabel") and bt.Tecla or bt.Tecla:FindFirstChildWhichIsA("TextLabel",true) tx.Text=kb==Enum.PreferredInput.Gamepad and "X" or "E" end)
	p.PromptShown:Connect(function() perto=true bt.Escala.Scale=K.S*0.7 K.tw(bt.Escala,0.25,{Scale=K.S},Enum.EasingStyle.Back) end) p.PromptHidden:Connect(function() perto=false end) bt.Activated:Connect(function() if not pl:GetAttribute("CenaAtiva") then j.Abrir() end end)
	p.Triggered:Connect(function() if not pl:GetAttribute("CenaAtiva") then j.Abrir() end end) end
for _,v in CS:GetTagged("VendedorDePeixes") do task.spawn(liga,v) end CS:GetInstanceAddedSignal("VendedorDePeixes"):Connect(liga)
task.spawn(function() while true do task.wait(0.5) if g.Enabled and K.Aberta()==j then local h=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") local ok=false for _,v in CS:GetTagged("VendedorDePeixes") do if h and (v:GetPivot().Position-h.Position).Magnitude<=IC.DistanciaVenda then ok=true end end if not ok then fecha(false) rs.Visible=false j.Fechar() end end end end)
return M
