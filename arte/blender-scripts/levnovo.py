from exporta import *
from anima import *
for e in(0,1):
    bpy.ops.wm.read_factory_settings(use_empty=True); cena((900,600),16); sk.EVO[0]=e; s=P3.leviata() if 'P3' in globals() else getattr(importlib.import_module(MO('leviata')),'leviata')(); s.nome+='_Gigante' if e else ''; o=s.monta(1024); print('OSSOS',len(s.bn))
    if e:
        from mathutils import Euler
        for k in range(4): q=o[0].pose.bones['DorsalFin_%d'%(k+1)]; q.rotation_mode='XYZ'; q.rotation_euler=(0,0,(-1)**k*.5)
        foto(o[1:],'/root/v/n/lev.png',50,18)
        for q in o[0].pose.bones: q.matrix_basis=M.Identity(4)
    for x in bpy.context.scene.objects: x.select_set(x in o)
    f='/mnt/user-data/outputs/mdl/Lev_%s.glb'%('G' if e else 'N'); bpy.ops.export_scene.gltf(filepath=f,use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_image_format='JPEG',export_image_quality=93); print('KIT',f,os.path.getsize(f)//1024)
