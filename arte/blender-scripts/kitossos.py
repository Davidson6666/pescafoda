from v3 import *
KN=list(P1)
for e in(0,1):
    bpy.ops.wm.read_factory_settings(use_empty=True); al=[]
    for i,n in enumerate(KN):
        sk.EVO[0]=e; s=getattr(importlib.import_module(MO(n)),n)()
        for r in s.rec: r['p']=lambda c:np.zeros(c['s'].shape+(3,))
        s.nome+='_Gigante' if e else ''; o=s.monta(1024,pasta='/tmp/px/')
        for b in list(o[0].data.bones): b.name='%s@%02d'%(b.name,i+1)
        for x in o[2:]: bpy.data.objects.remove(x)
        o[1].data.materials.clear(); al+=o[:2]
    for x in bpy.context.scene.objects: x.select_set(x in al)
    f='/mnt/user-data/outputs/mdl/Ossos_%s.glb'%('G' if e else 'N'); bpy.ops.export_scene.gltf(filepath=f,use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_materials='NONE'); print('KIT',f,os.path.getsize(f)//1024)
print(','.join(KN))
