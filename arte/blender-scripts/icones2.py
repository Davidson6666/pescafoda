from icones import *
def perg():
    s=Sk('Perg'); s.bone='B'; s.osso('B',(0,0,0),(0,0,.1))
    pa=lambda c:(lambda r:r*(1-.10*noise(c['s']*9,c['t']*9,2))[...,None])(G(c['s'],[(0,'#e8c888'),(.5,'#fff0c4'),(1,'#f2d79a')]))
    L=[[(x*.62,-.05-.07*math.cos(x*1.5)+.05*math.sin(z*3),z) for x in np.linspace(-1,1,13)] for z in np.linspace(-.72,.72,15)]
    s.grid(L,np.linspace(0,1,15),np.linspace(0,1,13),pa,out=(0,-1,0)); s.grid([[(p[0],p[1]+.03,p[2]) for p in l] for l in L],np.linspace(0,1,15),np.linspace(0,1,13),flat('#c9a062'),out=(0,1,0))
    for z in(-.80,.80):
        s.tubo([(-.66,-.02,z),(.66,-.02,z)],[.15,.15],pa,24,10)
        for e in(-1,1): s.tubo([(e*.66,-.02,z),(e*.80,-.02,z)],[.08,.08],flat('#7a4418','#b8703a'),14,3); s.bola((e*.84,-.02,z),(.11,.11,.11),ouro,16,9)
    v=flat('#d8402c','#ff6a4a'); s.tubo([(0,-.20,.46),(0,-.20,-.10)],[.13,.075],v,16,8,flat_=.6); s.bola((0,-.20,-.36),(.11,.07,.11),v,16,9)
    return s
def mapa():
    s=Sk('Mapa'); s.bone='B'; s.osso('B',(0,0,0),(0,0,.1))
    def cor(c):
        a=G(c['s'],[(0,'#1f86c8'),(1,'#5fd6ea')]); return a
    X=np.linspace(-1,1,25); dob=lambda x:-.05+.13*abs(((x+1)*1.5)%2-1)
    s.grid([[(x*.95,dob(x),z) for x in X] for z in np.linspace(-.66,.66,9)],np.linspace(0,1,9),np.linspace(0,1,25),cor,out=(0,-1,0)); s.grid([[(x*.95,dob(x)+.04,z) for x in X] for z in np.linspace(-.66,.66,9)],np.linspace(0,1,9),np.linspace(0,1,25),flat('#e8d6a8'),out=(0,1,0))
    s.tubo([(x*.95,dob(x),.68) for x in X],.05,flat('#fff0c4'),8,40); s.tubo([(x*.95,dob(x),-.68) for x in X],.05,flat('#fff0c4'),8,40)
    for e in(-1,1): s.tubo([(e*.95,dob(e),-.68),(e*.95,dob(e),.68)],.05,flat('#fff0c4'),8,10)
    for x,z,r in((-.52,-.20,.24),(.50,.14,.27)): s.bola((x,dob(x)-.02,z),(r*1.15,.05,r*.8),flat('#f6dc98','#fff0c0'),20,6); s.bola((x,dob(x)-.06,z+.02),(r*.8,.05,r*.52),flat('#3fae4a','#8fe05a'),18,6)
    for t in np.linspace(.18,.80,6): x=-.52+1.02*t; s.bola((x,dob(x)-.07,-.20+.34*t+.20*math.sin(t*pi)),(.045,.03,.045),flat('#ffffff'),10,6)
    v=flat('#d8302c','#ff6a4a'); s.tubo([(.50,-.14,.22),(.50,-.24,.62)],[.02,.17],v,18,8); s.bola((.50,-.25,.70),(.21,.19,.21),v,20,12); s.bola((.50,-.42,.72),(.08,.05,.08),flat('#ffffff'),12,7)
    return s
def engr():
    s=Sk('Engr'); s.bone='B'; s.osso('B',(0,0,0),(0,0,.1)); fe=lambda c:(lambda r:r*(1-.35*noise(c['s']*12,c['t']*12,3))[...,None])(G(c['t'],[(0,'#a8501e'),(.5,'#d8823a'),(1,'#7a3a1a')]))
    c0=np.array((0,0,0.)); C=[(math.cos(a)*.52,0,math.sin(a)*.52) for a in np.linspace(0,2*pi,41)]; s.tubo(C,.20,fe,14,60)
    for k in range(9): a=k*2*pi/9; d=np.array((math.cos(a),0,math.sin(a))); s.tubo([d*.62,d*.98],[.17,.13],fe,10,5)
    for k in range(3): a=k*2*pi/3+.5; d=np.array((math.cos(a),0,math.sin(a))); s.tubo([d*.1,d*.5],[.10,.10],fe,10,5)
    s.tubo([(0,-.2,0),(0,.2,0)],[.20,.20],met('#ffe0b0','#a86a30'),20,3); s.bola((.30,-.20,.42),(.12,.05,.09),flat('#3fa04a','#8fe05a'),12,6); s.bola((-.42,-.18,-.28),(.10,.05,.07),flat('#3fa04a','#8fe05a'),12,6)
    return s
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); cena((640,640),20); bpy.context.scene.world.node_tree.nodes['Background'].inputs[1].default_value=1.1
    for n,f,az,el in(('Perg',perg,-74,8),('Mapa',mapa,-78,26),('Engr',engr,-70,10)):
        s=f(); o=s.monta(1024,ang=50,pasta='/root/art/ic/'); foto(o[1:],'/root/art/ic/%s.png'%n,az,el,1.05)
        for x in o[1:]: x.hide_render=True
        print('OK',n)
    bpy.ops.import_scene.gltf(filepath='/mnt/user-data/outputs/mdl/Kit_Barcos.glb'); print([o.name for o in bpy.data.objects])
    for n in('01','02','03','04','05'):
        L=[o for o in bpy.data.objects if o.type=='MESH' and (o.name.startswith(n+'_'))]; print(n,len(L))
        if L: foto(L,'/root/art/ic/Barco_%s.png'%n,42,18,1.05)
    F=np.zeros((512,1024,4),np.float32)
    rgba=lambda im,a: np.dstack([np.clip(im,0,1),a])
    C=[('Perg','#1a6fb0','#0a2c5e','#ffd98a',.76),('Mapa','#14539a','#081f4c','#8ff0ff',.80),('Engr','#4a3a5a','#1a1430','#ffb36a',.74),('Barco_01','#1a80b8','#0a3464','#ffe6a0',.82),('Barco_02','#12708a','#062c44','#ff9a7a',.82),('Barco_03','#2a6aa8','#0c2a58','#d8fbff',.82),('Barco_04','#4a2030','#1a0c1c','#ff8a3a',.82),('Barco_05','#1c1c66','#08082c','#8a6aff',.82)]
    for i,(f,a,b,g,e) in enumerate(C):
        im,al=comp(fundo(256,a,b,glow=g),'/root/art/ic/%s.png'%f,e); y,x=divmod(i,4); F[y*256:y*256+256,x*256:x*256+256]=rgba(im,al)
    cv2.imwrite('/mnt/user-data/outputs/mdl/T_IconesHUD2.png',(np.dstack([F[...,2::-1],F[...,3]])*255+.5).astype(np.uint8))
