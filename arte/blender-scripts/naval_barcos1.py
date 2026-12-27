from nave import *
def bote():
    b=Barco('Boat_01_WoodenSkiff'); az,mad,esc,cl='#7cc4e6','#d8a468','#a5713f','#e8c08a'
    b.casco([(7.1,2.35,1.75,.55,1.0,3.05,.35),(4.6,2.95,2.3,.12,.75,2.75,0),(1.0,3.2,2.6,0,.65,2.6,0),(-2.4,2.85,2.15,.05,.75,2.75,0),(-5.2,1.85,1.15,.35,1.05,3.2,-.1),(-6.9,.72,.40,.95,1.6,3.75,-.35),(-7.35,.10,.06,1.5,2.0,4.0,-.55)],.10,.24,.62)
    b.faixas([(0,.20,az,'casco'),(.20,1,mad,'casco')],28,corp=None); b.friso(.20,.075,'#f6ead2','madeira'); b.borda(.20,.13,esc); b.dentro(.72,cl,'#c79058',nu=20)
    for u in(.14,.30,.46,.62,.76): # costelas
        for g in(1,-1): P=[b.sec(u,t)*A(g,1,1)+A(-g*.29,0,0) for t in(.03,.14,.26,.36)]; b.tubo(P,.13,esc,.10,n=6,kind='madeira')
    # talha-mar e quilha
    b.tubo([(0,-6.6,.7),(0,-7.35,1.5),(0,-7.75,2.7),(0,-8.05,4.35)],[.13,.16,.17,.15],esc,n=8,kind='madeira'); b.tubo([(0,7.0,.42),(0,3,.0),(0,-3,.0),(0,-6.6,.7)],.12,esc,n=6,kind='madeira')
    # bancos
    for y,w in((3.4,b.larg(4.1,1.6,.06)),(-.2,b.larg(.4,1.6,.06)),(-3.2,b.larg(-3.9,1.6,.06))): b.caixa((0,y,1.62),(w*2,1.35,.20),cl,None,'deque'); b.caixa((0,y,1.15),(.5,.9,.8),esc,None,'madeira')
    b.caixa((0,3.4,1.79),(2.0,1.2,.16),az,None,'tecido')
    # remendo pregado
    for g,u,t in((1,.40,.42),(-1,.62,.40)):
        c=b.sec(u,t,.05)*A(g,1,1); n=b.norm(u,t)*A(g,1,1); M=b.base3(n); b.caixa(c,(1.5,.62,.10),cl,M@rotm(0,0,8*g),'madeira'); [b.elips(c+M@A(x,y,.07),.05,'#6b6258',6,4,None,'metal') for x in(-.6,.6) for y in(-.18,.18)]
    # caixa térmica azul
    c=A(.72,1.55,1.24); b.caixa(c,(1.35,.95,.95),'#4fa8d8',None,'tinta',ch=.12); b.caixa(c+A(0,0,.58),(1.45,1.05,.24),'#fdfaf2',None,'tinta',ch=.3); b.tubo([c+A(-.72,0,.35),c+A(-.80,0,.85),c+A(.80,0,.85),c+A(.72,0,.35)],.05,'#fdfaf2',n=5,kind='tinta')
    # cesto e corda enrolada
    b.torno([(.42,0),(.55,.35),(.60,.62),(.52,.64),(.42,.20)],(-1.25,1.5,.72),'#cfa05c',14,None,'palha',cap=(1,1)); b.rolo((0,-5.85,2.05),.42,.085,3); b.caixa((0,-5.75,1.98),(1.5,1.5,.14),cl,None,'deque')
    # boia na lateral, remo
    u=.50; p=b.sec(u,.16,.20); b.boia(p,b.norm(u,.16),.62,.17); q=b.sec(u,0); b.corda([q+A(-.1,-.3,.1),p+A(.05,-.2,.55),p+A(.05,.2,.55),q+A(-.1,.3,.1)],.045)
    for m in(1,): # remo pousado na borda oposta
        P=[A(-2.72,3.9,3.02),A(-2.88,-3.6,3.10)]; b.tubo(P,.10,'#e3bd84',n=7,kind='madeira'); b.tufo(P[1]+A(0,.1,0),P[1]+A(0,-.9,.02),P[1]+A(.10,-2.0,.05),.36,'#e3bd84',az,.16,ref=(0,0,1),n=8,m=6,perfil=[.3,.8,1,1,.7],kind='madeira'); b.tubo([P[0],P[0]+A(0,.42,0)],.13,az,n=7,kind='tecido')
        for y in(1.9,-1.4): b.tubo([(-3.06,y,2.62),(-3.10,y,2.95),(-2.95,y,3.2)],.06,'#6b6258',n=5,kind='metal')
    # mastro com lanterna e bandeirinha
    x,y=1.75,6.35; b.tubo([(x,y,.9),(x,y,6.3)],[.12,.085],esc,n=8,kind='madeira'); b.tubo([(x,y,5.95),(x+.35,y+.35,6.45),(x+.95,y+.75,6.35),(x+1.15,y+.9,6.0)],.07,'#6b6258',n=6,kind='metal'); b.lampiao((x+1.15,y+.9,4.98),.95,.27,'#ffd98a','#7a6a58'); b.att['LampAttachment_1']=[x+1.15,y+.9,5.4]
    b.osso='Flag_or_Sail'; b.piv['Flag_or_Sail']=[x,y,6.0]; b.loft([[A(x,y+.08+i*.28,5.85+s_*(.42*(1-i/6))+.05*math.sin(i*1.2)) + A(.07*math.sin(i*1.1),0,0) for s_ in(-1,-.33,.33,1)] for i in range(7)],az,'tecido',fecha=False,gros=.05)
    # leme com cana
    b.osso='Rudder'; b.piv['Rudder']=[0,7.55,2.0]; b.loft([[A(-.08,7.55,z),A(.08,7.55,z),A(.06,7.55+w,z),A(-.06,7.55+w,z)] for z,w in((-.25,.95),(.4,1.25),(1.2,1.1),(1.9,.62),(3.2,.42))],esc,'madeira'); b.tubo([(0,7.75,3.15),(0,6.6,3.45),(0,5.3,3.30)],[.12,.10,.12],cl,n=7,kind='madeira'); b.osso='Hull'
    b.meta=dict(Velocidade=26,Capacidade=20,W=1.0,seat=(0,3.4,1.9),pas=[(0,-.2,1.9),(0,-3.2,1.9)],stand=(0,1.6,.72),fish=(-2.4,-3.2,3.0),wake=(2.0,7.2),bow=-7.9,cam=(0,1,6),deck=.72,
      col=[((0,0,.36),(4.6,12.5,.72)),((-2.75,.6,1.7),(.5,10.5,2.2)),((2.75,.6,1.7),(.5,10.5,2.2)),((0,6.9,1.8),(4.4,.5,2.4)),((0,-6.0,1.9),(2.4,1.8,3))])
    return b
def lancha():
    b=Barco('Boat_02_CoralBoat'); cor,tq,br,am='#ff6f5e','#1cb8b4','#fffaf0','#ffcf4a'
    b.casco([(9.2,3.15,2.75,.55,1.05,3.0,.55),(6,3.5,3.0,.35,.95,3.05,0),(1,3.75,3.05,.25,.95,3.25,0),(-3.5,3.55,2.45,.3,1.25,3.65,-.2),(-7.5,2.5,1.15,.65,1.9,4.2,-.9),(-10.2,1.0,.32,1.5,2.7,4.65,-1.6),(-11.0,.10,.05,2.4,3.2,4.8,-1.9)],.62,.26,.6)
    b.faixas([(0,.17,tq,'tinta'),(.17,.62,cor,'tinta'),(.62,1,br,'tinta')],30)
    b.friso(.17,.07,am,'tinta'); b.friso(.62,.10,br,'tinta'); b.borda(.19,.13,br,'tinta')
    # pintura de peixe tropical: listras curvas, olho e barbatanas
    ar=lambda u,k:(lambda t:u+k*math.sin((t-.17)/.45*math.pi)*.035)
    for u,w,c in((.70,.050,br),(.752,.016,'#22405e'),(.50,.042,br),(.545,.013,'#22405e'),(.30,.034,br)): b.pinta(ar(u,1),ar(u+w,1),.18,.615,c)
    for g in(1,-1):
        u,t=.845,.33; n=b.norm(u,t)*A(g,1,1); c=b.sec(u,t)*A(g,1,1); M=b.base3(n); b.elips(c,(.62,.62,.13),am,16,6,M,'tinta'); b.elips(c+n*.05,(.50,.50,.13),br,16,6,M,'tinta'); b.elips(c+n*.10+M@A(-g*.06,0,0),(.32,.32,.12),'#1b2c40',14,6,M,'tinta'); b.elips(c+n*.2+M@A(-g*.17,.12,0),(.10,.10,.05),'#ffffff',8,4,M,'brilho',osso='Hull')
        # barbatana peitoral e cauda na popa
        c=b.sec(.60,.36,.03)*A(g,1,1)
        for i,(a,l) in enumerate(((.15,1.5),(-.12,1.75),(-.40,1.45))): b.tufo(c+A(0,0,-i*.14),c+A(g*.22,l*.55,a*l*.6),c+A(g*.14,l,a*l),.34,am,'#ff9c3c',.22,ref=(0,0,1),n=6,m=5,perfil=[.6,1,1,.8,.12],kind='tinta')
        p=A(g*3.0,7.9,3.1)
        for i,(l,h,w) in enumerate(((2.9,2.9,.62),(2.6,1.7,.55),(2.0,.7,.45))): b.tufo(p+A(0,-.5+i*.35,-.1*i),p+A(g*.15,l*.45,h*.42),p+A(g*.42,l,h),w,tq if i%2==0 else cor,am,.16,ref=(0,.7,-.7),n=7,m=7,perfil=[1,1.05,1,.85,.15],kind='tinta')
    b.dentro(1.15,br,'#e9c48e',u0=0,u1=.80,nu=20,k='tinta')
    # convés da proa fechado
    U=np.linspace(.60,1,12); D=[]
    for u in U: a=b.sec(u,0); D.append([A(m*max(a[0]-.2,.0),a[1],a[2]+.08+.22*(1-m*m)*min(1,a[0]/1.5)) for m in np.linspace(1,-1,7)])
    b.para('cima'); b.loft(np.array(D),br,'tinta',fecha=False); b.para(None); a=np.array(D[0]); b.antepara(a[0][1],1.15,a[0][2]+.05,br); b.caixa((0,a[0][1]+.10,2.6),(1.5,.12,1.5),'#e9c48e',None,'deque'); b.elips((.5,a[0][1]+.2,2.6),.09,am,7,5,None,'metal')
    b.para('cima'); b.loft(np.array([[q*A(.42,1,1)+A(0,0,.05) for q in r] for r in D[1:-1]]),tq,'tinta',fecha=False); b.para(None)
    # para-brisa baixo
    yb=b.sec(.60,0)[1]; Q=lambda a,h,r:A(math.sin(a)*3.05*r,yb+.15-1.55*(math.cos(a)-.2)*r+h*.55,b.sec(.60,0)[2]+.2+h); an=np.linspace(-1.35,1.35,11); lo=[Q(a,0,1) for a in an]; hi=[Q(a,1.35,.93) for a in an]; b.vidro([lo,hi]); b.cano(hi,.075,br,'tinta',6); b.cano(lo,.085,cor,'tinta',6); [b.cano([lo[i],hi[i]],.055,br,'tinta',5) for i in(0,3,7,10)]
    # console e volante
    b.caixa((0,-.55,2.1),(2.3,.95,1.9),br,None,'tinta',ch=.12); b.caixa((0,-.35,3.10),(2.4,.9,.16),tq,rotm(-22,0,0),'tinta'); b.volante((0,.22,2.95),(0,1,.45),.55,.075,'#22405e',3,k='couro',cub=am); b.elips((.72,-.05,3.18),(.20,.20,.08),'#1b2c40',10,5,rotm(-22,0,0)); b.elips((-.72,-.05,3.18),(.20,.20,.08),'#1b2c40',10,5,rotm(-22,0,0))
    def banco(c,w=1.9): c=A(*c); b.caixa(c+A(0,0,-.45),(w*.8,1.2,.55),br,None,'tinta'); b.caixa(c+A(0,0,-.10),(w,1.5,.34),cor,None,'couro',ch=.4); b.caixa(c+A(0,.80,.62),(w,.34,1.35),cor,rotm(-10,0,0),'couro',ch=.4); b.caixa(c+A(0,.77,.95),(w*1.02,.36,.24),br,rotm(-10,0,0),'couro',ch=.4)
    banco((0,1.75,1.92)); banco((-1.95,-2.3,1.8),1.6); banco((1.95,-2.3,1.8),1.6)
    # caixa de peixe grande
    c=A(0,5.35,1.92); b.caixa(c,(3.7,1.75,1.5),br,None,'tinta',ch=.10); b.caixa(c+A(0,0,.88),(3.9,1.95,.30),tq,None,'tinta',ch=.3); b.caixa(c+A(0,0,1.05),(2.2,1.0,.10),am,None,'tinta'); [b.caixa(c+A(x,-.93,.55),(.42,.12,.36),'#c9d3d8',None,'metal') for x in(-1.1,1.1)]
    b.elips(c+A(0,-.92,-.12),(.62,.06,.34),cor,12,5); b.tufo(c+A(.55,-.92,-.12),c+A(.8,-.94,-.12),c+A(1.02,-.94,-.12),.34,cor,cor,.2,ref=(0,0,1),m=4,n=5,perfil=[.2,.6,.9,1,1])
    # arco com luzes e suportes de vara
    A0=[A(3.2,3.9,3.2),A(3.1,3.75,5.6),A(2.5,3.6,6.55),A(0,3.5,6.8)]; P=A0+[p*A(-1,1,1) for p in A0[:-1][::-1]]; b.cano(P,.14,br,'tinta',8); b.cano([A(3.05,3.75,5.2),A(-3.05,3.75,5.2)],.08,br,'tinta',6)
    for x in(-1.7,1.7): b.cano([A(x,3.72,4.7),A(x*1.03,3.95,5.75)],.15,tq,'tinta',8,(0,0))
    b.lampiao((0,3.5,6.86),.95,.30,'#fff0b0','#e8eef0',k='tinta'); b.att['LampAttachment_1']=[0,3.5,7.3]
    for g,c in((1,'#ff4a4a'),(-1,'#3ce07a')): p=b.sec(.90,0)*A(g,1,1)+A(-g*.05,0,.22); b.caixa(p,(.34,.5,.22),'#c9d3d8',None,'metal'); b.elips(p+A(g*.06,-.10,.18),(.17,.20,.15),c,9,6,None,'brilho',osso='Lanterns')
    b.att['LampAttachment_2']=[0,-9.6,5.2]
    # conchas, coral e corda na proa
    p=b.sec(.97,0); b.concha((0,p[1]+.55,p[2]+.34),(0,-.15,1),.62)
    for g in(1,-1): q=b.sec(.93,.05,.06)*A(g,1,1); b.corda([b.sec(u,.10,.06+.0)*A(g,1,1)+A(0,0,-.22*math.sin((u-.62)/.09*math.pi)**2) for u in np.linspace(.62,.98,18)],.06,'#f3dcae')
    q=A(1.05,-6.3,4.45)
    for d,l in((A(.4,-.2,1),.8),(A(-.4,.1,1),.65),(A(.05,.5,1),.7)): d=nz(d); b.tubo([q,q+d*l*.6,q+d*l],[.10,.085,.04],'#ff5f7a',n=6,kind='liso'); b.elips(q+d*l,.07,'#ffd0d8',6,4)
    b.elips((-1.0,-6.4,4.5),(.26,.32,.16),'#ffd0a8',10,5); b.rolo((0,-5.0,4.42),.42,.08,2,'#f3dcae')
    # motor externo e hélice
    b.osso='Motor'; b.piv['Motor']=[0,9.55,2.6]; b.caixa((0,9.55,2.5),(1.0,.5,1.5),'#c9d3d8',None,'aco'); b.torno([(.42,0),(.82,.18),(.90,.75),(.82,1.35),(.5,1.72)],(0,10.3,2.85),br,14,None,'tinta',esc=(.85,1.18)); b.torno([(.915,.62),(.93,.80),(.915,.98)],(0,10.3,2.85),cor,14,None,'tinta',esc=(.86,1.19),cap=(0,0)); b.torno([(.72,1.42),(.80,1.36),(.84,1.22)],(0,10.3,2.86),tq,14,None,'tinta',esc=(.87,1.2),cap=(0,0))
    b.loft([[A(m*.26,10.1+dy,z) if abs(m)==1 and dy==0 else A(0,10.1+dy,z) for m,dy in((1,0),(0,.62*w),(-1,0),(0,-.55*w))] for z,w in((-.55,.6),(.1,1),(1.2,1.1),(2.9,1.2))],'#d8e0e4','aco'); b.torno([(.10,-.75),(.30,-.45),(.30,.45),(.20,.62)],(0,10.35,.30),'#d8e0e4',10,rotm(-90,0,0),'aco'); b.caixa((0,10.45,.98),(1.0,1.1,.09),'#d8e0e4',None,'aco')
    b.osso='Hull'; b.helice((0,11.15,.30),.72,'#ffcf4a',3,'metal',eixo=.42)
    b.osso='Flag_or_Sail'; x,y=2.5,3.6; b.cano([A(x,y,6.5),A(x,y,8.6)],.055,br,'tinta',5); b.piv['Flag_or_Sail']=[x,y,8.0]; b.loft([[A(x+.09*math.sin(i*1.1),y+.06+i*.30,8.05+k*.42*(1-.12*(i==6))) for k in(-1,-.3,.3,1)] for i in range(7)],lambda v:np.where(v[:,2:3]>8.05,H(cor),H(am)),'tecido',fecha=False,gros=.05); b.osso='Hull'
    b.meta=dict(Velocidade=44,Capacidade=40,W=1.45,seat=(0,1.75,2.05),pas=[(-1.95,-2.3,1.95),(1.95,-2.3,1.95)],stand=(0,3.6,1.15),fish=(-3.2,3.6,4),wake=(2.6,10.2),bow=-12.6,cam=(0,1,7),deck=1.15,
      col=[((0,.8,.6),(5.8,17,1.1)),((-3.4,1.4,2.1),(.6,15,2.4)),((3.4,1.4,2.1),(.6,15,2.4)),((0,9.1,2.0),(6,.6,2.4)),((0,-7.2,2.6),(4.2,5.4,3.6)),((0,-.6,2.1),(2.2,.8,2)),((0,5.35,2),(3.6,1.7,1.9))])
    return b
def cortador():
    b=Barco('Boat_Mist'); mad,esc,lat,vd,ln='#5b4250','#3b2a3a','#a98a52','#3fe0cb','#2c5a62'
    b.casco([(12.0,1.35,.85,1.7,2.4,5.1,1.1),(9.2,2.55,1.75,.7,1.4,4.15,.2),(4.5,3.25,2.35,.3,1.0,3.45,0),(-1,3.35,2.35,.25,1.0,3.35,0),(-6,2.75,1.6,.45,1.4,3.85,-.2),(-10.2,1.55,.65,1.1,2.2,5.0,-.9),(-12.6,.42,.15,2.2,3.4,6.3,-1.5),(-13.2,.12,.05,2.9,4.0,6.8,-1.7)],.12,.26,.68)
    b.faixas([(0,.07,lat,'metal'),(.07,.30,ln,'casco'),(.30,1,mad,'casco')],34); b.friso(.30,.075,lat,'metal'); b.borda(.20,.14,esc); b.dentro(1.25,'#6b4d58','#8a6656',u0=0,u1=.86,nu=22)
    # proa e popa em raiz enrolada
    b.tubo(b.suave([(0,-9.6,.75),(0,-12.6,1.9),(0,-14.4,4.4),(0,-15.1,7.0),(0,-14.9,9.0),(0,-13.8,9.9),(0,-12.8,9.2),(0,-13.1,8.3),(0,-13.8,8.5)],26),b.raio([.16,.30,.36,.34,.30,.24,.19,.14,.07],26),esc,n=9,kind='madeira')
    b.tubo(b.suave([(0,-12.2,2.0),(.36,-13.7,3.8),(-.26,-14.9,5.6),(.30,-15.2,7.4),(-.05,-14.9,9.1)],20),b.raio([.05,.13,.13,.11,.04],20),lat,n=6,kind='metal')
    b.tubo(b.suave([(0,11.2,1.2),(0,12.9,3.4),(0,13.7,5.6),(0,13.4,7.4),(0,12.4,7.8),(0,12.0,6.9),(0,12.6,6.6)],20),b.raio([.20,.28,.27,.23,.18,.13,.07],20),esc,n=8,kind='madeira')
    for g in(1,-1): # raízes subindo pelo casco
        for u0,u1,t0,t1,r in((.99,.70,.75,.35,.15),(.97,.60,.95,.62,.17),(.03,.24,.55,.42,.14),(.02,.34,.85,.70,.15)):
            P=[b.sec(u,mix(t0,t1,k)+.05*math.sin(k*9+u0*7),.06)*A(g,1,1) for k,u in((k,mix(u0,u1,k)) for k in np.linspace(0,1,12))]; b.tubo(P,[r*(1-.8*k) for k in np.linspace(0,1,12)],esc,n=6,kind='madeira')
        for u,t,h in((.90,.40,.85),(.80,.52,.62),(.86,.60,.5),(.13,.45,.65)): p=b.sec(u,t)*A(g,1,1); n=b.norm(u,t)*A(g,1,1); b.cristal(p,n+A(0,-.3,.6),h,.16,vd,'Lanterns'); b.cristal(p+A(0,.2,-.05),n+A(0,.5,.1),h*.6,.12,'#7ff0ff','Lanterns')
        # lanternas laterais em braço
        for u in(.30,.62): p=b.sec(u,0)*A(g,1,1); b.tubo([p,p+A(g*.15,0,1.1),p+A(g*.55,0,1.65),p+A(g*.95,0,1.45)],[.09,.08,.07,.05],lat,n=6,kind='metal'); b.lampiao(p+A(g*.95,0,.35),.98,.30,vd,lat)
    # farol da proa
    f=b.holofote((0,-13.0,7.1),(0,-1,-.10),.72,lat,'#c8fff4','metal',(0,-12.6,6.0)); b.att['Farol']=[0,-13.5,7.05]; b.att['LampAttachment_1']=[0,-13.6,7.05]; b.att['LampAttachment_2']=[0,3.4,4.6]
    # mastro com vela de junco
    m=A(0,-3.4,0); b.tubo([m+A(0,0,1.2),m+A(0,0,13.6)],[.26,.13],esc,n=9,kind='madeira'); [b.anelT(m+A(0,0,z),A(0,0,1),.26-.008*z,.07,lat,'metal',n=9) for z in(2.2,6.0,12.6)]; b.elips(m+A(0,0,13.75),.22,lat,8,6,None,'metal')
    b.osso='Flag_or_Sail'; b.piv['Flag_or_Sail']=[0,-3.4,8]; Z=[6.4,7.7,9.0,10.3,11.6,12.7]; fr=[-1.7,-1.8,-1.75,-1.6,-1.25,-.6]; tr=[5.0,5.4,5.3,4.8,3.8,2.3]; S=[]
    for i,z in enumerate(Z):
        S.append([A(.22+.42*math.sin(k*math.pi),-3.4+mix(fr[i],tr[i],k),z+k*.55) for k in np.linspace(0,1,8)])
        b.tubo([S[-1][0]+A(.02,-.2,0),S[-1][3]+A(.06,0,0),S[-1][7]+A(.02,.2,0)],.075,lat if i in(0,5) else esc,n=5,kind='madeira')
        if i<5:
            z2=Z[i+1]; q=[A(.36+.56*math.sin(k*math.pi),-3.4+mix((fr[i]+fr[i+1])/2,(tr[i]+tr[i+1])/2+.18,k),(z+z2)/2+k*.55) for k in np.linspace(0,1,8)]; S.append(q)
    b.loft(np.array(S),lambda v:mix(H('#24505a'),H('#3a7d80'),np.clip((v[:,2:3]-6)/7,0,1)),'lona',fecha=False,gros=.06)
    c=A(.80,-1.7,9.7)
    for g in(1,-1): b.anel(c+A(.16 if g>0 else -.42,0,0),.95,.10,vd,16,5,rotm(0,90,0),'tinta',arco=(40,320)); b.cristal(c+A(.16 if g>0 else -.42,0,-.5),(0,0,1),1.0,.18,vd,'Flag_or_Sail',4,'tinta')
    b.osso='Hull'
    for g in(1,-1): b.corda([m+A(0,0,12.3),b.sec(.70,0)*A(g,1,1)],.045,'#8f7a5c'); b.corda([m+A(0,0,12.3),b.sec(.48,0)*A(g,1,1)],.045,'#8f7a5c')
    b.corda([m+A(0,0,12.8),A(0,-14.6,9.2)],.045,'#8f7a5c')
    # toldo de tecido sobre o leme
    for g in(1,-1):
        for y in(4.4,9.0): p=A(g*2.45,y,3.4); b.tubo([p,A(g*2.35,y,7.3)],.10,esc,n=7,kind='madeira')
    T=[[A(x,y,7.35+1.0*(1-(x/2.9)**2)-.28*math.sin((y-3.6)/6.2*math.pi)+(-.55 if abs(x)>2.8 else 0)) for x in np.linspace(3.0,-3.0,9)] for y in np.linspace(3.6,9.8,7)]; b.loft(np.array(T),'#24505a','lona',fecha=False,gros=.09)
    for y in(3.6,9.8):
        for i in range(7): x=-2.55+i*.85; z=7.35+1.0*(1-(x/2.9)**2); b.tufo((x,y,z),(x,y+.02,z-.35),(x,y,z-.72),.30,'#3a7d80','#3fe0cb',.15,ref=(1,0,0),n=5,m=4,perfil=[1,1,.9,.5,.1],kind='tecido')
    # bússola grande no pedestal
    c=A(0,3.35,1.25); b.torno([(.62,0),(.42,.25),(.34,1.0),(.52,1.35),(.80,1.55),(.86,1.75),(.74,1.80)],c,lat,14,None,'metal'); b.torno([(.72,0),(.72,.05)],c+A(0,0,1.72),'#f1e5c6',16); [b.tufo(c+A(0,0,1.80),c+A(0,0,1.83)+d*.3,c+A(0,0,1.80)+d*.62,.13,cc,cc,.3,ref=(d[1],-d[0],0),n=4,m=4,perfil=[1,.8,.5,.2,.02],kind='liso') for d,cc in((A(0,-1,0),'#d6493c'),(A(0,1,0),'#2c5f6a'),(A(1,0,0),'#2c5f6a'),(A(-1,0,0),'#2c5f6a'))]; b.anel(c+A(0,0,1.95),.80,.06,lat,16,5,None,'metal'); b.cristal(c+A(0,0,1.8),(0,0,1),.42,.10,vd,'Lanterns')
    b.volante((0,4.35,3.15),(0,1,.35),.72,.085,esc,6,True); b.tubo([(0,4.2,3.1),(0,3.9,2.3)],.12,esc,n=6,kind='madeira')
    # assentos, caixotes e corda
    b.caixa((0,6.2,1.85),(2.0,1.5,.5),esc,None,'madeira'); b.caixa((0,6.2,2.16),(2.1,1.55,.24),'#2f6f73',None,'tecido',ch=.4); b.caixa((0,7.0,2.85),(2.1,.25,1.5),esc,None,'madeira')
    for g in(1,-1): b.caixa((g*1.7,-.6,1.72),(1.25,2.6,.34),esc,None,'madeira'); b.caixa((g*1.7,-.6,1.95),(1.3,2.6,.16),'#2f6f73',None,'tecido',ch=.4)
    c=A(0,-7.3,1.25); b.caixa(c+A(0,0,.7),(2.3,1.6,1.4),'#6b4d58',None,'madeira'); b.caixa(c+A(0,0,1.5),(2.45,1.75,.25),esc,None,'madeira'); b.caixa(c+A(0,-.0,.95),(2.5,.22,1.35),lat,None,'metal'); b.rolo((1.2,9.9,1.25),.5,.09,3,'#8f7a5c')
    # leme e hélice com aro
    b.osso='Rudder'; b.piv['Rudder']=[0,12.4,2]; b.loft([[A(-.10,12.35+o,z),A(.10,12.35+o,z),A(.05,12.35+o+w,z),A(-.05,12.35+o+w,z)] for z,w,o in((-.7,.9,.2),(.2,1.7,.1),(1.4,1.8,.1),(2.4,1.0,.25),(3.4,.5,.5))],lat,'metal'); b.osso='Hull'
    b.anel((0,11.0,.35),1.02,.10,lat,18,6,rotm(90,0,0),'metal',esc=(1,1)); b.tubo([(0,9.2,.8),(0,11.0,.40)],.13,lat,n=6,kind='metal'); b.tubo([(0,11,1.35),(0,10.6,2.0)],.12,lat,n=6,kind='metal'); b.helice((0,11.15,.35),.92,lat,4,'metal',eixo=.5)
    b.meta=dict(Velocidade=52,Capacidade=60,W=1.6,seat=(0,6.2,2.45),pas=[(-1.75,-.6,2.25),(1.75,-.6,2.25)],stand=(0,1.6,1.25),fish=(-3.1,1.5,4),wake=(2.2,11.5),bow=-14.2,cam=(0,3,9),deck=1.25,
      col=[((0,0,.65),(5.4,21,1.2)),((-3.0,1.2,2.3),(.5,17,2.6)),((3.0,1.2,2.3),(.5,17,2.6)),((0,11.2,2.8),(3.2,.6,3.4)),((0,-10.6,3.0),(2.6,3.4,4)),((0,-3.4,6),(.5,.5,10)),((0,-7.3,2),(2.3,1.6,1.7)),((0,3.35,2.1),(1.4,1.2,1.8)),((0,6.7,7.75),(5.6,6,.4))])
    return b
