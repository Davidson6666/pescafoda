-- NPCVida: movimento próprio dos NPCs, só no cliente e só perto da câmera. O modelo visual fica em <NPC>.Visual; nada aqui mexe em loja, missão ou conversa.
-- Cada pose usa braços com alvo (IK simples): diga onde a mão fica, em studs a partir do centro do corpo (x direita, y cima, z costas).
local Run=game:GetService("RunService") local CS=game:GetService("CollectionService") local pl=game:GetService("Players").LocalPlayer
local V,CF,AN=Vector3.new,CFrame.new,CFrame.Angles local M={} local vivos={} local LONGE=130
local function suave(x) x=math.clamp(x,0,1) return x*x*(3-2*x) end
local function janela(t,a,b,f) return suave((t-a)/f)*suave((b-t)/f) end -- sobe em a, desce em b
local function arco(a,b) local c=a:Cross(b) local d=a:Dot(b) if c.Magnitude<1e-4 then return CF() end return CFrame.fromAxisAngle(c.Unit,math.atan2(c.Magnitude,d)) end
-- ombro e cotovelo para a mão chegar em p. giro: roda o cotovelo em volta da linha ombro-mão
local function braco(s,p,giro) local g=s=="Right" and 1 or -1 local t=p-V(0.972*g,0.847,0) local d=math.clamp(t.Magnitude,0.7,1.9) local f=math.acos(math.clamp((d*d-2.05)/1.6966,-1,1)) local h=V(0.5*g,-0.774-1.096*math.cos(f),-1.096*math.sin(f)) return CFrame.fromAxisAngle(t.Unit,(giro or 0)*g)*arco(h.Unit,t.Unit),AN(f,0,0) end
local function por(o,s,p,giro,mao) local a,b=braco(s,p,giro) o[s.."Shoulder"]=a o[s.."Elbow"]=b if mao then o[s.."Wrist"]=(a*b):Inverse()*mao end end
local function mistura(a,b,k) if k<=0 then return a end local o={} for n in a do o[n]=true end for n in b do o[n]=true end for n in o do o[n]=(a[n] or CF()):Lerp(b[n] or CF(),k) end return o end
local function solto(o,s,t) local g=s=="Right" and 1 or -1 o[s.."Shoulder"]=AN(0.06+math.sin(t*1.3)*0.03,0,0.06*g) o[s.."Elbow"]=AN(0.22+math.sin(t*1.3+0.6)*0.04,0,0) end
local P={}
function P.CaptainDario(t) local o={} local c=t%12 solto(o,"Right",t) por(o,"Left",V(-0.86,-0.62,-0.70),0.9,AN(0,0.7,0.2)) o.Neck=AN(-0.02,math.sin(t*0.45)*0.35,0)
	local a={} for n,v in o do a[n]=v end por(a,"Right",V(0.80+math.sin(t*9)*0.02,2.02,-0.86),0.5,AN(1.9,0,0.35)) a.Neck=AN(-0.10,0.12,0) o=mistura(o,a,janela(c,2,4.6,0.7)) -- ajeita o chapéu
	local b={} for n,v in o do b[n]=v end b.Neck=AN(0.10,0.95,0) b.Waist=AN(0,0.3,0) return mistura(o,b,janela(c,6.4,10.4,1)) end -- observa o mar
function P.NiloFishMerchant(t) local o={} local c=t%11 por(o,"Left",V(-0.55,0.02,-1.22),0.5,AN(0.35,0.35,0)) por(o,"Right",V(0.02+math.sin(t*7)*0.08,0.16+math.sin(t*3.1)*0.05,-1.28),0.5,AN(0.6,0.4,0.2)) o.Neck=AN(-0.32,0.22,0) o.Waist=AN(-0.04,0,0) -- anota no Fishdex
	local a={} solto(a,"Right",t) por(a,"Left",V(-0.80,-0.10,-1.05),0.5,AN(0.2,0.3,0)) a.Neck=AN(0.04,math.sin(t*0.9)*0.5,math.sin(t*0.9)*0.06) return mistura(o,a,janela(c,5.6,10,0.8)) end
function P.VelhaMara(t) local o={} local c=t%13 local b=math.sin(t*1.1) por(o,"Right",V(1.12,-0.02+b*0.03,-1.12),0.35,AN(math.sin(t*1.7)*0.05,0,b*0.07)) solto(o,"Left",t) o.Neck=AN(-0.05,-0.18+math.sin(t*0.5)*0.12,0)
	local a={} for n,v in o do a[n]=v end por(a,"Right",V(1.02,0.72+b*0.03,-1.24),0.45,AN(math.sin(t*1.7)*0.06,0,b*0.09)) a.Neck=AN(0.10,-0.42,0.04) a.Waist=AN(0.02,-0.18,0) return mistura(o,a,janela(c,4,10,1.2)) end -- ergue a lanterna e olha a água
function P.LumaMechanic(t) local o={} local c=t%11 local b=math.abs(math.sin(t*3.4)) por(o,"Left",V(-0.30,-0.18,-1.12),0.6,AN(1.35,0,0.5)) por(o,"Right",V(0.62,0.02+0.24*b,-0.92),0.7,AN(0.15-0.25*b,1.05,0)) o.Neck=AN(-0.24,0.10,0) -- bate a chave na palma
	local a={} por(a,"Left",V(-0.36+math.sin(t*6)*0.10,-0.12,-1.05),0.6,AN(1.2,0,0.9)) por(a,"Right",V(0.40-math.sin(t*6)*0.10,-0.12,-1.02),0.6,AN(0.2,0.9,-0.3)) a.Neck=AN(0.05,math.sin(t*0.8)*0.45,0) return mistura(o,a,janela(c,5.4,10,0.7)) end
function P.CoralBaitSeller(t) local o={} local c=t%12 local q=t*3.6 por(o,"Left",V(-0.42,-0.22,-1.10),0.5,AN(0,0.25,math.sin(t*1.8)*0.04)) por(o,"Right",V(0.02+math.cos(q)*0.12,0.30,-1.02+math.sin(q)*0.10),0.75,AN(0,0,-0.12)) o.Neck=AN(-0.30,0.14+math.sin(t*0.9)*0.05,math.sin(t*1.2)*0.05) -- mistura iscas
	local a={} for n,v in o do a[n]=v end por(a,"Right",V(0.50,0.86,-0.98),0.6,AN(1.5,0.4,0)) a.Neck=AN(0.02,-0.25,-0.10) return mistura(o,a,janela(c,7,9.6,0.6)) end -- confere a colher
function P.KaiFishMerchant(t) local o={} local c=t%11 local b=math.sin(t*2.1) por(o,"Left",V(-0.72,0.02+b*0.05,-1.18),0.6,AN(0.15+b*0.08,0.5,0)) solto(o,"Right",t) o.Neck=AN(0.02,math.sin(t*0.8)*0.4,b*0.04) o.Waist=AN(0,math.sin(t*1.05)*0.08,0) -- balança o corpo e mostra o peixe
	local a={} for n,v in o do a[n]=v end por(a,"Left",V(-0.62,0.78+b*0.06,-1.20),0.6,AN(0.2+math.sin(t*8)*0.12,0.6,0)) por(a,"Right",V(1.05+math.sin(t*5)*0.16,0.72+math.sin(t*5)*0.14,-1.02),0.5,AN(0.9,0,0.2)) a.Neck=AN(0.08,0.12,-0.05) return mistura(o,a,janela(c,3.2,7.4,0.6)) end -- chama a freguesia
function P.JonasMechanic(t) local o={} local c=t%12 local b=math.abs(math.sin(t*2.6)) por(o,"Left",V(-0.28,-0.20,-1.16),0.6,AN(1.35,0,0.5)) por(o,"Right",V(0.66,0.04+0.26*b,-0.96),0.7,AN(0.15-0.25*b,1.0,0)) o.Neck=AN(-0.20,0.10,0) o.Waist=AN(-0.03,0,0) -- testa a marreta na mão
	local a={} solto(a,"Right",t) por(a,"Left",V(-0.40,1.62,-1.02),0.7,AN(1.45,0,0.9)) a.Neck=AN(0.05,0.35+math.sin(t*0.6)*0.35,0) a.Waist=AN(0,0.12,0) return mistura(o,a,janela(c,5.6,10.4,0.9)) end -- mão na testa, olha o mar
function P.NaluBaitSeller(t) local o={} local c=t%12 local b=math.sin(t*1.7) por(o,"Left",V(-0.56,-0.24,-1.14),0.55,AN(0,0.25,b*0.05)) solto(o,"Right",t) o.Waist=AN(0,b*0.10,b*0.03) o.Neck=AN(0.02,-b*0.12,b*0.08) -- dança devagar com o cesto
	local a={} for n,v in o do a[n]=v end local k=math.sin(t*2.2) por(a,"Right",V(0.02+0.5*suave(k),-0.02+0.38*suave(k),-1.12-0.16*suave(k)),0.6,AN(0.9*suave(k),0,0)) a.Neck=AN(-0.16+0.2*suave(k),0.18-0.2*suave(k),0) return mistura(o,a,janela(c,4.4,9.8,0.7)) end -- escolhe uma fruta e oferece
function P.TomeColecionador(t) local o={} local c=t%13 por(o,"Left",V(-0.50,-0.02,-1.20),0.5,AN(0.35,0.35,0)) por(o,"Right",V(0.10+math.sin(t*1.1)*0.22,0.28,-1.14),0.6,AN(-0.35,0.25,0)) o.Neck=AN(-0.30,0.18+math.sin(t*1.1)*-0.14,0) o.Waist=AN(-0.05,0,0) -- estuda o livro com a lupa
	local a={} for n,v in o do a[n]=v end por(a,"Right",V(0.62,1.28,-1.10),0.7,AN(0.2,0,0.2)) por(a,"Left",V(-0.86,-0.30,-0.95),0.5,AN(0.1,0.3,0)) a.Neck=AN(0.06,-0.10+math.sin(t*0.9)*0.4,0.05) a.Waist=AN(0.03,0,0) return mistura(o,a,janela(c,7,10.6,0.8)) end -- espia o visitante pela lupa
local OI={VelhaMara="Left",JonasMechanic="Left",TomeColecionador="Left"}
local function aceno(id,t) local s=OI[id] or "Right" local g=s=="Right" and 1 or -1 local a={} por(a,s,V((1.42+math.sin(t*9)*0.20)*g,1.72,-0.42),0.4) a[s.."Wrist"]=AN(0,0,math.sin(t*9)*-0.35) a.Neck=AN(0.03,0,0.08*g) return a end
function M.Acenar(m) local v=vivos[m] if v then v.oi=v.t return true end end
local function entra(m) local id=m:GetAttribute("NPCId") or m.Name if not P[id] or not m:FindFirstChild("Visual") then return end local j={} for _,d in m:GetDescendants() do if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then j[d.Name]=d end end vivos[m]={id=id,t=math.random()*20,j=j,oi=-99,cab=CF(),raiz=m:WaitForChild("HumanoidRootPart")} end
for _,m in CS:GetTagged("NPC") do task.spawn(entra,m) end CS:GetInstanceAddedSignal("NPC"):Connect(function(m) task.wait(0.5) entra(m) end) CS:GetInstanceRemovedSignal("NPC"):Connect(function(m) vivos[m]=nil end)
Run.PreSimulation:Connect(function(dt)
	local cp=workspace.CurrentCamera.CFrame.Position local r=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
	for m,v in vivos do local h=v.raiz if not h.Parent then vivos[m]=nil continue end v.t+=dt local d=(h.Position-cp).Magnitude if d>LONGE then continue end
		v.pula=(v.pula or 0)-1 if d>60 and v.pula>0 then continue end v.pula=2 -- de longe, meia taxa
		local o=P[v.id](v.t) local w=v.t-v.oi if w<2.6 then local a=aceno(v.id,v.t) for n,x in o do if a[n]==nil then a[n]=x end end o=mistura(o,a,janela(w,0,2.6,0.35)) end
		local alvo=o.Neck or CF() if r then local l=h.CFrame:PointToObjectSpace(r.Position) if l.Magnitude<15 and l.Z<2 then alvo=alvo:Lerp(AN(math.clamp(l.Y*0.05,-0.2,0.2),math.clamp(math.atan2(-l.X,-l.Z),-0.95,0.95),0),0.8) end end
		v.cab=v.cab:Lerp(alvo,math.min(1,dt*(d>60 and 10 or 5))) o.Neck=v.cab
		local s=math.sin(v.t*1.9) o.Waist=(o.Waist or CF())*AN(s*0.012,0,0) o.Root=CF(0,s*0.012,0)
		for n,c in v.j do c.Transform=o[n] or CF() end end
end)
return M
