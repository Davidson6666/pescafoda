-- InventarioEstado: cópia local do perfil, só para mostrar. Quem manda é o servidor.
local RS=game:GetService("ReplicatedStorage") local R=RS:WaitForChild("Remotes")
local E={Fish={},Fishdex={},Coins=0,Records={},Equipment={Rod="Rod_Bamboo",Rods={Rod_Bamboo=true},Baits={Bait_Worm=-1}},Collection={},pronto=false}
local ev=Instance.new("BindableEvent") E.Mudou=ev.Event -- (o que mudou, detalhe)
local cap=Instance.new("BindableEvent") E.Pescou=cap.Event -- (peixe) chegou um peixe novo na bolsa
local function tudo(t) if not t then return end table.clear(E.Fish) for _,x in t.Fish do E.Fish[x.UniqueId]=x end E.Fishdex=t.Fishdex E.Coins=t.Coins E.Records=t.Records E.Equipment=t.Equipment E.Collection=t.Collection E.pronto=t.pronto ev:Fire("tudo") end
function E.Equipar(t) E.Equipment=t ev:Fire("equipamento") end
function E.Quantos() local n=0 for _ in E.Fish do n+=1 end return n end
R:WaitForChild("InventoryUpdated").OnClientEvent:Connect(function(d)
	if d.tudo then tudo(d.tudo) return end
	for _,x in d.add or {} do E.Fish[x.UniqueId]=x cap:Fire(x) end for _,x in d.mod or {} do E.Fish[x.UniqueId]=x end for _,u in d.rem or {} do E.Fish[u]=nil end ev:Fire("peixes",d) end)
R:WaitForChild("FishdexUpdated").OnClientEvent:Connect(function(id,a) E.Fishdex[id]=a ev:Fire("fishdex",id) end)
R:WaitForChild("CoinsUpdated").OnClientEvent:Connect(function(c,delta,motivo) E.Coins=c ev:Fire("moedas",delta,motivo) end)
function E.Pedir() local ok,t=pcall(function() return R:WaitForChild("RequestInventoryData"):InvokeServer() end) if ok then tudo(t) end end
task.spawn(function() E.Pedir() local t=0 while not E.pronto and t<30 do t+=task.wait(2) if not E.pronto then E.Pedir() end end end)
return E
