from lib import *
import cv2
W='/root/art/out/'; R=random.Random(11)
def save(name,al,rgb=None):
    h,w=al.shape; o=np.full((h,w,4),255,np.uint8)
    if rgb is not None: o[...,:3]=np.clip(rgb,0,255)
    o[...,3]=np.clip(al,0,255); cv2.imwrite(W+name,o); cv2.imwrite('/mnt/user-data/outputs/mdl/'+name,o)
def noise2(n,oct=5,seed=1,wrapx=False):
    r=np.random.RandomState(seed); a=np.zeros((n,n),np.float32); amp=1
    for k in range(oct):
        m=2**(k+2); g=r.rand(m,m).astype(np.float32); g=np.concatenate([g,g[:,:1]],1); g=np.concatenate([g,g[:1]],0)
        a+=cv2.resize(g,(n+n//m,n+n//m),interpolation=cv2.INTER_CUBIC)[n//m//2:n//m//2+n,n//m//2:n//m//2+n]*amp; amp*=.55
    a-=a.min(); return a/a.max()
def textures():
    n=1024; yy,xx=np.mgrid[0:n,0:n].astype(np.float32); dx,dy=(xx-511.5)/512,(yy-511.5)/512; r=np.hypot(dx,dy)+1e-4; th=np.arctan2(dy,dx)
    # espiral de espuma: braços em espiral logarítmica, desfiados por ruído amostrado em (ângulo torcido, raio)
    N=noise2(1024,6,3); sw=th+2.6*np.log(r+.05); u=((sw/(2*np.pi))%1)
    uu=(u*1023).astype(int); rr=np.clip(r*1023*1.0,0,1023).astype(int); nz=N[rr%1024,uu]
    N2=noise2(1024,7,9); nz2=N2[(rr*2)%1024,(uu*3)%1024]
    a=np.zeros_like(r)
    for k,(w,g) in enumerate(((.17,1),(.10,.8),(.13,.9),(.08,.7),(.15,1))):
        c=((u*1-k/5+.5+.04*(nz-.5))%1)-.5; a=np.maximum(a,np.clip(1-np.abs(c)/(w*(.35+.65*r)),0,1)**.8*g)
    a*=np.clip((nz*.9+nz2*.7-.45)*2.4,0,1); fina=np.clip(1-np.abs(((u*15+.6*nz)%1)-.5)*7,0,1)*np.clip(nz2*1.8-.6,0,1)*.55
    a=np.maximum(a,fina)*np.clip((1-r)*5,0,1)*np.clip((r-.10)*7,0,1); save('T_Redemoinho.png',a*255)
    # olho escuro do redemoinho
    save('T_Vortice.png',(np.clip(1-r,0,1)**.75*np.clip(1.25-r*1.2,0,1))*255)
    # moldura de linhas de velocidade
    f=np.zeros((n,n),np.float32); q=random.Random(5)
    for k in range(150): t0=q.uniform(-math.pi,math.pi);w=q.uniform(.004,.022);r0=q.uniform(.52,.86); d=np.abs((th-t0+math.pi)%(2*math.pi)-math.pi); f=np.maximum(f,np.clip(1-d/(w*np.clip((r-r0)*2.2,0,1)+1e-5),0,1)*np.clip((r-r0)*4,0,1)*q.uniform(.4,1))
    save('T_Linhas.png',f*255)
    # aurora: cortina vertical que repete na horizontal
    h,w=512,1024; x=np.arange(w)/w; a=np.zeros((h,w),np.float32); y=np.arange(h)[:,None]/h
    ry=np.random.RandomState(4); st=np.zeros(w)
    for k in range(1,60): st+=np.cos(2*np.pi*(k*x+ry.rand()))*ry.rand()/k**.55
    st=(st-st.min())/(st.max()-st.min()); base=.80+.07*np.sin(2*np.pi*x*2)+.03*np.sin(2*np.pi*x*5+1); top=.05+.35*(1-st)
    a=np.clip((base-y)*22,0,1)*np.clip((y-top)/(base-top),0,1)**1.7*(.35+.65*st); save('T_Aurora.png',a*235)
    # raio
    im=np.zeros((1024,256),np.uint8)
    def bolt(x,y,y1,th,amp,s):
        q=random.Random(s); pts=[(x,y)]
        while y<y1: y+=q.uniform(18,46); x+=q.uniform(-amp,amp); pts.append((x,y))
        for i in range(len(pts)-1): cv2.line(im,(int(pts[i][0]*16),int(pts[i][1]*16)),(int(pts[i+1][0]*16),int(pts[i+1][1]*16)),255,max(1,int(th*(1-.55*i/len(pts)))),cv2.LINE_AA,4)
        return pts
    p=bolt(128,0,1010,9,26,2); bolt(*p[7],620,4,30,3); bolt(*p[13],860,4,34,8); bolt(*p[4],400,3,30,6)
    g=im.astype(np.float32); al=np.maximum(g,np.maximum(cv2.GaussianBlur(g,(0,0),7)*1.1,cv2.GaussianBlur(g,(0,0),22)*1.5)); al*=np.clip(np.minimum(np.arange(256),255-np.arange(256))/40,0,1)[None]; save('T_Relampago.png',al)
    # floco e brasa num só desenho cada
    s=np.zeros((256,256),np.uint8)
    for k in range(6):
        a=k*math.pi/3; c,si=math.cos(a),math.sin(a); L=lambda q,w:(int((128+c*q-si*w)*16),int((128+si*q+c*w)*16)); cv2.line(s,L(0,0),L(112,0),255,9,cv2.LINE_AA,4)
        for q in(48,78): cv2.line(s,L(q,0),L(q+26,26),255,7,cv2.LINE_AA,4); cv2.line(s,L(q,0),L(q+26,-26),255,7,cv2.LINE_AA,4)
    save('T_Floco.png',np.maximum(s,cv2.GaussianBlur(s,(0,0),6)*.7))
    # degradê macio para fundo do nome
    g=np.zeros((128,512),np.float32); g[:]=np.sin(np.linspace(0,np.pi,128))[:,None]**1.4*np.clip(np.sin(np.linspace(0,np.pi,512))[None]*1.6,0,1); save('T_FaixaNome.png',g*255)
def tromba(): # três cordas d'água torcidas que sobem afinando e abrem na ponta
    b=MB()
    for k in range(3):
        a0=k*2*math.pi/3; P=[];rad=[]
        for i in range(23):
            t=i/22; r=.95*(1-t)**1.3+.30+.42*max(0,t-.72)*2.2; a=a0+t*7.2; P.append((math.cos(a)*r,math.sin(a)*r,t*8)); rad.append((.62*(1-t)**.7+.17)*(1+.12*math.sin(i*1.9+k))*(.35 if i==22 else 1))
        n=9; b.tube(P,rad,'white',n,(True,True),'z',(.1,1),colf=lambda i,n=n:'white' if ((i%n)+(i//n)//3)%n<3 else ('turq' if ((i%n)+(i//n)//3)%n<5 else 'glass'))
    for i in range(26): a=R.uniform(0,6.28); t=R.uniform(.35,1.02); r=.9+R.uniform(0,.9)*t; b.ball((math.cos(a)*r,math.sin(a)*r,t*8),(R.uniform(.06,.16),)*2+(R.uniform(.1,.24),),'white',6,4)
    return b.obj('TrombaAgua',70)
def muro(): # onda circular alta com crista enrolada para fora
    b=MB(); m=72; prof=[(.70,0),(.80,.30),(.875,.62),(.925,.90),(.985,1.06),(1.06,1.06),(1.10,.95),(1.075,.86),(1.02,.84),(.985,.66),(.985,.32),(1.0,0)]
    L=[]
    for q,(r,z) in enumerate(prof):
        l=[]
        for j in range(m):
            a=2*math.pi*j/m; k=1+.20*math.sin(j*2*math.pi/m*9)+.11*math.sin(j*2*math.pi/m*23+1); rr=1+(r-1)*(1 if q<3 else .9+.25*k); l.append(V((math.cos(a)*rr,math.sin(a)*rr,z*.30*k)))
        L.append(l)
    b.loft(L,lambda i:'white' if 3*m<=i<8*m else ('glass' if i<2*m else ('turq' if i>=9*m else 'glass')),(False,False),True,'z',(.15,1)); 
    for i in range(48): a=R.uniform(0,6.28); r=R.uniform(1.02,1.2); s=R.uniform(.006,.016); b.ball((math.cos(a)*r,math.sin(a)*r,R.uniform(.24,.46)),(s,s,s*1.4),'white',5,3)
    return b.obj('MuroAgua',60)
def funil(): # parede interna do redemoinho: anéis em degrau com espiral de espuma
    b=MB(); m=48; L=[]
    for i in range(9):
        t=i/8; r=1-.80*t**.8; z=-.62*t**1.6; L.append([V((math.cos(2*math.pi*j/m+t*2.2)*r,math.sin(2*math.pi*j/m+t*2.2)*r,z+.02*math.sin(j*1.3+i*2))) for j in range(m)])
    b.loft(L[::-1],lambda i:['white','glass','turq','teal','blue','teal','turq','navy'][(i%m)//2%8] if (i//m)>2 else 'abyss',(True,False),True,'z',(0,1)); return b.obj('Funil',60)
if __name__=='__main__':
    reset(); textures(); O=[tromba(),muro(),funil()]
    for o in O: bpy.context.scene.collection.objects.link(o)
    sheet(O,W+'mit.png',3,(1800,700),samples=20,el=20); print([tris(o) for o in O]); export(O,'/mnt/user-data/outputs/mdl/Kit_Mitico.glb')
    bpy.ops.wm.save_as_mainfile(filepath='/mnt/user-data/outputs/mdl/Cena_Mitica.blend',compress=True)
