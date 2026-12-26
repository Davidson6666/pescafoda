from lib import *
from fish import skin,chain,fin,eye
import cairocffi as C
def leviata():
    L=26; b=MB(); g=MB(); n=16; N=9
    nm=['Spine_0%d'%i for i in range(1,8)]+['Tail_Base','Tail_Tip']; ys=[9.2,6.6,4.2,1.8,-.6,-3,-5.6,-8.4,-11.4,-15]; names,wf=chain(ys,tuple(nm))
    b.bone=g.bone=lambda p,w:wf(w.y)
    # corpo: (y, topo, base, largura)
    R=[(9.4,1.45,1.25,1.2),(8.2,1.55,1.4,1.3),(6.6,1.55,1.5,1.35),(5.2,1.95,1.85,1.7),(3.4,2.15,2.1,1.9),(1.4,2.1,2.05,1.85),(-.6,1.85,1.8,1.6),(-2.8,1.55,1.5,1.32),(-5,1.22,1.18,1.02),(-7.4,.92,.88,.75),(-9.8,.62,.6,.5),(-12,.36,.35,.28)]
    def pat(k,j):
        a=math.cos(2*math.pi*(j+1)/n)
        if a>.72: return 'navy' if k%2 else 'abyss'
        if a>.15: return 'abyss'
        if a>-.35: return 'teal' if (k+j)%2 else 'navy'
        return 'turq' if k%2 else 'cream'
    P=[];C2=[]
    for i in range(len(R)-1): # anéis de escama: degrau
        y,u,d,w=R[i]; y2,u2,d2,w2=R[i+1]; P+=[(y,u*.93,d*.95,w*.93),(lerp(y,y2,.86),lerp(u,u2,.86)*1.05,lerp(d,d2,.86)*1.03,lerp(w,w2,.86)*1.05)]
    P.append(R[-1]); loops=[[V((math.sin(2*math.pi*(j+.5)/n)*w,y,math.cos(2*math.pi*(j+.5)/n)*(u if math.cos(2*math.pi*(j+.5)/n)>0 else d))) for j in range(n)] for y,u,d,w in P]
    b.loft(loops,lambda i:pat(i//n//2,i%n),(True,True),True,'z',(.05,1))
    # cabeça (osso Spine_01) e mandíbula
    b.bone='Spine_01';g.bone='Spine_01'
    H=[(9.2,1.5,.5,1.35),(10.6,1.75,.45,1.6),(12,1.5,.35,1.45),(13.4,1.0,.25,1.05),(14.6,.72,.2,.72),(15.3,.35,.12,.35)]
    b.loft([[V((math.sin(2*math.pi*(j+.5)/12)*w,y,.35+math.cos(2*math.pi*(j+.5)/12)*(u if math.cos(2*math.pi*(j+.5)/12)>0 else d))) for j in range(12)] for y,u,d,w in H],lambda i:'abyss' if (i%12) in(0,1,10,11) else 'navy' if (i%12) in(2,9,3,8) else 'teal',(True,True))
    for s in(-1,1):
        b.tube([(s*.8,10.8,1.7),(s*1.5,9.6,3.2),(s*1.7,8.0,4.4),(s*1.3,6.6,5.0)],[.34,.27,.18,.03],'gold',7); b.tube([(s*1.45,9.4,3.4),(s*2.4,8.8,4.2),(s*2.8,8.0,4.4)],[.2,.13,.02],'gold',6); b.tube([(s*1.2,11.2,1.6),(s*1.9,10.6,2.3),(s*2.3,9.8,2.6)],[.22,.14,.02],'gold',6)
        b.tube([(s*.5,14.6,.3),(s*1.5,15.6,-.3),(s*2.4,14.8,-1.2),(s*2.9,13.2,-1.5)],[.12,.1,.07,.01],'turq',5)
        b.ball((s*1.32,11.9,1.05),(.34,.55,.42),'gold',9,6); g.ball((s*1.5,11.98,1.05),(.26,.42,.31),'neonC',9,6,t=(.6,1)); b.ball((s*1.72,12.06,1.05),(.07,.12,.24),'eye',6,5)
        b.box((s*1.0,12.1,1.62),(.7,1.7,.32),'gold',rot(14,s*18,0),.1)
        for k in range(6): b.cyl((s*(1.12-.12*k),10.9+k*.72,.12),(s*(1.12-.12*k),10.95+k*.72,-.55),.13,'white',.01,5)
    b.bone='Jaw'
    J=[(9.6,.1,.75,1.2),(11,.1,.7,1.25),(12.6,.08,.55,1.0),(14.2,.06,.35,.55),(14.8,.04,.18,.25)]
    b.loft([[V((math.sin(2*math.pi*(j+.5)/10)*w,y,-.42+math.cos(2*math.pi*(j+.5)/10)*(u if math.cos(2*math.pi*(j+.5)/10)>0 else d))) for j in range(10)] for y,u,d,w in J],lambda i:'magenta' if (i%10) in(0,1,8,9) else 'teal',(True,True))
    for s in(-1,1):
        for k in range(5): b.cyl((s*(1.0-.13*k),10.8+k*.75,-.36),(s*(1.0-.13*k),10.85+k*.75,.2),.11,'white',.01,5)
        b.tube([(s*.4,13.6,-.8),(s*.7,13.4,-2),(s*.5,12.6,-2.8)],[.12,.08,.01],'gold',5)
    # velas e nadadeiras
    b.bone=lambda p,w:wf(w.y); 
    def sail(y0,y1,h,k0,col,m=9,base=1.6):
        for k in range(m):
            t=k/(m-1); y=lerp(y0,y1,t); hh=h*math.sin(math.pi*(.18+.75*t))**.8; zz=np.interp(-y,[-r[0] for r in R],[r[1] for r in R])
            b.tube([(0,y,zz*.8),(0,y-hh*.35,zz+hh*.7),(0,y-hh*.75,zz+hh)],[.13,.09,.02],'gold',5)
            if k<m-1:
                t2=(k+1)/(m-1); y2=lerp(y0,y1,t2); h2=h*math.sin(math.pi*(.18+.75*t2))**.8; z2=np.interp(-y2,[-r[0] for r in R],[r[1] for r in R])
                b.prism([(y,zz*.8),(y-hh*.35,zz+hh*.66),(y-hh*.68,zz+hh*.9),(lerp(y-hh*.7,y2-h2*.7,.5)+.1,lerp(zz+hh,z2+h2,.5)-.35*h/3),(y2-h2*.62,z2+h2*.82),(y2-h2*.32,z2+h2*.6),(y2,z2*.8)],.07,col,ax='x',t=(0,1))
    sail(7.6,-6.5,3.4,0,'magenta',11)
    for s,p in((-1,'Left'),(1,'Right')):
        fb='Fin_'+p; b.bone=fb
        root=V((s*1.6,4.0,-.5)); T0=[(s*2.0,1.2,.0),(1,0,0)]
        rays=[(5.6,2.2,.4),(6.6,.2,.2),(6.6,-2.0,-.1),(5.6,-3.8,-.3),(3.8,-4.8,-.4)]
        tips=[root+V((s*a,q-1.0,r)) for a,q,r in rays]
        for k,t in enumerate(tips): b.tube([root+V((0,-.35*k,0)),root.lerp(t,.55)+V((0,0,.35)),t],[.24,.15,.02],'gold',5)
        for k in range(len(tips)-1):
            A,B=tips[k],tips[k+1]; r0,r1=root+V((0,-.35*k,0)),root+V((0,-.35*(k+1),0)); m0,m1=root.lerp(A,.55)+V((0,0,.3)),root.lerp(B,.55)+V((0,0,.3)); mid=A.lerp(B,.5).lerp(root,.14)
            vs=[r0,m0,A,mid,B,m1,r1]; b.add(vs,[[0,1,5,6],[1,2,3],[1,3,5],[3,4,5]],'magenta' if k%2 else 'purple','x' if s>0 else 'x',(.1,1) if s>0 else (1,.1)); b.add(vs,[[6,5,1,0],[3,2,1],[5,3,1],[5,4,3]],'purple','x',(.1,1) if s>0 else (1,.1))
    b.bone=lambda p,w:wf(w.y)
    for a in(-52,-26,0,26,52): # leque da cauda
        r=math.radians(a); d=V((0,-math.cos(r),math.sin(r))); b.tube([(0,-11.6,0),V((0,-11.6,0))+d*3,V((0,-11.6,0))+d*5.4],[.2,.13,.02],'gold',5)
    for k in range(4):
        r0,r1=[math.radians(-52+26*q) for q in(k,k+1)]; p=lambda r,l:(-11.6-math.cos(r)*l,math.sin(r)*l)
        b.prism([p(r0,.3),p(r0,4.9),p((r0+r1)/2,4.3),p(r1,4.9),p(r1,.3)],.08,'magenta' if k%2 else 'purple',ax='x',g='y',t=(1,.1))
    g.bone=lambda p,w:wf(w.y)
    for s in(-1,1):
        for k in range(12):
            y=7.4-k*1.45; w=np.interp(-y,[-r[0] for r in R],[r[3] for r in R])*1.09; g.ball((s*w*.985,y,.25),(.09,.42-.02*k,.17-.008*k),'neonC',8,5)
    for k in range(9): y=6.4-k*1.45; z=np.interp(-y,[-r[0] for r in R],[r[2] for r in R]); g.ball((0,y,-z*1.02),(.34-.02*k,.4,.08),'neonC',8,4)
    bn={};pr=None
    for i,x in enumerate(nm): bn[x]=((0,ys[i],0),(0,ys[i+1],0),pr);pr=x
    bn['Jaw']=((0,9.8,-.3),(0,14,-.5),'Spine_01')
    for s,p in((-1,'Left'),(1,'Right')): bn['Fin_'+p]=((s*1.6,4,-.5),(s*6,2.5,-.3),'Spine_02' if False else 'Spine_03')
    A=skin(b,'Leviata',bn,36); G=skin(g,'Leviata_Brilho',{k:v for k,v in bn.items()},50); return A,G
def effects():
    O={}
    b=MB(); b.lathe([(.03,-.95),(.1,-.9),(.12,-.55),(.5,-.35),(.62,-.02),(.62,.02),(.5,.36),(.16,.52),(.12,.6)],'red',12,cols=['woodL','woodL','red','red','white','white','white','brass']); b.lathe([(.63,-.05),(.665,-.03),(.665,.05),(.63,.07)],'cream',12); b.cyl((0,0,.55),(0,0,1.35),.055,'woodL',.045,6); b.ball((0,0,1.42),.13,'neonY',8,6); O['Boia']=b.obj('Boia',35)
    b=MB(); P=[V((.0,0,.55)),V((0,0,-.35)),V((0,.12,-.62)),V((0,.36,-.7)),V((0,.56,-.55)),V((0,.58,-.28))]; b.tube(P,[.055,.06,.065,.065,.06,.02],'silver',7); b.prism([(.5,-.32),(.42,-.42),(.6,-.05)] and [(.46,-.40),(.66,-.40),(.585,-.1)],.05,'silver',ax='x'); b.tube([(.11*math.cos(a),0,.66+.11*math.sin(a)) for a in[i*math.pi/4 for i in range(9)]],.03,'silver',5,(False,False)); O['Anzol']=b.obj('Anzol',40)
    # coroa de água
    b=MB(); n=26; R=random.Random(3); lo=[];mi=[];hi=[]
    for j in range(n):
        a=2*math.pi*j/n; pk=(1.0+R.uniform(-.15,.35)) if j%2 else .48; c,s=math.cos(a),math.sin(a); lo.append(V((c*.62,s*.62,0)));mi.append(V((c*.80,s*.80,.42)));hi.append(V((c*(.95+.22*pk),s*(.95+.22*pk),.42+pk*.75)))
    b.loft([lo,mi,hi],lambda i:'white' if i>=n else 'glass',(False,False),True,'z',(.2,1),True)
    for j in range(1,n,2): b.ball(hi[j]+V((hi[j].x*.1,hi[j].y*.1,.17)),(.075,.075,.1),'white',6,4)
    O['CoroaAgua']=b.obj('CoroaAgua',60)
    b=MB(); m=18; L=[]
    for k in range(9):
        t=k/8; r=lerp(1,.34,min(1,t*1.5))*(1+.0*t) if t<.7 else lerp(.34,.75,(t-.7)/.3)
        L.append([V((math.cos(2*math.pi*j/m+t*1.4)*r*(1+.14*math.sin(j*3+k)),math.sin(2*math.pi*j/m+t*1.4)*r*(1+.14*math.sin(j*3+k)),t*4+(R.uniform(-.1,.55) if k==8 else 0))) for j in range(m)])
    b.loft(L,lambda i:'white' if (i%m)%3==0 or i>=7*m else 'glass',(False,False),True,'z',(.1,1),True); O['ColunaAgua']=b.obj('ColunaAgua',70)
    b=MB(); S=[(.80,0),(.90,.10),(.975,.17),(1.0,.12),(1.0,0)]; m=40
    b.loft([[V((math.cos(2*math.pi*j/m)*r,math.sin(2*math.pi*j/m)*r,z*(1+.35*math.sin(j*2.3)))) for j in range(m)] for r,z in S],lambda i:'white' if i>=2*m else 'glass',(False,False),True,'z',(.3,1)); O['OndaAnel']=b.obj('OndaAnel',70)
    return O
def textures():
    W='/root/art/out/'
    def surf(n): s=C.ImageSurface(C.FORMAT_ARGB32,n,n); return s,C.Context(s)
    def arr(s): a=np.frombuffer(s.get_data(),np.uint8).reshape(s.get_height(),s.get_width(),4).astype(float).copy(); return a
    import cv2
    def save(name,alpha,rgb=None):
        h,w=alpha.shape; o=np.full((h,w,4),255,np.uint8)
        if rgb is not None: o[...,:3]=rgb
        o[...,3]=np.clip(alpha,0,255); cv2.imwrite(W+name,o)
    # gota
    s,c=surf(128); c.set_source_rgba(1,1,1,1); c.move_to(64,10); c.curve_to(76,42,100,62,100,82); c.arc(64,82,36,0,math.pi); c.curve_to(28,62,52,42,64,10); c.fill(); a=arr(s)[...,3]; 
    yy,xx=np.mgrid[0:128,0:128]; hl=np.clip(1-np.hypot((xx-52)/9,(yy-78)/15),0,1); save('T_Gota.png',a*(.62+.38*np.clip(np.hypot(xx-64,yy-80)/40,0,1)**2)+hl*140)
    # raios
    n=512;yy,xx=np.mgrid[0:n,0:n];r=np.hypot(xx-255.5,yy-255.5)/256;th=np.arctan2(yy-255.5,xx-255.5); f=np.zeros((n,n)); R=random.Random(8)
    for k in range(22): t0=k*2*math.pi/22+R.uniform(-.08,.08);w=R.uniform(.03,.085);d=np.abs((th-t0+math.pi)%(2*math.pi)-math.pi); f=np.maximum(f,np.clip(1-d/w,0,1)**.8*R.uniform(.5,1))
    save('T_Raios.png',f*np.clip(1-r,0,1)**1.1*np.clip((r-.05)*8,0,1)*255)
    # selo das marés: desenho próprio
    s,c=surf(1024); c.translate(512,512); c.set_source_rgba(1,1,1,1); c.set_line_cap(C.LINE_CAP_ROUND)
    def circ(r,w): c.set_line_width(w); c.new_path(); c.arc(0,0,r,0,2*math.pi); c.stroke()
    circ(496,9);circ(470,3);circ(352,7);circ(338,2.5)
    for ring,(rr,am,nn,w) in enumerate([(412,30,18,11),(412,30,18,4)]): # coroa de ondas
        c.new_path()
        for i in range(721): t=i*math.pi/360; q=rr+am*(.62 if ring else 1)*math.sin(nn*t+ring*1.9); (c.move_to if i==0 else c.line_to)(math.cos(t)*q,math.sin(t)*q)
        c.set_line_width(w); c.stroke()
    for k in range(48): t=k*math.pi/24; L1=486 if k%4 else 452; c.set_line_width(4 if k%4 else 9); c.new_path(); c.move_to(math.cos(t)*492,math.sin(t)*492); c.line_to(math.cos(t)*L1,math.sin(t)*L1); c.stroke()
    for k in range(8): # pontas de bússola em forma de anzol/onda
        c.save(); c.rotate(k*math.pi/4); c.new_path(); q=1 if k%2==0 else .66; c.move_to(0,-326*q); c.curve_to(30*q,-210*q,60*q,-150*q,16*q,-92); c.line_to(-16*q,-92); c.curve_to(-60*q,-150*q,-30*q,-210*q,0,-326*q); (c.fill if k%2==0 else c.stroke)(); c.restore()
    circ(86,7);circ(70,3)
    for sg in(0,math.pi): # duas caudas girando
        c.save(); c.rotate(sg+.4); c.new_path(); c.move_to(52,0); c.curve_to(48,-44,-6,-58,-36,-24); c.curve_to(-12,-34,20,-22,14,2); c.curve_to(24,14,44,14,52,0); c.fill(); c.restore()
    a=arr(s)[...,3]; gl=cv2.GaussianBlur(a,(0,0),9)*.55; save('T_Selo.png',np.maximum(a,gl))
    # ícones 256: tensão alta, fuga, seguro, carretilha, anzol
    def icon(name,fn): s,c=surf(256); c.translate(128,128); c.set_source_rgba(1,1,1,1); c.set_line_cap(C.LINE_CAP_ROUND);c.set_line_join(C.LINE_JOIN_ROUND); fn(c); save(name,arr(s)[...,3])
    def f1(c): # linha arrebentando
        c.set_line_width(20); c.move_to(-96,70); c.curve_to(-60,20,-46,10,-22,14); c.stroke(); c.move_to(96,-70); c.curve_to(60,-20,46,-10,22,-14); c.stroke(); c.set_line_width(14)
        for a in(-2.2,-1.3,.9,1.8): c.move_to(math.cos(a)*34,math.sin(a)*34); c.line_to(math.cos(a)*74,math.sin(a)*74); c.stroke()
    def fishp(c,k=1): c.new_path(); c.move_to(-78*k,0); c.curve_to(-50*k,-52*k,20*k,-52*k,52*k,-8*k); c.line_to(92*k,-44*k); c.line_to(82*k,0); c.line_to(92*k,44*k); c.line_to(52*k,8*k); c.curve_to(20*k,52*k,-50*k,52*k,-78*k,0)
    def f2(c): c.save(); c.translate(-18,0); fishp(c,.86); c.fill(); c.restore(); c.set_line_width(13); [ (c.move_to(82,y),c.line_to(112,y),c.stroke()) for y in(-30,0,30)]
    def f3(c): c.set_line_width(26); c.move_to(-70,6); c.line_to(-20,54); c.line_to(76,-52); c.stroke()
    def f4(c):
        c.set_line_width(18); c.arc(0,0,78,0,2*math.pi); c.stroke(); c.arc(0,0,22,0,2*math.pi); c.fill(); c.set_line_width(12); [ (c.new_path(),c.arc(math.cos(a)*48,math.sin(a)*48,9,0,7),c.fill()) for a in[k*1.2566 for k in range(5)]]; c.set_line_width(18); c.move_to(56,56); c.line_to(100,100); c.stroke()
    def f5(c): c.set_line_width(20); c.arc(18,-92,14,0,7); c.set_line_width(11); c.stroke(); c.set_line_width(20); c.move_to(18,-72); c.line_to(18,34); c.curve_to(18,104,-84,104,-84,30); c.stroke(); c.move_to(-84,20); c.line_to(-106,48); c.stroke()
    def f6(c): c.save(); fishp(c,1.1); c.set_line_width(12); c.stroke(); c.restore(); c.select_font_face('DejaVu Sans',C.FONT_SLANT_NORMAL,C.FONT_WEIGHT_BOLD); c.set_font_size(84); c.move_to(-46,30); c.show_text('?')
    for n_,f in(('I_Rompe',f1),('I_Foge',f2),('I_Seguro',f3),('I_Carretilha',f4),('I_Anzol',f5),('I_Peixe',f6)): icon(n_+'.png',f)
if __name__=='__main__':
    reset(); textures(); A,G=leviata(); E=effects()
    for o in E.values(): bpy.context.scene.collection.objects.link(o)
    sheet([[A[1],G[1]]]+list(E.values()),'/root/art/out/pesca.png',3,(1800,1150),samples=20,el=14)
    print(tris(A[1]),tris(G[1]),{k:tris(o) for k,o in E.items()})
    export(list(E.values()),'/mnt/user-data/outputs/mdl/Kit_PescaFX.glb')
    for nme,(ao,o) in(('Leviata',A),('Leviata_Brilho',G)):
        for q in bpy.context.scene.objects: q.select_set(False)
        ao.select_set(True);o.select_set(True); bpy.ops.export_scene.gltf(filepath=f'/mnt/user-data/outputs/mdl/{nme}.glb',use_selection=True,export_format='GLB',export_yup=True,export_animations=False)
    bpy.ops.file.pack_all(); bpy.ops.wm.save_as_mainfile(filepath='/mnt/user-data/outputs/mdl/Pesca_Leviata_e_Efeitos.blend',compress=True)
