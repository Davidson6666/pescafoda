from sk import *
from sk import _h
def cyl(c,f,g=2.2,s=0,o=4):
    """ruido periodico no angulo t, alongado na espiral"""
    a=2*pi*c['t']; return fbm(np.cos(a)*f+c['s']*g+7,np.sin(a)*f+c['s']*g*.7+3,s,o)
def lathe(s,prof,n,paint,disp=None,out=(0,0,1),wh=(1,3)):
    L=[]
    for i,(r,z) in enumerate(prof):
        q=i/(len(prof)-1); row=[]
        for j in range(n+1):
            a=2*pi*j/n; R,Z=(r,z) if disp is None else disp(r,z,q,a); row.append((math.cos(a)*R,math.sin(a)*R,Z))
        L.append(row)
    s.grid(L,np.linspace(0,1,len(prof)),np.linspace(0,1,n+1),paint,wh=wh,out=out,bone='B')
def abismo():
    s=Sk('Abismo'); s.osso('B',(0,0,0),(0,0,.1)); K=np.array([(1.17,-.055),(1.10,-.005),(1.04,.036),(.99,.044),(.945,.018),(.89,-.055),(.80,-.16),(.69,-.29),(.57,-.44),(.44,-.60),(.32,-.75),(.21,-.87),(.11,-.955),(.03,-.995),(.0,-1.)]); m=30
    d=np.r_[0,np.cumsum(np.hypot(*np.diff(K,axis=0).T))]; q=np.linspace(0,1,m); P=np.stack([PC(d/d[-1],K[:,i])(q) for i in(0,1)],-1)
    def dis(r,z,q,a):
        f=float(ss(.10,.30,q)*(1-ss(.86,1,q))); w=math.sin(6*a+9*math.log(max(r,.06)))*.5+math.sin(11*a+15*math.log(max(r,.06)))*.22; return r*(1+.040*w*f),z+.018*w*f+.012*math.sin(5*a)*float(ss(.02,.09,q)*(1-ss(.12,.22,q)))
    def p(c):
        s_,t=c['s'],c['t']; sw=dict(s=s_*.6,t=t+1.15*s_**.8*1.3); r=G(s_,[(0,'#0b4f9e'),(.10,'#1268b4'),(.16,'#0f5aa6'),(.30,'#0a3d86'),(.50,'#061f58'),(.72,'#041440'),(.88,'#08386f'),(.95,'#18a4d2'),(1,'#a8fbff')])
        n=cyl(sw,7.,1.2,1,4); n2=cyl(sw,17.,2.6,4,3); n3=cyl(sw,34.,5.,9,3)
        v=ss(.52,.68,n)*(1-ss(.55,.85,s_)); r=r+(H('#1f86c4')-r)*(v*.5)[...,None]
        v=ss(.60,.70,n2*.55+n*.45); r=r+(H('#d4f6ff')-r)*(v*(.85-.78*ss(.08,.62,s_)))[...,None]
        a=(t*6+9/(2*pi)*np.log(np.maximum(1.17*(1-s_),.05)))%1; r=r*(1-.32*band(a,.5,.16,.14)*ss(.15,.3,s_))[...,None]
        k=np.exp(-((s_-.125-.03*(cyl(c,5.,0,3,3)-.5)*2)/.034)**2)*ss(.44,.62,n3*.6+n2*.4)
        k=np.maximum(k,.8*np.exp(-((s_-.06)/.05)**2)*ss(.56,.66,n3)); r=r+(H('#f4feff')-r)*(k*.92)[...,None]; return r
    lathe(s,P,84,p,dis,wh=(1.6,3.2)); return s
def tromba():
    s=Sk('Tromba'); s.osso('B',(0,0,0),(0,0,.1)); s.bone='B'
    def p(c):
        S,t=c['s'],c['t']; r=G(t,[(0,'#7fe6f5'),(.5,'#2aa4d4'),(1,'#0f5fa8')]); r=r*(1-.12*(1-S))[...,None]; n=noise(t*5+S*9,S*26,2)*.6+noise(t*11+S*20,S*60,5)*.4; r=r+(H('#f2ffff')-r)*(ss(.56,.72,n+.22*ss(.72,1,S)+.25*(1-ss(0,.10,S)))*.9)[...,None]; return r
    for k in range(3):
        pts=[];m=26
        for i in range(m): q=i/(m-1); R=.17+.30*(1-q)**3.2+.17*max(0,q-.62)**1.4*2.2; a=k*2*pi/3+q*2*pi*1.55; pts.append((math.cos(a)*R,math.sin(a)*R,q))
        s.tubo(pts,[.235,.165,.135,.12,.115,.11,.115,.12,.10,.02],p,10,44,k=1.3)
    for k in range(5): # gotas grandes soltas no topo e na base
        a=k*1.257+.4; s.bola((math.cos(a)*(.38+.08*(k%2)),math.sin(a)*(.38+.08*(k%2)),.90+.05*(k%3)),(.045,.045,.03),lambda c:G(c['s'],[(0,'#2aa4d4'),(1,'#eaffff')]),8,5,k=.5)
    return s
def explosao():
    s=Sk('Explosao'); s.osso('B',(0,0,0),(0,0,.1)); s.bone='B'; R=np.random.RandomState(3)
    def p(c):
        S,t=c['s'],c['t']; r=G(S,[(0,'#0f66ae'),(.35,'#2fb4dc'),(.7,'#a8f0f8'),(1,'#ffffff')]); n=noise(t*6,S*16,3)*.55+noise(t*12,S*40,7)*.45; return r+(H('#ffffff')-r)*(ss(.52,.70,n+.25*S)*.9)[...,None]
    s.tubo([(0,0,0),(.01,.0,.25),(-.01,.01,.55),(.0,.0,.82),(0,0,1.0)],[.24,.15,.12,.115,.10,.03],p,16,26,k=1.2,bump=lambda q:1+.10*math.sin(q*31)+.07*math.sin(q*57))
    for ring,(n,h,r0,w) in enumerate(((9,.92,.34,.052),(12,.66,.62,.050),(15,.38,.88,.046))):
        for k in range(n):
            a=2*pi*(k+.5*ring)/n+R.uniform(-.12,.12); H_=h*R.uniform(.8,1.12); q=r0*R.uniform(.82,1.12); d=np.array((math.cos(a),math.sin(a),0)); s.tubo([d*.08,d*q*.30+(0,0,H_*.55),d*q*.68+(0,0,H_*.95),d*q*.98+(0,0,H_*.86)],[w*1.9,w*1.35,w,w*.25],p,7,11,k=.9)
            for j in range(2): e=d*q*(1.02+.10*j)+np.array((0,0,H_*(.86-.10*j)))+R.uniform(-.03,.03,3); z=w*R.uniform(.35,.65); s.bola(e,(z,z,z*1.25),lambda c:G(c['s'],[(0,'#8fe6f4'),(1,'#ffffff')]),6,4,k=.4)
    return s
def vagalhao():
    s=Sk('Vagalhao'); s.osso('B',(0,0,0),(0,0,.1)); K=[(.78,-.12),(.83,.02),(.88,.20),(.925,.50),(.955,.80),(.975,.97),(.995,.98),(1.008,.84),(1.0,.62),(.992,.42),(1.0,.18),(1.03,-.12)]
    def dis(r,z,q,a): w=math.sin(9*a)*.5+math.sin(23*a+1)*.3; return r*(1+.004*w),z*(1+.16*w*float(ss(.2,.6,q)*(1-ss(.8,1,q))))
    def p(c):
        S=c['s']; r=G(S,[(0,'#1c7fbe'),(.35,'#2aa0d4'),(.55,'#66dcf0'),(.62,'#f4ffff'),(.70,'#d2fbff'),(.80,'#2a9cd0'),(1,'#0e5a9e')]); n=cyl(c,22.,3,2,3); return r+(H('#ffffff')-r)*(ss(.56,.70,n)*(.35+.6*np.exp(-((S-.60)/.16)**2)))[...,None]
    lathe(s,K,120,p,dis,wh=(.5,6)); return s
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); cena((800,600),16); al=[]
    for i,f in enumerate((abismo,tromba,explosao,vagalhao)):
        s=f(); o=s.monta(1024,ang=80,pasta='/root/art/out/agua/'); a=o[1]; print('OK',s.nome,tris(a),[round(x,2) for x in a.dimensions]); foto([a],'/root/v/n/w%d.png'%i,30,(38,8,14,22)[i]); a.modifiers.clear(); a.parent=None; bpy.data.objects.remove(o[0]); a.vertex_groups.clear(); al.append(a)
    for i,a in enumerate(al): a.location=(i*4,0,0)
    for x in bpy.context.scene.objects: x.select_set(x in al)
    bpy.ops.export_scene.gltf(filepath='/mnt/user-data/outputs/mdl/Agua2.glb',use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_image_format='JPEG',export_image_quality=92)
