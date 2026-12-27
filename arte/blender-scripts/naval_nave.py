from base import *
try:
    from scipy.interpolate import PchipInterpolator as PC
except ImportError:
    PC=None
class Barco(Boneco):
    def __init__(s,nome): super().__init__(nome); s.osso='Hull'; s.peq=1.5; s.P=[]; s.col=[]; s.att={}; s.piv={}; s.seat=[]
    def add(s,v,f,cor,kind='tecido',osso=None): # peças pequenas e cordas vão para 'Detalhe' (somem de longe)
        q=osso or s.osso; v=np.asarray(v,float); d=np.linalg.norm(v.max(0)-v.min(0)) if len(v) else 0
        if q=='Hull' and (d<s.peq or kind=='palha'): osso='Detalhe'
        super().add(v,f,cor,kind,osso)
    # estações: (y, meia largura na borda, meia largura na quina, z quilha, z quina, z borda, avanço da proa)
    def casco(s,E,duro=.5,th=.22,cheio=.7):
        s.ch=cheio
        E=np.array(E,float); u=np.linspace(0,1,len(E)); s.E=PC(u,E) if PC else (lambda q:np.stack([np.interp(q,u,E[:,i]) for i in range(7)],-1)); s.duro=duro; s.th=th; s.y0,s.y1=E[0,0],E[-1,0]+E[-1,6]
    def sec(s,u,t,ex=0): # ponto do casco no lado +X. t=0 borda, 1 quilha
        y,hs,hc,zk,zc,zs,rk=s.E(np.asarray(u,float)).T if np.ndim(u) else s.E(float(u)); t=np.asarray(t,float); d=s.duro
        # curva suave (bezier) misturada com quina dura
        an=t*math.pi/2; sn,cs=np.clip(np.sin(an),0,1)**s.ch,np.clip(np.cos(an),0,1)**s.ch; bx=cs*mix(hc,hs,1-sn); bz=zs-(zs-zk)*sn; tq=.62; a=np.clip(t/tq,0,1); c=np.clip((t-tq)/(1-tq),0,1); lx=np.where(t<tq,mix(hs,hc,a),mix(hc,0,c)); lz=np.where(t<tq,mix(zs,zc,a),mix(zc,zk,c))
        x=mix(bx,lx,d); z=mix(bz,lz,d); f=np.clip((z-zk)/(zs-zk+1e-6),0,1); return np.stack(np.broadcast_arrays(x+ex*np.minimum(1,x/.3),y+rk*f**.8-ex*(rk<0)*.25,z),-1)
    def para(s,d): # liga a dica de para onde a face olha
        s.dica=None if d is None else {'fora':lambda c:(np.sign(c[0]),0,-.35 if abs(c[0])>.3 else -1),'dentro':lambda c:(-np.sign(c[0]),0,.1),'cima':lambda c:(0,0,1),'tras':lambda c:(0,1,0),'frente':lambda c:(0,-1,0)}[d]
    def faixas(s,B,nu=26,u0=0,u1=1,ex=0,popa=True,corp=None,kp=None): # B=[(t0,t1,cor,kind)]
        U=np.linspace(u0,u1,nu)
        for t0,t1,cor,k in B:
            nt=max(2,int(round((t1-t0)*13))+1); T=np.linspace(t0,t1,nt); R=np.array([[s.sec(u,t,ex) for t in T] for u in U])
            s.para('fora'); s.loft(R,cor,k,fecha=False); s.loft(R*A(-1,1,1),cor,k,fecha=False); s.para('tras')
            if popa and u0==0: Q=np.array([[s.sec(0,t,ex)*A(m,1,1)+A(0,0,0) for m in np.linspace(1,-1,7)] for t in T]); s.loft(Q,corp or cor,kp or k,fecha=False)
            s.para(None)
    def tem(s,u,z): # meia largura e t na altura z
        T=np.linspace(0,1,40); P=s.sec(u,T); i=np.argsort(P[:,2]); return np.interp(z,P[i,2],P[i,0]),np.interp(z,P[i,2],P[i,1]),np.interp(z,P[i,2],T[i])
    def dentro(s,zd,cor,cord,u0=.0,u1=1,nu=22,k='madeira',kd='deque',th=None,parede=True): # parede interna e convés
        th=th or s.th; U=np.linspace(u0,u1,nu); W=[];D=[]
        for u in U:
            a=s.sec(u,0); w,y,_=s.tem(u,zd); e=max(0,a[0]-th); g=max(0,w-th); yy=max(y,s.y0+th) if u==0 or y<0 else y; yt=min(a[1],s.y0-th) if s.y0>0 and u<.02 else a[1]; yb=min(y,s.y0-th) if u<.02 else y; W.append([A(e,yt,a[2]),A(mix(g,e,.5),mix(yt,yb,.5),mix(zd,a[2],.5)),A(g,yb,zd)]); D.append([A(m*g,yb,zd) for m in np.linspace(1,-1,5)])
        if parede: W=np.array(W); s.para('dentro'); s.loft(W[:,::-1],cor,k,fecha=False); s.loft(W[:,::-1]*A(-1,1,1),cor,k,fecha=False)
        s.para('cima'); s.loft(np.array(D),cord,kd,fecha=False); s.para('frente')
        if parede and u0==0: a=W[0]; s.loft(np.array([a,a*A(-1,1,1)]),cor,k,fecha=False)
        s.para(None)
    def borda(s,r,h,cor,k='madeira',u0=0,u1=1,n=24,dx=None,popa=True,dz=0): # corrimão que segue a borda
        U=np.linspace(u0,u1,n); P=[s.sec(u,0)+A(-(s.th*.5 if dx is None else dx),0,dz) for u in U]; P=[A(max(p[0],0),p[1],p[2]) for p in P]
        full=[p*A(-1,1,1) for p in P[::-1]]+P if False else None
        for g in(1,-1): s.tubo([p*A(g,1,1) for p in P],r,cor,h,n=8,ref=(1,0,0),kind=k,exp=2.8)
        if popa and u0==0: p=P[0]; s.tubo([p*A(1,1,1)+A(r*.6,0,0),p*A(0,1,1),p*A(-1,1,1)+A(-r*.6,0,0)],r,cor,h,n=8,ref=(0,1,0),kind=k,exp=2.8)
    def friso(s,t,r,cor,k='madeira',u0=0,u1=1,n=24,ex=.02,rh=None): 
        for g in(1,-1): s.tubo([s.sec(u,t if np.isscalar(t) else t(u),ex)*A(g,1,1) for u in np.linspace(u0,u1,n)],r,cor,rh,n=7,ref=(1,0,0),kind=k)
    def pinta(s,ua,ub,t0,t1,cor,k='tinta',ex=.03,lados=(1,-1),nu=5,nt=7): # mancha de tinta no casco; ua/ub funções de t
        s.para('fora')
        for g in lados: s.loft(np.array([[s.sec(mix(ua(t),ub(t),q),t,ex)*A(g,1,1) for t in np.linspace(t0,t1,nt)] for q in np.linspace(0,1,nu)]),cor,k,fecha=False)
        s.para(None)
    def norm(s,u,t): a,b=s.sec(u+.004,t)-s.sec(u-.004,t),s.sec(u,min(t+.02,1))-s.sec(u,max(t-.02,0)); n=nz(np.cross(a,b)); return n if n[0]>0 else -n
    def suave(s,P,n=18):
        P=np.array(P,float); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]
        from scipy.interpolate import CubicSpline; return CubicSpline(d,P)(np.linspace(0,d[-1],n))
    def raio(s,r,n=18): return np.interp(np.linspace(0,1,n),np.linspace(0,1,len(r)),r)
    def uy(s,y): U=np.linspace(0,1,80); Y=np.array([s.sec(u,.3)[1] for u in U]); return float(np.interp(-y,-Y,U))
    def larg(s,y,z,folga=.3): return max(.05,s.tem(s.uy(y),z)[0]-s.th-folga)
    def antepara(s,y,z0,z1,cor,k='tinta',n=7,folga=.05): # parede atravessada que acompanha o casco
        s.loft(np.array([[A(m*s.larg(y,z,folga),y,z) for m in(-1,-.33,.33,1)] for z in np.linspace(z0,z1,n)]),cor,k,fecha=False,gros=.08)
    # ---- peças comuns ----
    def base3(s,n,up=(0,0,1)): z=nz(A(*n)); x=nz(np.cross(A(*up)+A(.001,.002,0),z)); return np.stack([x,np.cross(z,x),z],1)
    def corda(s,P,r=.07,cor='#d8b47a',n=6,osso=None): s.tubo(P,r,cor,n=n,kind='palha',osso=osso)
    def rolo(s,c,R,r,voltas,cor='#d8b47a',osso=None):
        for i in range(voltas): s.anel(A(*c)+A(0,0,r*(.9+i*1.5)),R*(1-.05*(i%2)),r,cor,18,6,None,'palha',osso)
    def boia(s,c,n,R,r,a='#ff7a3c',b='#fff6e8'):
        M=s.base3(n)
        for i in range(8): s.anel(c,R,r,a if i%2 else b,5,8,M,'tinta',arco=(i*45,i*45+45))
        for i in range(4): s.anel(A(*c)+M@A(math.cos(i*math.pi/2+.39)*R,math.sin(i*math.pi/2+.39)*R,0),r*1.05,r*.16,'#d8b47a',8,4,M@rotm(90,0,math.degrees(i*math.pi/2+.39)),'palha')
    def helice(s,c,R,cor,n=4,k='metal',osso='Propeller',eixo=.5,inc=32,cubo=None):
        o=s.osso; s.osso=osso; c=A(*c); s.piv[osso]=c.tolist(); M=rotm(-90,0,0); q=cubo or R*.20; s.torno([(q*.9,-eixo*.5),(q,0),(q*.75,eixo*.35),(q*.12,eixo*.62)],c,cor,10,M,k)
        for i in range(n):
            a=i*2*math.pi/n; d=A(math.cos(a),0,math.sin(a)); T=A(-math.sin(a),0,math.cos(a)); w=nz(T*math.cos(math.radians(inc))+A(0,1,0)*math.sin(math.radians(inc))); s.tufo(c+d*q*.6,c+d*R*.6+T*R*.10,c+d*R,R*.42,cor,cor,.11,ref=w,n=8,m=6,perfil=[.45,.85,1,.92,.45],kind=k)
        s.osso=o; s.k_fix=None
    def lampiao(s,c,h,r,corl,metal='#8a6a40',lados=6,k='metal',aro=True,vidro=None): # lanterna: base c, altura h
        c=A(*c); s.torno([(r*.75,0),(r*1.1,.06*h),(r*1.05,.16*h),(r*.7,.2*h)],c,metal,lados+2,None,k); s.torno([(r*1.0,.72*h),(r*1.25,.78*h),(r*.55,.95*h),(r*.18,h)],c,metal,lados+2,None,k)
        for i in range(4): a=math.radians(45+90*i); q=A(math.cos(a),math.sin(a),0)*r*.85; s.tubo([c+q+A(0,0,.14*h),c+q+A(0,0,.76*h)],r*.09,metal,n=5,kind=k,red=(0,0))
        o=s.osso; s.osso='Lanterns'; s.torno([(r*.42,.2*h),(r*.66,.34*h),(r*.62,.58*h),(r*.35,.72*h)],c,corl,8,None,'brilho'); s.osso=o
        if aro: s.anel(c+A(0,0,h*1.06),r*.32,r*.09,metal,10,5,rotm(90,0,0),k)
    def holofote(s,c,d,r,corpo,corl,k='aco',pe=None):
        d=nz(A(*d)); M=s.base3(d); c=A(*c); s.torno([(r*.35,-r*1.1),(r*.8,-r*.8),(r,-r*.1),(r*1.1,r*.25),(r*1.12,r*.5),(r*.96,r*.52),(r*.9,r*.3)],c,corpo,12,M,k); o=s.osso; s.osso='Lanterns'; s.torno([(r*.90,0),(r*.6,r*.12)],c+d*r*.30,corl,12,M,'brilho'); s.osso=o
        if pe is not None: s.tubo([c-d*r*.3,A(*pe)],r*.22,corpo,n=6,kind=k)
        return c+d*r*.5
    def cristal(s,p,d,h,w,cor,osso=None,n=5,kind='gelo'):
        p,d=A(*p),nz(A(*d)); x=nz(np.cross(d,A(.13,.9,.3))); y=np.cross(d,x); R=np.stack([x,y,d],1); a=s.osso; s.osso=osso or a; s.torno([(w*.7,-h*.08),(w,h*.42),(w*.62,h*.74),(.004,h)],p,cor,n,R,kind); s.osso=a
    def volante(s,c,n,R,r,cor,raios=4,punhos=False,k='madeira',cub='#d9b25c'):
        M=s.base3(n); c=A(*c); s.anel(c,R,r,cor,18,6,M,k)
        for i in range(raios): a=i*2*math.pi/raios+.4; d=M@A(math.cos(a),math.sin(a),0); s.tubo([c,c+d*R*(1.32 if punhos else 1)],[r*.8,r*.7],cor,n=5,kind=k)
        s.elips(c,r*1.7,cub,8,5,None,'metal')
    def bancada(s,c,sz,cor,ch=.16,k='madeira',R=None): s.caixa(c,sz,cor,R,k,ch=ch)
    def cano(s,P,r,cor,k='aco',n=8,red=(1,1)): s.tubo(P,r,cor,n=n,kind=k,red=red)
    def concha(s,c,n,R,cor='#ff9c86',cor2='#fff3df'):
        M=s.base3(n); c=A(*c)
        for i in range(7): a=math.radians(-60+i*20); d=M@A(math.sin(a),math.cos(a),0); s.tufo(c,c+d*R*.55+M[:,2]*R*.25,c+d*R*(1-.05*abs(i-3)),R*.20,cor,cor2,.6,ref=M[:,0],m=4,n=6,perfil=[.35,.75,1,1.05,.75],kind='liso')
    def vidro(s,R,cor='#bfe9f2',osso='Vidro'): s.loft(np.asarray(R),cor,'liso',fecha=False,osso=osso)
