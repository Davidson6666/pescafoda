-- ProgressoEstado: cópia local do tutorial, missões, barcos e ilhas. Só para mostrar; quem manda é o servidor.
local RS=game:GetService("ReplicatedStorage") local R=RS:WaitForChild("Remotes") local E=require(script.Parent:WaitForChild("InventarioEstado")) local Q=require(RS.Shared:WaitForChild("QuestConfig"))
local P={Tutorial="NotStarted",Quests={P={},Feitas={},Pecas={}},Daily={Dia=0,P={},Feitas={}},Ilhas={Atual="PortoMareBaixa",Descobertas={PortoMareBaixa=true},Rotas={}},Boats={Meus={},Atual=""},XP=0,pronto=false}
local ev=Instance.new("BindableEvent") P.Mudou=ev.Event local av=Instance.new("BindableEvent") P.Aviso=av.Event -- ("pronta"|"peca", dados)
local function tudo(t) if not t then return end for k,v in t do P[k]=v end E.Equipar(t.Equipment) ev:Fire() end
R:WaitForChild("ObjectiveUpdated").OnClientEvent:Connect(function(d) if d.tudo then tudo(d.tudo) elseif d.pronta then av:Fire("pronta",d.pronta) elseif d.peca then av:Fire("peca",d) end end)
E.Mudou:Connect(function(q) if q=="fishdex" or q=="tudo" or q=="moedas" then ev:Fire() end end)
function P.Dados() return {Quests=P.Quests,Daily=P.Daily,Fishdex=E.Fishdex} end
function P.Progresso(q) return Q.Progresso(q,P.Dados()) end function P.Feita(q) return Q.Feita(q,P.Dados()) end function P.Pronta(q) return not P.Feita(q) and P.Progresso(q)>=q.Alvo end
-- missão principal da vez: a primeira que ainda não foi entregue
-- (ou a que o jogador escolheu em "Mostrar")
function P.Principal() local fo=P.Foco and Q.Todas[P.Foco] if fo and fo.Ilha==P.Ilhas.Atual and not P.Feita(fo) then return fo end for _,q in Q.DaIlha(P.Ilhas.Atual) do if not P.Feita(q) then return q end end end
function P.Chamar(nome,a) local ok,r=pcall(function() return R:WaitForChild(nome):InvokeServer(a) end) return ok and r or {ok=false,motivo="erro"} end
task.spawn(function() local t=0 repeat local ok,r=pcall(function() return R:WaitForChild("RequestQuestData"):InvokeServer() end) if ok then tudo(r) end if not P.pronto then t+=task.wait(2) end until P.pronto or t>40 end)
return P
