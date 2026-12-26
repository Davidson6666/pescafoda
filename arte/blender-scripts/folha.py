from icones import *
import cairocffi as cr
# ---- folha 1: icones 3D (4x4 de 256) ----
def rgba(im,a): return np.dstack([np.clip(im,0,1),a])
def solto(f,esc=.94):
    f=cv2.imread(f,-1).astype(np.float32)/255; ys,xs=np.where(f[...,3]>.02); f=f[ys.min():ys.max()+1,xs.min():xs.max()+1]; k=esc*256/max(f.shape[:2]); f[...,:3]*=f[...,3:]; f=cv2.resize(f,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); h,w=f.shape[:2]; o=np.zeros((256,256,4),np.float32); y=(256-h)//2;x=(256-w)//2;o[y:y+h,x:x+w]=f; A=o[...,3:]; o[...,:3]=np.where(A>0,o[...,:3]/np.maximum(A,1e-4),0); return np.dstack([o[...,2::-1],o[...,3]])
F=np.zeros((1024,1024,4),np.float32); cel=[]
BG={'Bamboo':('#0f4a86','#062048','#5fe0ff'),'Fiberglass':('#0d5a7a','#06283e','#6ff0e4'),'Misty':('#33306e','#141038','#b98cff'),'Glacial':('#14649a','#0a2c56','#bdf6ff'),'Volcanic':('#4a2030','#1a0c1c','#ff8a3a'),'Abyssal':('#1c1c66','#08082c','#8a6aff')}
for k in VAR: im,a=comp(fundo(256,BG[k][0],BG[k][1],glow=BG[k][2]),'ic/Vara_%s.png'%k,.80); cel.append(rgba(im,a))
im,a=comp(fundo(256,'#1a6fb0','#0a2c5e',glow='#8ff0ff'),'ic/Bolsa.png',.76,-.01); cel.append(rgba(im,a)); im,a=comp(fundo(256,'#14539a','#081f4c',glow='#ffd98a'),'ic/Livro.png',.76); cel.append(rgba(im,a)); cel.append(solto('ic/Moeda.png'))
for n in('Worm','Shrimp','TropicalFruit','GlowLarva','Frozen','Ember','Abyssal'): cel.append(solto('ic/Bait_%s.png'%n,.90))
for i,c in enumerate(cel): y,x=divmod(i,4); F[y*256:y*256+256,x*256:x*256+256]=c
cv2.imwrite('/mnt/user-data/outputs/mdl/T_IconesHUD.png',(np.dstack([F[...,2::-1],F[...,3]])*255+.5).astype(np.uint8))
# icone da vara solto, 512, para TextureId da ferramenta
im,a=comp(fundo(512,*BG['Bamboo'][:2],glow=BG['Bamboo'][2]),'ic/Vara_Bamboo.png',.80); salva(im,a,'/mnt/user-data/outputs/mdl/T_VaraHotbar.png')
# ---- folha 2: simbolos brancos (4x4 de 128) ----
S=cr.ImageSurface(cr.FORMAT_ARGB32,512,512); c=cr.Context(S); c.set_line_cap(cr.LINE_CAP_ROUND); c.set_line_join(cr.LINE_JOIN_ROUND)
def cell(i): c.identity_matrix(); y,x=divmod(i,4); c.translate(x*128+64,y*128+64); c.scale(52,52); c.set_source_rgba(1,1,1,1); c.set_line_width(.17); c.new_path(); c.set_operator(cr.OPERATOR_OVER)
def poli(p): 
    c.move_to(*p[0]); [c.line_to(*q) for q in p[1:]]; c.close_path()
est=[(math.sin(k*pi/5)*(.95 if k%2==0 else .42),-math.cos(k*pi/5)*(.95 if k%2==0 else .42)+.05) for k in range(10)]
cell(0); poli(est); c.fill_preserve(); c.set_line_width(.12); c.stroke()
cell(1); poli([(x*.88,y*.88) for x,y in est]); c.stroke()
def esc(): c.move_to(0,-.92); c.curve_to(.3,-.7,.6,-.62,.82,-.62); c.curve_to(.86,.2,.5,.7,0,.95); c.curve_to(-.5,.7,-.86,.2,-.82,-.62); c.curve_to(-.6,-.62,-.3,-.7,0,-.92); c.close_path()
cell(2); esc(); c.fill(); c.set_operator(cr.OPERATOR_CLEAR); c.set_line_width(.2); c.move_to(-.34,.0); c.line_to(-.08,.28); c.line_to(.38,-.26); c.stroke()
cell(3); c.move_to(-.44,-.72); c.curve_to(-1.15,-.3,-1.05,.85,-.35,.9); c.line_to(.35,.9); c.curve_to(1.05,.85,1.15,-.3,.44,-.72); c.stroke(); c.move_to(-.58,-.74); c.line_to(.58,-.74); c.stroke(); c.move_to(-.38,.2); c.curve_to(-.1,-.12,.25,-.05,.42,.2); c.curve_to(.25,.45,-.1,.52,-.38,.2); c.move_to(-.34,.2); c.line_to(-.62,0); c.line_to(-.62,.4); c.close_path(); c.fill()
cell(4); c.set_line_width(.3); c.move_to(-.7,.05); c.line_to(-.2,.55); c.line_to(.75,-.5); c.stroke()
cell(5); c.set_line_width(.28); c.move_to(-.6,-.6); c.line_to(.6,.6); c.move_to(.6,-.6); c.line_to(-.6,.6); c.stroke()
cell(6); poli([(-.9,-.75),(.9,-.75),(.24,.1),(.24,.72),(-.24,.92),(-.24,.1)]); c.fill_preserve(); c.set_line_width(.1); c.stroke()
cell(7); 
for x,e in((-.42,1),(.42,-1)): c.move_to(x,-.75*e); c.line_to(x,.75*e); c.move_to(x-.34,.42*e); c.line_to(x,.78*e); c.line_to(x+.34,.42*e)
c.stroke()
cell(8); # cadeado
c.arc(0,-.28,.42,pi,2*pi); c.line_to(.42,.0); c.move_to(-.42,-.28); c.line_to(-.42,.0); c.stroke(); c.rectangle(-.68,-.1,1.36,1.0); c.fill(); c.set_operator(cr.OPERATOR_CLEAR); c.arc(0,.32,.15,0,2*pi); c.fill(); c.rectangle(-.06,.32,.12,.32); c.fill()
cell(9); # peso
c.arc(0,-.55,.24,0,2*pi); c.stroke(); poli([(-.52,-.22),(.52,-.22),(.86,.82),(-.86,.82)]); c.fill_preserve(); c.set_line_width(.12); c.stroke()
cell(10); # regua
c.save(); c.rotate(-pi/5); c.rectangle(-1,-.34,2,.68); c.set_line_width(.15); c.stroke(); 
for k in range(5): c.move_to(-.66+k*.33,-.32); c.line_to(-.66+k*.33,-.02 if k%2 else .08)
c.stroke(); c.restore()
cell(11); # relogio
c.arc(0,0,.82,0,2*pi); c.stroke(); c.move_to(0,-.46); c.line_to(0,.04); c.line_to(.34,.24); c.stroke()
cell(12); # pino
c.arc(0,-.25,.6,pi*.86,pi*2.14); c.line_to(0,.95); c.close_path(); c.fill(); c.set_operator(cr.OPERATOR_CLEAR); c.arc(0,-.25,.24,0,2*pi); c.fill()
cell(13); # sino/novo: exclamacao
c.set_line_width(.36); c.move_to(0,-.7); c.line_to(0,.18); c.stroke(); c.arc(0,.68,.2,0,2*pi); c.fill()
cell(14); # trofeu
c.move_to(-.5,-.85); c.line_to(.5,-.85); c.curve_to(.5,.0,.3,.25,0,.3); c.curve_to(-.3,.25,-.5,0,-.5,-.85); c.fill(); c.rectangle(-.09,.2,.18,.4); c.fill(); c.rectangle(-.42,.6,.84,.28); c.fill(); c.set_line_width(.13); c.move_to(.48,-.62); c.curve_to(.95,-.7,.9,-.05,.36,-.04); c.move_to(-.48,-.62); c.curve_to(-.95,-.7,-.9,-.05,-.36,-.04); c.stroke()
cell(15); # peixe
c.move_to(.88,0); c.curve_to(.5,-.62,-.2,-.6,-.45,-.05); c.line_to(-.92,-.5); c.line_to(-.8,0); c.line_to(-.92,.5); c.line_to(-.45,.05); c.curve_to(-.2,.6,.5,.62,.88,0); c.fill(); c.set_operator(cr.OPERATOR_CLEAR); c.arc(.45,-.12,.09,0,2*pi); c.fill()
S.write_to_png('/tmp/s.png'); m=cv2.imread('/tmp/s.png',-1); m[...,:3]=255; cv2.imwrite('/mnt/user-data/outputs/mdl/T_Simbolos.png',m)
# ---- pagina do livro: carta nautica 1024x576 ----
W,Hh=1024,576; y,x=np.mgrid[0:Hh,0:W].astype(np.float32); u,v=x/W,y/Hh; n=fbm(u*5.2+3,v*3.1+1,7,5); base=mix('#0c2f66','#061a40',np.clip(np.hypot(u-.5,(v-.45)*.8)*1.35,0,1)); base=base*(1+.07*(noise(u*180,v*100,3)-.5))[...,None]
q=n*11; d=np.abs(q-np.round(q))/ (np.hypot(*np.gradient(q))+1e-6); li=np.clip(1.1-d,0,1); forte=(np.round(q)%3==0); base=base+(H('#4fc4ea')-base)*(li*np.where(forte,.17,.08))[...,None]
terra=ss(.655,.665,n); base=base+(H('#c79a4a')-base)*(terra*.13)[...,None]
for k in range(1,12): base=base+(H('#8fd8f4')-base)*(np.clip(1-np.abs(x-W*k/12),0,1)*.06)[...,None]
for k in range(1,7): base=base+(H('#8fd8f4')-base)*(np.clip(1-np.abs(y-Hh*k/7),0,1)*.06)[...,None]
S=cr.ImageSurface(cr.FORMAT_ARGB32,W,Hh); c=cr.Context(S); c.translate(W*.86,Hh*.76); c.set_source_rgba(1,1,1,1); c.set_line_width(1.6)
for r_ in(66,74,104): c.new_path(); c.arc(0,0,r_,0,2*pi); c.stroke()
for k in range(72): a=k*pi/36; r1=74; r2=80 if k%6 else 90; c.move_to(math.cos(a)*r1,math.sin(a)*r1); c.line_to(math.cos(a)*r2,math.sin(a)*r2)
c.stroke()
for k in range(16):
    a=k*pi/8; l=[100,46,66,46][k%4]; w=9 if k%4==0 else 7
    p=(math.cos(a)*l,math.sin(a)*l); e=(math.cos(a+pi/8)*w*2,math.sin(a+pi/8)*w*2); g=(math.cos(a-pi/8)*w*2,math.sin(a-pi/8)*w*2); poli([(0,0),e,p]); c.fill(); c.set_line_width(1.3); poli([(0,0),g,p]); c.stroke()
S.write_to_png('/tmp/c.png'); m=cv2.imread('/tmp/c.png',-1)[...,3].astype(np.float32)/255; base=base+(H('#ffd98a')-base)*(m*.13)[...,None]
for k,(h,al) in enumerate(((.90,.10),(.945,.13))): w=h+.012*np.sin(u*46+k*2)+.004*np.sin(u*101); base=base+(H('#3ab4e4')-base)*(np.clip((v-w)*Hh/1.5,0,1)*al)[...,None]; base=base+(H('#a8ecff')-base)*(np.exp(-((v-w)*Hh/1.4)**2)*.22)[...,None]
cv2.imwrite('/mnt/user-data/outputs/mdl/T_CartaNautica.png',(np.clip(base,0,1)[...,::-1]*255).astype(np.uint8))
