import sys,time,os; sys.path.insert(0,'/root/npc'); import base; from povo import *; from povo2 import *
q=sys.argv[1]; bpy.ops.wm.read_factory_settings(use_empty=True); base._m.clear(); b=globals()[q](); b.malha(); b.o.data.calc_loop_triangles(); print('tris',len(b.o.data.loop_triangles)); t=time.time(); im=assa(b,1024,20); print('assou',time.time()-t); r=separa(b,im); json.dump(r,open('out/%s.json'%q,'w'))
for x in bpy.context.scene.objects: x.select_set(x.type=='MESH')
bpy.ops.export_scene.gltf(filepath='/root/npc/out/NPC_%s.glb'%b.nome,use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_image_format='JPEG',export_image_quality=92)
bpy.ops.wm.save_as_mainfile(filepath='/root/npc/out/NPC_%s.blend'%b.nome,compress=True)
for m in bpy.data.materials: # foto fiel: só a textura
    if m.name.startswith('M_'): nt=m.node_tree; em=nt.nodes.new('ShaderNodeEmission'); nt.links.new(next(n for n in nt.nodes if n.type=='TEX_IMAGE').outputs[0],em.inputs[0]); nt.links.new(em.outputs[0],nt.nodes['Material Output'].inputs[0])
foto('/root/npc/out/%s_corpo.jpg'%q,az=(0,38,180),dist=10.4); foto('/root/npc/out/%s_rosto.jpg'%q,az=(18,),alvo=(0,0,1.75),dist=5.2,w=620,h=620,elev=5)
