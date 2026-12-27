import sys,time; sys.path.insert(0,'/root/naval'); import base; from importlib import import_module; from base import *
mod,q=sys.argv[1:3]; base.AOD[0]=1.1
bpy.ops.wm.read_factory_settings(use_empty=True); base._m.clear(); b=getattr(import_module(mod),q)(); o=b.malha(); nome=b.nome; O=b.ossos[:]
def tira(o,quais,nm): # copia só as faces desses grupos
    q=o.copy(); q.data=o.data.copy(); q.name=q.data.name=nm; bpy.context.scene.collection.objects.link(q); bm=bmesh.new(); bm.from_mesh(q.data); l=bm.faces.layers.int['osso']; ix={O.index(x) for x in quais}; bmesh.ops.delete(bm,geom=[f for f in bm.faces if f[l] not in ix],context='FACES'); bm.to_mesh(q.data); bm.free(); return q
gr=[[x for x in O if x!='Vidro']]
if q=='galeao': gr=[['Hull'],[x for x in O if x not in('Hull','Vidro')]]
sobra=[tira(o,g,nome+'_g%d'%i) for i,g in enumerate(gr)]; vid=tira(o,['Vidro'],nome+'_Vidro') if 'Vidro' in O else None; bpy.data.objects.remove(o)
if vid: vid.hide_render=True
R=[]
for i,(ob,g) in enumerate(zip(sobra,gr)):
    b.o=ob; b.nome=nome if i==0 else nome+'_B'; b.ossos=O
    # materiais próprios de cada grupo
    for j,m in enumerate(ob.data.materials): ob.data.materials[j]=m.copy()
    t=time.time(); im=assa(b,1024,16); print('assou',time.time()-t); im.name='T_'+b.nome; b.o=ob
    R.append((ob,im,g,b.nome))
res=[]
for ob,im,g,nm in R:
    b.o=ob; b.nome=nm; r=separa(b,im)
    for d in r:
        if d['tris']==0 or d['osso'] not in g: bpy.data.objects.remove(bpy.data.objects[d['nome']]); continue
        res.append(d)
if vid:
    me=vid.data; fm=bpy.data.materials.new('M_Vidro'); fm.use_nodes=True; fm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(*H('#bfe9f2'),1); me.materials.clear(); me.materials.append(fm); me.polygons.foreach_set('material_index',[0]*len(me.polygons)); me.attributes.remove(me.attributes['osso']); me.color_attributes.remove(me.color_attributes['Cor']); vid.hide_render=False
    v=np.array([x.co for x in me.vertices]); lo,hi=v.min(0),v.max(0); me.calc_loop_triangles(); res.append(dict(nome=vid.name,npc=nome,osso='Vidro',c=((lo+hi)/2).tolist(),s=(hi-lo).tolist(),tris=len(me.loop_triangles)))
json.dump(dict(partes=res,piv={k:list(map(float,v)) for k,v in b.piv.items()},att={k:list(map(float,v)) for k,v in b.att.items()},meta=b.meta),open('out/%s.json'%nome,'w'))
for x in bpy.context.scene.objects: x.select_set(x.type=='MESH')
bpy.ops.export_scene.gltf(filepath='/root/naval/out/%s.glb'%nome,use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_image_format='JPEG',export_image_quality=92)
bpy.ops.wm.save_as_mainfile(filepath='/root/naval/out/%s.blend'%nome,compress=True)
print([(d['osso'],d['tris']) for d in res],sum(d['tris'] for d in res))
