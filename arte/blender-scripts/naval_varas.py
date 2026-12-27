from base import *
import random
R90=rotm(0,90,0)
class Vara(Boneco):
    def __init__(s,nome): super().__init__(nome); s.osso='Malha'
    def mast(s,cor,r0,r1,z0=-.4,z1=8.6,m=15,n=10,kind='madeira',exp=2,torce=0): # cor: str ou f(i)
        z=np.linspace(z0,z1,m+1)
        for i in range(m):
            c=cor if isinstance(cor,str) else cor(i); a,b=[mix(r0,r1,((q-z0)/(z1-z0))**.85) for q in(z[i],z[i+1])]
            s.torno([(a,z[i]),(b,z[i+1])],(0,0,0),c,n,None,kind,cap=(i==0,i==m-1))
    def r(s,z,r0,r1,z0=-.4,z1=8.6): return mix(r0,r1,(max(0,(z-z0))/(z1-z0))**.85)
    def guia(s,z,R,r,cor,kind='metal',pe=None,n=14,lado=-1): # passador à frente da vara
        c=A(0,lado*(pe or .10)-lado*0+lado*R,z); s.anel(c,R,r,cor,n,5,None,kind); return c
    def carretel(s,c,rad,larg,cor,aro,linha,cabo,kind='metal',n=16,vaz=False,man=.30):
        s.osso='Reel'; c=A(*c)
        for g in(-1,1): s.torno([(rad*.92,-.035),(rad,-.02),(rad,.03),(rad*.9,.05)],c+A(g*larg/2,0,0),aro,n,R90,kind)
        s.torno([(rad*.72,-larg/2),(rad*.78,0),(rad*.72,larg/2)],c,linha,n,R90,'trico',cap=(0,0)); s.torno([(.10,-larg/2-.10),(.10,larg/2+.13)],c,cor,8,R90,kind)
        p=c+A(larg/2+.12,0,0); s.tubo([p,p+A(.03,0,man*.5),p+A(.05,0,man)],[.05,.045,.05],cor,n=7,kind=kind); s.elips(p+A(.17,0,man),(.13,.085,.085),cabo,9,6,None,'couro'); s.osso='Malha'
        return c
    def pe(s,z0,z1,cor,y=-.13,kind='metal'): s.caixa((0,y-.02,(z0+z1)/2),(.16,.13,z1-z0),cor,None,kind); s.caixa((0,y-.12,(z0+z1)/2),(.12,.16,(z1-z0)*.4),cor,None,kind)
    def cristal(s,p,d,h,w,cor,osso=None,n=5,kind='gelo'):
        p,d=A(*p),nz(A(*d)); x=nz(np.cross(d,A(.13,.9,.3))); y=np.cross(d,x); R=np.stack([x,y,d],1); a=s.osso; s.osso=osso or a; s.torno([(w*.7,-h*.08),(w,h*.42),(w*.62,h*.74),(.004,h)],p,cor,n,R,kind); s.osso=a
def bambu():
    b=Vara('Rod_Bamboo'); C=('#cfd07a','#c3c066','#d9cf86')
    zs=[-1.25,-.35,.55,1.5,2.45,3.4,4.3,5.2,6.05,6.9,7.75,8.6]
    for i in range(11):
        a,e=zs[i],zs[i+1]; r=lambda z:mix(.165,.045,(z+1.25)/9.85); c=C[i%3]; b.torno([(r(a)*1.16,a),(r(a)*1.02,a+.07),(r((a+e)/2)*.94,(a+e)/2),(r(e)*1.02,e-.06),(r(e)*1.16,e)],(0,0,0),lambda v,c=c:mix(H(c),H('#8fae52'),.55*np.clip((v[:,2:3]-2)/7,0,1)),9,None,'bambu')
        if i: b.anelT((0,0,a),A(0,0,1),r(a)*1.04,.022,'#8c8440','bambu',n=9)
    # empunhadura de corda e brotinho de bambu
    for i in range(9): b.anelT((0,0,-.62+i*.155),A(0,0,1),.165,.075,'#d8b077' if i%2 else '#c79a5e','palha',n=10)
    for z,g in((2.45,1),(5.2,-1)):
        q=A(0,.10,z); b.tubo([q,q+A(.05*g,.12,.16),q+A(.12*g,.18,.34)],[.028,.022,.012],'#8fae52',n=5,kind='bambu')
        for a,l in((-.5,.62),(.25,.72),(.8,.5)): d=A(math.sin(a)*g,.55,math.cos(a)*.75); b.tufo(q+A(.10*g,.17,.28),q+A(.10*g,.17,.28)+d*l*.5+A(0,.04,.06),q+A(.10*g,.17,.28)+d*l,.10,'#6fb04a','#a6d866',.18,m=5,perfil=[.35,1,.95,.6,.05])
    b.pe(.95,1.55,'#8a5a34',-.15,'madeira'); b.carretel((0,-.44,1.25),.30,.30,'#8a5a34','#a8713f','#f2ead2','#6a4025','madeira')
    for z,R in((2.9,.11),(4.6,.095),(6.3,.08),(7.7,.065),(8.55,.055)): b.guia(z,R,.018,'#7a5230','madeira',.07)
    # boia vermelha e branca reserva, amarrada no cabo
    b.tubo([(0,.12,.72),(.10,.26,.55),(.12,.30,.30)],.018,'#efe6cc',n=5); c=A(.12,.31,.12); b.torno([(.02,-.20),(.12,-.13),(.165,0)],c,'#fbf6ea',12,None,'tinta',cap=(1,0)); b.torno([(.165,0),(.13,.12),(.03,.19)],c,'#e2473c',12,None,'tinta',cap=(0,1)); b.tubo([c+A(0,0,-.34),c+A(0,0,.32)],.022,'#8a5a34',n=5)
    return b,None
def coral():
    b=Vara('Rod_Fiberglass'); r=lambda z:b.r(z,.15,.034)
    pad=['#ff6f61','#ff6f61','#fff6ea','#19b8b2','#19b8b2','#19b8b2','#fff6ea','#ff8d72','#ff8d72','#fff6ea','#2fd0c6','#2fd0c6','#fff6ea','#ffd35c']; b.mast(lambda i:pad[i],.15,.034,1.75,8.6,14,10,'tinta')
    # cabo de cortiça clara com anéis e concha na ponta
    b.torno([(.12,-.95),(.20,-.80),(.205,-.2),(.17,.15),(.19,.6),(.205,.95)],(0,0,0),'#f6e3c0',12,None,'couro'); b.torno([(.20,.95),(.215,1.0),(.215,1.72),(.17,1.80)],(0,0,0),'#19b8b2',12,None,'tinta')
    for z,c in((-.80,'#ffd35c'),(.95,'#ffd35c'),(1.76,'#ffd35c')): b.anelT((0,0,z),A(0,0,1),.205,.035,c,'metal',n=12)
    q=A(0,0,-.90)
    for i in range(9): a=math.radians(-72+i*18); d=A(math.sin(a),0,-math.cos(a)); b.tufo(q,q+d*.26+A(0,-.07,0),q+d*(.50-.05*abs(i-4)/4),.085,'#ff8f7a','#fff3df',.7,ref=(0,1,0) if False else (1,0,0),m=5,perfil=[.35,.7,1,1.05,.7])
    for i in range(9): a=math.radians(-72+i*18); d=A(math.sin(a),0,-math.cos(a)); b.tufo(q,q+d*.24+A(0,.07,0),q+d*(.47-.05*abs(i-4)/4),.08,'#ffb39c','#fff3df',.6,m=4,perfil=[.35,.7,1,1.05,.7])
    b.elips((0,-.10,-.90),.085,'#fffaf0',9,6,None,'brilho')
    b.pe(.95,1.6,'#e8eef0',-.20); c=b.carretel((0,-.46,1.25),.35,.32,'#e8eef0','#ff6f61','#fffaf0','#19b8b2','tinta',18)
    b.osso='Reel'
    for i in range(5): a=i*2*math.pi/5; b.elips(c+A(-.215,math.cos(a)*.20,math.sin(a)*.20),(.03,.055,.055),'#ffd35c',7,5,None,'metal')
    b.elips(c+A(-.215,0,0),(.05,.11,.11),'#fff3df',10,6,None,'tinta'); b.osso='Malha'
    for z,R in((2.75,.175),(4.1,.15),(5.4,.12),(6.6,.10),(7.6,.08),(8.55,.06)): 
        g=b.guia(z,R,.022,'#eef4f6','metal',r(z)+.03); b.tubo([(0,-r(z)*.6,z-.14),g+A(0,R*.7,0)],.016,'#eef4f6',n=5,kind='metal'); b.anelT((0,0,z),A(0,0,1),r(z)*1.02,.03,'#ffd35c','metal',n=9)
    # galhinho de coral abraçando o blank
    q=A(.10,0,1.85)
    for d,l in((A(.55,-.1,1),.62),(A(.95,.1,.55),.44),(A(.30,.25,1),.40)): d=nz(d); b.tubo([q,q+d*l*.55,q+d*l],[.05,.042,.02],'#ff5f7a',n=6,kind='liso'); b.elips(q+d*l,.035,'#ffd0d8',7,5)
    return b,None
def nebulosa():
    b=Vara('Rod_Misty'); r=lambda z:b.r(z,.15,.032)
    for f in range(3): # três raízes trançadas
        P=[]; 
        for z in np.linspace(-1.05,8.6,44): a=z*1.55+f*2.094; k=r(z)*.62; P.append((math.cos(a)*k,math.sin(a)*k,z))
        b.tubo(P,[max(.022,r(p[2])*.62) for p in P],('#4a3340','#5d4250','#3b2a3a')[f],n=6,kind='madeira')
    # raiz enrolada no fim do cabo
    b.tubo([(0,0,-.95),(.05,.10,-1.25),(.02,.34,-1.42),(-.04,.52,-1.22),(-.03,.42,-1.02),(0,.30,-1.08)],[.14,.12,.09,.065,.045,.03],'#4a3340',n=8,kind='madeira')
    for i in range(6): b.anelT((0,0,-.55+i*.2),A(.1*(-1)**i,0,1),.17,.06,'#2f6f73' if i%2 else '#3c8a8a','tecido',n=10)
    # gancho com lanterna de cristal, para o lado de trás
    b.tubo([(0,.05,2.05),(0,.42,2.45),(0,.86,2.55),(0,1.06,2.32),(0,1.04,2.12)],[.07,.06,.05,.045,.03],'#7d6a4c',n=7,kind='metal'); c=A(0,1.04,1.62)
    b.anel(c+A(0,0,.44),.085,.02,'#b99a5c',10,5,rotm(90,0,0),'metal'); b.torno([(.04,.38),(.10,.32),(.23,.22),(.24,.17)],c,'#8a7450',8,None,'metal'); b.torno([(.20,-.34),(.24,-.30),(.22,-.22),(.17,-.20)],c,'#8a7450',8,None,'metal')
    for i in range(4): a=math.radians(45+90*i); b.tubo([c+A(math.cos(a)*.19,math.sin(a)*.19,-.22),c+A(math.cos(a)*.20,math.sin(a)*.20,.19)],.020,'#b99a5c',n=5,kind='metal')
    b.cristal(c+A(0,0,-.21),(0,0,1),.40,.125,'#5ff0dc','Brilho',6)
    # carretilha bússola
    b.pe(.95,1.6,'#8a7450',-.17); c=b.carretel((0,-.48,1.25),.38,.26,'#8a7450','#b99a5c','#bff5ea','#4a3340','metal',18); b.osso='Reel'
    b.torno([(.30,-.02),(.30,.03)],c+A(-.18,0,0),'#f3e6c4',18,rotm(0,-90,0),'liso')
    for i in range(8): a=i*math.pi/4; l=.25 if i%2==0 else .14; d=A(0,math.cos(a),math.sin(a)); b.tufo(c+A(-.22,0,0),c+A(-.23,0,0)+d*l*.5,c+A(-.22,0,0)+d*l,.045 if i%2==0 else .03,'#2c5f6a' if i else '#d6493c','#2c5f6a' if i else '#d6493c',.4,ref=(1,0,0) if i%4 else (1,0,0),m=4,n=5,perfil=[1,.8,.5,.2,.02])
    b.elips(c+A(-.235,0,0),.045,'#f0c860',7,5,None,'metal'); b.osso='Malha'
    for z,R in((2.75,.19),(4.2,.155),(5.6,.12),(6.9,.09),(7.9,.07),(8.55,.055)): # passadores em garra de raiz
        P=[A(math.sin(a)*R,-r(z)-R+math.cos(a)*R,z+.05*math.sin(a*2)) for a in np.linspace(.25,5.6,11)]; b.tubo(P,[.034]*7+[.03,.026,.02,.012],'#7d6a4c',n=5,kind='metal')
    for z in(3.45,5.0,6.3): b.cristal((r(z)*.8,.02,z),(.75,.25,.9),.30-.03*(z-3.4),.06,'#5ff0dc','Brilho',5)
    return b,'#4deadb'
def glacial():
    b=Vara('Rod_Glacial'); r=lambda z:b.r(z,.19,.055)
    b.mast(lambda i:'#dfeaf2' if i%3 else '#7fb6dc',.19,.055,1.75,8.6,12,6,'aco')
    b.torno([(.17,-.85),(.235,-.75),(.22,-.1),(.235,.55),(.22,1.0)],(0,0,0),'#2f5f94',6,None,'couro')
    for i in range(5): b.torno([(.245,-.05),(.262,0),(.245,.05)],(0,0,-.55+i*.32),'#e9f2f7',6,None,'aco',cap=(0,0))
    b.torno([(.24,.98),(.29,1.05),(.29,1.70),(.22,1.85)],(0,0,0),'#b9cbd8',6,None,'aco')
    # contrapeso de gelo
    for d,h,w in((A(0,0,-1),.78,.20),(A(.6,.1,-.9),.50,.12),(A(-.55,.2,-.9),.46,.12),(A(.05,-.6,-.9),.42,.10),(A(0,.65,-.8),.44,.11)): b.cristal((0,0,-.72),d,h,w,'#9fe4ff',None)
    # trilho duplo: reforço reto na frente da vara
    b.tubo([(0,-.17,1.9),(0,-.30,2.3),(0,-.27,4.6),(0,-.09,5.0)],[.045,.055,.05,.035],'#7fb6dc',n=6,kind='aco')
    for z in(2.5,3.2,3.9,4.5): b.caixa((0,-.20,z),(.09,.20,.09),'#dfeaf2',None,'aco')
    b.pe(.90,1.65,'#8fa6b8',-.27,'aco'); c=b.carretel((0,-.60,1.25),.42,.42,'#8fa6b8','#e9f2f7','#bfeaff','#2f5f94','aco',6)
    b.osso='Reel'
    for i in range(6): a=i*math.pi/3; b.cristal(c+A(-.24,math.cos(a)*.26,math.sin(a)*.26),A(-.6,math.cos(a),math.sin(a)),.24,.06,'#9fe4ff')
    b.torno([(.20,-.05),(.16,.05)],c+A(-.26,0,0),'#5fd6ff',6,rotm(0,-90,0),'brilho'); b.osso='Malha'
    for z,R in((2.35,.20),(3.7,.18),(5.2,.15),(6.5,.12),(7.6,.10),(8.5,.075)): # passadores hexagonais
        y=-r(z)-R-.03-(.14 if z<4.8 else 0); P=[A(math.sin(a)*R,y+math.cos(a)*R,z) for a in np.arange(7)*math.pi/3]; b.tubo(P,.034,'#e9f2f7',n=5,kind='aco',red=(0,0)); 
        if z>5: b.torno([(r(z)*1.5,-.10),(r(z)*1.65,0),(r(z)*1.4,.10)],(0,0,z),'#2f5f94',6,None,'aco')
    for z,h in((5.2,.46),(6.5,.38),(7.6,.30)):
        for g in(-1,1): b.cristal((g*r(z),.03,z),(g*.9,.25,.85),h,.085,'#8fe4ff','Brilho' if g>0 else None)
    for g in(-1,1): b.cristal((g*.22,.08,1.65),(g*.75,.35,1),.62,.12,'#8fe4ff',None)
    return b,'#7fdcff'
def vulcanica():
    b=Vara('Rod_Volcanic'); r=lambda z:b.r(z,.20,.05); z=1.95; i=0
    while z<8.5: # lâminas de obsidiana encaixadas, com fenda de magma entre elas
        h=min(.95,8.6-z); a=r(z); b.torno([(a*1.25,z),(a*1.45,z+h*.18),(r(z+h)*.85,z+h*.93)],(0,0,0),'#2c2736' if i%2 else '#3a3040',5,rotm(0,0,i*36),'pedra'); b.osso='Brilho'; b.torno([(r(z+h)*.95,z+h*.90),(r(z+h)*1.02,z+h*1.04)],(0,0,0),'#ff7a1c',7,None,'brilho',cap=(0,0)); b.osso='Malha'
        if i in(0,1,2,3): g=1 if i%2 else -1; b.cristal((0,a*.7,z+h*.25),(g*.18,.85,.75),.52-.07*i,.10,'#2c2736',None,4,'pedra')
        z+=h; i+=1
    b.torno([(.10,-1.35),(.27,-1.12),(.30,-.92),(.22,-.80)],(0,0,0),'#4a4550',8,None,'aco'); b.osso='Brilho'; b.torno([(.235,-.80),(.235,-.70)],(0,0,0),'#ff7a1c',10,None,'brilho',cap=(0,0)); b.osso='Malha'
    b.torno([(.22,-.72),(.235,-.1),(.215,.4),(.235,.85)],(0,0,0),'#6e2f22',8,None,'couro')
    for k in range(4): b.anelT((0,0,-.5+k*.36),A(.25*(-1)**k,0,1),.225,.045,'#8f4a2c','couro',n=9)
    b.torno([(.26,.82),(.34,.95),(.34,1.75),(.25,2.02)],(0,0,0),'#4a4550',8,None,'aco')
    for g in(-1,1): # guarda em garra e escapamentos de vapor
        b.tubo([(g*.28,.05,1.0),(g*.62,.12,.86),(g*.74,.16,.50)],[.11,.09,.02],'#3a3040',n=5,kind='pedra'); b.tubo([(g*.22,.22,1.05),(g*.30,.36,1.6),(g*.30,.38,2.35)],[.085,.085,.10],'#6b5a55',n=8,kind='aco',red=(1,0)); b.osso='Brilho'; b.torno([(.07,0),(.07,.03)],(g*.30,.38,2.34),'#ff7a1c',8,None,'brilho'); b.osso='Malha'
    b.pe(.85,1.7,'#4a4550',-.31,'aco'); c=b.carretel((0,-.68,1.25),.46,.46,'#8a5a34','#4a4550','#ff9a4a','#6e2f22','aco',16); b.osso='Reel'
    for g in(-1,1):
        for k in range(10): a=k*math.pi/5; b.caixa(c+A(g*.23,math.cos(a)*.48,math.sin(a)*.48),(.12,.13,.13),'#5c5560',rotm(math.degrees(a),0,0),'aco')
    for k in range(3): a=k*2.094; b.tubo([c+A(-.27,0,0),c+A(-.27,math.cos(a)*.38,math.sin(a)*.38)],[.05,.03],'#ff8a2c',n=5,kind='brilho')
    b.elips(c+A(-.27,0,0),(.05,.13,.13),'#ffb347',9,6,None,'brilho'); b.osso='Malha'
    for z,R in((2.9,.21),(4.3,.18),(5.6,.15),(6.8,.12),(7.8,.095),(8.52,.075)):
        c=b.guia(z,R,.045,'#4a4550','aco',r(z)+.05,10)
        for a in(-.9,.9,0): b.cristal(c+A(math.sin(a)*R,-math.cos(a)*R,0),(math.sin(a),-math.cos(a),.35),.16,.045,'#2c2736',None,4,'pedra')
    return b,'#ff7a1c'
def abissal():
    b=Vara('Rod_Abyssal'); r=lambda z:b.r(z,.19,.04); 
    for i,z in enumerate(np.linspace(1.95,7.95,9)): # vértebras técnicas separadas por anéis de luz
        h=.70; a=r(z); b.torno([(a*.80,z),(a*1.30,z+.12),(a*1.18,z+h*.6),(a*.75,z+h*.90)],(0,0,0),'#24345c' if i%2 else '#2f4676',10,None,'aco'); b.osso='Brilho'; b.torno([(a*.70,z-.10),(a*.70,z+.03)],(0,0,0),'#6fe8ff',9,None,'brilho',cap=(0,0)); b.osso='Malha'
        if i<7: b.tufo((0,a*.8,z+.15),(0,a+.26-.02*i,z+.30),(0,a+.42-.035*i,z+.66),.16-.012*i,'#6a4fc0','#b48cff',.22,ref=(0,-.8,.5),m=5,n=6,perfil=[1,1,.8,.5,.06])
    b.tubo([(0,0,7.9),(0,0,8.25),(0,0,8.6)],[.07,.05,.045],'#2f4676',n=7,kind='aco')
    # cabo com punho segmentado, sensor e nadadeira
    b.torno([(.13,-1.05),(.24,-.95),(.21,-.2),(.235,.4),(.22,.85)],(0,0,0),'#1a2340',12,None,'couro')
    for k in range(5): b.anelT((0,0,-.62+k*.30),A(0,0,1),.225,.03,'#4a62a0','aco',n=12)
    b.osso='Brilho'; b.elips((0,0,-1.10),(.17,.17,.15),'#6fe8ff',12,7,None,'brilho'); b.osso='Malha'
    for k in range(3): a=k*2.094+.52; b.tufo((math.cos(a)*.16,math.sin(a)*.16,-.85),(math.cos(a)*.42,math.sin(a)*.42,-1.0),(math.cos(a)*.44,math.sin(a)*.44,-1.45),.13,'#6a4fc0','#b48cff',.3,ref=(-math.sin(a),math.cos(a),0),m=5,n=6,perfil=[1,1,.8,.5,.06])
    b.torno([(.25,.84),(.31,.95),(.31,1.70),(.23,1.95)],(0,0,0),'#2f4676',12,None,'aco')
    # sonar: prato em arco atrás, com anéis
    b.tubo([(0,.25,1.6),(0,.52,1.9),(0,.62,2.1)],[.07,.06,.05],'#4a62a0',n=7,kind='aco'); R=rotm(-62,0,0); c=A(0,.70,2.28); b.torno([(.06,-.10),(.22,-.04),(.40,.10),(.42,.13),(.38,.12),(.20,.01)],c,'#8fa6d8',18,R,'aco',cap=(1,0)); b.osso='Brilho'; b.anel(c+R@A(0,0,.13),.40,.03,'#6fe8ff',18,5,R,'brilho'); b.tubo([c,c+R@A(0,0,.30)],.03,'#6fe8ff',n=5,kind='brilho'); b.elips(c+R@A(0,0,.34),.07,'#6fe8ff',8,5,None,'brilho'); b.osso='Malha'
    # carretilha em anel aberto
    b.pe(.90,1.65,'#4a62a0',-.28,'aco'); c=b.carretel((0,-.62,1.25),.36,.36,'#4a62a0','#24345c','#a58cff','#6a4fc0','aco',20); b.osso='Reel'
    for g in(-1,1): b.anel(c+A(g*.20,0,0),.47,.045,'#8fa6d8',22,6,R90,'aco'); [b.tubo([c+A(g*.20,math.cos(a)*.34,math.sin(a)*.34),c+A(g*.20,math.cos(a)*.46,math.sin(a)*.46)],.035,'#8fa6d8',n=5,kind='aco') for a in np.arange(6)*math.pi/3]
    b.anel(c+A(-.23,0,0),.24,.035,'#7df0ff',18,5,R90,'brilho'); b.elips(c+A(-.22,0,0),(.04,.10,.10),'#c9a8ff',9,6,None,'brilho'); b.osso='Malha'
    for z,R_ in((2.6,.20),(3.95,.175),(5.3,.145),(6.6,.115),(7.75,.09),(8.52,.075)): y=-r(z)-R_-.05; b.anel((0,y,z),R_,.022,'#2f4676',16,5,None,'aco'); b.osso='Brilho'; b.anel((0,y,z+.045),R_*.96,.020,'#6fe8ff',16,5,None,'brilho'); b.osso='Malha'
    return b,'#62e6ff'
TODAS=dict(bambu=bambu,coral=coral,nebulosa=nebulosa,glacial=glacial,vulcanica=vulcanica,abissal=abissal)
