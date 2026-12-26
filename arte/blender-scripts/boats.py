from lib import *
from vila import hull,crate,barrel,post
def part(O,name,b,piv=(0,0,0),ang=34):
    if not b.v: return
    o=b.obj(name,ang); o['pivot']=list(piv); O[name]=o
def rodp(b,p,q,col='woodL'): b.tube([p,V(p).lerp(V(q),.5),q],[.1,.07,.03],col,5); b.cyl(V(p).lerp(V(q),.12),V(p).lerp(V(q),.12)+V((0,-.25,0)),.2,'metal',n=8)
def cushion(b,c,s,col): b.box(c,s,col,None,.18)
def lantern(b,g,c,s=1):
    x,y,z=c; b.lathe([(.3*s,z),(.34*s,z+.1*s)],'metalD',8,c=(x,y,0)); g.lathe([(.22*s,z+.1*s),(.28*s,z+.45*s),(.22*s,z+.75*s)],'neonY',8,c=(x,y,0)); b.lathe([(.36*s,z+.75*s),(.1*s,z+1.05*s)],'metalD',8,c=(x,y,0))
def ring(b,c,r,th,c1,c2,m):
    o=b.m;b.m=o@T(*c)@m
    for k in range(8): b.tube([(r*math.cos(a),r*math.sin(a),0) for a in[(k+j/2)*math.pi/4 for j in range(3)]],th,c1 if k%2 else c2,7)
    b.m=o
def prop(R,c,n=3,col='brass'):
    """hélice girando em Y, centro na origem do pivô c"""
    b=MB();b.m=T(*c); b.cyl((0,-.35*R,0),(0,.3*R,0),.2*R,col,n=8,ch=.04)
    for k in range(n): 
        m=b.m;b.m=m@rot(0,k*360/n,0)@T(0,0,.55*R)@rot(0,0,38); b.box((0,0,0),(.55*R,.08*R,.95*R),col,None,.03*R,taper=(.75,1)); b.m=m
    return b
def flag(c,h,col,w=2.2):
    b=MB();b.m=T(*c); b.prism([(0,h),(-w,h-.15),(-w*.72,h-.7),(-w,h-1.25),(0,h-1.35)],.09,col,ax='x'); return b
def outboard(c,col,s=1):
    b=MB();b.m=T(*c)@M.Scale(s,4); b.box((0,-.5,1.1),(1.1,1.5,1.3),col,None,.28); b.box((0,-.5,1.62),(1.0,1.3,.25),'white',None,.1); b.box((0,-.45,-.5),(.45,.75,2.2),'metalD',None,.12); b.box((0,-.55,-1.7),(.45,1.3,.45),'metalD',None,.15); b.box((0,-.3,-2.2),(.12,.7,.8),'metalD',None,.04); b.box((0,.1,.55),(.8,.5,.7),'metal',None,.1); b.tube([(0,.3,1),(0,1.4,1.35)],[.09,.13],'black',6); return b
def boats():
    B={}
    # 1 Bote
    O=B['Boat_01_WoodenSkiff']={}
    b,g=MB(),MB(); L=13;W=6.2;H=2.5; hull(b,M.Identity(4),L,W,H,'woodL','teal',10)
    for y in(-3.4,.2,3.2): b.box((0,y,1.75),(W*(.80 if y<3 else .60),1.15,.28),'plank',None,.08,'x')
    for k in range(5): b.box((0,-4.6+k*1.7,.42),(W*.5,1.55,.14),'plank',None,.04,'x')
    b.box((1.2,1.8,1.05),(1.7,1.2,1.15),'white',None,.14); b.box((1.2,1.8,1.7),(1.8,1.3,.28),'red',None,.1)
    for k in range(3): r=.62-.08*k; b.tube([(-.9+r*math.cos(a),1.75+r*math.sin(a),.62+k*.17) for a in[i*math.pi/5 for i in range(11)]],.1,'rope',5,(False,False))
    ring(b,(3.25,-.6,1.75),.75,.2,'red','white',rot(0,84,0)); rodp(b,(-2.5,-3.2,2.5),(-3.5,-7.2,7.6))
    b.tube([(0,6.9,3.1),(0,7.4,3.9)],[.16,.12],'woodD',6); b.tube([(-3.05,-4.4,2.7),(-3.05,-4.4,5.0),(-3.05,-3.9,5.3)],.09,'woodD',5); lantern(b,g,(-3.05,-3.9,4.2),.95)
    part(O,'Hull',b);part(O,'Lanterns',g); b=MB(); 
    o=(0,-L/2-.15,1.5); b.m=T(*o); b.prism([(0,1.3),(-.35,1.3),(-.9,-1.2),(-.75,-1.9),(0,-1.7)],.18,'wood',ax='x'); b.tube([(0,-.1,1.2),(0,2.0,1.55)],[.1,.09],'woodD',6); part(O,'Rudder',b,o)
    part(O,'Flag_or_Sail',flag((0,-6.0,2.6),4.4,'coral',1.8),(0,-6.0,2.6)); b=MB(); b.cyl((0,-6.0,2.3),(0,-6.0,7.2),.09,'woodD',n=6); part(O,'FlagPole',b)
    O['_meta']=dict(seat=(0,-3.4,1.9),pas=[(0,.2,1.9),(0,3.2,1.9)],fish=(-2.4,3.2,3.0),stand=(0,1.6,.5),col=[((0,0,.35),(4.2,12,.7)),((-2.75,-.6,1.6),(.5,10.5,2.2)),((2.75,-.6,1.6),(.5,10.5,2.2)),((0,-6.4,1.6),(4.6,.5,2.2)),((0,5.9,1.7),(2.6,1.6,2.4))],wl=.95,speed=26)
    # 2 Lancha coral
    O=B['Boat_02_CoralBoat']={}
    b,g=MB(),MB(); L=19;W=7.6;H=3.1; hull(b,M.Identity(4),L,W,H,'coral','white',11,.86,.75,.9)
    for s in(-1,1): 
        P=[V((s*(W/2+.04)*(1 if t<.42 else max(.03,(1-((t-.35)/.65)**2.6)))*(lerp(.86,1,min(1,t/.35))),-L/2+L*t+.75*t*t*1.3,H*.70+.9*t*t*1.2)) for t in[.02+i*.09 for i in range(10)]]; b.tube(P,.17,'turq',6,sq=2.0)
    b.box((0,-1.2,.75),(5.8,13.5,.3),'plank',None,.05,'x'); b.box((0,1.4,2.1),(2.6,1.6,2.6),'white',None,.3); b.box((0,1.9,3.5),(2.4,.5,.6),'navy',None,.1)
    b.box((0,2.45,4.15),(3.7,.14,1.5),'glass',rot(24,0,0),.05,t=(.4,1)); b.tube([(-1.9,2.75,3.4),(-1.9,2.2,4.95),(1.9,2.2,4.95),(1.9,2.75,3.4)],.09,'metal',6)
    b.tube([(.5*math.cos(a),.42,3.3+.5*math.sin(a)) for a in[i*math.pi/5 for i in range(11)]],.08,'black',5,(False,False)); b.cyl((0,.5,3.3),(0,1.0,3.2),.12,'metalD',n=6)
    cushion(b,(0,-1.6,1.6),(2.4,1.7,.7),'turq'); cushion(b,(0,-2.4,2.6),(2.4,.5,1.7),'turq'); b.box((0,-1.7,1.05),(1.4,1.2,.6),'metal',None,.1)
    for s in(-1,1): cushion(b,(s*2.0,3.5,1.5),(1.0,3.6,.7),'turq')
    b.box((0,-5.6,1.55),(4.4,1.9,1.5),'white',None,.2); b.box((0,-5.6,2.4),(4.6,2.1,.35),'yellow',None,.14); b.prism([(x*.55,z*.55+1.55) for x,z in[(-1.3,0),(-.7,.55),(.1,.7),(.8,.35),(1.35,.75),(1.3,0),(1.35,-.75),(.8,-.35),(.1,-.7),(-.7,-.55)]],.1,'teal',c=(0,-4.6,0))
    for s in(-1,1):
        for k in range(3): b.ball((s*(3.72-.1*k),-4+k*2.4,2.0),(.1,.5,.45),'yellow' if k%2 else 'pink',8,6)
        b.tube([(s*2.7,-6.9,2.9),(s*2.7,-6.9,6.2)],.12,'metal',6); b.tube([(s*3.6,3,4),(s*2.4,7.4,5.1),(0,10.2,5.6)],.09,'metal',6)
    b.tube([(-2.7,-6.9,6.2),(2.7,-6.9,6.2)],.12,'metal',6); rodp(b,(-1.6,-6.9,6.2),(-2.6,-8.8,10.6),'coral'); rodp(b,(1.6,-6.9,6.2),(2.6,-8.8,10.6),'yellow')
    for x in(-1.4,1.4): g.ball((x,2.2,5.15),(.3,.2,.2),'neonY',7,5)
    g.ball((0,9.4,4.7),(.3,.35,.25),'neonY',7,5); part(O,'Hull',b,ang=40);part(O,'Lanterns',g)
    c=(0,-L/2-.1,2.6); part(O,'Motor',outboard(c,'coral',1.25),c); p=(0,c[1]-1.75,c[2]-2.1); part(O,'Propeller',prop(.75,p),p)
    part(O,'Flag_or_Sail',flag((2.7,-6.9,6.2),2.6,'yellow'),(2.7,-6.9,6.2)); b=MB();b.cyl((2.7,-6.9,6.2),(2.7,-6.9,8.9),.07,'metal',n=6);part(O,'FlagPole',b)
    O['_meta']=dict(seat=(0,-1.6,1.95),pas=[(-2.2,4.4,1.75),(2.2,4.4,1.75)],fish=(-3.2,-3.6,4),stand=(0,-3.8,.95),col=[((0,-.8,.45),(5.6,17,.9)),((-3.45,-1.4,2),(.6,15,2.6)),((3.45,-1.4,2),(.6,15,2.6)),((0,-9,1.9),(6.2,.7,2.6)),((0,8.4,2.4),(3,2.4,3))],wl=1.2,speed=44)
    # 3 Quebra-gelo
    O=B['Boat_03_Icebreaker']={}
    b,g=MB(),MB(); L=30;W=11;H=5.4; hull(b,M.Identity(4),L,W,H,'red','navy',11,.88,1.4,1.7)
    b.box((0,-1.5,3.9),(9.0,24,.35),'metal',None,.05,'x')
    for k in range(5): b.box((0,11.7+k*.85,1.0+k*1.15),(3.4-k*.6,.9,1.3),'metalD',rot(35,0,0),.12)
    for s in(-1,1):
        for k in range(6): b.box((s*(5.35 if k<4 else 5.0-(k-4)*.75),-11+k*4,2.7),(.4,3.4,2.4),'metal',rot(0,0,0 if k<4 else s*8*(k-3)),.12); 
        for k in range(12): b.ball((s*5.6,-12.2+k*1.35,3.6),.14,'silver',5,4)
        b.tube([(s*4.9,-13,6.6),(s*5.1,0,6.9),(s*4.3,7,7.6),(s*1.2,13.6,8.6)],.12,'white',6)
        for k in range(6): b.cyl((s*4.95,-13+k*3.3,5),(s*4.95,-13+k*3.3,6.8),.1,'white',n=5)
    b.box((0,-2.4,6.6),(7,9,5),'white',None,.3); b.box((0,-2.4,9.3),(7.6,9.8,.5),'navy',None,.2); b.box((0,-1.2,11.2),(5.6,5.6,3.4),'white',None,.3); b.box((0,-1.2,11.9),(5.8,5.8,1.3),'navy',None,.1); b.box((0,-1.2,13.1),(6.4,6.6,.5),'red',None,.2)
    for x in(-1.7,0,1.7): b.box((x,1.74,11.9),(1.3,.12,1.0),'glass',None,.05,t=(.5,1))
    for s in(-1,1):
        for y in(-5,-2.4,.2): b.cyl((s*3.45,y,6.9),(s*3.65,y,6.9),.62,'brass',n=10); b.cyl((s*3.6,y,6.9),(s*3.7,y,6.9),.45,'glass',n=10,t=(.6,1))
    b.lathe([(1.4,9.3),(1.3,14.0),(1.55,14.1),(1.55,14.8),(1.1,14.8),(1.0,14.2)],'red',12,c=(0,-5.6,0),cols=['red','navy','navy','black','black']); b.lathe([(1.36,11.6),(1.40,11.6),(1.36,12.8)],'white',12,c=(0,-5.6,0))
    R=random.Random(3)
    for k in range(16): x=R.uniform(-3,3);b.cyl((x,2.1 if k%2 else 3.4,9.1),(x,2.1 if k%2 else 3.4,9.1-R.uniform(.6,1.5)),.17,'ice',.01,5)
    for k in range(9): s=1 if k%2 else -1; b.ball((s*R.uniform(3.8,4.6),-12+k*2.7,4.3),(R.uniform(.5,.9),R.uniform(.5,1),.4),'ice',7,5,jit=.4,seed=k)
    b.box((0,-10.6,4.9),(5,3.4,2),'orange',None,.2);b.box((0,-10.6,6),(5.3,3.7,.4),'white',None,.15); b.tube([(0,6.6,4),(0,6.6,9.6)],[.4,.3],'yellow',7); b.tube([(0,6.6,9.4),(0,11,10.6)],[.28,.18],'yellow',6); rodp(b,(4.4,-8,6),(6.6,-10,11.5),'ice')
    for x in(-2,2): b.box((x,1.7,13.9),(1.1,.9,.9),'metalD',None,.12); g.cyl((x,2.1,13.9),(x,2.35,13.9),.42,'neonC',n=10)
    g.ball((0,-1.2,13.8),.45,'lava',8,6); g.cyl((0,14.6,7.9),(0,14.9,7.9),.5,'neonC',n=10); part(O,'Hull',b);part(O,'Lanterns',g)
    p=(0,-L/2-.7,1.2);part(O,'Propeller',prop(1.4,p,4),p); q=(0,-L/2-1.6,1.4); b=MB();b.m=T(*q);b.box((0,-.7,0),(.35,1.6,3.2),'metalD',None,.1);part(O,'Rudder',b,q)
    part(O,'Flag_or_Sail',flag((0,-1.2,13.3),5.4,'ice',2.6),(0,-1.2,13.3)); b=MB();b.cyl((0,-1.2,13.2),(0,-1.2,19),.1,'metal',n=6);part(O,'FlagPole',b)
    O['_meta']=dict(seat=(0,-1.0,9.8),pas=[(-2.4,-8,4.6),(2.4,-8,4.6)],fish=(5,-6,6.4),stand=(0,4.4,4.2),col=[((0,-1.5,2),(9.6,25,4)),((-5,-2,5.2),(.5,22,3)),((5,-2,5.2),(.5,22,3)),((0,-2.4,6.6),(7,9,5)),((0,12.4,3.6),(4.6,4.4,5))],wl=2.0,speed=34)
    # 4 Nave vulcânica
    O=B['Boat_04_VolcanicVessel']={}
    b,g=MB(),MB(); L=32;W=11.5;H=5.6; hull(b,M.Identity(4),L,W,H,'obsid','metalD',11,.8,1.8,2.4)
    b.box((0,-1.5,4),(9,25,.35),'metalD',None,.05,'x')
    for s in(-1,1):
        for k in range(6):
            y=-12+k*4.1; xx=s*(5.75 if k<4 else 5.35-(k-4)*.95); b.box((xx,y,3.5),(.7,3.7,3.4),'obsid',rot(0,s*14,0 if k<4 else s*9*(k-3)),.35,taper=(.8,.85)); g.box((s*(5.92 if k<4 else 5.5-(k-4)*.95),y+2.05,2.9),(.35,.28,3.0),'lava',rot(0,s*14,0),.06)
            b.cyl((s*(5.2 if k<4 else 4.6-(k-4)*.9),y,5.2),(s*(6.2 if k<4 else 5.4-(k-4)*.9),y-1.2,8.0),.55,'obsid',.03,5)
        b.tube([(s*2.6,-8,4.2),(s*2.6,-8,8.8),(s*2.6,-10.4,9.8),(s*2.6,-12.6,9.8)],[.8,.75,.7,.85],'metal',9); g.cyl((s*2.6,-12.6,9.8),(s*2.6,-12.85,9.8),.62,'lava',n=9)
        for k in range(3): b.lathe([(.86,5.2+k*1.3),(.95,5.25+k*1.3),(.95,5.55+k*1.3),(.86,5.6+k*1.3)],'brass',9,c=(s*2.6,-8,0))
        b.tube([(s*3.6,3,4.4),(s*3.9,5,5.6),(s*2.8,8,5.4)],.3,'brass',7); b.tube([(s*4+.55*math.cos(a),4.4,6.2+.55*math.sin(a)) for a in[i*math.pi/4 for i in range(9)]],.1,'red',5,(False,False))
    b.box((0,-1.6,6.8),(6.6,8,5.2),'metalD',None,.7,taper=(.82,.8)); b.box((0,2.1,7.6),(4.8,.4,1.4),'obsid',rot(12,0,0),.1); g.box((0,2.25,7.6),(4.4,.4,.75),'lava',rot(12,0,0),.05)
    for x in(-1,1): b.box((x*1.7,-1.6,10),(1,6,1.6),'obsid',rot(0,x*14,0),.3,taper=(.5,.7))
    for k in range(4): b.cyl((0,8+k*2.0,5.4+k*.35),(0,9.0+k*2.3,8.6+k*.2),.9-.12*k,'obsid',.05,6)
    b.cyl((0,15.5,5.8),(0,21,7.2),1.3,'obsid',.05,7); g.tube([(0,13.4,6.6),(0,17.6,7.35)],[.2,.05],'lava',5); 
    for s in(-1,1): g.ball((s*1.2,15.4,6.3),(.25,.5,.3),'lava',7,5,rot(0,0,s*-20))
    b.box((0,-10.6,5),(3.6,3.2,1.8),'metal',None,.2);g.box((0,-10.6,6),(2.6,2.2,.25),'lava',None,.05); rodp(b,(-4.8,-4,6),(-7.4,-6,11.8),'lava'); part(O,'Hull',b,ang=26);part(O,'Lanterns',g)
    for s,nn in((-1,''),(1,'_2')): p=(s*2.6,-L/2-.8,1.4); part(O,'Propeller'+nn,prop(1.3,p,4,'metal'),p)
    q=(0,-L/2-1.0,1.6); b=MB();b.m=T(*q);b.box((0,-.7,0),(.4,1.8,3.4),'obsid',None,.12);part(O,'Rudder',b,q)
    part(O,'Flag_or_Sail',flag((0,-4.4,10.6),4.8,'lava',3),(0,-4.4,10.6)); b=MB();b.cyl((0,-4.4,9),(0,-4.4,15.6),.12,'metalD',n=6);part(O,'FlagPole',b)
    O['_meta']=dict(seat=(0,3.6,4.8),pas=[(-2.4,7,4.6),(2.4,7,4.6)],fish=(-5,-2,6.4),stand=(0,5.4,4.3),vapor=[(-2.6,-13,9.8),(2.6,-13,9.8)],col=[((0,-1.5,2),(9.6,27,4)),((-5.2,-2,5),(.6,23,3)),((5.2,-2,5),(.6,23,3)),((0,-1.6,6.8),(6.2,7.6,5.2)),((0,13.6,4.2),(3.6,5.6,5))],wl=2.0,speed=40)
    # 5 Submarino
    O=B['Boat_05_AbyssSubmarine']={}
    b,g=MB(),MB(); prof=[(.1,-13),(1.6,-12.2),(3.2,-9.4),(4.6,-5),(5.2,0),(5.2,4),(4.9,6.6)]
    m=T(0,0,3.6)@rot(-90,0,0); b.m=m; b.lathe(prof,'yellow',16,'z',cols=['navy','yellow','yellow','teal','yellow','yellow']); 
    for z in(-5,0,4): r=dict((q[1],q[0]) for q in prof)[z]; b.lathe([(r+.02,z-.35),(r+.28,z-.25),(r+.28,z+.25),(r+.02,z+.35)],'brass',16)
    b.lathe([(4.95,6.3),(5.3,6.5),(5.3,7.2),(4.6,7.3)],'brass',16); b.m=M.Identity(4)
    gl=MB(); gl.ball((0,-7.0*-1,3.6),(4.5,4.8,4.5),'glass',16,10,t=(.45,1)); 
    for k in range(4): a=k*math.pi/4; b.tube([(4.62*math.cos(a)*math.cos(h),7.0+4.95*math.sin(h),3.6+4.62*math.sin(a)*math.cos(h)) for h in[i*math.pi/8 for i in range(9)]],.17,'brass',5)
    b.box((0,-1.5,9.6),(4.2,6.4,3.4),'teal',None,.8,taper=(.8,.8)); b.box((0,-1.5,11.3),(3,4.6,.5),'brass',None,.2); b.tube([(0,-3,11.3),(0,-3,14.6),(0,-2.0,15.0)],[.3,.28,.34],'metal',7); g.cyl((0,-2.0,15.0),(0,-1.75,15.0),.28,'neonC',n=8)
    b.cyl((1.1,-1,11.4),(1.1,-1,12.6),.12,'metal',n=6); 
    for s in(-1,1):
        for y in(-6.6,-2.4,1.9): 
            r={-6.6:4.1,-2.4:4.92,1.9:5.2}[y]; b.cyl((s*(r-.25),y,4.6),(s*(r+.22),y,4.6),1.05,'brass',n=12); g.cyl((s*(r+.1),y,4.6),(s*(r+.28),y,4.6),.75,'neonC',n=12)
        b.box((s*6.2,-8.6,3.6),(4.6,2.6,.45),'teal',rot(0,0,s*-14),.15,taper=(1,1)); b.tube([(s*4,3.4,0),(s*4.6,6.6,-.8),(s*3.6,9.4,-.6)],[.35,.32,.28],'metal',7); b.lathe([(.9,0),(1.2,.7),(1.2,.9)],'metalD',9,c=(0,0,0)) if False else b.cyl((s*3.6,9.2,-.6),(s*3.6,10.4,-.6),.7,'metalD',1.0,9); g.cyl((s*3.6,10.35,-.6),(s*3.6,10.6,-.6),.88,'neonY',n=10)
        b.tube([(s*3.2,-9,-1.4),(s*3.4,0,-1.9),(s*3.0,5.6,-1.6)],.38,'metalD',7)
        for y in(-6,2.4): b.tube([(s*3.3,y,-1.7),(s*2.8,y,-.4)],.25,'metalD',6)
        for k in range(8): g.ball((s*np.interp(-9.2+k*2.0,[-9.4,-5,0,4,6.6],[3.2,4.6,5.2,5.2,4.9])*.86,-9.2+k*2.0,3.6-.5*np.interp(-9.2+k*2.0,[-9.4,-5,0,4,6.6],[3.2,4.6,5.2,5.2,4.9])),(.16,.3,.16),'neonP' if k%2 else 'neonC',6,4)
    for z in(1,-1): b.box((0,-10.6,3.6+z*4),(.45,2.8,3.6),'teal',None,.15)
    b.box((0,1.4,-1.5),(4,6,1.8),'navy',None,.4); b.tube([(-2.2,4.4,-1.6),(0,5.0,-1.8),(2.2,4.4,-1.6)],.18,'net',5)
    b.box((0,3.6,1.3),(5.2,6.2,.3),'metal',None,.05); cushion(b,(0,4.6,2.2),(2,1.8,1.2),'navy');cushion(b,(0,3.6,3.6),(2,.5,2),'navy'); b.box((0,7.9,2.4),(3.6,1.2,1.8),'metalD',None,.2); g.box((0,7.4,3.35),(2.8,.8,.12),'neonC',rot(-20,0,0),.03); g.ball((0,8.4,3.6),.45,'neonG',9,6)
    part(O,'Hull',b,ang=32);part(O,'Lanterns',g);part(O,'Canopy',gl,ang=60)
    p=(0,-14,3.6);part(O,'Propeller',prop(2.3,p,5),p); b=MB();c0=(1.1,-1,12.6);b.m=T(*c0);b.lathe([(.2,0),(1.1,.5),(1.2,.7),(.3,.35)],'white',10);b.cyl((0,0,.3),(0,0,1.1),.08,'red',n=5);part(O,'Sonar',b,c0)
    q=(0,-13.0,3.6); b=MB();b.m=T(*q);b.box((0,.6,4),(.4,1.5,3.2),'brass',None,.12);part(O,'Rudder',b,q)
    O['_meta']=dict(seat=(0,4.6,2.8),pas=[(-1.7,1.8,1.8),(1.7,1.8,1.8)],fish=(-4.6,-3,9),stand=(0,-6.4,8.2),col=[((0,-2.6,3.6),(8.4,18,8.4)),((0,-1.5,9.4),(4,6,3.4))],wl=4.2,speed=36)
    return B
def boat_objs(B):
    r={}
    for bn,O in B.items():
        for n,o in O.items():
            if n!='_meta': o.name=bn.split('_')[1]+'_'+n; r[o.name]=o
    return r
if __name__=='__main__':
    reset(); B=boats(); boat_objs(B)
    for O in B.values():
        for n,o in O.items():
            if n!='_meta': bpy.context.scene.collection.objects.link(o)
    sheet([[o for n,o in O.items() if n not in('_meta',)] for O in B.values()],'/root/art/out/boats.png',3,(1800,1150),samples=16,el=20)
    print({n:sum(tris(o) for k,o in O.items() if k!='_meta') for n,O in B.items()})
