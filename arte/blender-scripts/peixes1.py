from sk import *
from sk import _h
Y0=[.5,.24,.08,-.08,-.24,-.38,-.6]
def topo(s,ys,af=.014,a=0): return [tuple(np.array(s.P(y,a))-np.array((0,0,af if a==0 else -af))) for y in ys]
def peit(s,y,a,raio,dirs,paint,abre=.55,af=.01,alt=.05,**k):
    """nadadeira peitoral: raiz curta no flanco, pontas dirs=[(dy,dz,...)] abertas para fora"""
    c=np.array(s.P(y,a*pi)); c[0]-=af; ro=[c+np.array((0,alt*.25,alt*.5)),c+np.array((0,0,-alt*.5))]
    s.osso('Fin_Right',c,c+np.array((abre*.12,-.1,-.05)),'Spine_01' if y>.15 else 'Spine_02'); s.osso('Fin_Left',c*np.array((-1,1,1)),(c+np.array((abre*.12,-.1,-.05)))*np.array((-1,1,1)),'Spine_01' if y>.15 else 'Spine_02')
    ti=[c+np.array((math.hypot(dy,dz)*abre,dy,dz)) for dy,dz in dirs]
    s.both(lambda: s.fin(ro,ti,paint,osso='Fin_Right',bulge=(raio,0,0),**k))
def cauda(s,y,h,pts,paint,**k):
    k.setdefault('nr',8); return s.fin([(0,y,h),(0,y,-h)],[(0,a,b) for a,b in pts],paint,**k)
def dors(s,ya,tips,paint,a=0,osso='DorsalFin',**k):
    r=topo(s,ya,k.pop('af',.014),a); 
    if osso and a==0 and osso not in s.bn: s.osso(osso,r[len(r)//2],np.array(r[len(r)//2])+np.array((0,-.02,.1)),'Spine_02')
    return s.fin(r,[(0,y,z) for y,z in tips],paint,a and None or None if 0 else k.pop('nr',7),osso=osso if a==0 else None,**k)
def bark(r,c,y,k=.22): # sombra de guelra em arco
    d=np.hypot((c['s']-y[0])*2.4,(c['a']-.52)*1.15); m=band(d,y[1],.018,.02)*ss(y[0]-.02,y[0]+.05,c['s']); return r*(1-k*2*m)[...,None]
def linha_boca(r,c,s0,am,cor='#0d1a2a',w=.012): m=(1-ss(w*.4,w,np.abs(c['a']-am)))*(1-ss(s0,s0+.015,c['s'])); return r+(H(cor)-r)*(m*.85)[...,None]

def sardinha():
    s=Sk('Sardinha_prateada',3.6); s.peixe(Y0)
    def p(c):
        S,a=c['s'],c['a']; w=.012*np.sin(S*34)+.02*(fbm(S*30,a*8)-.5)
        r=G(a+w,[(0,'#12324f'),(.20,'#1c5f8c'),(.31,'#2fa3b8'),(.355,'#7fe0d8'),(.385,'#f4ffff'),(.47,'#cfdfec'),(.60,'#a9bfd4'),(.74,'#e7f0f6'),(1,'#ffffff')])
        d,i,l=scal(S*29,a*13); m=ss(.20,.24,S)*(1-ss(.92,.97,S)); r=r*(1-(.24*ss(.72,1,d)*m*(.35+.65*ss(.2,.4,a)))[...,None]); r=r+(.16*(i>.72)*m*(1-ss(.5,.9,d))*ss(.36,.42,a)*(1-ss(.62,.8,a)))[...,None]
        q=np.hypot((S*11.2)%1-.5,(a-.405)*8)/.23; r=r+(H('#173a58')-r)*((1-ss(.8,1.15,q))*ss(.24,.27,S)*(1-ss(.72,.76,S))*.85)[...,None]
        k=1-ss(.17,.205,S+.10*(a-.5)**2); g=G(a,[(0,'#173f63'),(.3,'#3e88a8'),(.42,'#f2fbff'),(.7,'#c4d6e6'),(1,'#fafdff')]); r=r+(g-r)*k[...,None]
        r=bark(r,c,(.075,.27)); return linha_boca(r,c,.052,.57)
    s.corpo([(.5,.006,.006,.006,.012),(.49,.022,.024,.017,.012),(.46,.040,.048,.030,.008),(.40,.062,.072,.044,.002),(.28,.082,.098,.056),(.12,.088,.110,.060),(-.04,.078,.098,.052),(-.2,.055,.066,.036),(-.32,.032,.036,.020),(-.385,.024,.026,.011)],p,nu=8,nl=6,m=22,boca=dict(y=.447,a=.57,abre=7,ju=1.08))
    f=finp('#2a7698','#9fd9e6','#174c70',9)
    cauda(s,-.365,.024,[(-.60,.215),(-.52,.10),(-.445,.012),(-.445,-.012),(-.52,-.10),(-.60,-.225)],finp('#2c6f92','#bfe6ee','#12405f',12),nr=12)
    dors(s,[.07,-.07],[(.015,.19),(-.055,.15),(-.115,.105)],f,nr=6); dors(s,[-.17,-.30],[(-.215,-.115),(-.27,-.09),(-.33,-.06)],finp('#dfeaf2','#f7fcff','#9fb9cc',6),a=pi,nr=5)
    peit(s,.25,.72,.012,[(-.135,.0),(-.15,-.045),(-.09,-.075)],finp('#d5e4ee','#ffffff','#8fb0c8',6),nr=5,nv=2)
    c=np.array(s.P(.405,.40*pi)); s.both(lambda: s.olho(c-np.array((.007,0,0)),(1,.12,.12),.031,eyep(('#a8842c','#ffe9a0'),'round',.46,.80,cx=.04),bojo=.5))
    return s

def palhaco():
    s=Sk('Peixe_palhaco',3.0); s.peixe(Y0)
    def p(c):
        S,a=c['s'],c['a']; r=G(a,[(0,'#d8480f'),(.25,'#f56a14'),(.55,'#ff8c22'),(.8,'#ffae45'),(1,'#ffc76a')]); r=r+(H('#ff5a30')-r)*(.35*ss(.6,1,S))[...,None]
        d,i,l=scal(S*24,a*10); r=r*(1-(.10*ss(.75,1,d)*ss(.3,.35,S))[...,None])
        for ce,w,bo in((.285,.048,.018),(.575,.060,-.075),(.875,.032,.02)):
            x=S-ce-bo*np.cos((a-.46)*pi*1.25)*(1 if ce!=.565 else np.exp(-((a-.45)/.2)**2)/1)+.010*np.sin(a*15+ce*30); W=w*(1+.22*np.cos((a-.4)*5))
            o=band(x,0,W+.018,.006); r=r+(H('#1b1420')-r)*o[...,None]; b=band(x,0,W,.006); r=r+(G(a,[(0,'#dfeaf5'),(.4,'#ffffff'),(1,'#fff6ea')])-r)*b[...,None]
        ch=np.hypot((S-.155)*2.0,(a-.62)*1.3)/.12; r=r+(H('#ff7c6a')-r)*((1-ss(.3,1,ch))*.55)[...,None]
        return linha_boca(r,c,.066,.60,'#5a1a10')
    s.corpo([(.47,.01,.012,.012),(.46,.05,.05,.040),(.425,.088,.085,.066),(.35,.135,.125,.090),(.24,.182,.165,.108),(.10,.205,.190,.112),(-.04,.195,.185,.098),(-.17,.150,.145,.070),(-.28,.095,.095,.040),(-.36,.074,.074,.022)],p,nu=9,nl=7,m=22,e=.94,boca=dict(y=.405,a=.60,abre=9,ju=1.0,m=6))
    f=lambda n: finp('#ff7a18','#ffa63a','#ff5b52',n,.20); 
    def fb(n):
        q=finp('#ff7a18','#ffb04a','#1b1420',n,.10)
        def g(c): r=q(c); return r+(H('#ff6f5e')-r)*(band(c['s'],.80,.055,.02))[...,None]
        return g
    cauda(s,-.34,.068,[(-.49,.165),(-.575,.13),(-.615,0),(-.575,-.13),(-.49,-.165)],fb(9),nr=8,sc=.05)
    dors(s,[.22,.02],[(.17,.285),(.08,.315),(-.015,.255)],fb(7),nr=6,sc=.10); dors(s,[-.01,-.26],[(-.045,.285),(-.15,.335),(-.26,.255),(-.325,.135)],fb(8),nr=7,sc=.04)
    dors(s,[-.04,-.25],[(-.085,-.27),(-.18,-.315),(-.275,-.24),(-.315,-.13)],fb(7),a=pi,nr=6,sc=.04); 
    peit(s,.13,.60,.05,[(-.03,.115),(-.14,.10),(-.195,0),(-.15,-.10),(-.045,-.12)],fb(8),abre=.75,alt=.09,nr=7,sc=.05)
    s.both(lambda: s.fin([(.03,.15,-.165),(.03,.07,-.175)],[(.075,.09,-.305),(.09,.0,-.30),(.08,-.045,-.23)],fb(5),nr=4,nv=2))
    c=np.array(s.P(.345,.36*pi)); s.both(lambda: s.olho(c-np.array((.018,0,.0)),(1,.42,.22),.062,eyep(('#a33a0a','#ffb52e'),'round',.52,.78),bojo=.75,palp=(.13,-8,flat('#e8590f','#ff8a2a'))))
    return s

def borboleta():
    s=Sk('Peixe_borboleta',3.2); s.peixe([.5,.24,.08,-.08,-.2,-.32,-.5])
    def p(c):
        S,a,y,z=c['s'],c['a'],c['y'],c['z']; r=mix('#ffffff','#fff3c4',ss(.35,.75,S)); r=r+(H('#ffc814')-r)*ss(.44,.62,S+.10*(.5-a))[...,None]; r=r+(H('#ff9d0a')-r)*(ss(.80,.95,S))[...,None]
        q=(y*9.5+np.abs(z)*8.5)%1; m=band(q,.5,.085,.05)*ss(.36,.42,S)*(1-ss(.80,.86,S)); r=r+(H('#e58a00')-r)*(m*.62)[...,None]
        r=r*(1-(.10*ss(.72,1,scal(S*30,a*16)[0])*ss(.35,.4,S))[...,None])
        x=S-(.292+.020*np.sin(a*pi*1.6)); o=band(x,0,.052,.006); r=r+(H('#ffffff')-r)*band(x,0,.072,.006)[...,None]; r=r+(H('#14131c')-r)*o[...,None]
        r=r+(H('#ffb300')-r)*((1-ss(.10,.20,S))*(1-ss(.42,.52,a))*.9)[...,None]; return linha_boca(r,c,.05,.52,'#6b4a3a')
    s.corpo([(.545,.004,.004,.004,-.012),(.538,.016,.016,.012,-.012),(.47,.025,.026,.017,-.010),(.415,.046,.044,.026,-.004),(.355,.095,.088,.041),(.27,.178,.165,.057),(.15,.248,.232,.069),(.02,.275,.262,.071),(-.10,.250,.240,.060),(-.20,.180,.172,.043),(-.275,.098,.095,.027),(-.33,.062,.062,.015)],p,nu=9,nl=9,m=26,e=.95,boca=dict(y=.505,a=.52,abre=6,m=5))
    def fp(n,olho=False):
        q=finp('#ffc21a','#ffd84a','#14131c',n,.085)
        def g(c):
            r=q(c); r=r+(H('#ffffff')-r)*band(c['s'],.855,.022,.012)[...,None]; r=r+(H('#ff8f0a')-r)*(band(c['s'],.70,.10,.05)*.7)[...,None]
            if olho: d=np.hypot((c['s']-.40)*1.5,(c['t']-.74)*2.1)/.20; r=r+(H('#8fe6ff')-r)*(1-ss(.95,1.05,d))[...,None]; r=r+(H('#14131c')-r)*(1-ss(.70,.80,d))[...,None]; e=np.hypot((c['s']-.44)*1.5,(c['t']-.72)*2.1)/.05; r=r+(1-r)*(1-ss(.7,1,e))[...,None]
            return r
        return g
    dors(s,[.17,-.27],[(.13,.335),(.03,.405),(-.10,.445),(-.25,.44),(-.375,.33),(-.345,.12)],fp(13,True),nr=11,sc=.05,nv=4); dors(s,[.03,-.27],[(-.03,-.345),(-.14,-.42),(-.27,-.405),(-.37,-.29),(-.335,-.11)],fp(10),a=pi,nr=9,sc=.04,nv=4)
    cauda(s,-.315,.058,[(-.445,.155),(-.50,.115),(-.505,0),(-.50,-.115),(-.445,-.155)],finp('#ffc21a','#fff2b8','#ffffff',8,.10,bands=[(.62,.035,'#14131c')]),nr=7)
    peit(s,.13,.60,.02,[(-.05,.075),(-.15,.045),(-.155,-.03),(-.07,-.08)],finp('#fff4cf','#ffffff','#ffd24a',7),nr=6,nv=2)
    s.both(lambda: s.fin([(.02,.13,-.215),(.02,.05,-.245)],[(.045,.05,-.40),(.05,-.03,-.35),(.04,-.05,-.30)],finp('#ffffff','#ffe27a','#ffc21a',5),nr=4,nv=2))
    c=np.array(s.P(.305,.33*pi)); s.both(lambda: s.olho(c-np.array((.010,0,0)),(1,.18,.05),.040,eyep(('#3a2208','#ffcf4a'),'round',.55,.72,scl='#fff7dc'),bojo=.6))
    return s

def papagaio():
    s=Sk('Peixe_papagaio',4.4); s.peixe(Y0)
    def p(c):
        S,a=c['s'],c['a']; d,i,l=scal(S*17,a*8.2); base=G(a,[(0,'#0f7f93'),(.22,'#17b3b0'),(.48,'#35d9b4'),(.66,'#8fe07a'),(.82,'#ffe066'),(1,'#ffc2a8')]); r=base*(1+.16*(i-.5))[...,None]; r=r+(H('#3f8ff0')-r)*(.5*(i>.80)*(1-ss(.62,.72,a)))[...,None]
        r=r+(H('#ff6fa8')-r)*(band(d,.90,.10,.04)*.85*(1-.4*ss(.5,.9,a)))[...,None]; r=r+(.18*(1-ss(.0,.55,np.hypot(d,0)))*1)[...,None]
        h=1-ss(.235,.255,S+.05*np.cos(a*pi*2)); g=G(a,[(0,'#1597a6'),(.35,'#2fd0c0'),(.62,'#5fe0a0'),(1,'#ffd98a')]); 
        for f0,am in((.0,.05),(1.6,.05)): 
            x=a-(.435+am*np.sin(S*26+f0)+(.13 if f0 else 0)); g=g+(H('#ff5c9c')-g)*band(x,0,.024,.012)[...,None]
        q=np.hypot((S-.155)*2.3,(a-.40)*1.05); g=g+(H('#ffd23f')-g)*band(q,.135,.022,.012)[...,None]
        r=r+(g-r)*h[...,None]; r=r+(H('#ff5c9c')-r)*band(S+.05*np.cos(a*pi*2),.250,.010,.006)[...,None]; return r
    s.corpo([(.455,.052,.050,.040,.004),(.44,.080,.072,.054,.004),(.38,.128,.110,.078),(.27,.166,.142,.096),(.12,.180,.158,.104),(-.04,.170,.152,.094),(-.18,.132,.122,.068),(-.29,.088,.086,.038),(-.37,.074,.074,.024)],p,nu=8,nl=8,m=20,e=.92)
    # bico de coral: duas placas grossas com serrilha
    bk=lambda c: (lambda r: r+(H('#2f9aa0')-r)*(band((c['t']*2*7+.5)%1,.5,.06,.06)*ss(.72,.95,np.abs(c['t']*2-1))*ss(.2,.4,c['s'])*.8)[...,None])(G(c['s'],[(0,'#37c4c0'),(.18,'#7ff0dc'),(.34,'#fffdf0'),(.8,'#fff3cf'),(1,'#ffd98a')]))
    s.osso('Jaw',(0,.40,-.03),(0,.52,-.045),'Spine_01')
    for sg,b in((1,'Spine_01'),(-1,'Jaw')):
        L=[];m=6
        for i in range(m+1):
            q=i/m; y=.405+.112*q; z0=.004+(.003 if sg>0 else -.010); w=.064*(1-(q*.985)**2.6)**.5; h=.085*(1-(q*.985)**2.4)**.5*(1 if sg>0 else .82); row=[]
            for a in np.linspace(-pi/2,pi/2,9): row.append((math.sin(a)*w,y+(.012*math.cos(a) if i==m else 0)-(.008 if sg<0 else 0),z0+sg*(math.cos(a)*h+(-.012*q if abs(a)>1.5 else 0))))
            L.append(row)
        L=np.array(L); s.grid(L,np.linspace(0,1,m+1),np.linspace(0,1,9),bk,bone=b,out=(0,0,sg),k=1.4)
        t=[[tuple(L[i][0]*(1-q)+L[i][-1]*q) for q in(0,.5,1)] for i in range(m+1)]; s.grid(t,np.linspace(0,1,m+1),(0,.5,1),flat('#7a2038','#c94a63'),bone=b,out=(0,0,-sg),k=.6)
        e=[tuple(q) for q in L[-1]]; ce=np.mean([e[0],e[-1],e[4]],0); s.patch(np.vstack([np.array(e),ce[None]]),[(j,j+1,9) for j in range(8)]+[(8,0,9)],[(1,j/8) for j in range(9)]+[(1,.5)],(.05,.05),flat('#fff6d8'),b,out=(0,1,0))
    fp=finp('#ff5c9c','#ffd23f','#22c7c0',10,.12,bands=[(.45,.07,'#2fd0c0')])
    cauda(s,-.35,.068,[(-.66,.235),(-.55,.14),(-.505,.05),(-.505,-.05),(-.55,-.14),(-.66,-.235)],finp('#1fb0b0','#ff6fa8','#ffd23f',12,.10,bands=[(.55,.05,'#3f8ff0')]),nr=11)
    dors(s,[.25,-.27],[(.22,.26),(.10,.285),(-.06,.275),(-.22,.245),(-.335,.17)],fp,nr=11,sc=.07); dors(s,[-.05,-.27],[(-.09,-.235),(-.2,-.24),(-.33,-.155)],fp,a=pi,nr=7,sc=.05)
    peit(s,.17,.56,.045,[(.01,.12),(-.13,.13),(-.215,.03),(-.18,-.08),(-.06,-.11)],finp('#ff8a3a','#ffe066','#ff5c9c',8,.12),abre=.8,alt=.09,nr=7,sc=.05)
    s.both(lambda: s.fin([(.025,.16,-.14),(.025,.08,-.15)],[(.07,.06,-.27),(.08,-.03,-.24),(.05,-.05,-.18)],fp,nr=4,nv=2))
    c=np.array(s.P(.338,.35*pi)); s.both(lambda: s.olho(c-np.array((.014,0,0)),(1,.25,.2),.044,eyep(('#c2185b','#ff9ac0'),'round',.44,.70,scl='#fff3c8'),bojo=.7,palp=(.20,10,flat('#14a0a5','#2fd0c0'))))
    return s
