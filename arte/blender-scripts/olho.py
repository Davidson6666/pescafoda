import numpy as np, cv2
n=512
y,x=np.mgrid[0:n,0:n].astype(np.float32); u=(x-n/2)/(n/2); v=(y-n/2)/(n/2)
def ss(a,b,t): t=np.clip((t-a)/(b-a),0,1); return t*t*(3-2*t)
# amêndoa inclinada: canto interno (direita) baixo e afiado
a=np.deg2rad(16); p=u*np.cos(a)+v*np.sin(a); q=-u*np.sin(a)+v*np.cos(a)
w=.70; k=np.clip(1-(np.abs(p)/w)**1.7,0,1)
top=-.20*k; bot=.30*k**.85
d=np.minimum(q-top,bot-q)*n/2
m=ss(-1.5,3,d)*(np.abs(p)<w)
c=np.hypot(p*1.0,(q-.03)*1.0)
iris=1-ss(.0,.40,c)
slit=ss(.028,.050,np.abs(p)/np.maximum(.35,np.sqrt(np.clip(1-((q-.03)/.36)**2,0,1))) )
ang=np.arctan2(q-.03,p); ray=.82+.18*np.sin(ang*23+3*np.sin(ang*5))
L=(.38+.62*iris**.6)*ray*(.45+.55*ss(0,26,d))
L=np.clip(L*1.15,0,1)*slit+.02*(1-slit)
g=cv2.GaussianBlur((m*255).astype(np.uint8),(0,0),34).astype(np.float32)/255
fade=1-ss(.72,.98,np.maximum(abs(u),abs(v)))
al=np.maximum(m,g*.85*fade)
col=np.where(m>.0,L*m+(1-m),1.)
out=np.dstack([col*255]*3+[al*255]).clip(0,255).astype(np.uint8)
cv2.imwrite('/mnt/user-data/outputs/mdl/T_OlhoMitico.png',out)
bg=np.full((n,n,3),(90,20,5),np.float32); A=al[...,None]; t=np.array([255,235,90],np.float32)/255
cv2.imwrite('/root/v/olho.png',(bg*(1-A)+out[...,:3]*t*A).astype(np.uint8))
