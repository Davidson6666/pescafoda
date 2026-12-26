"""Construtor de criaturas: malha por retalhos (grades), cada um com seu retangulo no atlas,
pintado por funcao em numpy com superamostragem. Frente = +Y, cima = +Z."""
import bpy, math, cv2, os, bmesh
import numpy as np
from mathutils import Vector as V, Matrix as M
from scipy.interpolate import PchipInterpolator as PC, CubicSpline as CS
pi=math.pi
EVO=[0]
# ---------- cor ----------
def H(h):
    if not isinstance(h,str): return np.asarray(h,float)
    h=h.lstrip('#'); return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)])
def ss(a,b,x):
    t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
def mix(a,b,t):
    t=np.asarray(t,float); return H(a)*(1-t[...,None])+H(b)*t[...,None]
def G(x,st):
    x=np.asarray(x,float); xs=[p for p,_ in st]; cs=np.array([H(c) for _,c in st])
    return np.stack([np.interp(x,xs,cs[:,k]) for k in range(3)],-1)
def _h(i,j,s=0):
    v=np.sin(i*127.1+j*311.7+s*74.7)*43758.5453; return v-np.floor(v)
def noise(x,y,s=0):
    i,j=np.floor(x),np.floor(y); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g)
    return (_h(i,j,s)*(1-f)+_h(i+1,j,s)*f)*(1-g)+(_h(i,j+1,s)*(1-f)+_h(i+1,j+1,s)*f)*g
def fbm(x,y,s=0,o=3): return sum(noise(x*2**k,y*2**k,s+k)*.5**(k+1) for k in range(o))/(1-.5**o)
def scal(p,q,R=.74):
    """escamas em leque, a da frente por cima. devolve (borda 0..1, id aleatorio, x local)"""
    d=np.full(p.shape,9.); idd=np.zeros(p.shape); done=np.zeros(p.shape,bool); lx=np.zeros(p.shape)
    for k in(-1,0,1):
        r=np.floor(p)+k; off=(r%2)*.5; c=np.round(q-off)+off; dd=np.hypot((p-r)*.92,q-c)/R; m=(dd<1)&~done&(p>=r-.05)
        d[m]=dd[m]; idd[m]=_h(r,c*2,3)[m]; lx[m]=(p-r)[m]; done|=m
    return np.clip(d,0,1),idd,lx
def band(x,c,w,s=.012): return ss(-w-s,-w+s,x-c)*(1-ss(w-s,w+s,x-c))
def dots(x,y,r=.3,jit=.25,s=5):
    i,j=np.floor(x),np.floor(y); best=np.full(np.shape(x),9.)
    for a in(-1,0,1):
        for b in(-1,0,1):
            u,v=i+a,j+b; rr=r*(.55+.75*_h(u,v,s+2)); d=np.hypot(x-(u+.5+(_h(u,v,s)-.5)*2*jit),y-(v+.5+(_h(u,v,s+1)-.5)*2*jit))/rr; best=np.minimum(best,d)
    return best
def seg(x,y,a,b):
    a,b=np.array(a,float),np.array(b,float); d=b-a; t=np.clip(((x-a[0])*d[0]+(y-a[1])*d[1])/(d@d),0,1); return np.hypot(x-a[0]-t*d[0],y-a[1]-t*d[1]),t
def sm(st,n):
    """curva suave por pontos de controle -> n amostras"""
    st=np.array(st,float); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(st,axis=0),axis=1))];
    if len(st)==2: return np.array([st[0]+(st[1]-st[0])*k/(n-1) for k in range(n)])
    return CS(d/d[-1],st,axis=0,bc_type='natural')(np.linspace(0,1,n))
# ---------- pinturas prontas ----------
def flat(a,b=None,ax='s',lo=0,hi=1):
    b=b or a
    return lambda c: G((c[ax]-lo)/(hi-lo),[(0,a),(1,b)])
def finp(a,b,edge=None,rays=9,ew=.10,rd=.22,spots=None,bands=None,fan=0):
    """nadadeira: raiz a -> ponta b, raios, borda"""
    def f(c):
        s,t=c['s'],c['t']; r=G(s**.85,[(0,a),(.45,mix(a,b,np.array(.45))),(1,b)])
        q=np.abs(((t*rays)%1)-.5)*2; k=ss(.55,1,q)*rd*ss(0,.25,s)*(1-.35*s); r=r*(1-k[...,None])
        r=r+(.10*(1-ss(0,.45,q))*ss(.1,.6,s))[...,None]
        if bands:
            for ce,w,co in bands: r=r+(H(co)-r)*band(s+.04*np.sin(t*9),ce,w,.03)[...,None]
        if spots: d=dots(s*spots[0],t*spots[1],.33); r=r+(H(spots[2])-r)*(1-ss(.8,1.1,d))[...,None]
        if edge: r=r+(H(edge)-r)*ss(1-ew-.04,1-ew+.03,s)[...,None]
        if EVO[0]: r=r*(1-.12*np.sin(s*22)[...,None]*ss(.2,.5,s)[...,None]); r=r+(H('#ffd76a')-r)*(ss(.945,.965,s)*.85)[...,None]
        return r
    return f
def eyep(iris=('#7a4a12','#ffd24a'),pupil='round',ps=.42,ir=.74,scl='#f6fbff',rim='#14202e',cx=.06,rays=17,glow=0):
    def f(c):
        x,y=c['s']*2-1,1-c['t']*2; r=np.hypot(x,y); o=mix(scl,mix(scl,'#7f93ad',np.array(.6)),ss(-.1,1,y)*.75+ss(.7,1,r)*.25)
        X=x-cx; R=np.hypot(X,y); a=np.arctan2(y,X); k=np.clip(R/ir,0,1)
        I=G(k,[(0,iris[1]),(.62,iris[1]),(.92,iris[0]),(1,iris[0])])*(1-.16*(np.sin(a*rays)*.5+.5)*ss(.4,.8,k))[...,None]
        I=I*(1.12-.38*ss(-.5,.8,y))[...,None]; o=o+(I-o)*(1-ss(ir-.025,ir+.025,R))[...,None]
        if pupil=='round': d=R/ps
        elif pupil=='slit': d=np.hypot(X/(ps*.36),y/(ir*.92))
        elif pupil=='bar': d=np.hypot(X/(ps*1.35),(y+.05*np.cos(X*4))/(ps*.52))
        elif pupil=='drop': d=np.hypot(X/(ps*(1-.35*np.clip(X/ps,-1,1))),y/ps)
        elif pupil=='none': d=np.full(r.shape,9.)
        o=o+(H('#07090f')-o)*(1-ss(.93,1.07,d))[...,None]
        if not glow:
            for hx,hy,hr in((-.24,.30,.19),(.24,-.26,.09)): o=o+(1-o)*(1-ss(hr-.03,hr+.03,np.hypot(x-hx,y-hy)))[...,None]
        return o+(H(rim)-o)*ss(.90,.95,r)[...,None]
    return f
def evolui(r,c):
    """pele de exemplar gigante/trofeu: dorso mais fundo, manchas, cicatrizes e pontilhado dourado"""
    s,a=c['s'],c['a']; r=r*(1-.20*(1-ss(.05,.42,a)))[...,None]; r=r**1.06
    m=1-ss(.75,1.05,dots(s*17,a*9,.30,.3,9)); r=r*(1-.22*m*(1-ss(.4,.62,a)))[...,None]
    for k in range(3): 
        d,t=seg(s*2.1,a,(.92+k*.085,.30+k*.02),(1.02+k*.085,.56-k*.03)); w=.013*np.sin(pi*np.clip(t,.02,.98)); r=r+(H('#ffe9e2')-r)*((1-ss(w,w+.008,d))*.9)[...,None]; r=r*(1-.35*band(d,w+.012,.006,.006))[...,None]
    d=np.hypot((s*2.1*13)%1-.5,(a-.47)*2.1*3.0*4.2)/.30; r=r+(H('#ffd76a')-r)*((1-ss(.8,1.1,d))*ss(.30,.34,s)*(1-ss(.93,.96,s)))[...,None]
    return r
# ---------- construtor ----------
class Sk:
    def __init__(s,nome,L=1.):
        s.nome=nome; s.L=L; s.v=[];s.f=[];s.uv=[];s.w=[];s.gl=[]; s.rec=[]; s.mx=False; s.fila=None; s.bn={}; s.cam=0; s.bone=None
    # ossos em unidades normalizadas
    def osso(s,n,a,b,pai=None): s.bn[n]=(V(a),V(b),pai)
    def cadeia(s,pts,nomes,pai=None,eixo=1):
        """pontos -> ossos em sequencia; devolve funcao de peso por projecao na coordenada do eixo"""
        P=[V(p) for p in pts]; pr=pai
        for i,n in enumerate(nomes): s.osso(n,P[i],P[i+1],pr); pr=n
        ys=[p[eixo] for p in P]; mid=[(ys[i]+ys[i+1])/2 for i in range(len(nomes))]
        def f(p):
            y=p[eixo]
            if y>=mid[0]: return [(nomes[0],1)]
            for i in range(len(mid)-1):
                if y>=mid[i+1]: k=(mid[i]-y)/(mid[i]-mid[i+1]); k=k*k*(3-2*k); return [(nomes[i],1-k),(nomes[i+1],k)]
            return [(nomes[-1],1)]
        return f
    def peixe(s,ys):
        """cadeia padrao pedida no documento"""
        s.osso('Fish_Root',(0,ys[0],0),(0,ys[0]-.05,0))
        s.sp=s.cadeia([(0,y,0) for y in ys],['Spine_01','Spine_02','Spine_03','Spine_04','Tail_Base','Tail_Tip'],'Fish_Root'); s.bone=s.sp
    def ret(s,w,h,paint,ctx,novo=True):
        if s.fila is not None: return s.fila.pop(0)
        s.rec.append(dict(w=max(w,.02),h=max(h,.02),p=paint,c=ctx)); return len(s.rec)-1
    def patch(s,vs,fs,uvs,wh,paint,bone=None,ctx=None,out=None,rid=None,glow=0):
        """vs nx3, uvs nx2 (s,t). bone: funcao(p) | nome | lista por vertice"""
        vs=np.asarray(vs,float); r=s.ret(wh[0],wh[1],paint,ctx) if rid is None else rid
        fs=[list(f) for f in fs]
        if out is not None:
            t=0
            for f in fs:
                a,b,c=vs[f[0]],vs[f[1]],vs[f[2]]; n=np.cross(b-a,c-a)
                if len(f)>3: n=n+np.cross(c-a,vs[f[3]]-a)
                t+= (n@((a+c)/2)) if isinstance(out,str) else n@np.asarray(out,float)
            if isinstance(out,str): # volume em torno do centro
                ce=vs.mean(0); t=0
                for f in fs:
                    a,b,c=vs[f[0]]-ce,vs[f[1]]-ce,vs[f[2]]-ce; t+=np.cross(a,b)@c
                    if len(f)>3: t+=np.cross(a,c)@(vs[f[3]]-ce)
            if t<0: fs=[f[::-1] for f in fs]
        bone=bone or s.bone; b0=len(s.v)
        for i,p in enumerate(vs):
            w=bone(p) if callable(bone) else bone[i] if isinstance(bone,list) else [(bone,1)]
            if isinstance(w,str): w=[(w,1)]
            if s.mx: p=(-p[0],p[1],p[2]); w=[(n.replace('Right','Left'),x) for n,x in w]
            s.v.append(tuple(p)); s.w.append(w)
        for f in fs:
            f=f[::-1] if s.mx else f; s.f.append([b0+i for i in f]); s.uv.append([(r,uvs[i][0],uvs[i][1]) for i in f]); s.gl.append(glow)
        return r
    def both(s,fn):
        a=len(s.rec); fn(); s.fila=list(range(a,len(s.rec))); s.mx=True; fn(); s.mx=False; s.fila=None
    def grid(s,P,S,Tt,paint,wh=None,bone=None,out='vol',k=1,ctx=None,rid=None,glow=0,W=None):
        P=np.asarray(P,float); a,b=P.shape[:2]; vs=P.reshape(-1,3); fs=[(i*b+j,i*b+j+1,(i+1)*b+j+1,(i+1)*b+j) for i in range(a-1) for j in range(b-1)]
        S=np.broadcast_to(np.asarray(S,float)[:,None],(a,b)) if np.ndim(S)==1 else S; Tt=np.broadcast_to(np.asarray(Tt,float)[None],(a,b)) if np.ndim(Tt)==1 else Tt
        if wh is None:
            la=np.linalg.norm(np.diff(P,axis=0),axis=2).sum(0).max(); lb=np.linalg.norm(np.diff(P,axis=1),axis=2).sum(1).max(); wh=(la*k,lb*k*(np.ptp(Tt) and 1))
        fs=[f for f in fs]
        return s.patch(vs,fs,np.stack([S,Tt],-1).reshape(-1,2),wh,paint,W or bone,ctx,out,rid,glow)
    # tubo por curva; t = |angulo|/pi (0 em cima)
    def tubo(s,pts,rad,paint,n=8,m=None,bone=None,k=1,flat_=1,up=(0,0,1),glow=0,suave=True,bump=None):
        m=m or max(3,len(pts)); P=sm(pts,m) if suave else (lambda q:np.stack([np.interp(np.linspace(0,1,m),np.linspace(0,1,len(q)),q[:,z]) for z in range(3)],-1))(np.array(pts,float)); R=np.interp(np.linspace(0,1,m),np.linspace(0,1,len(rad)),rad) if hasattr(rad,'__len__') else np.full(m,rad)
        L=[]; x=None
        for i in range(m):
            d=P[min(i+1,m-1)]-P[max(i-1,0)]; d=d/np.linalg.norm(d)
            if x is None:
                u=np.array(up,float); u=u-d*(u@d)
                if np.linalg.norm(u)<1e-3: u=np.array((0,1.,0))-d*d[1]
                x=u/np.linalg.norm(u)
            else: x=x-d*(x@d); x/=np.linalg.norm(x)
            y=np.cross(d,x); r=R[i]*(bump(i/(m-1)) if bump else 1)
            L.append([P[i]+x*math.cos(a)*r+y*math.sin(a)*r*flat_ for a in np.linspace(-pi,pi,n+1)])
        S=np.linspace(0,1,m); T=np.abs(np.linspace(-1,1,n+1)); L=np.array(L)
        r=s.grid(L,S,T,paint,wh=(np.linalg.norm(np.diff(P,axis=0),axis=1).sum()*k,max(R)*pi*k),bone=bone,glow=glow)
        for e,ri in((0,R[0]),(m-1,R[-1])):
            if ri>.004*1: s.patch(np.vstack([L[e][:-1],P[e][None]]),[(j,(j+1)%n,n) for j in range(n)],[(S[e],T[j]) for j in range(n)]+[(S[e],.5)],(0,0),None,bone,out=(P[e]-P[1 if e==0 else m-2]),rid=r,glow=glow)
        return P
    def bola(s,c,r,paint,n=10,m=7,bone=None,k=1,R=None,glow=0,fn=None):
        r=(r,)*3 if not hasattr(r,'__len__') else r; L=[]
        for i in range(m+1):
            b=-pi/2+pi*i/m; row=[]
            for a in np.linspace(-pi,pi,n+1):
                p=V((math.sin(a)*math.cos(b)*r[0],math.cos(a)*math.cos(b)*r[1],math.sin(b)*r[2]))
                if fn: p=V(fn(p))
                if R: p=R@p
                row.append(tuple(p+V(c)))
            L.append(row)
        return s.grid(L,np.linspace(0,1,m+1),np.abs(np.linspace(-1,1,n+1)),paint,wh=(pi*max(r)*k,pi*max(r)*k),bone=bone,glow=glow)
    def fin(s,raiz,ponta,paint,nr=6,nv=3,th=.012,bulge=(0,0,0),bone=None,sc=0,k=1.,osso=None,base=None,curl=None,glow=0,lado=None,fe=True):
        """membrana com raios: raiz(u)->ponta(u). osso: nome que manda na parte de fora"""
        nu=nr*2 if sc else nr; A=sm(raiz,nu+1); B=sm(ponta,nu+1); B=A+(B-A)*(1+(.3 if fe else 0)*EVO[0]); vv=np.linspace(0,1,nv+1); P=np.zeros((nv+1,nu+1,3)); bu=np.array(bulge,float)
        for j in range(nu+1):
            q=1-(sc if j%2 else 0)
            for i,v in enumerate(vv):
                w=v*q; P[i,j]=A[j]*(1-w)+B[j]*w+bu*math.sin(pi*w)*(1 if sc==0 else 1)
                if curl: P[i,j]+=np.array(curl(w,j/nu))
        N=np.cross(np.gradient(P,axis=0),np.gradient(P,axis=1)); N/=np.linalg.norm(N,axis=2)[...,None]+1e-9
        T=th*np.maximum(.07,((1-vv)**.8)[:,None]*(np.clip(np.sin(np.linspace(0,pi,nu+1)),0,1)**.5)[None]); b0=base or s.bone
        if osso:
            W=[]
            for i in range(nv+1):
                for j in range(nu+1):
                    k_=float(ss(0,.45,vv[i])); bb=b0(P[i,j]) if callable(b0) else [(b0,1)]; W.append([(n,x*(1-k_)) for n,x in bb]+[(osso,k_)])
        else: W=None
        S=vv;U=np.linspace(0,1,nu+1); a=s.grid(P+N*T[...,None],S,U,paint,k=k,bone=b0,W=W,out=N.mean((0,1)),glow=glow)
        s.grid(P-N*T[...,None],S,U,paint,bone=b0,W=W,out=-N.mean((0,1)),rid=a,glow=glow); return P
    def olho(s,c,nrm,r,paint,fr=(0,1,0),bojo=.55,bone='Spine_01',palp=None,k=2.2,glow=0,seg_=14,an=3):
        """olho em calota, textura em disco. palp=(cobertura,inclinacao graus,pintura)"""
        n=V(nrm).normalized(); f=V(fr); f=(f-n*f.dot(n)).normalized(); u=n.cross(f); u=u if u.z>0 else -u; c=V(c);
        def pt(x,y,e=1): q=min(1,x*x+y*y); return tuple(c+f*(x*r*e)+u*(y*r*e)+n*(r*bojo*e*math.sqrt(max(0,1-q*.98))))
        vs=[pt(0,0)];uv=[(.5,.5)];fs=[]
        for i in range(1,an+1):
            q=math.sin(pi/2*i/an)
            for j in range(seg_): a=2*pi*j/seg_; x,y=q*math.cos(a),q*math.sin(a); vs.append(pt(x,y)); uv.append((.5+x*.5,.5-y*.5))
        for j in range(seg_):
            fs.append((0,1+j,1+(j+1)%seg_))
            for i in range(an-1): a=1+i*seg_;b=a+seg_; fs.append((a+j,b+j,b+(j+1)%seg_,a+(j+1)%seg_))
        s.patch(vs,fs,uv,(r*k,r*k),paint,bone,out=n,glow=glow)
        if palp:
            co,inc,pp=palp; t=math.radians(inc); L=[]; m=9
            for row in range(5):
                l=[]
                for j in range(m):
                    cut=1-2*co; hw=math.sqrt(max(0,1-cut*cut))*.999; x=-hw+2*hw*j/(m-1); top=math.sqrt(max(0,1-x*x));
                    if row==0: y=cut;e=.98
                    else: y=cut+(top-cut)*(row-1)/3; e=1.10
                    X=x*math.cos(t)-y*math.sin(t); Y=x*math.sin(t)+y*math.cos(t); l.append(pt(X,Y,e))
                L.append(l)
            s.grid(L,np.array([0,.08,.4,.7,1]),np.linspace(0,1,m),pp,wh=(r*1.2,r*1.6),bone=bone,out=n)
    # corpo por perfis; ctrl: (y, topo, base, meia largura, centro z)
    def corpo(s,ctrl,paint,nu=8,nl=8,m=26,boca=None,e=1.,k=1.,disp=None,wk=1.,dens=None):
        c=np.array([list(q)+[0]*(5-len(q)) for q in ctrl],float); c=c[np.argsort(c[:,0])]
        if EVO[0]: q=(c[:,0]-c[0,0])/np.ptp(c[:,0]); g=np.exp(-((q-.66)/.2)**2); c[:,1]*=1+.17*g; c[:,2]*=1+.07*g; c[:,3]*=1+.12*g
        F=[PC(c[:,0],c[:,i]) for i in range(1,5)]; s.F=F
        y1,y0=c[-1,0],c[0,0]; am=(boca or {}).get('a',.62)*pi; E=e if callable(e) else (lambda y:e)
        def P(y,a):
            y=np.asarray(y,float);a=np.asarray(a,float); u,d,w,z=[f(y) for f in F]; q=E(y); si,co=np.sin(a),np.cos(a)
            X=w*np.sign(si)*np.abs(si)**q; Z=np.where(co>0,u,d)*np.sign(co)*np.abs(co)**q+z; Y=y+0*a
            if disp: X,Y,Z=disp(X,Y,Z,y,np.abs((a+pi)%(2*pi)-pi)/pi)
            return np.stack(np.broadcast_arrays(X,Y,Z),-1)
        s.P=P; q=np.linspace(0,1,m); ys=y1-(y1-y0)*(dens(q) if dens else (.45*q+.55*q**1.5)); ys[0]=y1; ys[-1]=y0
        A=np.r_[np.linspace(-am,am,nu+1),np.linspace(am,2*pi-am,nl+1)[1:]]; T=np.abs((A+pi)%(2*pi)-pi)/pi; T[-1]=T[0]; sv=lambda y:(y1-np.asarray(y))/(y1-y0)
        if boca: yc=boca['y']; ys=np.r_[yc,ys[ys<yc-.008*(y1-y0)]]
        g=lambda yy,aa:np.array([[P(y,a) for a in aa] for y in yy])
        lar=max(c[:,1]+c[:,2])*1.35
        def px(cx):
            Y=y1-(y1-y0)*cx['s']; pp=P(Y,cx['t']*pi); cx.update(x=pp[...,0],y=Y,z=pp[...,2],a=cx['t']); r_=paint(cx); return evolui(r_,cx) if EVO[0] else r_
        r=s.grid(g(ys,A),sv(ys),T,px,wh=((y1-y0)*k,lar*k)); s.rcorpo=r; s.ys=(y1,y0)
        last=P(y0,A)
        if F[2](y0)>.004: s.patch(np.vstack([last[:-1],last.mean(0)[None]]),[(j,(j+1)%(len(A)-1),len(A)-1) for j in range(len(A)-1)],[(1,t) for t in T[:-1]]+[(1,.5)],(0,0),None,out=(0,-1,0),rid=r)
        if boca:
            mb=boca.get('m',7); yb=y1-(y1-yc)*np.linspace(0,1,mb)[::-1]**1.6; yb[0]=yc; AU,AL=A[:nu+1],A[nu:]; TU,TL=T[:nu+1],T[nu:]
            up=g(yb,AU); lo=g(yb,AL); zc=float(P(yc,am)[2]); gp=math.radians(boca.get('abre',8)); ju=boca.get('ju',1.); lj=boca.get('lj',1.)
            def jaw(p):
                p=np.array(p,float); d=p[...,1]-yc; h=p[...,2]-zc; f=ss(0,.02,d/(y1-yc)*.4); p[...,0]*=1-(1-lj)*ss(0,.5,d/(y1-yc)); d=d*ju
                p[...,1]=yc+d*math.cos(gp)+h*math.sin(gp)*f; p[...,2]=zc+h*(1-f)+(h*math.cos(gp)-d*math.sin(gp))*f; return p
            lo=jaw(lo); s.jaw=jaw; s.osso('Jaw',(0,yc,zc),(0,y1,zc-.01),'Spine_01')
            jw=lambda n_:[[('Spine_01',1-min(1,i/1.5)),('Jaw',min(1,i/1.5))] for i in range(mb) for _ in range(n_)]
            s.grid(up,sv(yb),TU,px,rid=r,bone='Spine_01',out=(0,0,1)); s.grid(lo,sv(yb),TL,px,rid=r,W=jw(nl+1),out=(0,0,-1))
            ip=boca.get('dentro') or flat('#5a1330','#c2476a','s'); ri=None
            for R_,sg,b_,o in((up,1,None,(0,0,-1)),(lo,-1,jw(5),(0,0,1))):
                l=[]
                for i in range(mb):
                    a,b=R_[i][0],R_[i][-1]; hh=(abs(R_[i][:,2].max()-R_[i][:,2].min()))*.42*float(ss(0,.35,i/(mb-1))); l.append([a+(b-a)*q+np.array((0,0,sg*hh*math.sin(pi*q)**.6)) for q in np.linspace(0,1,5)])
                l=np.array(l); l=l if sg>0 else l[:,::-1]; x=s.grid(l,np.linspace(0,1,mb),np.abs(np.linspace(-1,1,5)),ip,wh=((y1-yc)*k*.5,.04),bone=b_ or 'Spine_01',out=o,rid=ri); ri=x
            s.up,s.lo,s.yb,s.am,s.yc,s.zc=up,lo,yb,am,yc,zc
    def dentes(s,n,h,paint=flat('#fff7e0','#ffffff'),r=None,i0=.2,i1=.98,baixo=True,cima=True,var=.3,seed=1):
        """dentes na linha da boca, dos dois lados"""
        r=r or h*.3;
        def um():
            for R_,sg,b,on in((s.up,-1,'Spine_01',cima),(s.lo,1,'Jaw',baixo)):
                if not on: continue
                e=R_[:,-1] if sg<0 else R_[:,0]
                if e[-3][0]<0: e=R_[:,0] if sg<0 else R_[:,-1]
                for k in range(n):
                    t=(i0+(i1-i0)*(k+(.5 if sg>0 else 0))/n)*(len(e)-1); i=min(len(e)-2,int(t)); p=e[i]*(1-t+i)+e[i+1]*(t-i); hh=h*(1-var*_h(k,sg,seed)); p=p*np.array((.93,1,1))
                    s.tubo([p-np.array((0,0,sg*h*.12)),p+np.array((0,hh*.12,sg*hh))],[r,.001],paint,4,2,b,suave=False)
        s.both(um)
    # -------- saida --------
    def atlas(s,sz=1024,ss_=2,pad=3):
        order=sorted(range(len(s.rec)),key=lambda i:-s.rec[i]['h'])
        def tenta(q):
            x=y=h=pad; h=0; y=pad; x=pad
            for i in order:
                r=s.rec[i]; w_,h_=max(6,int(r['w']*q)),max(6,int(r['h']*q))
                if w_>sz-2*pad: return False
                if x+w_+pad>sz: x=pad;y+=h+2*pad;h=0
                r['R']=(x,y,w_,h_); x+=w_+2*pad; h=max(h,h_)
                if y+h+pad>sz: return False
            return True
        a,b=1,20000
        for _ in range(26):
            m=(a+b)/2
            if tenta(m): a=m
            else: b=m
        tenta(a); im=np.zeros((sz,sz,3));
        for r in s.rec:
            x,y,w_,h_=r['R']; W_,H_=(w_+2*pad)*ss_,(h_+2*pad)*ss_
            u=np.clip(((np.arange(W_)+.5)/ss_-pad)/w_,0,1); v=np.clip(((np.arange(H_)+.5)/ss_-pad)/h_,0,1); S,T=np.meshgrid(u,v); q=np.clip(r['p'](dict(s=S,t=T)),0,1)
            q=cv2.resize(q.astype(np.float32),(w_+2*pad,h_+2*pad),interpolation=cv2.INTER_AREA); im[y-pad:y+h_+pad,x-pad:x+w_+pad]=q
        s.sz=sz; s.img=(im*255+.5).astype(np.uint8); return s.img
    def monta(s,sz=1024,ang=60,pasta='/root/art/out/peixes/'):
        os.makedirs(pasta,exist_ok=True); s.atlas(sz); f=pasta+'T_'+s.nome+'.png'; cv2.imwrite(f,s.img[...,::-1]); L=s.L
        mt=bpy.data.materials.new('M_'+s.nome); mt.use_nodes=True; nt=mt.node_tree; bs=nt.nodes['Principled BSDF']; tx=nt.nodes.new('ShaderNodeTexImage'); tx.image=bpy.data.images.load(f); nt.links.new(tx.outputs[0],bs.inputs['Base Color']); bs.inputs['Roughness'].default_value=.38
        ar=bpy.data.armatures.new('Rig_'+s.nome); ao=bpy.data.objects.new('Rig_'+s.nome,ar); sc=bpy.context.scene.collection; sc.objects.link(ao); bpy.context.view_layer.objects.active=ao; bpy.ops.object.mode_set(mode='EDIT')
        for n,(h,t,p) in s.bn.items():
            e=ar.edit_bones.new(n); e.head=h*L; e.tail=t*L if (t-h).length>1e-4 else (t+V((0,-.02,0)))*L; e.roll=0
            if p: e.parent=ar.edit_bones[p]
        bpy.ops.object.mode_set(mode='OBJECT'); out=[ao]
        camadas=sorted(set(s.gl))
        for g in camadas:
            ix=[i for i,x in enumerate(s.gl) if x==g]; us=sorted({v for i in ix for v in s.f[i]}); mp={v:i for i,v in enumerate(us)}
            nm=s.nome+{0:'',1:'_Brilho',2:'_Veu'}[g]; me=bpy.data.meshes.new(nm); me.from_pydata([tuple(q*L for q in s.v[v]) for v in us],[],[[mp[v] for v in s.f[i]] for i in ix]); l=me.uv_layers.new(name='UVMap')
            for p,i in zip(me.polygons,ix):
                for li,(r,a,b) in zip(p.loop_indices,s.uv[i]): x,y,w_,h_=s.rec[r]['R']; l.data[li].uv=((x+a*w_)/sz,1-(y+b*h_)/sz)
            o=bpy.data.objects.new(nm,me); sc.objects.link(o); vg={n:o.vertex_groups.new(name=n) for n in s.bn}
            for v in us:
                W=s.w[v]; t=sum(x for _,x in W) or 1; W=sorted(W,key=lambda q:-q[1])[:4]
                for n,x in W:
                    if x/t>1e-3: vg[n].add([mp[v]],x/t,'ADD')
            bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=2e-5*L); bmesh.ops.dissolve_degenerate(bm,dist=1e-6*L,edges=bm.edges); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(me); bm.free()
            for p in me.polygons: p.use_smooth=True
            me.set_sharp_from_angle(angle=math.radians(ang)); me.materials.append(mt);
            if g==1:
                m2=mt.copy(); m2.name='M_%s_Brilho'%s.nome; me.materials.clear(); me.materials.append(m2); b2=m2.node_tree.nodes['Principled BSDF']; t2=[q for q in m2.node_tree.nodes if q.type=='TEX_IMAGE'][0]; m2.node_tree.links.new(t2.outputs[0],b2.inputs['Emission Color']); b2.inputs['Emission Strength'].default_value=.75
            if g==2:
                m2=mt.copy(); m2.name='M_%s_Veu'%s.nome; me.materials.clear(); me.materials.append(m2); m2.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value=.55
            o.parent=ao; md=o.modifiers.new('Rig','ARMATURE'); md.object=ao; out.append(o)
        return out
def tris(o): return len(o.data.polygons)
# ---------- foto ----------
def cena(res=(1000,750),sam=32):
    sc=bpy.context.scene; w=bpy.data.worlds.get('w') or bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.45,.7,.95,1); w.node_tree.nodes['Background'].inputs[1].default_value=.8
    for e,rt,c in((3.0,(38,0,30),(1,.96,.88)),(1.5,(68,0,-150),(.55,.85,1)),(.6,(100,0,60),(.8,.9,1))):
        l=bpy.data.lights.new('s','SUN'); l.energy=e; l.angle=.15; l.color=c; o=bpy.data.objects.new('s',l); o.rotation_euler=[math.radians(x) for x in rt]; sc.collection.objects.link(o)
    sc.render.engine='CYCLES'; sc.cycles.samples=sam; sc.cycles.use_denoising=True; sc.cycles.max_bounces=3; sc.cycles.transparent_max_bounces=6
    sc.render.resolution_x,sc.render.resolution_y=res; sc.view_settings.view_transform='Standard'; sc.render.film_transparent=True
    c=bpy.data.cameras.new('c'); c.lens=70; c.clip_end=5000; co=bpy.data.objects.new('c',c); sc.collection.objects.link(co); sc.camera=co
def pose(ao,d):
    """d: {osso:(rx,ry,rz) graus no espaco do modelo}"""
    for n,r in d.items():
        b=ao.pose.bones.get(n)
        if not b: continue
        R=(M.Rotation(math.radians(r[2]),3,'Z')@M.Rotation(math.radians(r[1]),3,'Y')@M.Rotation(math.radians(r[0]),3,'X')); A=b.bone.matrix_local.to_3x3(); b.matrix_basis=(A.inverted()@R@A).to_4x4()
        if len(r)>3: b.matrix_basis=M.Translation(A.inverted()@V(r[3:6]))@b.matrix_basis
def foto(objs,path,az=28,el=14,folga=1.1,rolo=0):
    sc=bpy.context.scene
    for o in sc.objects:
        if o.type=='MESH': o.hide_render=o not in objs
    bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); P=[]
    for o in objs: e=o.evaluated_get(dg); me=e.to_mesh(); mw=np.array(e.matrix_world); q=np.array([v.co[:] for v in me.vertices]); P.append(q@mw[:3,:3].T+mw[:3,3])
    P=np.vstack(P); a,b=math.radians(az),math.radians(el); d=V((math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b))); q=(-d).to_track_quat('-Z','Y'); R=q.to_matrix()@M.Rotation(math.radians(rolo),3,'Z'); co=sc.camera; co.rotation_euler=R.to_euler()
    r,u=np.array(R.col[0]),np.array(R.col[1]); dd=np.array(d); xs,ys,zs=P@r,P@u,P@dd; asp=sc.render.resolution_x/sc.render.resolution_y; s_=max(np.ptp(xs),np.ptp(ys)*asp)
    c=r*(xs.max()+xs.min())/2+u*(ys.max()+ys.min())/2+dd*(zs.max()+zs.min())/2; co.location=V(c+dd*(s_*folga*70/36+np.ptp(zs)*.35)); sc.render.filepath=path; bpy.ops.render.render(write_still=True)
