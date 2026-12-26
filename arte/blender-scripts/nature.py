from lib import *
def palm(seed,H=26,lean=5,nl=9,LL=11,r=.95,coco=True,trunkseg=9):
    """retorna (tronco, folhas) - mesma origem na base"""
    R=random.Random(seed); a=R.uniform(0,6.28); b=MB(); pts=[];rad=[]
    for i in range(trunkseg+1):
        t=i/trunkseg; k=lean*(t**1.7); pts.append((math.cos(a)*k,math.sin(a)*k,H*t-1.2*(1-t))); rad.append(r*(1.45 if i==0 else lerp(1.08,.62,t))*(1 if i%2 else 1.13))
    # anéis do tronco: degraus
    P=[];Q=[]
    for i in range(trunkseg):
        p,q=V(pts[i]),V(pts[i+1]); P+=[p,p.lerp(q,.88)]; Q+=[rad[i]*1.0,lerp(rad[i],rad[i+1],.9)*1.16]
    P.append(V(pts[-1]));Q.append(rad[-1]*.9)
    b.tube(P,Q,'trunk',n=8)
    top=V(pts[-1]); d=(V(pts[-1])-V(pts[-2])).normalized()
    b.ball(top+d*.2,(r*1.0,r*1.0,r*.9),'leaf',8,5)
    if coco:
        for i in range(R.randint(3,5)):
            q=R.uniform(0,6.28); b.ball(top+V((math.cos(q)*r*1.05,math.sin(q)*r*1.05,-r*.75)),r*.62,'coconut',8,6)
    lf=MB()
    for i in range(nl):
        q=2*math.pi*i/nl+R.uniform(-.2,.2); up=R.uniform(.18,.62) if i%2 else R.uniform(-.12,.25); L=LL*R.uniform(.85,1.1)
        dr=V((math.cos(q),math.sin(q),0)); P=[];n=7
        for k in range(n+1):
            t=k/n; P.append(top+V((0,0,.35))+dr*(L*(t-.12*t*t))+V((0,0,L*(up*t*1.5-1.02*t*t*(.55+up*.75)))))
        w=[L*.03]+[L*.155*math.sin(math.pi*min(1,.16+t*.84))**.7 for t in[k/n for k in range(1,n)]]+[.03]
        # folha serrilhada: segmentos alternados
        W=[];PP=[]
        for k in range(n+1):
            PP.append(P[k]);W.append(w[k])
            if 0<k<n: PP.append(P[k].lerp(P[k+1],.12));W.append(w[k]*.62)
        lf.leaf(PP,W,'leaf',fold=.42,t=(.12,1))
    return b,lf,top
def rock(seed,s,col='stone',moss=False,ang=28,nu=11,nv=7,jit=.75):
    b=MB(); b.ball((0,0,s[2]*.35),s,col,nu,nv,jit=jit,seed=seed,flatb=-.55)
    if moss: b.ball((0,0,s[2]*.42),(s[0]*.97,s[1]*.97,s[2]*.99),(lambda i:'moss'),nu,nv,jit=jit,seed=seed,flatb=.38,t=(.2,1))
    return b
def nature():
    O={}
    def A(n,b,ang=38,mat=None): O[n]=b.obj(n,ang,mat)
    for n,sd,H,ln,nl,LL,r in[('PalmaAlta_A',1,27,3,10,12,.95),('PalmaAlta_B',2,33,7,11,13,1.0),('PalmaAlta_C',5,23,9,9,12,.95),('PalmaInclinada',8,20,17,10,12,.95),('PalmaPequena_A',11,11,2,8,8,.7),('PalmaPequena_B',14,8,3,9,7.5,.65)]:
        b,l,top=palm(sd,H,ln,nl,LL,r,coco=H>10); A(n+'_Tronco',b,30); A(n+'_Folhas',l,60); O[n+'_Folhas']['pair']=n+'_Tronco'; O[n+'_Folhas']['top']=tuple(top)
    # coqueiro caído
    b=MB(); b.m=T(0,0,1)@rot(0,86,0); t,_,_=palm(21,18,2,1,1,.95,coco=False); b.v=[b.m@p for p in t.v];b.f=t.f;b.uv=t.uv;b.w=t.w
    b.m=T(0,0,.6); 
    for i in range(6): q=i*1.05; b.tube([(0,0,.5),(-1.2,math.cos(q)*1.2,.5+math.sin(q)*1.1),(-2.2,math.cos(q)*2,.5+math.sin(q)*1.7)],[.3,.2,.05],'woodD',5)
    A('CoqueiroCaido',b,30)
    R=random.Random(4)
    for n,c,sz in[('Arbusto_A','green',1),('Arbusto_B','leaf',1.25)]:
        b=MB()
        for i in range(5): q=i*1.3; b.ball((math.cos(q)*1.6*sz*(i>0),math.sin(q)*1.5*sz*(i>0),1.1*sz*(1.35 if i==0 else R.uniform(.7,1))),R.uniform(1.25,1.75)*sz,c,9,6,jit=.5,seed=i+sz*9)
        if n=='Arbusto_B':
            for i in range(9): q=R.uniform(0,6.28);h=R.uniform(.3,1.2);b.ball((math.cos(q)*2.4*math.cos(h),math.sin(q)*2.4*math.cos(h),1.5+2.0*math.sin(h)),.3,'pink',6,4)
        A(n,b,50)
    b=MB()
    for i in range(16):
        q=R.uniform(0,6.28);d=R.uniform(0,1.1);h=R.uniform(1.4,3);o=V((math.cos(q)*d,math.sin(q)*d,-.1));k=V((math.cos(q),math.sin(q),0))
        b.leaf([o,o+k*h*.12+V((0,0,h*.55)),o+k*h*.45+V((0,0,h))],[.13,.12,.01],'lime',fold=.3)
    A('CapimCosteiro',b,60)
    b=MB()
    for i in range(11):
        q=2*math.pi*i/11;h=R.uniform(.35,.75);k=V((math.cos(q),math.sin(q),0));L=R.uniform(3,4.2)
        b.leaf([(0,0,0),k*L*.35+V((0,0,L*h*.7)),k*L*.75+V((0,0,L*h*.8)),k*L+V((0,0,L*h*.45))],[.2,.62,.5,.02],'greenD' if i%2 else 'leaf',fold=.35)
    A('PlantaTropical',b,60)
    for n,cc in[('Flores_A',('pink','yellow','white')),('Flores_B',('orange','purple','coral'))]:
        b=MB()
        for i in range(9):
            q=R.uniform(0,6.28);d=R.uniform(.1,1.6);h=R.uniform(.7,1.5);p=V((math.cos(q)*d,math.sin(q)*d,0));tp=p+V((0,0,h));b.tube([p,tp],[.06,.05],'greenD',4)
            c=cc[i%3]
            for k in range(5): a=k*1.2566; dd=V((math.cos(a),math.sin(a),.35)); b.leaf([tp,tp+dd*.25,tp+dd*.48],[.05,.2,.03],c,fold=.1)
            b.ball(tp+V((0,0,.07)),.11,'neonY' if c!='yellow' else 'orange',6,4)
        for i in range(8): a=i*.8; k=V((math.cos(a),math.sin(a),0)); b.leaf([k*.3,k*1+V((0,0,.5)),k*1.8+V((0,0,.2))],[.1,.3,.02],'green',fold=.3)
        A(n,b,60)
    b=MB()
    for i in range(7):
        q=i*.9+R.uniform(-.2,.2);L=R.uniform(3,5);k=V((math.cos(q),math.sin(q),0));s2=V((-k.y,k.x,0))*R.uniform(-1,1)
        b.tube([(0,0,1.6),k*L*.35+V((0,0,1.5)),k*L*.7+s2*.5+V((0,0,.5)),k*L+s2+V((0,0,-.5))],[.55,.42,.3,.1],'wood',6)
    A('Raizes',b)
    for i,(sz) in enumerate([(2.2,1.8,1.5),(3.6,2.8,2.4),(1.4,1.6,1.1)]): A('PedraMusgo_%s'%'ABC'[i],rock(i+2,sz,'stone',True),26)
    for i,(sz) in enumerate([(9,7,9),(14,10,13),(7,8,17)]): A('Rochedo_%s'%'ABC'[i],rock(i+11,sz,'stoneD' if i==2 else 'stone',i<2,nu=14,nv=9,jit=.95),24)
    b=MB(); b.tube([(-13,0,-6),(-13.5,0,6),(-9,0,16),(0,0,20),(9,.6,15.5),(12.5,0,6),(13,0,-6)],[6,5,4.4,3.6,4.2,4.8,6.4],'stoneD',9,sq=.85)
    b.v=[p+V((mn.noise(p*.16),mn.noise(p*.16+V((9,0,0))),mn.noise(p*.16+V((0,9,0)))))*2.6 for p in b.v]
    b.ball((0,0,22.4),(8.5,4,2.2),'moss',12,6,jit=.5,seed=3); A('ArcoRocha',b,24)
    # corais
    def branch(b,p,d,L,r,n,col):
        q=p+d*L; b.tube([p,p.lerp(q,.5)+V((R.uniform(-.1,.1),)*3),q],[r,r*.85,r*.72],col,6); 
        if n==0: b.ball(q,r*.85,col,6,4,t=(.8,1)); return
        for i in range(2 if n<2 else 3):
            nd=(d+V((R.uniform(-.75,.75),R.uniform(-.75,.75),R.uniform(-.05,.45)))).normalized(); branch(b,q,nd,L*.8,r*.75,n-1,col)
    for n,c in[('CoralGalho_A','coral'),('CoralGalho_B','purple')]:
        b=MB()
        for i in range(4): a=i*1.57; branch(b,V((math.cos(a)*.4,math.sin(a)*.4,-.3)),V((math.cos(a)*.5,math.sin(a)*.5,1)).normalized(),1.3,.32,2,c)
        A(n,b,60)
    b=MB(); b.ball((0,0,.8),(2.3,2.1,1.7),'yellow',16,9,jit=.25,seed=3,flatb=-.5)
    for i in range(26):
        q=i*2.4;h=math.asin(min(1,.12+i/27)); b.ball((2.12*math.cos(q)*math.cos(h),1.95*math.sin(q)*math.cos(h),.8+1.58*math.sin(h)),(.36,.36,.26),'orange' if i%2 else 'yellow',6,4,t=(.3,1))
    A('CoralCerebro',b,50)
    b=MB()
    for i in range(9):
        q=i*.7;d=.35+.13*i;h=R.uniform(1.6,3.6);r=R.uniform(.35,.6); b.lathe([(r*.7,-.3),(r*.85,h*.5),(r*1.15,h),(r*.8,h),(r*.55,h*.72)],'magenta' if i%3 else 'pink',9,c=(math.cos(q)*d,math.sin(q)*d,0),cap=(True,True))
    A('CoralTubo',b,45)
    b=MB(); 
    for k,(h,r) in enumerate([(1.2,2.7),(2.1,2.0),(2.8,1.25)]): b.lathe([(.3,h-.5),(r*.7,h-.15),(r,h),(r*.95,h+.16),(r*.3,h+.08)],'teal' if k%2 else 'turq',12,c=(k*.5-.5,k*.3,0))
    b.tube([(-.4,0,-.4),(0,0,3)],[.55,.4],'teal',7); A('CoralMesa',b,40)
    b=MB()
    for k in range(2):
        b.m=rot(0,0,k*70-35)@T(0,k*.5,0); n=11; L=[(0,-.3)]+[(3.1*math.sin(a)*(1+.09*math.sin(a*9)),2.0+2.1*math.cos(a)*(1+.09*math.cos(a*11))) for a in [-2.2+4.4*i/n for i in range(n+1)]]
        b.prism(L,.16,'red' if k else 'orange',t=(0,1)); 
        for i in range(6): a=-1.5+i*.6; b.tube([(0,0,0),(1.4*math.sin(a),0,1.6+.9*math.cos(a)),(2.8*math.sin(a),0,2+1.8*math.cos(a))],[.2,.15,.08],'coral',5)
    A('CoralLeque',b,40)
    b=MB(); b.lathe([(1,-.2),(1.1,.7),(.8,.9)],'plum',12)
    for i in range(22):
        q=i*2.4;d=.85*math.sqrt(i/22);h=R.uniform(1.1,1.7);p=V((math.cos(q)*d,math.sin(q)*d,.8));k=V((math.cos(q),math.sin(q),0));b.tube([p,p+k*.3*d+V((0,0,h*.6)),p+k*.75*d+V((0,0,h))],[.15,.13,.11],'lime',5);b.ball(p+k*.75*d+V((0,0,h)),.18,'pink',6,4)
    A('Anemona',b,50)
    b=MB()
    for i in range(6):
        q=i*1.05;p=V((math.cos(q)*.8,math.sin(q)*.8,-.2));h=R.uniform(5,9);P=[p+V((.5*math.sin(k*1.1+i),.5*math.cos(k*.9+i),h*k/7)) for k in range(8)];b.leaf(P,[.28,.38,.42,.42,.38,.32,.24,.02],'greenD' if i%2 else 'green',fold=.15,up=V((math.cos(q+1),math.sin(q+1),.1)))
    A('Alga',b,60)
    b=MB()
    L=[]
    for i in range(10): a=math.pi*i/5+math.pi/2; r=1.0 if i%2==0 else .42; L.append((r*math.cos(a),r*math.sin(a)))
    b.prism(L,.22,'orange',ax='z',c=(0,0,.1)); A('EstrelaDoMar',b,30)
    b=MB(); b.ball((0,0,.25),(.6,.7,.35),'shell',9,5); 
    for i in range(5): b.ball(((i-2)*.2,.1,.42),(.05,.55,.2),'skinP',5,4)
    A('Concha',b,40)
    for n,L,sd in[('MadeiraFlutuante_A',7,1),('MadeiraFlutuante_B',4.5,6)]:
        R2=random.Random(sd);b=MB();P=[V((L*(k/6-.5),R2.uniform(-.35,.35),.35+R2.uniform(-.1,.25))) for k in range(7)];b.tube(P,[.25,.42,.5,.46,.42,.33,.12],'stoneW',7)
        b.tube([P[3],P[3]+V((.8,1,.7)),P[3]+V((1.3,1.7,1.4))],[.3,.2,.05],'stoneW',6);b.tube([P[4],P[4]+V((.2,-.8,.3)),P[4]+V((.7,-1.4,.9))],[.24,.15,.04],'stoneW',6);A(n,b,40)
    return O
if __name__=='__main__':
    reset(); O=nature()
    for o in O.values(): bpy.context.scene.collection.objects.link(o)
    L=[]
    for n,o in O.items():
        if n.endswith('_Tronco'): L.append([o,O[n[:-7]+'_Folhas']])
        elif not n.endswith('_Folhas'): L.append(o)
    sheet(L,'/root/art/out/nature.png',8,(1760,1080),samples=16)
    print({n:tris(o) for n,o in O.items()})
