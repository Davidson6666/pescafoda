from lib import *
import json,sys
import nature,vila,boats,gear,fish
reset(); sc=bpy.context.scene; META={}
def link(o):
    if o.name not in sc.objects: sc.collection.objects.link(o)
def meta(objs):
    for o in objs:
        P=np.array([v.co[:] for v in o.data.vertices]); lo,hi=P.min(0),P.max(0); c=(lo+hi)/2; s=hi-lo
        # Blender (x,y,z) -> Roblox (x,z,-y)
        e=dict(c=[round(float(q),3) for q in(c[0],c[2],-c[1])],s=[round(float(q),3) for q in(s[0],s[2],s[1])],t=tris(o))
        if 'pivot' in o: q=o['pivot']; e['p']=[round(q[0],3),round(q[2],3),round(-q[1],3)]
        META[o.name]=e
def kit(name,objs):
    for o in objs: link(o)
    meta([o for o in objs if o.type=='MESH']); export(objs,f'/root/art/out/{name}.glb'); print(name,len(objs),os.path.getsize(f'/root/art/out/{name}.glb')//1024,'KB',max(tris(o) for o in objs if o.type=='MESH'))
N=nature.nature(); kit('Kit_Natureza',list(N.values()))
Vv=vila.vila(); vk=list(Vv); cut=vk.index('Barril')
kit('Kit_PortoMareBaixa',[Vv[k] for k in vk[:cut]]); kit('Kit_CoralinaProps',[Vv[k] for k in vk[cut:]])
B=boats.boats(); bo=boats.boat_objs(B); kit('Kit_Barcos',list(bo.values()))
LM=gear.landmarks(); BT=gear.baits(); kit('Kit_Marcos',list(LM.values()))
R=gear.rods(); ex=[]
for n,(ao,o,ro,g) in R.items(): ex+=[ro]+([g] if g else [])
kit('Kit_IscasCarretilhas',list(BT.values())+ex)
F=fish.fishes()
def skinkit(name,pairs):
    for ao,o in pairs: meta([o]); META[o.name]['bones']=[b.name for b in ao.data.bones]
    for o in sc.objects: o.select_set(False)
    for ao,o in pairs: ao.select_set(True);o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f'/root/art/out/{name}.glb',use_selection=True,export_format='GLB',export_yup=True,export_animations=False); print(name,os.path.getsize(f'/root/art/out/{name}.glb')//1024)
skinkit('Kit_Peixes',list(F.values())); skinkit('Kit_Varas',[(r[0],r[1]) for r in R.values()])
# oceano: 4 quadrantes 1920x1056, subdividido 8x6
from mathutils import Vector
OC=[]
for i in range(2):
    for j in range(2):
        x0,z0=-960+i*1920,-1152+j*1056
        vs=[];uvs=[];fs=[];nx,nz=8,6
        for b in range(nz+1):
            for a in range(nx+1): x=x0+1920*a/nx;z=z0+1056*b/nz; vs.append((x,-z,0)); uvs.append((a/nx,1-b/nz))
        for b in range(nz):
            for a in range(nx): k=b*(nx+1)+a; fs.append((k,k+nx+1,k+nx+2,k+1))
        me=bpy.data.meshes.new('Oceano_%d%d'%(i,j)); me.from_pydata(vs,[],fs); l=me.uv_layers.new(name='UVMap')
        for p in me.polygons:
            for li,vi in zip(p.loop_indices,p.vertices): l.data[li].uv=uvs[vi]
        assert me.polygons[0].normal.z>0
        m=bpy.data.materials.new('M_Oceano_%d%d'%(i,j)); m.use_nodes=True; nt=m.node_tree; bs=nt.nodes['Principled BSDF']; tx=nt.nodes.new('ShaderNodeTexImage'); tx.image=bpy.data.images.load(f'/root/art/out/T_Oceano_{i}{j}.png'); nt.links.new(tx.outputs[0],bs.inputs['Base Color']); nt.links.new(tx.outputs[1],bs.inputs['Alpha']); me.materials.append(m)
        o=bpy.data.objects.new(me.name,me); OC.append(o)
kit('Kit_Oceano',OC)
MB_=json.dumps(META); json.dump(META,open('/root/art/out/meta.json','w'))
bm={bn.split('_')[1]:{k:v for k,v in O['_meta'].items()} for bn,O in B.items()}; json.dump(bm,open('/root/art/out/barcos.json','w'))
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath='/root/art/out/Mare_de_Lendas_Assets.blend',compress=True)
print(sum(m['t'] for m in META.values()),'tris',len(META))
