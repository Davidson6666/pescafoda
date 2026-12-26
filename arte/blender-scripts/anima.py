"""Animacao por formula, igual a do jogo (Shared.Modules.FishAnimator). Angulos em radianos no espaco do modelo:
pitch (nariz para cima +), yaw (+ esquerda), roll. Devolve {osso:(pitch,yaw,roll,dx,dy,dz)}"""
import math,re
S,C=math.sin,math.cos
EST={ #         onda: freq amp fase rigidez | peitoral | extras
'sardinha':   dict(f=9.0,a=1.0,fase=3.6,cab=.20,pf=1.0,pa=.25),
'palhaco':    dict(f=6.5,a=.95,fase=2.0,cab=.45,pf=1.7,pa=.60),
'borboleta':  dict(f=4.2,a=.55,fase=1.8,cab=.35,pf=1.3,pa=.45,rolo=.10),
'papagaio':   dict(f=4.6,a=.60,fase=2.2,cab=.25,pf=1.0,pa=.80),
'baiacu':     dict(f=5.0,a=.50,fase=1.8,cab=.10,pf=2.6,pa=.60),
'barracuda':  dict(f=6.0,a=.70,fase=2.6,cab=.10,pf=.6,pa=.12,arranca=1),
'enguia':     dict(f=4.4,a=1.55,fase=6.6,cab=.55,pf=1.2,pa=.35),
'tubarao':    dict(f=3.0,a=.85,fase=2.8,cab=.22,pf=.5,pa=.08),
'fantasma':   dict(f=2.0,a=.80,fase=3.0,cab=.20,pf=.7,pa=.18),
'raia':       dict(f=2.6,a=.80,fase=1.0,cab=0,pf=1,pa=.12),
'imperatriz': dict(f=1.9,a=.95,fase=1.1,cab=0,pf=1,pa=.14),
'polvo':      dict(f=2.4,a=.80,fase=1.1,cab=0,pf=1,pa=0),
'caranguejo': dict(f=4.0,a=.60,fase=0,cab=0,pf=1,pa=0),
'cavalo':     dict(f=2.0,a=.60,fase=1.6,cab=.3,pf=9,pa=.40),
'leviata':    dict(f=1.9,a=.85,fase=4.6,cab=.30,pf=.8,pa=.22,vert=.35)}
#              f   a   fin abre boca bamp caos infla garra curva
ST={'IdleSwim':     dict(f=1.0,a=.16,fin=.55,abre=0,  boca=.02,bamp=.03,caos=0,infla=0,garra=0,curva=0),
'FastSwim':        dict(f=1.9,a=.24,fin=.35,abre=-.25,boca=0,bamp=.02,caos=0,infla=0,garra=.1,curva=0),
'Struggle':        dict(f=2.5,a=.38,fin=1.0,abre=.25,boca=.18,bamp=.22,caos=1,infla=.75,garra=1,curva=0),
'Escape':          dict(f=3.2,a=.30,fin=.25,abre=-.35,boca=.05,bamp=.02,caos=0,infla=.2,garra=0,curva=0),
'Caught':          dict(f=1.7,a=.22,fin=.9,abre=.35,boca=.16,bamp=.16,caos=.5,infla=1,garra=.8,curva=.10),
'ShowcasePose':    dict(f=.75,a=.10,fin=.55,abre=.45,boca=.10,bamp=.05,caos=0,infla=1,garra=.75,curva=.16),
'LegendaryReveal': dict(f=.9,a=.26,fin=.8,abre=.55,boca=.10,bamp=.05,caos=0,infla=1,garra=1,curva=.10),
'MythicReveal':    dict(f=1.0,a=.30,fin=.9,abre=.55,boca=.10,bamp=.06,caos=0,infla=1,garra=1,curva=.08)}
def sm(a,b,x): t=max(0,min(1,(x-a)/(b-a))); return t*t*(3-2*t)
def classe(nomes,pos):
    """prepara a lista: (nome, tipo, ordem 0..1, lado, extra)"""
    corpo=[n for n in nomes if re.match(r'^(Spine_\d+|Tail_\w+)$',n)]
    corpo.sort(key=lambda n:(0 if n.startswith('Spine') else 1, 0 if n=='Tail_Base' else 2 if n=='Tail_Tip' else 1, n)); L=[]
    for n in nomes:
        sd=-1 if n.endswith('Left') or '_Left_' in n else 1; k=None;o=0;x=0
        if n in corpo: k='corpo';o=corpo.index(n)/max(1,len(corpo)-1);x=len(corpo)
        elif n.startswith('Wing'): k='asa';o=int(n[-2:])-1
        elif n.startswith('Veil'): k='veu';o=1 if n.startswith('Veil2') else 0
        elif n.startswith('Fin'): k='fin';o=1 if n.startswith('Fin2') else 0
        elif n=='DorsalFin': k='dorsal'
        elif n=='Jaw': k='boca'
        elif n.startswith('Tent'): _,a,b=n.split('_'); k='tent';o=int(b)-1;x=int(a);sd=(math.atan2(pos[n][0],pos[n][1]))
        elif n.startswith('Leg'): k='perna';o='ABC'.index(n[4]);x=int(n[3])
        elif n.startswith('Paddle'): k='remo'
        elif n.startswith('Arm'): k='braco'
        elif n.startswith('Claw'): k='garra'
        elif n.startswith('Pincer'): k='pinca'
        elif n.startswith('Eye'): k='olho'
        elif n.startswith('Puff'): k='puff';x=n[5:]
        if k: L.append((n,k,o,sd,x))
    return L
def pose_em(L,est,st,T):
    """T em segundos desde o inicio do estado"""
    e=EST[est];q=ST[st]; w=e['f']*q['f']; t=T*w; a=q['a']*e['a']; R={}
    if q['caos']: a*=1+q['caos']*.45*S(T*5.3)*S(T*2.9+1)
    if st=='Caught': a*=.35+.65*math.exp(-T/1.6)
    if e.get('arranca'): a*=.35+1.1*max(0,S(T*(3.1 if st=='Struggle' else 1.5)))**3
    boca=q['boca']+q['bamp']*(.5+.5*S(T*(9 if q['caos'] else 2.2))); torc=0; peito=0
    if st in('LegendaryReveal','MythicReveal'):
        g=sm(.35,.9,T)*(1-sm(2.3,3.0,T)); boca+=.55*g*(1+.10*S(T*38)); peito=.22*g; 
        if st=='MythicReveal': torc=.16*S(T*2.2)*sm(0,.6,T); a*=1+.8*sm(2.4,2.8,T)*(1-sm(3.1,3.9,T))
    raia=est in('raia','imperatriz')
    for n,k,o,sd,x in L:
        p=y=r=dx=dy=dz=0
        if k=='corpo':
            if est=='polvo': p=.10*S(t+o)*(.4+q['a']*3); y=.05*S(t*.6)
            elif est=='caranguejo': r=.05*S(t); p=.04*S(t*.5)+q['garra']*.10
            elif est=='cavalo': p=a*.5*S(t-o*e['fase'])*(.4+o)+(.10 if q['caos'] else 0)*S(T*11-o*2); y=a*.35*S(t*.7-o)
            elif raia:
                if n.startswith('Tail'): y=a*.55*S(t*.7-o*3.2); p=a*.35*S(t-o*3)
                else: p=a*.22*S(t+1.2-o)
            else:
                N=x; y=a*S(t-o*e['fase'])*(e['cab']+(1.25-e['cab'])*o**1.3)*(1.35*6/(N+2)); y+=q['curva']*C(o*3.4)*(6/N)*.9; r=e.get('rolo',0)*S(T*1.1)*(o==0)+torc*S(o*3.1+T)
                if e.get('vert'): p=e['vert']*a*S(t*.8-o*3.4+.8)*(6/(N+2))
                if o==0: p+=peito
                elif o<.3: p-=peito*.35
        elif k=='boca': p=-boca*(1.0 if est in('leviata','fantasma','tubarao','enguia','barracuda') else .8)
        elif k=='asa': r=-sd*((a*1.9+.02)*S(t-o*.95)*(.55+.32*o)+.05*q['abre']); p=a*.55*C(t-o*.95)*(.4+.3*o)
        elif k=='veu': p=a*.9*S(t-1.6-o*1.1)-.05; y=sd*(.05+a*.4*S(t*.8-o)); r=sd*a*.4*S(t*.9-o)
        elif k=='fin': 
            u=t*e['pf']+(0 if est!='papagaio' else 0)+o*1.4; m=e['pa']*q['fin']; r=-sd*(m*S(u)+q['abre']*.42); y=sd*m*.8*C(u); p=m*.35*C(u+.6)
        elif k=='dorsal':
            if est=='cavalo': y=.30*S(T*34)*(.5+q['fin']); 
            else: y=-a*.45*S(t-1.8); p=-.14*q['abre']+.02*S(T*2)
        elif k=='tent':
            u=t*.9-o*.85+x*1.9; cu=(a*1.15+.05)*S(u); lat=(a*.7+.03)*C(u*.8+x); f=0
            if st in('FastSwim','Escape'): f=-.42 if o<2 else .10
            elif st in('ShowcasePose','LegendaryReveal','MythicReveal'): f=.12-.02*o
            elif q['caos']: f=.20*S(T*3+x*2.4)
            cu+=f; p=cu*C(sd); r=-cu*S(sd)*-1*-1; y=lat   # eixo tangente ao braco
        elif k=='perna':
            u=t*1.6+x*2.1+(0 if sd>0 else math.pi); lf=max(0,S(u)); am=q['a']*2.0
            if o==0: r=-sd*am*.55*lf; y=am*.45*C(u)*1
            elif o==1: r=sd*am*.40*lf
            else: r=sd*am*.30*lf
        elif k=='remo': p=.25*S(t*2)*(.3+q['a']*2); y=sd*.2*C(t*2)
        elif k=='braco': g=q['garra']; p=.55*g+.05*S(t); y=sd*(.18*g+.05*S(t*.7)); r=-sd*.25*g
        elif k=='garra': g=q['garra']; p=.35*g+(.12*S(T*7+sd) if q['caos'] else .03*S(t)); y=-sd*.10*g
        elif k=='pinca': y=sd*(.10+.22*(.5+.5*S(T*(8 if q['caos'] else 1.7)+sd))*(.5+q['garra']))
        elif k=='olho': p=.10*S(T*1.3+sd); y=.12*S(T*.9+sd*.4)
        elif k=='puff':
            g=q['infla']+.05*S(T*3); d={'Up':(0,0,1),'Down':(0,0,-1),'Right':(1,0,0),'Left':(-1,0,0)}[x]; dx,dy,dz=[v*g*.105 for v in d]
        R[n]=(p,y,r,dx,dy,dz)
    return R
def aplica(ao,R,L):
    from sk import pose
    d=math.degrees; pose(ao,{n:(d(p),d(r),d(y),dx*L,dy*L,dz*L) for n,(p,y,r,dx,dy,dz) in R.items()})
