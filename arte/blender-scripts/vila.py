from lib import *
def gable(b,w,d,z,h,col,ov=1.0,th=.45,trim='white',rows=4):
    """telhado de duas águas, cumeeira ao longo de Y? não: ao longo de X. w=x d=y"""
    L=math.hypot(d/2,h); a=math.degrees(math.atan2(h,d/2)); Lt=L+ov
    for sg in(-1,1):
        for r in range(rows):
            seg=Lt/rows; m=(r+.5)*seg
            c=(0,sg*(m*math.cos(math.radians(a))),z+h-m*math.sin(math.radians(a))+.12*(r%1)+ (rows-r)*.0+.22)
            b.box(c,(w+2*ov-(0.0),seg*1.16,th),col,rot(-sg*(a-3.2),0,0),.1,'y' ,(.25+.12*(r%2),.85))
    b.box((0,0,z+h+.42),(w+2*ov+.3,.7,.55),trim,None,.15)
def tri(b,w,d,z,h,col):
    for sx in(-1,1): b.prism([(-d/2,z),(d/2,z),(0,z+h)],.4,col,ax='x',c=(sx*(w/2-.2),0,0))
def window(b,gl,c,w,h,face='y',sg=1,sh=None,frame='white'):
    R=rot(0,0,0 if (face=='y' and sg>0) else 180 if face=='y' else (-90 if sg>0 else 90)); o=b.m;og=gl.m; b.m=o@T(*c)@R; gl.m=og@T(*c)@R
    gl.box((0,.06,0),(w,.12,h),'neonY',None,.02,t=(.35,.8))
    for x in(-1,1): b.box((x*(w/2+.12),.14,0),(.3,.34,h+.5),frame,None,.06)
    for z in(-1,1): b.box((0,.16,z*(h/2+.12)),(w+.7,.42,.3),frame,None,.06)
    b.box((0,.14,0),(.16,.2,h),frame,None,.03); b.box((0,.14,0),(w,.2,.16),frame,None,.03)
    if sh:
        for x in(-1,1):
            b.box((x*(w/2+.9),.15,0),(1.1,.22,h+.2),sh,None,.06)
            for k in range(3): b.box((x*(w/2+.9),.28,(k-1)*h*.3),(.8,.08,.16),sh,None,.02,t=(.7,1))
    b.m=o;gl.m=og
def door(b,c,w=3.6,h=7,col='teal',R=0,frame='white'):
    o=b.m;b.m=o@T(*c)@rot(0,0,R)
    b.box((0,.08,h/2),(w,.25,h),col,None,.05); 
    for x in(-1,1): b.box((x*(w/2+.2),.14,h/2),(.42,.5,h+.4),frame,None,.08)
    b.box((0,.16,h+.25),(w+1.1,.6,.5),frame,None,.1)
    for x in(-1,1):
        for z in(.28,.7): b.box((x*w*.22,.24,h*z),(w*.32,.1,h*.3),col,None,.03,t=(.6,1))
    b.ball((w*.36,.34,h*.47),.16,'brass',6,4); b.m=o
def walls(b,w,d,z0,h,col,base='stoneW',corner='white'):
    b.box((0,0,z0+h/2),(w,d,h),col,None,.05); b.box((0,0,z0+.5),(w+.5,d+.5,1.1),base,None,.12)
    n=int(h/1.15)
    for k in range(1,n): 
        z=z0+k*1.15
        b.box((0,0,z),(w+.09,d+.09,.09),col,None,.01,t=(0,.35))
    if corner:
        for x in(-1,1):
            for y in(-1,1): b.box((x*w/2,y*d/2,z0+h/2),(.6,.6,h),corner,None,.08)
def sign(b,c,shape,col='woodL',w=5,h=2.6,R=0,pend=True):
    o=b.m;b.m=o@T(*c)@rot(0,0,R); b.box((0,0,0),(w,.35,h),'woodD',None,.15); b.box((0,.12,0),(w-.5,.3,h-.5),col,None,.1)
    f=[(-1.3,0),(-.7,.55),(.1,.7),(.8,.35),(1.35,.75),(1.3,0),(1.35,-.75),(.8,-.35),(.1,-.7),(-.7,-.55)]
    if shape=='fish': b.prism([(x*1.1,z*1.05) for x,z in f],.3,'blue',c=(0,.3,0)); b.ball((-.75,.5,.15),.12,'white',6,4)
    if shape=='hook':
        b.tube([(.2,.36,1),(.2,.36,-.3),(.05,.36,-.75),(-.35,.36,-.85),(-.65,.36,-.5),(-.6,.36,-.1)],[.13]*5+[.03],'metal',6);b.tube([(.2,.36,1),(1.6,.36,.8)],.05,'white',4)
    if shape=='boat': b.prism([(-1.5,.1),(1.6,.1),(1.1,-.7),(-1,-.7)],.3,'red',c=(0,.3,0)); b.prism([(0,.25),(0,1.1),(1.1,.25)],.2,'white',c=(0,.3,0)); b.prism([(-.15,.25),(-.15,1.0),(-.9,.25)],.2,'white',c=(0,.3,0))
    if shape=='book': b.prism([(-1.4,-.7),(-1.4,.75),(0,.55),(1.4,.75),(1.4,-.7),(0,-.85)],.25,'white',c=(0,.3,0)); b.prism([(x*.5-.72,z*.5) for x,z in f],.2,'teal',c=(0,.42,0)); b.prism([(x*.4+.72,z*.4) for x,z in f],.2,'coral',c=(0,.42,0))
    if shape=='bait': b.tube([(-1,.36,-.4),(-.5,.36,.3),(0,.36,-.3),(.5,.36,.3),(1.1,.36,-.2)],[.12,.22,.22,.22,.1],'pink',7)
    if pend: 
        for x in(-1,1): b.tube([(x*w*.36,0,h/2),(x*w*.36,0,h/2+.9)],.07,'metalD',4)
    b.m=o
def awning(b,c,w,d,h,c1,c2,n=8,R=0):
    o=b.m;b.m=o@T(*c)@rot(0,0,R); a=math.degrees(math.atan2(h,d));L=math.hypot(d,h)
    for i in range(n):
        x=-w/2+(i+.5)*w/n; b.box((x,d/2,-h/2),(w/n*1.0,L,.18),c1 if i%2 else c2,rot(-a,0,0),.03,'y',(.75,.35)); b.prism([(x-w/n/2,-h+.05),(x+w/n/2,-h+.05),(x+w/n/2,-h-.55),(x,-h-.95),(x-w/n/2,-h-.55)],.14,c1 if i%2 else c2,c=(0,d,0))
    b.m=o
def crate(b,c,s=2.2,R=0,fill=None,h=None):
    o=b.m;b.m=o@T(*c)@rot(0,0,R);h=h or s
    b.box((0,0,h/2),(s*.92,s*.92,h*.94),'plank',None,.04)
    for x in(-1,1):
        for y in(-1,1): b.box((x*s*.46,y*s*.46,h/2),(.28,.28,h),'wood',None,.05)
        for z in(.1,.9): b.box((x*s*.47,0,h*z),(.2,s,.3),'wood',None,.04); b.box((0,x*s*.47,h*z),(s,.2,.3),'wood',None,.04)
    if fill:
        R2=random.Random(int(c[0]*7+c[1]*13))
        for i in range(9): b.ball((R2.uniform(-.3,.3)*s,R2.uniform(-.3,.3)*s,h*.98),(.5,.22,.2),fill,7,5,rot(0,R2.uniform(-25,25),R2.uniform(0,360)))
    b.m=o
def barrel(b,c,s=1,col='wood'):
    b.lathe([(.85*s,0),(1.08*s,.75*s),(1.12*s,1.3*s),(1.08*s,1.85*s),(.85*s,2.6*s),(.75*s,2.6*s),(.72*s,2.45*s)],col,10,c=c)
    for z in(.5,2.05): b.lathe([(1.03*s,z*s),(1.1*s,z*s+.02),(1.1*s,(z+.24)*s),(1.03*s,(z+.26)*s)],'metalD',10,c=c)
def post(b,x,y,z0,z1,r=.32,col='woodD'): b.cyl((x,y,z0),(x,y,z1),r,col,r*.92,8,.06)
def deck(b,x0,x1,y0,y1,z,col='plank',n=None,ax='x'):
    if ax=='x':
        n=n or round((x1-x0)/1.25); w=(x1-x0)/n
        for i in range(n): b.box((x0+(i+.5)*w,(y0+y1)/2,z),(w*.93,(y1-y0),.35),col,None,.05,'y',(.35+.25*((i*7)%3)/2,.75+.2*((i*5)%3)/2))
    else:
        n=n or round((y1-y0)/1.25); w=(y1-y0)/n
        for i in range(n): b.box(((x0+x1)/2,y0+(i+.5)*w,z),((x1-x0),w*.93,.35),col,None,.05,'x',(.35+.25*((i*7)%3)/2,.75+.2*((i*5)%3)/2))
def lamp(b,gl,c,h=9):
    o=b.m;g=gl.m;b.m=o@T(*c);gl.m=g@T(*c); b.cyl((0,0,0),(0,0,h),.28,'woodD',.2,7); b.box((0,0,.5),(1.1,1.1,1),'stoneW',None,.15); b.tube([(0,0,h-.6),(.5,0,h+.2),(1.6,0,h+.2)],[.16,.14,.1],'metalD',6); b.tube([(1.5,0,h+.2),(1.5,0,h-.3)],.05,'metalD',4)
    b.lathe([(.12,h-.2),(.62,h-.55),(.62,h-.65)],'metalD',6,c=(1.5,0,0)); b.lathe([(.55,h-1.75),(.55,h-1.6)],'metalD',6,c=(1.5,0,0)); gl.lathe([(.38,h-1.6),(.48,h-1.1),(.45,h-.65)],'neonY',6,c=(1.5,0,0)); b.m=o;gl.m=g
def vila():
    O={}
    def A(n,b,gl=None,ang=30):
        if isinstance(gl,int): ang,gl=gl,None
        O[n]=b.obj(n,ang)
        if gl and gl.v: O[n+'_Luz']=gl.obj(n+'_Luz',ang)
    def two(): return MB(),MB()
    # casas
    for n,wc,rc,dc,sc in[('Casa_A','cream','roofR','teal','teal'),('Casa_B','sky','roofB','coral','white'),('Casa_C','coral','roofG','yellow','cream')]:
        b,g=two(); w,d,h=16,13,9.5; walls(b,w,d,0,h,wc); tri(b,w,d,h,6.2,wc); gable(b,w,d,h,6.2,rc)
        door(b,(-3.6,d/2,.9),3.6,6.6,dc); window(b,g,(3.4,d/2,5.2),3,3.2,'y',1,sc); window(b,g,(w/2,0,5.2),2.8,3.2,'x',1,sc); window(b,g,(-w/2,0,5.2),2.8,3.2,'x',-1,sc); window(b,g,(0,-d/2,5.2),3,3.2,'y',-1,sc)
        g.lathe([(1.0,-.05),(1.0,.12)],'neonY',10,c=(0,0,0)) if False else None
        deck(b,-w/2-.2,w/2+.2,d/2,d/2+4.6,.75,ax='x')
        for x in(-7.6,-.9,7.6): post(b,x,d/2+4.2,0,7.2,.26,'white')
        b.box((0,d/2+4.2,7.2),(16.6,.5,.5),'white',None,.08)
        for r in range(3): b.box((0,d/2+1+r*1.7,8.6-r*.55),(17.6,2.0,.3),rc,rot(-17,0,0),.06,'y',(.3,.85))
        for x0,x1 in[(-.9,7.6)]:
            b.box(((x0+x1)/2,d/2+4.2,3.3),(x1-x0,.25,.3),'white',None,.05)
            for k in range(6): b.box((x0+(k+.7)*(x1-x0)/6.4,d/2+4.2,2.1),(.22,.22,2.3),'white',None,.03)
        b.box((-3.6,d/2+5.2,.3),(4.4,1.4,.6),'stoneW',None,.1)
        b.box((4.6,-2.6,14.4),(1.8,1.8,5),'stoneW',None,.12); b.box((4.6,-2.6,17),(2.3,2.3,.6),'stone',None,.12)
        b.box((3.4,d/2+.55,3.05),(3.6,.9,.8),'wood',None,.08)
        for k in range(5): b.ball((2+k*.7,d/2+.6,3.65),(.42,.4,.35),['pink','yellow','green','pink','orange'][k],6,4)
        A(n,b,g)
    # sobrado
    b,g=two(); w,d=15,15; walls(b,w,d,0,9,'white','stoneW','teal'); walls(b,w+.8,d+.8,9,8.4,'turq','woodL','white'); tri(b,w+.8,d+.8,17.4,7,'turq'); gable(b,w+.8,d+.8,17.4,7,'roofR',1.3)
    door(b,(0,d/2,.4),4,7,'navy'); 
    for x in(-5,5): window(b,g,(x,d/2,5),2.4,3.2,'y',1,'teal')
    for x in(-4,4): window(b,g,(x,d/2+.4,13),2.8,3.4,'y',1,'cream')
    for sx in(-1,1):
        window(b,g,(sx*w/2,0,5),3,3.2,'x',sx,'teal'); window(b,g,(sx*(w/2+.4),0,13),3,3.4,'x',sx,'cream')
    deck(b,-5,5,d/2+.4,d/2+4,9,ax='x')
    for x in(-4.8,4.8): b.tube([(x,d/2+.3,6.4),(x,d/2+3.7,8.8)],.22,'woodD',6)
    for k in range(9): b.box((-4.8+k*1.2,d/2+3.8,10.4),(.2,.2,2.5),'white',None,.03)
    b.box((0,d/2+3.8,11.7),(10,.35,.3),'white',None,.05); A('Sobrado',b,g)
    # loja de varas e iscas
    b,g=two(); w,d,h=20,14,10; walls(b,w,d,0,h,'teal','stoneW','cream'); tri(b,w,d,h,6,'teal'); gable(b,w,d,h,6,'roofR')
    b.box((-3,d/2-.3,5.2),(10.8,1.4,5.6),'woodD',None,.08,t=(0,.3)); g.box((-3,d/2+.42,7.2),(10.2,.12,1.2),'neonY',None,.02,t=(.3,.6)); b.box((-3,d/2+1.1,3),(12,2.4,.5),'woodL',None,.12); b.box((-3,d/2+1.0,1.5),(11.4,1.8,2.8),'plank',None,.08)
    awning(b,(-3,d/2+.1,10),13,4.6,2.0,'red','white',9); door(b,(6.6,d/2,.4),3.8,7,'yellow'); sign(b,(-3,d/2+.7,12.4),'hook',w=6,h=3,pend=False)
    for k in range(6): # varas expostas
        x=-7.6+k*1.8; b.tube([(x,d/2+.2,3.4),(x+.25,d/2+.45,6),(x+.6,d/2+.55,8)],[.12,.07,.03],['woodL','coral','navy','ice','lava','purple'][k],5); b.cyl((x+.05,d/2+.55,4.2),(x+.05,d/2+.85,4.2),.24,'metal',n=8)
    for sx in(-1,1): window(b,g,(sx*w/2,0,5.4),3,3.2,'x',sx,'coral')
    for k,c in enumerate(['pink','coral','lime','neonC']): b.lathe([(.35,3.25),(.42,3.4),(.42,4.1),(.3,4.25)],'glass',8,c=(-1+k*1.1,d/2+1.4,0)); b.ball((-1+k*1.1,d/2+1.4,3.7),.36,c,6,4)
    barrel(b,(10.4,d/2+2.4,0)); 
    for k in range(4): a=k*1.5; b.tube([(10.4+.3*math.cos(a),d/2+2.4+.3*math.sin(a),1),(10.4+1.0*math.cos(a),d/2+2.4+1.0*math.sin(a),7)],[.1,.04],['coral','woodL','blue','lime'][k],5)
    A('LojaVaras',b,g)
    # mercado
    b,g=two(); deck(b,-14,14,-8,8,.5,'stoneW',14)
    for x in(-13,-4.4,4.4,13):
        for y in(-7,7): post(b,x,y,0,10.6,.42,'white')
    for y in(-7,7): b.box((0,y,10.7),(28,.7,.7),'woodD',None,.1)
    for x in(-13,13): b.box((x,0,10.7),(.7,14.6,.7),'woodD',None,.1)
    tri(b,27.4,15,11,5.6,'white'); gable(b,27.4,15,11,5.6,'roofB',1.6,rows=5)
    for i,(x,f) in enumerate([(-9.6,'silver'),(-3.2,'coral'),(3.2,'fishB'),(9.6,'yellow')]):
        b.box((x,4.4,1.8),(5.6,3.6,2.6),'plank',None,.1); b.box((x,4.7,3.35),(5.8,3.9,.5),'white',rot(-9,0,0),.1); b.box((x,4.7,3.65),(5.2,3.3,.3),'ice',rot(-9,0,0),.05,t=(.6,1))
        for k in range(6): 
            p=(x-1.7+(k%3)*1.7,4.0+(k//3)*1.6,3.75+(1-k//3)*.22); b.ball(p,(.72,.3,.2),f,8,5,rot(0,0,70+k*13)); 
    awning(b,(0,7.2,10.4),27,3.6,1.6,'blue','white',17); sign(b,(0,8.4,14.2),'fish',w=8,h=4,pend=False)
    b.box((-10,-5,2),(4,2.6,3.4),'wood',None,.12); b.box((-10,-5,3.9),(4.4,3,.4),'woodL',None,.1); b.cyl((-10,-5,4.1),(-10,-5,6),.14,'brass',n=6); b.tube([(-11.4,-5,5.8),(-10,-5,6.1),(-8.6,-5,5.8)],.09,'brass',5)
    for x in(-11.4,-8.6): b.lathe([(.2,4.75),(.75,5.0),(.8,5.1)],'brass',8,c=(x,-5,0)); b.tube([(x,-5,5.1),(x,-5,5.8)],.04,'brass',4)
    crate(b,(8,-5,.6),2.4,12,'silver',1.6); crate(b,(11,-5.4,.6),2.4,-8,'coral',1.6); barrel(b,(5,-5.4,.6)); 
    for x in(-6.4,0,6.4): b.tube([(x,0,10.6),(x,0,9)],.05,'metalD',4); g.lathe([(.5,7.9),(.75,8.4),(.4,9)],'neonY',8,c=(x,0,0))
    A('Mercado',b,g)
    # estaleiro
    b,g=two(); 
    for x in(-11,0,11):
        for y in(-9,9): post(b,x,y,-3,13,.55,'woodD')
        b.box((x,0,13),(.8,19,.8),'woodD',None,.1); b.tube([(x,-9,9),(x,-4,13)],.25,'wood',6); b.tube([(x,9,9),(x,4,13)],.25,'wood',6)
    tri(b,24,19.4,13.3,5.6,'woodL'); gable(b,24,19.4,13.3,5.6,'roofG',1.6,rows=5); b.box((0,-9.2,6.5),(22,.5,13),'plank',None,.05,'x',(.2,.8))
    for k in range(10): b.box((-10+k*2.2,-8.9,6.5),(.14,.3,12.6),'woodD',None,.02)
    deck(b,-12,12,-9.4,9.4,.4,'plank',20)
    n=9 # casco em construção
    for k in range(n):
        t=k/(n-1);x=-8+16*t;ww=2.9*math.sin(math.pi*min(1,.25+t*.68))**.7; b.tube([(x,-ww,5.6),(x,-ww*.86,3.6),(x,-ww*.35,2.3),(x,0,2.0),(x,ww*.35,2.3),(x,ww*.86,3.6),(x,ww,5.6)],.17,'woodL',5)
    b.tube([(-8.6,0,3.6),(-8,0,2),(8,0,2),(9.6,0,3.4),(10.4,0,6)],[.25,.3,.3,.3,.2],'wood',6)
    for sgn in(-1,1):
        for zz,kk in((2.7,.55),(3.4,.8)): b.tube([(-8+16*t,sgn*2.95*kk*math.sin(math.pi*min(1,.25+t*.68))**.7,zz) for t in[i/8 for i in range(9)]],.2,'plank',4,sq=2)
    for x in(-5,5): b.box((x,0,1.2),(1,6,1.4),'woodD',None,.1)
    b.cyl((13.6,6,-3),(13.6,6,15),.5,'metalD',n=8); b.tube([(13.6,6,14.6),(13.6,14.5,16.4)],[.4,.25],'yellow',6); b.tube([(13.6,14.2,16.2),(13.6,14.2,10.5)],.06,'metalD',4); b.tube([(13.6,14.2,10.5),(13.6,14.6,9.9),(13.6,14.1,9.5)],[.12,.12,.04],'metal',5)
    sign(b,(0,10.2,15.6),'boat',w=8,h=4,pend=False)
    for x in(-6,6): b.tube([(x,0,13),(x,0,11.4)],.05,'metalD',4); g.lathe([(.5,10.3),(.75,10.8),(.4,11.4)],'neonY',8,c=(x,0,0))
    b.box((-9,-6.6,2.2),(5,3,.4),'woodL',None,.1); 
    for x in(-11,-7): b.box((x,-6.6,1.2),(.4,2.6,1.8),'wood',None,.05)
    b.box((-9.6,-6.6,2.7),(1.4,.8,.7),'red',None,.1); A('Estaleiro',b,g)
    # museu
    b,g=two(); w,d,h=30,18,13
    for k in range(3): b.box((0,1.4+0*k,.35+k*.7),(w+7-k*2,d+9-k*2.6,.7),'stoneW',None,.12)
    o=b.m;og=g.m;b.m=T(0,0,2.1);g.m=T(0,0,2.1); walls(b,w,d,0,h,'cream','stoneW','white'); b.box((0,2,h+.6),(w+3,d+7,1.3),'white',None,.2); 
    for x in(-12.4,-7,-2.6-1.6,2.6+1.6,7,12.4): b.lathe([(1.15,0),(1.15,.7),(.85,.9),(.78,h*.6),(.7,h-1.2),(1.05,h-.7),(1.1,h)],'white',12,c=(x,d/2+3.6,0))
    b.prism([(-w/2-1.4,h+1.2),(w/2+1.4,h+1.2),(0,h+6.4)],d+6.6,'roofB',c=(0,2,0)); b.prism([(-w/2+1.6,h+1.6),(w/2-1.6,h+1.6),(0,h+5.6)],.6,'cream',c=(0,d/2+5.3,0))
    f=[(-1.3,0),(-.7,.55),(.1,.7),(.8,.35),(1.35,.75),(1.3,0),(1.35,-.75),(.8,-.35),(.1,-.7),(-.7,-.55)]
    b.prism([(x*2.1,z*2.1+h+3.2) for x,z in f],.7,'gold',c=(0,d/2+5.6,0)); door(b,(0,d/2,0),6,9,'navy',0,'gold')
    for x in(-9.6,9.6): window(b,g,(x,d/2,6),3.6,5.4,'y',1,None,'brass')
    for sx in(-1,1):
        for y in(-4,4): window(b,g,(sx*w/2,y,6),3.4,5.4,'x',sx,None,'brass')
    b.lathe([(5,h+3.5),(5,h+6.6),(4.6,h+7),(4.2,h+9),(3,h+10.8),(1.2,h+11.8),(.3,h+12),(.2,h+14),(.02,h+14.6)],'teal',16); b.m=o;g.m=og
    sign(b,(0,14.8,9.5+2.1+4.1),'book',w=6,h=3,pend=False) if False else None
    A('Museu',b,g)
    # pódio
    b,g=two(); b.lathe([(13,0),(13,.8),(12.4,1.0),(12.4,1.1)],'stoneW',20); b.lathe([(10.8,1.1),(10.8,1.3)],'teal',20)
    for x,hh,c in[(0,6,'gold'),(-6.2,4.2,'silver'),(6.2,3,'rust')]:
        b.box((x,0,1.2+hh/2),(5.8,5.8,hh),'white',None,.25); b.box((x,0,1.2+hh),(6.3,6.3,.6),c,None,.2); b.box((x,2.95,1.2+hh*.5),(3.6,.3,1.8),c,None,.1)
        n={'gold':1,'silver':2,'rust':3}[c]
        for k in range(n): b.box((x+(k-(n-1)/2)*.75,3.18,1.2+hh*.5),(.35,.2,1.1),'white',None,.04)
        b.tube([(x,-1.6,1.4+hh),(x,-1.6,5.4+hh)],.2,'brass',6); b.box((x,-1.6,5.2+hh),(4.6,.25,.25),'brass',None,.05)
    for sx in(-1,1):
        post(b,sx*11,-2,.8,17,.35,'white'); b.ball((sx*11,-2,17.3),.6,'gold',8,6); 
        P=[(sx*10.8,-2,16.2),(sx*8,-2,15.8),(sx*8.4,-2,14.2),(sx*7.6,-2,12.6),(sx*10.8,-2,12.4)]; b.prism([(p[0],p[2]) for p in P],.15,'coral' if sx>0 else 'blue',c=(0,-2,0))
    A('Podio',b,g)
    # farol
    b,g=two(); b.lathe([(13,-6),(12.6,1.2),(11.4,2)],'stone',14); H=62; n=7
    for k in range(n):
        t0,t1=k/n,(k+1)/n; r0,r1=lerp(8,4.7,t0**.85),lerp(8,4.7,t1**.85); b.lathe([(r0+.12*(k%2),2+H*t0),(r1+.12*(k%2),2+H*t1)],'red' if k%2 else 'white',18,cap=(False,k==n-1),t=(.25,.85))
    z=2+H; b.lathe([(4.8,z-1.6),(6.9,z-.2),(6.9,z+.5)],'stoneD',18); 
    for k in range(14): a=k*math.pi/7; b.cyl((6.5*math.cos(a),6.5*math.sin(a),z+.4),(6.5*math.cos(a),6.5*math.sin(a),z+3.2),.11,'metalD',n=5)
    for zz in(1.8,3.2): b.tube([(6.5*math.cos(a),6.5*math.sin(a),z+zz) for a in[k*math.pi/9 for k in range(19)]],.11,'metalD',5,(False,False))
    b.lathe([(3.6,z+.4),(3.6,z+1.4)],'red',12); g.lathe([(2.0,z+1.4),(2.5,z+4),(2.0,z+6.6)],'neonY',12)
    for k in range(8): a=k*math.pi/4; b.cyl((3.4*math.cos(a),3.4*math.sin(a),z+1.3),(3.4*math.cos(a),3.4*math.sin(a),z+7),.16,'metalD',n=5)
    b.lathe([(4.6,z+6.9),(4.4,z+7.3),(3.2,z+9),(1.2,z+10.6),(.5,z+11.2),(.5,z+12),(.12,z+12.2),(.08,z+15)],'red',14); door(b,(0,7.95,2),3.8,7,'navy')
    for k,zz in enumerate((20,34,48)): 
        r=lerp(8,4.7,((zz-2)/H)**.85); a=math.radians([60,130,40][k]); window(b,g,(math.cos(a)*r*.985,math.sin(a)*r*.985,zz),1.8,3,'y',1) if False else None
        window(b,g,(0,r*.99,zz),1.8,3,'y',1)
    A('Farol',b,g,24)
    # píer
    b=MB(); deck(b,-8,8,-5,5,0)
    for x in(-6.5,6.5):
        for y in(-4.6,4.6): post(b,x,y,-22,1.7,.5); b.lathe([(.62,.9),(.66,1.0),(.66,1.3),(.62,1.4)],'rope',8,c=(x,y,0))
        b.box((x,0,-.55),(.7,10,.7),'woodD',None,.08); b.tube([(x,-4.6,-1),(x,4.6,-7)],.2,'woodD',5)
    for y in(-4,4): b.box((0,y,-.4),(16,.5,.45),'wood',None,.06)
    A('Pier_Trecho',b)
    b=MB(); deck(b,-13,13,-11,11,0)
    for x in(-12,0,12):
        for y in(-10,10): post(b,x,y,-22,1.9,.55); b.lathe([(.67,1.0),(.72,1.1),(.72,1.5),(.67,1.6)],'rope',8,c=(x,y,0))
        b.box((x,0,-.55),(.7,22,.7),'woodD',None,.08)
    A('Pier_Ponta',b)
    b=MB(); 
    for k in range(5): b.box((0,-k*1.3,-.5-k*.95),(9.5,1.5,.35),'plank',None,.06,'x')
    for x in(-4.4,4.4): b.box((x,-2.6,-2.6),(.5,7.2,.6),'woodD',rot(36,0,0),.08)
    A('Pier_Escada',b)
    # props
    b=MB(); barrel(b,(0,0,0)); A('Barril',b)
    b=MB(); crate(b,(0,0,0),2.6); A('Caixote',b)
    b=MB(); crate(b,(0,0,0),2.8,0,'silver',1.5); A('CaixaPeixe_A',b)
    b=MB(); crate(b,(0,0,0),2.8,0,'coral',1.5); A('CaixaPeixe_B',b)
    b,g=two(); lamp(b,g,(0,0,0)); A('Poste',b,g)
    b=MB(); 
    for z in(2,): b.box((0,0,z),(6,1.9,.35),'plank',None,.08,'x')
    b.box((0,-1,3.4),(6,.3,1.3),'plank',rot(12,0,0),.08,'x')
    for x in(-2.4,2.4): b.box((x,0,1),(.4,1.7,1.9),'metalD',None,.08); b.box((x,-.95,2.9),(.35,.3,2.2),'metalD',rot(12,0,0),.05)
    A('Banco',b)
    b=MB()
    for k in range(4): r=1.25-.12*k; b.tube([(r*math.cos(a),r*math.sin(a),.2+k*.34) for a in[i*math.pi/7 for i in range(15)]],.2,'rope',6,(False,False))
    A('Corda',b,50)
    b=MB(); 
    for x in(-4,4): post(b,x,0,0,7.4,.25); 
    b.cyl((-4.6,0,7),(4.6,0,7),.18,'wood',n=6)
    for i in range(9): x=-3.6+i*.9; b.tube([(x,0,7),(x+.15,.5,4),(x+.3,1.3,.6)],.07,'net',4)
    for k in range(6): z=6.2-k*1.0; b.tube([(-3.7,.12+k*.17,z),(0,.3+k*.2,z-.5),(3.8,.12+k*.17,z)],.06,'net',4)
    for i in range(5): b.ball((-3.4+i*1.7,.05,7.05),.36,'coral' if i%2 else 'yellow',7,5)
    A('RedeSecando',b)
    b,g=two(); b.lathe([(.3,-3),(1.5,-1),(2.2,.1),(2.3,.8),(1.9,1.4),(1.0,1.7)],'red',12); b.lathe([(2.33,.25),(2.36,.3),(2.34,.85),(2.28,.9)],'white',12)
    for k in range(4): a=k*math.pi/2+.4; b.tube([(1.2*math.cos(a),1.2*math.sin(a),1.4),(.5*math.cos(a),.5*math.sin(a),5)],.11,'metal',5)
    b.lathe([(.8,5),(.8,5.2)],'metalD',8); g.lathe([(.45,5.2),(.55,5.7),(.3,6.2)],'neonY',8); b.lathe([(.6,6.2),(.1,6.7)],'red',8); A('BoiaNavegacao',b,g)
    b=MB(); post(b,0,0,0,8,.3); 
    for k,(z,c,s) in enumerate([(7,'woodL',1),(5.4,'teal',-1),(3.8,'coral',1)]): b.prism([(s*-2,z-.6),(s*2.2,z-.6),(s*3.1,z),(s*2.2,z+.6),(s*-2,z+.6)],.3,c,c=(0,.25,0))
    A('Placa',b)
    b=MB(); b.tube([(0,0,.3),(0,0,6.4)],.35,'metalD',7); b.tube([(-2.6,0,2.6),(-2,0,.9),(0,0,.1),(2,0,.9),(2.6,0,2.6)],[.1,.4,.5,.4,.1],'metalD',7); b.tube([(-1.7,0,5.2),(1.7,0,5.2)],.28,'metalD',6); b.tube([(.6*math.cos(a),0,7+.6*math.sin(a)) for a in[i*math.pi/5 for i in range(11)]],.16,'metalD',5,(False,False))
    A('Ancora',b)
    b=MB(); 
    P=[V((-15+30*i/12,0,-2.6*math.sin(math.pi*i/12))) for i in range(13)]; b.tube(P,.06,'rope',4)
    for i in range(12): p=P[i].lerp(P[i+1],.5); c=['coral','yellow','teal','white','blue'][i%5]; b.prism([(p.x-.85,p.z),(p.x+.85,p.z),(p.x,p.z-1.9)],.08,c)
    A('Bandeirinhas',b)
    b=MB(); b.box((0,0,.9),(3,2.4,1.6),'wood',None,.1); 
    for i in range(7): b.tube([(-1.4+i*.47,-1.2,1.7),(-1.4+i*.47,0,2.6),(-1.4+i*.47,1.2,1.7)],.07,'rope',4)
    for y in(-.6,0,.6): b.tube([(-1.5,y,2.45-abs(y)*.5),(1.5,y,2.45-abs(y)*.5)],.06,'rope',4)
    A('ArmadilhaCaranguejo',b)
    b=MB(); b.lathe([(.8,0),(1.1,1.4),(1.25,1.5),(1.2,1.8),(1.0,1.7)],'coral',10); 
    for i in range(8): a=i*.8;k=V((math.cos(a),math.sin(a),0));b.leaf([k*.2+V((0,0,1.6)),k*.9+V((0,0,3)),k*1.7+V((0,0,2.8))],[.15,.42,.03],'leaf',fold=.3)
    b.ball((0,0,2.9),.5,'pink',7,5); A('VasoPlanta',b,50)
    b=MB(); b.box((0,0,0),(8,24,.6),'plank',None,.1,'y') if False else deck(b,-4,4,-12,12,0,'plank',20,'y'); 
    for x in(-3.9,3.9): 
        for y in(-11,-4,4,11): post(b,x,y,-1,3.4,.22)
        b.tube([(x,-11,3.1),(x,-7.5,2.6),(x,-4,3.1),(x,0,2.6),(x,4,3.1),(x,7.5,2.6),(x,11,3.1)],.12,'rope',5)
    A('Ponte',b)
    # ===== Ilha Coralina
    for n,wc,rc,dc in[('CabanaTropical_A','yellow','thatch','turq'),('CabanaTropical_B','pink','thatch','yellow'),('CabanaTropical_C','turq','thatch','magenta')]:
        b,g=two(); 
        for x in(-6.4,6.4):
            for y in(-5.4,5.4): post(b,x,y,-4,2.6,.5,'trunk')
        deck(b,-9,9,-7.5,9.5,2.6,ax='x'); o=b.m;og=g.m; b.m=T(0,0,2.7);g.m=T(0,0,2.7); walls(b,13.4,11.4,0,8.4,wc,'woodL','woodL')
        for k in range(4): z=8+k*2.0; r=11.6-k*2.7; b.lathe([(r,z-1.0),(r+.25,z-.5),(max(.6,r-3.1),z+2.2)],'thatch',14,t=(.0,1))
        b.lathe([(1.4,15.6),(1.6,16.2),(.1,17.6)],'wood',10); door(b,(-2.8,5.7,0),3.6,6.6,dc,0,'woodL'); window(b,g,(3.2,5.7,4.4),3,3,'y',1,dc,'woodL')
        for sx in(-1,1): window(b,g,(sx*6.7,0,4.4),2.8,3,'x',sx,dc,'woodL')
        b.m=o;g.m=og
        for k in range(3): b.box((-2.8,10.2+k*1.2,2.1-k*.8),(4.6,1.4,.35),'plank',None,.06,'x')
        for x in(-8.7,0,8.7): post(b,x,9.2,2.6,6,.2,'trunk')
        b.tube([(0,9.2,5.6),(4.4,9.2,5.1),(8.7,9.2,5.6)],.12,'rope',5); A(n,b,g)
    for n,c1,sg,ex in[('LojaEquipamentos','coral','hook',0),('LojaIscasTropicais','lime','bait',1),('Reparo','sky','boat',2)]:
        b,g=two(); deck(b,-9,9,-7,8,.6)
        for x in(-8,8):
            for y in(-6,6.6): post(b,x,y,0,10,.4,'trunk')
        b.box((0,-6.2,5),(16.6,.5,9.2),c1,None,.08); 
        for x in(-8.2,8.2): b.box((x,-2,4),(.4,8,7),c1,None,.08)
        for sgn in(-1,1):
            for r in range(3): b.box((0,sgn*(1.5+r*2.9),13.4-r*1.65),(20,3.8,.7),'thatch',rot(-sgn*29,0,0),.2,'y',(.15+.1*(r%2),.95))
        b.box((0,0,14.3),(20.6,1.4,.9),'thatch',None,.3); b.box((0,4.4,2.4),(13,2.2,3.4),'woodL',None,.1); b.box((0,4.5,4.3),(14,2.8,.4),'plank',None,.1,'x'); sign(b,(0,9.7,9.0),sg,'cream',6.4,3.2)
        for x in(-5,5): b.tube([(x,2,11),(x,2,9.6)],.05,'metalD',4); g.lathe([(.4,8.6),(.65,9.1),(.35,9.6)],'neonY',8,c=(x,2,0))
        for k in range(5):
            x=-6+k*3
            if ex==0: b.tube([(x,-5.7,1.2),(x+.3,-5.6,5),(x+.7,-5.5,8.6)],[.15,.1,.04],['coral','lime','yellow','blue','purple'][k],5); b.cyl((x+.1,-5.6,2.6),(x+.1,-5.2,2.6),.3,'metal',n=8)
            if ex==1: b.lathe([(.5,4.5),(.62,4.7),(.62,5.6),(.42,5.8)],'glass',8,c=(x*.9,4.5,0)); b.ball((x*.9,4.5,5.1),.5,['orange','pink','lime','neonC','yellow'][k],7,5)
            if ex==2 and k<3: b.box((x*1.0+1,-5.5,4+k%2),(.5,.3,2.6),'metal',None,.06); b.ball((x+1,-5.5,5.4+k%2),.5,'metal',7,5)
        if ex==2:
            b.box((11.5,0,1),(1,8,1.4),'woodD',None,.1);b.box((16.5,0,1),(1,8,1.4),'woodD',None,.1); hull(b,T(14,0,3.0)@rot(0,0,0),7,2.4,1.8,'turq','white')
        A(n,b,g)
    b,g=two() # mirante
    for x in(-6,6):
        for y in(-6,6): b.tube([(x*1.15,y*1.15,-6),(x,y,20)],[.6,.5],'trunk',8)
    for z in(6,13): 
        for s1 in(-1,1): b.tube([(-6.4,s1*6.4,z-3),(6.4,s1*6.4,z+3)],.25,'wood',5); b.tube([(s1*6.4,6.4,z-3),(s1*6.4,-6.4,z+3)],.25,'wood',5)
    deck(b,-8.5,8.5,-8.5,8.5,14.4)
    for s1 in(-1,1):
        b.box((0,s1*8.2,17.4),(16.8,.35,.35),'woodL',None,.06); b.box((s1*8.2,0,17.4),(.35,16.8,.35),'woodL',None,.06)
        for k in range(7): b.box((-8+k*2.67,s1*8.2,16),(.25,.25,2.8),'woodL',None,.03); 
        for k in range(5): b.box((s1*8.2,-5.3+k*2.67,16),(.25,.25,2.8),'woodL',None,.03)
    for k in range(3): z=21.5+k*2; r=11-k*3.2; b.lathe([(r,z-1),(r+.2,z-.4),(max(.5,r-3.6),z+2.4)],'thatch',12)
    for k in range(13): b.box((0,9.2+(12-k)*1.35,1.2+k*1.08),(4.4,1.5,.35),'plank',None,.05,'x')
    for x in(-2.1,2.1): b.box((x,17.2,7.2),(.4,21,.6),'woodD',rot(-38.7,0,0),.06)
    b.tube([(0,-7,14.6),(0,-7,18.4)],[.4,.15],'brass',6); b.tube([(0,-6,18.6),(0,-9.4,19.4)],[.3,.45],'brass',8); b.tube([(0,0,23),(0,0,21)],.05,'metalD',4); g.lathe([(.5,19.6),(.8,20.2),(.4,21)],'neonY',8); A('Mirante',b,g)
    return O
def hull(b,m,L,W,H,c1,c2,n=9,trans=.75,rake=.35,sheer=.5):
    """casco aberto genérico (proa em +Y)"""
    o=b.m;b.m=o@m; out=[];inn=[]
    for k in range(n):
        t=k/(n-1); y=-L/2+L*t; w=W/2*(lerp(trans,1,min(1,t/.35)) if t<.35 else max(.02,(1-((t-.35)/.65)**2.6))); z1=H+sheer*t*t*1.6; y2=y+rake*t*t*2
        zb=.0+ (max(0,t-.7)/.3)**2*H*.45
        P=lambda k2:[V((-w*k2,y2,z1)),V((-w*.98*k2,y+.0,lerp(zb,z1,.5))),V((-w*.80*k2,y,lerp(zb,z1,.10))),V((0,y,zb)),V((w*.80*k2,y,lerp(zb,z1,.10))),V((w*.98*k2,y,lerp(zb,z1,.5))),V((w*k2,y2,z1))]
        out.append(P(1)); q=P(.88); inn.append([p+V((0,0,0 if i in(0,6) else .16)) for i,p in enumerate(q)])
    N=7
    b.loft(out,lambda i:c2 if (i%6) in(0,5) else c1,(False,False),False); 
    # fecha popa, interior e borda
    vs=[p for l in inn for p in l]; fs=[[i*N+j,(i+1)*N+j,(i+1)*N+j+1,i*N+j+1] for i in range(n-1) for j in range(6)]; b.add(vs,fs,c2 if c2 not in('white',) else 'woodL')
    b.add(out[0],[list(range(7))],c2); b.add(inn[0],[list(range(7))[::-1]],'woodL')
    for s in(0,6): b.tube([lerp(out[k][s],inn[k][s],.5)+V((0,0,.05)) for k in range(n)],W*.045,c2,6)
    b.tube([out[0][0],out[0][6]],W*.04,c2,6)
    b.m=o
if __name__=='__main__':
    reset(); O=vila()
    for o in O.values(): bpy.context.scene.collection.objects.link(o)
    L=[[o]+([O[n+'_Luz']] if n+'_Luz' in O else []) for n,o in O.items() if not n.endswith('_Luz')]
    for i in range(0,len(L),20): sheet(L[i:i+20],f'/root/art/out/vila{i//20}.png',5,(1700,1300),samples=12,el=22)
    print({n:tris(o) for n,o in O.items()})
