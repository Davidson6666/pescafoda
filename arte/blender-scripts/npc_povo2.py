from povo import *
def cinta(b,z,w,th,cor,l=.0,kind='tecido',osso='UpperTorso',n=30): # faixa fechada em volta do tronco
    P=[b.noTronco(a,z,l) for a in np.linspace(0,360,n+1)]; P=np.array(P); b.tiraN(P,nz(P*A(1,1,0)),w,th,cor,kind,osso)
def flor(b,c,n,r,cor,mi='#ffd23f',pet=5): # hibisco
    peq=r<.2; n=nz(n); x=nz(np.cross(A(0,.1,1),n)); y=np.cross(n,x)
    for i in range(pet): a=math.radians(90+i*360/pet); d=x*math.cos(a)+y*math.sin(a); b.tufo(c,c+d*r*.6+n*r*.28,c+d*r*1.05+n*r*.10,r*.46,cor,mix(H(cor),A(1,1,1),.35),.35,ref=np.cross(n,d),n=4 if peq else 7,m=4 if peq else 6,perfil=[.35,.8,1.05,1,.45])
    if peq: b.elips(c+n*r*.35,r*.26,mi,6,4); return
    b.tubo([c,c+n*r*.42,c+n*r*.70+y*r*.10],[r*.09,r*.07,r*.05],mi,n=6,kind='brilho'); b.elips(c+n*r*.72+y*r*.12,r*.12,'#ff9a2a',7,5)
def folha(b,p,d,l,w,cor,cor2,n=(0,-1,0)): d=nz(d); b.tufo(p,A(*p)+d*l*.5+A(0,0,l*.18),A(*p)+d*l,w,cor,cor2,.18,ref=nz(np.cross(d,A(*n))),m=6,perfil=[.3,.9,1,.7,.08])
def kai():
    b=Boneco('Kai'); P='#b9764a'; CB='#33241f'; C2='#c9853a'; SH='#1e6fb8'
    b.cabeca(P); b.olhos('#1fa3a0',z=1.86); b.nariz(P,.10,1.65); b.corado('#ef6f52',.54,1.62,.12); b.sobr(CB,.31,2.16,.17,.05,-.02,.045); b.boca(1.41,.22,aberta=True)
    # protetor solar no nariz e nas bochechas
    b.elips(b.noRosto(0,1.71,.115),(.085,.02,.028),'#ffffff',10,5)
    for g in(-1,1): b.elips(b.noRosto(g*.52,1.735,.006),(.10,.012,.022),'#ffffff',10,5,b.giro(g*.52,1.735)@rotm(0,g*8,0))
    b.osso='Head'; b.elips(b.HC+A(0,.07,.16),(.87,.76,.72),CB,18,10,None,'cabelo'); pf=[.8,1.05,.95,.6,.10]
    for cam,(e,n,l,L) in enumerate(((78,6,.16,.40),(58,10,.10,.42),(38,12,.06,.36))): # espetado, com as pontas queimadas de sol
        for i in range(n):
            az=-180+360*(i+.5*(cam%2))/n
            if abs(az)<52 and e<50: continue
            p=cabSurf(b,az,e,.0); n_=nz(p-b.HC); fr=A(.18,-.25,.55); v=.8+.35*((i*7)%5)/4; b.tufo(p,p+n_*L*.6*v+A(0,0,.06),p+nz(n_+fr)*L*1.55*v,.19,CB,C2,.55,ref=np.cross(n_,A(.1,1,.2)),m=7,perfil=[1.1,1.05,.72,.36,.04])
    for i,a in enumerate((-44,-20,6,30,50)): mecha(b,a*.7,58,a+10,27-(i%2)*8,.15,CB,C2,.06,.13,.26,.6,7,[1,1.05,.8,.45,.05])
    for i in range(8): az=95+i*24.3; mecha(b,az,30,az,-34-6*(i%2),.21,CB,'#5a3a26',-.02,.05,.10,.5,6,pf)
    Q=[b.HC+A(math.sin(t)*.90,-math.cos(t)*.815+.01,.44+.05*math.cos(t)) for t in np.linspace(0,2*math.pi,31)]; b.tiraN(Q,nz(np.array(Q)-b.HC-A(0,0,.44)),.15,.05,'#ff7a3c','tecido')
    for k in(-1,1): q=b.HC+A(-.50,.70,.42); b.tufo(q,q+A(-.16,.18,-.10),q+A(-.22+k*.10,.26,-.42),.075,'#ff7a3c','#ffb35c',.35)
    # regata branca e camisa florida aberta
    b.tronco('#fbf6ea',.86,.53,.03,1.0,quadril=.92,qp=.62); b.osso='UpperTorso'
    b.painel(24,336,-.66,.80,SH,.055,kind='flor',na=26,nzz=9,gros=.06); 
    for g in(-1,1):
        b.faixa([(g*24,-.66),(g*24,-.2),(g*25,.3),(g*27,.62),(g*36,.86)],.05,'#fff4d6',.09,.03,'tecido')
        Q=[[b.noTronco(g*a,z,.085) for a in np.linspace(a0,a1,5)] for a0,a1,z in((25,27,.42),(25,44,.60),(29,56,.78),(38,66,.90))]; b.loft(Q if g>0 else [r[::-1] for r in Q],'#2f8bd6','tecido',fecha=False,gros=.05)
    b.torno([(.42,-.05),(.46,.04),(.40,.11)],(0,.06,.98),'#2f8bd6',18,rotm(8,0,0),'tecido',esc=(1,.9),cap=(0,0))
    # colar com dente de tubarão
    for i in range(9): u=i/8*2-1; b.elips(A(u*.34,-.50-.07*(1-u*u),.90-.26*(1-abs(u)**1.7)),.042,('#7a4a28','#fff7e6')[i%2],8,5)
    q=A(0,-.60,.60); b.tufo(q,q+A(0,-.05,-.12),q+A(.03,-.02,-.27),.085,'#fffaf0','#e6dcc8',.4,ref=(1,0,0),perfil=[1,.95,.75,.45,.1])
    # bermuda, cordão e toalha de peixeiro
    b.osso='LowerTorso'; b.tubo([(0,0,-.50),(0,0,-1.12)],[.90,.86],'#ff7a3c',.60,n=20); Q=b.rg(-.60,.93,.64,0,2.4,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.17,.05,'#fff4d6','tecido')
    for g in(-1,1): b.tubo([(g*.03,-.69,-.60),(g*.10,-.73,-.76),(g*.08,-.73,-.92)],.022,'#1e6fb8',n=5)
    L=[[A(x,-.70-.02*math.cos(x*20)+abs(x-.52)*.25,z) for x in np.linspace(.36,.72,5)] for z in(-1.34,-1.0,-.56)]; b.loft(L,'#7fe0d4','tecido',fecha=False,gros=.05); b.tubo(np.array(L[0])+A(0,-.03,.06),.022,'#ffffff',n=5,ref=(0,0,1))
    for l in('Left','Right'):
        b.braco(l,SH,P,curta=True,kind='flor',r=(.36,.33,.30,.27)); b.perna(l,'#ff7a3c',None,P,curta=True,sandalia='#1e6fb8',solado='#2b3d55',r=(.45,.39,.33,.31)); g=1 if l=='Left' else -1; b.anelT((g*.475,-.0,-1.46),A(0,0,1),.452,.032,'#fff4d6','tecido',l+'UpperLeg')
    for z,c in((-.60,'#fff7e6'),(-.67,'#ff7a3c')): b.anelT((-1.45,-.02,z),A(0,0,1),.215,.03,c,'liso','RightLowerArm')
    # peixe-papagaio debaixo da mão esquerda, para mostrar ao freguês
    b.osso='LeftHand'; c=A(1.46,-.42,-1.12); d=A(0,-1,.0); 
    P_=[c+A(0,y,z) for y,z in((.44,.02),(.30,.03),(.05,.03),(-.22,.02),(-.42,.0))]
    b.tubo(P_,[.05,.10,.135,.125,.075],lambda v:np.where(v[:,1:2]>c[1]+.18,H('#ff6fa0'),np.where(v[:,2:3]>c[2]+.02,H('#1fb8b0'),H('#ffd45c'))),ry=[.07,.17,.24,.21,.12],n=14,ref=(1,0,0),kind='liso')
    b.elips(c+A(0,-.50,-.01),(.055,.06,.075),'#ffb35c',10,6)
    for s_ in(-1,1): b.tufo(c+A(0,.44,.02),c+A(0,.60,.10*s_),c+A(0,.74,.27*s_),.085,'#ff6fa0','#ffd45c',.3,ref=(0,0,1),perfil=[.6,.9,1,.9,.4]); b.elips(c+A(s_*.10,-.30,.08),(.03,.05,.05),'#ffffff',9,6); b.elips(c+A(s_*.122,-.305,.08),(.018,.028,.030),'#140d12',8,5); b.tufo(c+A(s_*.12,-.10,-.02),c+A(s_*.20,.04,-.06),c+A(s_*.22,.16,-.10),.07,'#ffd45c','#ff9a5c',.3,ref=(0,0,1))
    b.tufo(c+A(0,-.16,.22),c+A(0,.06,.40),c+A(0,.32,.20),.10,'#ff6fa0','#c04fd0',.25,ref=(0,.3,1),perfil=[.5,1,1.1,.9,.3])
    return b
def jonas():
    b=Boneco('Jonas'); P='#dc9a72'; BR='#e4e2e4'; BS='#b9b6be'; VM='#c23a32'; JE='#3a5a86'; JC='#5479a8'; MD='#b67a44'
    b.cabeca(P); b.olhos('#5a7a3a',z=1.85,h=.18,palp=mix(H(P),H('#b86a58'),.2)); b.nariz(P,.15,1.64); b.corado('#ee6a54',.55,1.62,.13)
    for g in(-1,1):
        for i in range(3): x=.18+i*.11; b.tufo(b.noRosto(g*x,2.11+.015*i,.02),b.noRosto(g*(x+.07),2.17,.10),b.noRosto(g*(x+.19),2.12-.03*i,.05),.062,BR,BS,.6,ref=(0,0,1))
        b.tufo((g*.02,b.fy(0,1.50,.12),1.52),(g*.30,b.fy(.3,1.48,.24),1.50),(g*.56,b.fy(.52,1.40,.12),1.34),.125,BR,BS,.7,ref=(0,0,1),m=8,perfil=[.8,1.15,1.05,.75,.2]) # bigodão
        for i in range(3): mecha(b,g*(76+i*8),20-i*4,g*(74+i*10),-26-i*3,.15,BR,BS,.0,.05,.10,.6)
    b.boca(1.33,.13,arc=.04)
    for i in range(9): az=100+i*20; mecha(b,az,22,az,-30,.20,BR,BS,-.02,.05,.10,.5)
    for i in range(7): u=i/6*2-1; mecha(b,u*52,-38,u*46,-62,.14,BR,BS,-.02,.05,.08,.5) # barbicha curta
    # gorro de lã de marinheiro com pompom
    b.osso='Head'; R=rotm(-9,5,0); c=A(0,.05,2.28); b.torno([(.86,-.10),(.93,-.04),(.94,.10),(.88,.16)],c,'#d9574c',30,R,'trico',esc=(1,.93)); b.torno([(.86,.10),(.88,.24),(.80,.46),(.58,.64),(.28,.73),(.05,.75)],c,VM,30,R,'trico',esc=(1,.93))
    for i in range(16): a=i*22.5; q=lambda r,z:c+R@A(math.cos(math.radians(a))*r,math.sin(math.radians(a))*r*.93,z); b.tubo([q(.945,-.06),q(.955,.03),q(.945,.12)],.035,'#f0c8b8' if i%2 else '#d9574c',n=5,kind='trico')
    pp=c+R@A(0,0,.84)
    for i in range(22): u=1-2*(i+.5)/22; t=i*2.39996; d=A(math.sqrt(1-u*u)*math.cos(t),math.sqrt(1-u*u)*math.sin(t),u); b.tufo(pp,pp+d*.12,pp+d*.24,.085,'#fffaf0','#e4dcd0',.8,ref=np.cross(d,A(.3,.5,.8)),m=4,perfil=[1,1,1,.8,.4])
    q=b.HC+A(1.0,-.22,.16); b.tubo([q+A(.02,.30,.10),q+A(0,-.30,-.04)],[.042,.042],'#f2b92e',n=6,kind='liso'); b.tubo([q+A(0,-.30,-.04),q+A(0,-.41,-.063)],[.042,.006],'#f0d8b0',n=6,kind='liso',red=(0,0)) # lápis na orelha
    # camisa listrada + macacão jeans
    b.tronco('#f7f1e6',.92,.58,.20,1.04,quadril=1.0,qp=.76,qy=-.08); b.osso='UpperTorso'
    for z in(.86,.66,.46,.26): cinta(b,z,.095,.018,VM,.004)
    b.torno([(.40,-.05),(.44,.02),(.38,.09)],(0,.03,1.0),VM,18,rotm(5,0,0),'tecido',esc=(1,.92),cap=(0,0))
    b.painel(-56,56,-.50,.44,JE,.05,na=14,borda='#f0c878'); b.painel(56,304,-.62,.02,JE,.045,na=20)
    for g in(-1,1): b.faixa([(g*40,.38),(g*37,.62),(g*42,.84),(g*62,.965),(g*112,.955),(g*145,.78),(g*158,.30),(g*162,-.05)],.17,JC,.055,.045,'tecido'); botao(b,g*40,.40,.080,'#f0b93c',.10)
    b.painel(-24,24,-.04,.28,JC,.095,na=7,gros=.05,borda='#f0c878')
    for a,co in((-10,'#d6403a'),(8,'#c9d3da')): p=b.noTronco(a,.27,.14); b.tubo([p,p+A(0,-.01,.19)],.030,co,n=6,kind='liso')
    b.osso='LowerTorso'; b.tubo([(0,-.02,-.48),(0,0,-1.12)],[.98,.90],JE,.72,n=20)
    Q=b.rg(-.62,1.04,.80,-.06,2.4,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.20,.055,'#7a4a28','couro'); b.caixa((0,-.88,-.62),(.28,.07,.24),'#f0b93c',None,'metal'); b.caixa((0,-.905,-.62),(.15,.05,.12),'#7a4a28',None,'couro')
    b.caixa((.70,-.62,-.86),(.34,.20,.40),'#8a5630',rotm(0,0,32),'couro')
    for i in range(3): p=A(.62+i*.08,-.70+i*.05,-.68); b.tubo([p,p+A(.01*i,0,.20)],[.03,.03],('#c98a4a','#d6403a','#c9d3da')[i],n=6,kind='liso')
    # planta do barco enrolada
    b.tubo([(-.62,-.80,-1.02),(-.80,-.62,-.24)],[.085,.085],'#cfe6f5',n=10,kind='liso',red=(0,0)); b.anelT((-.71,-.71,-.63),nz(A(-.18,.18,.78)),.09,.025,VM); b.elips((-.80,-.62,-.24),(.06,.06,.012),'#7fb0d0',9,5)
    for l in('Left','Right'):
        g=1 if l=='Left' else -1; b.braco(l,'#f7f1e6',P,arrega='#fffaf0',r=(.35,.32,.30,.27)); b.perna(l,JE,'#6a4025',cano=.38,solado='#2a1c16',r=(.46,.41,.38,.33)); S,E_=A(g*1.0,0,.72),A(g*1.36,0,.02)
        for t in(.20,.45,.70): p=mix(S,E_,t)+A(g*.03*math.sin(t*3.1),0,.02*math.sin(t*3.1)); d=nz(E_-S); b.tubo([p-d*.045,p+d*.045],[.385-.030*t]*2,VM,n=16,kind='tecido',osso=l+'UpperArm',red=(0,0))
        b.caixa((g*.48,-.375,-1.95),(.40,.08,.42),JC,rotm(4,0,0),'tecido',l+'LowerLeg')
    # marreta de madeira
    b.osso='RightHand'; o=A(-1.42,-.02,-1.06); d=nz(A(0,-1,.10)); b.tubo([o-d*.36,o+d*.60],[.045,.05],MD,n=8,kind='couro'); R=rotm(6,0,0); q=o+d*.74; b.torno([(.17,-.32),(.205,-.27),(.205,.27),(.17,.32)],q,'#8a5630',14,R,'couro'); [b.torno([(.212,z-.03),(.212,z+.03)],q,'#aeb9c4',14,R,'metal',cap=(0,0)) for z in(-.20,.20)]
    return b
def nalu():
    b=Boneco('Nalu'); P='#9c5f3e'; CB='#3a2119'; C2='#7a4630'; RS='#ff5f8a'; VD='#3fae5a'
    b.cabeca(P); b.olhos('#4a9a3c',z=1.86,cilios=True); b.nariz(P,.09,1.64); b.corado('#f06a6a',.54,1.62,.12); b.sobr(CB,.31,2.15,.16,.038,.02,.05); b.boca(1.42,.20,aberta=True)
    b.osso='Head'; b.elips(b.HC+A(0,.07,.16),(.90,.80,.74),CB,18,10,None,'cabelo'); rr=random.Random(7); pf=[.75,1.1,1.05,.85,.30]
    for i in range(7): az=-14+i*17 if i<6 else 78; mecha(b,-10,76,az if i<6 else 70,36-(i>3)*10,.20,CB,C2,.05,.12,.20,.55,7,pf)
    for i in range(3): mecha(b,-12,74,-34-i*18,34-i*9,.20,CB,C2,.05,.12,.20,.55,7,pf)
    # cachos longos ondulados
    def cacho(p,d,L,w,k):
        t=np.linspace(0,1,9); s1=nz(np.cross(d,A(0,0,1))); Pt=[p+d*(.10+.10*math.sin(x*3.1))+A(0,0,-L*x)+s1*.09*math.sin(x*9+k)+d*.05*math.cos(x*9+k) for x in t]; f=[w*.8,w,w*1.08,w,w*1.05,w,w*.85,w*.6,w*.22]; g=np.linspace(0,1,9)
        b.tubo(Pt,f,lambda v:mix(H(CB),H(C2),np.clip((p[2]-v[:,2:3])/L,0,1)),n=9,kind='cabelo',ref=s1)
    for i in range(15):
        az=66+i*(228/14); p=cabSurf(b,az,8 if i%2 else 22,-.04); d=nz((p-b.HC)*A(1,1,0)); atras=1-abs(i-7)/7; cacho(p,d,1.25+.55*atras+.1*(i%2),.19,i*1.9)
    for i in range(9): az=60+i*30; mecha(b,az,60,az,6,.25,CB,C2,.0,.07,.14,.55,6,pf)
    c=cabSurf(b,58,30,.20); flor(b,c,c-b.HC,.36,RS); c2=cabSurf(b,84,12,.22); flor(b,c2,c2-b.HC,.22,'#ffb03a','#fff0a0')
    for a_,e_ in((44,52),(92,40)): q=cabSurf(b,a_,e_,.12); folha(b,q,nz(q-b.HC)*.5+A(0,0,.9),.34,.10,VD,'#8fdc7a')
    for g in(-1,1): b.anel((g*.94,-.04,1.52),.085,.020,'#f0b93c',12,5,rotm(90,0,90),'metal')
    # blusa de manga curta com babado
    b.tronco('#ffc64a',.80,.50,.03,.95,quadril=.92,qp=.63,qy=-.02); b.osso='UpperTorso'
    ang=np.linspace(0,360,41); L=[]
    for k,(l,z,am) in enumerate(((.02,.86,0),(.10,.70,.02),(.17,.52,.05))): L.append([b.noTronco(a,z,l+am*math.sin(math.radians(a*12))) for a in ang])
    b.loft(L[::-1],'#ffdf8a','tecido',fecha=False,gros=.04); b.tubo(np.array(L[-1]),.025,RS,n=5,ref=(0,0,1),red=(0,0))
    b.torno([(.38,-.04),(.42,.02),(.37,.07)],(0,.02,1.0),RS,18,None,'tecido',esc=(1,.92),cap=(0,0))
    # colar de flores (lei)
    n=17
    for i in range(n): u=i/(n-1)*2-1; p=A(u*.50,-.60-.14*(1-u*u)+abs(u)**3*.24,.98-.62*(1-abs(u)**1.8)); co=(RS,'#ffffff','#ff9a3c','#c77ae0')[i%4]; m_=nz(A(u*.7,-1,.1)); flor(b,p,m_,.125,co,'#ffd23f',5)
    # saia canga florida com nó
    b.osso='LowerTorso'; b.tubo([(0,0,-.50),(0,0,-1.10)],[.84,.84],'#0f8f93',.58,n=20)
    def saia(z,a,d,am): Q=b.rg(z,a,d,0,2.2,40); t=np.arange(40)*2*math.pi/40; return Q*A(1,1,0)*(1+am*np.sin(t*8))[:,None]+A(0,0,z)
    S=[saia(*q) for q in((-.52,.90,.62,0),(-.90,.97,.70,.008),(-1.40,1.02,.80,.02),(-1.95,1.09,.90,.035),(-2.30,1.14,.95,.045))]
    for r in S[2:]: r[:,2]+=.30*np.exp(-((r[:,0]+.35)/.35)**2)*(r[:,1]<0)*(np.array(r[:,2])<-1.6)
    b.loft(S[::-1],'#12a0a0','flor',cap=(1,1)); b.tubo(np.vstack([S[-1],S[-1][:1]]),.035,'#ffdf8a',n=5,ref=(0,0,1),red=(0,0))
    Q=b.rg(-.55,.92,.64,-.01,2.4,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.17,.05,RS,'tecido')
    q=A(.50,-.64,-.58); b.elips(q,(.10,.08,.10),RS,10,6,None,'tecido')
    for dx,l in((-.10,.55),(.12,.72)): b.tufo(q,q+A(dx*.8,-.12,-l*.5),q+A(dx*1.6,-.08,-l),.12,RS,'#ff9ab4',.3,m=6,perfil=[.5,.9,1.1,1.15,.7])
    for l in('Left','Right'): b.braco(l,'#ffc64a',P,curta=True,r=(.33,.30,.28,.26)); b.perna(l,'#0f8f93',None,P,curta=True,sandalia='#b8703c',solado='#b8703c',r=(.40,.34,.32,.31))
    for g,l,co in((1,'Left',RS),(-1,'Right','#ff9a3c')):
        for i in range(8): a=i*math.pi/4; b.elips((g*1.455+math.cos(a)*.215,-.02+math.sin(a)*.215,-.63),.055,co if i%2 else '#ffffff',7,5,osso=l+'LowerArm')
    b.anelT((.49,.02,-2.80),A(0,0,1),.215,.028,'#ffffff','liso','LeftLowerLeg')
    # cesto de frutas na mão esquerda
    b.osso='LeftHand'; c=A(1.30,-.42,-1.0); b.torno([(.20,-.20),(.30,-.12),(.37,.05),(.40,.13),(.36,.14),(.32,.05)],c,'#d8a860',20,None,'palha',cap=(1,0)); b.anel(c+A(0,0,.13),.385,.035,'#b8803c',20,6,None,'palha')
    b.elips(c+A(-.13,-.10,.20),(.15,.15,.17),'#ff8a3c',12,8); b.elips(c+A(.15,-.10,.18),(.13,.13,.13),'#ff5f6d',12,8); b.elips(c+A(.02,.13,.18),(.13,.13,.13),'#8fd04a',12,8)
    b.elips(c+A(.10,.06,.33),(.11,.11,.15),'#f7c23a',12,8,None,'palha')
    for i in range(6): a=i*1.05; b.tufo(c+A(.10,.06,.45),c+A(.10+math.cos(a)*.05,.06+math.sin(a)*.05,.58),c+A(.10+math.cos(a)*.16,.06+math.sin(a)*.16,.68),.045,VD,'#8fdc7a',.3,ref=(math.sin(a),-math.cos(a),0))
    P_=[c+A(-.30,.08,.12),c+A(-.26,-.0,.30),c+A(-.12,.10,.40),c+A(.0,.16,.40)]; b.tubo(P_,[.03,.065,.065,.02],'#ffe04a',n=8)
    folha(b,c+A(.28,-.12,.16),(.6,-.6,.5),.30,.09,VD,'#8fdc7a')
    return b
def tome():
    b=Boneco('Tome'); P='#f0c09a'; CB='#241d24'; C2='#3d3340'; VI='#8a2f3c'; VC='#a8434f'; OU='#f0b93c'; CA='#fbf8f0'
    b.cabeca(P); b.olhos('#6a4a2c',z=1.86); b.nariz(P,.10,1.62); b.corado('#f58a72',.55,1.58,.11); b.sobr(CB,.33,2.26,.15,.040,.0,.05); b.boca(1.40,.16,arc=.07)
    # óculos redondos
    for g in(-1,1):
        q=b.noRosto(g*.31,1.86,.10); R=rotm(90,0,g*13); b.anel(q,.235,.026,'#c98a2c',22,6,R,'metal'); b.tubo([b.noRosto(g*.53,1.90,.09),A(g*.86,-.40,1.90),A(g*.93,.02,1.86)],.020,'#c98a2c',n=5,kind='metal')
    b.tubo([b.noRosto(-.085,1.89,.11),b.noRosto(0,1.93,.13),b.noRosto(.085,1.89,.11)],.022,'#c98a2c',n=6,kind='metal',ref=(0,0,1))
    # cabelo repartido de lado, bem penteado, com um topete
    b.osso='Head'; b.elips(b.HC+A(0,.08,.17),(.875,.76,.73),CB,18,10,None,'cabelo'); pf=[.75,1.1,1.05,.85,.30]
    for i in range(7): mecha(b,34,70-i*2,20-i*15,44-i*3,.20,CB,C2,.05,.13,.26,.55,8,pf)
    for i in range(3): mecha(b,38,68,56+i*14,38-i*8,.18,CB,C2,.03,.09,.15,.5,7,pf)
    for i in range(6): mecha(b,(-60+i*24),84,180-60+i*24,36,.27,CB,C2,.0,.06,.12,.45,6,pf)
    for i in range(11): az=84+i*19.2; mecha(b,az,38,az,-26,.22,CB,C2,-.02,.045,.09,.5,6,pf)
    for k in(0,1): b.tufo(cabSurf(b,18,72,.02),cabSurf(b,10,78,.35),cabSurf(b,-14+k*20,62,.34),.085,CB,C2,.6)
    # camisa, colete, gravata-borboleta
    b.tronco(CA,.80,.50,.06,.96,quadril=.86,qp=.58); b.osso='UpperTorso'
    b.painel(13,347,-.68,.86,VI,.045,na=28,nzz=10,gros=.05,wf=None); b.painel(-14,14,-.68,.20,VI,.05,na=5,nzz=7,gros=.05)
    for g in(-1,1):
        Q=[[b.noTronco(g*a,z,.075) for a in np.linspace(a0,a1,5)] for a0,a1,z in((3,6,.16),(11,26,.40),(15,38,.60),(24,48,.80),(34,56,.90))]; b.loft(Q if g>0 else [r[::-1] for r in Q],VC,'tecido',fecha=False,gros=.05)
        Q=[[b.noTronco(g*a,z,.09) for a in np.linspace(a0,a1,4)] for a0,a1,z in((22,40,-.36),(22,40,-.26))]; b.loft(Q if g>0 else [r[::-1] for r in Q],VC,'tecido',fecha=False,gros=.04)
        q=A(0,-.52,.90); b.tufo(q,q+A(g*.14,-.07,.02),q+A(g*.29,-.02,.0),.15,OU,'#ffd98a',.45,ref=(0,0,1),m=6,perfil=[.35,.7,1,1.1,.85])
        b.loft([[A(g*x,y,z) for x,y,z in((.03,-.40,1.02),(.20,-.38,1.05),(.36,-.22,1.04))],[A(g*x,y,z) for x,y,z in((.05,-.47,.93),(.24,-.47,.88),(.42,-.28,.96))]][::g],'#ffffff','tecido',fecha=False,gros=.03)
    b.elips((0,-.55,.90),(.055,.05,.065),'#d99a24',8,6,None,'tecido')
    for z in(-.46,-.24,-.02): botao(b,0,z,.045,OU,.085)
    P_=[b.noTronco(a,z,.10) for a,z in((0,-.24),(8,-.36),(17,-.40),(27,-.32))]; b.tubo(P_,.018,OU,n=5,kind='metal') # corrente do relógio
    q=b.noTronco(34,.42,.09)
    for i in range(5): a=math.radians(-56+i*28); d=A(math.sin(a),0,math.cos(a)); b.tufo(q,q+d*.07+A(0,-.02,0),q+d*.15,.036,'#7fe0d4','#ffffff',.5,m=5,perfil=[.4,.7,1,1,.6]) # broche de concha
    # calça e cinto
    CL='#5a4a48'; b.osso='LowerTorso'; b.tubo([(0,0,-.50),(0,0,-1.12)],[.84,.82],CL,.56,n=20); Q=b.rg(-.70,.88,.60,0,2.4,28); b.tiraN(np.vstack([Q,Q[:1]]),nz(np.vstack([Q,Q[:1]])*A(1,1,0)),.14,.045,'#2f2224','couro'); b.caixa((0,-.655,-.70),(.20,.06,.17),OU,None,'metal')
    for l in('Left','Right'): b.braco(l,CA,P,punho='#ffffff',r=(.31,.28,.27,.23)); b.perna(l,CL,'#3a2624',cano=.0,solado='#1c1214',r=(.40,.35,.32,.30)); g=1 if l=='Left' else -1; b.anelT((g*1.21,0,.30),A(-g*.45,0,1),.305,.035,VI,'tecido',l+'UpperArm'); b.elips((g*1.445+g*.24,-.02,-.60),.04,OU,8,5,osso=l+'LowerArm',kind='metal')
    # livro grande (acervo) no braço esquerdo e lupa na mão direita
    b.osso='LeftHand'; R=rotm(60,0,-14); c=A(1.36,-.36,-.98); b.caixa(c,(.60,.13,.76),'#1f6a6a',R,'couro'); b.caixa(c+R@A(.025,-.0,0),(.57,.10,.70),'#fff6df',R,'liso'); b.caixa(c+R@A(0,-.072,0),(.61,.03,.78),'#1f6a6a',R,'couro'); b.caixa(c+R@A(-.275,0,0),(.07,.16,.78),OU,R,'metal')
    e=c+R@A(.02,-.095,.05); n_=16; O=[(math.cos(t)*.15,math.sin(t)*.085) for t in np.arange(n_)*2*math.pi/n_]; b.loft([[e+R@A(x,.01,z) for x,z in O],[e+R@A(x*.9,-.015,z*.9) for x,z in O]],OU,'metal'); T=((.10,0),(.24,.10),(.21,0),(.24,-.10)); b.loft([[e+R@A(x,.01,z) for x,z in T],[e+R@A(x,-.012,z) for x,z in T]],OU,'metal')
    b.osso='RightHand'; o=A(-1.42,-.08,-1.04); d=nz(A(.10,-.70,.62)); b.tubo([o-d*.24,o+d*.26],[.045,.038],'#7a4a28',n=8,kind='couro'); q=o+d*.52; x=nz(np.cross(d,A(0,.6,.8))); y=nz(np.cross(np.cross(x,d),x)); R=np.stack([x,d,np.cross(x,d)],1); b.anel(q,.24,.035,OU,20,6,R,'metal'); b.elips(q,(.225,.225,.03),'#bfeef5',16,6,R,'brilho'); b.elips(q+R@A(-.08,.08,.03),(.05,.03,.01),'#ffffff',8,5,R,'brilho')
    return b
