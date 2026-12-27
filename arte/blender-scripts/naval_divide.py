import sys; sys.path.insert(0,'/root/naval'); from base import *
n='Boat_04_VolcanicVessel'; bpy.ops.wm.open_mainfile(filepath='out/%s.blend'%n); J=json.load(open('out/%s.json'%n)); d=next(x for x in J['partes'] if x['osso']=='Detalhe'); o=bpy.data.objects[d['nome']]
q=o.copy(); q.data=o.data.copy(); q.name=q.data.name=n+'_B_Cordame'; bpy.context.scene.collection.objects.link(q)
for ob,alto in((o,False),(q,True)):
    bm=bmesh.new(); bm.from_mesh(ob.data); bmesh.ops.delete(bm,geom=[f for f in bm.faces if (f.calc_center_median().z>11.6)!=alto],context='FACES'); bm.to_mesh(ob.data); bm.free()
J['partes'].remove(d)
for ob,k in((o,'Detalhe'),(q,'Cordame')):
    v=np.array([x.co for x in ob.data.vertices]); lo,hi=v.min(0),v.max(0); ob.data.calc_loop_triangles(); J['partes'].append(dict(nome=ob.name,npc=n,osso=k,c=((lo+hi)/2).tolist(),s=(hi-lo).tolist(),tris=len(ob.data.loop_triangles))); print(k,len(ob.data.loop_triangles))
json.dump(J,open('out/%s.json'%n,'w'))
for x in bpy.context.scene.objects: x.select_set(x.type=='MESH')
bpy.ops.export_scene.gltf(filepath='/root/naval/out/%s.glb'%n,use_selection=True,export_format='GLB',export_yup=True,export_animations=False,export_image_format='JPEG',export_image_quality=92); bpy.ops.wm.save_as_mainfile(filepath='/root/naval/out/%s.blend'%n,compress=True)
