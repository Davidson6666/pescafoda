import bpy, math, random, os
import numpy as np
from mathutils import Vector as V, Matrix as M, noise as mn
PAL={ # nome: (escuro, claro) sRGB hex
'wood':('7a4a2c','b97a48'),'woodL':('b98552','e9bd84'),'woodD':('4a2c20','7a4c34'),'plank':('9c6c44','d6a56e'),
'white':('c9d3d6','fbfaf3'),'cream':('dcc49a','fbeccb'),'red':('a5282c','ee5a48'),'coral':('d3503f','ff9478'),
'orange':('d9701e','ffb24a'),'yellow':('dba01d','ffe066'),'teal':('127a86','3fd0c2'),'turq':('1fa3b0','7feadb'),
'blue':('1d4f9c','4d9ae8'),'navy':('152c55','2f568e'),'sky':('5fa7d8','b5e2f7'),'green':('2f7d3a','7ccb4c'),
'greenD':('1e5a38','3f9447'),'lime':('7db32f','d2ec62'),'leaf':('2c8b48','a4e052'),'moss':('4c7a35','98c04e'),
'stone':('6d6f7a','b3b3b4'),'stoneD':('43475a','7d8090'),'stoneW':('a39a8c','ddd2bd'),'sand':('d8b67c','fae6b6'),
'trunk':('7d5a3e','c9a274'),'thatch':('a87c38','edcb7a'),'roofR':('8f2f2c','da6248'),'roofB':('1f4a7a','4b8fc8'),
'roofG':('1c6a60','4cb79c'),'pink':('c73f7a','ff9cc0'),'purple':('5a2f94','b07be8'),'magenta':('9c1f73','ee62b6'),
'gold':('b57a12','ffdf6a'),'metal':('5a6472','b9c5cf'),'metalD':('2b303a','5f6a78'),'brass':('9a6a24','e8bd62'),
'black':('14161c','343844'),'rope':('b08d5a','ead0a0'),'net':('6f8a86','b4c9bd'),'glass':('5fb6cc','d5f6fb'),
'ice':('6fb6dc','eafaff'),'iceD':('3f86b8','a5dcf5'),'obsid':('17131f','45394f'),'lava':('e8480c','ffc93a'),
'silver':('7f94a8','eef6fa'),'fishB':('2a62b8','79c6f4'),'coconut':('5b3a22','94643a'),'shell':('e8b7a0','fff0e2'),
'neonC':('17d6e8','aefcff'),'neonP':('8a4bff','e0b8ff'),'neonY':('ffc23a','fff3b0'),'neonG':('5cf08a','d8ffc0'),
'skinP':('cf7f6a','f6b9a0'),'dirt':('6b4a34','a27a55'),'abyss':('0c1230','2b3a78'),'plum':('4c2350','8c4a86'),
'ghost':('6d8fb8','dcefff'),'olive':('5c6430','a0a550'),'rust':('7a3a1c','b86a38'),'eye':('0a0a10','14141c'),
}
NAMES=list(PAL); GN=8; SZ=512
def hexc(h): return np.array([int(h[i:i+2],16) for i in(0,2,4)],float)
def make_palette(path='/root/art/out/T_Paleta.png'):
    from PIL import Image
    a=np.zeros((SZ,SZ,3),np.uint8); c=SZ//GN
    for i,n in enumerate(NAMES):
        x,y=i%GN,i//GN; d,l=hexc(PAL[n][0]),hexc(PAL[n][1])
        for r in range(c):
            t=1-r/(c-1); t=min(1,max(0,(t-.06)/.88)); t=t*t*(3-2*t)*.35+t*.65
            a[y*c+r,x*c:(x+1)*c]=d+(l-d)*t
    Image.fromarray(a).save(path); return path
def uv(col,t):
    i=NAMES.index(col); x,y=i%GN,i//GN; t=min(.94,max(.06,t))
    return ((x+.5)/GN, 1-(y+1-t)/GN)
def rot(rx=0,ry=0,rz=0): 
    r=math.radians; return (M.Rotation(r(rz),4,'Z')@M.Rotation(r(ry),4,'Y')@M.Rotation(r(rx),4,'X'))
def T(x=0,y=0,z=0): return M.Translation((x,y,z))
def lerp(a,b,t): return a+(b-a)*t
class MB:
    """Construtor de malha com UV na paleta. m = matriz corrente."""
    def __init__(s): s.v=[];s.f=[];s.uv=[];s.m=M.Identity(4);s.w=[];s.bone=None
    def add(s,vs,fs,col,g='z',t=(0,1),flat=None):
        """col: nome ou função(face_idx)->nome ; g: eixo do degradê"""
        vs=[V(p) for p in vs]; k={'x':0,'y':1,'z':2}[g]
        a=[p[k] for p in vs]; lo,hi=min(a),max(a); d=(hi-lo) or 1
        b=len(s.v); s.v+=[s.m@p for p in vs]
        for p in vs: s.w.append(s.bone(p,s.m@p) if callable(s.bone) else s.bone)
        flip=s.m.determinant()<0
        for i,f in enumerate(fs):
            c=col(i) if callable(col) else col
            ff=list(f)[::-1] if flip else list(f)
            s.f.append([b+j for j in ff])
            s.uv.append([uv(c,lerp(t[0],t[1],(vs[j][k]-lo)/d)) for j in ff])
    def box(s,c,sz,col,r=None,ch=.12,g='z',t=(0,1),taper=(1,1)):
        x,y,z=[q/2 for q in sz]; ch=min(ch,x*.6,y*.6,z*.6)
        vs=[];ix={}
        for a in(-1,1):
            for b in(-1,1):
                for d in(-1,1):
                    for e in range(3):
                        p=[a*x,b*y,d*z]
                        for q in range(3):
                            if q!=e: p[q]-=[a,b,d][q]*ch
                        if d>0: p[0]*=taper[0];p[1]*=taper[1]
                        ix[(a,b,d,e)]=len(vs); vs.append(V(p))
        fs=[]
        def F(l):
            q=[vs[i] for i in l]; n=(q[1]-q[0]).cross(q[2]-q[0]); ce=sum(q,V())/len(q)
            fs.append(l if n.dot(ce)>0 else l[::-1])
        for e in range(3):
            o=[q for q in range(3) if q!=e]
            for sg in(-1,1):
                l=[]
                for a,b in((-1,-1),(1,-1),(1,1),(-1,1)):
                    k=[0,0,0];k[e]=sg;k[o[0]]=a;k[o[1]]=b;l.append(ix[(*k,e)])
                F(l)
            for a in(-1,1):
                for b in(-1,1):
                    k1=[0,0,0];k1[o[0]]=a;k1[o[1]]=b;k2=list(k1);k1[e]=-1;k2[e]=1
                    F([ix[(*k1,o[0])],ix[(*k2,o[0])],ix[(*k2,o[1])],ix[(*k1,o[1])]])
        for a in(-1,1):
            for b in(-1,1):
                for d in(-1,1): F([ix[(a,b,d,e)] for e in range(3)])
        mm=T(*c)@(r or M.Identity(4)); o=s.m; s.m=o@mm; s.add(vs,fs,col,g,t); s.m=o
    def loft(s,loops,col,cap=(True,True),closed=True,g='z',t=(0,1),dbl=False):
        n=len(loops[0]); vs=[p for l in loops for p in l]; fs=[]; m=n if closed else n-1
        for i in range(len(loops)-1):
            for j in range(m):
                k=(j+1)%n; fs.append([i*n+j,i*n+k,(i+1)*n+k,(i+1)*n+j])
        if cap[0] and closed: fs.append(list(range(n))[::-1])
        if cap[1] and closed: fs.append([(len(loops)-1)*n+j for j in range(n)])
        if dbl: 
            N=len(vs); vs=vs+vs; fs=fs+[[i+N for i in f[::-1]] for f in fs]
        s.add(vs,fs,col,g,t)
    def tube(s,pts,rad,col,n=8,cap=(True,True),g='z',t=(0,1),sq=1,colf=None):
        pts=[V(p) for p in pts]; loops=[]; up=V((0,0,1)); 
        d0=(pts[1]-pts[0]).normalized(); x=d0.orthogonal().normalized()
        for i,p in enumerate(pts):
            d=((pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)])).normalized()
            x=(x-d*x.dot(d)).normalized(); y=d.cross(x); r=rad[i] if hasattr(rad,'__len__') else rad
            loops.append([p+x*math.cos(2*math.pi*j/n)*r+y*math.sin(2*math.pi*j/n)*r*sq for j in range(n)])
        s.loft(loops,colf or col,cap,True,g,t)
    def cyl(s,a,b,r,col,r2=None,n=12,ch=0,cap=(True,True),t=(0,1),g='z'):
        a,b=V(a),V(b); r2=r if r2 is None else r2; d=(b-a); L=d.length; d/=L
        if ch: pts=[a,a+d*ch,b-d*ch,b]; rr=[r-ch,r,r2,r2-ch]
        else: pts=[a,b]; rr=[r,r2]
        s.tube(pts,rr,col,n,cap,g,t)
    def lathe(s,prof,col,n=16,g='z',t=(0,1),c=(0,0,0),cols=None,cap=(True,True)):
        loops=[[V((c[0]+r*math.cos(2*math.pi*j/n),c[1]+r*math.sin(2*math.pi*j/n),c[2]+z)) for j in range(n)] for r,z in prof]
        s.loft(loops,(lambda i:cols[min(i//n,len(cols)-1)]) if cols else col,cap,True,g,t)
    def ball(s,c,r,col,nu=12,nv=8,R=None,g='z',t=(0,1),jit=0,seed=0,flatb=None):
        r=(r,r,r) if not hasattr(r,'__len__') else r; vs=[];fs=[]
        def P(a,b):
            p=V((math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b)))
            k=1+(jit*mn.noise(p*1.7+V((seed*3.1,seed*1.7,seed))) if jit else 0)
            q=V((p.x*r[0]*k,p.y*r[1]*k,p.z*r[2]*k))
            if flatb is not None and q.z<flatb*r[2]: q.z=flatb*r[2]
            return q
        vs.append(P(0,-math.pi/2))
        for i in range(1,nv):
            for j in range(nu): vs.append(P(2*math.pi*j/nu,-math.pi/2+math.pi*i/nv))
        vs.append(P(0,math.pi/2)); top=len(vs)-1
        for j in range(nu):
            k=(j+1)%nu; fs.append([0,1+k,1+j]); fs.append([top,1+(nv-2)*nu+j,1+(nv-2)*nu+k])
            for i in range(nv-2): fs.append([1+i*nu+j,1+i*nu+k,1+(i+1)*nu+k,1+(i+1)*nu+j])
        o=s.m; s.m=o@T(*c)@(R or M.Identity(4)); s.add(vs,fs,col,g,t); s.m=o
    def prism(s,out,th,col,g='z',t=(0,1),ax='y',c=(0,0,0),dome=0):
        """contorno 2D (u,v) extrudado com espessura th no eixo ax"""
        n=len(out); mk={'y':lambda u,v,h:V((u,h,v)),'x':lambda u,v,h:V((h,u,v)),'z':lambda u,v,h:V((u,v,h))}[ax]
        area=sum(out[i][0]*out[(i+1)%n][1]-out[(i+1)%n][0]*out[i][1] for i in range(n))
        if (area<0)!=(ax=='y'): out=out[::-1]
        C=V(c); s.loft([[C+mk(u,v,-th/2) for u,v in out],[C+mk(u,v,th/2) for u,v in out]],col,(True,True),True,g,t)
    def leaf(s,pts,wid,col,fold=.25,up=V((0,0,1)),g='x',t=(0,1),th=.05):
        """folha com nervura central dobrada, dois lados"""
        pts=[V(p) for p in pts]; L=[]
        for i,p in enumerate(pts):
            d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized(); sd=d.cross(up); sd=sd.normalized() if sd.length>1e-4 else V((0,1,0)); nn=sd.cross(d)
            w=wid[i]; L.append([p-sd*w-nn*w*fold,p,p+sd*w-nn*w*fold])
        n=3;vs=[p for l in L for p in l];N=len(vs);tt=[i/(len(pts)-1) for i in range(len(pts)) for _ in range(3)]
        fs=[]
        for i in range(len(pts)-1):
            for j in(0,1): fs.append([i*n+j,(i+1)*n+j,(i+1)*n+j+1,i*n+j+1])
        fs+= [f[::-1] for f in [[a+N for a in f] for f in fs]]
        b=len(s.v); s.v+=[s.m@p for p in vs+vs]
        for p in vs+vs: s.w.append(s.bone(p,s.m@p) if callable(s.bone) else s.bone)
        for f in fs:
            s.f.append([b+j for j in f]); s.uv.append([uv(col,lerp(t[0],t[1],tt[j%N])-(.0 if j%3==1 else .12)) for j in f])
    def obj(s,name,ang=38,mat=None):
        me=bpy.data.meshes.new(name)
        vv=[tuple(p) for p in s.v]; me.from_pydata(vv,[],s.f); 
        l=me.uv_layers.new(name='UVMap'); k=0
        for poly,u in zip(me.polygons,s.uv):
            for li,c in zip(poly.loop_indices,u): l.data[li].uv=c
        me.validate(); 
        import bmesh
        bm=bmesh.new();bm.from_mesh(me)
        bmesh.ops.dissolve_degenerate(bm,dist=1e-5,edges=bm.edges)
        bm.to_mesh(me);bm.free()
        for p in me.polygons: p.use_smooth=True
        if ang<180: me.set_sharp_from_angle(angle=math.radians(ang))
        o=bpy.data.objects.new(name,me); me.materials.append(mat or material()); return o
def material(name='M_Paleta',emit=0):
    if name in bpy.data.materials: return bpy.data.materials[name]
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']
    im=bpy.data.images.get('T_Paleta.png') or bpy.data.images.load('/root/art/out/T_Paleta.png')
    tx=nt.nodes.new('ShaderNodeTexImage'); tx.image=im; nt.links.new(tx.outputs[0],b.inputs['Base Color'])
    b.inputs['Roughness'].default_value=.75
    if emit: nt.links.new(tx.outputs[0],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=emit
    return m
def tris(o): return sum(len(p.vertices)-2 for p in o.data.polygons)
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); make_palette()
def sheet(objs,path,cols=5,size=(1500,900),el=28,pad=1.15,samples=24,bg=(.55,.78,.9)):
    """render de conferência: objetos em grade, normalizados por célula"""
    sc=bpy.context.scene; tmp=[]
    n=len(objs); rows=math.ceil(n/cols)
    for i,o in enumerate(objs):
        g=o if isinstance(o,list) else [o]
        P=np.array([ (q.matrix_world@v.co)[:] for q in g for v in q.data.vertices]); lo,hi=P.min(0),P.max(0); s=1/max(hi-lo)/pad; c=(lo+hi)/2
        x=(i%cols)*1.0; y=-(i//cols)*1.0
        for q in g:
            d=q.copy(); d.parent=None; d.modifiers.clear()
            d.matrix_world=T(x,0,y*.92)@rot(el,0,0)@rot(0,0,180-32)@M.Scale(s,4)@T(*(-c))@q.matrix_world; sc.collection.objects.link(d); tmp.append(d)
    hid=[]
    for o in sc.objects:
        if o not in tmp: hid.append((o,o.hide_render)); o.hide_render=True
    cam=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',cam);cam.type='ORTHO';cam.ortho_scale=max(cols,rows*.92*size[0]/size[1])
    co.location=((cols-1)/2,-20,-(rows-1)/2*.92);co.rotation_euler=(math.pi/2,0,0);sc.collection.objects.link(co);sc.camera=co
    su=bpy.data.lights.new('s','SUN');so=bpy.data.objects.new('s',su);su.energy=3.2;su.angle=.1;so.rotation_euler=(math.radians(50),math.radians(-25),0);sc.collection.objects.link(so)
    w=bpy.data.worlds.new('w');w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(*bg,1);w.node_tree.nodes['Background'].inputs[1].default_value=.75;sc.world=w
    sc.render.engine='CYCLES';sc.cycles.samples=samples;sc.cycles.use_denoising=True;sc.cycles.max_bounces=3;sc.render.resolution_x,sc.render.resolution_y=size;sc.view_settings.view_transform='Standard'
    sc.render.filepath=path;sc.render.image_settings.file_format='PNG';bpy.ops.render.render(write_still=True)
    for o in tmp+[co,so]: bpy.data.objects.remove(o)
    for o,h in hid: o.hide_render=h
def export(objs,path):
    for o in bpy.context.scene.objects: o.select_set(False)
    for o in objs:
        for q in ([o]+list(o.children_recursive)): q.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path,use_selection=True,export_format='GLB',export_apply=False,export_yup=True,export_animations=False,export_vertex_color='ACTIVE' if False else 'MATERIAL')
