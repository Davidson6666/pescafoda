from exporta import *
KT=[['leviata']]
_=[['sardinha','palhaco','borboleta','papagaio','baiacu','caranguejo','cavalo','enguia'],['barracuda','polvo','raiadourada','tubaraocoral','fantasma','imperatriz','leviata']]
for k,l in enumerate(KT):
        bpy.ops.wm.read_factory_settings(use_empty=True); al=[]
        for n,e in((l[0],0),(l[0],1)):
            sk.EVO[0]=e; s=getattr(importlib.import_module(MO(n)),n)(); s.nome+='_Gigante' if e else ''; o=s.monta(1024); mt=bpy.data.materials['M_'+s.nome]
            for x in o[1:]: x.data.materials.clear(); x.data.materials.append(mt)
            al+=o
        for x in bpy.context.scene.objects: x.select_set(x in al)
        f='/mnt/user-data/outputs/mdl/Leviata2.glb'; bpy.ops.export_scene.gltf(filepath=f,use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_image_format='JPEG',export_image_quality=93); print('KIT',f,os.path.getsize(f)//1024)
