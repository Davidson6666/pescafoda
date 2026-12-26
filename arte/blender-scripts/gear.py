from lib import *
from vila import hull
def rods():
    """varas com 3 ossos (Base/Mid/Tip) + carretilha separada. Eixo da vara = +Z, punho na origem. 9 studs"""
    O={}; from fish import skin
    H=8.6
    def mk(name,blank,grip,reelc,ringc,extra=None,glowf=None,r0=.13,seg=6,knots=None):
        b=MB(); bn={'Rod_Base':((0,0,-1.1),(0,0,2.6),None),'Rod_Mid':((0,0,2.6),(0,0,5.6),'Rod_Base'),'Rod_Tip':((0,0,5.6),(0,0,H),'Rod_Mid')}
        def wt(p,w):
            z=w.z
            if z<2: return [('Rod_Base',1)]
            if z<4.1: k=(z-2)/2.1; return [('Rod_Base',1-k),('Rod_Mid',k)]
            if z<6.2: k=(z-4.1)/2.1; return [('Rod_Mid',1-k),('Rod_Tip',k)]
            return [('Rod_Tip',1)]
        b.bone=wt; K=13; b.tube([(0,0,-.4+(H+.4)*k/K) for k in range(K+1)],[r0*(1-.80*k/K) for k in range(K+1)],blank if isinstance(blank,str) else blank[0],seg,colf=None if isinstance(blank,str) else (lambda i:blank[(i//seg)%len(blank)]))
        b.lathe([(.12,-1.2),(.2,-1.12),(.21,-.8),(.165,-.55),(.18,0),(.165,.55),(.2,.75),(.12,.85)],grip,9); b.lathe([(.21,-1.15),(.235,-1.1),(.235,-.95),(.21,-.9)],ringc,9); b.lathe([(.18,.72),(.21,.75),(.21,.9),(.14,.95)],ringc,9)
        for k,z in enumerate((2.3,3.9,5.3,6.5,7.5,H)): 
            q=.17-.018*k; y=.17+.05-.02*k+q*.6; b.tube([(q*math.cos(a),y+q*math.sin(a),z) for a in[i*math.pi/4 for i in range(9)]],.028,ringc,4,(False,False)); b.tube([(0,.03,z-.1),(0,y-q,z)],.03,ringc,4)
        if knots: 
            for k in range(1,7): z=k*1.15; b.lathe([(r0*(1-.8*z/H)+.005,z-.05),(r0*(1-.8*z/H)+.045,z),(r0*(1-.8*z/H)+.005,z+.05)],knots,seg)
        if extra: extra(b,wt)
        ao,o=skin(b,name,bn,40); out=[(ao,o)]
        r=MB(); c=(0,.42,1.25); r.m=T(*c); r.box((0,-.22,0),(.14,.3,.5),'metalD',None,.03); r.cyl((-.2,0,0),(.2,0,0),.30,reelc,n=12,ch=.04); r.cyl((-.24,0,0),(-.2,0,0),.2,ringc,n=10); r.cyl((.2,0,0),(.25,0,0),.24,ringc,n=10); r.cyl((-.12,0,0),(.12,0,0),.305,'white',n=12); r.tube([(.25,0,0),(.42,0,0),(.42,.3,0)],.04,'metalD',5); r.ball((.52,.3,0),(.11,.075,.075),grip,7,5)
        ro=r.obj(name+'_Reel',35); ro['pivot']=list(c); g=None
        if glowf: gm=MB(); glowf(gm); g=gm.obj(name+'_Glow',50)
        O[name]=(ao,o,ro,g)
    mk('Rod_Bamboo',('lime','woodL','woodL'),'rope','wood','woodD',knots='woodD')
    mk('Rod_Fiberglass',('turq','turq','turq','coral'),'white','coral','metal')
    def misty(b,wt): b.tube([(0,.1,2.0),(0,.6,2.35),(0,.85,2.15)],[.05,.05,.03],'metalD',5); b.lathe([(.05,2.12),(.2,2.0),(.2,1.95)],'metalD',7,c=(0,.85,0)); b.lathe([(.2,1.5),(.14,1.42)],'metalD',7,c=(0,.85,0)); 
    mk('Rod_Misty','woodD','plum','plum','brass',misty,lambda g:(g.lathe([(.12,1.5),(.17,1.72),(.12,1.95)],'neonP',7,c=(0,.85,0)),))
    def ice(b,wt):
        for k in range(7): a=k*2.4; z=1.0+k*.28; b.cyl((math.cos(a)*.1,math.sin(a)*.1-.02,z),(math.cos(a)*.34,math.sin(a)*.34-.02,z+.45),.085,'ice',.01,5)
        for k in range(4): z=3+k*1.3; b.cyl((0,-.05,z),(0,-.26,z+.35),.06,'ice',.005,5)
    mk('Rod_Glacial',('silver','iceD'),'iceD','ice','metal',ice,lambda g:g.ball((0,0,-1.28),(.17,.17,.2),'neonC',6,5))
    def vol(b,wt):
        for k in range(6): a=k*2.1; z=1.05+k*.33; b.cyl((math.cos(a)*.1,math.sin(a)*.1,z),(math.cos(a)*.36,math.sin(a)*.36,z+.1),.13,'obsid',.02,4)
        for k in range(3): z=3.2+k*1.4; b.cyl((0,-.04,z),(0,-.28,z+.18),.09,'obsid',.01,4)
    mk('Rod_Volcanic',('obsid','metalD'),'obsid','obsid','rust',vol,lambda g:[g.lathe([(.155-.018*k,1.7+k*.0+k*.75),(.185-.018*k,1.75+k*.75),(.155-.018*k,1.85+k*.75)],'lava',7) for k in range(3)],r0=.15)
    def aby(b,wt): b.box((0,.0,1.9),(.34,.34,.5),'navy',None,.08); b.tube([(-.14,0,2.1),(-.4,.1,2.5)],.03,'metal',4); b.lathe([(.04,2.45),(.2,2.6),(.21,2.66),(.05,2.52)],'white',8,c=(-.4,.1,0)); b.tube([(.1,.12,.9),(.24,.2,1.4),(.1,.12,2.2)],.035,'neonP',4)
    mk('Rod_Abyssal',('abyss','navy','abyss'),'navy','navy','purple',aby,lambda g:[g.box((0,.18,1.9),(.24,.03,.32),'neonC',None,.01)]+[g.lathe([(.12-.016*k,2.7+k*1.1),(.15-.016*k,2.76+k*1.1),(.12-.016*k,2.82+k*1.1)],'neonP' if k%2 else 'neonC',7) for k in range(5)]+[g.ball((0,0,-1.26),.14,'neonP',7,5)],r0=.15)
    return O
def baits():
    """iscas ~1.6 stud (loja); pendem de HookAttachment = origem (anzol passa por ela)"""
    O={}
    def hook(b): b.tube([(0,0,.35),(0,0,-.55),(0,.12,-.82),(0,.36,-.88),(0,.52,-.7),(0,.5,-.48)],[.04]*5+[.008],'metal',5); b.tube([(.08*math.cos(a),0,.42+.08*math.sin(a)) for a in[i*math.pi/3 for i in range(7)]],.025,'metal',4,(False,False))
    def A(n,b,g=None): O[n]=b.obj(n,50); O[n+'_Glow']=g.obj(n+'_Glow',50) if g else None
    b=MB();hook(b); P=[V((.32*math.sin(k*.95),.1+.16*math.cos(k*.8),.18-k*.17)) for k in range(9)]; b.tube(P,[.07,.12,.135,.14,.16,.14,.13,.11,.05],'pink',8,colf=lambda i:'skinP' if (i//8) in(3,4) else 'pink'); b.ball(P[0]+V((.05,.06,.02)),.035,'eye',5,4); A('Bait_Worm',b)
    b=MB();hook(b); P=[(0,.42,.42),(0,.12,.40),(0,-.18,.2),(0,-.32,-.1),(0,-.26,-.42),(0,-.02,-.62)]; b.tube(P,[.1,.21,.25,.22,.16,.09],'skinP',9,colf=lambda i:'coral' if (i//9)%2 else 'skinP'); 
    for s in(-1,0,1): b.leaf([(0,-.02,-.62),(s*.13,.14,-.74),(s*.24,.32,-.78)],[.04,.1,.02],'coral',fold=.1)
    for s in(-1,1): b.ball((s*.13,.33,.52),.055,'eye',6,4); b.tube([(s*.05,.5,.45),(s*.2,.75,.75),(s*.3,.6,1.15)],[.025,.018,.006],'coral',4); [b.tube([(s*.1,.1-k*.16,.18-k*.13),(s*.2,.28-k*.12,-.02-k*.13)],[.03,.01],'coral',4) for k in range(3)]
    A('Bait_Shrimp',b)
    b=MB();hook(b); b.ball((0,-.02,-.12),(.42,.42,.46),'orange',12,8); b.ball((.12,-.12,.05),(.36,.36,.36),'magenta',10,7)
    for k in range(5): a=k*1.256; b.leaf([(0,0,.3),(math.cos(a)*.22,math.sin(a)*.22,.52),(math.cos(a)*.5,math.sin(a)*.5,.5)],[.04,.12,.01],'leaf',fold=.25)
    for k in range(10): a=k*2.4;h=-1+k*.19; b.ball((math.cos(a)*.41*math.cos(h),math.sin(a)*.41*math.cos(h)-.02,-.12+.45*math.sin(h)),(.035,.035,.045),'yellow',5,4)
    A('Bait_TropicalFruit',b)
    b,g=MB(),MB();hook(b); P=[(0,.35,.25),(0,.12,.3),(0,-.12,.15),(0,-.22,-.12),(0,-.12,-.4)]
    for k,p in enumerate(P): (g if k%2 else b).ball(p,[.17,.21,.23,.2,.14][k],'neonG' if k%2 else 'teal',9,6)
    for s in(-1,1): b.ball((s*.1,.48,.3),.055,'eye',6,4); b.tube([(s*.06,.45,.4),(s*.14,.6,.62)],[.02,.015],'teal',4); g.ball((s*.14,.6,.64),.05,'neonG',6,4)
    A('Bait_GlowLarva',b,g)
    b=MB();hook(b); b.ball((0,0,-.1),(.3,.12,.16),'fishB',9,6); b.prism([(-.28,-.1),(-.5,.06),(-.5,-.26)],.05,'blue'); b.ball((.19,.1,-.06),.035,'eye',5,4); O['Bait_Frozen']=b.obj('Bait_Frozen',50); i=MB(); i.box((0,0,-.1),(1.1,.75,.8),'ice',rot(0,8,0),.14); i.cyl((.3,0,.25),(.42,0,.62),.13,'ice',.01,5); i.cyl((-.3,.05,.25),(-.36,.05,.5),.11,'ice',.01,5); O['Bait_Frozen_Glow']=i.obj('Bait_Frozen_Ice',30)
    b,g=MB(),MB();hook(b); g.ball((0,0,-.12),(.29,.29,.33),'lava',8,6)
    for k in range(9): a=k*2.4;h=-1.1+k*.275; d=V((math.cos(a)*math.cos(h),math.sin(a)*math.cos(h),math.sin(h))); b.ball(d*.3+V((0,0,-.12)),(.19,.19,.17),'obsid',5,4,jit=.6,seed=k)
    b.cyl((0,-.1,.2),(0,-.22,.62),.1,'obsid',.01,5); A('Bait_Ember',b,g)
    b,g=MB(),MB();hook(b); b.ball((0,0,.02),(.38,.38,.28),'purple',12,7,flatb=-.35); g.lathe([(.36,-.06),(.40,-.02),(.36,.03)],'neonC',12); g.ball((0,0,.12),(.2,.2,.2),'neonP',8,6)
    for k in range(7): a=k*.9;d=V((math.cos(a),math.sin(a),0))*.25; (g if k%2 else b).tube([d+V((0,0,-.06)),d*1.25+V((.06*math.sin(k),0,-.4)),d*.9+V((0,.06*math.cos(k),-.75)),d*1.2+V((0,0,-1.05))],[.05,.045,.035,.01],'neonP' if k%2 else 'magenta',5)
    A('Bait_Abyssal',b,g)
    return {k:v for k,v in O.items() if v}
def landmarks():
    O={}
    def A(n,b,ang=30): O[n]=b.obj(n,ang)
    # naufrágio (duas metades)
    b=MB(); b.m=rot(0,24,0)@rot(-14,0,0); hull(b,T(0,10,0),34,13,9,'woodD','wood',12,.9,1.6,2.6); 
    for k in range(9): b.box((0,-4+k*3,6.4),(11.4 if k<5 else 11.4-(k-4)*1.9,2.7,.4),'plank',rot(0,0,random.Random(k).uniform(-4,4)),.08,'x')
    for s in(-1,1): 
        for k in range(5): b.box((s*6.5,-3+k*4.4,5.2),(.5,1.6,1.6),'gold',None,.12); 
    b.tube([(0,10,4),(0,8,26)],[.95,.6],'wood',9); b.tube([(-8,8.6,20),(8,8.6,20.6)],.35,'wood',7); b.prism([(-7.4,19.8),(7.4,20.4),(6,12),(3,14.4),(.4,10.6),(-3,13),(-6.4,10.8)],.2,'cream',c=(0,8.9,0)); b.tube([(0,28,10),(0,37,14)],[.6,.25],'gold',7); b.ball((0,28.4,8.6),(1.1,1.5,1.9),'gold',9,7)
    b.lathe([(1.9,25),(2.2,25.2),(2.2,27),(1.9,27.1)],'woodD',10,c=(0,8.3,0)); A('Naufragio_Proa',b)
    b=MB(); b.m=rot(0,-32,0)@rot(9,0,0); hull(b,T(0,0,0),24,13.5,9.5,'woodD','wood',8,1.0,0,.2); b.box((0,-9,11.5),(12.6,6.5,6.4),'wood',None,.3); b.box((0,-9,15),(13.4,7.4,.7),'gold',None,.15)
    for x in(-4,0,4): b.box((x,-12.4,11.6),(2.4,.3,2.8),'gold',None,.08); b.box((x,-12.55,11.6),(1.7,.2,2.1),'neonY',None,.03,t=(.2,.5))
    for s in(-1,1): b.lathe([(.7,15.2),(.9,16),(.5,17.6)],'brass',7,c=(s*5.6,-11.4,0))
    for k in range(5): b.box((0,-3+k*3,7),(11.6,2.6,.4),'plank',rot(0,k*2-4,k*3-6),.08,'x')
    b.tube([(-6.7,11,2),(-6.9,13,8)],.4,'woodD',6);b.tube([(6.7,11,2),(6.9,13.6,7)],.4,'woodD',6);b.tube([(-4.6,11,0),(-4.8,14,3)],.4,'woodD',6); A('Naufragio_Popa',b)
    b=MB(); b.box((0,0,1),(4,2.6,2),'wood',None,.15); o=b.m; b.m=T(0,-1.2,2.05)@rot(-52,0,0); b.box((0,1.3,.5),(4,2.6,1.1),'wood',None,.3); [b.box((x,1.3,.5),(.4,2.75,1.25),'gold',None,.1) for x in(-1.6,0,1.6)]; b.m=o
    for x in(-1.6,1.6): b.box((x,0,1),(.4,2.75,2.1),'gold',None,.1)
    R=random.Random(2)
    for k in range(40): b.cyl((R.uniform(-1.7,1.7),R.uniform(-1.1,1.1),2.0+R.uniform(-.1,.4)),(R.uniform(-1.7,1.7),R.uniform(-1.1,1.1),2.1+R.uniform(0,.4)),.01,'gold',n=3) if False else b.lathe([(.27,0),(.27,.09)],'gold',7,c=(R.uniform(-1.6,1.6),R.uniform(-1,1),2.0+R.uniform(-.05,.35)))
    for k,c in enumerate(['neonC','pink','neonP']): b.ball((-1+k,.2*k,2.45),.27,c,6,4)
    A('BauTesouro',b)
    # menires do santuário
    for i in range(3):
        b=MB(); h=[17,22,14][i]; b.loft([[V((x*w,y*w*.7,z)) for x,y in[(1,.6),(.7,1),(-.7,1),(-1,.6),(-1,-.6),(-.7,-1),(.7,-1),(1,-.6)]] for w,z in[(3.4,-6),(3.1,1),(2.8,h*.5),(2.4,h*.86),(1.5,h)]],'stoneD'); b.v=[p+V((mn.noise(p*.3),mn.noise(p*.3+V((5,5,5))),0))*.7 for p in b.v]
        b.ball((0,0,h-.4),(2.0,1.6,.9),'moss',9,5,jit=.4,seed=i); A('Menir_%s'%'ABC'[i],b,26)
        g=MB(); z0=h*.5; S=[(0,1.8),(1.7,.1),(.45,-.3),(0,-1.9),(-.45,-.3),(-1.7,.1)] if i!=1 else [(0,1.6),(1.3,.5),(1.0,-1.1),(-1.0,-1.1),(-1.3,.5)]
        g.prism([(x*.75,z*.9+z0) for x,z in S],.3,'neonP',c=(0,2.05,0)); O['Menir_%s_Luz'%'ABC'[i]]=g.obj('Menir_%s_Luz'%'ABC'[i],30)
    # horizonte
    b=MB()
    for k,(x,y,s,h) in enumerate([(0,0,130,210),(-170,40,90,130),(150,-30,105,150),(270,30,60,80),(-280,-10,55,70)]): b.ball((x,y,-10),(s,s*.8,h),'ice',9,6,jit=.9,seed=k+3,flatb=-.2)
    A('Horizonte_Glacial',b,18)
    b,g=MB(),MB(); b.lathe([(330,-20),(250,40),(170,120),(110,210),(74,285),(60,300),(46,284),(30,262)],'obsid',16); b.v=[p+V((mn.noise(p*.012),mn.noise(p*.012+V((9,0,0))),0))*46 for p in b.v]; g.lathe([(50,268),(2,274)],'lava',14)
    for k in range(5): a=[.4,1.5,2.6,4,5.3][k]; P=[(math.cos(a+j*.05)*r,math.sin(a+j*.05)*r,z) for j,(r,z) in enumerate([(56,297),(84,282),(122,208),(184,118),(262,42)])]; g.tube(P,[7,9,10,9,4],'lava',5)
    b.ball((-230,40,20),(150,90,110),'obsid',9,6,jit=.8,seed=4,flatb=-.2); A('Horizonte_Vulcao',b,24); O['Horizonte_Vulcao_Luz']=g.obj('Horizonte_Vulcao_Luz',30)
    b=MB(); R=random.Random(5)
    for k,(x,y,h) in enumerate([(0,0,190),(-130,30,140),(125,-20,155),(230,20,110),(-240,-10,105)]):
        b.tube([(x,y,h*.22),(x+6,y,h*.55),(x-4,y,h*.82)],[h*.075,h*.055,h*.05],'olive',8)
        for j in range(8): a=j*.785; b.tube([(x,y,h*.34),(x+math.cos(a)*h*.17,y+math.sin(a)*h*.17,h*.2),(x+math.cos(a)*h*.28,y+math.sin(a)*h*.28,-15)],[h*.035,h*.028,h*.018],'olive',5)
        for j in range(5): a=j*1.256; b.ball((x+math.cos(a)*h*.26*(j>0),y+math.sin(a)*h*.22*(j>0),h*(.95 if j==0 else .82)),(h*.27,h*.24,h*.14),'greenD',9,6,jit=.4,seed=j+k)
    A('Horizonte_Mangue',b,30)
    # gaivota: corpo + 2 asas
    b=MB(); b.ball((0,0,0),(.32,.8,.32),'white',9,6); b.ball((0,.72,.22),(.22,.26,.22),'white',8,6); b.cyl((0,.92,.2),(0,1.25,.13),.07,'orange',.02,5); b.prism([(-.7,-.25),(-.7,.25),(-1.3,.36),(-1.3,-.36)] and [(-.25,-.6),(.25,-.6),(.36,-1.25),(-.36,-1.25)],.07,'white',ax='z')
    for s in(-1,1): b.ball((s*.17,.82,.28),.04,'eye',5,4)
    A('Gaivota_Corpo',b,50)
    for s,n in((-1,'E'),(1,'D')): b=MB(); b.leaf([(s*.2,.1,.1),(s*1.1,.22,.25),(s*2.0,.0,.12),(s*2.6,-.3,.0)],[.34,.36,.26,.04],'white',fold=.05,t=(1,.2)); O['Gaivota_Asa'+n]=b.obj('Gaivota_Asa'+n,60); 
    b=MB(); f=[(.5,0),(.3,.1),(0,.13),(-.3,.05),(-.5,.17),(-.44,0),(-.5,-.17),(-.3,-.05),(0,-.13),(.3,-.1)]
    b.prism([(y,x) for x,y in f],.03,'navy',ax='z'); A('Sombra_Peixe',b)
    return O
if __name__=='__main__':
    reset(); R=rods(); L=[[o,ro]+([g] if g else []) for ao,o,ro,g in R.values()]
    Bt=baits(); LL=landmarks(); 
    for o in list(Bt.values())+list(LL.values())+[x for l in L for x in l if x.name not in bpy.context.scene.objects]: bpy.context.scene.collection.objects.link(o)
    sheet(L+[[o]+([Bt[n+'_Glow']] if n+'_Glow' in Bt else []) for n,o in Bt.items() if not n.endswith('_Glow')],'/root/art/out/gear.png',6,(1900,1050),samples=16,el=10)
    sheet([[o]+([LL[n+'_Luz']] if n+'_Luz' in LL else []) for n,o in LL.items() if not n.endswith('_Luz')],'/root/art/out/land.png',5,(1800,1100),samples=14,el=16)
    print({n:tris(o) for n,o in {**Bt,**LL}.items()})
