from PIL import Image,ImageDraw,ImageFilter,ImageChops,ImageEnhance
import numpy as np
import tempfile,os; P=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/'; S=os.environ.get('LOGO_DIR',tempfile.gettempdir())+'/'  # folder that holds head.png from logo.py; n=1024
y,x=np.mgrid[0:n,0:n].astype(float); cx,cy=512,500; r=np.hypot(x-cx,y-cy)/n; a=np.arctan2(y-cy,x-cx)
ray=(np.sin(a*14)>0).astype(float); ray=np.array(Image.fromarray((ray*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2)))/255.
base=np.array([150,16,30.])*(1-np.clip(r*1.45,0,1))[...,None]+np.array([44,4,14.])*np.clip(r*1.45,0,1)[...,None]
base=base*(1+.34*(ray*np.clip(1-r*.9,0,1))[...,None]); bg=Image.fromarray(np.clip(base,0,255).astype(np.uint8)).convert('RGBA')
def ring(R,w):
    m=np.clip((w/2-np.abs(np.hypot(x-cx,y-cy)-R))+.5,0,1); t=(np.hypot(x-cx,y-cy)-R)/w+.5; sh=.55+.45*np.cos((a+2.2)*2)*.6+.35*np.sin(np.clip(t,0,1)*np.pi)
    c=np.clip(np.array([246,186,62.])*sh[...,None],0,255); return Image.fromarray(np.dstack([c,m*255]).astype(np.uint8))
def disc(R):
    m=np.clip(R-np.hypot(x-cx,y-cy)+.5,0,1); g=np.clip((y-(cy-R))/(2*R),0,1)[...,None]; c=np.array([255,214,120.])*(1-g)+np.array([206,120,24.])*g
    # city skyline inside the golden sun
    rs=np.random.RandomState(5); sk=np.zeros((n,n)); X=140
    while X<900: w=rs.randint(34,70); h=rs.randint(90,300)*(1-.0011*abs(X-512)*.6); sk[int(760-h):900,X:X+w]=1; X+=w+rs.randint(2,10)
    return Image.fromarray(np.dstack([np.clip(c,0,255),m*255]).astype(np.uint8))
head=Image.open(S+'head.png').convert('RGBA'); rgb=ImageEnhance.Contrast(head.convert('RGB')).enhance(1.16); rgb=ImageEnhance.Brightness(rgb).enhance(1.12).filter(ImageFilter.UnsharpMask(2,70,2)); al=head.split()[3]; head=Image.merge('RGBA',(*rgb.split(),al)); bb=al.getbbox(); print(bb)
def fg(scale,ty):
    f=Image.new('RGBA',(n,n)); f.alpha_composite(disc(372)); f.alpha_composite(ring(385,40))
    h=head.crop(bb); k=scale*n/h.width; h=h.resize((int(h.width*k),int(h.height*k)),Image.LANCZOS); px=(n-h.width)//2; lay=Image.new('RGBA',(n,n)); lay.paste(h,(px,ty),h)
    # below the ring the suit is cut by the ring, the mane breaks out over its top
    m=np.array(lay.split()[3]).astype(float); keep=np.where(y<cy+40,1.,np.clip(372-np.hypot(x-cx,y-cy)+.5,0,1)); la=Image.fromarray((m*keep).astype(np.uint8)); lay.putalpha(la)
    sh=Image.new('RGBA',(n,n),(30,4,0,0)); sh.putalpha(la.filter(ImageFilter.GaussianBlur(16)).point(lambda v:int(v*.6))); sh2=np.array(sh); sh2[...,3]=(sh2[...,3]*np.clip(405-np.hypot(x-cx,y-cy),0,1)).astype(np.uint8); f.alpha_composite(Image.fromarray(sh2)); f.alpha_composite(lay)
    rg=np.array(ring(385,40)); rg[...,3]=(rg[...,3]*(y>cy+60)).astype(np.uint8); f.alpha_composite(Image.fromarray(rg)); return f
F=fg(.80,40); full=bg.copy(); full.alpha_composite(F); full.convert('RGB').save(S+'logo.png')
mask=Image.new('L',(n*2,n*2),0); ImageDraw.Draw(mask).rounded_rectangle((0,0,2*n-1,2*n-1),460,fill=255); mask=mask.resize((n,n),Image.LANCZOS); rd=full.copy(); rd.putalpha(mask)
import os; os.makedirs(P+'brand',exist_ok=True); full.convert('RGB').save(P+'brand/logo_1024.png'); rd.save(P+'brand/logo_round_1024.png'); rd.resize((192,192),Image.LANCZOS).save(P+'brand/icon_192.png'); full.convert('RGB').resize((512,512),Image.LANCZOS).save(P+'brand/icon_512.png'); rd.resize((256,256),Image.LANCZOS).save(P+'icon.png')
af=Image.new('RGBA',(n,n)); q=F.resize((int(n*.70),)*2,Image.LANCZOS); af.paste(q,(int(n*.15),int(n*.175))); af.resize((432,432),Image.LANCZOS).save(P+'brand/adaptive_fg.png'); bg.convert('RGB').resize((432,432),Image.LANCZOS).save(P+'brand/adaptive_bg.png')
sheet=Image.new('RGB',(1000,560),(235,235,235)); sheet.paste(rd.resize((512,512),Image.LANCZOS),(20,24),rd.resize((512,512),Image.LANCZOS)); 
c=bg.copy().resize((432,432)); fr=Image.open(P+'brand/adaptive_fg.png'); c.alpha_composite(fr); mm=Image.new('L',(432,432),0); ImageDraw.Draw(mm).ellipse((72,72,360,360),fill=255); c.putalpha(mm); sheet.paste(c,(560,-20),c)
for i,z in enumerate((96,72,48)): t=rd.resize((z,z),Image.LANCZOS); sheet.paste(t,(600+i*120,420),t)
sheet.save(S+'logosheet.jpg')