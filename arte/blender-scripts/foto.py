import bpy,math,sys
from mathutils import Vector as V
D='/mnt/user-data/outputs/mdl/'; out='/root/v/px/'
import os; os.makedirs(out,exist_ok=True)
def pal(m,emit=0):
    m.use_nodes=True
    b=[n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'][0]; b.inputs['Roughness'].default_value=.5
    if emit:
        l=b.inputs['Base Color'].links
        if l: m.node_tree.links.new(l[0].from_socket,b.inputs['Emission Color'])
        b.inputs['Emission Strength'].default_value=emit
def load(files):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    r=[]
    for f in files:
        pre=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=D+f)
        r.append([o for o in bpy.data.objects if o not in pre and o.type=='MESH' and not o.name.startswith('Icosphere')])
    for o in bpy.data.objects: o.hide_render=True
    sc=bpy.context.scene; w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True
    w.node_tree.nodes['Background'].inputs[0].default_value=(.45,.7,.95,1); w.node_tree.nodes['Background'].inputs[1].default_value=.75
    for e,rot,c in((3.2,(40,0,35),(1,.95,.85)),(1.6,(65,0,-150),(.6,.85,1))):
        l=bpy.data.lights.new('s','SUN'); l.energy=e; l.angle=.15; l.color=c; o=bpy.data.objects.new('s',l); o.rotation_euler=[math.radians(x) for x in rot]; sc.collection.objects.link(o)
    sc.render.engine='CYCLES'; sc.cycles.samples=40; sc.cycles.use_denoising=True; sc.cycles.max_bounces=3
    sc.render.resolution_x,sc.render.resolution_y=1000,750; sc.view_settings.view_transform='Standard'; sc.render.film_transparent=True
    c=bpy.data.cameras.new('c'); c.lens=70; c.clip_end=2000; co=bpy.data.objects.new('c',c); sc.collection.objects.link(co); sc.camera=co
    return r
def foto(objs,nome,az,el):
    for o in objs: o.hide_render=False
    bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); P=[]
    for o in objs:
        e=o.evaluated_get(dg); me=e.to_mesh(); P+=[e.matrix_world@v.co for v in me.vertices]
    a,b=math.radians(az),math.radians(el); d=V((math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b)))
    co=bpy.context.scene.camera; q=(-d).to_track_quat('-Z','Y'); co.rotation_euler=q.to_euler()
    R=q.to_matrix(); r,u=R.col[0],R.col[1]
    xs=[p.dot(r) for p in P]; ys=[p.dot(u) for p in P]; zs=[p.dot(d) for p in P]
    s=max(max(xs)-min(xs),(max(ys)-min(ys))*4/3)
    c=r*(max(xs)+min(xs))/2+u*(max(ys)+min(ys))/2+d*(max(zs)+min(zs))/2
    co.location=c+d*(s*1.12*70/36+(max(zs)-min(zs))/2*.5); 
    sc=bpy.context.scene; sc.render.filepath=out+nome+'.png'; bpy.ops.render.render(write_still=True)
    for o in objs: o.hide_render=True
ang={'Raia_dourada':(35,48),'Raia_Imperatriz':(35,48),'Caranguejo_azul':(70,35),'Polvo_de_recife':(65,22),'Baiacu_lua':(40,15),'Tubarao_Fantasma':(35,18)}
so=sys.argv[1:] 
if not so or 'kit' in so[0]:
    r=load(['Kit_Peixes.glb'])[0]
    for o in r: pal(o.data.materials[0])
    for o in r: foto([o],o.name,*ang.get(o.name,(28,14)))
r=load(['Leviata.glb','Leviata_Brilho.glb'])
for m in {o.data.materials[0] for o in r[0] if o.data.materials}: pal(m)
for m in {o.data.materials[0] for o in r[1] if o.data.materials}: pal(m,2.5)
foto(r[0]+r[1],'Leviata',30,16)
