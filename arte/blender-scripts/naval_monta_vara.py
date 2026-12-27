import sys,time; sys.path.insert(0,'/root/naval'); import base; from varas import *
base.AOD[0]=.25
q=sys.argv[1]; bpy.ops.wm.read_factory_settings(use_empty=True); base._m.clear(); b,c=TODAS[q](); b.malha(); t=time.time(); im=assa(b,512,20); print('assou',time.time()-t); r=separa(b,im)
arm=bpy.data.armatures.new('Esq_'+b.nome); ao=bpy.data.objects.new('Esq_'+b.nome,arm); bpy.context.scene.collection.objects.link(ao); bpy.context.view_layer.objects.active=ao; bpy.ops.object.mode_set(mode='EDIT'); ant=None
for n,h,tl in(('Rod_Base',-1.1,2.6),('Rod_Mid',2.6,5.6),('Rod_Tip',5.6,8.6)): e=arm.edit_bones.new(n); e.head=(0,0,h); e.tail=(0,0,tl); e.parent=ant; ant=e
bpy.ops.object.mode_set(mode='OBJECT')
def pesos(z):
    if z<2: return (1,0,0)
    if z<4.1: k=(z-2)/2.1; return (1-k,k,0)
    if z<6.2: k=(z-4.1)/2.1; return (0,1-k,k)
    return (0,0,1)
for d in r:
    if d['osso']=='Reel': continue
    o=bpy.data.objects[d['nome']]; g=[o.vertex_groups.new(name=n) for n in('Rod_Base','Rod_Mid','Rod_Tip')]
    for v in o.data.vertices:
        for gg,w in zip(g,pesos(v.co.z)):
            if w>0: gg.add([v.index],w,'REPLACE')
    o.parent=ao; m=o.modifiers.new('A','ARMATURE'); m.object=ao
json.dump(r,open('out/%s.json'%b.nome,'w'))
for x in bpy.context.scene.objects: x.select_set(x.type in('MESH','ARMATURE'))
bpy.ops.export_scene.gltf(filepath='/root/naval/out/%s.glb'%b.nome,use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_image_format='JPEG',export_image_quality=92)
bpy.ops.wm.save_as_mainfile(filepath='/root/naval/out/%s.blend'%b.nome,compress=True)
print([(d['osso'],d['tris'],[round(x,2) for x in d['c']]) for d in r])
