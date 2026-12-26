-- Eventos: quadro de avisos entre serviços ("pescou", "vendeu", "peca", "mudou"). Evita que um serviço precise conhecer o outro.
local E={} local l={}
function E.Ouvir(fn) l[#l+1]=fn end
function E.Disparar(pl,tipo,dados) for _,f in l do local ok,e=pcall(f,pl,tipo,dados) if not ok then warn("[Eventos]",tipo,e) end end end
return E
