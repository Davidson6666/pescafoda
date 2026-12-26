from sk import *
import sys
def met(a,b,hi='#ffffff'): return lambda c:(lambda r:r+(H(hi)-r)*(band(c['t'],.22,.07,.05)*.75)[...,None])(G(c['t'],[(0,b),(.3,b),(1,a)]))
VAR={'Bamboo':('#b88a2e','#ffe08a','#7a4a1c','#f0c890','#8a5a24','#ffd25a'),'Fiberglass':('#0f8f9a','#5ff0e4','#f2f6f8','#ffffff','#e0503c','#ffd25a'),'Misty':('#3a2350','#9a6ad0','#54307a','#c79bff','#7a4ab0','#ffd25a'),
 'Glacial':('#4a9ad0','#d8fbff','#2a6aa8','#9fe4ff','#7fd0f0','#e8f6ff'),'Volcanic':('#1c1418','#ff8a2a','#3a1a14','#ff5a1e','#5a2418','#ffb040'),'Abyssal':('#0e1a52','#38e4ff','#0a1238','#8a5aff','#2a1a80','#38e4ff')}
def arco(p0,p1,p2,n=24): return [tuple(np.array(p0)*(1-t)**2+np.array(p1)*2*t*(1-t)+np.array(p2)*t*t) for t in np.linspace(0,1,n)]
def vara(k):
    s=Sk('Vara_'+k); s.bone='B'; s.osso('B',(0,0,0),(0,0,.1)); d1,d2,g1,g2,r1,au=VAR[k]
    P=arco((-1.05,0,-1.02),(.30,0,.52),(1.06,0,.72)); P=sm([P[i] for i in range(0,24,3)]+[P[-1]],26)
    nos=lambda q:1+(.20*max(0,math.cos(q*2*pi*7))**14 if k=='Bamboo' else 0)
    ani=met(d2,d1)
    s.tubo(P,[.105,.10,.092,.08,.066,.05,.034],ani,14,60,bump=nos,k=2)
    u=(P[3]-P[0])/np.linalg.norm(P[3]-P[0]); n=np.array((u[2],0,-u[0])) # n aponta para baixo-direita
    at=lambda t:P[0]+u*t
    cab=lambda c:(lambda r:r*(1-.22*band((c['s']*9)%1,.5,.12,.08))[...,None])(met(g2,g1)(c))
    s.tubo([at(-.02),at(.10),at(.42),at(.50)],[.135,.165,.15,.13],cab,16,18,k=2); s.bola(at(-.03),(.16,.16,.16),met('#fff6d0',au),14,9)
    for t in(.50,.80): s.tubo([at(t),at(t+.075)],[.165,.165],met('#fff6d0',au),16,3)
    # carretilha
    c=at(.66)+n*.36; s.tubo([at(.66),c],[.07,.07],met('#fff6d0',au),10,4)
    y=np.array((0,1.,0)); s.tubo([c-y*.17,c+y*.17],[.30,.30],met('#eaffff',r1),28,3); 
    for e in(-1,1): s.tubo([c+y*e*.17,c+y*e*.235],[.345,.325],met('#fff6d0',au),28,3)
    s.tubo([c-y*.235,c-y*.26],[.20,.18],flat(d1,d2),24,3); s.bola(c-y*.27,(.075,.05,.075),met('#ffffff',au),12,7)
    m=c-y*.30+u*.0; b=m+n*.10+u*.30; s.tubo([m,b],[.045,.04],met('#fff6d0',au),10,5); s.tubo([b,b-y*.16],[.075,.085],met(g2,g1),12,4); s.bola(b-y*.17,(.085,.06,.085),met(g2,g1),12,7)
    # passadores
    for i in(11,16,21): q=P[i]; t_=P[i+1]-P[i-1]; t_=t_/np.linalg.norm(t_); w=np.array((t_[2],0,-t_[0])); z=.088-.012*(i-11)/5; ce=q+w*(z+.05); s.tubo([ce+w*math.cos(a)*z+t_*math.sin(a)*z for a in np.linspace(0,2*pi,15)],.022,met('#fff6d0',au),8,24)
    # linha e anzol
    tp=P[-1]; li='#d8fbff'; s.tubo([tp,tp+(.03,0,-.5),tp+(-.02,0,-.95)],.016,flat(li),6,12,glow=0); h=tp+np.array((-.02,0,-.95))
    s.tubo([h+(math.cos(a)*.045,0,.03+math.sin(a)*.045) for a in np.linspace(0,2*pi,11)],.020,met('#ffffff','#8fb4c8'),7,16); s.tubo([h,h+(0,0,-.22),h+(-.05,0,-.36),h+(-.17,0,-.40),h+(-.27,0,-.32),h+(-.28,0,-.20)],[.034,.036,.038,.036,.030,.004],met('#ffffff','#8fb4c8'),10,30); s.tubo([h+(-.265,0,-.24),h+(-.20,0,-.27)],[.02,.004],met('#ffffff','#8fb4c8'),6,4)
    if k=='Glacial':
        for t,e in((.95,1),(1.12,-1),(1.3,1)): s.tubo([at(t),at(t)+n*e*.16+u*.18],[.06,.005],flat('#bdf4ff','#ffffff'),5,3)
    if k=='Volcanic':
        for i in(9,13,17): s.tubo([P[i],P[i+1]],[.095,.09],flat('#ffd25a','#ff5a1e'),12,3,glow=1)
    if k=='Abyssal':
        for i in(9,13,17): s.tubo([P[i],P[i+1]],[.09,.085],flat('#38e4ff','#a0fbff'),12,3,glow=1)
    if k=='Misty': s.bola(c+n*.0-y*.30,(.12,.05,.12),flat('#d8b0ff','#ffffff'),12,7,glow=1)
    return s
ouro=met('#fff3b8','#d8901c')
def moeda():
    s=Sk('Moeda'); s.bone='B'; s.osso('B',(0,0,0),(0,0,.1)); y=np.array((0,1.,0))
    for o_,f in(((.30,.32,-.30),.8),((0,0,0),1)):
        o_=np.array(o_); s.tubo([o_+y*.13,o_-y*.13],[f*.92,f*.92],met('#fff0a0','#c87a10'),48,3); s.bola(o_-y*.13,(f*.78,.03,f*.78),flat('#e8a42a','#ffd050'),40,8); s.tubo([o_+(math.cos(q)*f*.79,-.15,math.sin(q)*f*.79) for q in np.linspace(0,2*pi,41)],.05,ouro,10,60)
    f=lambda c:G(c['s'],[(0,'#fff6cc'),(1,'#ffdc6a')]); z=-.19
    pe=[(-.42,.0),(-.20,.22),(.12,.24),(.40,.02),(.12,-.22),(-.20,-.20)]
    s.tubo([(.42,z,0),(.18,z,0),(-.12,z,0),(-.34,z,0)],[.02,.20,.21,.05],f,14,20,flat_=1); s.tubo([(-.30,z,0),(-.52,z,.22)],[.05,.10],f,8,6); s.tubo([(-.30,z,0),(-.52,z,-.22)],[.05,.10],f,8,6); s.bola((.24,z-.17,.06),(.035,.03,.035),flat('#8a4a08'),8,5)
    return s
def bolsa():
    s=Sk('Bolsa'); s.bone='B'; s.osso('B',(0,0,0),(0,0,.1)); co=lambda c:(lambda r:r*(1-.10*noise(c['s']*14,c['t']*14,2))[...,None])(G(c['s'],[(0,'#7a4418'),(.5,'#c4793a'),(1,'#e0a05a')]))
    L=[]; 
    for z,w,d in((-.80,.60,.30),(-.74,.84,.44),(-.4,.94,.50),(.0,.90,.46),(.32,.80,.38),(.38,.74,.30)): L.append([(math.copysign(abs(math.cos(a))**.55,math.cos(a))*w,math.copysign(abs(math.sin(a))**.55,math.sin(a))*d,z) for a in np.linspace(0,2*pi,41)])
    s.grid(L,np.linspace(0,1,6),np.linspace(0,1,41),co,out=(0,0,0)if 0 else 'vol')
    s.bola((0,0,-.76),(.58,.30,.08),flat('#6a3a14'),24,6); s.bola((0,0,.36),(.76,.32,.10),flat('#5a3010','#a05a24'),24,6)
    ab=lambda c:G(c['s'],[(0,'#1f6fb8'),(.85,'#12407e'),(.86,'#ffd25a'),(1,'#ffc040')]); F=[]
    for q in np.linspace(0,1,12): a=q*1.9; F.append([(x*(.84-.05*abs(q-.5)-.30*max(0,q-.72)*(abs(x)**2)*3),(-.30-.30*math.sin(min(a,pi/2)))*(1 if q>0 else .6),.44-.92*max(0,q-.18)*(1-.22*x*x)) for x in np.linspace(-1,1,17)])
    s.grid(F,np.linspace(0,1,12),np.linspace(0,1,17),ab,out=(0,-1,.2))
    s.tubo([(-.74,0,.30),(-.72,0,.62),(-.36,0,.86),(.36,0,.86),(.72,0,.62),(.74,0,.30)],.075,co,12,40,flat_=1); 
    for e in(-1,1): s.tubo([(e*.74,-.08,.30),(e*.74,.08,.30)],[.13,.13],ouro,16,3)
    s.bola((0,-.66,-.36),(.17,.09,.17),ouro,16,8); s.tubo([(-.52,-.52,-.62),(-.2,-.56,-.60),(.2,-.56,-.60),(.52,-.52,-.62)],.02,flat('#f0d0a0'),6,14)
    # rabo de peixe saindo da bolsa
    p=lambda c:G(c['s'],[(0,'#1a6fc0'),(1,'#7ff4ff')]); s.tubo([(.22,.05,.30),(.32,.02,.64)],[.20,.09],p,14,8); s.tubo([(.32,-.10,.60),(.10,-.14,1.02)],[.07,.13],p,10,7,flat_=.4); s.tubo([(.32,-.10,.60),(.62,-.14,.98)],[.07,.13],p,10,7,flat_=.4)
    return s
def livro():
    s=Sk('Livro'); s.bone='B'; s.osso('B',(0,0,0),(0,0,.1))
    def caixa(x0,x1,y0,y1,z0,z1,p,b=.05):
        L=[]
        for y,e in((y0,b),(y0+b*.6,0),(y1-b*.6,0),(y1,b)): L.append([(x,y,z) for x,z in [(x0+e,z0+e),(x1-e,z0+e),(x1-e,z1-e),(x0+e,z1-e),(x0+e,z0+e)]])
        s.grid(L,np.linspace(0,1,4),np.linspace(0,1,5),p); s.grid([[(x0+b,y0,z0+b),(x1-b,y0,z0+b)],[(x0+b,y0,z1-b),(x1-b,y0,z1-b)]],[0,1],[0,1],p,out=(0,-1,0)); s.grid([[(x0+b,y1,z0+b),(x1-b,y1,z0+b)],[(x0+b,y1,z1-b),(x1-b,y1,z1-b)]],[0,1],[0,1],p,out=(0,1,0))
    capa=lambda c:G(c['s'],[(0,'#0c2a66'),(1,'#1f62b8')]); caixa(-.72,.72,-.26,-.16,-.95,.95,capa); caixa(-.72,.72,.16,.26,-.95,.95,capa); caixa(-.80,-.66,-.26,.26,-.95,.95,flat('#0a2050','#164a94')); caixa(-.68,.66,-.16,.16,-.88,.88,lambda c:(G(c['s'],[(0,'#e8d6a8'),(1,'#fff6da')])*(1-.18*((c['s']*22)%1>.6))[...,None]),.01)
    for x,z in((.72,.95),(.72,-.95)): e=1 if z>0 else -1; s.tubo([(x-.32,-.275,z-.03*e),(x-.03,-.275,z-.03*e),(x-.03,-.275,z-.32*e)],.055,ouro,8,16,suave=False)
    s.tubo([(math.cos(a)*.44,-.28,math.sin(a)*.44+.02) for a in np.linspace(0,2*pi,41)],.045,ouro,10,60)
    for k in range(8):
        a=k*pi/4; l=.40 if k%2==0 else .24; w=.085; d=np.array((math.sin(a),0,math.cos(a))); e=np.array((d[2],0,-d[0])); o_=np.array((0,-.275,.02)); 
        for q,cc in((1,'#fff3b8'),(-1,'#d8901c')): s.grid([[o_+(0,-.05,0),o_+d*l*.28+e*q*w],[o_+(0,-.05,0),o_+d*l]],[0,1],[0,1],flat(cc),out=(0,-1,0))
    s.tubo([(.30,-.05,.9),(.30,-.06,-1.02),(.24,-.06,-1.2)],[.07,.07,.07],flat('#e0503c','#ff7a5a'),6,14,flat_=.3)
    return s
def fundo(n,c1,c2,aro=('#ffe08a','#c8861c'),glow='#38e4ff',raio=.24):
    y,x=np.mgrid[0:n,0:n].astype(np.float32); u=(x+.5)/n*2-1; v=(y+.5)/n*2-1
    def rr(m,r): q=np.hypot(np.maximum(np.abs(u)-(1-m-r),0),np.maximum(np.abs(v)-(1-m-r),0)); return q-r
    px=2/n; a=np.clip(.5-rr(.03,raio*2)/px,0,1); im=H(c1)*(1-(v[...,None]+1)/2)+H(c2)*((v[...,None]+1)/2); d=np.hypot(u-.1,v+.15); im=im+(H(glow)-im)*(np.exp(-(d/.62)**2)*.42)[...,None]
    for k,(h,al,co) in enumerate(((.46,.35,'#2fb0dc'),(.60,.5,'#1a7fc0'),(.76,.65,'#0e4f96'))): w=h+.055*np.sin(u*6+k*2.1)+.02*np.sin(u*13+k); im=im+(H(co)-im)*(np.clip((v-w)/px,0,1)*al)[...,None]; im=im+(1-im)*(np.exp(-((v-w)/.014)**2)*.45)[...,None]
    b=np.clip(.5-rr(.03,raio*2)/px,0,1)-np.clip(.5-rr(.105,raio*2-.075)/px,0,1); im=im*(1-b[...,None])+(H(aro[0])*(1-(v[...,None]+1)/2)+H(aro[1])*((v[...,None]+1)/2))*b[...,None]
    e=np.exp(-(np.maximum(-rr(.105,raio*2-.075),0)/.05)**2)*np.clip(.5-rr(.105,raio*2-.075)/px,0,1); im=im*(1-.45*e[...,None]); return im,a
def comp(bg,fg,esc=.80,dy=0,sombra=.5):
    im,a=bg; n=im.shape[0]; f=cv2.imread(fg,-1).astype(np.float32)/255; ys,xs=np.where(f[...,3]>.02); f=f[ys.min():ys.max()+1,xs.min():xs.max()+1]; k=esc*n/max(f.shape[:2]); f[...,:3]*=f[...,3:]; f=cv2.resize(f,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); h,w=f.shape[:2]; o=np.zeros((n,n,4),np.float32); y0=int((n-h)/2+dy*n); x0=int((n-w)/2); o[y0:y0+h,x0:x0+w]=f; A=o[...,3]
    con=np.clip(cv2.dilate(A,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(13,13))),0,1); con=cv2.GaussianBlur(con,(0,0),1.2); im=im*(1-con[...,None]*.80)+H('#041030')*con[...,None]*.80; sh=cv2.GaussianBlur(np.roll(A,14,0),(0,0),9); im=im*(1-sh[...,None]*sombra*.6); im=im*(1-A[...,None])+o[...,2::-1]; return im,np.maximum(a,con*.0)
def salva(im,a,f): cv2.imwrite(f,np.dstack([np.clip(im,0,1)[...,::-1],a])*255)
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); cena((768,768),24); bpy.context.scene.world.node_tree.nodes['Background'].inputs[1].default_value=1.1
    L=[('Vara_'+k,(lambda k=k:vara(k)),-90,6) for k in VAR]+[('Moeda',moeda,-68,12),('Bolsa',bolsa,-72,14),('Livro',livro,-62,16)]
    alvo=sys.argv[1:] 
    for n,f,az,el in L:
        if alvo and n not in alvo: continue
        s=f(); o=s.monta(1024,ang=50,pasta='/root/art/ic/'); foto(o[1:],'/root/art/ic/%s.png'%n,az,el,1.05)
        for x in o[1:]: x.hide_render=True
        print('OK',n)
    if not alvo:
        bpy.ops.import_scene.gltf(filepath='/mnt/user-data/outputs/mdl/Kit_IscasCarretilhas.glb')
        for n in('Worm','Shrimp','TropicalFruit','GlowLarva','Frozen','Ember','Abyssal'):
            foto([o for o in bpy.data.objects if o.name.startswith('Bait_'+n)],'/root/art/ic/Bait_%s.png'%n,-150 if n!='Worm' else -90,10,1.05); print('OK',n)
