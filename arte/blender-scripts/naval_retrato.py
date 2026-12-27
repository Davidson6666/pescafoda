# fotos fiéis (só a textura) dos arquivos finais: <nome> => out/<nome>_final.jpg e out/ic_<nome>.png transparente
import sys; sys.path.insert(0,'/root/naval'); import base; from base import *
for n in sys.argv[1:]:
    bpy.ops.wm.open_mainfile(filepath='out/%s.blend'%n); base._m.clear()
    for m in bpy.data.materials:
        if m.name.startswith('M_') and m.use_nodes:
            nt=m.node_tree; tx=[x for x in nt.nodes if x.type=='TEX_IMAGE']; em=nt.nodes.new('ShaderNodeEmission')
            if tx: nt.links.new(tx[0].outputs[0],em.inputs[0]); nt.links.new(em.outputs[0],nt.nodes['Material Output'].inputs[0])
            else: em.inputs[0].default_value=(*H('#d8f4fa'),1); mx=nt.nodes.new('ShaderNodeMixShader'); tr=nt.nodes.new('ShaderNodeBsdfTransparent'); mx.inputs[0].default_value=.32; nt.links.new(tr.outputs[0],mx.inputs[1]); nt.links.new(em.outputs[0],mx.inputs[2]); nt.links.new(mx.outputs[0],nt.nodes['Material Output'].inputs[0])
    if n.startswith('Rod'): # no ícone a vara fica mais grossa para ler no celular
        for o in bpy.context.scene.objects:
            if o.parent is None and o.type in('ARMATURE','MESH'): o.scale=(1.85,1.85,1)
        bpy.context.view_layer.update()
    P=np.array([o.matrix_world@Ve(c) for o in bpy.context.scene.objects if o.type=='MESH' for c in o.bound_box]); lo,hi=P.min(0),P.max(0); c=(lo+hi)/2; r=np.linalg.norm(hi-lo)/2; vara=n.startswith('Rod')
    if not vara: foto('out/%s_final.jpg'%n,az=(-45,28,150),alvo=c,dist=r*2.5,lente=62,w=760,h=700,elev=22)
    sc=bpy.context.scene; cam=bpy.data.objects.get('Cam')
    # ícone
    foto('/tmp/_x.jpg',az=(-40,),alvo=c,dist=10,w=8,h=8); cam=bpy.data.objects['Cam']; sc.render.film_transparent=True; sc.render.image_settings.color_mode='RGBA'; sc.render.resolution_x=sc.render.resolution_y=640; cam.data.type='ORTHO'; cam.data.ortho_scale=r*1.35
    if vara: # vara deitada na diagonal, carretilha grande: mostra só a metade de baixo
        d=Ve((-.75,-1,.12)).normalized(); al=Ve((0,-.1,3.3)); cam.location=al+d*30; q=d.to_track_quat('Z','Y'); cam.rotation_euler=(q.to_matrix()@Ma.Rotation(math.radians(38),3,'Z')).to_euler(); cam.data.ortho_scale=8.4
    else:
        a,e=math.radians(-42),math.radians(20); d=Ve((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); cam.location=Ve(c)+d*r*4; cam.rotation_euler=d.to_track_quat('Z','Y').to_euler(); cam.data.clip_end=1000
    sc.render.filepath='/root/naval/out/ic_%s.png'%n; bpy.ops.render.render(write_still=True)
