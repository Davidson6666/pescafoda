from nave import *
def quebra():
    b=Barco('Boat_03_Icebreaker'); b.peq=2; nv,gl,ac,ac2,ci='#234a78','#eef6fb','#9fb2c2','#6c8296','#6fe6ff'
    b.casco([(15.0,4.7,4.3,.9,1.9,5.0,.5),(10,5.6,5.1,.3,1.5,4.9,0),(2,6.0,5.3,.15,1.4,5.0,0),(-5,5.7,4.7,.3,1.7,5.5,-.3),(-10.5,4.0,2.4,1.1,2.6,6.4,-1.2),(-14.2,1.9,.7,2.6,3.9,7.2,-2.2),(-15.6,.55,.2,3.9,5.0,7.6,-2.7)],.95,.32)
    b.faixas([(0,.16,gl,'tinta'),(.16,.60,nv,'tinta'),(.60,1,ac2,'aco')],26); b.friso(.16,.12,ac,'aco'); b.friso(.60,.20,ac,'aco',rh=.26); b.borda(.26,.20,nv,'tinta'); b.dentro(2.2,gl,'#a9b9c6',u0=0,u1=.92,nu=20,k='tinta',kd='deque')
    # proa reforçada: placas e lâmina
    b.tubo([(0,-11.6,.9),(0,-14.9,2.4),(0,-17.2,4.8),(0,-18.5,7.9)],[.35,.48,.44,.34],ac,n=5,kind='aco')
    for u0,u1,t0,t1 in((.80,.90,.18,.44),(.905,.985,.14,.42),(.78,.885,.47,.72),(.89,.98,.46,.74)): b.pinta(lambda t,u=u0:u,lambda t,u=u1:u,t0,t1,ac,'aco',.13,nu=3,nt=4)
    for g in(1,-1):
        for u in(.815,.885,.92,.97):
            for t in(.21,.40): p=b.sec(u,t,.15)*A(g,1,1); b.elips(p,.11,ac2,6,4,None,'metal')
        for u in(.10,.26,.42,.58): # costelas de aço por fora
            b.tubo([b.sec(u,t,.02)*A(g,1,1) for t in np.linspace(.17,.62,6)],.15,ac2,.10,n=5,kind='aco')
        # escotilhas e luz de aurora
        for u in(.18,.34,.50): p=b.sec(u,.36,.02)*A(g,1,1); M=b.base3(b.norm(u,.36)*A(g,1,1)); b.anel(p,.40,.11,ac,14,6,M,'aco'); b.torno([(.36,0),(.30,.05)],p,ci,12,M,'brilho',osso='Lanterns')
        o=b.osso; b.osso='Lanterns'
        b.tubo([b.sec(u,.215+.02*math.sin(u*20),.05)*A(g,1,1) for u in np.linspace(.04,.76,16)],.09,lambda v:mix(H('#6ff0c0'),H('#8fb0ff'),np.clip((v[:,1:2]+10)/24,0,1)),n=5,kind='brilho'); b.osso=o
        # gelo grudado: crosta e pingentes na borda
        R=np.random.RandomState(3+g)
        for u in np.linspace(.05,.97,17):
            for k in range(2): q=b.sec(min(u+.012*k*3,.99),.02,.20)*A(g,1,1); b.cristal(q,A(g*.05,0,-1),.5+.8*R.rand(),.12+.05*R.rand(),'#bfeaff',None,5)
        for ua,ub in((.03,.17),(.21,.33),(.40,.58),(.63,.80),(.83,.985)): U=np.linspace(ua,ub,9); r=.36*np.sin(np.linspace(.35,2.8,9))**.5*(.8+.4*R.rand(9)); b.tubo([b.sec(u,0,-.02)*A(g,1,1)+A(-g*.10,0,.17) for u in U],r,'#f7fcff',r*.62,n=8,ref=(1,0,0),kind='gelo')
        for u,t,h in((.95,.30,1.5),(.90,.52,1.2),(.985,.12,1.1),(.84,.60,.9)): p=b.sec(u,t,.05)*A(g,1,1); n=b.norm(u,t)*A(g,1,1); b.cristal(p,n+A(0,-.9,.5),h,h*.22,'#a6e6ff'); b.cristal(p+A(0,.35,.1),n+A(0,.2,.8),h*.65,h*.17,'#d8f6ff')
        b.cano([A(g*4.4,14.6,5.2),A(g*4.4,14.6,6.8),A(g*5.0,10,6.7),A(g*5.0,9.2,5.0)],.10,ac,'aco',6)
        # turco de bote / guincho lateral
        b.boia((g*4.02,4.8,6.0),(g,0,0),.72,.20,'#ff7a3c','#ffffff')
    # cabine: base, teto e janelas grossas. Aberta atrás
    x0,x1,y0,y1,z0,z1=-3.7,3.7,-1.2,7.4,2.2,9.4
    P=lambda x,y,z:A(x*(1-.06*max(0,z-5.3)/4),(y0+(y-y0) + (.32*max(0,z-5.6) if y==y0 else 0)),z)
    def parede(a,c,za,zb,cor,k='tinta',gros=.30): b.loft(np.array([[P(*mix(A(*a),A(*c),m),z) for m in(0,.5,1)] for z in np.linspace(za,zb,3)]),cor,k,fecha=False,gros=gros)
    fr=[(x1,y0),(x0,y0)]; ld=[[(x1,y1),(x1,y0)],[(x0,y0),(x0,y1)]]
    for a,c in [fr]+ld: parede(a,c,2.2,5.3,nv); parede(a,c,5.3,5.75,gl); parede(a,c,8.35,9.3,gl)
    for x,y in((x1,y0),(x0,y0),(x1,y1),(x0,y1),(1.25,y0),(-1.25,y0),(x1,2.0),(x0,2.0),(x1,4.7),(x0,4.7)): b.tubo([P(x,y,5.6),P(x,y,8.6)],.24,ac,n=7,kind='aco',red=(0,0),exp=3)
    for g in(1,-1): b.loft(np.array([[A(g*x,y1,z) for x in(1.35,2.5,3.7)] for z in(2.2,6,9.3)]),gl,'tinta',fecha=False,gros=.3)
    b.vidro([[P(x1-.1,y0+.05,z),P(0,y0+.05,z),P(x0+.1,y0+.05,z)] for z in(5.7,7,8.4)]); [b.vidro([[P(x-.05*(1 if x>0 else -1),y,z) for y in(y0+.1,3,y1-.1)] for z in(5.7,7,8.4)]) for x in(x1,x0)]
    b.caixa((0,3.0,9.62),(8.3,10.2,.55),nv,None,'tinta',ch=.35); b.caixa((0,3.0,9.95),(7.4,9.2,.22),gl,None,'gelo',ch=.45); b.caixa((0,3.0,9.30),(8.5,10.4,.16),ac,None,'aco')
    R=np.random.RandomState(8)
    for i in range(13): x=-3.9+i*.65; b.cristal((x,-2.05,9.3),(0,0,-1),.35+.7*R.rand(),.11,'#bfeaff')
    b.elips((1.6,1.0,10.05),(1.6,1.9,.35),'#fbfeff',10,6,None,'gelo'); b.elips((-1.8,5.6,10.05),(1.4,1.5,.30),'#fbfeff',10,6,None,'gelo')
    # interior: painel, timão e banco
    b.caixa((0,-.35,3.6),(6.2,1.3,2.6),ac2,None,'aco'); b.caixa((0,-.15,5.0),(6.3,1.3,.22),nv,rotm(-14,0,0),'tinta'); [b.elips((x,.0,5.16),(.26,.26,.08),ci if i%2 else '#ffd27a',10,5,rotm(-14,0,0),'brilho',osso='Lanterns') for i,x in enumerate((-2.4,-1.6,1.6,2.4))]; b.volante((0,.75,4.6),(0,1,.3),.85,.10,ac2,6,True,'aco',ci)
    b.caixa((0,2.7,2.75),(1.2,1.2,1.0),ac2,None,'aco'); b.caixa((0,2.7,3.35),(2.2,1.7,.32),nv,None,'couro',ch=.4); b.caixa((0,3.55,4.35),(2.2,.34,1.9),nv,rotm(-7,0,0),'couro',ch=.4)
    for g in(1,-1): b.caixa((g*2.7,5.6,2.9),(1.6,2.8,.35),nv,None,'couro',ch=.35); b.caixa((g*2.7,5.6,2.5),(1.5,2.7,.6),ac2,None,'aco')
    # teto: holofotes, radar e mastro
    for i,x in enumerate((-2.7,2.7)): b.holofote((x,-1.7,10.65),(x*.05,-1,-.16),.80,ac,'#e6fbff','aco',(x,-1.2,9.9))
    b.att['Farol']=[-2.7,-2.3,10.6]; b.att['Farol2']=[2.7,-2.3,10.6]; b.att['LampAttachment_1']=[0,-2.2,10.4]; b.att['LampAttachment_2']=[0,2.4,8.6]; b.att['LampAttachment_3']=[0,10.5,6.5]
    b.tubo([(0,2.4,9.9),(0,2.4,14.6)],[.20,.11],ac,n=8,kind='aco'); b.cano([(-1.7,2.4,12.6),(1.7,2.4,12.6)],.08,ac,'aco',6); [b.lampiao((x,2.4,11.65),.8,.24,ci,ac2,k='aco') for x in(-1.6,1.6)]
    b.osso='Sonar'; b.piv['Sonar']=[0,2.4,11.4]; b.caixa((0,2.05,11.4),(2.5,.36,.46),gl,None,'tinta'); b.caixa((0,2.4,11.4),(.5,.5,.5),ac2,None,'aco'); b.osso='Hull'
    b.osso='Flag_or_Sail'; b.piv['Flag_or_Sail']=[0,2.45,14]; b.loft([[A(.10*math.sin(i*1.1),2.5+i*.42,13.4+k*.55) for k in(-1,-.3,.3,1)] for i in range(7)],lambda v:mix(H('#6ff0c0'),H('#7a8cff'),np.clip((v[:,1:2]-2.5)/2.5,0,1)),'tecido',fecha=False,gros=.06); b.osso='Hull'
    # chaminé
    c=A(0,9.1,2.2); b.torno([(1.25,0),(1.15,.5),(1.0,.7),(.98,7.0),(1.16,7.1),(1.16,7.7),(.80,7.72),(.78,6.6)],c,lambda v:np.where((v[:,2:3]>7.0)&(v[:,2:3]<8.4),H(ci)*.55+.1,H(nv)),16,None,'tinta',cap=(1,1)); b.torno([(1.02,4.8),(1.06,4.85),(1.06,5.9),(1.02,5.95)],c,gl,16,None,'tinta',cap=(0,0)); b.att['Fumaca']=[0,9.1,10.1]
    # convés da proa: guincho, caixa de peixe, cristais; popa: guindaste
    b.torno([(.75,-1.0),(.75,-.8),(.42,-.75),(.42,.75),(.75,.8),(.75,1.0)],(0,-9.3,3.2),ac,14,rotm(0,90,0),'aco'); b.torno([(.58,-.72),(.60,0),(.58,.72)],(0,-9.3,3.2),'#d8b47a',12,rotm(0,90,0),'palha',cap=(0,0)); [b.caixa((x,-9.3,2.9),(.24,1.0,1.4),nv,None,'tinta') for x in(-1.2,1.2)]
    c=A(-2.9,-4.4,2.95); b.caixa(c,(2.4,1.9,1.5),gl,None,'tinta',ch=.12); b.caixa(c+A(0,0,.88),(2.6,2.1,.28),ci,None,'tinta',ch=.3); b.rolo((3.0,-4.6,2.2),.75,.14,3,'#c9d6df')
    b.tubo([(2.9,12.6,2.2),(2.9,12.6,6.6),(2.6,14.6,8.3),(2.2,16.6,8.5)],[.30,.26,.20,.13],'#ffb347',n=8,kind='tinta'); b.corda([(2.2,16.5,8.4),(2.2,16.5,6.4)],.06,ac2); b.elips((2.2,16.5,6.2),(.22,.22,.28),ac,8,5,None,'aco')
    b.osso='Rudder'; b.piv['Rudder']=[0,16.3,2]; b.loft([[A(-.14,16.2,z),A(.14,16.2,z),A(.07,16.2+w,z),A(-.07,16.2+w,z)] for z,w in((-.7,1.9),(1.2,2.1),(3.0,1.5))],ac2,'aco'); b.osso='Hull'
    for i,x in enumerate((-2.1,2.1)): b.tubo([(x,11.5,1.1),(x,15.4,.8)],.26,ac2,n=7,kind='aco'); b.helice((x,15.8,.8),1.15,'#d9b25c',4,'metal','Propeller' if i else 'Propeller_2',.8)
    b.meta=dict(Velocidade=50,Capacidade=90,W=2.3,seat=(0,2.7,3.6),pas=[(-2.7,5.6,3.3),(2.7,5.6,3.3)],stand=(0,-6.6,2.2),fish=(-5.4,-6,6),wake=(4.2,15),bow=-17.5,cam=(0,1,12),deck=2.2,
      col=[((0,1,1.2),(9.6,28,2.0)),((-5.4,3,3.8),(.6,23,3.4)),((5.4,3,3.8),(.6,23,3.4)),((0,15.2,3.8),(9.4,.6,3.4)),((-3.2,-12,4.6),(.6,8.4,4.6),24),((3.2,-12,4.6),(.6,8.4,4.6),-24),((-3.7,3.1,5.8),(.4,8.6,7.2)),((3.7,3.1,5.8),(.4,8.6,7.2)),((0,-1.0,5.8),(7.2,.5,7.2)),((0,3,9.7),(8,10,.6)),((-2.5,7.4,5.8),(2.3,.4,7.2)),((2.5,7.4,5.8),(2.3,.4,7.2)),((0,9.1,5.8),(2,2,7.4)),((0,-9.3,3),(2.6,1.4,1.6)),((-2.9,-4.4,3),(2.4,1.9,1.9)),((0,-.3,3.6),(6.2,1.1,2.8))])
    return b
def galeao():
    b=Barco('Boat_04_VolcanicVessel'); b.peq=5.2; md,md2,ac,ob,lj,mg='#4d3038','#6e4438','#59525c','#2b2632','#ff8a2c','#ff6a18'
    b.casco([(27.0,6.4,5.2,3.2,5.0,14.5,1.6),(22.5,8.0,6.8,1.6,3.6,14.0,.4),(17.6,8.9,7.6,.7,2.6,13.6,0),(16.4,9.0,7.7,.6,2.5,9.4,0),(8,9.5,7.9,.2,2.2,8.6,0),(-3,9.3,7.4,.2,2.3,8.6,0),(-13,7.9,5.2,.6,3.2,9.6,-.4),(-15.0,7.4,4.6,.8,3.5,12.2,-.5),(-22,4.6,2.0,2.4,5.4,13.2,-1.8),(-26.6,1.7,.6,5.0,7.8,14.2,-3.0),(-28.2,.45,.2,7.0,9.4,14.8,-3.6)],.35,.45,.62)
    b.faixas([(0,.10,ac,'aco'),(.10,.62,md,'casco'),(.62,1,ob,'pedra')],46); b.friso(.10,.17,md2,'madeira',n=40); b.friso(.62,.26,ac,'aco',n=40,rh=.34); b.friso(.34,.17,ac,'aco',n=40); b.borda(.40,.26,ob,'aco',n=46)
    zc,zp=5.2,10.2
    b.dentro(zc,md2,'#8a5a42',u0=.175,u1=.70,nu=22)
    # castelo de popa e de proa: convés mais alto
    def conves(u0,u1,z,n): 
        D=[]
        for u in np.linspace(u0,u1,n): w,y,_=b.tem(u,z); g=max(0,w-.45); D.append([A(m*g,y,z) for m in np.linspace(1,-1,5)])
        D=np.array(D); b.para('cima'); b.loft(D,'#8a5a42','deque',fecha=False); W=[]
        for u in np.linspace(u0,u1,n): a=b.sec(u,0); w,y,_=b.tem(u,z); W.append([A(max(0,w-.45),y,z),A(max(0,a[0]-.45),a[1],a[2])])
        W=np.array(W); b.para('dentro'); b.loft(W[:,::1],md2,'madeira',fecha=False); b.loft(W*A(-1,1,1),md2,'madeira',fecha=False); b.para(None); return D
    Dp=conves(0,.255,zp,8); a=b.sec(0,0); b.para('frente'); b.loft(np.array([[A(m*(a[0]-.4),a[1]-.4,z) for m in(-1,0,1)] for z in(zp,a[2])]),md2,'madeira',fecha=False); b.para(None)
    conves(.695,1,10.2,10)
    yp,yf=16.9,-14.6
    b.antepara(yp,zc,zp+.05,md,'casco',5,-.1); b.antepara(yf,zc,10.25,md,'casco',5,-.1)
    for y in(yp,yf): b.caixa((0,y,10.2),(b.larg(y,9.3,0)*2,.5,.45),ac,None,'aco')
    # portas e janelas quentes nas anteparas
    for y,s_ in((yp,-1),(yf,1)):
        b.caixa((0,y+s_*.15,7.2),(2.5,.3,4.0),md2,None,'deque'); b.caixa((0,y+s_*.2,9.3),(3.0,.34,.35),ac,None,'aco'); b.elips((.8,y+s_*.36,7.2),.14,lj,7,5,None,'metal')
        for x in(-5.0,5.0) if y==yp else (-3.9,3.9): b.caixa((x,y+s_*.12,7.6),(1.9,.3,1.9),ac,None,'aco',ch=.3); b.caixa((x,y+s_*.22,7.6),(1.4,.24,1.4),'#ffb45a',None,'brilho','Lanterns'); b.caixa((x,y+s_*.36,7.6),(.14,.12,1.5),ac,None,'aco'); b.caixa((x,y+s_*.36,7.6),(1.5,.12,.14),ac,None,'aco')
    # escadas largas para o castelo de popa
    for g in(1,-1):
        for i in range(7): b.caixa((g*3.1,yp-.5-i*.75,zp-.35-i*.70),(2.6,.85,.24),md2,None,'deque')
        b.tubo([(g*1.75,yp-.2,zp-.5),(g*1.75,yp-5.4,zc+.1)],.20,ac,n=6,kind='aco'); b.tubo([(g*4.45,yp-.2,zp-.5),(g*4.45,yp-5.4,zc+.1)],.20,ac,n=6,kind='aco')
        # guarda do castelo
        for x in(1.7,4.6,7.6): b.tubo([(g*x,yp,zp),(g*x,yp,zp+1.5)],.16,ac,n=6,kind='aco')
        b.tubo([(g*4.5,yp,zp+1.5),(g*8.2,yp,zp+1.5)],.17,md2,n=6,kind='madeira')
    b.tubo([(-1.8,yp,zp+1.5),(1.8,yp,zp+1.5)],.17,md2,n=6,kind='madeira')
    # proa agressiva: aríete de aço e lâminas de obsidiana
    b.tubo(b.suave([(0,-16.5,.9),(0,-22.5,2.6),(0,-28.0,6.5),(0,-31.2,11.0),(0,-32.6,15.6)],14),b.raio([.4,.75,.85,.7,.35],14),ac,n=6,kind='aco')
    b.torno([(1.25,0),(1.45,.6),(.95,2.6),(.05,5.6)],(0,-24.6,3.9),ob,5,b.base3((0,-1,.10)),'pedra'); b.anel((0,-25.6,3.95),1.42,.20,lj,10,5,b.base3((0,-1,.10)),'metal')
    for g in(1,-1):
        for u,t,h,w in((.955,.12,4.4,.72),(.90,.10,3.8,.70),(.845,.09,3.2,.62),(.94,.42,3.4,.66),(.875,.45,2.8,.60),(.80,.50,2.3,.52)): p=b.sec(u,t,.0)*A(g,1,1); b.cristal(p,b.norm(u,t)*A(g,1,1)*.75+A(0,-1.15,.40),h,w,ob if h>3 else '#3a3344',None,4,'pedra')
        # placas de metal contra calor
        for u0,u1,t0,t1 in((.70,.775,.14,.33),(.785,.86,.15,.32),(.60,.685,.37,.60),(.70,.785,.37,.60),(.28,.36,.37,.60),(.06,.155,.14,.33),(.18,.27,.37,.60)):
            b.pinta(lambda t,u=u0:u,lambda t,u=u1:u,t0,t1,ac,'aco',.14,lados=(g,),nu=3,nt=4)
            for u in(u0+.008,u1-.008):
                for t in(t0+.025,t1-.025): b.torno([(.20,-.02),(.13,.12)],b.sec(u,t,.13)*A(g,1,1),'#9a8f96',5,b.base3(b.norm(u,t)*A(g,1,1)),'metal',cap=(0,1))
        # rachaduras de magma controladas
        o=b.osso; b.osso='Brilho'
        for u,t,L in((.80,.68,[(0,0),(-.03,-.04),(-.055,.02),(-.09,-.03),(-.12,.03)]),(.52,.70,[(0,0),(-.025,.06),(-.06,.01),(-.085,.07)]),(.40,.44,[(0,0),(-.03,.05),(-.045,-.02),(-.08,.03)]),(.90,.30,[(0,0),(-.03,.05),(-.05,-.01)]),(.12,.72,[(0,0),(.03,-.05),(.06,.02),(.09,-.04)]),(.66,.52,[(0,0),(-.025,-.10),(-.045,-.03),(-.075,-.12),(-.10,-.06)]),(.50,.50,[(0,0),(-.02,-.08),(-.05,-.02),(-.07,-.09)]),(.235,.50,[(0,0),(.02,-.07),(.04,.0),(.065,-.06)])):
            P=[b.sec(u+a,t+c,.04)*A(g,1,1) for a,c in L]; b.tubo(P,[.17]+[.13]*(len(P)-2)+[.03],mg,n=5,kind='brilho'); q=b.sec(u+L[1][0],t+L[1][1],.04)*A(g,1,1); r=b.sec(u+L[1][0]-.02,t+L[1][1]+.09,.04)*A(g,1,1); b.tubo([q,r],[.11,.02],mg,n=5,kind='brilho')
        b.osso=o
        # escotilhas quentes
        for u in(.30,.375,.45,.525,.60): p=b.sec(u,.23,.03)*A(g,1,1); M=b.base3(b.norm(u,.23)*A(g,1,1)); b.anel(p,.62,.18,ac,12,6,M,'aco'); b.torno([(.56,0),(.46,.08)],p,'#ffb45a',10,M,'brilho',osso='Lanterns')
        # válvulas laterais de vapor
        for u in(.33,.56): p=b.sec(u,.36,.0)*A(g,1,1); n=b.norm(u,.36)*A(g,1,1); b.torno([(.45,-.3),(.45,.8),(.62,.85),(.62,1.25),(.42,1.27),(.38,.9)],p,'#a8623a',10,b.base3(n+A(0,0,.35)),'metal'); b.att['Vapor_%s%d'%('E' if g>0 else 'D',1 if u<.5 else 2)]=(p+nz(n+A(0,0,.35))*1.4).tolist()
        # âncora
        p=b.sec(.86,.20,.55)*A(g,1,1); b.tubo([p+A(0,0,.8),p+A(0,0,-2.4)],.22,ac,n=7,kind='aco'); b.tubo(b.suave([p+A(0,1.5,-1.3),p+A(0,1.0,-2.3),p+A(0,0,-2.7),p+A(0,-1.0,-2.3),p+A(0,-1.5,-1.3)],9),b.raio([.10,.24,.28,.24,.10],9),ac,n=7,kind='aco'); b.tubo([p+A(0,-.8,.3),p+A(0,.8,.3)],.16,ac,n=6,kind='aco'); b.anel(p+A(0,0,1.15),.36,.11,ac,10,5,rotm(0,90,0),'aco'); b.corda([p+A(0,0,1.4),b.sec(.85,0)*A(g,1,1)+A(0,0,.2)],.13,'#8a6a48')
        # lanternas grandes
        for u in(.02,.30,.46,.64,.80): q=b.sec(u,0)*A(g,1,1); b.tubo([q,q+A(g*.2,0,1.9),q+A(g*.9,0,2.5),q+A(g*1.35,0,2.2)],[.17,.15,.12,.09],ac,n=6,kind='aco'); b.lampiao(q+A(g*1.35,0,.55),1.55,.48,'#ffb45a',ac,k='aco')
        # braseiros de pedra na proa
    b.att.update(LampAttachment_1=[7.5,15,12],LampAttachment_2=[-7.5,15,12],LampAttachment_3=[0,0,9],LampAttachment_4=[0,-24,14],Farol=[0,-30.5,15.6])
    b.holofote((0,-29.4,15.6),(0,-1,-.12),1.1,ac,'#ffd9a0','aco',(0,-28.4,14.4))
    # popa: três janelões quentes e placa
    for x in(-3.7,0,3.7):
        y=28.35 if x==0 else 28.35; b.caixa((x,y,8.7),(2.5,.5,2.9),ac,None,'aco',ch=.25); b.caixa((x,y+.18,8.7),(1.9,.3,2.3),'#ffb45a',None,'brilho','Lanterns'); b.caixa((x,y+.34,8.7),(.18,.14,2.4),ac,None,'aco'); b.caixa((x,y+.34,8.9),(2.0,.14,.18),ac,None,'aco')
    b.caixa((0,28.7,12.3),(6.4,.4,1.5),md2,None,'deque'); [b.elips((x,28.95,12.3),.2,lj,7,5,None,'metal') for x in(-2.7,2.7)]
    # mastros, vergas e velas
    def vela(y,xw0,xw1,z0,z1,nome,barr,emb):
        Z=np.linspace(z0,z1,8); o=b.osso; b.osso=nome; b.piv[nome]=[0,y,z1]
        S=np.array([[A(x*(mix(xw0,xw1,(z-z0)/(z1-z0))),y-.6-barr*math.sin((z-z0)/(z1-z0)*math.pi*.92+.12)*(1-.55*x*x),z+(0 if z>z0 else .9*(1-x*x))) for x in np.linspace(1,-1,11)] for z in Z])
        b.loft(S,lambda v:np.where((v[:,2:3]<z0+(z1-z0)*.17),H(lj),mix(H('#2f2733'),H('#4a3a44'),np.clip((v[:,2:3]-z0)/(z1-z0),0,1))),'lona',fecha=False,gros=.10)
        if emb: # emblema: montanha em chamas
            c=A(0,y-.6-barr*.99-.10,mix(z0,z1,.55)); k=emb
            f=lambda P,cc,d:b.loft(np.array([[c+A(x*k,-d,z0_*k),c+A(x*k,-d,z1_*k)] for x,z0_,z1_ in P]),cc,'tinta',fecha=False,gros=.05)
            for d in(.02,): f([(-1.5,-1,-.98),(-.9,-1,-.1),(-.42,-1,.55),(-.2,-1,.35),(0,-1,.5),(.2,-1,.32),(.42,-1,.55),(.9,-1,-.1),(1.5,-1,-.98)],lj,d)
            for x,h in((0,1.0),(-.36,.62),(.36,.66)): b.tufo(c+A(x*k,-.10,.62*k),c+A((x-.2)*k,-.12,(.62+h*.5)*k),c+A((x+.08)*k,-.10,(.62+h)*k),.22*k,'#ffd27a','#ff8a2c',.15,ref=(1,0,0),m=6,n=6,perfil=[.6,1,.9,.5,.05],kind='tinta')
        b.osso=o; S0=S
        b.tubo([S[-1][0]+A(.6,.35,.15),S[-1][5]+A(0,.55,.15),S[-1][10]+A(-.6,.35,.15)],[.16,.26,.16],ac,n=7,kind='aco'); b.tubo([S[0][0]+A(.4,.3,0),A(0,y-.1,z0),S[0][10]+A(-.4,.3,0)],[.12,.19,.12],md2,n=7,kind='madeira')
    for y,h,r in((-7.2,38,.62),(9.6,42,.70)):
        b.tubo([(0,y,zc),(0,y,h*.55),(0,y,h)],[r,r*.85,r*.4],md,n=10,kind='madeira'); [b.torno([(r*1.05,-.3),(r*1.22,-.25),(r*1.22,.25),(r*1.05,.3)],(0,y,z),ac,10,None,'aco',cap=(0,0)) for z in(6.5,11,16.5,h*.62)]; b.torno([(1.0,0),(1.7,.6),(1.8,1.5),(1.6,1.55),(1.5,.7)],(0,y,h*.72),md2,12,None,'deque')
    vela(-7.2,8.2,6.6,14.6,24.4,'Flag_or_Sail',2.6,2.0); vela(-7.2,5.4,3.6,29.2,35.6,'Vela_2',1.5,0); vela(9.6,9.0,7.0,17.4,27.6,'Vela_3',2.7,0); vela(9.6,5.8,3.8,32.4,39.4,'Vela_4',1.6,0)
    o=b.osso; b.osso='Vela_5'; b.piv['Vela_5']=[0,-20,22]; b.loft(np.array([[mix(mix(A(0,-30.8,16.4),A(0,-8.6,32),k),mix(A(0,-29.6,16.2),A(0,-10.6,13.4),k),m)+A(1.1*math.sin(m*math.pi)*math.sin(k*math.pi),0,0) for m in np.linspace(0,1,5)] for k in np.linspace(.03,1,9)]),lambda v:mix(H('#3a2f3c'),H(lj),np.clip((np.abs(v[:,1:2]+9.3-(v[:,2:3]-13.4)*.10)<.9)*1.0,0,1)),'lona',fecha=False,gros=.09); b.osso=o
    b.tubo([(0,-26,14.4),(0,-31.6,16.6),(0,-36.0,18.6)],[.42,.34,.16],md2,n=8,kind='madeira')
    # cordame
    co='#7a5f48'; b.corda([(0,-35.6,18.4),(0,-7.4,37)],.10,co); b.corda([(0,-7.2,37.5),(0,9.4,41)],.09,co); b.corda([(0,9.8,41),(0,27.6,16)],.10,co)
    for y,h in((-7.2,27),(9.6,30)):
        for g in(1,-1):
            q=[b.sec(b.uy(y+d),0)*A(g,1,1)+A(0,0,.2) for d in(-1.4,1.0,3.4)]; T=[A(g*.8,y+d*.16,h) for d in(-1.4,1.0,3.4)]
            for a,c in zip(q,T): b.corda([a,c],.10,co)
            for k in np.linspace(.10,.66,5): b.corda([mix(q[0],T[0],k),mix(q[2],T[2],k)],.055,co)
    # caldeira e chaminés no meio do navio
    c=A(0,2.6,zc); b.caixa(c+A(0,0,1.3),(5.2,4.6,2.6),ac,None,'aco',ch=.18); b.caixa(c+A(0,0,2.7),(5.6,5.0,.3),'#a8623a',None,'metal')
    for s_ in(-1,1): b.caixa(c+A(0,s_*2.32,1.35),(2.6,.2,1.3),lj,None,'brilho','Lanterns'); [b.caixa(c+A(x,s_*2.44,1.35),(.22,.16,1.5),ob,None,'aco') for x in(-.9,-.3,.3,.9)]
    for i,x in enumerate((-1.5,1.5)):
        b.torno([(1.05,2.8),(.85,3.2),(.82,12.6),(1.25,13.4),(1.3,14.2),(.95,14.25),(.8,12.8)],c+A(x,0,0),'#a8623a',14,None,'metal'); [b.torno([(.86,-.18),(.98,-.12),(.98,.12),(.86,.18)],c+A(x,0,z),ac,12,None,'aco',cap=(0,0)) for z in(5,8,11)]
        b.torno([(.9,0),(.6,.05)],c+A(x,0,13.7),mg,10,None,'brilho',osso='Brilho'); b.att['Fumaca' if i==0 else 'Fumaca2']=(c+A(x,0,14.6)).tolist()
        b.cano(b.suave([c+A(x*1.75,1.2,1.4),c+A(x*2.9,1.2,1.8),c+A(x*3.3,1.2,.3)],7),.30,'#a8623a','metal',8)
    # convés: barris, caixas, escotilha, cordas, caixa de peixes
    for x,y in((-6.6,-9.6),(-6.7,-7.6),(6.7,-9.4)): b.torno([(.72,0),(.95,.7),(1.0,1.2),(.95,1.7),(.72,2.4)],(x,y,zc),md2,12,None,'deque'); [b.torno([(.93,-.1),(1.03,0),(.93,.1)],(x,y,zc+z),ac,12,None,'aco',cap=(0,0)) for z in(.55,1.85)]
    c=A(6.0,-5.4,zc+1.2); b.caixa(c,(3.0,4.2,2.4),md,None,'madeira',ch=.1); b.caixa(c+A(0,0,1.35),(3.3,4.5,.4),ac,None,'aco'); [b.caixa(c+A(0,y,.1),(3.12,.4,2.5),ac,None,'aco') for y in(-1.3,1.3)]
    b.rolo((-6.2,-4.6,zc),1.0,.20,3,co); b.rolo((-6.6,6.2,zc),.9,.18,3,co); b.rolo((0,-20.5,10.2),1.0,.2,3,co)
    b.torno([(1.0,0),(1.0,.3),(.62,.5),(.55,1.6),(.95,1.9),(.95,2.3),(.3,2.5)],(0,-18.0,10.2),ac,12,None,'aco'); [b.tubo([A(0,-18,12.3),A(math.cos(a)*2.1,-18+math.sin(a)*2.1,12.3)],.14,md2,n=6,kind='madeira') for a in np.arange(6)*math.pi/3]
    # leme no castelo de popa
    b.torno([(.8,0),(.6,.3),(.5,1.6),(.7,1.9)],(0,19.4,zp),ac,10,None,'aco'); b.volante((0,20.0,zp+2.9),(0,1,.15),1.35,.15,md2,8,True,'madeira',lj); b.tubo([(0,19.5,zp+1.7),(0,19.6,zp+2.9),(0,20.0,zp+2.9)],.22,ac,n=7,kind='aco')
    b.caixa((0,22.4,zp+.55),(2.4,2.0,1.1),md,None,'madeira'); b.caixa((0,22.4,zp+1.2),(2.6,2.1,.3),'#a8431f',None,'couro',ch=.4); b.caixa((0,23.5,zp+2.6),(2.6,.4,2.8),md,None,'madeira'); b.caixa((0,23.25,zp+2.6),(2.0,.2,2.2),'#a8431f',None,'couro',ch=.4)
    for g in(1,-1): b.caixa((g*5.3,21.6,zp+.7),(1.7,4.6,.35),md2,None,'deque'); b.caixa((g*5.3,21.6,zp+.35),(1.4,4.2,.6),md,None,'madeira'); b.caixa((g*7.0,5.6,zc+.7),(1.6,4.4,.35),md2,None,'deque'); b.caixa((g*7.0,5.6,zc+.35),(1.3,4,.6),md,None,'madeira')
    b.osso='Rudder'; b.piv['Rudder']=[0,28.4,4]; b.loft([[A(-.35,28.0+o_,z),A(.35,28.0+o_,z),A(.16,28.0+o_+w,z),A(-.16,28.0+o_+w,z)] for z,w,o_ in((-.8,3.6,-.6),(2.5,4.0,-.4),(5.5,2.6,.2),(9.5,1.5,.9))],ac,'aco'); b.osso='Hull'
    for i,x in enumerate((-3.4,3.4)): b.tubo([(x,20,1.5),(x,25.4,1.2)],.42,ac,n=7,kind='aco'); b.helice((x,26.0,1.2),1.9,'#a8623a',5,'metal','Propeller' if i else 'Propeller_2',1.3)
    b.meta=dict(Velocidade=46,Capacidade=140,W=3.3,seat=(0,22.4,zp+1.4),pas=[(-5.3,21.6,zp+.9),(5.3,21.6,zp+.9),(-7.0,5.6,zc+.9),(7.0,5.6,zc+.9)],stand=(0,-11.5,zc),fish=(-8.6,-11,11),wake=(6.5,26),bow=-31,cam=(0,8,20),deck=zc,
      col=[((0,1,4.2),(15,34,2.0)),((0,22,9.2),(13,10.6,2.0)),((0,-20.5,9.2),(8.6,12,2.0)),((-8.9,1,7.0),(.7,31,4.4)),((8.9,1,7.0),(.7,31,4.4)),((0,17.0,7.7),(17,.5,5)),((0,-14.6,7.7),(14,.5,5)),((-7.4,22,12),(.7,10.5,4)),((7.4,22,12),(.7,10.5,4)),((0,27.2,12),(14,.7,4.4)),((-4.0,-21,12),(.7,13,4),17),((4.0,-21,12),(.7,13,4),-17),((-3.1,14.2,7.7),(2.6,7.6,.5),0,43),((3.1,14.2,7.7),(2.6,7.6,.5),0,43),((0,2.6,6.7),(5.2,4.6,3)),((0,2.6,14),(4.6,1.8,12)),((0,-7.2,18),(1.3,1.3,26)),((0,9.6,18),(1.4,1.4,26)),((0,2,2),(15.5,44,3)),((6,-5.4,6.6),(3.2,4.4,3)),((0,19.4,11.2),(1.4,1.2,2))])
    return b
def submarino():
    b=Barco('Boat_05_AbyssSubmarine'); b.peq=2.2; cp,cp2,ba,ac,vi,ci,lr='#27407a','#1b2b55','#5d86b8','#8fa2bd','#a77bff','#62ecff','#ff9a3c'
    cz=5.0; Y=[16.5,14.5,11,6,0,-5,-8.5,-10.2]; RX=[1.5,2.7,4.5,5.9,6.4,6.2,5.5,4.7]; RZ=[1.4,2.4,3.9,4.9,5.2,5.05,4.6,4.2]; f=lambda y,V:float(np.interp(-y,[-q for q in Y],V))
    from scipy.interpolate import PchipInterpolator as PQ; fx,fz=PQ(-np.array(Y),RX),PQ(-np.array(Y),RZ)
    pt=lambda y,a,e=0:A((float(fx(-y))+e)*math.cos(a),y,cz+(float(fz(-y))+e)*math.sin(a))
    n=28; yy=np.linspace(16.5,-10.2,22); an=np.arange(n)*2*math.pi/n
    def cor(v): h=(v[:,2:3]-cz)/5.2; return np.where(h<-.38,H(ba),np.where(h>.58,H(cp2),H(cp)))
    b.dica=lambda c:(c[0],0,c[2]-cz)
    for a0,a1,c in((-38,218,cp),(218,322,ba)): b.loft(np.array([[pt(y,math.radians(a)) for a in np.linspace(a0,a1,20 if c==cp else 9)] for y in yy]),c,'aco',fecha=False)
    b.dica=None
    b.torno([(1.5,0),(1.05,1.0),(.5,1.7)],(0,16.45,cz),cp2,16,rotm(-90,0,0),'aco')
    for y in(12.5,7.5,2.0,-3.6): b.loft(np.array([[pt(y+d,a,e) for a in an] for d,e in((-.28,-.05),(-.2,.14),(.2,.14),(.28,-.05),(-.28,-.05))]),ac,'aco',cap=(0,0))
    for y in(12.5,7.5,2.0,-3.6):
        for a in np.arange(12)*math.pi/6+.13: b.elips(pt(y,a,.16),.15,cp2,6,4,None,'metal')
    for g in(-1,1): b.tubo([pt(y,math.radians(-38 if g>0 else 218),.03) for y in np.linspace(15.5,-9.8,14)],.13,ac,n=6,kind='aco')
    # janela da frente: aro, cúpula de vidro e cabine por dentro
    ye=-10.2; b.loft(np.array([[A((4.7+e)*math.cos(a),ye-d,cz+(4.2+e)*math.sin(a)) for a in an] for d,e in((-.5,.55),(-.2,.75),(.5,.75),(.8,.45),(.8,-.1),(-.6,-.1),(-.5,.55))]),ac,'aco',cap=(0,0))
    for a in np.arange(14)*2*math.pi/14: b.elips(A(5.45*math.cos(a),ye-.25,cz+4.95*math.sin(a)),.24,lr,7,5,None,'metal')
    D=[[A(4.6*math.cos(q)*math.cos(a),ye-.7-4.6*math.sin(q),cz+4.1*math.cos(q)*math.sin(a)) for a in np.append(an,an[0])] for q in np.radians(np.linspace(0,86,9))]; b.vidro(D)
    for a in(0,math.pi/2,math.pi): b.tubo([A(4.62*math.cos(q)*math.cos(a),ye-.7-4.62*math.sin(q),cz+4.12*math.cos(q)*math.sin(a)) for q in np.radians(np.linspace(0,78,8))],.13,ac,n=6,kind='aco')
    b.torno([(.7,-.1),(.72,.1),(.4,.22)],(0,ye-5.25,cz),ac,12,b.base3((0,-1,0)),'aco')
    fund=-4.2; b.dica=lambda c:(-c[0],0,cz-c[2]); b.loft(np.array([[pt(y,a,-.35) for a in an] for y in(ye+.3,-7,fund)]),cp2,'aco',cap=(0,0)); b.para('frente'); b.loft(np.array([[A(5.9*k*math.cos(a),fund,cz+4.7*k*math.sin(a)) for a in an] for k in(1,.02)]),ba,'aco',cap=(0,1)); b.para('cima')
    zf=2.6; b.loft(np.array([[A(m*w,y,zf) for m in(1,0,-1)] for y,w in((fund,5.2),(-8,4.9),(ye-.7,4.0),(ye-2.6,3.3),(ye-3.6,2.1))]),'#4a5f8e','deque',fecha=False); b.para(None)
    b.caixa((0,-10.6,3.55),(4.4,1.3,1.9),cp,None,'aco',ch=.25); b.caixa((0,-10.35,4.6),(4.5,1.3,.2),cp2,rotm(-16,0,0),'aco'); [b.elips((x,-10.2,4.76),(.28,.28,.09),c,10,5,rotm(-16,0,0),'brilho',osso='Lanterns') for x,c in((-1.6,ci),(-.85,vi),(.85,lr),(1.6,ci))]; b.anel((0,-10.25,4.76),.42,.06,ci,14,5,rotm(-16,0,0),'brilho','Lanterns')
    b.volante((0,-9.5,4.25),(0,1,.35),.72,.10,ac,3,k='aco',cub=ci)
    b.caixa((0,-7.6,3.0),(1.2,1.2,.8),cp2,None,'aco'); b.caixa((0,-7.6,3.55),(2.2,1.8,.34),'#6a4fc0',None,'couro',ch=.4); b.caixa((0,-6.7,4.6),(2.2,.36,2.0),'#6a4fc0',rotm(-8,0,0),'couro',ch=.4)
    for g in(1,-1): b.caixa((g*3.2,-6.3,3.3),(1.7,2.6,.34),'#6a4fc0',None,'couro',ch=.4); b.caixa((g*3.2,-6.3,2.9),(1.5,2.4,.5),cp2,None,'aco')
    b.torno([(1.3,0),(1.35,.1),(1.2,.2)],(0,fund-.12,5.2),ac,16,b.base3((0,-1,0)),'aco'); b.anel((0,fund-.3,5.2),.72,.09,lr,12,5,b.base3((0,-1,0)),'aco')
    # convés em cima, guarda e torre com escotilha
    zt=10.45; b.para('cima'); b.loft(np.array([[A(m*w,y,zt) for m in(1,0,-1)] for y,w in((10.6,2.4),(8,3.1),(-2,3.4),(-7,2.9),(-8.6,2.0))]),'#3d5488','deque',fecha=False,gros=.0); b.para(None)
    C=[A(w*g,y,zt-.25) for g,ys in((1,1),(-1,-1)) for y,w in(((10.6,2.4),(8,3.1),(-2,3.4),(-7,2.9),(-8.6,2.0)) if g>0 else ((-8.6,2.0),(-7,2.9),(-2,3.4),(8,3.1),(10.6,2.4)))]; b.tubo(C+[C[0]],.26,ac,.38,n=6,ref=(0,0,1),kind='aco',red=(0,0))
    for g in(1,-1):
        P=[A(g*w,y,zt) for y,w in((9.8,2.5),(6.4,3.15),(2.6,3.25),(-1.2,3.35),(-5.0,3.1))]; [b.cano([p,p+A(g*.12,0,2.0)],.10,lr,'tinta',6) for p in P]; b.cano([p+A(g*.12,0,2.0) for p in P],.11,lr,'tinta',6); b.cano([p+A(g*.07,0,1.05) for p in P],.07,lr,'tinta',5)
        # escada lateral
        for x_ in(3.4,4.9): b.cano([pt(x_,math.radians(90-g*62),.35),pt(x_,math.radians(90-g*80),.35),pt(x_,math.radians(90-g*100),.35)],.10,lr,'tinta',5)
        for q in(66,76,86,96): b.cano([pt(3.4,math.radians(90-g*q),.35),pt(4.9,math.radians(90-g*q),.35)],.09,lr,'tinta',5)
        # olhos-farol, como um peixe das profundezas
        c=A(g*3.9,-9.6,9.3); b.holofote(c,(g*.10,-1,-.10),1.05,cp,'#e2fbff','aco',(g*3.6,-8.3,8.3)); b.anel(c+A(g*.05,-.5,-.05),1.15,.12,ci,18,5,b.base3((g*.10,-1,-.10)),'brilho','Lanterns'); b.holofote((g*3.6,-10.6,.9),(g*.08,-1,-.05),.62,cp2,'#bff6ff','aco',(g*3.2,-9.4,1.8))
        # nadadeiras laterais e leme em X
        b.osso='Hull'
        for i,(d,l,w) in enumerate(((0,6.4,1.7),(1.7,5.0,1.4),(3.1,3.6,1.15))): p=A(g*5.7,1.8+d,cz-.5); b.tufo(p,p+A(g*l*.55,1.2,.1),p+A(g*l*.95,3.4+d*.4,-.7),w,cp if i%2==0 else '#6a4fc0',vi,.13,ref=(0,1,0),n=8,m=7,perfil=[1,1.05,.95,.7,.10],kind='aco')
        o=b.osso; b.osso='Brilho'; b.tubo([(g*6.2,1.1,cz-.4),(g*9.2,2.6,cz-.35),(g*11.7,5.0,cz-.95)],[.13,.10,.03],ci,n=5,kind='brilho')
        # linha bioluminescente e pintas
        b.tubo([pt(y,math.radians(90-g*(74+9*math.sin(y*.45))),.05) for y in np.linspace(14.8,-8.8,26)],.12,lambda v:mix(H(ci),H(vi),np.clip((v[:,1:2]+8)/22,0,1)),n=5,kind='brilho')
        for k,y in enumerate(np.linspace(13.5,-7.5,10)): b.elips(pt(y,math.radians(90-g*(99+7*(k%2))),.02),(.20,.26,.20),vi if k%3 else ci,8,5,None,'brilho')
        b.osso=o
        for y in(9.8,5.0,.2): p=pt(y,math.radians(90-g*48),.0); M=b.base3(nz(p-A(0,y,cz))); b.anel(p,.72,.19,ac,14,6,M,'aco'); b.torno([(.66,0),(.5,.10)],p,'#9af4ff',12,M,'brilho',osso='Lanterns')
        b.torno([(.38,0),(.38,1.2),(.52,1.25),(.52,1.6),(.34,1.62)],pt(-6.0,math.radians(90-g*115),-.2),cp2,9,b.base3((g,0,-.5)),'aco'); b.att['Bolhas_'+('E' if g>0 else 'D')]=pt(-6.0,math.radians(90-g*115),1.7).tolist()
        for s_ in(1,-1): p=A(g*1.0,14.4,cz+s_*1.0); b.tufo(p,p+A(g*2.4,1.0,s_*2.4),p+A(g*3.9,3.2,s_*3.9),1.5,cp,vi,.12,ref=(0,1,0),n=8,m=6,perfil=[1,1,.95,.75,.2],kind='aco')
    # torre
    b.torno([(2.0,0),(1.95,2.2),(1.7,2.7),(1.2,2.85)],(0,1.2,zt),cp,18,None,'aco',esc=(1,1.45)); b.torno([(2.04,.95),(2.09,1.05),(2.09,1.45),(2.04,1.55)],(0,1.2,zt),lr,18,None,'tinta',esc=(1,1.45),cap=(0,0)); b.torno([(1.15,0),(1.2,.15),(1.0,.35),(.2,.42)],(0,1.0,zt+2.8),ac,14,None,'aco'); b.anel((0,1.0,zt+3.35),.55,.08,lr,12,5,None,'tinta')
    for a in(-.75,0,.75): p=A(2.0*math.sin(a),1.2-2.9*math.cos(a),zt+1.9); M=b.base3((math.sin(a),-math.cos(a),0)); b.anel(p,.44,.12,ac,12,5,M,'aco'); b.torno([(.4,0),(.3,.08)],p,ci,10,M,'brilho',osso='Lanterns')
    b.tubo([(0,3.2,zt+2.6),(0,3.2,zt+4.6)],[.28,.20],ac,n=8,kind='aco'); b.tubo([(-1.2,2.8,zt+2.4),(-1.2,2.8,zt+5.4),(-1.2,2.2,zt+5.6)],.16,ac,n=7,kind='aco'); b.elips((-1.2,1.95,zt+5.6),(.24,.16,.24),ci,8,5,None,'brilho',osso='Lanterns')
    b.osso='Sonar'; b.piv['Sonar']=[0,3.2,zt+4.8]; M=b.base3((0,-1,.35)); c=A(0,2.9,zt+5.4); b.torno([(.2,-.35),(.9,-.15),(1.55,.35),(1.62,.45),(1.45,.42),(.8,.05)],c,ac,20,M,'aco'); b.anel(c+M@A(0,0,.42),1.55,.10,vi,22,5,M,'brilho'); b.tubo([c,c+M@A(0,0,1.0)],.08,ac,n=5,kind='aco'); b.elips(c+M@A(0,0,1.1),.20,ci,8,6,None,'brilho'); b.torno([(.34,-.5),(.34,.2),(.2,.4)],(0,3.2,zt+4.9),cp2,10,None,'aco'); b.osso='Hull'
    # guincho e compartimento de peixes no convés de trás
    c=A(0,6.6,zt+.75); b.torno([(1.45,-.75),(1.5,-.6),(1.35,-.45),(1.35,.5),(1.5,.6),(1.4,.75)],c,ac,16,None,'aco'); b.torno([(1.38,-.42),(1.40,0),(1.38,.46)],c,'#7cf2ff',16,None,'brilho',cap=(0,0),osso='Lanterns'); b.elips(c+A(0,0,.72),(1.3,1.3,.40),cp,14,6,None,'aco'); b.anel(c+A(0,0,1.2),.42,.09,lr,12,5,None,'tinta')
    for i in range(5): a=i*1.257+.3; q=c+A(math.cos(a)*1.44,math.sin(a)*1.44,-.05+.12*(i%2)); T=A(-math.sin(a),math.cos(a),0); b.elips(q,(.30,.10,.17),lr if i%2 else vi,8,5,b.base3((0,0,1),(0,0,1)) if False else rotm(0,0,math.degrees(a)+90),'tinta'); b.tufo(q-T*.22,q-T*.35,q-T*.52,.17,lr if i%2 else vi,None,.3,ref=(0,0,1),m=4,n=5,perfil=[.2,.6,.9,1,1],kind='tinta')
    # braço mecânico na frente, do lado direito do piloto
    p=pt(-5.0,math.radians(196),.1); J=[p,p+A(-1.6,-1.2,.5),p+A(-1.9,-5.0,1.0),p+A(-.6,-8.2,-.9)]
    b.torno([(1.0,-.4),(1.0,.5),(.7,.7)],p,cp2,12,b.base3((-1,0,0)),'aco'); b.tubo(J[:2],.42,ac,n=8,kind='aco'); b.tubo(J[1:3],[.40,.32],lr,n=8,kind='tinta'); b.tubo(J[2:],[.30,.24],ac,n=8,kind='aco'); [b.elips(q,r,cp2,10,7,None,'aco') for q,r in((J[1],.62),(J[2],.52),(J[3],.40))]; b.tubo([J[1]+A(0,-.3,.55),J[2]+A(0,.6,.5)],.13,'#dfe8f2',n=6,kind='aco')
    for a in(0,2.094,4.189): d=A(math.cos(a),0,math.sin(a)); b.tubo(b.suave([J[3],J[3]+d*.9+A(0,-.5,0),J[3]+d*.85+A(0,-1.4,0),J[3]+d*.2+A(0,-2.0,0)],8),b.raio([.20,.20,.16,.05],8),ac,n=6,kind='aco')
    # hélices em aro
    for i,x in enumerate((-3.3,3.3)):
        c=A(x,15.4,cz-1.2); b.tubo([(x*.75,11.6,cz-1.0),(x,13.6,cz-1.2),(x,15.2,cz-1.2)],[.65,.6,.5],cp2,n=9,kind='aco'); b.anel(c,1.95,.28,cp,20,7,rotm(90,0,0),'aco'); b.osso='Brilho'; b.anel(c+A(0,.28,0),1.95,.09,vi,20,5,rotm(90,0,0),'brilho'); b.osso='Hull'
        for a in(.78,2.35,3.93,5.5): b.tubo([c+A(math.cos(a)*.3,-.5,math.sin(a)*.3),c+A(math.cos(a)*1.95,-.1,math.sin(a)*1.95)],.13,ac,n=5,kind='aco')
        b.helice(c+A(0,.1,0),1.7,'#d9b25c',5,'metal','Propeller' if i else 'Propeller_2',1.0)
    b.osso='Rudder'; b.piv['Rudder']=[0,17.2,cz]; b.loft([[A(-.2,17.2,z),A(.2,17.2,z),A(.08,17.2+w,z),A(-.08,17.2+w,z)] for z,w in((cz-2.4,1.0),(cz-1,2.1),(cz+1,2.1),(cz+2.4,1.0))],'#6a4fc0','aco'); b.osso='Hull'
    b.att.update(Farol=[3.9,-10.6,9.2],Farol2=[-3.9,-10.6,9.2],LampAttachment_1=[0,-9,7.5],LampAttachment_2=[0,1,zt+4.5],Sonar=[0,2.9,zt+5.4])
    b.meta=dict(Velocidade=48,Capacidade=200,W=6.4,seat=(0,-7.6,3.8),pas=[(-3.2,-6.3,3.6),(3.2,-6.3,3.6)],stand=(0,-4.6,zt),fish=(-3.6,-4,13),wake=(3.4,16.5),bow=-15.5,cam=(0,0,13),deck=zt,
      col=[((0,3,cz),(10.6,25,6.0)),((0,2,9.3),(6.4,20,2.3)),((0,-7.4,2.0),(9.4,11,1.2)),((-5.3,-8.6,5),(.6,8,7)),((5.3,-8.6,5),(.6,8,7)),((0,-13.6,5),(7,1.2,6.4)),((0,-7.8,9.6),(9,7,1.0)),((0,1.2,zt+1.4),(4,5.6,2.8)),((0,6.6,zt+.8),(2.8,2.8,1.8)),((-3.4,2,zt+1.1),(.3,16,2.2)),((3.4,2,zt+1.1),(.3,16,2.2))])
    return b
