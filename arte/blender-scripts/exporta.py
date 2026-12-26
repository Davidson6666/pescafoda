from v3 import *
import json,os
from bpy_extras.anim_utils import action_ensure_channelbag_for_slot as cbag
O='/mnt/user-data/outputs/peixes3d/'; K='/root/art/out/kits/'; os.makedirs(O,exist_ok=True); os.makedirs(K,exist_ok=True)
T0={'IdleSwim':3,'FastSwim':2,'Struggle':2.4,'Escape':1.5,'Caught':3,'ShowcasePose':4,'LegendaryReveal':4,'MythicReveal':5}
FUN=list(P1)
CAM={**{n:P1[n][:2] for n in FUN},'raiadourada':(48,34),'imperatriz':(62,26),'leviata':(48,14),'cavalo':(30,8)}
def fundo(w,h,c1,c2):
    y,x=np.mgrid[0:h,0:w].astype(np.float32); t=np.clip(np.hypot((x-w/2)/w,(y-h*.42)/h)*1.55,0,1)[...,None]; return H(c1)*255*(1-t)+H(c2)*255*t
COR={'comum':('#7fd0e8','#1b5f8c'),'incomum':('#8fe8b0','#176a5c'),'raro':('#7fb4ff','#1d3f9a'),'epico':('#c79bff','#4a1f94'),'lendario':('#ffd98a','#a8480f'),'mitico':('#5ff0e0','#0a1a5c')}
RAR=dict(sardinha='comum',palhaco='comum',borboleta='comum',papagaio='comum',caranguejo='incomum',baiacu='incomum',barracuda='incomum',raiadourada='raro',cavalo='raro',polvo='raro',enguia='epico',tubaraocoral='epico',fantasma='lendario',imperatriz='lendario',leviata='mitico')
def faz(n,anim=True,fotos=True):
    bpy.ops.wm.read_factory_settings(use_empty=True); cena((800,800),32); sc=bpy.context.scene; sc.render.fps=30; res={}
    for e in(0,1):
        sk.EVO[0]=e; s=getattr(importlib.import_module(MO(n)),n)(); base=s.nome
        if e: s.nome+='_Gigante'
        o=s.monta(1024); res[e]=(s,o)
        if fotos:
            L=lista(s); R=pose_em(L,EM[n],'ShowcasePose',1.1)
            if n=='enguia': aplica(o[0],R,s.L); pose(o[0],{k:tuple(np.array(v)) for k,v in P1[n][2].items()})
            else: aplica(o[0],R,s.L)
            d=O+base+'/'; os.makedirs(d,exist_ok=True); az,el=CAM[n]; sc.render.resolution_x=sc.render.resolution_y=640; f=d+('Icone_'+base+'.png' if not e else 'Icone_'+base+'_Gigante.png'); foto(o[1:],f,az,el,1.06); i=cv2.imread(f,-1); cv2.imwrite(f,cv2.resize(i,(512,512),interpolation=cv2.INTER_AREA))
            if not e:
                sc.render.resolution_x,sc.render.resolution_y=1280,960; foto(o[1:],'/tmp/t.png',az+4,el+2,1.12); i=cv2.imread('/tmp/t.png',-1).astype(np.float32); b=fundo(1280,960,*COR[RAR[n]])[...,::-1]; a=i[...,3:]/255; sh=cv2.GaussianBlur(np.roll(i[...,3],26,0),(0,0),18)[...,None]/255*.35; b=b*(1-sh); cv2.imwrite(d+'Miniatura_'+base+'.jpg',(b*(1-a)+i[...,:3]*a).astype(np.uint8),[1,93])
            for q in o[0].pose.bones: q.matrix_basis=M.Identity(4)
    s,o=res[0]; ao=o[0]
    if anim:
        L=lista(s); ad=ao.animation_data_create()
        for st,dur in T0.items():
            ac=bpy.data.actions.new(st); ac.use_fake_user=True; ad.action=ac; nf=int(dur*30)
            for q in ao.pose.bones: q.rotation_mode='QUATERNION'
            ks=list(range(0,nf+1,3)); tab={}
            for f in ks:
                aplica(ao,pose_em(L,EM[n],st,f/30),s.L)
                for q in ao.pose.bones:
                    loc,ro,_=q.matrix_basis.decompose(); tab.setdefault(q.name,[]).append((*ro,*loc))
            slot=ac.slots.new('OBJECT',ao.name); ad.action_slot=slot; bag=cbag(ac,slot)
            for b,v in tab.items():
                v=np.array(v)
                for k in range(1,len(v)): 
                    if v[k,:4]@v[k-1,:4]<0: v[k,:4]*=-1
                for path,off,m_ in(('rotation_quaternion',0,4),('location',4,3)):
                    if path=='location' and np.abs(v[:,4:]).max()<1e-6: continue
                    for c in range(m_):
                        fc=bag.fcurves.new('pose.bones["%s"].%s'%(b,path),index=c); fc.keyframe_points.add(len(ks)); xy=np.empty(len(ks)*2); xy[::2]=ks; xy[1::2]=v[:,off+c]; fc.keyframe_points.foreach_set('co',xy); fc.update()
        ad.action=bpy.data.actions['IdleSwim']
        for q in ao.pose.bones: q.matrix_basis=M.Identity(4)
    d=O+base+'/'
    for e in(0,1):
        s,o=res[e]
        for x in sc.objects: x.select_set(x in o)
        bpy.context.view_layer.objects.active=o[0]
        bpy.ops.export_scene.gltf(filepath=d+s.nome+'.glb',use_selection=True,export_format='GLB',export_yup=True,export_animations=bool(anim and e==0),export_animation_mode='ACTIONS',export_image_format='JPEG',export_image_quality=93)
    res[1][1][0].location.x=0
    for x in sc.objects:
        x.hide_render=False
    for x in res[1][1]: x.hide_set(True); x.hide_render=True
    bpy.ops.file.pack_all(); bpy.ops.wm.save_as_mainfile(filepath=d+base+'.blend',compress=True)
    return base
if __name__=='__main__':
    for n in ((sys.argv+[''])[1].split(',') if len(sys.argv)>1 else FUN): t=time.time(); b=faz(n); print('OK',n,b,round(time.time()-t),{f:os.path.getsize(O+b+'/'+f)//1024 for f in os.listdir(O+b)})
