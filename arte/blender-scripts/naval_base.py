# base.py: ferramentas para esculpir os NPCs por código. Frente = -Y, esquerda do personagem = +X, cima = +Z. 1 unidade = 1 stud, origem = HumanoidRootPart.
import bpy, bmesh, math, json, numpy as np
from mathutils import Vector as Ve, Matrix as Ma
KINDS=['tecido','pele','cabelo','palha','couro','metal','liso','flor','trico','brilho','casco','deque','madeira','tinta','aco','pedra','gelo','bambu','lona']
AOD=[.42]
SAIDA='/root/naval/out'
def H(h): h=h.lstrip('#'); c=np.array([int(h[i:i+2],16) for i in(0,2,4)])/255; return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def A(*p): return np.array(p,float)
def nz(v): v=np.asarray(v,float); return v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-9)
def mix(a,b,t): return a+(b-a)*t
def rotm(rx=0,ry=0,rz=0): return np.array((Ma.Rotation(math.radians(rz),3,'Z')@Ma.Rotation(math.radians(ry),3,'Y')@Ma.Rotation(math.radians(rx),3,'X')))
class Boneco:
    def __init__(s,nome): s.nome=nome; s.v=[];s.f=[];s.c=[];s.k=[];s.b=[];s.osso='UpperTorso';s.n=0;s.dica=None;s.dk=[]
    def add(s,v,f,cor,kind='tecido',osso=None):
        v=np.asarray(v,float); c=cor(v) if callable(cor) else np.broadcast_to(H(cor) if isinstance(cor,str) else cor,(len(v),3))
        s.v.append(v); s.c.append(np.array(c)); s.f+=[[i+s.n for i in q] for q in f]; s.k+=[KINDS.index(kind)]*len(f); s.b+=[osso or s.osso]*len(f); s.dk+=[s.dica]*len(f); s.n+=len(v)
    def loft(s,R,cor,kind='tecido',cap=(1,1),fecha=True,osso=None,gros=0):
        R=np.asarray(R,float); m,n=R.shape[:2]; v=R.reshape(-1,3); f=[]
        for i in range(m-1):
            for j in range(n if fecha else n-1): k=(j+1)%n; f.append([i*n+j,i*n+k,(i+1)*n+k,(i+1)*n+j])
        if fecha:
            ex=[]
            if cap[0]: c=len(v)+len(ex); ex.append(R[0].mean(0)); f+=[[c,(j+1)%n,j] for j in range(n)]
            if cap[1]: c=len(v)+len(ex); ex.append(R[-1].mean(0)); f+=[[c,(m-1)*n+j,(m-1)*n+(j+1)%n] for j in range(n)]
            if ex: v=np.vstack([v,ex])
        if gros: # casca com espessura: segunda face para dentro
            N=len(v); du=np.gradient(R,axis=0); dv=(np.roll(R,-1,1)-np.roll(R,1,1)) if fecha else np.gradient(R,axis=1); nn=nz(np.cross(dv,du)); inn=(R-nn*gros).reshape(-1,3); f=f+[[a+N for a in q[::-1]] for q in f]
            for i in(0,m-1):
                for j in range(n if fecha else n-1): k=(j+1)%n; q=[i*n+j,i*n+k,i*n+k+N,i*n+j+N]; f.append(q[::-1] if i==0 else q)
            if not fecha:
                for i in range(m-1): f.append([i*n,(i+1)*n,(i+1)*n+N,i*n+N]); f.append([i*n+n-1,i*n+n-1+N,(i+1)*n+n-1+N,(i+1)*n+n-1])
            v=np.vstack([v,inn])
        s.add(v,f,cor,kind,osso)
    def quadro(s,P,ref):
        P=np.asarray(P,float); T=nz(np.gradient(P,axis=0)); X=[]; x=np.asarray(ref,float)
        for t in T: x=nz(x-t*np.dot(x,t)); X.append(x)
        X=np.array(X); return P,X,np.cross(T,X)
    def tubo(s,P,rx,cor,ry=None,n=12,ref=(1,0,0),kind='tecido',exp=2,red=(1,1),osso=None):
        P=[A(*p) for p in P]; rx=list(np.broadcast_to(rx,len(P)).astype(float)); ry=list(np.broadcast_to(rx if ry is None else ry,len(P)).astype(float))
        fino=max(rx+ry)<.055; n=min(n,5) if fino else (min(n,10) if max(rx+ry)<.2 else n)
        def ponta(i,j,z):
            d=nz(P[i]-P[j]); r=min(rx[i],ry[i])*.55; e=[(P[i]+d*r,.55)] if fino else [(P[i]+d*r*.62,.80),(P[i]+d*r,.42)]; return [(p,rx[i]*k,ry[i]*k) for p,k in e]
        L=[(P[i],rx[i],ry[i]) for i in range(len(P))]
        if red[1]: L=L+ponta(-1,-2,1)
        if red[0]: L=ponta(0,1,0)[::-1]+L
        P_,X,Y=s.quadro([l[0] for l in L],ref); a=np.arange(n)*2*math.pi/n; ca,sa=np.cos(a),np.sin(a); ca,sa=np.sign(ca)*abs(ca)**(2/exp),np.sign(sa)*abs(sa)**(2/exp)
        R=np.array([P_[i]+np.outer(ca,X[i])*L[i][1]+np.outer(sa,Y[i])*L[i][2] for i in range(len(L))]); s.loft(R,cor,kind,osso=osso)
    def bez(s,p0,p1,p2,m=6): t=np.linspace(0,1,m)[:,None]; return (1-t)**2*A(*p0)+2*t*(1-t)*A(*p1)+t*t*A(*p2)
    def tufo(s,p0,p1,p2,w,cor,cor2=None,th=.45,ref=(1,0,0),n=7,m=6,perfil=None,osso=None,kind='cabelo'):
        P=s.bez(p0,p1,p2,m); t=np.linspace(0,1,m); k=np.interp(t,[0,.25,.55,.8,1],perfil or [.7,1,.92,.6,.12]); c1=H(cor); c2=H(cor2 or cor)
        P_,X,Y=s.quadro(P,ref); a=np.arange(n)*2*math.pi/n; R=np.array([P_[i]+np.outer(np.cos(a),X[i])*w*k[i]+np.outer(np.sin(a),Y[i])*w*th*k[i] for i in range(m)])
        g=np.repeat(t,n); cc=np.vstack([mix(c1,c2,g[:,None]),c1[None],c2[None]]); s.loft(R,lambda v:cc,kind,osso=osso)
    def elips(s,c,r,cor,n=14,m=8,R=None,kind='liso',exp=2,osso=None,corta=None):
        r=np.broadcast_to(r,3).astype(float)
        if max(r)<.075 and kind!='brilho': n,m=min(n,7),min(m,5)
        b=np.linspace(-math.pi/2,math.pi/2,m+1)[1:-1]; a=np.arange(n)*2*math.pi/n; e=2/exp; sg=lambda x:np.sign(x)*abs(x)**e
        Q=np.array([np.stack([sg(np.cos(a)*np.cos(q)) if exp==2 else sg(np.cos(a))*abs(np.cos(q))**e,sg(np.sin(a)*np.cos(q)) if exp==2 else sg(np.sin(a))*abs(np.cos(q))**e,np.full(n,sg(np.sin(q)))],1) for q in b])*r
        if corta is not None: Q[...,2]=np.maximum(Q[...,2],corta*r[2])
        v=Q.reshape(-1,3); v=np.vstack([v,[0,0,max(-r[2],(corta or -9)*r[2])],[0,0,r[2]]]); N=len(v); f=[]
        for i in range(m-2):
            for j in range(n): k=(j+1)%n; f.append([i*n+j,i*n+k,(i+1)*n+k,(i+1)*n+j])
        for j in range(n): k=(j+1)%n; f.append([N-2,k,j]); f.append([N-1,(m-2)*n+j,(m-2)*n+k])
        if R is not None: v=v@np.asarray(R).T
        s.add(v+A(*c),f,cor,kind,osso)
    def torno(s,prof,c,cor,n=20,R=None,kind='liso',osso=None,ond=None,cap=(1,1),esc=(1,1)):
        a=np.arange(n)*2*math.pi/n; Q=np.array([np.stack([np.cos(a)*r*esc[0],np.sin(a)*r*esc[1],np.full(n,z)],1) for r,z in prof])
        if ond is not None: Q=ond(Q)
        if R is not None: Q=Q@np.asarray(R).T
        s.loft(Q+A(*c),cor,kind,cap=cap,osso=osso)
    def caixa(s,c,sz,cor,R=None,kind='liso',osso=None,ch=.2):
        x,y,z=np.array(sz)/2; h=min(x,y,z)*ch*2; h=min(h,min(x,y,z)*.9); L=[]
        for zz,k in((-z,h),(-z+h,0),(z-h,0),(z,h)):
            X,Y=x-k,y-k; L.append([[X,-Y+h,zz],[X,Y-h,zz],[X-h,Y,zz],[-X+h,Y,zz],[-X,Y-h,zz],[-X,-Y+h,zz],[-X+h,-Y,zz],[X-h,-Y,zz]])
        Q=np.array(L,float); Q=Q@np.asarray(R).T if R is not None else Q; s.loft(Q+A(*c),cor,kind,osso=osso)
    def anel(s,c,R_,r,cor,n=20,k=7,R=None,kind='liso',osso=None,esc=(1,1),arco=(0,360)):
        cheio=arco[1]-arco[0]>=360; a=np.radians(np.linspace(*arco,n+1)); 
        if cheio: a=a[:-1]
        P=np.stack([np.cos(a)*R_*esc[0],np.sin(a)*R_*esc[1],0*a],1); d=nz(np.stack([np.cos(a),np.sin(a),0*a],1)); b=np.arange(k)*2*math.pi/k; Q=np.array([P[i]+np.outer(np.cos(b),d[i])*r+np.outer(np.sin(b),A(0,0,1))*r for i in range(len(a))])
        if R is not None: Q=Q@np.asarray(R).T
        Q=Q+A(*c); 
        if cheio: s.loft(np.concatenate([Q,Q[:1]]),cor,kind,cap=(0,0),osso=osso)
        else: s.loft(Q,cor,kind,osso=osso)
    # ---- corpo ----
    HC=A(0,0,1.86); HR=A(.86,.76,.80)
    def fy(s,x,z,lift=0): # superfície do rosto
        u=abs(x)/s.HR[0]; w=abs(z-s.HC[2])/s.HR[2]; q=s.queixo(z); u=u/q; k=max(0,1-u**2.3-w**2.3); return -(k**(1/2.3))*s.HR[1]*q-lift
    def queixo(s,z): d=max(0,(s.HC[2]-z)/s.HR[2]); return 1-.16*min(d,1)**2
    def cabeca(s,pele,orelha=True):
        s.osso='Head'; r=s.HR; n,m=28,16; a=np.arange(n)*2*math.pi/n; e=2/2.3; sg=lambda x:np.sign(x)*abs(x)**e; Q=[]
        for q in np.linspace(-math.pi/2,math.pi/2,m+1)[1:-1]:
            z=sg(np.sin(q))*r[2]; k=s.queixo(z+s.HC[2]); w=abs(np.cos(q))**e; Q.append(np.stack([sg(np.cos(a))*w*r[0]*k,sg(np.sin(a))*w*r[1]*k,np.full(n,z)],1))
        s.loft(np.array(Q)+s.HC,pele,'pele')
        s.tubo([(0,.04,.85),(0,.02,1.3)],[.30,.30],pele,n=12,kind='pele',osso='UpperTorso')
        if orelha:
            for x in(-1,1): s.elips((x*.85,.03,1.80),(.09,.15,.18),pele,10,6,kind='pele'); s.elips((x*.90,-.02,1.80),(.05,.08,.11),mix(H(pele),H('#b0503c'),.45),8,5,kind='pele')
    def noRosto(s,x,z,l=0): return A(x,s.fy(x,z,l),z)
    def giro(s,x,z): # orienta plaquinha na superfície
        p=s.noRosto(x,z); a=s.noRosto(x+.02,z)-s.noRosto(x-.02,z); b=s.noRosto(x,z+.02)-s.noRosto(x,z-.02); u=nz(a); n=nz(np.cross(u,b)); return np.stack([u,-n,nz(np.cross(n,u))*1],1) if False else np.stack([u,n*-1,np.cross(u,-n)],1)
    def olhos(s,iris,x=.31,z=1.87,cil='#2a1a14',w=.155,h=.20,palp=None,cilios=False):
        for g in(-1,1):
            X=g*x; R=s.giro(X,z); o=lambda dx,dz,l:s.noRosto(X+dx,z+dz,l)
            s.elips(o(0,0,-.012),(w,.05,h),'#ffffff',16,8,R,'liso')
            s.elips(o(-g*.022,-.01,.022),(w*.70,.03,h*.76),lambda v:np.where((v[:,2:3]<z-.03),mix(H(iris),A(1,1,1),.28),H(iris)),14,7,R,'liso')
            s.elips(o(-g*.024,0,.040),(w*.40,.02,h*.48),'#140d12',12,6,R,'liso')
            s.elips(o(g*.022,.075,.056),(.040,.016,.048),'#ffffff',8,5,R,'brilho'); s.elips(o(-g*.062,-.075,.052),(.020,.010,.024),'#ffffff',7,5,R,'brilho')
            P=[s.noRosto(X+w*1.08*math.cos(q),z+h*1.02*math.sin(q),.020) for q in np.radians(np.linspace(12,168,8))]; s.tubo(P,[.012,.026,.032,.034,.034,.032,.026,.012],cil,n=6,ref=(0,-1,0),kind='liso')
            if cilios:
                for q in(20,42): a=math.radians(q if g>0 else 180-q); b=(math.cos(a),math.sin(a)); s.tubo([s.noRosto(X+w*b[0],z+h*b[1],.03),s.noRosto(X+w*1.42*b[0],z+h*1.32*b[1],.05)],[.022,.006],cil,n=5,kind='liso')
            if palp is not None: s.elips(o(0,h*.55,.012),(w*1.12,.055,h*.56),palp,14,7,R,'pele')
    def sobr(s,cor,x=.32,z=2.17,w=.17,g=.045,inc=.03,arc=.05,tuf=False):
        for k in(-1,1):
            P=[s.noRosto(k*(x+u*w),z+arc*(1-u*u)-inc*u*-1*-1,.03) for u in np.linspace(-1,1,6)]; s.tubo(P,[g*.7,g,g*1.1,g*1.05,g*.8,g*.35],cor,ry=[.03]*6,n=7,ref=(0,0,1),kind='cabelo')
    def nariz(s,pele,r=.105,z=1.66): s.elips(s.noRosto(0,z,.03),(r,r*.95,r*.9),mix(H(pele),H('#e2664a'),.22),12,8,kind='pele')
    def boca(s,z=1.44,w=.17,cor='#7a2a26',arc=.07,g=.022,aberta=False):
        if aberta:
            n=16; P=[]; 
            for q in np.arange(n)*2*math.pi/n: c,d=math.cos(q),math.sin(q); P.append(s.noRosto(c*w,z+(d*.13 if d<0 else d*.025),.012))
            P=np.array(P); s.loft(np.array([P+A(0,.05,0),P]),'#6b1e22','liso'); Q=[s.noRosto(u*w*.82,z+.004,.022) for u in np.linspace(-1,1,6)]; s.tubo(Q,[.012,.026,.028,.028,.026,.012],'#fffaf0',ry=.014,n=6,ref=(0,0,1),kind='liso'); s.elips(s.noRosto(0,z-.085,.012),(w*.5,.02,.04),'#e8707a',10,5,kind='liso')
        else:
            P=[s.noRosto(u*w,z+arc*u*u,.012) for u in np.linspace(-1,1,8)]; s.tubo(P,[.008,g*.8,g,g,g,g,g*.8,.008],cor,n=6,ref=(0,0,1),kind='liso')
    def corado(s,cor='#ff8a72',x=.52,z=1.60,r=.115):
        for g in(-1,1): s.elips(s.noRosto(g*x,z,-.006),(r,.02,r*.68),cor,12,5,s.giro(g*x,z),'pele')
    def tronco(s,cor,larg=.86,prof=.52,barriga=0,ombro=.94,kind='tecido',quadril=None,qp=None,qy=0):
        q=quadril or larg; L=[(-.62,q*.98,qp or prof*1.0,qy),(-.50,q*.985,qp or prof,qy),(-.30,larg*1.0+barriga*.35,prof+barriga*.7,-barriga*.45),(.05,larg*1.0+barriga*.3,prof+barriga*.75,-barriga*.5),(.40,mix(larg,ombro,.75),prof*1.04+barriga*.3,-barriga*.2),(.68,ombro,prof*.98,0),(.86,ombro*.86,prof*.86,.02),(.97,ombro*.60,prof*.66,.03),(1.03,.36,.34,.03)]
        s.tr=L; s.osso='UpperTorso'; s.loft([s.rg(z,a,b,y,2.5) for z,a,b,y in L],cor,kind)
    def rg(s,z,a,b,y=0,exp=2.4,n=24,ang=None):
        t=np.arange(n)*2*math.pi/n-math.pi/2 if ang is None else np.radians(ang); c,d=np.cos(t),np.sin(t); return np.stack([np.sign(c)*abs(c)**(2/exp)*a,np.sign(d)*abs(d)**(2/exp)*b+y,np.full(len(t),z)],1)
    def trz(s,z): a=np.array(s.tr); return [np.interp(z,a[:,0],a[:,i]) for i in(1,2,3)]
    def noTronco(s,ang,z,l=0): # ponto na superfície do tronco. ang 0 = frente, + = esquerda do personagem
        a,b,y=s.trz(z); t=math.radians(ang-90); c,d=math.cos(t),math.sin(t); p=2/2.5; q=A(np.sign(c)*abs(c)**p*(a+l),np.sign(d)*abs(d)**p*(b+l)+y,z); return q
    def faixa(s,pts,w,cor,l=.03,th=.03,kind='couro',osso=None): # tira presa no tronco; pts = [(ang,z)]
        P=[s.noTronco(a,z,l) for a,z in pts]; Q=np.array(P); c=Q*A(1,1,0); s.tiraN(Q,nz(c),w,th,cor,kind,osso)
    def tiraN(s,Q,N,w,th,cor,kind='tecido',osso=None):
        Q=np.asarray(Q,float); T=nz(np.gradient(Q,axis=0)); N=nz(N-T*(N*T).sum(1,keepdims=True)); B=np.cross(N,T); w=np.broadcast_to(w,len(Q))[:,None]/2; h=th
        R=np.stack([Q-B*w-N*h*.3,Q-B*w*.9+N*h,Q+B*w*.9+N*h,Q+B*w-N*h*.3],1); s.loft(R[:,::-1],cor,kind,osso=osso)
    def painel(s,a0,a1,z0,z1,cor,l=.035,kind='tecido',na=10,nzz=7,osso=None,borda=None,gros=.05,wf=None):
        Zs=np.linspace(z0,z1,nzz); R=np.array([[s.noTronco(mix(*( (a0,a1) if wf is None else (a0*wf(z),a1*wf(z)) ),t),z,l) for t in np.linspace(0,1,na)] for z in Zs]); s.loft(R,cor,kind,fecha=False,osso=osso,gros=gros)
        if borda:
            C=np.vstack([R[0],R[1:,-1],R[-1,::-1][1:],R[::-1,0][1:-1]]); s.tubo(np.vstack([C,C[:1]]),.02,borda,n=5,ref=(0,-1,0),kind='tecido',red=(0,0),osso=osso)
    def braco(s,lado,manga,pele,luva=None,arrega=False,punho=None,r=(.32,.285,.265,.235),kind='tecido',curta=False,dedos=True,maopose=0):
        g=1 if lado=='Left' else -1; S,E,W=A(g*1.0,0,.72),A(g*1.36,0,.02),A(g*1.46,-.02,-.72)
        cs=manga; up=lado+'UpperArm'; lo=lado+'LowerArm'; ha=lado+'Hand'; mid=mix(S,E,.5)+A(g*.03,0,.02)
        if curta: s.tubo([S,mix(S,E,.62)],[r[0]*1.04,r[1]*1.12],cs,kind=kind,osso=up,n=14); s.tubo([mix(S,E,.4),E],[r[1]*.86,r[1]*.80],pele,kind='pele',osso=up,n=12)
        else: s.tubo([S,mid,E],[r[0],r[0]*.97,r[1]],cs,kind=kind,osso=up,n=14)
        m=mix(E,W,.5)+A(g*.01,0,0); k=mix(E,W,.20)
        if curta: s.tubo([E,m,W],[r[1]*.80,r[2]*.84,r[3]*.78],pele,kind='pele',osso=lo,n=12)
        elif arrega: s.tubo([E,k],[r[1]*.98,r[1]*1.0],cs,kind=kind,osso=lo,n=14); s.anelT(k,nz(W-E),r[1]*.98,.062,arrega if isinstance(arrega,str) else cs,kind,lo); s.tubo([k,m,W],[r[2]*.82,r[2]*.84,r[3]*.80],pele,kind='pele',osso=lo,n=12)
        else: s.tubo([E,m,W],[r[1]*.98,r[2]*1.02,r[3]*1.06],cs,kind=kind,osso=lo,n=14)
        if punho: q=mix(E,W,.80); s.tubo([q,mix(E,W,.99)],[r[3]*1.20,r[3]*1.26],punho,kind=kind,osso=lo,n=14)
        # mão: palma, quatro dedos curvados e polegar
        c=luva or pele; kk='couro' if luva else 'pele'; P=W+A(g*.0,-.01,-.20); s.elips(P,(.165,.20,.21),c,12,8,kind=kk,osso=ha,exp=2.3)
        if luva: s.tubo([W+A(0,0,.10),W+A(0,0,-.05)],[.265,.235],c,kind=kk,osso=ha,n=12); s.anelT(W+A(0,0,.10),A(0,0,1),.25,.035,mix(H(c),A(0,0,0),.35),kk,ha)
        for i in range(4):
            y=-.135+i*.09; b=P+A(g*.02,y,-.13); s.tubo([b,b+A(-g*.015,-.005,-.12),b+A(-g*.075,-.01,-.20)],[.052,.050,.042],c,n=7,kind=kk,osso=ha)
        b=P+A(-g*.08,-.13,.03); s.tubo([b,b+A(-g*.07,-.08,-.08),b+A(-g*.09,-.09,-.17)],[.055,.052,.042],c,n=7,kind=kk,osso=ha)
    def anelT(s,c,d,R_,r,cor,kind='tecido',osso=None,n=16):
        z=nz(d); x=nz(np.cross(z,A(0,1,0.01))); y=np.cross(z,x); s.anel(c,R_,r,cor,n,6,np.stack([x,y,z],1),kind,osso)
    def perna(s,lado,calca,bota,pele=None,curta=False,solado='#3a2a22',cano=.42,kind='tecido',sandalia=None,r=(.42,.35,.33,.29)):
        g=1 if lado=='Left' else -1; H_,K,An=A(g*.45,0,-.95),A(g*.48,-.02,-1.92),A(g*.49,.02,-2.92); up=lado+'UpperLeg'; lo=lado+'LowerLeg'; fo=lado+'Foot'
        if curta: s.tubo([H_,mix(H_,K,.72)],[r[0],r[1]*1.12],calca,kind=kind,osso=up,n=14); s.anelT(mix(H_,K,.76),A(0,0,1),r[1]*1.10,.035,mix(H(calca) if isinstance(calca,str) else H('#888888'),A(1,1,1),.25),kind,up); s.tubo([mix(H_,K,.6),K],[r[1]*.80,r[1]*.74],pele,kind='pele',osso=up,n=12); s.tubo([K,mix(K,An,.45),An],[r[1]*.74,r[2]*.80,r[3]*.66],pele,kind='pele',osso=lo,n=12)
        else: s.tubo([H_,mix(H_,K,.5),K],[r[0],r[0]*.96,r[1]],calca,kind=kind,osso=up,n=14); s.tubo([K,mix(K,An,.5),An],[r[1]*.98,r[2]*1.02,r[3]],calca,kind=kind,osso=lo,n=14)
        zc=-3.19; c=bota or pele; kk='couro' if bota else 'pele'; x=g*.50
        if bota and cano: s.tubo([(x,.02,-2.92+cano),(x,.02,-2.95)],[r[3]*1.40,r[3]*1.20],bota,kind='couro',osso=lo,n=14); s.anelT((x,.02,-2.92+cano),A(0,0,1),r[3]*1.37,.045,mix(H(bota),A(1,1,1),.16),'couro',lo)
        # pé: bico arredondado
        Q=[]; 
        for z,k,f in((zc+.05,.98,1),(zc+.14,1.0,1),(zc+.26,.94,.90),(zc+.36,.80,.66),(zc+.43,.66,.40)): 
            t=np.arange(18)*2*math.pi/18; y=np.sin(t); fr=.50*f+.08; Q.append(np.stack([x+np.cos(t)*.27*k,np.where(y<0,y*fr,y*.28*k)+.02,np.full(18,z)],1))
        s.loft(np.array(Q),c,kk,osso=fo); t=np.arange(18)*2*math.pi/18; y=np.sin(t); b=lambda e,z:np.stack([x+np.cos(t)*(.285+e),np.where(y<0,y*(.60+e),y*(.30+e))+.02,np.full(18,z)],1); s.loft([b(-.01,zc),b(.01,zc+.03),b(.0,zc+.085)],solado,'couro',osso=fo)
        if sandalia: s.tiraN([(x-.27,-.12,zc+.12),(x-.19,-.17,zc+.34),(x,-.19,zc+.40),(x+.19,-.17,zc+.34),(x+.27,-.12,zc+.12)],np.array([(-1,-.1,.2),(-.6,-.2,.8),(0,-.3,1),(.6,-.2,.8),(1,-.1,.2)],float),.12,.04,sandalia,'couro',fo); s.anelT((x,.03,zc+.42),A(0,0,1),r[3]*.80,.045,sandalia,'couro',fo)
    # ---- finalização: malha, textura assada e separação por osso ----
    def malha(s):
        me=bpy.data.meshes.new(s.nome); me.from_pydata(np.vstack(s.v).tolist(),[],s.f); at=me.color_attributes.new('Cor','FLOAT_COLOR','POINT'); C=np.vstack(s.c); at.data.foreach_set('color',np.hstack([C,np.ones((len(C),1))]).astype(np.float32).ravel())
        for k in KINDS: me.materials.append(material(k))
        me.polygons.foreach_set('material_index',s.k); s.ossos=sorted(set(s.b)); ba=me.attributes.new('osso','INT','FACE'); ba.data.foreach_set('value',[s.ossos.index(b) for b in s.b])
        bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.faces.ensure_lookup_table()
        for i,d in enumerate(s.dk):
            if d is not None:
                q=bm.faces[i]; q.normal_update(); c=q.calc_center_median()
                if q.normal.dot(Ve(d(np.array(c))))<0: q.normal_flip()
        for e in bm.edges: e.smooth=len(e.link_faces)<2 or e.calc_face_angle(0)<math.radians(52)
        for f in bm.faces: f.smooth=True
        bm.to_mesh(me); bm.free(); o=bpy.data.objects.new(s.nome,me); bpy.context.scene.collection.objects.link(o); s.o=o; return o
_m={}
def material(k):
    if k in _m:
        try: _m[k].name; return _m[k]
        except ReferenceError: pass
    m=bpy.data.materials.new('K_'+k); _m[k]=m; m.use_nodes=True; nt=m.node_tree; nt.nodes.clear(); N=nt.nodes.new; L=nt.links.new
    def mt(op,a,b,clamp=False):
        q=N('ShaderNodeMath'); q.operation=op; q.use_clamp=clamp
        for i,x in enumerate((a,b)):
            if x is None: continue
            if isinstance(x,(int,float)): q.inputs[i].default_value=x
            else: L(x,q.inputs[i])
        return q.outputs[0]
    def mul(c,f):
        q=N('ShaderNodeMix'); q.data_type='RGBA'; q.blend_type='MULTIPLY'; q.inputs[0].default_value=1; L(c,q.inputs[6]); z=N('ShaderNodeCombineColor'); [L(f,z.inputs[i]) for i in range(3)]; L(z.outputs[0],q.inputs[7]); return q.outputs[2]
    def rng(x,a,b,c,d): q=N('ShaderNodeMapRange'); L(x,q.inputs[0]); [setattr(q.inputs[i+1],'default_value',v) for i,v in enumerate((a,b,c,d))]; return q.outputs[0]
    tc=N('ShaderNodeTexCoord').outputs['Object']; at=N('ShaderNodeAttribute'); at.attribute_name='Cor'; col=at.outputs['Color']
    def ruido(e,det=2,esc=(1,1,1)): mp=N('ShaderNodeMapping'); mp.inputs['Scale'].default_value=esc; L(tc,mp.inputs[0]); q=N('ShaderNodeTexNoise'); q.inputs['Scale'].default_value=e; q.inputs['Detail'].default_value=det; L(mp.outputs[0],q.inputs['Vector']); return q.outputs[0]
    def onda(e,d='Z',dist=0,perfil='SIN'): q=N('ShaderNodeTexWave'); q.bands_direction=d; q.inputs['Scale'].default_value=e; q.inputs['Distortion'].default_value=dist; q.inputs['Detail Scale'].default_value=2; L(tc,q.inputs['Vector']); return q.outputs[1]
    if k=='tecido': col=mul(col,rng(ruido(3,3),.3,.7,.90,1.07)); col=mul(col,rng(onda(16,'Z',.4),0,1,.965,1.02)); col=mul(col,rng(onda(16,'X',.4),0,1,.965,1.02))
    elif k=='pele': col=mul(col,rng(ruido(2.2),.3,.7,.95,1.04))
    elif k=='cabelo': col=mul(col,rng(ruido(7,3,(1.6,1.6,.35)),.3,.7,.80,1.12))
    elif k=='palha':
        col=mul(col,rng(onda(9,'Z',1.5),0,1,.80,1.08)); w=N('ShaderNodeTexWave'); w.wave_type='RINGS'; w.rings_direction='Z'; w.inputs['Scale'].default_value=5; w.inputs['Distortion'].default_value=.8; L(tc,w.inputs[0]); col=mul(col,rng(w.outputs[1],0,1,.80,1.08)); col=mul(col,rng(ruido(22,1),.3,.7,.84,1.12))
    elif k in('casco','deque','madeira'): # tábuas: linha escura entre elas, veio comprido e tom diferente por tábua
        e={'casco':(1.6,.10,7),'deque':(7,.10,2),'madeira':(3,3,.5)}[k]; col=mul(col,rng(ruido(2.2,4,e),.3,.7,.78,1.14))
        if k!='madeira':
            sx=N('ShaderNodeSeparateXYZ'); L(tc,sx.inputs[0]); q=mt('MULTIPLY',sx.outputs[2 if k=='casco' else 0],1.55 if k=='casco' else 1.25); fr=mt('FRACT',q,None); col=mul(col,rng(mt('ABSOLUTE',mt('SUBTRACT',fr,.5),None),.44,.485,1,.58)); wn=N('ShaderNodeTexWhiteNoise'); wn.noise_dimensions='1D'; L(mt('FLOOR',q,None),wn.inputs['W']); col=mul(col,rng(wn.outputs[0],0,1,.88,1.08))
    elif k=='bambu': col=mul(col,rng(ruido(3,3,(4,4,.35)),.3,.7,.82,1.12))
    elif k=='tinta': col=mul(col,rng(ruido(.8,5),.35,.7,.90,1.05)); col=mul(col,rng(ruido(5,5),.62,.72,1,.90))
    elif k=='aco': col=mul(col,rng(ruido(.9,5),.3,.7,.80,1.12)); col=mul(col,rng(ruido(9,2,(1,1,.25)),.3,.7,.94,1.05))
    elif k=='pedra': col=mul(col,rng(ruido(1.6,5),.3,.7,.62,1.30))
    elif k=='gelo': col=mul(col,rng(ruido(1.8,4),.3,.7,.82,1.16))
    elif k=='lona': col=mul(col,rng(ruido(.7,4),.3,.7,.80,1.10)); sx=N('ShaderNodeSeparateXYZ'); L(tc,sx.inputs[0]); col=mul(col,rng(mt('ABSOLUTE',mt('SUBTRACT',mt('FRACT',mt('MULTIPLY',sx.outputs[2],.45),None),.5),None),.45,.49,1,.72))
    elif k=='couro': col=mul(col,rng(ruido(6,4),.3,.7,.82,1.12))
    elif k=='metal': col=mul(col,rng(ruido(5,3),.3,.7,.90,1.06))
    elif k=='trico': col=mul(col,rng(onda(7,'DIAGONAL',1.2),0,1,.72,1.10)); col=mul(col,rng(ruido(10,1),.3,.7,.90,1.08))
    elif k=='flor':
        E=2.1; v=N('ShaderNodeTexVoronoi'); v.inputs['Scale'].default_value=E; v.inputs['Randomness'].default_value=.55; L(tc,v.inputs['Vector']); d=v.outputs['Distance']
        df=N('ShaderNodeVectorMath'); df.operation='SUBTRACT'; L(tc,df.inputs[0]); L(v.outputs['Position'],df.inputs[1]); sx=N('ShaderNodeSeparateXYZ'); L(df.outputs[0],sx.inputs[0]); an=mt('ARCTAN2',mt('ADD',sx.outputs[0],mt('MULTIPLY',sx.outputs[1],.6)),sx.outputs[2]); lim=mt('ADD',mt('MULTIPLY',mt('COSINE',mt('MULTIPLY',an,5.0),None),.085),.265)
        cr=N('ShaderNodeValToRGB'); sp=N('ShaderNodeSeparateColor'); L(v.outputs['Color'],sp.inputs[0]); L(sp.outputs[0],cr.inputs[0]); e=cr.color_ramp; e.interpolation='CONSTANT'; e.elements[0].color=(*H('#ff5f6d'),1); e.elements[1].position=.4; e.elements[1].color=(*H('#ffffff'),1); x=e.elements.new(.7); x.color=(*H('#12a7a0'),1)
        a=N('ShaderNodeMix'); a.data_type='RGBA'; L(mt('LESS_THAN',d,lim),a.inputs[0]); L(col,a.inputs[6]); L(cr.outputs[0],a.inputs[7]); b=N('ShaderNodeMix'); b.data_type='RGBA'; L(mt('LESS_THAN',d,.09),b.inputs[0]); L(a.outputs[2],b.inputs[6]); b.inputs[7].default_value=(*H('#ff9a2a'),1); col=b.outputs[2]; col=mul(col,rng(ruido(3,3),.3,.7,.92,1.05))
    if k!='brilho':
        ao=N('ShaderNodeAmbientOcclusion'); ao.samples=24; ao.inputs['Distance'].default_value=AOD[0]; f=ao.outputs['AO']; f=mt('POWER',f,1.15)
        # sombra quente em vez de cinza
        sh=N('ShaderNodeMix'); sh.data_type='RGBA'; sh.blend_type='MULTIPLY'; sh.inputs[0].default_value=1; L(col,sh.inputs[6]); sh.inputs[7].default_value=(.42,.30,.40,1); m2=N('ShaderNodeMix'); m2.data_type='RGBA'; L(rng(f,.25,.95,0,1),m2.inputs[0]); L(sh.outputs[2],m2.inputs[6]); L(col,m2.inputs[7]); col=m2.outputs[2]
        g=N('ShaderNodeNewGeometry'); sx=N('ShaderNodeSeparateXYZ'); L(g.outputs['Normal'],sx.inputs[0]); col=mul(col,rng(sx.outputs[2],-1,1,.80,1.14))
        if k in('metal','aco'): col=mul(col,rng(sx.outputs[2],.2,.7,.85,1.35))
    em=N('ShaderNodeEmission'); L(col,em.inputs[0]); ou=N('ShaderNodeOutputMaterial'); L(em.outputs[0],ou.inputs[0]); m['img']=0; return m
def assa(b,tam=1024,smp=20,peso=1.7):
    o=b.o; sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=smp; sc.cycles.use_denoising=False; sc.render.bake.margin=6
    for x in sc.objects: x.select_set(x is o)
    bpy.context.view_layer.objects.active=o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(62),island_margin=0); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    me=o.data; uv=me.uv_layers.active.data; oi=b.ossos.index('Head') if 'Head' in b.ossos else -1; ba=me.attributes['osso'].data
    for p in me.polygons:
        if ba[p.index].value==oi:
            for l in p.loop_indices: uv[l].uv=uv[l].uv*peso
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(margin=.0025,rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
    im=bpy.data.images.new('T_'+b.nome,tam,tam); 
    for m in me.materials:
        n=m.node_tree.nodes.get('ALVO') or m.node_tree.nodes.new('ShaderNodeTexImage'); n.name='ALVO'; n.image=im; m.node_tree.nodes.active=n
    bpy.ops.object.bake(type='EMIT'); im.filepath_raw=''+0*' '+SAIDA+'/T_%s.png'%b.nome; im.file_format='PNG'; im.save(); im.pack(); return im
def separa(b,im):
    o=b.o; me=o.data; fm=bpy.data.materials.new('M_'+b.nome); fm.use_nodes=True; nt=fm.node_tree; p=nt.nodes['Principled BSDF']; p.inputs['Roughness'].default_value=.9; t=nt.nodes.new('ShaderNodeTexImage'); t.image=im; nt.links.new(t.outputs[0],p.inputs['Base Color']); me.materials.clear(); me.materials.append(fm)
    me.polygons.foreach_set('material_index',[0]*len(me.polygons)); res=[]
    for i,n in enumerate(b.ossos):
        q=o.copy(); q.data=me.copy(); q.name=q.data.name=b.nome+'_'+n; bpy.context.scene.collection.objects.link(q); bm=bmesh.new(); bm.from_mesh(q.data); l=bm.faces.layers.int['osso']; bmesh.ops.delete(bm,geom=[f for f in bm.faces if f[l]!=i],context='FACES'); bm.to_mesh(q.data); bm.free(); q.data.attributes.remove(q.data.attributes['osso']); q.data.color_attributes.remove(q.data.color_attributes['Cor'])
        v=np.array([x.co for x in q.data.vertices]) if len(q.data.vertices) else np.zeros((1,3)); lo,hi=v.min(0),v.max(0); q.data.calc_loop_triangles(); res.append(dict(nome=q.name,npc=b.nome,osso=n,c=((lo+hi)/2).tolist(),s=(hi-lo).tolist(),tris=len(q.data.loop_triangles))); 
    bpy.data.objects.remove(o); return res
def foto(arq,objs=None,az=(0,),w=560,h=760,alvo=(0,0,-.25),dist=9,lente=50,elev=8):
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=16; sc.render.film_transparent=False; sc.view_settings.view_transform='Standard'
    if not sc.world: sc.world=bpy.data.worlds.new('W')
    sc.world.use_nodes=True; sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.32,.62,.74,1)
    cam=bpy.data.objects.get('Cam')
    if not cam: cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam)
    sc.camera=cam; cam.data.lens=lente; sc.render.resolution_x=w; sc.render.resolution_y=h; from PIL import Image; ims=[]
    for a in az:
        r=math.radians(a); e=math.radians(elev); p=Ve(alvo)+Ve((math.sin(r)*math.cos(e),-math.cos(r)*math.cos(e),math.sin(e)))*dist; cam.location=p; cam.rotation_euler=(Ve(alvo)-p).to_track_quat('-Z','Y').to_euler(); sc.render.filepath='/tmp/_f.png'; bpy.ops.render.render(write_still=True); ims.append(Image.open('/tmp/_f.png').convert('RGB').copy())
    W=Image.new('RGB',(w*len(ims),h)); [W.paste(i,(k*w,0)) for k,i in enumerate(ims)]; W.save(arq,quality=92)

def leve(b,alvo=9000):
    o=b.o; me=o.data; me.calc_loop_triangles(); n=len(me.loop_triangles); cab=b.ossos.index('Head'); vg=o.vertex_groups.new(name='cabeca'); ba=me.attributes['osso'].data; vs=set()
    for p in me.polygons:
        if ba[p.index].value==cab: vs.update(p.vertices)
    vg.add([v for v in range(len(me.vertices)) if v not in vs],1.0,'REPLACE'); vg.add(list(vs),.55,'REPLACE')
    m=o.modifiers.new('D','DECIMATE'); m.ratio=min(1,alvo/n); m.vertex_group='cabeca'; m.vertex_group_factor=.6
    for x in bpy.context.scene.objects: x.select_set(x is o)
    bpy.context.view_layer.objects.active=o; bpy.ops.object.modifier_apply(modifier='D'); me=o.data; me.calc_loop_triangles(); print('tris',n,'->',len(me.loop_triangles))
