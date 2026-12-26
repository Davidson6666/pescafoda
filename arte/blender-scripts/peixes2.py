from peixes1 import *
from sk import _h
def baiacu():
    s=Sk('Baiacu_lua',3.2); s.osso('Fish_Root',(0,.42,0),(0,.37,0)); s.sp=s.cadeia([(0,y,0) for y in(.42,.16,-.05,-.2,-.28,-.36,-.58)],['Spine_01','Spine_02','Spine_03','Spine_04','Tail_Base','Tail_Tip'],'Fish_Root')
    # ossos de inflar: empurram a pele para fora
    I={'Puff_Up':(0,0,1),'Puff_Down':(0,0,-1),'Puff_Right':(1,0,0),'Puff_Left':(-1,0,0)}
    for n,d in I.items(): d=np.array(d,float); s.osso(n,d*.12+np.array((0,.04,-.01)),d*.24+np.array((0,.04,-.01)),'Spine_02')
    def w(p):
        p=np.array(p); b=s.sp(p); g=float(np.exp(-((p[1]-.03)/.17)**2)); d=np.array((p[0],0,p[2]+.01)); l=np.linalg.norm(d)+1e-6; d/=l; q=[(n,max(0,float(d@np.array(v,float)))**1.5) for n,v in I.items()]; t=sum(x for _,x in q) or 1; g*=.92*float(ss(.03,.12,l))
        b=sorted(b,key=lambda z:-z[1])[:2]; return [(n,x*(1-g)) for n,x in b]+[(n,x/t*g) for n,x in q if x>0]
    s.bone=w
    def p(c):
        S,a=c['s'],c['a']; e=.44+.035*np.sin(S*13)+.03*(fbm(S*9,a*5)-.5)
        r=G(a,[(0,'#3d1f8f'),(.16,'#5a35c4'),(.32,'#8a5cf0'),(.42,'#c69bff')]); b=G(a,[(.42,'#ffd9b8'),(.55,'#fff1d8'),(1,'#ffffff')]); r=r+(b-r)*ss(e-.02,e+.05,a)[...,None]
        d=dots(S*11,a*8,.36,.25,3); m=(1-ss(.35,.42,a)); r=r+(H('#d8b8ff')-r)*((1-ss(.75,1,d))*m*.75*ss(.12,.2,S))[...,None]
        # lua crescente com crateras
        x,y=(S-.50)*2.3,(a-.235)*1.25; q=np.hypot(x,y); q2=np.hypot(x-.072,y+.030); lu=(1-ss(.140,.150,q))*ss(.108,.118,q2); r=r+(H('#fff2a6')-r)*lu[...,None]; r=r+(H('#ffe27a')-r)*((1-ss(.125,.26,q))*.28*(1-lu)*m)[...,None]
        ch=np.hypot((S-.20)*1.7,(a-.56)*1.2)/.10; r=r+(H('#ff8fa8')-r)*((1-ss(.3,1,ch))*.6)[...,None]; return r
    s.corpo([(.399,.004,.004,.004,-.016),(.395,.040,.040,.044,-.016),(.385,.082,.076,.090,-.012),(.35,.146,.136,.158,-.006),(.28,.203,.198,.218),(.17,.240,.250,.248),(.05,.242,.262,.244),(-.08,.212,.232,.208),(-.19,.146,.155,.136),(-.28,.084,.085,.066),(-.35,.060,.060,.036)],p,nu=9,nl=9,m=22,e=.96)
    # labios e dentinhos
    L=flat('#ffc79a','#e88f7a'); 
    def lab(sg): s.tubo([(-.040,.376,-.016),(-.027,.402,-.016+sg*.014),(0,.411,-.016+sg*.019),(.027,.402,-.016+sg*.014),(.040,.376,-.016)],[.009,.014,.016,.014,.009],L,7,9,'Spine_01' if sg>0 else 'Jaw')
    s.osso('Jaw',(0,.36,-.03),(0,.44,-.045),'Spine_01'); lab(1); lab(-1)
    s.bola((0,.390,-.016),(.020,.014,.009),flat('#4a1026','#7a2040'),8,5,'Spine_01'); s.tubo([(-.014,.403,-.004),(.014,.403,-.004)],[.008,.008],flat('#ffffff'),5,2,'Spine_01',suave=False)
    # espinhos curtos e arredondados
    es=lambda c: G(c['s'],[(0,'#ffb52e'),(.55,'#ffe27a'),(1,'#fffbe0')]); N=60
    for i in range(N):
        y=.27-.46*(i+.5)/N; a=(i*2.399963+.35)%(2*pi); a0=abs((a+pi)%(2*pi)-pi)/pi
        if y>.17 and .18<a0<.74: continue
        if y>-.04 and .40<a0<.62: continue
        P0=s.P(y,a); P1=s.P(y+.01,a);P2=s.P(y,a+.05); n=np.cross(P2-P0,P1-P0); n/=np.linalg.norm(n); n*=1 if n@np.array((P0[0],0,P0[2]))>0 else -1; h=.040+.014*_h(i,2); d=n+np.array((0,-.35,0)); d/=np.linalg.norm(d); ww=w(P0)
        s.tubo([P0-n*.012,P0+d*h*.6,P0+d*h],[.020,.013,.0045],es,6,3,(lambda ww:lambda q:ww)(ww),suave=False,k=.6)
    f=finp('#ff9a1f','#ffe066','#fff6c8',7,.12); cauda(s,-.33,.055,[(-.46,.155),(-.555,.13),(-.585,0),(-.555,-.13),(-.46,-.155)],finp('#ffa62e','#ffdf66','#7b4be0',9,.12,bands=[(.55,.05,'#ff8a1f')]),nr=8,sc=.06)
    s.osso('DorsalFin',(0,-.17,.13),(0,-.2,.22),'Spine_04'); s.fin(topo(s,[-.15,-.25]),[(0,-.20,.27),(0,-.29,.265),(0,-.335,.15)],f,5,osso='DorsalFin',sc=.05); s.fin(topo(s,[-.15,-.25],a=pi),[(0,-.20,-.27),(0,-.29,-.255),(0,-.325,-.145)],f,5,sc=.05)
    c=np.array((.205,.06,-.01)); s.osso('Fin_Right',c,c+np.array((.08,-.06,0)),'Spine_02'); s.osso('Fin_Left',c*(-1,1,1),c*(-1,1,1)+np.array((-.08,-.06,0)),'Spine_02')
    s.both(lambda: s.fin([c+(0,.01,.035),c+(0,-.01,-.035)],[c+(.13,.03,.10),c+(.18,-.07,.075),c+(.185,-.10,-.02),c+(.12,-.06,-.085)],f,6,osso='Fin_Right',base='Puff_Right',sc=.06,bulge=(0,.03,0)))
    c2=np.array(s.P(.262,.34*pi)); s.both(lambda: s.olho(c2-np.array((.030,.012,.012)),(1,.62,.42),.082,eyep(('#15508f','#6fe0ff'),'round',.50,.80,scl='#fffbe8'),bojo=.72,palp=(.20,6,flat('#5a35c4','#8a5cf0'))))
    return s

def caranguejo():
    s=Sk('Caranguejo_azul',1.0); s.osso('Fish_Root',(0,0,.7),(0,.2,.7)); s.osso('Spine_01',(0,0,.7),(0,.6,.7),'Fish_Root'); s.bone='Spine_01'
    LX,LY=1.55,1.02
    # casco: contorno largo com pontas laterais e dentes na borda
    def bor(th): # raio em funcao do angulo (0 = frente)
        x=math.sin(th); y=math.cos(th); r=1; ri=LX*abs(x)**.92*np.sign(x),LY*(y if y>0 else y*.86); k=1
        d=abs(abs(th)-1.62); k+=.20*max(0,1-d/.16)
        if .35<abs(th)<1.45: k+=.055*(abs(math.sin((abs(th)-.35)*14)))
        return ri[0]*k,ri[1]*(1+.35*(k-1))
    n=44; T_=[-pi+2*pi*j/n for j in range(n+1)]; m=7; P=[]
    for i in range(m+1):
        q=i/m; row=[]
        for t in T_: x,y=bor(t); hz=.52*(1-q**2.3)**.8; hz+=.045*math.exp(-((q-.55)/.16)**2)*abs(math.sin(t*2.5)); row.append((x*q,y*q,.78+hz))
        P.append(row)
    def cas(c):
        a=(c['t']*2-1)*pi; q=c['s']; x=np.sin(a)*q; y=np.cos(a)*q; r=G(y*.5+.5,[(0,'#12307a'),(.45,'#1f63d0'),(.8,'#3f9cf5'),(1,'#7fd4ff')]); r=r*(.86+.22*(1-q))[...,None]
        for cx,cy,rr in((0,.18,.34),(.46,.10,.25),(-.46,.10,.25),(0,-.42,.27),(.40,-.42,.20),(-.40,-.42,.20)):
            d=np.hypot((x-cx),(y-cy)*1.05)/rr; r=r+(H('#0f2a6b')-r)*(band(d,1.0,.055,.05)*.75)[...,None]; r=r+(.13*(1-ss(.2,.95,np.hypot(x-cx+.05,y-cy-.08)/rr)))[...,None]
        d=dots(x*5.5+9,y*5.5+9,.26,.3,4); r=r+(H('#bfeeff')-r)*((1-ss(.8,1.1,d))*.55*ss(.2,.6,q))[...,None]; r=r+(H('#ffb27a')-r)*(ss(.90,.965,q)*.9)[...,None]
        return evolui_c(r,x,y) if EVO[0] else r
    def evolui_c(r,x,y):
        for k in range(3): d,t=seg(x,y,(.15+k*.12,.45),(.30+k*.12,-.15)); r=r+(H('#ffe9e2')-r)*(1-ss(.012,.022,d))[...,None]
        return r*(1-.14*(np.hypot(x,y)<.6))[...,None]+0
    u=np.abs(np.array(T_))/pi; S=np.linspace(0,1,m+1); s.grid(P,S,(np.array(T_)/pi+1)/2,cas,wh=(1.6,5.4),out=(0,0,1),k=1)
    B=[[(np.array(P[m][j])*np.array((1-.18*i,1-.18*i,1))+np.array((0,0,-.16*i-.03*i*i))) for j in range(n+1)] for i in range(4)]; s.grid(B,np.linspace(0,1,4),u,lambda c:G(c['s'],[(0,'#ffb27a'),(.2,'#ffe2c4'),(1,'#fff4e2')]),out='vol'); 
    fu=B[-1]; s.patch(np.vstack([np.array(fu)[:-1],[(0,0,.2)]]),[(j,(j+1)%n,n) for j in range(n)],[(.5+.5*math.sin(t),.5+.5*math.cos(t)) for t in T_[:-1]]+[(.5,.5)],(.8,.8),lambda c:(lambda r:r*(1-.22*band((c['t']*6)%1,.5,.06,.06))[...,None])(G(c['t'],[(0,'#fff4e2'),(1,'#ffd9b0')])),out=(0,0,-1))
    s.osso('Jaw',(0,.85,.7),(0,1.0,.55),'Spine_01')
    s.both(lambda:(s.tubo([(.17,.80,.80),(.15,.98,.70),(.05,.99,.52)],[.10,.11,.05],flat('#5fb8ff','#dff4ff'),7,5,'Jaw')))
    jun=lambda c:(lambda r:r+(H('#ff8f4a')-r)*(np.maximum(1-ss(.0,.10,c['s']),ss(.90,1,c['s']))*.85)[...,None])(G(c['t'],[(0,'#3f9cf5'),(.5,'#2470dc'),(1,'#bfe6ff')]))
    # pedunculos e olhos
    s.osso('Eye_Right',(.40,.80,1.12),(.42,.92,1.5),'Spine_01'); s.osso('Eye_Left',(-.40,.80,1.12),(-.42,.92,1.5),'Spine_01')
    def olhos():
        s.tubo([(.38,.74,1.05),(.42,.84,1.36)],[.10,.085],flat('#2470dc','#7fd4ff'),8,3,'Eye_Right',suave=False); s.bola((.44,.87,1.50),.20,flat('#1f63d0','#7fd4ff'),12,8,'Eye_Right',k=.6); s.olho((.475,.985,1.52),(.26,1,.16),.185,eyep(('#ff7a1a','#ffe27a'),'bar',.36,.80,scl='#ffffff'),bojo=.72,bone='Eye_Right',fr=(1,0,0),k=1.6,palp=(.20,-12,flat('#1f63d0','#5fb0f8')))
    s.both(olhos)
    # pincas grandes: ombro, braco, palma, dedo movel
    s_=lambda n,a,b,p:(s.osso(n+'_Right',a,b,p and (p+'_Right' if p!='Spine_01' else p)),s.osso(n+'_Left',np.array(a)*(-1,1,1),np.array(b)*(-1,1,1),p and (p+'_Left' if p!='Spine_01' else p)))
    A0,A1,A2=(1.05,.62,.78),(1.95,.85,.95),(2.05,1.55,1.02); s_('Arm',A0,A1,'Spine_01'); s_('Claw',A1,A2,'Arm'); s_('Pincer',(2.12,1.95,1.10),(1.85,2.9,1.2),'Claw')
    pal=lambda c:(lambda r:r+(H('#ffe9d0')-r)*((1-ss(.7,1.05,dots(c['s']*7,c['t']*6,.27,.3)))*.6)[...,None])(G(c['s']*.75+c['t']*.25,[(0,'#2470dc'),(.25,'#5fa0ea'),(.42,'#ff8a5a'),(.8,'#ff5a3a'),(1,'#d8341f')])); ded=lambda c:G(c['s'],[(0,'#ff6a45'),(.55,'#e8432a'),(.8,'#8f1d1a'),(1,'#3a0f18')])
    def pin():
        s.tubo([A0,(1.55,.60,.92),A1],[.20,.25,.20],jun,9,5,'Arm_Right'); s.bola(A1,.235,flat('#ff8f4a','#ffc48a'),9,6,'Claw_Right',k=.5); s.tubo([A1,(2.08,1.18,1.0)],[.19,.20],jun,9,3,'Claw_Right')
        s.bola((2.12,1.72,1.06),tuple(x*(1+.16*EVO[0]) for x in(.46,.66,.37)),pal,14,9,'Claw_Right',R=M.Rotation(math.radians(8),3,'Z'))
        s.tubo([(2.36,2.02,1.02),(2.48,2.50,1.06),(2.28,2.98,1.10),(2.02,3.16,1.12)],[.28,.235,.14,.02],ded,9,8,'Claw_Right'); s.tubo([(1.86,2.06,1.08),(1.60,2.46,1.15),(1.66,2.90,1.16),(1.90,3.12,1.14)],[.225,.19,.115,.015],ded,9,8,'Pincer_Right')
        for k in range(3): s.bola((2.30-.02*k,2.40+.2*k,1.07),.065-.012*k,flat('#fff4e2'),6,4,'Claw_Right',k=.4)
        for k in range(3): s.bola((1.74+.02*k,2.38+.2*k,1.13),.055-.010*k,flat('#fff4e2'),6,4,'Pincer_Right',k=.4)
        for k in range(4): s.tubo([(2.50-.05*k,1.45+.24*k,1.22),(2.62-.05*k,1.45+.24*k,1.36)],[.07,.01],flat('#ff8f4a','#fff0d8'),5,2,'Claw_Right',suave=False,k=.5)
    s.both(pin)
    # pernas com 3 articulacoes
    G_=[((1.18,.18,.70),(1.95,.42,1.18),(2.62,.62,.62),(2.95,.74,0)),((1.20,-.14,.70),(2.05,-.18,1.22),(2.78,-.28,.62),(3.10,-.36,0)),((1.10,-.42,.70),(1.88,-.78,1.16),(2.48,-1.12,.58),(2.72,-1.32,0))]
    for k,(a,b,c_,d) in enumerate(G_): n='Leg%d'%(k+1); s_(n+'A',a,b,'Spine_01'); s_(n+'B',b,c_,n+'A'); s_(n+'C',c_,d,n+'B')
    s_('Paddle',(.85,-.72,.74),(1.35,-1.45,.98),'Spine_01')
    def per():
        for k,(a,b,c_,d) in enumerate(G_):
            n='Leg%d'%(k+1); a,b,c_,d=map(np.array,(a,b,c_,d)); s.tubo([a,(a+b)/2+(0,0,.04),b],[.13,.165,.115],jun,7,4,n+'A_Right',flat_=.8); s.tubo([b,(b+c_)/2+(.03,0,.05),c_],[.115,.135,.085],jun,7,4,n+'B_Right',flat_=.8); s.tubo([c_,(c_+d)/2+(.06,0,.04),d],[.085,.075,.008],lambda c:G(c['s'],[(0,'#ff8f4a'),(.12,'#2f7fe6'),(.55,'#ff9a5a'),(1,'#c23a20')]),7,5,n+'C_Right',flat_=.8)
        s.tubo([(.85,-.70,.72),(1.12,-1.02,.98),(1.30,-1.30,1.0)],[.13,.13,.09],jun,7,4,'Paddle_Right'); s.bola((1.50,-1.62,.98),(.24,.42,.055),lambda c:G(c['t'],[(0,'#7fd4ff'),(1,'#2f7fe6')]),10,6,'Paddle_Right',R=M.Rotation(math.radians(30),3,'Z'))
    s.both(per); return s

def cavalo():
    s=Sk('Cavalo_marinho_luminoso',1.0)
    P=[(0,.10,1.86),(0,-.14,1.52),(0,-.13,1.10),(0,.10,.62),(0,.20,.12),(0,.06,-.38),(0,-.20,-.80),(0,-.34,-1.24),(0,-.22,-1.66),(0,.10,-1.86),(0,.42,-1.76),(0,.56,-1.48),(0,.42,-1.24),(0,.20,-1.24),(0,.12,-1.42),(0,.24,-1.54)]
    R=[.20,.235,.30,.385,.375,.285,.215,.170,.140,.118,.100,.085,.070,.056,.044,.030]
    nm=['Spine_01','Spine_02','Spine_03','Spine_04','Tail_Base','Tail_Mid','Tail_Tip']; ix=[0,2,3,4,5,7,9,13]; C=sm(P,91); s.osso('Fish_Root',P[0],np.array(P[0])+(0,.1,0)); pr='Fish_Root'
    for i,n in enumerate(nm): s.osso(n,P[ix[i]],P[ix[i+1]],pr); pr=n
    D=np.r_[0,np.cumsum(np.linalg.norm(np.diff(C,axis=0),axis=1))]; PD=[D[np.argmin(np.linalg.norm(C-np.array(q),axis=1))] for q in P]; md=[(PD[ix[i]]+PD[ix[i+1]])/2 for i in range(7)]
    def wd(d):
        if d<=md[0]: return [(nm[0],1)]
        for i in range(6):
            if d<=md[i+1]: k=float(ss(md[i],md[i+1],d)); return [(nm[i],1-k),(nm[i+1],k)]
        return [(nm[6],1)]
    sec=33; m=sec*2+1; Q=np.linspace(0,D[-1],m); CC=np.stack([np.interp(Q,D,C[:,k]) for k in range(3)],-1); RR=np.interp(Q,PD,R); n=12; L=[];W=[]
    for i in range(m):
        d=CC[min(i+1,m-1)]-CC[max(i-1,0)]; d/=np.linalg.norm(d); x=np.array((1.,0,0)); f=np.cross(x,d); f*=1 # f: frente/tras
        r=RR[i]*(1.085 if i%2==0 else .93); row=[]
        for a in np.linspace(-pi,pi,n+1): 
            q=1+.07*math.cos(4*a)*(1 if i%2==0 else .4); row.append(CC[i]+(x*math.sin(a)*r*.80-f*math.cos(a)*r)*q)
        L.append(row); W+=[wd(Q[i])]*(n+1)
    def p(c):
        S,a=c['s'],c['t']; z=(S*sec)%1; r=G(S,[(0,'#19c8d8'),(.3,'#22b4e6'),(.6,'#3a7cf0'),(1,'#7a4bf0')]); b=G(S,[(0,'#fff3a8'),(.5,'#ffd84a'),(1,'#ffa8e0')]); k=(1-ss(.30,.44,a+.02*np.sin(S*60))); r=r+(b-r)*k[...,None]
        o=np.minimum(z,1-z)*2; r=r*(1-.30*(1-ss(0,.34,o)))[...,None]; r=r+(.13*ss(.55,1,o))[...,None]; r=r+(H('#0d5fb8')-r)*(ss(.80,1,a)*.55)[...,None]; return r
    s.grid(L,np.linspace(0,1,m),np.abs(np.linspace(-1,1,n+1)),p,wh=(D[-1],.9),W=W)
    # placas da crista dorsal e cristas na barriga
    for i in range(3,30,2):
        j=i*2; d=CC[j+1]-CC[j-1]; d/=np.linalg.norm(d); f=np.cross((1.,0,0),d); r=RR[j]; 
        if 9<i<20: continue
        s.tubo([CC[j]+f*r*.95,CC[j]+f*(r*1.25+.04)-np.array((0,0,.0))],[r*.24,.006],flat('#1f8fe0','#c8a8ff'),5,2,(lambda w:lambda q:w)(wd(Q[j])),suave=False,k=.5)
    s.bone='Spine_01'; hd=lambda c:(lambda r:r+(H('#ffd84a')-r)*(1-ss(.18,.34,c['s']))[...,None])(G(c['s'],[(0,'#1fb8d8'),(.6,'#22c8e0'),(1,'#1f7fe0')])*(1-.10*ss(.7,1,np.sin(c['t']*40)*.5+.5))[...,None])
    s.bola((0,.24,2.02),(.255,.34,.295),hd,12,9); s.tubo([(0,.44,1.98),(0,.74,1.88),(0,1.02,1.80),(0,1.13,1.775)],[.165,.098,.092,.128],lambda c:(lambda r:r*(1-.22*band((c['s']*6)%1,.5,.09,.08))[...,None])(G(c['s'],[(0,'#22c8e0'),(.35,'#ffe066'),(1,'#ffb52e')])),10,9)
    s.osso('Jaw',(0,.9,1.8),(0,1.12,1.74),'Spine_01'); s.tubo([(0,.92,1.735),(0,1.12,1.70)],[.03,.045],flat('#ffb52e','#ff8a3a'),6,3,'Jaw')
    for k,(y,h) in enumerate(((.40,.26),(.27,.40),(.12,.46),(-.03,.38),(-.15,.25))): s.tubo([(0,y,2.22-.02*abs(k-1.5)),(0,y-.03-.05*k,2.24+h*.55),(0,y-.02-.11*k,2.26+h)],[.07,.05,.012],flat('#7a4bf0','#ffb8f0'),6,4)
    s.both(lambda:(s.tubo([(.10,.34,2.24),(.20,.36,2.42)],[.05,.01],flat('#7a4bf0','#ffb8f0'),5,2,suave=False),s.tubo([(.20,.05,1.92),(.33,-.08,1.96)],[.06,.01],flat('#1f8fe0','#c8a8ff'),5,2,suave=False)))
    s.both(lambda: s.olho((.205,.37,2.07),(1,.35,.1),.125,eyep(('#0a4fa0','#7ff6ff'),'round',.40,.78,scl='#fff6cf',rays=11),bojo=.7,palp=(.17,8,flat('#1f8fe0','#22c8e0'))))
    fp=finp('#4a6cf0','#9af8ff','#ffffff',11,.10); s.osso('DorsalFin',(0,-.26,.62),(0,-.55,.60),'Spine_03'); s.fin([(0,-.20,.98),(0,-.27,.60),(0,-.17,.22)],[(0,-.56,1.20),(0,-.82,.92),(0,-.88,.55),(0,-.70,.22),(0,-.48,.06)],fp,10,3,.02,osso='DorsalFin',sc=.07,base='Spine_03')
    s.osso('Fin_Right',(.20,.0,1.74),(.34,-.16,1.76),'Spine_01'); s.osso('Fin_Left',(-.20,.0,1.74),(-.34,-.16,1.76),'Spine_01'); s.both(lambda:s.fin([(.19,.0,1.84),(.20,-.03,1.64)],[(.36,-.06,2.02),(.45,-.24,1.88),(.42,-.26,1.66),(.30,-.16,1.50)],fp,6,2,.015,osso='Fin_Right',sc=.08))
    # pontos bioluminescentes
    gl=flat('#2fe6ff','#9ffbff')
    def lu():
        for i in range(4,60,3):
            d=CC[i+1]-CC[i-1]; d/=np.linalg.norm(d); f=np.cross((1.,0,0),d); r=RR[i]; s.bola(CC[i]+f*r*.22+np.array((r*.80,0,0)),(.030,.052*r/.3+.012,.052*r/.3+.012),gl,6,4,(lambda w:lambda q:w)(wd(Q[i])),glow=1,k=.3)
    s.both(lu); return s

def enguia():
    s=Sk('Enguia_neon',9.4); N=14; ys=[.5,.425]+[.425-.925*k/(N-1) for k in range(1,N)]; nm=['Spine_%02d'%(i+1) for i in range(N-2)]+['Tail_Base','Tail_Tip']; s.osso('Fish_Root',(0,.5,0),(0,.495,0)); s.sp=s.cadeia([(0,y,0) for y in ys],nm,'Fish_Root'); s.bone=s.sp
    def p(c):
        S,a=c['s'],c['a']; r=G(a,[(0,'#0c1238'),(.3,'#141d5c'),(.5,'#23308c'),(.72,'#4a3fb0'),(1,'#8f7ae0')]); f=fbm(S*60,a*6); r=r*(.86+.3*f)[...,None]
        z=S*30; q=(z+.35*np.abs(a-.40)*6)%1; m=band(q,.5,.17,.05)*band(a,.40,.085,.03)*ss(.10,.13,S)*(1-ss(.94,.98,S)); r=r+(H('#1ff0ff')-r)*m[...,None]
        d=np.hypot((z%1-.5)*1.0,(a-.62)*9)/.16; r=r+(H('#c46bff')-r)*((1-ss(.8,1.2,d))*ss(.12,.15,S))[...,None]; r=r+(H('#7a6cf0')-r)*(np.exp(-((a-.40)/.13)**2)*.35)[...,None]
        return linha_boca(r,c,.066,.50,'#05060f')
    s.corpo([(.502,.004,.004,.005,.002),(.499,.010,.009,.010,.002),(.488,.017,.013,.015,.001),(.465,.025,.019,.019),(.44,.029,.023,.021),(.40,.027,.026,.0205),(.30,.028,.029,.021),(.10,.0265,.028,.0205),(-.15,.022,.023,.017),(-.35,.015,.015,.0115),(-.47,.007,.007,.0055),(-.5,.002,.002,.002)],p,nu=7,nl=7,m=44,k=1.2,dens=lambda q:.75*q+.25*q**2,boca=dict(y=.442,a=.50,abre=15,ju=1.05,m=8,dentro=flat('#1a0a40','#7a2fc0')))
    s.dentes(7,.0115,flat('#eaffff','#9ff6ff'),.0017,.25,.98)
    fp=finp('#2a2f9a','#19d8f0','#c8ffff',34,.12); r=topo(s,np.linspace(.385,-.485,7),.004); s.osso('DorsalFin',(0,.33,.028),(0,.32,.05),'Spine_03')
    s.fin(r,[(0,.355,.052),(0,.25,.076),(0,.05,.074),(0,-.18,.062),(0,-.36,.047),(0,-.48,.030),(0,-.535,.004)],fp,34,2,.004,sc=.13,k=1.4); r=topo(s,np.linspace(.12,-.485,6),.004,pi); s.fin(r,[(0,.08,-.046),(0,-.05,-.058),(0,-.2,-.052),(0,-.36,-.040),(0,-.48,-.025),(0,-.535,-.004)],fp,24,2,.004,sc=.13,k=1.4)
    peit(s,.395,.58,.004,[(-.005,.030),(-.045,.028),(-.062,-.004),(-.035,-.026)],finp('#2a2f9a','#19d8f0','#c8ffff',6),abre=.8,alt=.022,nr=5,nv=2,th=.004)
    c=np.array(s.P(.468,.30*pi)); s.both(lambda: s.olho(c-np.array((.002,0,.001)),(1,.35,.45),.0098,eyep(('#ffd21f','#fffbc0'),'slit',.55,.90,scl='#ffe98a',rim='#05060f'),bojo=.6,palp=(.22,14,flat('#0c1238','#23308c'))))
    # barbilhoes e lanternas
    gl=flat('#2fe6ff','#9ffbff'); s.both(lambda:(s.tubo([(.011,.494,.008),(.022,.512,.020),(.028,.520,.006),(.030,.512,-.012)],[.0028,.0022,.0016,.0012],flat('#4a3fb0','#19d8f0'),5,7,'Spine_01'),s.bola((.030,.511,-.014),(.0036,.0036,.0046),gl,7,5,'Spine_01',glow=1,k=.6)))
    def lu():
        for k in range(23):
            y=.375-k*.037; q=np.array(s.P(y,.40*pi)); s.bola(q-np.array((.0016,0,0)),(.0030,.0098*(1-k*.022),.0046*(1-k*.02)),gl,5,4,glow=1,k=.5)
    s.both(lu)
    for k in range(20): y=.35-k*.042; q=np.array(s.P(y,0)); s.bola(q+np.array((0,0,.0)),(.0045*(1-k*.02),.0085*(1-k*.02),.0030),gl,5,4,glow=1,k=.5)
    return s

def barracuda():
    s=Sk('Barracuda_Coral',7.0); s.peixe(Y0)
    def p(c):
        S,a=c['s'],c['a']; r=G(a,[(0,'#7a1f3a'),(.18,'#b8344a'),(.34,'#e85a5a'),(.46,'#ffb09a'),(.60,'#ffe6da'),(1,'#ffffff')]); r=r*(1-(.12*ss(.7,1,scal(S*52,a*12)[0])*ss(.27,.3,S))[...,None])
        q=(S*15+a*1.6)%1; r=r+(H('#4f1230')-r)*(band(q,.5,.15,.05)*(1-ss(.27,.36,a))*ss(.28,.32,S)*.85)[...,None]
        r=r+(H('#ff2f3f')-r)*(band(a+.012*np.sin(S*50),.405,.036,.012)*ss(.17,.24,S)*(1-ss(.95,1,S)))[...,None]; r=r+(H('#ffd9a0')-r)*(band(a+.012*np.sin(S*50),.455,.012,.008)*ss(.17,.24,S)*.8)[...,None]
        x=S-.145-.10*np.abs(a-.36); r=r+(H('#4f1230')-r)*(band(a+S*.35,.365,.030,.015)*(1-ss(.20,.25,S))*ss(.0,.03,S)*.75)[...,None]; r=bark(r,c,(.115,.29),.3)
        return linha_boca(r,c,.155,.54,'#3a0c1e',.012)
    s.corpo([(.512,.003,.003,.004,-.004),(.505,.009,.008,.010,-.004),(.47,.018,.017,.0165,-.003),(.42,.029,.028,.022,-.001),(.35,.041,.040,.030),(.24,.050,.053,.037),(.08,.054,.058,.040),(-.08,.052,.055,.037),(-.22,.040,.042,.027),(-.32,.026,.027,.015),(-.385,.021,.021,.009)],p,nu=8,nl=7,m=26,k=1.15,e=.9,boca=dict(y=.385,a=.54,abre=9,ju=1.10,m=8,dentro=flat('#3a0c1e','#b8344a')))
    s.dentes(8,.0165,flat('#fff4dc','#ffffff'),.0034,.22,.98)
    f=finp('#a82a40','#ff7a5a','#4f1230',8,.12); cauda(s,-.365,.020,[(-.585,.155),(-.515,.075),(-.455,.010),(-.455,-.010),(-.515,-.075),(-.585,-.155)],finp('#b8344a','#ff6a50','#4f1230',12,.12),nr=12,nv=3)
    dors(s,[.10,.015],[(.055,.125),(.0,.115),(-.035,.070)],f,nr=5,sc=.10,th=.008); r=topo(s,[-.13,-.215],.006); s.fin(r,[(0,-.195,.120),(0,-.235,.075),(0,-.275,.042)],f,5,th=.008); r=topo(s,[-.13,-.215],.006,pi); s.fin(r,[(0,-.195,-.122),(0,-.235,-.078),(0,-.275,-.044)],f,5,th=.008)
    peit(s,.225,.60,.008,[(-.075,.012),(-.10,-.02),(-.055,-.045)],finp('#ff9a7a','#ffd0b8','#e85a5a',6),nr=5,nv=2,th=.006,alt=.03); s.both(lambda: s.fin([(.012,.06,-.052),(.012,.03,-.055)],[(.030,.0,-.105),(.034,-.03,-.085),(.02,-.03,-.065)],f,4,2,th=.006))
    c=np.array(s.P(.352,.34*pi)); s.both(lambda: s.olho(c-np.array((.0045,0,.002)),(1,.20,.25),.0205,eyep(('#c8541a','#ffe45a'),'drop',.40,.86,scl='#fff0b0',rim='#3a0c1e'),bojo=.6,palp=(.27,-17,flat('#6a1a34','#b8344a'))))
    return s
