"""Sinnoh and Unova concepts (approved v11): coastlines traced from the official region art, places read off it.

    scripts/mapper/region_concept.py               draw the concept pictures (docs/concepts/regions/)
    scripts/mapper/region_concept.py export DIR    write the builder's input: <region>-concept.png and
                                                   <region>-layout.json (scripts/mapper/data/)

It needs a render of the whole map (PV_WORLD_PNG, from render.py) and the region art (PV_REGION_REFS:
ref-sinnoh-r2.png, Platinum's region art, and ref-unova-r2.png, Black and White's). The art is
Nintendo's and is not in the repo; the exported class maps and layouts are, so the build never needs
it. Coordinates in SINNOH and UNOVA are pixels of that art; 'scale' and 'at' place it in map tiles.
Writes nothing to the map.
"""
import os
import numpy as np, math
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage as nd
Image.MAX_IMAGE_PIXELS=None
WORLD=Image.open(os.environ.get('PV_WORLD_PNG','/tmp/world-all.png')).convert('RGB')
REFS=os.environ.get('PV_REGION_REFS','/tmp/concept')
OUT=os.environ.get('PV_CONCEPT_OUT','/tmp/concept')
SEA=np.array((64,164,223)); F=lambda s: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)

def trace(ref, add=(), erase=(), cloud_ok=True, pad=(0,0,0,0), rivers=(), islands=(), reshape=(), isles=()):
    a=np.array(Image.open(ref).convert('RGB')).astype(int); r,g,b=a[...,0],a[...,1],a[...,2]
    sea=(b>r+25)&(b>g+5); white=(r>185)&(g>185)&(b>185)
    # clouds (and snow) are white: give each white pixel what lies nearest it outside the white,
    # so clouds over the sea become sea and snowfields inside the land stay land
    cloud=nd.binary_opening(white|((r>150)&(g>150)&(b>170)&(np.abs(r-g)<30)),iterations=1)
    cloud=nd.binary_dilation(cloud,iterations=2)
    _,(iy,ix)=nd.distance_transform_edt(cloud,return_indices=True)
    land=np.where(cloud,~sea[iy,ix],~sea)
    h,w=land.shape; im=Image.fromarray((land*255).astype('uint8')); d=ImageDraw.Draw(im)
    for p in add: d.polygon(p,fill=255)
    for p in erase: d.polygon(p,fill=0)
    for clear,fill in reshape: d.polygon(clear,fill=0); d.polygon(fill,fill=255)
    for p in islands: d.ellipse(p,fill=255)
    land=np.array(im)>0
    T_,B_,L_,R_=pad; h0,w0=land.shape
    # the art is cut at its edges: carry the land on past them, bridge the cut rivers, then end it in a coast
    land=np.pad(land,((T_,B_),(L_,R_)),mode='edge'); h,w=land.shape
    inpad=np.ones_like(land); inpad[T_:T_+h0,L_:L_+w0]=False
    closed=nd.binary_closing(np.pad(land,30,mode='edge'),iterations=25)[30:-30,30:-30]
    land=np.where(inpad,closed,land)
    rim=Image.fromarray((land*255).astype('uint8')); rd=ImageDraw.Draw(rim)
    for x0,y0,x1,y1 in isles: rd.ellipse((x0+L_,y0+T_,x1+L_,y1+T_),fill=255)
    for line,wid in rivers: rd.line([(x+L_,y+T_) for x,y in line],fill=0,width=wid,joint='curve')
    land=np.array(rim)>0
    land=nd.binary_closing(np.pad(land,5,mode='edge'),iterations=3)[5:-5,5:-5]; land=nd.binary_opening(land,iterations=2)
    lab,n=nd.label(~land); sizes=nd.sum(np.ones_like(lab),lab,range(1,n+1))
    edge=set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]])))
    for i,s in enumerate(sizes,1):
        if s<1500 and i not in edge: land[lab==i]=True   # holes: snow, mountains, specks
    lab,n=nd.label(land); sizes=nd.sum(np.ones_like(lab),lab,range(1,n+1))
    for i,s in enumerate(sizes,1):
        if s<60: land[lab==i]=False
    yy,xx=np.mgrid[0:h,0:w]
    nz=np.array(Image.fromarray((np.random.default_rng(5).random((h//14+2,w//14+2))*255).astype('uint8')).resize((w,h),Image.BICUBIC),float)/255
    nz2=np.array(Image.fromarray((np.random.default_rng(6).random((h//5+2,w//5+2))*255).astype('uint8')).resize((w,h),Image.BICUBIC),float)/255
    for d_,p_ in [(yy,T_),(h-1-yy,B_),(xx,L_),(w-1-xx,R_)]:
        if p_: land&=d_>p_*(0.15+0.75*nz+0.25*nz2)
    land=nd.binary_opening(land,iterations=2)
    lab,n=nd.label(land); sz=sorted(nd.sum(land,lab,range(1,n+1)),reverse=True); print('landmasses',[int(x) for x in sz[:5]])
    return land

def build(R, out, title, scale_out):
    pad=R.get('pad',(0,0,0,0)); land_ref=trace(R['ref'],R.get('add',()),R.get('erase',()),True,pad,R.get('rivers',()),R.get('islands',()),R.get('reshape',()),R.get('isles',()))
    s=R['scale']; ox,oy=R['at']; h,w=land_ref.shape
    cx0,cy0,cx1,cy1=R['view']; size=(cx1-cx0,cy1-cy0)
    T=lambda x,y:(ox+x*s-cx0, oy+y*s-cy0)
    big=Image.fromarray((land_ref*255).astype('uint8')).resize((int(w*s),int(h*s)),Image.BILINEAR)
    canvas=Image.new('L',size,0); canvas.paste(big,(int(ox-pad[2]*s-cx0),int(oy-pad[0]*s-cy0)))
    n=np.array(Image.fromarray((np.random.default_rng(9).random((size[1]//20+2,size[0]//20+2))*255).astype('uint8')).resize(size,Image.BICUBIC),float)
    a=np.array(canvas.filter(ImageFilter.GaussianBlur(4)),float); land=(a+np.where((a>20)&(a<235),(n-128)*0.5,0))>128
    base=np.array(WORLD.crop((cx0,cy0,cx1,cy1))); void=base.sum(2)<30; base[void]=SEA
    existing=~void&~(np.abs(base.astype(int)-SEA).sum(2)<30)
    rng=np.random.default_rng(3); tex=rng.random(land.shape)[...,None]*16-8
    col=np.zeros(land.shape+(3,)); col[:]=(104,180,80)
    def mask(poly,blur=3):
        m=Image.new('L',size,0); ImageDraw.Draw(m).polygon([T(*p) for p in poly],fill=255)
        aa=np.array(m.filter(ImageFilter.GaussianBlur(blur*s)),float); return ((aa+np.where((aa>20)&(aa<235),(n-128)*0.5,0))>128)&land
    for p in R.get('snow',[]): m=mask(p); col[m]=(234,240,245)
    for p in R.get('forests',{}).values(): m=mask(p,2); col[m]=(46,112,54)
    for p in R.get('desert',{}).values(): m=mask(p,2); col[m]=(226,200,138)
    for p in R.get('marsh',{}).values(): m=mask(p,2); col[m]=(112,132,72)
    for nm,p in R.get('mountains',{}).items():
        m=mask(p,2); dd=nd.distance_transform_edt(m); k=np.clip(dd/max(dd.max()*0.7,1),0,1)[...,None]**1.3
        snowy=nm in R.get('snowy',()); top=np.array((240,244,248)) if snowy else np.array((120,104,92))
        foot=np.array((150,138,110)); col[m]=(foot*(1-k)+top*k)[m]
    col=np.clip(col+tex,0,255)
    for nm,(x,y,r) in R.get('lakes',{}).items():
        X,Y=T(x,y); yy,xx=np.ogrid[:size[1],:size[0]]; col[((xx-X)**2/(r*s*1.2)**2+(yy-Y)**2/(r*s)**2)<1]=SEA
    img=base.copy(); img[land]=col[land].astype('uint8'); img[existing]=base[existing]
    shore=nd.binary_dilation(land,iterations=3)&~land&~existing; img[shore]=(222,206,150)
    im=Image.fromarray(img); d=ImageDraw.Draw(im,'RGBA')
    if 'pokeball' in R:
        x,y,r=R['pokeball']; X,Y=T(x,y); rr=r*s
        d.ellipse((X-rr-5,Y-rr-5,X+rr+5,Y+rr+5),fill=(222,206,150,255))
        d.pieslice((X-rr,Y-rr,X+rr,Y+rr),180,360,fill=(205,55,50,255)); d.pieslice((X-rr,Y-rr,X+rr,Y+rr),0,180,fill=(240,240,236,255))
        d.rectangle((X-rr,Y-rr*0.09,X+rr,Y+rr*0.09),fill=(35,35,40,255))
        d.ellipse((X-rr*0.32,Y-rr*0.32,X+rr*0.32,Y+rr*0.32),fill=(35,35,40,255)); d.ellipse((X-rr*0.2,Y-rr*0.2,X+rr*0.2,Y+rr*0.2),fill=(250,250,250,255))
    towns=R['towns']; allp={**{k:v[:2] for k,v in R.get('anime_towns',{}).items()},**R.get('landmarks',{}),**R.get('anime_spots',{}),**{k:v[:2] for k,v in towns.items()}}
    P=lambda p:T(*allp[p]) if isinstance(p,str) else T(*p)
    for rt in R['routes']: d.line([P(p) for p in rt],fill=(196,150,90,255),width=7,joint='curve')
    for fr in R.get('ferries',[]):
        pts=[P(p) for p in fr]
        for (x0,y0),(x1,y1) in zip(pts,pts[1:]):
            L=max(1,int(np.hypot(x1-x0,y1-y0)//18))
            for i in range(0,L,2): d.line([(x0+(x1-x0)*i/L,y0+(y1-y0)*i/L),(x0+(x1-x0)*(i+1)/L,y0+(y1-y0)*(i+1)/L)],fill=(245,245,255,255),width=5)
    for b in R.get('bridges',[]): d.line([T(*p) for p in b],fill=(110,110,120,255),width=10)
    for nm,(x,y,sz) in towns.items():
        X,Y=T(x,y); d.rectangle((X-sz/2,Y-sz/2,X+sz/2,Y+sz/2),fill=(200,60,50,240),outline=(90,20,20,255),width=3)
    fb,fs=F(int(24/scale_out)),F(int(18/scale_out))
    for nm,(x,y) in R['landmarks'].items():
        X,Y=T(x,y); d.ellipse((X-7,Y-7,X+7,Y+7),fill=(250,210,60,255),outline=(60,40,0,255),width=2)
        d.text((X+10,Y-10),nm,font=fs,fill=(255,255,240),stroke_width=3,stroke_fill=(30,30,30))
    for nm,(x,y,sz) in R.get('anime_towns',{}).items():
        X,Y=T(x,y); d.rectangle((X-sz/2,Y-sz/2,X+sz/2,Y+sz/2),fill=(150,70,200,245),outline=(50,10,80,255),width=3)
        d.text((X+sz/2+6,Y-12),nm.replace(' City','').replace(' Town',''),font=F(int(20/scale_out)),fill=(240,215,255),stroke_width=4,stroke_fill=(40,0,60))
    for nm,(x,y) in R.get('anime_spots',{}).items():
        X,Y=T(x,y); d.ellipse((X-8,Y-8,X+8,Y+8),fill=(190,110,240,255),outline=(50,10,80,255),width=2)
        d.text((X+11,Y-10),nm,font=fs,fill=(240,215,255),stroke_width=3,stroke_fill=(40,0,60))
    for nm,(x,y,sz) in towns.items():
        X,Y=T(x,y); off=R.get('label_left',())
        lab=nm.replace(' City','').replace(' Town','')
        if nm in off: w_=d.textlength(lab,font=fb); d.text((X-sz/2-8-w_,Y-14),lab,font=fb,fill='white',stroke_width=4,stroke_fill='black')
        else: d.text((X+sz/2+6,Y-14),lab,font=fb,fill='white',stroke_width=4,stroke_fill='black')
    for nm,(x,y,r) in R.get('lakes',{}).items():
        X,Y=T(x,y); d.text((X-40,Y-r*s-24),nm,font=fs,fill='white',stroke_width=3,stroke_fill=(10,60,110))
    for nm,p in R.get('names',{}).items():
        X,Y=T(*p); d.text((X,Y),nm,font=fs,fill=(255,250,220),stroke_width=3,stroke_fill=(60,40,20))
    d.text((20,14),title,font=F(int(30/scale_out)),fill='white',stroke_width=5,stroke_fill='black')
    ys,xs=np.where(land); d.text((20,14+int(40/scale_out)),'land %d,%d - %d,%d tiles (%d x %d)'%(xs.min()+cx0,ys.min()+cy0,xs.max()+cx0,ys.max()+cy0,xs.max()-xs.min(),ys.max()-ys.min()),font=fs,fill='white',stroke_width=3,stroke_fill='black')
    if title:
        ly=im.height-150; d.rectangle((14,ly,560,im.height-14),fill=(0,0,0,150))
        d.rectangle((28,ly+16,48,ly+36),fill=(200,60,50)); d.text((60,ly+12),'Game town',font=fs,fill='white')
        d.ellipse((30,ly+48,46,ly+64),fill=(250,210,60)); d.text((60,ly+44),'Game landmark',font=fs,fill='white')
        d.rectangle((280,ly+16,300,ly+36),fill=(150,70,200)); d.text((312,ly+12),'Anime town',font=fs,fill='white')
        d.ellipse((282,ly+48,298,ly+64),fill=(190,110,240)); d.text((312,ly+44),'Anime place',font=fs,fill='white')
        for i in range(0,6,2): d.line([(28+i*8,ly+92),(28+(i+1)*8,ly+92)],fill='white',width=5)
        d.text((80,ly+80),'Boat / water route',font=fs,fill='white')
    im=im.resize((int(im.width*scale_out),int(im.height*scale_out)),Image.LANCZOS); im.save(out); print(out,im.size)

SINNOH=dict(ref=os.path.join(REFS,'ref-sinnoh-r2.png'), scale=1.89, at=(457,2427), view=(100,2250,2300,3742), pad=(30,55,55,10),
  add=[[(262,195),(268,110),(300,40),(330,6),(352,20),(378,42),(388,85),(410,130),(440,165),(470,205),(420,215),(330,215),(250,215)],
       [(510,30),(560,20),(600,40),(610,90),(600,120),(560,110),(515,90)],[(325,240),(385,240),(390,290),(330,290)]],
  erase=[[(392,60),(508,60),(508,232),(482,232),(468,208),(448,172),(415,135),(392,92)],[(600,0),(800,0),(800,95),(640,95),(615,60)],
         [(0,0),(250,0),(250,215),(0,215)],[(395,0),(505,0),(505,60),(450,60)]],
  reshape=[([(200,0),(508,0),(508,216),(200,216)],[(222,226),(228,210),(236,195),(244,180),(250,160),(256,140),(260,120),(264,95),(266,70),(270,50),(278,40),(290,30),(305,18),(318,10),(328,7),(336,12),(343,25),(350,40),(358,48),(368,45),(380,42),(378,58),(372,75),(378,88),(392,102),(405,118),(420,135),(435,155),(448,175),(458,190),(470,210),(482,234)])],
  rivers=[([(492,210),(518,238),(565,250)],11),([(598,262),(650,272),(708,266)],11)],
  snow=[[(200,0),(400,0),(400,95),(420,135),(405,140),(380,150),(330,160),(300,178),(304,226),(260,232),(205,238)]],
  mountains={'Mt. Coronet':[(332,552),(398,552),(395,470),(382,400),(372,335),(400,302),(455,296),(472,248),(464,202),(442,166),(412,140),(380,150),(330,160),(300,178),(304,230),(318,290),(330,335),(326,420)],
             'Stark Mountain':[(510,25),(590,18),(625,60),(615,110),(560,118),(515,95)],
             'Route 228 crags':[(598,160),(640,170),(650,228),(622,240),(600,205)],
             'Route 210 and 215 ranges':[(475,280),(540,268),(600,288),(612,340),(582,368),(520,362),(482,332)],
             'Victory Road':[(672,222),(705,215),(712,250),(690,262),(674,250)],
             'Route 222 hills':[(640,368),(700,362),(704,388),(652,394)],
             'Canalave hills':[(38,412),(85,395),(102,420),(70,437),(33,432)]},
  snowy=(),
  forests={'':[(515,125),(565,120),(575,165),(520,175)],'Eterna Forest':[(240,260),(290,255),(300,300),(285,330),(245,320)],'Route 210':[(400,280),(430,270),(440,320),(410,330)]},
  marsh={'Great Marsh':[(440,450),(480,445),(490,500),(445,505)]},
  lakes={'Lake Acuity':(330,70,15),'Lake Verity':(115,445,20),'Lake Valor':(590,390,16),'':(462,284,7)},
  towns={'Snowpoint City':(358,78,30),'Eterna City':(302,238,36),'Celestic Town':(418,240,22),'Floaroma Town':(212,322,26),
         'Jubilife City':(195,390,48),'Canalave City':(118,370,36),'Oreburgh City':(312,375,32),'Sandgem Town':(198,465,24),
         'Twinleaf Town':(150,505,22),'Hearthome City':(430,345,46),'Solaceon Town':(488,298,24),'Veilstone City':(595,295,40),
         'Pastoria City':(470,440,36),'Valor Lakefront':(585,428,20),'Sunyshore City':(718,410,40),'Pokemon League':(688,262,30),
         'Fight Area':(525,205,26),'Survival Area':(600,150,20),'Resort Area':(625,215,20)},
  label_left=('Canalave City','Twinleaf Town','Fight Area'),
  islands=[(100,295,125,318),(60,313,82,333)],
  routes=[['Twinleaf Town','Sandgem Town'],['Sandgem Town',(205,430),'Jubilife City'],['Jubilife City','Canalave City'],
          ['Jubilife City',(255,380),'Oreburgh City'],['Jubilife City',(205,355),'Floaroma Town'],['Floaroma Town',(255,290),'Eterna City'],
          ['Eterna City',(300,300),(305,340),'Oreburgh City'],['Oreburgh City',(360,370),'Hearthome City'],['Eterna City',(360,230),'Celestic Town'],
          ['Celestic Town',(460,260),'Solaceon Town'],['Hearthome City',(470,320),'Solaceon Town'],['Solaceon Town',(545,285),'Veilstone City'],
          ['Veilstone City',(580,360),'Valor Lakefront'],['Hearthome City',(450,395),'Pastoria City'],['Pastoria City',(515,435),'Valor Lakefront'],
          ['Valor Lakefront',(640,420),'Sunyshore City'],['Eterna City',(330,215),(322,150),(330,122),(350,105),'Snowpoint City'],
          ['Fight Area',(570,180),'Survival Area'],['Survival Area',(585,110),(565,80)],[(115,445),'Twinleaf Town']],
  landmarks={'Spear Pillar':(350,262),'Iron Island':(190,228),'Old Chateau':(272,270),'Valley Windworks':(242,312),'Fuego Ironworks':(182,286),
             'Lost Tower':(478,336),'Amity Square':(445,360),'Wayward Cave':(300,320),'Trophy Garden':(520,400),'Snowpoint Temple':(380,40),
             'Solaceon Ruins':(505,280),'Victory Road':(675,235),'Fullmoon Island':(112,306),'Newmoon Island':(70,323),'Sendoff Spring':(540,352),'Turnback Cave':(528,334),
             'Oreburgh Mine':(325,404),'Oreburgh Gate':(240,410),'Ravaged Path':(196,348),'Pokemon Mansion':(452,408),
             'Ruin Maniac Cave':(572,322),'Vista Lighthouse':(732,398),'Pal Park':(190,575)},
  ferries=[['Canalave City',(150,300),'Iron Island'],['Canalave City',(112,330),'Fullmoon Island'],['Sandgem Town',(200,520),'Pal Park'],
           ['Snowpoint City',(400,58),(478,110),(500,180),'Fight Area'],['Fight Area',(575,240),'Resort Area'],['Sunyshore City',(712,340),'Pokemon League']],
  isles=[(160,558,222,592),(648,262,772,338),(778,330,808,358)],
  anime_towns={'Alamos Town':(258,364,22)},
  anime_spots={'Lily of the Valley Stadium':(712,318)},
  names={'Lily of the Valley Island':(652,344),'Mt. Coronet':(318,440),'Great Marsh':(430,505),'Eterna Forest':(236,246),'Stark Mountain':(545,70),'Battle Zone':(545,125)})

UNOVA=dict(ref=os.path.join(REFS,'ref-unova-r2.png'), scale=1.52, at=(132,118), view=(0,0,1750,1000), pad=(55,35,60,50),
  add=[[(90,120),(170,90),(240,150),(275,165),(240,230),(200,250),(180,300),(150,320),(110,300),(60,250),(70,170)],
       [(530,240),(600,145),(660,145),(720,175),(710,230),(640,250)],[(310,300),(540,300),(540,360),(500,400),(330,400),(310,360)]],
  erase=[[(120,492),(330,492),(330,535),(120,535)],[(0,462),(135,462),(150,535),(0,535)]],
  rivers=[([(262,-70),(268,-30),(272,0),(282,60),(296,120),(300,180),(298,240),(305,290),(320,310)],16),
          ([(425,-70),(432,-30),(440,0),(452,60),(478,110),(505,160),(515,220),(522,280),(545,310),(565,335)],15)],
  islands=[(262,472,290,496),(205,436,240,456),(600,465,630,490)],
  mountains={'Twist Mountain':[(72,120),(150,88),(200,100),(205,140),(150,150),(95,150)],
             'Chargestone and Twist peaks':[(100,150),(150,110),(200,110),(275,165),(250,215),(205,240),(150,235),(110,210)],
             'Mistralton ridge':[(15,215),(90,208),(150,245),(215,312),(195,328),(120,305),(40,292),(10,262)],
             'Reversal Mountain':[(525,240),(598,145),(660,142),(722,172),(712,232),(640,250)],
             'Victory Road':[(438,0),(525,0),(518,52),(448,52)]},
  snowy=('Chargestone and Twist peaks','Reversal Mountain','Mistralton ridge'),
  desert={'Desert Resort':[(312,300),(540,300),(540,360),(505,395),(330,395),(312,360)]},
  forests={'Entree Forest ring':[(310,190),(350,150),(410,140),(480,150),(515,200),(505,270),(450,300),(370,300),(315,260)],
           'Pinwheel Forest':[(555,360),(600,355),(605,405),(560,410)],'White Forest':[(560,250),(610,250),(610,285),(560,285)]},
  lakes={'':(410,215,38)},
  pokeball=(410,215,19),
  towns={'Castelia City':(410,430,80),'Nimbasa City':(410,278,50),'Driftveil City':(232,300,44),'Mistralton City':(72,200,32),
         'Icirrus City':(232,90,32),'Opelucid City':(385,118,38),'Pokemon League':(470,32,32),'Lacunosa Town':(645,118,24),
         'Undella Town':(690,215,26),'Black City':(585,268,36),'Nacrene City':(620,345,34),'Striaton City':(718,318,32),
         'Accumula Town':(715,372,24),'Nuvema Town':(740,490,22),'Aspertia City':(70,400,36),'Floccesy Town':(105,335,22),
         'Virbank City':(180,430,32),'Humilau City':(770,128,28),'Lentimas Town':(660,250,20)},
  label_left=('Driftveil City','Accumula Town','Striaton City','Nuvema Town'),
  routes=[['Nuvema Town',(735,430),'Accumula Town'],['Accumula Town','Striaton City'],['Striaton City',(670,330),'Nacrene City'],
          ['Nacrene City',(575,385),(520,400),'Castelia City'],['Castelia City','Nimbasa City'],['Nimbasa City',(300,280),'Driftveil City'],
          ['Driftveil City',(150,240),'Mistralton City'],['Mistralton City',(120,140),'Icirrus City'],['Icirrus City',(310,115),'Opelucid City'],
          ['Opelucid City',(430,70),'Pokemon League'],['Opelucid City',(480,115),(560,110),'Lacunosa Town'],['Lacunosa Town',(700,170),'Undella Town'],
          ['Undella Town',(640,250),'Black City'],['Black City',(530,280),'Nimbasa City'],['Humilau City',(740,110),'Giant Chasm'],
          ['Aspertia City','Floccesy Town'],['Floccesy Town',(150,390),'Virbank City'],['Virbank City',(290,440),'Castelia City'],['Undella Town',(672,236),'Lentimas Town'],['Icirrus City','Moor of Icirrus'],['Opelucid City',(372,85),'Village of Dragons']],
  ferries=[['Virbank City',(300,470),'Castelia City'],['Castelia City',(320,470),'Liberty Garden'],['Undella Town',(745,180),'Humilau City'],['Undella Town',(745,250),'P2 Laboratory'],['Driftveil City',(245,350),'Milos Island']],
  isles=[(232,362,252,380),(256,378,272,396),(226,392,244,410),(758,256,792,282)],
  anime_towns={'Village of Dragons':(362,58,16)},
  anime_spots={'White Ruins':(165,54),'Milos Island':(250,384)},
  bridges=[[(438,52),(462,44)],[(515,400),(560,375)],[(270,282),(320,282)],[(465,115),(500,115)],[(300,115),(325,115)],[(500,275),(545,275)]],
  landmarks={'Skyarrow Bridge':(535,392),'Driftveil Drawbridge':(290,272),'Relic Castle':(380,330),'Chargestone Cave':(135,230),
             'Celestial Tower':(70,155),'Dragonspiral Tower':(222,38),'Anville Town':(85,78),'Moor of Icirrus':(262,128),'Lostlorn Forest':(470,262),'Abundant Shrine':(615,228),'Wellspring Cave':(655,330),'P2 Laboratory':(775,268),'World Tournament':(215,350),'Giant Chasm':(712,98),'Village Bridge':(482,105),
             'Tubeline Bridge':(312,105),'Marvelous Bridge':(515,288),'Entralink':(372,180),'Liberty Garden':(275,482),'Dreamyard':(700,300),
             'Join Avenue':(410,310),'Pokestar Studios':(215,455),'Seaside Cave':(742,176)},
  names={'Secret island':(432,236),'Desert Resort':(360,368),'Twist Mountain':(110,132),'Mistralton ridge':(60,270),'Reversal Mountain':(600,175),'Pinwheel Forest':(560,412)})

CLASSES=['sea','land','snow','forest','desert','marsh','mountain','snowy mountain','lake']
def export(R, name, outdir):
    """The concept as the builder's input: a class map (1 px = 1 tile) and a JSON of places in tiles."""
    import json
    pad=R.get('pad',(0,0,0,0)); land_ref=trace(R['ref'],R.get('add',()),R.get('erase',()),True,pad,R.get('rivers',()),R.get('islands',()),R.get('reshape',()),R.get('isles',()))
    s=R['scale']; ox,oy=R['at']; h,w=land_ref.shape
    cx0,cy0,cx1,cy1=R['view']; size=(cx1-cx0,cy1-cy0)
    T=lambda x,y:(ox+x*s-cx0, oy+y*s-cy0)
    big=Image.fromarray((land_ref*255).astype('uint8')).resize((int(w*s),int(h*s)),Image.BILINEAR)
    canvas=Image.new('L',size,0); canvas.paste(big,(int(ox-pad[2]*s-cx0),int(oy-pad[0]*s-cy0)))
    n=np.array(Image.fromarray((np.random.default_rng(9).random((size[1]//20+2,size[0]//20+2))*255).astype('uint8')).resize(size,Image.BICUBIC),float)
    a=np.array(canvas.filter(ImageFilter.GaussianBlur(4)),float); land=(a+np.where((a>20)&(a<235),(n-128)*0.5,0))>128
    base=np.array(WORLD.crop((cx0,cy0,cx1,cy1))); void=base.sum(2)<30
    existing=~void&~(np.abs(base.astype(int)-SEA).sum(2)<30)
    land&=~nd.binary_dilation(existing,iterations=40)
    cls=np.where(land,1,0).astype('uint8')
    def mask(poly,blur=3):
        m=Image.new('L',size,0); ImageDraw.Draw(m).polygon([T(*p) for p in poly],fill=255)
        aa=np.array(m.filter(ImageFilter.GaussianBlur(blur*s)),float); return ((aa+np.where((aa>20)&(aa<235),(n-128)*0.5,0))>128)&land
    for p in R.get('snow',[]): cls[mask(p)]=2
    for p in R.get('forests',{}).values(): cls[mask(p,2)]=3
    for p in R.get('desert',{}).values(): cls[mask(p,2)]=4
    for p in R.get('marsh',{}).values(): cls[mask(p,2)]=5
    for nm,p in R.get('mountains',{}).items(): cls[mask(p,2)]=7 if nm in R.get('snowy',()) else 6
    yy,xx=np.ogrid[:size[1],:size[0]]
    for nm,(x,y,r) in R.get('lakes',{}).items():
        X,Y=T(x,y); cls[(((xx-X)**2/(r*s*1.2)**2+(yy-Y)**2/(r*s)**2)<1)&land]=8
    Image.fromarray(cls).save(f'{outdir}/{name}-concept.png')
    P=lambda p:[round(v) for v in (T(*p[:2])[0]+cx0,T(*p[:2])[1]+cy0)]
    towns={k:P(v)+[round(v[2]*s)] for k,v in R['towns'].items()}
    anime={k:P(v)+[round(v[2]*s)] for k,v in R.get('anime_towns',{}).items()}
    spots={**R['landmarks'],**R.get('anime_spots',{})}
    allp={**{k:v[:2] for k,v in R.get('anime_towns',{}).items()},**spots,**{k:v[:2] for k,v in R['towns'].items()}}
    Q=lambda p:p if isinstance(p,str) else P(p)
    out={'box':[cx0,cy0,cx1,cy1],'classes':CLASSES,'towns':towns,'anime_towns':anime,
         'landmarks':{k:P(v) for k,v in R['landmarks'].items()},'anime_places':{k:P(v) for k,v in R.get('anime_spots',{}).items()},
         'routes':[[Q(p) for p in rt] for rt in R['routes']],'boats':[[Q(p) for p in rt] for rt in R.get('ferries',[])],
         'bridges':[[P(p) for p in b] for b in R.get('bridges',[])],
         'lakes':{(k or 'lake %d'%i):P(v)+[round(v[2]*s)] for i,(k,v) in enumerate(R.get('lakes',{}).items())},
         'names':{k:P(v) for k,v in R.get('names',{}).items()}}
    if 'pokeball' in R: x,y,r=R['pokeball']; out['secret_island']=P((x,y))+[round(r*s)]
    json.dump(out,open(f'{outdir}/{name}-layout.json','w'),indent=1)
    print(name,'land',int((cls>0).sum()),'box',out['box'])

if __name__=='__main__':
    import sys
    if len(sys.argv)>1 and sys.argv[1]=='export':
        export(SINNOH,'sinnoh',sys.argv[2]); export(UNOVA,'unova',sys.argv[2])
    else:
        build(SINNOH,os.path.join(OUT,'sinnoh-concept.png'),'Sinnoh concept (picture only, not on the map)',0.9)
        build(UNOVA,os.path.join(OUT,'unova-concept.png'),'Unova concept (picture only, not on the map)',0.9)
