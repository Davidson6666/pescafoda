from npc_base import *
import random
def fila(b,n,f):
    for i in range(n): f(i,i/(n-1) if n>1 else 0)
def cabSurf(b,az,el,l=0): # ponto na cabeça por azimute (0=frente,+=esquerda) e elevação
    a,e=math.radians(az),math.radians(el); d=A(math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e)); r=b.HR; k=1/((abs(d/r)**2.3).sum()**(1/2.3)); p=d*(k+l); return b.HC+p
def mecha(b,az,el,az2,el2,w,c1,c2,l0=.02,l1=.06,bojo=.12,th=.5,m=6,perfil=None,cai=0):
    p0,p2=cabSurf(b,az,el,l0),cabSurf(b,az2,el2,l1); pm=cabSurf(b,(az+az2)/2,(el+el2)/2,bojo); p1=2*pm-(p0+p2)/2; p2=p2+A(0,0,-cai); n=nz(p2-b.HC); t=nz(p2-p0); b.tufo(p0,p1,p2,w,c1,c2,th,ref=np.cross(n,t),m=m,perfil=perfil)
def botao(b,ang,z,r,cor,l=.05,kind='metal'): p=b.noTronco(ang,z,l); n=nz(p*A(1,1,0)); x=nz(np.cross(A(0,0,1),n)); R=np.stack([x,np.cross(n,x),n],1); b.torno([(r*.7,-.02),(r,.0),(r,.025),(r*.6,.05)],p,cor,10,R,kind)
def dario():
    b=Boneco('Dario'); P='#e9ab84'; N='#24487f'; NE='#1b3563'; OU='#f0b93c'; BR='#f7f3ea'; BS='#d5d3d6'
    b.cabeca(P); b.olhos('#2f7fc2',z=1.88); b.nariz(P,.13,1.68); b.corado('#ff8468',.54,1.66,.12)
    # sobrancelhas em tufos
    for g in(-1,1):
        for i in range(3): x=.20+i*.10; b.tufo(b.noRosto(g*x,2.13+.02*i,.02),b.noRosto(g*(x+.07),2.20,.09),b.noRosto(g*(x+.17),2.15-.02*i,.05),.055,BR,BS,.6,ref=(0,0,1))
    # barba: três camadas de tufos arredondados
    pf=[.75,1.05,1.05,.80,.25]
    for cam,(n,ab,e0,e1,w,l,cai) in enumerate(((9,98,-22,-62,.21,.10,.30),(8,84,-20,-50,.20,.14,.14),(7,66,-26,-44,.175,.19,.02))):
        for i in range(n):
            u=i/(n-1)*2-1; az=u*ab; k=1-abs(u)**1.6; mecha(b,az,e0+(1-k)*16,az*.90,e1+(1-k)*22,w*(.82+.18*k),BR if (i+cam)%2 else '#fffdf6',BS,-.03,l,l+.10,.62,6,pf,cai*k)
    b.tufo((0,-.70,1.28),(0,-1.04,1.06),(.04,-.90,.80),.23,'#fffdf6',BS,.6,perfil=pf)
    for g in(-1,1): # bigode enrolado
        b.tufo((g*.03,b.fy(.03,1.54,.10),1.55),(g*.34,b.fy(.3,1.5,.22),1.52),(g*.60,b.fy(.52,1.60,.14),1.68),.115,'#ffffff',BR,.7,ref=(0,0,1),m=8,perfil=[.7,1.1,.95,.6,.18]); b.tufo((g*.03,b.fy(.03,1.5,.08),1.50),(g*.26,b.fy(.2,1.44,.18),1.42),(g*.46,b.fy(.44,1.46,.12),1.50),.085,BR,BS,.7,ref=(0,0,1))
        mecha(b,g*84,20,g*92,-24,.15,BR,BS,.0,.05,.08,.6)
    for i in range(7): az=112+i*22.5; mecha(b,az,26,az,-34,.20,BR,BS,-.02,.05,.10,.55,6,pf)
    # chapéu de capitão
    b.osso='Head'; R=rotm(-5,3,0); c=A(.02,.03,2.32)
    b.torno([(.83,-.12),(.87,-.08),(.87,.16),(.84,.20)],c,NE,28,R,'tecido',esc=(1,.95)); b.torno([(.885,-.10),(.90,-.07),(.90,-.02),(.885,.0)],c,OU,28,R,'metal',esc=(1,.95),cap=(0,0))
    def onda(Q): return Q+np.stack([0*Q[...,0],0*Q[...,0],np.where(Q[...,1]<0,.10*np.clip(-Q[...,1],0,1),-.04*Q[...,1])],-1)*(np.linspace(0,1,len(Q))[:,None,None]**.5)
    b.torno([(.84,.18),(1.02,.30),(1.10,.44),(1.06,.56),(.80,.64),(.40,.67),(.05,.68)],c,'#fbf8f0',28,R,'tecido',esc=(1,.95),ond=onda); b.anel(c+R@A(0,0,.42),1.10,.028,'#dcd8d0',28,6,R,'tecido',esc=(1,.95))
    # aba
    q=np.linspace(-68,68,14); r0=lambda a,r,z,av:c+R@A(math.sin(math.radians(a))*r,-math.cos(math.radians(a))*(r*.95+av),z)
    b.loft([[r0(a,.86,-.07,0) for a in q],[r0(a,.95,-.12,.10*math.cos(math.radians(a*1.2))) for a in q],[r0(a,1.0,-.20,.26*math.cos(math.radians(a*1.28))) for a in q]][::-1],'#1d1f2b','couro',fecha=False,gros=-.05); b.tubo([r0(a,.90,-.03,.02) for a in q[1:-1]],.028,OU,n=6,kind='metal')
    # emblema: âncora
    e=lambda x,z,l=0:c+R@A(x,-(.87*.95+.03+l),z+.05)
    b.elips(e(0,.02),(.17,.03,.17),'#f7d98a',16,6,R,'metal'); b.tubo([e(0,.12,.03),e(0,-.09,.03)],.022,NE,n=6,kind='liso'); b.tubo([e(-.05,.07,.03),e(.05,.07,.03)],.016,NE,n=6,kind='liso'); b.tubo([e(-.09,-.02,.03),e(-.05,-.08,.03),e(0,-.10,.03),e(.05,-.08,.03),e(.09,-.02,.03)],.020,NE,n=6,kind='liso',ref=(0,1,0))
    # casaco
    b.tronco(N,.88,.56,.16,1.0,quadril=1.0,qp=.70,qy=-.05); b.osso='UpperTorso'
    b.painel(-15,15,-.58,.95,'#f3ead6',.035,nzz=16,wf=lambda z:.75+.55*max(0,(z+.6)/1.5),gros=.03)
    for g in(-1,1):
        b.faixa([(g*w,z) for w,z in((15,-.62),(17,-.2),(21,.25),(27,.62),(36,.90))],.075,OU,.045,.03,'tecido')
        # lapela
        Q=[[b.noTronco(g*a,z,.055) for a in np.linspace(a0,a1,5)] for a0,a1,z in((20,22,.10),(22,34,.36),(25,46,.58),(30,50,.74),(38,56,.90))]; b.loft(Q if g>0 else [r[::-1] for r in Q],'#2f5a9c','tecido',fecha=False,gros=.05)
        for z in(-.42,-.12,.16): botao(b,g*31,z,.062,OU,.03)
        b.torno([(.32,-.04),(.35,0),(.30,.06),(.05,.08)],(g*.96,0,1.02),OU,16,rotm(0,g*24,0),'tecido',esc=(1,.95))
        for i in range(9): a=math.radians(-90+i*22.5 if g>0 else 90+i*22.5); p=A(g*.96,0,1.02)+rotm(0,g*24,0)@A(math.cos(a)*.34,math.sin(a)*.32,-.01); b.tubo([p,p+A(g*.03*abs(math.cos(a)),0,-.13)],[.034,.028],'#d99a24',n=5,kind='tecido')
    b.torno([(.42,-.05),(.45,.06),(.41,.13)],(0,.04,1.0),'#2f5a9c',18,None,'tecido',esc=(1,.9),cap=(0,0))
    # saia do casaco, aberta na frente
    b.osso='LowerTorso'; b.tubo([(0,0,-.55),(0,0,-1.05)],[.84,.80],'#4b3a34',.52,n=20,kind='tecido')
    ang=np.linspace(-90+17,270-17,30); L=[b.rg(z,a,d,y,2.4,ang=ang+k*0) for z,a,d,y,k in((-.50,.98,.68,-.05,0),(-.85,1.02,.70,-.03,0),(-1.25,1.10,.77,0,0),(-1.62,1.20,.86,.02,0))]; b.loft(L[::-1],N,'tecido',fecha=False,gros=.06); b.tubo(L[-1]+A(0,0,.03),.035,OU,n=6,kind='tecido',ref=(0,0,1)); 
    for i in(0,-1): b.tubo([r[i] for r in L],.03,OU,n=6,kind='tecido')
    # cinto com ferramentas
    Q=b.rg(-.56,1.02,.74,-.06,2.4,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.20,.05,'#6a4025','couro'); b.caixa((0,-.83,-.56),(.30,.07,.25),OU,None,'metal'); b.caixa((0,-.86,-.56),(.17,.05,.13),'#6a4025',None,'couro')
    b.caixa((.62,-.66,-.74),(.32,.20,.34),'#8a5630',rotm(0,0,28),'couro'); b.caixa((.64,-.76,-.64),(.34,.07,.16),'#6a4025',rotm(0,0,28),'couro'); b.elips((.67,-.80,-.70),.03,OU,8,5,None,'metal')
    b.anel((-.66,-.68,-.80),.13,.05,'#d8b878',16,6,rotm(80,0,-30),'palha'); b.anel((-.66,-.70,-.80),.10,.04,'#c9a35e',16,6,rotm(80,0,-30),'palha')
    b.tubo([(-.36,-.78,-.62),(-.36,-.80,-.98)],[.035,.045],'#c9463a',n=8,kind='liso'); b.tubo([(-.36,-.81,-1.0),(-.36,-.83,-1.14),(-.30,-.85,-1.20),(-.25,-.84,-1.12)],.020,'#c9d3da',n=6,kind='metal')
    for l in('Left','Right'):
        b.braco(l,N,P,punho='#2f5a9c',r=(.34,.30,.28,.25)); g=1 if l=='Left' else -1; b.anelT((g*1.445,-.016,-.54),A(-g*.13,0,1),.292,.028,OU,'tecido',l+'LowerArm'); b.perna(l,'#efe7d4','#2b2430',solado='#17131a',cano=.55)
    return b
def nilo():
    b=Boneco('Nilo'); P='#c98757'; CA='#fbf3df'; AV='#1f9a92'; AE='#157570'; PA='#efcf7e'; CB='#4a2b1c'
    b.cabeca(P); b.olhos('#4a8f3a',z=1.86); b.nariz(P,.125,1.65); b.corado('#f0785c',.54,1.62,.12); b.sobr(CB,.31,2.15,.16,.05,.02,.05); b.boca(1.36,.20,aberta=True)
    for g in(-1,1): b.tufo((g*.02,b.fy(0,1.53,.09),1.53),(g*.22,b.fy(.2,1.53,.17),1.52),(g*.43,b.fy(.42,1.5,.08),1.45),.085,CB,'#6d4128',.75,ref=(0,0,1))
    for i in range(12): az=70+i*20; mecha(b,az,22,az+(4 if i%2 else -4),-22-6*(i%2),.17,CB,'#6d4128',-.02,.05,.08,.5)
    for g in(-1,1): mecha(b,g*70,26,g*73,-10,.10,CB,'#6d4128',.0,.03,.05,.5)
    # chapéu de palha com aba ondulada
    b.osso='Head'; R=rotm(-9,-4,0); c=A(0,.06,2.30)
    def ond(Q): a=np.arctan2(Q[...,1],Q[...,0]); r=np.hypot(Q[...,0],Q[...,1]); return Q+np.stack([0*r,0*r,np.clip(r-.85,0,1)*(.16*np.sin(a*3+.6)+.10*np.sin(a*5))],-1)
    b.torno([(.82,-.06),(1.05,-.10),(1.32,-.13),(1.46,-.11),(1.47,-.07),(1.32,-.06),(1.05,-.02),(.86,.03),(.83,.16),(.79,.36),(.66,.52),(.40,.60),(.05,.61)],c,PA,34,R,'palha',ond=ond,cap=(0,1)); b.torno([(.875,.03),(.885,.05),(.865,.19),(.85,.205)],c,'#d6493c',30,R,'tecido',cap=(0,0))
    for i in range(16): a=i*22.5+7; p=c+R@A(math.cos(math.radians(a))*1.45,math.sin(math.radians(a))*1.45,-.09+.6*(.16*math.sin(math.radians(a)*3+.6)+.10*math.sin(math.radians(a)*5))); d=R@A(math.cos(math.radians(a+random.Random(i).uniform(-25,25))),math.sin(math.radians(a)),0); b.tubo([p,p+d*.13],[.022,.006],PA,n=4,kind='palha')
    q=c+R@A(.62,-.66,.13); b.tufo(q,q+A(.14,-.10,.30),q+A(.30,-.02,.52),.07,'#ffffff','#5cc9e8',.3); 
    # corpo: barrigudinho, camisa clara e avental
    b.tronco(CA,.90,.58,.24,.99,quadril=1.02,qp=.83,qy=-.10); b.osso='UpperTorso'
    b.torno([(.44,-.07),(.50,-.02),(.44,.07),(.38,.08)],(0,.0,1.0),'#fffdf6',18,rotm(6,0,0),'tecido',esc=(1,.95),cap=(0,0)); [botao(b,0,z,.045,'#d9b27a',.02,'liso') for z in(.58,.76)]
    b.painel(-50,50,-.60,.42,AV,.04,borda='#ffd36b',na=14); 
    for g in(-1,1): b.faixa([(g*44,.40),(g*42,.62),(g*46,.82),(g*62,.955),(g*110,.95),(g*140,.80)],.13,AE,.045,.035,'tecido')
    # peixe bordado no avental
    e=lambda x,z,l=.10:b.noTronco(math.degrees(math.asin(max(-1,min(1,x/1.02)))),z,l)
    n=16; O=[(math.cos(t)*.21,.06+math.sin(t)*.115) for t in np.arange(n)*2*math.pi/n]; b.loft([[e(x*.96,.06+(z-.06)*.96,.10) for x,z in O],[e(x,z,.125) for x,z in O]],'#fff3cf','liso'); b.loft([[e(x,z,.10) for x,z in((.17,.06),(.36,.19),(.32,.06),(.36,-.07))],[e(x,z,.125) for x,z in((.17,.06),(.36,.19),(.32,.06),(.36,-.07))]],'#fff3cf','liso'); b.elips(e(-.12,.09,.13),(.022,.02,.026),AE,8,5)
    b.osso='LowerTorso'; b.tubo([(0,0,-.50),(0,0,-1.10)],[.92,.84],'#8a6a48',.62,n=20)
    an=np.linspace(-160,-20,16); L=[b.rg(z,a,d,y,2.4,ang=an) for z,a,d,y in((-.50,1.06,.88,-.10),(-.9,1.05,.88,-.10),(-1.35,1.06,.88,-.08),(-1.75,1.08,.88,-.05))]; b.loft(L[::-1],AV,'tecido',fecha=False,gros=.05); C=np.vstack([[r[0] for r in L],L[-1][1:],[r[-1] for r in L[::-1]][1:]]); b.tubo(C,.028,'#ffd36b',n=5,ref=(0,0,1))
    Q=b.rg(-.52,1.05,.86,-.10,2.4,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.13,.045,AE,'tecido')
    an=np.linspace(-118,-62,8); L=[b.rg(z,1.08,.92,-.10,2.4,ang=an) for z in(-.86,-1.05,-1.24)]; b.loft(L[::-1],'#2bb3a8','tecido',fecha=False,gros=.05); b.tubo(L[0],.026,'#ffd36b',n=5,ref=(0,0,1))
    b.tubo([(.16,-1.02,-.95),(.18,-1.05,-.66)],[.028,.028],'#e8b23c',n=7,kind='liso'); b.tubo([(.18,-1.05,-.66),(.18,-1.055,-.60)],[.028,.004],'#3a2a22',n=7,kind='liso',red=(0,0))
    # bolsa de colecionador
    b.osso='UpperTorso'; b.faixa([(-52,.97),(-38,.70),(-18,.42),(8,.12),(36,-.18),(62,-.42),(82,-.60)],.12,'#8a5630',.095,.035); b.faixa([(-52,.97),(-100,.93),(-150,.60),(-190,.10),(-240,-.40),(-270,-.60)],.12,'#8a5630',.06,.035)
    b.osso='LowerTorso'; b.caixa((1.16,-.02,-.92),(.26,.66,.56),'#a5683a',rotm(0,-5,0),'couro'); b.caixa((1.24,-.02,-.80),(.20,.70,.34),'#8a5630',rotm(0,-5,0),'couro'); b.caixa((1.35,-.02,-.90),(.05,.13,.15),'#f0b93c',rotm(0,-5,0),'metal'); b.tubo([(1.12,.18,-.70),(1.10,.20,-.50)],[.07,.07],'#f7ecd0',n=8,kind='liso')
    for l in('Left','Right'): b.braco(l,CA,P,arrega='#fffaf0',r=(.33,.30,.28,.25)); b.perna(l,'#a07a50',None,P,curta=False,sandalia='#7a4a28',solado='#7a4a28')
    # caderno (Fishdex) na mão esquerda
    b.osso='LeftHand'; R=rotm(62,0,-14); c=A(1.38,-.34,-.98); b.caixa(c,(.52,.09,.68),'#2468b8',R,'couro'); b.caixa(c+R@A(.02,-.005,0),(.49,.06,.63),'#fff6df',R,'liso'); b.caixa(c+R@A(0,-.055,0),(.53,.025,.70),'#2468b8',R,'couro'); b.elips(c+R@A(.02,-.075,.04),(.12,.012,.07),'#ffd36b',12,5,R,'metal'); b.caixa(c+R@A(-.235,0,0),(.06,.115,.70),'#f0b93c',R,'metal')
    return b
def mara():
    b=Boneco('Mara'); P='#d9a07c'; V='#3f5f78'; VE='#2c4459'; X='#7a4a86'; XC='#a070ac'; CB='#c9ccd6'; C2='#8f94a6'; CO='#fff0dc'
    b.cabeca(P); b.olhos('#1f8f8a',z=1.84,h=.175,palp=mix(H(P),H('#b86a58'),.20)); b.nariz(P,.115,1.62); b.corado('#ee7f6c',.53,1.60,.12); b.sobr(CB,.31,2.10,.15,.045,-.02,.06); b.boca(1.38,.17,arc=.06)
    for g in(-1,1): b.tubo([b.noRosto(g*.20,1.55,.005),b.noRosto(g*.29,1.47,.008),b.noRosto(g*.30,1.38,.004)],[.006,.013,.005],mix(H(P),H('#8a4a3c'),.45),n=5,kind='pele')
    # cabelo repartido e coque com concha
    pf=[.7,1.05,1.0,.75,.30]
    for g in(-1,1):
        for i in range(7): az=8+i*22; mecha(b,g*4,82-i*2,g*az*1.05+g*6,34-i*9,.21,CB,C2,.0,.06,.12,.45,7,pf)
        mecha(b,g*66,30,g*80,-34,.15,CB,C2,.03,.07,.12,.55,7,[.8,1,.9,.6,.15],.10); mecha(b,g*82,24,g*92,-46,.17,CB,C2,.03,.06,.12,.55,7,[.8,1,.9,.65,.2],.12)
    for i in range(7): az=105+i*25; mecha(b,az,40,az,-36,.24,CB,C2,-.02,.05,.10,.5,6,pf)
    c=A(0,.40,2.72); b.osso='Head'; b.elips(c,(.40,.38,.34),CB,16,9,None,'cabelo')
    for i in range(7): a=i*51.4; r=math.radians(a); d=A(math.cos(r),math.sin(r),0); b.tufo(c+d*.36+A(0,0,-.20),c+d*.52+A(-d[1]*.2,d[0]*.2,.10),c+A(-d[1]*.10,d[0]*.10,.36),.13,CB,C2,.5,ref=(0,0,1))
    # concha em leque no coque e palitos de coral
    for i in range(7): a=math.radians(-60+i*20); q=c+A(0,-.40,-.06); d=A(math.sin(a),-.12,math.cos(a)); b.tufo(q,q+d*.16+A(0,-.03,0),q+d*.30,.055,'#ff9f8a','#fff0dc',.5,m=5,perfil=[.4,.7,1,1,.6])
    b.elips(c+A(0,-.44,-.08),.05,'#fff7e6',9,6,None,'brilho')
    for g in(-1,1): q=c+A(g*.12,.0,.12); b.tubo([q,q+A(g*.28,-.02,.24),q+A(g*.44,-.02,.42)],[.030,.028,.018],'#e8604e',n=6); b.tubo([q+A(g*.28,-.02,.24),q+A(g*.26,-.03,.40)],[.022,.010],'#e8604e',n=5)
    # brincos
    for g in(-1,1): b.elips((g*.93,-.02,1.56),(.05,.05,.08),'#7fe6dd',8,6,None,'brilho')
    b.tronco(V,.80,.50,.05,.92,quadril=.84,qp=.56)
    # vestido até o pé com barra gasta e ondas bordadas
    b.osso='LowerTorso'
    def saia(z,a,d,am): Q=b.rg(z,a,d,0,2.2,36); t=np.arange(36)*2*math.pi/36; return Q*A(1,1,0)*(1+am*np.sin(t*9))[:,None]+A(0,0,z)
    L=[saia(*q) for q in((-.48,.80,.52,0),(-.80,.86,.60,.01),(-1.30,.95,.72,.02),(-1.95,1.05,.86,.035),(-2.55,1.16,.98,.05),(-2.86,1.22,1.04,.055))]
    def cs(v): t=np.clip((v[:,2:3]+2.0)/-.86,0,1); return mix(H(V),H(VE),t)
    b.loft(L[::-1],cs,'tecido',cap=(1,1))
    for z,a,d,am,w,co in((-2.50,1.155,.97,.05,.05,'#7fc6c8'),(-2.70,1.19,1.01,.052,.035,'#d8e8dc')): Q=saia(z,a+.02,d+.02,am); t=np.arange(36)*2*math.pi/36; Q[:,2]+=.045*np.sin(t*12); b.tubo(np.vstack([Q,Q[:1]]),w*.6,co,n=5,ref=(0,0,1),red=(0,0))
    for ang,z in((-60,-2.45),(-115,-2.35),(-25,-2.55)): t=math.radians(ang); a,d=1.13,.95; p=A(math.cos(t)*a*1.03,math.sin(t)*d*1.03,z); n=nz(p*A(1,1,0)); x=nz(np.cross(A(0,0,1),n)); b.caixa(p,(.26,.26,.05),'#8a7a9a',np.stack([x,np.cross(n,x),n],1)@rotm(0,0,12),'trico')
    Q=b.rg(-.55,.84,.57,-.01,2.2,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.17,.05,'#c98a4a','palha')
    # bússola pendurada na cintura
    p=A(.34,-.66,-.92); b.tubo([(.30,-.60,-.56),(.33,-.66,-.78)],.016,'#f0b93c',n=5,kind='metal'); R=rotm(82,0,14); b.torno([(.15,-.04),(.165,0),(.15,.05),(.12,.055)],p,'#f0b93c',18,R,'metal'); b.torno([(.12,.05),(.115,.062)],p,'#fff8e6',18,R,'liso'); b.tubo([p+R@A(-.02,-.075,.07),p+R@A(.02,.075,.07)],[.004,.02],'#d6403a',n=4,kind='liso')
    # xale de tricô com franja
    b.osso='UpperTorso'; Zs=[(1.02,.44,.40,.03),(.94,.70,.50,.03),(.80,1.00,.58,.02),(.56,1.13,.66,.0),(.26,1.17,.70,0)]
    ang=np.linspace(-90+10,270-10,40); L=[]
    for i,(z,a,d,y) in enumerate(Zs): Q=b.rg(z,a,d,y,2.3,ang=ang); k=np.abs(np.abs(((ang+90)%360)-180)); Q[:,2]-=(i/4)**2*.55*np.clip((60-np.abs(((ang+90+180)%360)-180))/60,0,1)*1; Q[:,2]-=(i/4)**2*.45*np.clip((k*-1+50)/50,0,1); L.append(Q)
    b.loft(L[::-1],X,'trico',fecha=False,gros=.07)
    b.tubo(L[-1],.045,XC,n=6,kind='trico',ref=(0,0,1)); b.tubo(L[-2]+A(0,0,-.02)+nz(L[-2]*A(1,1,0))*.035,.03,'#7fc6c8',n=5,kind='trico',ref=(0,0,1))
    for i in range(0,40): q=L[-1][i]; o=nz(q*A(1,1,0)); b.tubo([q,q+o*.02+A(0,0,-.10),q+o*.01+A(0,0,-.20)],[.030,.034,.012],XC if i%2 else X,n=5,kind='trico')
    # colar de conchas e pérolas
    for i in range(11): u=i/10*2-1; p=A(u*.40,-.52-.10*(1-u*u)-.06*(1-abs(u)),.90-.40*(1-abs(u)**1.6)); b.elips(p,.052 if i%2 else .042,'#fff7e6' if i%2 else '#ffb3a0',9,6,None,'liso')
    q=A(0,-.72,.36)
    for i in range(5): a=math.radians(-50+i*25); d=A(math.sin(a),-.1,-math.cos(a)); b.tufo(q,q+d*.10,q+d*.20,.05,'#ffb3a0','#fff0dc',.5,m=5,perfil=[.4,.8,1,1,.5])
    for l in('Left','Right'): b.braco(l,V,P,punho='#7fc6c8',r=(.30,.28,.28,.27)); b.perna(l,VE,'#5a4038',cano=.2)
    for g,l in((1,'Left'),(-1,'Right')): b.anelT((g*1.46,-.02,-.80),A(0,0,1),.19,.03,'#ffb3a0','liso',l+'LowerArm')
    # lanterna na mão direita
    b.osso='RightHand'; c=A(-1.47,-.16,-1.60); lat='#c98a3a'; b.anel(c+A(0,0,.42),.15,.020,lat,16,6,rotm(90,0,0),'metal'); b.torno([(.05,.32),(.10,.28),(.20,.20),(.21,.16)],c,lat,12,None,'metal'); b.torno([(.20,-.30),(.22,-.27),(.21,-.18),(.17,-.16)],c,lat,12,None,'metal'); b.torno([(.13,-.17),(.165,-.05),(.165,.08),(.13,.17)],c,'#ffe08a',12,None,'brilho')
    for i in range(4): a=math.radians(45+i*90); b.tubo([c+A(math.cos(a)*.19,math.sin(a)*.19,-.18),c+A(math.cos(a)*.20,math.sin(a)*.20,.18)],.016,lat,n=5,kind='metal')
    return b
def luma():
    b=Boneco('Luma'); P='#8a5238'; MA='#f0802c'; ME='#c75f1c'; CB='#5a2c1a'; C2='#b8663a'; LU='#8a5a34'; CZ='#5f6f80'
    b.cabeca(P); b.olhos('#c9862a',z=1.86,cilios=True); b.nariz(P,.095,1.64); b.corado('#e0644c',.54,1.62,.12); b.sobr(CB,.31,2.16,.16,.042,.03,.05); b.boca(1.42,.19,aberta=True)
    b.elips(b.noRosto(.40,1.50,.0),(.10,.02,.035),'#3c2a2a',9,5,b.giro(.40,1.50)@rotm(0,25,0),'liso') # mancha de graxa
    # cabelo cacheado volumoso preso atrás
    rr=random.Random(4)
    for i in range(9): az=-80+i*20; mecha(b,az*.6,70,az,34-abs(az)*.10,.20,CB,C2,.02,.09,.16,.6,6,[.8,1.05,1.05,.85,.35])
    for i in range(11): az=78+i*20.4; mecha(b,az,52,az,-6,.23,CB,C2,-.02,.06,.12,.55,6,[.8,1,1,.8,.35])
    b.osso='Head'; b.elips(b.HC+A(0,.05,.20),(.84,.74,.68),CB,18,10,None,'cabelo'); cc=A(0,.86,2.38)
    for i in range(34): 
        u=1-2*(i+.5)/34; t=i*2.39996; d=A(math.sqrt(1-u*u)*math.cos(t),math.sqrt(1-u*u)*math.sin(t),u); r=rr.uniform(.17,.23); b.elips(cc+d*A(.60,.46,.56),r,mix(H(CB),H(C2),rr.uniform(.15,.9)),9,6,None,'cabelo')
    b.elips(cc,(.58,.46,.55),CB,12,8,None,'cabelo'); b.anel((0,.62,2.30),.30,.07,'#2bb3a8',14,6,rotm(80,0,0),'tecido')
    for g in(-1,1): mecha(b,g*62,30,g*74,-30,.085,CB,C2,.03,.08,.14,.8,8,[.8,1,.9,.7,.2]); mecha(b,g*24,50,g*40,24,.12,CB,C2,.06,.12,.20,.7,7,[.7,1,1,.7,.2])
    # óculos de proteção na testa
    b.osso='Head'; Q=[b.HC+A(math.sin(t)*.98,-math.cos(t)*.90,.52+.06*math.cos(t)) for t in np.linspace(0,2*math.pi,29)]; b.tiraN(Q,nz(np.array(Q)-b.HC-A(0,0,.5)),.13,.035,'#3a3f4c','couro')
    for g in(-1,1): c=b.HC+A(g*.27,-.90,.60); R=rotm(68,0,0)@rotm(0,0,0); R=rotm(66,0,g*14); b.torno([(.20,-.10),(.235,-.08),(.245,.05),(.20,.10)],c,'#d8952f',18,R,'metal'); b.torno([(.195,.08),(.18,.115),(.05,.13)],c,'#8fe6f2',18,R,'brilho'); b.elips(c+R@A(-.06,.07,.13),(.05,.025,.01),'#ffffff',8,5,R,'brilho')
    b.caixa(b.HC+A(0,-.95,.60),(.14,.07,.08),'#3a3f4c',None,'couro')
    # macacão robusto sobre camiseta
    b.tronco('#f4efe2',.86,.54,.04,1.04,quadril=.95,qp=.64); b.osso='UpperTorso'; b.painel(-62,62,-.62,.50,MA,.04,na=14,borda='#ffd9a0'); b.painel(118,242,-.62,.62,MA,.04,na=12)
    for g in(-1,1):
        b.faixa([(g*36,.46),(g*34,.66),(g*40,.84),(g*62,.965),(g*110,.955),(g*140,.80),(g*148,.60)],.19,MA,.05,.045,'tecido'); botao(b,g*36,.50,.075,'#ffd25a',.09)
        b.painel(g*60,g*118,-.62,-.18,MA,.035,na=8) if g>0 else b.painel(-118,-60,-.62,-.18,MA,.035,na=8)
    b.painel(-24,24,-.02,.32,ME,.085,na=7,gros=.05,borda='#ffd9a0')
    for a in(-8,4): p=b.noTronco(a,.30,.13); b.tubo([p,p+A(0,-.01,.20)],.028,'#e8c23c' if a<0 else '#d6403a',n=6,kind='liso')
    b.torno([(.36,-.04),(.40,.03),(.36,.08)],(0,.03,1.0),'#fffaf0',16,None,'tecido',esc=(1,.92),cap=(0,0))
    b.osso='LowerTorso'; b.tubo([(0,0,-.48),(0,0,-1.12)],[.90,.86],MA,.60,n=20)
    Q=b.rg(-.62,.98,.68,0,2.4,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.20,.055,'#6a4025','couro'); b.caixa((0,-.76,-.62),(.28,.06,.24),'#d9dfe4',None,'metal'); b.caixa((0,-.785,-.62),(.15,.05,.12),'#6a4025',None,'couro')
    for x,y,rz in((.60,-.60,34),(-.60,-.60,-34)): b.caixa((x,y,-.86),(.34,.18,.40),LU,rotm(0,0,rz),'couro')
    # martelo e chave de fenda no cinto, trena
    b.tubo([(.60,-.62,-1.02),(.62,-.62,-.44)],[.035,.035],'#c98a4a',n=7,kind='couro'); b.caixa((.62,-.62,-.38),(.30,.11,.12),'#aeb9c4',rotm(0,0,34),'metal'); b.tubo([(-.54,-.68,-.66),(-.54,-.69,-.42)],[.045,.05],'#d6403a',n=8,kind='liso'); b.tubo([(-.68,-.60,-.66),(-.68,-.60,-.46)],[.045,.05],'#2f7fc2',n=8,kind='liso'); b.torno([(.12,-.05),(.14,-.03),(.14,.03),(.12,.05)],(.98,-.12,-.72),'#ffd25a',14,rotm(0,90,0),'liso')
    for l in('Left','Right'): 
        b.braco(l,'#fffaf0',P,luva=LU,curta=True,r=(.35,.33,.31,.28)); b.perna(l,MA,'#4a3428',cano=.40,solado='#241a16',r=(.45,.40,.38,.33)); g=1 if l=='Left' else -1; b.caixa((g*.48,-.375,-1.95),(.40,.08,.42),ME,rotm(4,0,0),'tecido',l+'LowerLeg'); 
    # chave inglesa na mão direita
    b.osso='RightHand'; o=A(-1.42,-.02,-1.06); d=nz(A(.0,-1,.10)); f=lambda t,x=0,z=0:o+d*t+A(x,0,z); b.tiraN([f(-.42),f(.0),f(.55)],np.array([(1,0,0)]*3,float),[.13,.11,.14],.045,'#b9c5cf','metal'); b.elips(f(.68),(.06,.17,.18),'#b9c5cf',12,7,None,'metal'); b.caixa(f(.86,0,.12),(.10,.26,.09),'#b9c5cf',rotm(18,0,0),'metal'); b.caixa(f(.84,0,-.09),(.10,.22,.08),'#9aa7b3',rotm(-4,0,0),'metal'); b.anel(f(-.46),.085,.035,'#b9c5cf',12,6,rotm(0,90,0),'metal')
    return b
def coral():
    b=Boneco('Coral'); P='#f0b48c'; CB='#ff6f6a'; C2='#ffab8a'; AV='#20b5b0'; AE='#138a8a'
    b.cabeca(P); b.olhos('#8a4fc8',z=1.86,cilios=True); b.nariz(P,.085,1.64); b.corado('#ff8a86',.53,1.62,.12); b.sobr('#d6504e',.31,2.15,.15,.034,.02,.05); b.boca(1.43,.17,aberta=True)
    for x,z in((-.10,1.72),(.10,1.73),(-.17,1.67),(.18,1.67)): b.elips(b.noRosto(x*2.1,z-.02,.0),(.018,.010,.018),'#c9764e',6,4,None,'pele')
    pf=[.7,1.05,1.0,.8,.25]
    b.osso='Head'; b.elips(b.HC+A(0,.06,.16),(.88,.78,.72),CB,18,10,None,'cabelo')
    for i in range(6): az=-46+i*24; mecha(b,30,74,az-8 if i<5 else az+4,30-(i==5)*6-(i==0)*4,.18,CB,C2,.06,.12,.22,.55,7,pf) # franja de lado
    for g in(-1,1):
        for i in range(3): mecha(b,g*(62+i*16),46,g*(74+i*16),-40,.19,CB,C2,.04,.12,.20,.6,8,[.8,1,.9,.8,.2],.34+.10*(i%2))
    for i in range(8): az=108+i*20.5; p0=cabSurf(b,az,50,.02); p2=cabSurf(b,az,-50,.12)+A(0,.06,-.62-.12*(i%2)); q=nz((p2-b.HC)*A(1,1,0)); b.tufo(p0,p0*.35+p2*.65+q*.52+A(0,0,.42),p2,.24,CB,C2,.55,ref=np.cross(q,A(0,0,1)),m=9,perfil=pf)
    # ornamento: estrela-do-mar e galho de coral
    b.osso='Head'; c=cabSurf(b,62,40,.20); n=nz(c-b.HC); x=nz(np.cross(A(0,0,1),n)); R=np.stack([x,np.cross(n,x),n],1)
    for i in range(5): a=math.radians(90+i*72); d=R@A(math.cos(a),math.sin(a),0); b.tufo(c,c+d*.14+n*.03,c+d*.27,.075,'#ffc23a','#ffe48a',.6,ref=np.cross(n,d),m=5,perfil=[1,1,.8,.55,.25])
    b.elips(c+n*.03,.075,'#ffd96a',9,6)
    q=cabSurf(b,84,46,.14)
    for d0,l in((A(.35,.1,1),.50),(A(.85,.15,.75),.42),(A(.05,.25,1),.36)): d0=nz(d0); b.tubo([q,q+d0*l*.55+A(.02,0,.03),q+d0*l],[.05,.042,.022],'#ff5f7a',n=6); m=q+d0*l*.55; b.tubo([m,m+A(.10,-.03,.13)],[.034,.018],'#ff5f7a',n=5); b.elips(q+d0*l,.032,'#ffd0d8',7,5)
    for g in(-1,1): b.elips((g*.93,-.04,1.58),(.045,.045,.07),'#fff7e6',8,6,None,'brilho')
    b.tronco('#ffd45c',.80,.50,.03,.95,kind='flor',quadril=.93,qp=.64,qy=-.02); b.osso='UpperTorso'
    b.painel(-46,46,-.60,.36,AV,.04,borda='#fff0c8',na=13)
    for g in(-1,1): b.faixa([(g*38,.34),(g*30,.60),(g*34,.84),(g*58,.965),(g*110,.95)],.10,AE,.05,.035,'tecido')
    for i in range(9): u=i/8*2-1; p=A(u*.36,-.46-.10*(1-u*u),.95-.24*(1-abs(u)**1.7)); b.elips(p,.050 if i%2 else .062,('#ff8f7a','#fff7e6','#7fe6dd')[i%3],9,6)
    # concha no peito do avental
    q=b.noTronco(0,.02,.10)
    for i in range(7): a=math.radians(-66+i*22); d=A(math.sin(a),0,math.cos(a)); b.tufo(q,q+d*.12+A(0,-.04,0),q+d*.24,.055,'#ff8f7a','#fff0dc',.5,m=5,perfil=[.4,.7,1,1,.6])
    b.osso='LowerTorso'; b.tubo([(0,0,-.50),(0,0,-1.12)],[.82,.84],'#ff7f5c',.56,n=20)
    an=np.linspace(-158,-22,16); L=[b.rg(z,a,d,y,2.4,ang=an) for z,a,d,y in((-.50,.92,.66,-.02),(-.9,.98,.70,-.02),(-1.28,1.04,.76,-.02),(-1.56,1.10,.82,-.01))]; b.loft(L[::-1],AV,'tecido',fecha=False,gros=.05); C=np.vstack([[r[0] for r in L],L[-1][1:],[r[-1] for r in L[::-1]][1:]]); b.tubo(C,.028,'#fff0c8',n=5,ref=(0,0,1))
    Q=b.rg(-.55,.94,.67,-.02,2.4,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.14,.045,AE,'tecido')
    # bolsos com potinhos de isca
    for x,rz,co in((-.46,-22,'#ff8fa0'),(0,0,'#8fe08a'),(.46,22,'#c9a0f0')):
        y=-.80+abs(x)*.22; b.caixa((x,y,-.98),(.38,.16,.34),'#2ccbc2',rotm(0,0,rz),'tecido'); b.tubo([(x-.17*math.cos(math.radians(rz)),y-.09-.17*math.sin(math.radians(rz)),-.82),(x+.17*math.cos(math.radians(rz)),y-.09+.17*math.sin(math.radians(rz)),-.82)],.022,'#fff0c8',n=5,ref=(0,0,1)); b.torno([(.09,-.14),(.115,-.10),(.115,.08),(.09,.11)],(x,y,-.74),co,12,None,'brilho'); b.torno([(.10,.10),(.105,.12),(.105,.17),(.08,.18)],(x,y,-.74),'#b9824a',12,None,'couro')
    for l in('Left','Right'): b.braco(l,'#ffd45c',P,curta=True,kind='flor',r=(.32,.30,.28,.26)); b.perna(l,'#ff7f5c',None,P,curta=True,sandalia='#b8703c',solado='#b8703c',r=(.43,.36,.33,.31))
    b.anelT((-1.46,-.02,-.62),A(0,0,1),.205,.035,'#ff8f7a','liso','RightLowerArm'); b.anelT((1.46,-.02,-.66),A(0,0,1),.20,.03,'#7fe6dd','liso','LeftLowerArm')
    # tigela na mão esquerda e colher de pau na direita
    b.osso='LeftHand'; c=A(1.34,-.36,-1.0); b.torno([(.14,-.17),(.25,-.10),(.33,.04),(.35,.12),(.31,.12),(.28,.05)],c,'#e07a4a',18,None,'couro',cap=(1,0)); b.torno([(.30,.055),(.18,.10),(.02,.12)],c,'#ff9fb0',18,None,'liso',cap=(0,1))
    for i in range(6): a=i*1.05; b.elips(c+A(math.cos(a)*.17,math.sin(a)*.17,.10),.05,('#ffd45c','#8fe08a','#ff6f6a')[i%3],7,5)
    b.osso='RightHand'; o=A(-1.42,-.08,-1.04); d=nz(A(.12,-.55,-.80)); b.tubo([o-d*.24,o+d*.40],[.032,.030],'#c98a4a',n=7,kind='couro'); b.elips(o+d*.50,(.085,.05,.12),'#c98a4a',10,6,rotm(-34,0,0),'couro')
    return b
