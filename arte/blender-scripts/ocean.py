import json,glob,numpy as np,cv2,math
from skimage import measure
def load():
    P=[]
    for f in sorted(glob.glob('/tmp/claude-tool-results/*/toolu_01*.json')):
        t=json.load(open(f))[0]['text']
        if t.startswith('@@'): P.append((f,t.strip('@').split('|')))
    a=[p for f,p in P if 'MSMDZ' in f][0]; b=[p for f,p in P if 'AAa1D' in f][0]
    q=np.array([[ord(c)-48 for c in (x+y)] for x,y in zip(a,b)],np.float32)-37
    return np.sign(q)*(np.abs(q)/37)**2*60
X0,Z0=-960,-1152
if __name__=='__main__':
    h=load(); print(h.shape,h.min(),h.max())
    H,W=h.shape
    # bloco de textura: 4 quadrantes 1024x~563
    up=cv2.GaussianBlur(cv2.resize(h[:H-1,:W-1],(2048,1126),interpolation=cv2.INTER_CUBIC),(0,0),1.6)
    d=-up
    stops=[(-2,(150,240,220),.0),(0,(150,240,222),.25),(1.2,(110,236,214),.62),(4,(62,216,204),.72),(9,(34,186,200),.72),(18,(20,142,190),.66),(30,(14,98,168),.56),(46,(11,70,142),.50),(60,(10,48,112),.62)]
    xs=[s[0] for s in stops]; img=np.zeros((1126,2048,4),np.float32)
    for c in range(3): img[...,c]=np.interp(d,xs,[s[1][c] for s in stops])
    img[...,3]=np.interp(d,xs,[s[2]*255 for s in stops])
    rng=np.random.default_rng(3)
    def ns(s): return cv2.resize(rng.random((1126//s+2,2048//s+2)).astype(np.float32),(2048,1126),interpolation=cv2.INTER_CUBIC)
    n=ns(6)*.5+ns(14)*.5
    # manchas de recife e bancos claros na água rasa/média
    m=np.clip((n-.55)*4,0,1)*np.clip((d-3)/3,0,1)*np.clip((16-d)/6,0,1)
    for c,v in enumerate((16,128,140)): img[...,c]=img[...,c]*(1-.55*m)+v*.55*m
    n2=ns(90)*.6+ns(40)*.4; k=np.clip((n2-.5)*1.4,-.25,.25)*np.clip((d-24)/16,0,1)
    img[...,:3]*=(1+k)[...,None]
    img=np.clip(img,0,255).astype(np.uint8)
    for i in range(2):
        for j in range(2):
            t=img[j*563:(j+1)*563,i*1024:(i+1)*1024]; t=cv2.resize(t,(1024,1024),interpolation=cv2.INTER_LINEAR); cv2.imwrite(f'out/T_Oceano_{i}{j}.png',cv2.cvtColor(t,cv2.COLOR_RGBA2BGRA))
    # linhas de costa
    S=[]
    for c in measure.find_contours(cv2.GaussianBlur(h,(0,0),.8),-.45):
        P=np.stack([X0+c[:,1]*8,Z0+c[:,0]*8],1); L=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]
        if L[-1]<90: continue
        n=max(4,round(L[-1]/26)); s=np.linspace(0,L[-1],n+1); Q=np.stack([np.interp(s,L,P[:,0]),np.interp(s,L,P[:,1])],1); S.append(Q.round(1).tolist())
    print(len(S),sum(map(len,S))); json.dump(S,open('out/costa.json','w'))
    # sprites
    def save(n,a): cv2.imwrite('out/'+n,a)
    w,hh=512,128; yy,xx=np.mgrid[0:hh,0:w].astype(np.float32); th=xx/w*2*np.pi
    f=np.zeros((hh,w),np.float32)
    for r,(b,a,ph,tk) in enumerate([(34,9,0,15),(66,8,1.7,7),(92,7,3.1,4)]):
        l=b+a*np.sin(th*2+ph)+a*.5*np.sin(th*5+ph*2)+a*.35*np.sin(th*9+ph); f=np.maximum(f,np.clip(1-np.abs(yy-l)/(tk*(1+.4*np.sin(th*3+ph))),0,1)**.55*(1-.25*r))
    cells=np.ones_like(f)*9
    for p in range(70): cx,cy,r=rng.random()*w,rng.random()*hh,3+rng.random()*7; dx=np.abs(xx-cx);dx=np.minimum(dx,w-dx); cells=np.minimum(cells,np.hypot(dx,yy-cy)-r)
    f*=np.clip((cells+1.5)/3,0.15,1); f*=np.clip((hh-yy)/30,0,1)*np.clip(yy/6,0,1)
    o=np.full((hh,w,4),255,np.uint8);o[...,3]=(np.clip(f,0,1)*255);save('T_Espuma.png',o)
    s=256;yy,xx=np.mgrid[0:s,0:s].astype(np.float32);r=np.hypot(xx-127.5,yy-127.5)/128
    def spr(n,a): o=np.full((s,s,4),255,np.uint8);o[...,3]=np.clip(a,0,1)*255;save(n,o)
    spr('T_Anel.png',np.exp(-((r-.78)/.055)**2)+.45*np.exp(-((r-.52)/.05)**2)); spr('T_Brilho.png',np.clip(1-r,0,1)**2.2)
    a=np.zeros((s,s),np.float32)
    for p in range(26): cx,cy=128+rng.normal(0,34,2);rr=26+rng.random()*30;a=np.maximum(a,np.clip(1-np.hypot(xx-cx,yy-cy)/rr,0,1)**.6*(.6+.4*rng.random()))
    spr('T_Nevoa.png',cv2.GaussianBlur(a,(0,0),7)*np.clip((1-r)*4,0,1))
    sp=np.maximum(np.clip(1-np.abs(xx-127.5)/7*(1+r*2),0,1)*np.clip(1-r,0,1),np.clip(1-np.abs(yy-127.5)/7*(1+r*2),0,1)*np.clip(1-r,0,1))+np.clip(1-r*4,0,1); spr('T_Cintilar.png',sp)
