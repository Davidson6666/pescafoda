from exporta import *
KT=[['sardinha','palhaco','borboleta','papagaio','baiacu','caranguejo','cavalo','enguia'],['barracuda','polvo','raiadourada','tubaraocoral','fantasma','imperatriz','leviata']]
for e in(0,1):
    for k,l in enumerate(KT):
        bpy.ops.wm.read_factory_settings(use_empty=True); al=[]
        for n in l:
            sk.EVO[0]=e; s=getattr(importlib.import_module(MO(n)),n)(); s.nome+='_Gigante' if e else ''; o=s.monta(1024); mt=bpy.data.materials['M_'+s.nome]
            for x in o[1:]: x.data.materials.clear(); x.data.materials.append(mt)
            al+=o
        for x in bpy.context.scene.objects: x.select_set(x in al)
        f='/mnt/user-data/outputs/mdl/Peixes_%s%d.glb'%('G' if e else 'N',k+1); bpy.ops.export_scene.gltf(filepath=f,use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_image_format='JPEG',export_image_quality=93); print('KIT',f,os.path.getsize(f)//1024)
