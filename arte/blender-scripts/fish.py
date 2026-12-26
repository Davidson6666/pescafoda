from lib import *
def skin(b,name,bones,ang=50,mat=None,extra=None):
    """cria objeto + armadura. bones: {nome:(cabeça,cauda,pai)}"""
    me=bpy.data.meshes.new(name); me.from_pydata([tuple(p) for p in b.v],[],b.f); l=me.uv_layers.new(name='UVMap')
    for poly,u in zip(me.polygons,b.uv):
        poly.use_smooth=True
        for li,c in zip(poly.loop_indices,u): l.data[li].uv=c
    me.set_sharp_from_angle(angle=math.radians(ang)); me.materials.append(mat or material()); o=bpy.data.objects.new(name,me)
    ar=bpy.data.armatures.new('Rig_'+name); ao=bpy.data.objects.new('Rig_'+name,ar); bpy.context.scene.collection.objects.link(ao); bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active=ao; bpy.ops.object.mode_set(mode='EDIT')
    for n,(h,t,p) in bones.items():
        e=ar.edit_bones.new(n); e.head=h; e.tail=t; e.roll=0
        if p: e.parent=ar.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT'); vg={n:o.vertex_groups.new(name=n) for n in bones}
    first=list(bones)[0]
    for i,w in enumerate(b.w):
        w=w or [(first,1)]; w=[(w,1)] if isinstance(w,str) else w; s=sum(x for _,x in w) or 1
        for n,x in w:
            if x>1e-3: vg[n].add([i],x/s,'REPLACE')
    o.parent=ao; md=o.modifiers.new('Rig','ARMATURE'); md.object=ao; return ao,o
def chain(ys,pre=('Spine_01','Spine_02','Spine_03','Spine_04','Tail_Base','Tail_Tip')):
    """pesos suaves por posição Y ao longo da cadeia; ys decrescente (cabeça->cauda)"""
    names=pre[:len(ys)-1]; mids=[(ys[i]+ys[i+1])/2 for i in range(len(names))]
    def f(y):
        if y>=mids[0]: return [(names[0],1)]
        for i in range(len(mids)-1):
            if y>=mids[i+1]: k=(mids[i]-y)/(mids[i]-mids[i+1]); k=k*k*(3-2*k); return [(names[i],1-k),(names[i+1],k)]
        return [(names[-1],1)]
    return names,f
def eye(b,x,y,z,r,iris='eye',w='white',look=.15):
    for s in(-1,1):
        b.ball((s*x,y,z),(r*.55,r,r),w,9,7,t=(.8,1)); b.ball((s*(x+r*.34),y+r*look,z),(r*.36,r*.62,r*.62),iris,8,6); b.ball((s*(x+r*.62),y+r*.35,z+r*.3),r*.2,'white',5,4,t=(1,1))
def fin(b,out,col,x=0,th=.07,bone=None,m=None,g='z',t=(0,1),curve=0):
    """nadadeira plana no plano YZ"""
    o=b.m;b.m=o@(m or M.Identity(4)); bb=b.bone
    if bone: b.bone=bone
    b.prism(out,th,col,ax='x',c=(x,0,0),g=g,t=t); b.m=o;b.bone=bb
def fish(name,L=4,rings=None,pat=None,n=14,tail=None,tailc='orange',dorsal=None,dorc='orange',pect=None,pecc='orange',anal=None,ey=(.8,.3,.22),mouth='skinP',extra=None,ys=None,jaw=True,iris='eye',belly=None,ew='white'):
    """rings: (y, topo, base, meia-largura) normalizado por L"""
    b=MB(); ys=ys or [.5,.24,.08,-.08,-.24,-.38,-.62]; ys=[y*L for y in ys]; names,wf=chain(ys)
    b.bone=lambda p,w: wf(w.y)
    R=[tuple(v*L for v in r) for r in rings]; loops=[]
    for (y,u,d,w) in R:
        l=[]
        for j in range(n):
            a=2*math.pi*(j+.5)/n; sx,cz=math.sin(a),math.cos(a); l.append(V((sx*w,y,cz*(u if cz>0 else d)+ (0))))
        loops.append(l)
    def cf(i):
        if i>=(len(R)-1)*n: return pat(0 if i==(len(R)-1)*n else 1,0)
        k,j=divmod(i,n); a=2*math.pi*(j+1)/n; return pat((k+.5)/(len(R)-1),math.cos(a))
    b.loft(loops,cf,(True,True),True,'z',(.05,1))
    if tail: fin(b,[(y*L,z*L) for y,z in tail],tailc,th=.035*L*.6,g='y',t=(1,.1))
    for d,c in((dorsal,dorc),(anal,dorc)):
        if d: fin(b,[(y*L,z*L) for y,z in d],c,th=.02*L,bone=(lambda p,w:[('DorsalFin',1)] if (d is dorsal and False) else wf(w.y)))
    bn={}
    H=[(0,y,0) for y in ys]; pr=None
    for i,nm in enumerate(names): bn[nm]=(H[i],H[i+1],pr); pr=nm
    if pect:
        (px,py,pz,ang,out)=pect
        for s,nm in((-1,'Fin_Left'),(1,'Fin_Right')):
            bn[nm]=((s*px*L,py*L,pz*L),(s*(px+.12)*L,py*L-.08*L,pz*L-.05*L),names[1] if py<ys[1]/L else names[0])
            fin(b,[(y*L,z*L) for y,z in out],pecc,bone=nm,m=T(s*px*L,py*L,pz*L)@rot(0,-s*ang if s>0 else ang,0),th=.02*L)
    if ey: eye(b,ey[0]*L,ey[1]*L,ey[2]*L,ey[3]*L,iris,ew)
    if extra: extra(b,L,wf,bn)
    return skin(b,name,bn)
TAILF=[(-.36,.045),(-.60,.20),(-.545,.03),(-.545,-.03),(-.60,-.20),(-.36,-.045)]
TAILR=[(-.36,.05),(-.50,.16),(-.58,.13),(-.61,0),(-.58,-.13),(-.50,-.16),(-.36,-.05)]
PECT=[(.02,.02),(-.10,.05),(-.17,-.02),(-.15,-.09),(-.03,-.05)]
def glow(name,b,ao,parentbone=None): return b.obj(name,60)
def fishes():
    O={}
    def A(n,r): O[n]=r
    A('Sardinha_prateada',fish('Sardinha_prateada',3.4,[(.5,.012,.012,.01),(.47,.05,.05,.035),(.38,.095,.095,.062),(.22,.125,.13,.08),(.04,.125,.14,.082),(-.14,.10,.105,.062),(-.28,.06,.06,.035),(-.38,.035,.035,.018)],
        lambda t,a:'navy' if a>.6 else 'blue' if a>.25 else 'silver' if a>-.75 else 'white',tail=TAILF,tailc='blue',dorsal=[(.08,.12),(-.02,.23),(-.12,.13),(-.10,.10)],dorc='blue',anal=[(-.12,-.09),(-.18,-.16),(-.26,-.06)],pect=(.075,.2,-.03,55,PECT),pecc='silver',ey=(.052,.36,.02,.036)))
    def clownpat(t,a): return 'white' if (.20<t<.33 or .50<t<.66 or .84<t<.95) else 'black' if (.33<=t<.38 or .66<=t<.70 ) else 'orange'
    rc=[(.46,.02,.02,.015),(.44,.07,.07,.05),(.36,.13,.12,.085),(.27,.17,.16,.105),(.18,.195,.18,.115),(.10,.20,.19,.118),(.02,.195,.185,.112),(-.06,.18,.17,.10),(-.13,.155,.15,.085),(-.20,.12,.12,.065),(-.27,.085,.085,.045),(-.33,.065,.065,.03),(-.38,.06,.06,.022)]
    A('Peixe_palhaco',fish('Peixe_palhaco',2.8,rc,clownpat,tail=TAILR,tailc='orange',dorsal=[(.18,.18),(.10,.29),(0,.27),(-.05,.24),(-.13,.29),(-.22,.21),(-.22,.10)],dorc='orange',anal=[(-.02,-.17),(-.10,-.27),(-.2,-.22),(-.2,-.1)],pect=(.105,.14,-.04,50,[(y*1.25,z*1.4) for y,z in PECT]),ey=(.075,.35,.04,.045)))
    def puff(b,L,wf,bn):
        for i in range(34):
            q=i*2.4;h=math.asin(-.9+1.8*(i+.5)/34);d=V((math.cos(q)*math.cos(h),math.sin(q)*math.cos(h),math.sin(h)))
            if d.y>.62: continue
            p=V((d.x*.30*L,.05*L+d.y*.31*L,d.z*.28*L)); b.cyl(p*.96,p+d*.075*L,.022*L,'yellow',.002,5)
        b.lathe([(.04*L,0),(.065*L,.02*L),(.03*L,.04*L)],'skinP',8,c=(0,0,0)) if False else b.ball((0,.365*L,-.03*L),(.05*L,.03*L,.032*L),'skinP',8,5)
    A('Baiacu_lua',fish('Baiacu_lua',3.0,[(.37,.03,.03,.03),(.34,.12,.12,.13),(.26,.215,.215,.23),(.14,.275,.28,.295),(.02,.285,.29,.305),(-.10,.25,.255,.26),(-.20,.17,.17,.17),(-.28,.09,.09,.08),(-.36,.05,.05,.03)],
        lambda t,a:'purple' if a>.55 else 'navy' if a>.25 else 'cream',n=16,tail=[(y*.9-.02,z*.8) for y,z in TAILR],tailc='yellow',dorsal=[(-.10,.24),(-.18,.33),(-.27,.26),(-.24,.12)],dorc='yellow',anal=[(-.12,-.23),(-.2,-.31),(-.27,-.22),(-.24,-.12)],pect=(.29,.06,.0,70,PECT),pecc='yellow',ey=(.185,.25,.09,.06),extra=puff))
    # enguia
    def eel():
        b=MB();L=8;n=10; N=9; ys=[L/2-L*i/N for i in range(N+1)]; nm=['Spine_%02d'%(i+1) for i in range(N-1)]+['Tail_Tip']; _,wf=chain(ys,tuple(nm)); b.bone=lambda p,w:wf(w.y)
        K=22; pts=[(0,L/2-L*k/K,0) for k in range(K+1)]; rad=[.05]+[.30*min(1,(k/2.2)**.6)*(1-.72*max(0,(k/K-.35)/.65)**1.4) for k in range(1,K)]+[.02]; b.bone=lambda p,w:wf(w.y)
        loops=[[V((math.sin(2*math.pi*(j+.5)/n)*r*.8,p[1],math.cos(2*math.pi*(j+.5)/n)*r*1.15)) for j in range(n)] for p,r in zip(pts,rad)]
        b.loft(loops,lambda i:('abyss' if (i%n) in(0,n-1) else 'navy' if (i%n) in (1,n-2) else 'neonC' if (i%n) in(2,n-3) and (i//n)%2==0 else 'navy' if (i%n) in(2,3,n-3,n-4) else 'fishB'),(True,True))
        fn=[(ys[1]-.1,.28)]+[(ys[1]-.3-k*.42,.62-.018*k+(.07 if k%2 else 0)) for k in range(15)]+[(-L/2-.1,.0)]+[(ys[1]-.3-k*.42,.18-.005*k) for k in range(14,-1,-1)]
        for k in range(15): 
            y0=ys[1]-.2-k*.42; b.prism([(y0,.2),(y0-.05,.60-.02*k),(y0-.36,.56-.02*k),(y0-.42,.16)],.05,'neonC',ax='x')
        eye(b,.2,L/2-.55,.12,.13,'eye','neonY'); bn={};pr=None
        for i,x in enumerate(nm): bn[x]=((0,ys[i],0),(0,ys[i+1],0),pr);pr=x
        return skin(b,'Enguia_neon',bn)
    A('Enguia_neon',eel())
    # raias
    def ray(name,S,cols,tl,spots,glowc=None,crown=False):
        b=MB(); nu,nv=14,10; bn={'Spine_01':((0,.5*S,0),(0,.1*S,0),None),'Spine_02':((0,.1*S,0),(0,-.4*S,0),'Spine_01')}
        for s,p in((-1,'Left'),(1,'Right')):
            bn['Wing_%s_01'%p]=((s*.16*S,.05*S,0),(s*.5*S,.02*S,0),'Spine_01');bn['Wing_%s_02'%p]=((s*.5*S,.02*S,0),(s*.86*S,-.08*S,0),'Wing_%s_01'%p)
        pr='Spine_02'
        for i in range(4): bn['Tail_%02d'%(i+1)]=((0,(-.4-tl*i/4)*S,0),(0,(-.4-tl*(i+1)/4)*S,0),pr);pr='Tail_%02d'%(i+1)
        def wt(p,w):
            x=abs(w.x)/S;sd='Left' if w.x<0 else 'Right'
            if w.y<-.42*S and x<.1: 
                k=min(3.999,max(0,(-.4-w.y/S)/tl*4)); i=int(k); fr=k-i; return [('Tail_%02d'%(i+1),1-fr*.5),('Tail_%02d'%(min(4,i+2)),fr*.5)]
            if x<.12: return [('Spine_01',1)] if w.y>0 else [('Spine_01',.5),('Spine_02',.5)]
            if x<.34: k=(x-.12)/.22; return [('Spine_01',1-k),('Wing_%s_01'%sd,k)]
            k=min(1,max(0,(x-.4)/.3)); return [('Wing_%s_01'%sd,1-k),('Wing_%s_02'%sd,k)]
        b.bone=wt; top=[];bot=[]
        for i in range(nu+1):
            u=-1+2*i/nu; au=abs(u); yf=.46*(1-au**1.7)-.02*au+ .0; yb=-.44*(1-au**.85)-.10*au; x=u*.88
            tt=[];bb=[]
            for j in range(nv+1):
                v=j/nv; y=lerp(yb,yf,v); th=.135*(1-au)**1.15*math.sin(math.pi*min(1,max(0,v*.94+.03)))**.7+ .012*(1-au)
                tt.append(V((x*S,y*S,th*S+.03*S*au)));bb.append(V((x*S,y*S,-th*.42*S+.03*S*au)))
            top.append(tt);bot.append(bb)
        def grid(g,rev,cf):
            vs=[p for l in g for p in l];m=nv+1;fs=[];cs=[]
            for i in range(nu):
                for j in range(nv):
                    f=[i*m+j,(i+1)*m+j,(i+1)*m+j+1,i*m+j+1]; fs.append(f[::-1] if rev else f); cs.append(cf(i,j))
            b.add(vs,fs,lambda k:cs[k],'x' if False else 'y',(.1,1))
        def tc(i,j):
            e=min(j,nv-1-j); m=min(i,nu-1-i)
            if e==0 or m==0: return cols[1]
            if (i,j) in spots or (nu-1-i,j) in spots: return cols[3]
            return cols[0]
        grid(top,False,tc);grid(bot,True,lambda i,j:cols[2])
        P=[(0,(-.36-tl*k/10)*S,.03*S) for k in range(11)]; b.tube(P,[.045*S*(1-.8*k/10) for k in range(11)],cols[1],6); b.prism([(-.5*S,.03*S),(-.56*S,.12*S),(-.66*S,.10*S),(-.62*S,.03*S)],.03*S,cols[1],ax='x')
        eye(b,.125*S,.30*S,.115*S,.045*S,'eye','white' if not glowc else glowc)
        for s in(-1,1): b.prism([(s*.09*S,.40*S),(s*.17*S,.38*S),(s*.16*S,.55*S),(s*.12*S,.56*S)],.035*S,cols[1],ax='z')
        if crown:
            for k in range(5): a=(k-2)*.35; b.cyl((math.sin(a)*.12*S,.1*S-abs(k-2)*.03*S,.12*S),(math.sin(a)*.19*S,.06*S-abs(k-2)*.04*S,.24*S-abs(k-2)*.02*S),.02*S,'gold',.004*S,6)
            for s in(-1,1): 
                for k in range(3): b.ball((s*(.3+.17*k)*S,(.04-.04*k)*S,(.115-.035*k)*S),(.045*S,.045*S,.02*S),'neonP',8,5)
        return skin(b,name,bn)
    A('Raia_dourada',ray('Raia_dourada',4.2,('gold','orange','cream','yellow'),1.0,{(4,4),(5,6),(3,5),(5,2)}))
    A('Raia_Imperatriz',ray('Raia_Imperatriz',11,('purple','magenta','sky','neonP'),1.25,{(4,4),(5,6),(3,5),(5,2),(2,4),(6,3)},'neonC',True))
    # caranguejo
    def crab():
        b=MB();bn={'Spine_01':((0,0,.6),(0,.6,.6),None)}; b.bone='Spine_01'
        b.ball((0,0,.85),(1.25,.95,.55),'blue',14,8,jit=.12,seed=2,flatb=-.6); b.ball((0,.05,.66),(1.12,.85,.42),'cream',12,6)
        for i in range(5): a=(i-2)*.42; b.ball((math.sin(a)*1.0,-.45+.2*abs(i-2)*.5,1.2-abs(i-2)*.07),(.14,.12,.09),'turq',6,4)
        for s in(-1,1): b.tube([(s*.38,.75,1.05),(s*.42,.95,1.5)],[.09,.07],'navy',6); b.ball((s*.42,.97,1.62),.19,'white',8,6); b.ball((s*.42,1.10,1.64),.12,'eye',7,5)
        for s,p in((-1,'Left'),(1,'Right')):
            bn['Claw_'+p]=((s*.95,.55,.8),(s*1.9,1.5,.9),'Spine_01');b.bone='Claw_'+p
            b.tube([(s*.95,.55,.8),(s*1.65,.75,.95),(s*1.75,1.35,1.0)],[.2,.22,.24],'blue',7); b.ball((s*1.72,1.75,1.02),(.42,.55,.36),'coral',10,6); b.tube([(s*1.55,2.05,1.0),(s*1.35,2.45,1.02),(s*1.55,2.75,1.02)],[.18,.14,.03],'coral',6); b.tube([(s*1.92,2.05,1.0),(s*2.05,2.45,1.02),(s*1.72,2.8,1.02)],[.2,.16,.03],'coral',6)
            for k in range(3):
                nm='Leg_%s_%02d'%(p,k+1); y=.25-k*.42; bn[nm]=((s*1.0,y,.75),(s*2,y-.15*k,.9),'Spine_01');b.bone=nm
                b.tube([(s*1.0,y,.72),(s*1.75,y*1.4-.1*k,1.15),(s*2.25,y*1.7-.2*k,.05)],[.17,.14,.03],'blue' if k!=1 else 'fishB',6)
        return skin(b,'Caranguejo_azul',bn)
    A('Caranguejo_azul',crab())
    # tubarões
    ST=[(-.34,.05),(-.50,.24),(-.60,.33),(-.555,.14),(-.49,.02),(-.56,-.15),(-.45,-.09),(-.34,-.04)]
    sr=[(.5,.01,.01,.012),(.47,.04,.025,.045),(.40,.075,.055,.085),(.28,.105,.095,.115),(.14,.12,.12,.125),(0,.115,.115,.115),(-.14,.09,.085,.085),(-.26,.055,.05,.05),(-.36,.032,.03,.028)]
    SP=[(.03,.02),(-.06,.02),(-.22,-.16),(-.24,-.22),(-.12,-.16),(.0,-.04)]
    def gills(c):
        def f(b,L,wf,bn):
            for s in(-1,1):
                for k in range(3): b.box((s*.118*L,(.2-k*.03)*L,-.005*L),(.012*L,.008*L,.075*L),c,None,.002*L)
            for k in range(7): a=(k-3)*.22; b.cyl((math.sin(a)*.07*L,(.385-abs(k-3)*.012)*L,-.045*L),(math.sin(a)*.07*L,(.39-abs(k-3)*.012)*L,-.075*L),.008*L,'white',.001*L,4)
        return f
    A('Tubarao_de_coral',fish('Tubarao_de_coral',8,sr,lambda t,a:'teal' if a>.1 else 'cream',tail=ST,tailc='teal',dorsal=[(.10,.11),(.0,.27),(-.05,.27),(-.05,.10)],dorc='coral',anal=[(-.2,-.06),(-.27,-.11),(-.28,-.045)],pect=(.10,.16,-.05,52,SP),pecc='coral',ey=(.078,.385,.035,.02),extra=gills('navy')))
    def ghost(b,L,wf,bn):
        gills('neonC')(b,L,wf,bn)
        for s in(-1,1):
            for k in range(6): y=(.1-k*.065); b.tube([(s*.10*L*(1-k*.09),y*L,.07*L*(1-k*.1)),(s*.128*L*(1-k*.10),(y-.01)*L,0),(s*.09*L*(1-k*.09),(y-.02)*L,-.07*L*(1-k*.1))],[.006*L,.009*L,.004*L],'neonC',5)
        for k in range(4): b.prism([((-.02-k*.07)*L,(.10-k*.018)*L),((-.05-k*.07)*L,(.19-k*.03)*L),((-.085-k*.07)*L,(.09-k*.018)*L)],.012*L,'ghost',ax='x')
        for s in(-1,1): b.ball((s*.075*L,.385*L,.035*L),(.014*L,.03*L,.026*L),'neonC',8,6,t=(.6,1)); 
    A('Tubarao_Fantasma',fish('Tubarao_Fantasma',16,sr,lambda t,a:'abyss' if a>.55 else 'navy' if a>.0 else 'ghost',tail=[(y*1.05,z*1.15) for y,z in ST],tailc='ghost',dorsal=[(.12,.11),(.02,.31),(-.03,.33),(-.02,.24),(-.05,.10)],dorc='ghost',anal=[(-.2,-.06),(-.28,-.13),(-.29,-.045)],pect=(.10,.16,-.05,52,[(y*1.15,z*1.15) for y,z in SP]),pecc='ghost',ey=None,extra=ghost))
    # recife
    bf=[(.50,.012,.012,.012),(.44,.03,.03,.022),(.36,.08,.08,.04),(.28,.17,.16,.06),(.18,.25,.23,.075),(.06,.29,.27,.08),(-.06,.28,.26,.072),(-.17,.21,.20,.055),(-.26,.11,.11,.035),(-.34,.06,.06,.02)]
    A('Peixe_borboleta',fish('Peixe_borboleta',3.0,bf,lambda t,a:'black' if .30<t<.42 else 'white' if t<.30 or .50<t<.62 else 'yellow',tail=[(-.32,.055),(-.44,.15),(-.52,.13),(-.52,-.13),(-.44,-.15),(-.32,-.055)],tailc='yellow',dorsal=[(.16,.24),(.06,.36),(-.10,.40),(-.27,.30),(-.27,.10)],dorc='orange',anal=[(-.02,-.25),(-.14,-.37),(-.27,-.28),(-.27,-.1)],pect=(.07,.12,-.02,45,PECT),pecc='white',ey=(.045,.30,.06,.036),ys=[.5,.24,.08,-.08,-.2,-.32,-.52]))
    def beak(b,L,wf,bn): b.ball((0,.455*L,-.01*L),(.045*L,.05*L,.05*L),'white',8,5)
    pp=[(.46,.03,.03,.03),(.42,.10,.09,.06),(.32,.16,.14,.09),(.18,.18,.165,.105),(.04,.175,.165,.10),(-.10,.15,.14,.08),(-.22,.10,.10,.052),(-.32,.07,.07,.03),(-.38,.065,.065,.022)]
    def papc(t,a):
        if t<.22: return 'pink' if a>-.2 else 'orange'
        return ['turq','teal','turq','fishB'][int(t*14)%4] if a>-.45 else 'lime'
    A('Peixe_papagaio',fish('Peixe_papagaio',4.2,pp,papc,tail=[(-.36,.065),(-.50,.20),(-.63,.22),(-.55,.06),(-.55,-.06),(-.63,-.22),(-.50,-.20),(-.36,-.065)],tailc='pink',dorsal=[(.22,.16),(.14,.24),(-.18,.21),(-.26,.09)],dorc='magenta',anal=[(-.02,-.15),(-.08,-.22),(-.24,-.17),(-.26,-.08)],pect=(.10,.18,-.02,55,[(y*1.2,z*1.3) for y,z in PECT]),pecc='yellow',ey=(.072,.35,.075,.036),extra=beak))
    bc=[(.5,.015,.012,.012),(.44,.035,.04,.028),(.34,.055,.055,.042),(.2,.07,.07,.052),(.02,.072,.072,.052),(-.16,.06,.06,.042),(-.28,.04,.04,.026),(-.38,.028,.028,.016)]
    def teeth(b,L,wf,bn):
        for s in(-1,1):
            for k in range(5): b.cyl((s*.018*L,(.47-k*.018)*L,-.018*L),(s*.019*L,(.47-k*.018)*L,-.036*L),.005*L,'white',.001*L,4)
    A('Barracuda_Coral',fish('Barracuda_Coral',6,bc,lambda t,a:'coral' if a>.35 else ('red' if int(t*16)%3==0 else 'coral') if a>-.1 else 'cream',tail=[(y,z*.8) for y,z in TAILF],tailc='red',dorsal=[(-.06,.065),(-.12,.14),(-.2,.05)],dorc='red',anal=[(-.12,-.06),(-.18,-.13),(-.24,-.045)],pect=(.048,.2,-.02,55,[(y*.7,z*.7) for y,z in PECT]),pecc='red',ey=(.036,.35,.022,.02),extra=teeth))
    def seah():
        b=MB(); P=[V(p) for p in[(0,.15,1.9),(0,-.12,1.45),(0,-.05,.95),(0,.18,.4),(0,.22,-.15),(0,.02,-.7),(0,-.2,-1.15),(0,-.12,-1.6),(0,.2,-1.75),(0,.38,-1.5),(0,.25,-1.3),(0,.12,-1.4)]]
        nm=['Spine_01','Spine_02','Spine_03','Spine_04','Tail_Base','Tail_Tip'];zs=[1.7,1.1,.5,-.1,-.7,-1.2]
        def wt(p,w):
            z=w.z
            for i in range(5):
                if z>zs[i+1]: k=min(1,max(0,(zs[i]-z)/(zs[i]-zs[i+1]))); return [(nm[i],1-k),(nm[i+1],k)]
            return [(nm[5],1)]
        b.bone=wt; R=[.28,.3,.42,.46,.34,.24,.19,.15,.12,.1,.08,.04]; PP=[];RR=[]
        for i in range(len(P)-1): PP+=[P[i],P[i].lerp(P[i+1],.55)];RR+=[R[i]*1.12,lerp(R[i],R[i+1],.5)*.9]
        PP.append(P[-1]);RR.append(R[-1]); b.tube(PP,RR,'turq',9,colf=lambda i:'yellow' if (i//9)%2==0 else 'turq',t=(.2,1))
        b.ball((0,.28,2.0),(.3,.38,.33),'turq',10,7); b.tube([(0,.5,1.95),(0,1.0,1.82),(0,1.12,1.8)],[.14,.1,.14],'yellow',7)
        for k in range(4): b.cyl((0,.25-k*.14,2.25-k*.03),(0,.2-k*.2,2.62-k*.1),.07,'neonP',.01,5)
        eye(b,.24,.42,2.06,.13); 
        b.prism([(-.35,.95),(-.95,.9),(-1.05,.45),(-.8,.1),(-.25,.15)],.06,'neonC',ax='x')
        for s in(-1,1): b.prism([(.1,1.6),(-.28,1.75),(-.32,1.4),(-.05,1.35)],.04,'neonC',ax='x',c=(s*.28,0,0))
        bn={};pr=None;hz=[1.9,1.35,.75,.1,-.5,-1.1,-1.7]
        for i,x in enumerate(nm): bn[x]=((0,0,hz[i]),(0,0,hz[i+1]),pr);pr=x
        return skin(b,'Cavalo_marinho_luminoso',bn)
    A('Cavalo_marinho_luminoso',seah())
    def octo():
        b=MB();bn={'Spine_01':((0,0,.8),(0,0,2.4),None)};b.bone='Spine_01'; b.ball((0,-.15,2.05),(1.05,1.15,1.3),'coral',14,10,jit=.1,seed=4); b.ball((0,0,.95),(.85,.85,.5),'coral',12,6,t=(0,.6))
        for i in range(8): a=i*2.4; b.ball((math.cos(a)*.75,-.45+math.sin(a)*.4,2.6+.3*math.sin(i)),(.17,.17,.1),'orange',7,4)
        eye(b,.62,.72,1.55,.3)
        for k in range(8):
            a=(k+.5)*math.pi/4;d=V((math.cos(a),math.sin(a),0));pr='Spine_01';P=[];K=9
            for i in range(K+1): t=i/K; P.append(d*(.5+2.7*t)+V((0,0,.85-1.35*math.sin(math.pi*min(1,t*.62))+ .9*max(0,t-.6)**1.2*1.6))+V((-d.y,d.x,0))*.35*math.sin(t*5+k))
            nm=['Tent_%d_%d'%(k+1,j+1) for j in range(3)]
            for j in range(3): bn[nm[j]]=(tuple(P[j*3]),tuple(P[j*3+3]),pr);pr=nm[j]
            def wt(p,w,d=d,nm=nm):
                t=((V((w.x,w.y,0)).dot(d))-.5)/2.7*3; t=min(2.5,max(0,t-.3)); i=min(1,int(t)); f=min(1,max(0,t-i)); return [(nm[i],1-f),(nm[i+1],f)]
            b.bone=wt; b.tube(P,[.36*(1-.88*i/K) for i in range(K+1)],'coral',7,colf=lambda i:'skinP' if (i%7) in(2,3) else 'coral'); b.bone='Spine_01'
        return skin(b,'Polvo_de_recife',bn)
    A('Polvo_de_recife',octo())
    return O
if __name__=='__main__':
    reset(); O=fishes(); L=[r[1] for r in O.values()]
    sheet(L,'/root/art/out/fish.png',4,(1700,1500),samples=14,el=14)
    print({n:(tris(r[1]),len(r[0].data.bones)) for n,r in O.items()})
