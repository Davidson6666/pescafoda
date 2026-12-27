import sys; sys.path.insert(0,'/home/claude/pescafoda/arte/blender-scripts'); from icones import *
F=np.zeros((1024,1024,4),np.float32)
C={0:('Rod_Bamboo','#2a8ab0','#0a3464','#ffe6a0'),1:('Rod_Fiberglass','#128a9a','#063048','#ffb09a'),2:('Rod_Misty','#2a5a6a','#141a34','#5ff0dc'),3:('Rod_Glacial','#3a78b8','#0c2a58','#d8fbff'),4:('Rod_Volcanic','#6a2a20','#1e0c18','#ff8a3a'),5:('Rod_Abyssal','#2a2480','#0a082c','#a77bff'),
 8:('Boat_01_WoodenSkiff','#1a80b8','#0a3464','#ffe6a0'),9:('Boat_02_CoralBoat','#12708a','#062c44','#ff9a7a'),10:('Boat_Mist','#2a5a6a','#141a34','#5ff0dc'),11:('Boat_03_Icebreaker','#2a6aa8','#0c2a58','#d8fbff'),12:('Boat_04_VolcanicVessel','#5a2420','#1a0c1c','#ff8a3a'),13:('Boat_05_AbyssSubmarine','#1c1c66','#08082c','#8a6aff')}
for i,(f,a,b,g) in C.items(): im,al=comp(fundo(256,a,b,glow=g),'/root/naval/out/ic_%s.png'%f,.86 if i<6 else .84); y,x=divmod(i,4); F[y*256:y*256+256,x*256:x*256+256]=np.dstack([np.clip(im,0,1),al])
cv2.imwrite('/root/naval/out/T_IconesNaval.png',(np.dstack([F[...,2::-1],F[...,3]])*255+.5).astype(np.uint8))
