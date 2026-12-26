from peixes2 import *
from sk import _h
def polvo():
    s=Sk('Polvo_de_recife',1.0); s.osso('Fish_Root',(0,0,.9),(0,.2,.9)); s.osso('Spine_01',(0,.1,.9),(0,-.15,1.7),'Fish_Root'); s.osso('Spine_02',(0,-.15,1.7),(0,-.75,2.9),'Spine_01')
    def wm(p): k=float(ss(1.35,2.3,p[2])); return [('Spine_01',1-k),('Spine_02',k)]
    s.bone=wm
    def pele(c,z=0): 
        S,t=c['s'],c['t']; r=G(S,[(0,'#ff9a5a'),(.35,'#ff6f61'),(.7,'#f0487a'),(1,'#d63a94')]); f=fbm(S*7+2,t*5,2); r=r*(.88+.26*f)[...,None]; d=dots(S*8,t*6,.34,.3,6); r=r+(H('#ffd23f' if EVO[0] else '#ffc08a')-r)*((1-ss(.75,1.05,d))*.8)[...,None]; r=r+(H('#c92f78')-r)*(band(d,1.12,.10,.06)*.45)[...,None]
        return evolui_p(r,S,t) if EVO[0] else r
    def evolui_p(r,S,t):
        for k in range(3): d,_=seg(S,t,(.45+k*.09,.42),(.62+k*.09,.62)); r=r+(H('#fff0e6')-r)*(1-ss(.008,.014,d))[...,None]
        return r*(1-.18*(1-ss(.0,.35,t)))[...,None]
    def man(p): # manto em gota, caido para tras, com rugas
        x,y,z=p; k=1+.16*max(0,z); return (x*(1+.05*math.sin(z*7)),y*k-.42*max(0,z)**1.4,z*(1.0+.05*math.cos(x*9)))
    s.bola((0,-.12,2.02),(.98,1.04,1.26),pele,20,15,fn=man); s.bola((0,.06,1.10),(.80,.80,.52),lambda c:pele(dict(s=c['s']*.35,t=c['t'])),16,7,'Spine_01')
    s.osso('Jaw',(0,.55,.8),(0,.9,.75),'Spine_01'); s.tubo([(.0,.55,.98),(.10,.92,.92),(.16,1.04,1.00)],[.13,.10,.115],lambda c:G(c['s'],[(0,'#ff6f61'),(.8,'#ff9a6a'),(.97,'#ffb08a'),(1,'#5a1330')]),9,5,'Jaw')
    def olh():
        s.bola((.55,.50,1.62),(.33,.36,.36),flat('#ff6f61','#ff9a6a'),12,8,'Spine_01',k=.6); s.olho((.62,.72,1.68),(.62,1,.22),.295,eyep(('#c77a10','#ffe45a'),'bar',.42,.82,scl='#fff3d8',cx=.0),bojo=.62,palp=(.24,-10,flat('#e0467a','#ff7a66')),k=1.5)
        s.tubo([(.30,.62,1.98),(.58,.72,2.08),(.86,.52,1.94)],[.05,.10,.04],flat('#d63a94','#ff6f8a'),7,5,'Spine_01')
    s.both(olh); K=16
    def br(c):
        S,t=c['s'],c['t']; r=G(S,[(0,'#ff6f61'),(.45,'#f7577a'),(1,'#c93aa0')]); r=r*(.9+.2*fbm(S*14,t*4))[...,None]; q=np.hypot((S*7)%1-.5,(t-.22)*2.2)/.24; r=r+(H('#ffd23f' if EVO[0] else '#ffc08a')-r)*((1-ss(.8,1.1,q))*.75)[...,None]
        r=r+(H('#ffd9c0')-r)*ss(.60,.70,t)[...,None]; n=S**.85*15; q=np.hypot(((n)%1-.5),(t-.84)*4.4)/.40; r=r+(H('#fff8ee')-r)*(1-ss(.85,1.05,q))[...,None]; r=r+(H('#e06a80')-r)*(band(q,1.05,.13,.06)*.8)[...,None]; r=r+(H('#e88a94')-r)*(1-ss(.35,.5,q))[...,None]; return r
    for k in range(8):
        a=(k+.5)*pi/4+.06*math.sin(k*2.1); d=np.array((math.sin(a),math.cos(a),0)); n=np.array((d[1],-d[0],0)); sg=1 if d[0]>0 else -1; var=(-1)**k; ru=k in(1,6)
        ct=[d*.42+(0,0,.86),d*1.0+(0,0,.50),d*1.65+(0,0,.14)+n*.12*var,d*2.35+(0,0,.12+.05*(k%3))+n*.30*var,d*2.9+(0,0,.46+.1*(k%2))+n*.32*var,d*3.08+(0,0,.90)+n*.12*var,d*2.86+(0,0,1.12)-n*.02*var,d*2.66+(0,0,.98)-n*.04*var,d*2.72+(0,0,.84)-n*.02*var]
        if ru: ct=[d*.42+(0,0,.90),d*1.05+(0,0,.72),d*1.62+(0,0,.95),d*1.98+(0,0,1.55),d*2.05+(0,0,2.10)+n*.1*var,d*1.82+(0,0,2.42)+n*.16*var,d*1.60+(0,0,2.34)+n*.16*var,d*1.62+(0,0,2.16)+n*.15*var]
        C=sm(ct,K+1); nm=['Tent_%d_%d'%(k+1,j+1) for j in range(4)]; pr='Spine_01'
        for j in range(4): s.osso(nm[j],C[j*4],C[j*4+4],pr); pr=nm[j]
        def wt(p,C=C,nm=nm): i=int(np.argmin(np.linalg.norm(C-np.array(p),axis=1)))/4-.5; i=max(0,min(2.999,i)); j=int(i); f=i-j; f=f*f*(3-2*f); return [(nm[j],1-f),(nm[j+1],f)]
        s.tubo(ct,[x*(1+.18*EVO[0]) for x in(.34,.30,.255,.205,.155,.11,.07,.035,.012)],br,10,K+3,wt,k=.62)
    # saia entre os bracos
    sk=[]; n=32
    for i in range(4):
        q=i/3; row=[]
        for j in range(n+1): a=2*pi*j/n; v=.5+.5*math.cos(8*a-pi+.0); r=.55+q*(.42+.40*v); row.append((math.sin(a)*r,math.cos(a)*r,.98-.62*q**1.1+.05*(1-v)))
        sk.append(row)
    s.grid(sk,np.linspace(0,1,4),np.linspace(0,1,n+1),flat('#ff7a66','#ffb08a'),out=(0,0,1),bone='Spine_01'); s.grid(np.array(sk)-(0,0,.02),np.linspace(0,1,4),np.linspace(0,1,n+1),flat('#ffd9c0','#ffb08a'),out=(0,0,-1),bone='Spine_01',k=.6)
    return s

def raia_base(nome,L,yf,yb,span,T,top,bot,cau,nb=2,nu=14,nv=12,hump=.05,died=lambda u:.06*u*u,sub=None):
    """asa inteira por grade (envergadura x corda). cau=(comprimento, raio, pintura)"""
    yb0=yb; yb=lambda u:yb0(u)+(yf(u)-yb0(u))*ss(.72,1.0,u)*.97
    s=Sk(nome,L); s.osso('Fish_Root',(0,.40,0),(0,.36,0)); s.osso('Spine_01',(0,.40,0),(0,.05,0),'Fish_Root'); s.osso('Spine_02',(0,.05,0),(0,-.32,0),'Spine_01'); tl,tr,tp=cau; nt=5; pr='Spine_02'; tb=['Tail_Base','Tail_01','Tail_02','Tail_03','Tail_Tip']
    y0=-.32
    for i,n in enumerate(tb): s.osso(n,(0,y0-tl*i/nt,0),(0,y0-tl*(i+1)/nt,0),pr); pr=n
    xs=np.linspace(.13,1,nb+1)*span
    for q,p in((1,'Right'),(-1,'Left')):
        pr='Spine_01'
        for i in range(nb): s.osso('Wing_%s_%02d'%(p,i+1),(q*xs[i],.02,0),(q*xs[i+1],.02-.08*i,0),pr); pr='Wing_%s_%02d'%(p,i+1)
    def w(p):
        x=abs(p[0]); sd='Right' if p[0]>=0 else 'Left'; k=float(ss(.05,-.25,p[1])); b=[('Spine_01',1-k),('Spine_02',k)]
        if p[1]<y0 and x<.05: i=max(0,min(nt-1.001,(y0-p[1])/tl*nt-.5)); j=int(i); f=i-j; return [(tb[j],1-f),(tb[min(nt-1,j+1)],f)]
        c=[(xs[i]+xs[i+1])/2 for i in range(nb)]
        if x<xs[0]*.6: return b
        if x<c[0]: g=float(ss(xs[0]*.6,c[0],x)); return [(n,v*(1-g)) for n,v in b]+[('Wing_%s_01'%sd,g)]
        for i in range(nb-1):
            if x<c[i+1]: g=float(ss(c[i],c[i+1],x)); return [('Wing_%s_%02d'%(sd,i+1),1-g),('Wing_%s_%02d'%(sd,i+2),g)]
        return [('Wing_%s_%02d'%(sd,nb),1)]
    s.bone=w; U=np.linspace(0,1,nu+1)**.9; Vv=np.linspace(0,1,nv+1)
    def pt(u,v,lado=1):
        x=span*u; y=yb(u)+(yf(u)-yb(u))*v; h=T*(1-u)**1.35*np.sin(pi*np.clip(v,0,1)**.8)**.75+hump*np.exp(-(x/.075)**2-((y-.14)/.17)**2); return np.array((x,y,(h if lado>0 else -.42*h)+died(u)))
    s.pt=pt; s.sup=lambda x,y: pt(x/span,np.clip((y-yb(x/span))/(yf(x/span)-yb(x/span)),0,1))
    def env(f):
        def g(c): u=c['s'];v=c['t']; return f(span*u,yb(u)+(yf(u)-yb(u))*v,u,v)
        return g
    def asa():
        s.grid([[pt(u,v) for v in Vv] for u in U],U,Vv,env(top),wh=(span*1.05,.9),out=(0,0,1)); s.grid([[pt(u,v,-1) for v in Vv] for u in U],U,Vv,env(bot),wh=(span*.7,.6),out=(0,0,-1))
    s.both(asa); m=15; s.tubo([(0,y0+.06-(tl+.06)*i/(m-1),.012-.02*math.sin(i/(m-1)*3)) for i in range(m)],[tr*(1-.94*(i/(m-1))**.8) for i in range(m)],tp,8,m+4); return s

def raiadourada():
    yf=lambda u:.44-.10*u**1.2-.36*u**2.6+.02*np.cos(u*9)*(1-u); yb=lambda u:-.36+.10*np.sin(u*pi*.95)+.30*u**2.2-.06*u
    def top(x,y,u,v):
        r=G(v+.10*np.sin(u*5),[(0,'#c2660c'),(.22,'#ef9a16'),(.55,'#ffc42e'),(.85,'#ffe27a'),(1,'#fff3bd')]); r=r*(1-.16*u)[...,None]
        # linhas douradas em arco, acompanhando a asa
        a=np.arctan2(x,y+.55); q=(a*13)%1; r=r+(H('#fff7c4')-r)*(band(q,.5,.055,.03)*ss(.12,.24,u)*(1-ss(.80,.92,u))*ss(.05,.15,v)*(1-ss(.86,.95,v))*.85)[...,None]; q=((a*13+.5)%1); r=r*(1-.12*band(q,.5,.16,.1)*ss(.12,.24,u))[...,None]
        d=dots(x*17,y*17,.27,.28,7); r=r+(H('#a8480a')-r)*((1-ss(.8,1.05,d))*.55*(1-ss(.30,.5,u)))[...,None]
        e=np.minimum(v,1-v)*(1-u*.4); r=r+(H('#b8480f')-r)*((1-ss(.025,.045,e))*.9)[...,None]; r=r+(H('#fff7c4')-r)*band(e,.062,.010,.006)[...,None]
        r=r+(H('#fff7c4')-r)*(band(np.abs(x),0,.008,.006)*ss(-.35,-.2,y)*(1-ss(.2,.3,y)))[...,None]
        if EVO[0]:
            for k in range(3): d,_=seg(x,y,(.30+k*.04,.10),(.36+k*.04,-.10)); r=r+(H('#fff')-r if 0 else H('#ffffff')-r)*(1-ss(.005,.010,d))[...,None]
        return r
    bot=lambda x,y,u,v:G(u,[(0,'#fffdf0'),(.7,'#fff0c4'),(1,'#f0b04a')])
    s=raia_base('Raia_dourada',4.6,yf,yb,.92,.085,top,bot,(1.35,.030,lambda c:(lambda r:r+(H('#fff3bd')-r)*(band((c['s']*16)%1,.5,.12,.06)*(1-ss(.8,1,c['s'])))[...,None])(G(c['s'],[(0,'#ef9a16'),(.5,'#c2660c'),(1,'#7a3208')]))),nb=2)
    f=finp('#ef9a16','#ffe27a','#b8480f',5,.14); s.fin([(0,-.36,.028),(0,-.47,.022)],[(0,-.44,.105),(0,-.52,.10),(0,-.55,.04)],f,4,2,th=.008); s.both(lambda:s.fin([(.02,-.30,.0),(.11,-.27,.01)],[(.045,-.47,.0),(.12,-.45,.0),(.17,-.36,.0)],f,5,2,th=.008,base='Spine_02'))
    # lobos da cabeca
    s.osso('Fin_Right',(.09,.42,0),(.10,.55,-.01),'Spine_01'); s.osso('Fin_Left',(-.09,.42,0),(-.10,.55,-.01),'Spine_01'); s.both(lambda:s.fin([(.05,.415,.0),(.135,.395,.0)],[(.075,.53,-.035),(.115,.565,-.03),(.15,.50,.01)],f,4,3,th=.02,osso='Fin_Right',base='Spine_01',bulge=(.02,0,.02)))
    def ol(): p=np.array(s.sup(.098,.285)); s.bola(p+(0,-.01,.0),(.040,.056,.040),flat('#ef9a16','#ffd84a'),10,6,'Spine_01',k=.7); s.olho(p+(.017,.013,.018),(1,.35,.55),.031,eyep(('#8a3a08','#ffd24a'),'bar',.44,.84,scl='#fff6d0'),bojo=.6,palp=(.20,0,flat('#d97a10','#ffc42e')))
    s.both(ol); gl=flat('#ffd23a','#fff6b0')
    s.both(lambda:[s.bola(np.array(s.sup(.22+.115*k,.135-.055*k-.012*k*k))+(0,0,.0),(.0155-.0014*k,.0155-.0014*k,.006),gl,7,4,glow=1,k=.5) for k in range(5)])
    return s

def coroa(s,P,pint,b): 
    for a,h,w in P: s.tubo([np.array(a),np.array(a)+np.array(h)*.5+(0,.004,0),np.array(a)+np.array(h)],[w,w*.72,w*.08],pint,6,4,b)
def imperatriz():
    o=lambda u:np.sin(u*pi*7)*.022*ss(.12,.3,u)*(1-ss(.9,1,u))
    yf=lambda u:.46-.06*u-.42*u**2.3+.035*np.cos(u*8)*(1-u); yb=lambda u:-.38+.17*np.sin(u*pi*.9)+.20*u**2-.17*ss(.72,1,u)+o(u)
    def top(x,y,u,v):
        r=G(v+.08*np.sin(u*6),[(0,'#ff6fc0'),(.14,'#d43ab8'),(.38,'#8a2fc8'),(.70,'#5a24a8'),(1,'#3a1a86')]); r=r+(H('#3f6cf0')-r)*(np.exp(-((u-.52)/.2)**2-((v-.62)/.2)**2)*.60)[...,None]
        # nervuras de tecido
        a=np.arctan2(x,y+.75); q=(a*17)%1; r=r+(.13*band(q,.5,.18,.16)*ss(.15,.35,u))[...,None]; 
        # filigrana dourada: volutas simetricas
        g=np.zeros(u.shape)
        for cx,cy,R0,tw in((.27,.085,.105,1),(.46,.0,.085,-1),(.63,-.075,.062,1),(.16,-.13,.070,-1)):
            dx,dy=x-cx,y-cy; rr=np.hypot(dx,dy); th=np.arctan2(dy,dx)*tw; sp=(rr/R0*1.6-th/(2*pi))%1; g=np.maximum(g,band(sp,.5,.085,.05)*(1-ss(R0*.94,R0,rr))*ss(R0*.10,R0*.2,rr)); g=np.maximum(g,1-ss(R0*.10,R0*.14,rr))
        e=np.minimum(v,1-v)*(1-.35*u); g=np.maximum(g,band(e,.058,.011,.006)); g=np.maximum(g,(1-ss(.8,1.1,np.hypot(((u*22)%1-.5),(e-.092)*26)/.30))*ss(.1,.15,u))
        yy=.02+.10*np.cos(x*22)*np.exp(-x*8); g=np.maximum(g,band(np.abs(x),.012+.10*np.clip(.30-y,0,1)**1.5*(y<.30),.006,.004)*ss(-.33,-.28,y)*(y<.30)*(x<.10))
        r=r+(G(v,[(0,'#ffcf4a'),(1,'#fff0a0')])-r)*(np.clip(g,0,1)*.95)[...,None]; r=r+(H('#ffd9f4')-r)*(1-ss(.012,.030,e))[...,None]
        d=dots(x*24,y*24,.16,.4,11); r=r+(H('#9fe8ff')-r)*((1-ss(.7,1.1,d))*.9*(1-np.clip(g,0,1)))[...,None]; return r
    bot=lambda x,y,u,v:G(u,[(0,'#eadcff'),(.6,'#b8a0f0'),(1,'#ff9ad8')])
    s=raia_base('Raia_Imperatriz',12.0,yf,yb,.98,.092,top,bot,(1.55,.032,lambda c:(lambda r:r+(H('#ffd94a')-r)*band((c['s']*18)%1,.5,.13,.05)[...,None])(G(c['s'],[(0,'#8a2fc8'),(.5,'#5a24a8'),(1,'#ff6fc0')]))),nb=3,nu=20,nv=14,died=lambda u:.03+.13*u**2.0-.02*u)
    f=finp('#8a2fc8','#ff8fd0','#ffe27a',7,.12)
    # fitas que saem de tras, como cauda de vestido
    s.osso('Veil_Right',(.10,-.28,.0),(.16,-.62,.0),'Spine_02'); s.osso('Veil_Left',(-.10,-.28,.0),(-.16,-.62,.0),'Spine_02'); s.osso('Veil2_Right',(.16,-.62,0),(.20,-.95,.0),'Veil_Right'); s.osso('Veil2_Left',(-.16,-.62,0),(-.20,-.95,.0),'Veil_Left')
    def vb(p): k=float(ss(-.28,-.42,p[1]));j=float(ss(-.55,-.75,p[1])); return [('Spine_02',1-k),('Veil_Right',k*(1-j)),('Veil2_Right',k*j)]
    s.both(lambda:s.fin([(.025,-.26,.02),(.17,-.24,.02)],[(.05,-.70,.03),(.12,-.98,.05),(.20,-.86,.02),(.27,-.60,.03)],finp('#8a2fc8','#ff9ad8','#ffe27a',8,.07,bands=[(.45,.03,'#ffd94a'),(.72,.02,'#9fe8ff')]),8,6,th=.008,base=vb,sc=.05,bulge=(.02,0,-.05)))
    s.osso('Fin_Right',(.10,.44,0),(.12,.60,0),'Spine_01'); s.osso('Fin_Left',(-.10,.44,0),(-.12,.60,0),'Spine_01'); s.both(lambda:s.fin([(.055,.43,.0),(.15,.41,.0)],[(.085,.58,-.03),(.135,.64,.01),(.175,.555,.04)],f,5,3,th=.02,osso='Fin_Right',base='Spine_01',bulge=(.03,0,.02)))
    # coroa: arco dourado na testa com cinco pontas e joias
    au=flat('#c98a12','#fff0a0'); Z=lambda x,y:np.array(s.sup(abs(x),y))*(np.sign(x) or 1,1,1)
    s.tubo([Z(x,.315-1.6*x*x)+(0,0,.010) for x in np.linspace(-.115,.115,9)],[.010,.015,.018,.020,.021,.020,.018,.015,.010],au,7,13,'Spine_01')
    coroa(s,[(Z(x,.315-1.6*x*x)+(0,0,.012),(x*.55,-.055-.02*(1-abs(x)/.1),h),.0155) for x,h in((0,.150),(-.045,.112),(.045,.112),(-.088,.080),(.088,.080))],au,'Spine_01')
    gl=flat('#42e8ff','#d8ffff'); s.bola(Z(0,.315)+(0,.016,.026),(.017,.012,.021),gl,8,6,'Spine_01',glow=1,k=.8); s.both(lambda:s.bola(Z(.062,.309)+(.0,.014,.018),(.0105,.009,.013),gl,7,5,'Spine_01',glow=1,k=.8))
    for k in range(6): y=.14-k*.075; coroa(s,[(Z(0,y)-(0,0,.006),(0,-.035,.052-.005*k),.014-.0012*k)],au,s.bone)
    def ol(): p=np.array(s.sup(.112,.275)); s.bola(p+(0,-.01,.002),(.036,.055,.036),flat('#5a24a8','#b45af0'),10,6,'Spine_01',k=.7); s.olho(p+(.016,.012,.017),(1,.35,.5),.029,eyep(('#1a4fc0','#7ff0ff'),'slit',.42,.86,scl='#ffe9a0',rim='#c98a12'),bojo=.6,palp=(.22,8,flat('#8a2fc8','#d43ab8')))
    s.both(ol)
    def j():
        for u,v,rr in((.30,.62,.016),(.44,.56,.0145),(.58,.50,.013),(.71,.44,.0115),(.83,.40,.010)): s.bola(s.pt(u,v),(rr,rr*1.25,.006),gl,8,4,glow=1,k=.6)
    s.both(j); t0=-1.87; s.fin([(0,t0+.12,.006),(0,t0+.01,.004)],[(0,t0+.07,.085),(0,t0-.05,.115),(0,t0-.20,.0)],f,6,3,th=.006,sc=.05); s.fin([(0,t0+.12,-.002),(0,t0+.01,.0)],[(0,t0+.07,-.085),(0,t0-.05,-.115),(0,t0-.20,-.0)],f,6,3,th=.006,sc=.05); s.bola((0,t0+.05,.0),(.017,.030,.017),gl,8,6,glow=1)
    return s

SHK=[(.503,.004,.004,.005,.004),(.497,.020,.016,.024,.004),(.47,.043,.036,.052,.003),(.42,.070,.058,.079),(.34,.098,.086,.103),(.22,.122,.114,.122),(.08,.128,.120,.122),(-.06,.112,.104,.102),(-.20,.076,.068,.066),(-.30,.047,.043,.040),(-.385,.031,.030,.026)]
def guelras(r,c,co,x0=.235,n=5,k=.8):
    S,a=c['s'],c['a']
    for i in range(n): x=S-(x0+i*.024)-.03*(a-.5); r=r+(H(co)-r)*(band(x,0,.0045,.003)*band(a,.47,.105-.006*i,.03)*k)[...,None]; r=r+(.12*band(x,-.009,.004,.003)*band(a,.47,.10,.03))[...,None]
    return r
def tubaraocoral():
    s=Sk('Tubarao_de_coral',8.6); s.peixe(Y0)
    def p(c):
        S,a=c['s'],c['a']; w=.42+.030*np.sin(S*15)+.035*(fbm(S*12,a*3)-.5); r=G(a,[(0,'#0a5f74'),(.2,'#12909a'),(.42,'#35cfc0')]); f=fbm(S*13,a*5,4); r=r*(.90+.2*f)[...,None]
        b=G(a,[(.4,'#e8fbf0'),(.7,'#ffffff'),(1,'#fff3e6')]); r=r+(b-r)*ss(w-.018,w+.018,a)[...,None]; r=r+(H('#ff8f7a')-r)*(band(a-w,.0,.020,.010)*ss(.12,.2,S)*.85)[...,None]
        # manchas de coral ramificadas no dorso
        n=fbm(S*11+3,a*4.5,8); m=band(n,.52,.035,.018)*(1-ss(w-.10,w-.03,a))*ss(.16,.22,S); r=r+(H('#ff7a66')-r)*(m*.85)[...,None]
        r=guelras(r,c,'#073c50'); return linha_boca(r,c,.135,.70,'#073c50',.010)
    s.corpo(SHK,p,nu=11,nl=7,m=26,e=.95,boca=dict(y=.372,a=.70,abre=9,ju=.93,m=7,dentro=flat('#5a1330','#e0607a'))); s.dentes(9,.017,flat('#fff4dc','#ffffff'),.0062,.2,.96)
    fp=lambda n:finp('#12808c','#35cfc0','#ff7a66',n,.24,.14)
    cauda(s,-.365,.030,[(-.655,.345),(-.565,.215),(-.475,.055),(-.468,-.02),(-.505,-.11),(-.565,-.205)],fp(10),nr=10,nv=4,th=.022)
    dors(s,[.135,-.045],[(.065,.205),(.0,.305),(-.055,.325),(-.075,.235),(-.075,.150)],fp(6),nr=8,nv=4,th=.022); r=topo(s,[-.225,-.285]); s.fin(r,[(0,-.265,.115),(0,-.305,.105),(0,-.33,.06)],fp(4),4,th=.012); s.fin(topo(s,[-.215,-.28],a=pi),[(0,-.265,-.125),(0,-.305,-.115),(0,-.33,-.06)],fp(4),4,th=.012)
    c=np.array(s.P(.165,.66*pi))-(.02,0,0); s.osso('Fin_Right',c,c+(.12,-.08,-.05),'Spine_01'); s.osso('Fin_Left',c*(-1,1,1),(c+(.12,-.08,-.05))*(-1,1,1),'Spine_01'); s.both(lambda:s.fin([c+(0,.065,.012),c+(0,-.055,-.005)],[c+(.155,-.03,-.085),c+(.245,-.125,-.135),c+(.225,-.17,-.125),c+(.10,-.13,-.055)],fp(6),8,4,th=.020,osso='Fin_Right',bulge=(0,.02,.012)))
    s.both(lambda:s.fin([(.035,-.12,-.085),(.03,-.18,-.07)],[(.10,-.185,-.135),(.115,-.225,-.135),(.06,-.225,-.095)],fp(4),4,3,th=.010))
    q=np.array(s.P(.392,.385*pi)); s.both(lambda: s.olho(q-np.array((.007,0,.002)),(1,.30,.12),.0215,eyep(('#0a5f74','#ffd86a'),'slit',.50,.88,scl='#fff2c0',rim='#052a38'),bojo=.6,palp=(.28,-15,flat('#0a5f74','#12909a'))))
    # raminhos de coral vivos nas costas
    co=flat('#e8433f','#ffb39a'); R=np.random.RandomState(4)
    for y,a,h in((.17,.10,.075),(.155,-.16,.060),(.235,-.05,.050),(-.10,.12,.055),(-.12,-.13,.048)):
        b=np.array(s.P(y,a*pi)); n=np.array((b[0]*1.4,-.03,b[2])); n/=np.linalg.norm(n); s.tubo([b-n*.01,b+n*h*.5,b+n*h+(0,-.012,0)],[.0115,.0085,.0065],co,6,4,k=.8)
        for k in range(3): d=R.uniform(-1,1,3)*(1,.8,.3); q0=b+n*h*(.35+.18*k); s.tubo([q0,q0+n*h*.28+d*h*.30,q0+n*h*.55+d*h*.38],[.0078,.0066,.0055],co,5,3,k=.8)
    return s

def fantasma():
    s=Sk('Tubarao_Fantasma',18.0); s.peixe(Y0)
    def p(c):
        S,a=c['s'],c['a']; f=fbm(S*8,a*4,2,4); w=.46+.10*(f-.5); r=G(a,[(0,'#070b24'),(.25,'#101a4a'),(.48,'#2a3f80')]); b=G(a,[(.45,'#7f9cc8'),(.7,'#b9cfe8'),(1,'#dfeefa')]); r=r+(b-r)*ss(w-.05,w+.06,a)[...,None]
        r=r+(H('#a9d4ff')-r)*(ss(.62,1,S+.10*(f-.5))*.75)[...,None]; n=np.abs(fbm(S*9+1,a*5,6)-.5); r=r+(H('#5fb8ff')-r)*((1-ss(.0,.028,n))*.42*(1-ss(.5,.62,a))*ss(.12,.2,S))[...,None]
        # mascara de caveira sutil na cara
        r=r+(H('#c4dcf4')-r)*((1-ss(.09,.13,S+.05*np.cos(a*9)))*ss(.18,.30,a)*.55)[...,None]; q=np.hypot((S-.112)*3.1,(a-.385)*1.4)/.115; r=r+(H('#050818')-r)*((1-ss(.7,1.1,q))*.92)[...,None]
        r=guelras(r,c,'#37d8ff',.225,5,.95); return linha_boca(r,c,.165,.66,'#050818',.012)
    s.corpo([(y,u*.92,d*.90,w*.90)+tuple(z) for y,u,d,w,*z in SHK],p,nu=11,nl=7,m=26,e=.93,boca=dict(y=.342,a=.66,abre=15,ju=.95,m=8,dentro=flat('#04061a','#1d3f8c'))); s.dentes(11,.024,flat('#bfe8ff','#ffffff'),.0056,.15,.97)
    fp=lambda n,e='#d8f2ff':finp('#1a2a66','#9fd0ff',e,n,.06,.20)
    cauda(s,-.365,.028,[(-.86,.505),(-.72,.33),(-.55,.12),(-.478,.0),(-.50,-.10),(-.57,-.20)],fp(12),nr=12,nv=6,th=.016,sc=.09,glow=2)
    dors(s,[.13,-.06],[(.045,.24),(-.04,.40),(-.115,.44),(-.135,.30),(-.115,.16)],fp(8),nr=9,nv=5,th=.018,sc=.09,glow=2)
    s.fin(topo(s,[-.20,-.27]),[(0,-.29,.15),(0,-.36,.17),(0,-.35,.07)],fp(5),5,th=.008,sc=.1,glow=2); s.fin(topo(s,[-.20,-.27],a=pi),[(0,-.29,-.16),(0,-.37,-.18),(0,-.35,-.07)],fp(5),5,th=.008,sc=.1,glow=2)
    c=np.array(s.P(.165,.64*pi))-(.02,0,0); s.osso('Fin_Right',c,c+(.14,-.12,-.05),'Spine_01'); s.osso('Fin_Left',c*(-1,1,1),(c+(.14,-.12,-.05))*(-1,1,1),'Spine_01'); s.both(lambda:s.fin([c+(0,.06,.012),c+(0,-.06,-.005)],[c+(.17,-.03,-.06),c+(.31,-.18,-.10),c+(.34,-.31,-.095),c+(.20,-.24,-.05),c+(.08,-.17,-.02)],fp(8),9,5,th=.016,osso='Fin_Right',bulge=(0,.03,.015),sc=.08,glow=2))
    q=np.array(s.P(.395,.375*pi)); gl=flat('#22d8ff','#c8fbff'); s.both(lambda: s.olho(q-np.array((.004,0,.001)),(1,.35,.15),.0175,eyep(('#0a8fe8','#46e6ff'),'slit',.40,.95,scl='#9ff6ff',rim='#063a8a',glow=1),bojo=.6,glow=1,k=2.5)); s.both(lambda: s.olho(q-np.array((.004,0,.0005)),(1,.35,.15),.0205,flat('#04061a'),bojo=.45,palp=(.27,-20,flat('#070b24','#1a2a66')),k=.6))
    # costelas espectrais
    def cost():
        for k in range(7): y=.03-k*.052; s.tubo([np.array(s.P(y-.012*abs(t-.42)*6,t*pi))*np.array((1.0,1,1)) for t in np.linspace(.24+.012*k,.60-.018*k,6)],[.0012,.0036,.0046-.0003*k,.0040,.0028,.0008],gl,5,8,glow=1,k=.8)
    s.both(cost)
    for k in range(5): y=-.085-k*.052; z=np.array(s.P(y,0)); s.tubo([z-(0,0,.008),z+(0,-.018,.028),z+(0,-.048,.052-.006*k)],[.0095,.006,.0008],flat('#1a2a66','#d8f2ff'),5,4,k=.8)
    return s

def leviata():
    s=Sk('Leviata_da_Mare',1.0); nm=['Spine_0%d'%i for i in range(1,8)]+['Tail_Base','Tail_Tip']; ys=[9.2,6.6,4.2,1.8,-.6,-3,-5.6,-8.4,-11.4,-15]; s.osso('Fish_Root',(0,9.2,0),(0,9.0,0)); s.sp=s.cadeia([(0,y,0) for y in ys],nm,'Fish_Root'); s.bone=s.sp
    def p(c):
        S,a,y=c['s'],c['a'],c['y']; cab=ss(8.6,9.6,y); d,i,l=scal(S*40,a*9.5); r=G(a,[(0,'#050a2a'),(.22,'#0b1c5e'),(.42,'#1238a0'),(.56,'#1a6fc0')]); r=r*(1+.30*(i-.5)*(1-cab))[...,None]
        r=r+(H('#2fd0e8')-r)*(band(d,.90,.085,.04)*(1-cab)*(.35+.55*ss(.18,.5,a)))[...,None]; r=r*(1-.35*ss(.965,1,d)*(1-cab))[...,None]
        q=(S*25)%1; b=G(q,[(0,'#0f4f8a'),(.10,'#1f86b8'),(.35,'#6fd3dc'),(.80,'#c9fbf0'),(.93,'#ffe9a0'),(1,'#c98a2a')]); b=b*(1-.38*(1-ss(.66,.92,a)))[...,None]; b=b+(H('#22e0ff')-b)*(band(np.abs((a-.80)-.035*np.cos(q*2*pi)),0,.010,.008)*.9)[...,None]; r=r+(b-r)*ss(.60,.64,a)[...,None]; r=r+(H('#0a2f78')-r)*(band(a,.615,.012,.008)*.9)[...,None]
        n=np.abs(fbm(y*.9,a*7,3)-.5); g=G(a,[(0,'#060c30'),(.35,'#10309a'),(.6,'#1f6fd0')]); g=g+(H('#2fd0e8')-g)*((1-ss(0,.03,n))*.5)[...,None]; r=r+(g-r)*(cab*(1-ss(.60,.64,a)))[...,None]
        return linha_boca(r,c,.155,.58,'#04061a',.010)
    s.corpo([(15.5,.06,.06,.08,.35),(15.35,.34,.26,.44,.33),(14.7,.62,.46,.74,.32),(13.6,.86,.66,.98,.30),(12.6,1.22,.86,1.30,.30),(11.6,1.62,1.08,1.62,.25),(10.5,1.78,1.30,1.72,.15),(9.3,1.55,1.40,1.38,.05),(8.0,1.52,1.50,1.32),(6.2,1.85,1.80,1.62),(4,2.2,2.18,1.92),(1.8,2.15,2.12,1.86),(-.8,1.82,1.80,1.52),(-3.5,1.42,1.40,1.16),(-6.5,1.0,.98,.80),(-9.5,.62,.60,.47),(-12.2,.32,.31,.22)],p,nu=10,nl=8,m=40,k=1.25,e=.93,dens=lambda q:.62*q+.38*q**1.4,boca=dict(y=10.9,a=.58,abre=13,ju=.97,m=9,dentro=flat('#2a0634','#e0459a')))
    s.dentes(9,.80,flat('#fff0c8','#ffffff'),.135,.22,.97,var=.5); s.both(lambda:(s.tubo([(.52,14.45,-.05),(.56,14.55,-.75),(.50,14.35,-1.45)],[.17,.12,.012],flat('#fff0c8','#ffffff'),7,5,'Spine_01')))
    s.tubo([(0,11.3,-.42),(0,12.4,-.62),(0,13.4,-.72)],[.30,.25,.07],flat('#e0459a','#ff8fc8'),8,6,'Jaw',flat_=1)
    ou=flat('#a8690c','#ffe88a'); ouro=lambda c:(lambda r:r*(1-.22*band((c['s']*9)%1,.5,.08,.08))[...,None])(G(c['s'],[(0,'#8a5208'),(.4,'#e8aa2a'),(1,'#fff3b0')]))
    cy='#22e0ff'; gl=flat(cy,'#c8fdff')
    # placas sobrepostas nas costas (escudos)
    def esc(c): S,t=c['s'],c['t']; r=G(S,[(0,'#0a1550'),(.55,'#1a3fae'),(.86,'#2f8fe0'),(1,'#ffd86a')]); r=r+(.12*(1-ss(0,.18,np.abs(t-.5))))[...,None]; e=np.minimum(t,1-t); return r+(H('#ffd86a')-r)*(1-ss(.05,.09,e))[...,None]
    for k in range(19):
        y=8.9-k*1.05; w=.24-.004*k; L=1.55-.035*k; rows=[]
        for i in range(4):
            q=i/3; yy=y-L*q; row=[]
            for t in np.linspace(-1,1,7): wq=w*(1-.55*q**2.2)*(1 if 1 else 0); b=np.array(s.P(np.clip(yy+ (abs(t)**2)*.35*q*0+.0,-12.1,15),t*wq*pi)); n=np.array((b[0]*1.2,0,b[2]+.2)); n/=np.linalg.norm(n); row.append(b+n*(.03+.26*q*(1-.4*abs(t)))+np.array((0,abs(t)**2*.45*q,0)))
            rows.append(row)
        s.grid(rows,np.linspace(0,1,4),np.linspace(0,1,7),esc,wh=(1.6,1.6),rid=None if k==0 else pl,out=(0,0,1)) if k else None
        if k==0: pl=s.grid(rows,np.linspace(0,1,4),np.linspace(0,1,7),esc,wh=(2.6,2.6),out=(0,0,1))
        R_=np.array(rows)[-1]; u=np.array([R_,R_+np.array((0,.15,-.30))]); s.grid(u,[.98,1],np.linspace(0,1,7),esc,rid=pl,out=(0,-1,0))
    s.bone='Spine_01'
    # chifres, sobrancelha, juba de espinhos, bigodes
    def cabeca():
        s.tubo([(.75,10.7,1.7),(1.45,9.5,3.0),(1.95,7.9,4.1),(1.75,6.1,4.9),(1.15,4.9,5.7)],[.40,.34,.25,.15,.015],ouro,9,14,k=1.2); s.tubo([(1.62,9.0,3.35),(2.55,8.5,4.3),(3.05,7.4,4.95)],[.22,.15,.012],ouro,7,7); s.tubo([(1.92,7.6,4.2),(2.55,6.8,4.95),(2.60,5.9,5.5)],[.16,.11,.012],ouro,6,6); s.tubo([(1.25,10.4,1.5),(2.2,9.7,2.1),(2.75,8.7,2.35)],[.26,.18,.012],ouro,7,6)
        s.tubo([(.55,13.2,1.18),(1.02,12.7,1.60),(1.52,11.9,1.78),(1.78,10.9,1.55)],[.10,.24,.27,.10],ouro,8,9); 
        q=np.array((1.44,11.95,1.02)); s.olho(q,(1,.38,.16),.46,eyep(('#0a7fe0','#38e4ff'),'slit',.42,.95,scl='#9ff6ff',rim='#063a8a',glow=1),bojo=.55,glow=1,k=2); s.olho(q-np.array((.03,0,.0)),(1,.38,.16),.56,flat('#04061a'),bojo=.42,k=.5)
        s.tubo([(.58,14.85,.28),(1.5,15.7,-.1),(2.6,15.3,-1.1),(3.3,13.6,-1.9),(3.4,11.6,-1.8),(3.0,10.2,-1.3)],[.13,.115,.095,.075,.055,.008],flat('#1a6fc0','#7ffcff'),6,16); s.tubo([(.40,14.2,-1.15),(.75,14.0,-2.1),(.70,13.0,-3.0),(.45,12.2,-3.3)],[.13,.10,.07,.008],ou,6,9,'Jaw'); 
        for k in range(3): s.tubo([(.62+.25*k,12.6-.75*k,-.95-.05*k),(.72+.27*k,12.1-.75*k,-1.65-.10*k)],[.12,.01],ou,5,3,'Jaw')
        # leque da bochecha
        s.fin([(1.35,10.35,1.0),(1.55,10.1,.1),(1.25,10.1,-.9)],[(2.6,8.0,2.6),(3.55,7.5,1.1),(3.45,7.7,-.7),(2.3,8.3,-2.2)],finp('#2a1a90','#f04fc0','#ffd86a',7,.09,.35,bands=[(.62,.03,cy)]),7,4,.07,sc=.22,bulge=(.35,0,0),k=1.1); 
        for k,(a,b) in enumerate(zip(sm([(1.35,10.35,1.0),(1.55,10.1,.1),(1.25,10.1,-.9)],8),sm([(2.6,8.0,2.6),(3.55,7.5,1.1),(3.45,7.7,-.7),(2.3,8.3,-2.2)],8))): m_=(a+b)/2+(.38,0,0); b=a+(b-a)*1.10; s.tubo([a,m_,b],[.13,.09,.01],ou,5,5)
    s.both(cabeca); s.tubo([(0,14.9,1.0),(0,14.6,1.55),(0,13.9,2.0)],[.24,.16,.012],ouro,7,5)
    # vela dorsal
    s.bone=s.sp; zt=lambda y:float(s.P(y,0)[2]); ry=[7.4-k*1.28 for k in range(12)]; hh=[2.3+2.1*math.sin(pi*min(1,(k+1.2)/9))**.9-.16*max(0,k-6) for k in range(12)]
    DY=[6.0,2.4,-1.4,-5.2]
    for k_,(y_,sp_) in enumerate(zip(DY,('Spine_02','Spine_03','Spine_05','Spine_06'))): s.osso('DorsalFin_%d'%(k_+1),(0,y_,zt(y_)),(0,y_-.8,zt(y_)+2.),sp_)
    def wd(p):
        y0=float(np.clip(p[1]+.55*max(0,p[2]-zt(p[1])),-8,8)); k_=float(ss(.10,1.5,p[2]-zt(float(np.clip(p[1],-12,9))))); w=[]
        if y0>=DY[0]: w=[(1,1.)]
        elif y0<=DY[3]: w=[(4,1.)]
        else:
            for i_ in range(3):
                if DY[i_]>=y0>=DY[i_+1]: q_=float(ss(0,1,(DY[i_]-y0)/(DY[i_]-DY[i_+1]))); w=[(i_+1,1-q_),(i_+2,q_)]
        if k_<.02: return s.sp(p)
        b_=sorted(s.sp(p),key=lambda x:-x[1])[:2]; return [(n_,x*(1-k_)) for n_,x in b_]+[('DorsalFin_%d'%n_,x*k_) for n_,x in w]
    s.bone=wd; s.fin([(0,y,zt(y)+.05) for y in ry],[(0,y-1.5-.05*k,zt(y)+h) for k,(y,h) in enumerate(zip(ry,hh))],finp('#241a90','#f04fc0','#ffd86a',11,.06,.40,bands=[(.40,.022,cy),(.70,.018,'#ff9ae0')]),11,4,.07,sc=.20,k=1.15)
    for k,(y,h) in enumerate(zip(ry,hh)): e=1+.3*EVO[0]; s.tubo([(0,y,zt(y)-.1),(0,y-.62*e,zt(y)+h*.52*e),(0,y-(1.65+.05*k)*e,zt(y)+h*1.12*e)],[.17-.006*k,.115-.004*k,.01],ouro,6,6)
    s.bone=s.sp
    # asas laterais
    def asa(n,root,tips,osp,r0=.24):
        root=np.array(root,float); tips=[root+np.array(t) for t in tips]; s.osso(n+'_Right',root,root+(np.array(tips[1])-root)*.5,osp); s.osso(n+'_Left',root*(-1,1,1),(root+(np.array(tips[1])-root)*.5)*(-1,1,1),osp); ra=[root+(0,.42-.22*k,0) for k in range(len(tips))]
        def f():
            s.fin(ra,tips,finp('#2a1a90','#f04fc0','#ffd86a',len(tips)-1,.05,.40,bands=[(.45,.022,cy),(.74,.018,'#ff9ae0')]),len(tips)-1,5,.09,sc=.16,osso=n+'_Right',base=osp,bulge=(0,0,.55),k=1.1)
            e=1+.3*EVO[0]
            for a,b in zip(ra,tips): b=a+(b-a)*e; s.tubo([a,(a+b)/2+(0,0,.60),b+(b-a)*.06],[r0,r0*.62,.012],ouro,6,7,n+'_Right')
        s.both(f)
    asa('Fin',(1.65,4.3,-.7),[(4.6,3.2,1.4),(6.4,1.4,.9),(7.1,-.9,.3),(6.6,-3.0,-.2),(5.2,-4.6,-.5),(3.3,-5.3,-.6),(1.6,-4.6,-.5)],'Spine_03'); asa('Fin2',(.95,-4.4,-.55),[(2.0,.5,.4),(2.9,-.9,.1),(2.8,-2.3,-.2),(1.8,-3.2,-.3),(.8,-2.9,-.3)],'Spine_06',.14)
    # leque da cauda
    tp=[]; e=1+.3*EVO[0]
    for a,l in((-66,5.4),(-46,6.6),(-24,5.4),(0,4.6),(24,5.6),(46,7.0),(66,6.0)): r=math.radians(a); tp.append((0,-11.9-math.cos(r)*l,math.sin(r)*l))
    rt=[(0,-11.9,.26*math.sin(math.radians(a))) for a in(-66,-46,-24,0,24,46,66)]; s.fin(rt,tp,finp('#2a1a90','#f04fc0','#ffd86a',6,.05,.40,bands=[(.42,.022,cy),(.72,.02,'#ff9ae0')]),6,5,.09,sc=.24,k=1.15)
    for a,b in zip(rt,tp): a=np.array(a);b=a+(np.array(b)-a)*1.06*e; s.tubo([a+(0,.4,0),(a+b)/2,b],[.20,.13,.012],ouro,6,6)
    for y,a0 in((-9.6,0),(-10.7,0),(-9.6,pi),(-10.7,pi)): b=np.array(s.P(y,a0)); s.tubo([b*(1,1,.8),b+(0,-.9,.9*np.sign(b[2]))],[.16,.012],ou,6,4)
    # runas: losangos nos flancos e veias
    def lu():
        for k in range(13):
            y=7.2-k*1.42; z=1.62-.085*k; f=1-.045*k; b=np.array(s.P(y,.43*pi)); s.bola(b*np.array((.985,1,1)),(.10,.40*f,.24*f),gl,4,2,glow=1,k=.8)
            for dy,a,q in((-.52,.335,.42),(.50,.335,.42),(0,.545,.5)): b=np.array(s.P(y+dy*f,a*pi)); s.bola(b*np.array((.985,1,.99)),(.07,.40*f*q,.24*f*q),gl,4,2,glow=1,k=.6)
    s.both(lu)
    for k in range(12): y=6.6-k*1.42; b=np.array(s.P(y,pi)); s.bola(b*np.array((1,1,.985)),((.34-.02*k),(.46-.022*k),.08),gl,4,2,glow=1,k=.6)
    s.both(lambda:[s.bola((1.02-.16*k,12.9+.55*k,.96-.17*k),(.07,.17,.09),gl,5,4,'Spine_01',glow=1,k=.6) for k in range(4)])
    return s
