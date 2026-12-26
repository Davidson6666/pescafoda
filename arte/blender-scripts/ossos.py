from v3 import *
import json
from xml.sax.saxutils import escape
C_=np.array([[-1,0,0],[0,0,1],[0,1,0]],float) # Blender -> espaco da malha no Roblox (giro de 180 do importador)
D={}
for e in(0,1):
    for n in P1:
        bpy.ops.wm.read_factory_settings(use_empty=True); sk.EVO[0]=e; s=getattr(importlib.import_module(MO(n)),n)(); 
        for r in s.rec: r['p']=lambda c:np.zeros(c['s'].shape+(3,))
        s.nome+='_Gigante' if e else ''; o=s.monta(1024,pasta='/tmp/px/')
        B=[]
        for b in o[0].data.bones:
            m=np.array(b.matrix_local); R=C_@m[:3,:3]; p=C_@m[:3,3]; B.append([b.name,b.parent.name if b.parent else '']+[round(float(x),4) for x in p]+[round(float(x),5) for x in R.reshape(-1)])
        D[s.nome]={'e':EM[n],'b':B,'t':sum(tris(x) for x in o[1:])}
js=json.dumps(D,separators=(',',':'),ensure_ascii=False); f='/mnt/user-data/outputs/mdl/Ossos.rbxmx'
open(f,'w').write('<roblox version="4"><Item class="Folder" referent="A"><Properties><string name="Name">Ossos</string></Properties>'+''.join('<Item class="StringValue" referent="R%d"><Properties><string name="Name">P%02d</string><string name="Value">%s</string></Properties></Item>'%(i,i,escape(js[k:k+60000])) for i,k in enumerate(range(0,len(js),60000)))+'</Item></roblox>'); print('LEN',len(js))
