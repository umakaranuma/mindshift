from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
import os, math
R='E:/fynux/mindshift/store/raw/'
O='E:/fynux/mindshift/store/play/'
F='C:/Windows/Fonts/'
BOLD=F+'segoeuib.ttf'; SEMI=F+'seguisb.ttf'; REG=F+'segoeui.ttf'
if not os.path.exists(SEMI): SEMI=BOLD
W,H=1080,1920

def font(p,s): return ImageFont.truetype(p,s)

def grad(size,c1,c2,angle=60):
    w,h=size
    a=math.radians(angle)
    g=Image.linear_gradient('L').rotate(0)  # 256x256 top->bottom
    # build diagonal gradient via numpy-free approach
    base=Image.new('RGB',(w,h))
    px=base.load()
    dx,dy=math.cos(a),math.sin(a)
    mx=abs(dx*w)+abs(dy*h)
    for y in range(h):
        for x in range(w):
            t=((x-w/2)*dx+(y-h/2)*dy)/mx+0.5
            t=min(1,max(0,t))
            px[x,y]=tuple(int(c1[i]+(c2[i]-c1[i])*t) for i in range(3))
    return base

def rr_mask(size,r,ss=3):
    w,h=size
    m=Image.new('L',(w*ss,h*ss),0)
    ImageDraw.Draw(m).rounded_rectangle((0,0,w*ss-1,h*ss-1),r*ss,fill=255)
    return m.resize((w,h),Image.LANCZOS)

def hexc(h): h=h.lstrip('#'); return tuple(int(h[i:i+2],16) for i in (0,2,4))

def blobs(img,seed):
    d=Image.new('RGBA',img.size,(0,0,0,0))
    dr=ImageDraw.Draw(d)
    cfg=[(900,260,420,30),(120,1350,360,22),(980,1250,240,18)]
    if seed%2: cfg=[(180,300,380,28),(1000,1500,420,22),(80,1100,200,16)]
    for x,y,r,a in cfg:
        dr.ellipse((x-r,y-r,x+r,y+r),fill=(255,255,255,a))
    d=d.filter(ImageFilter.GaussianBlur(6))
    img.alpha_composite(d)

def wrap(draw,text,fnt,maxw):
    out=[]
    for para in text.split('\n'):
        line=''
        for w in para.split(' '):
            t=(line+' '+w).strip()
            if draw.textlength(t,font=fnt)<=maxw: line=t
            else: out.append(line); line=w
        out.append(line)
    return out

def headline(img,title,sub,y=120,dark=False):
    d=ImageDraw.Draw(img)
    f=font(BOLD,98)
    lines=wrap(d,title,f,940)
    for l in lines:
        tw=d.textlength(l,font=f)
        d.text(((W-tw)/2,y),l,font=f,fill=(255,255,255,255))
        y+=112
    y+=28
    f2=font(REG,44)
    for l in wrap(d,sub,f2,860):
        tw=d.textlength(l,font=f2)
        d.text(((W-tw)/2,y),l,font=f2,fill=(255,255,255,225))
        y+=58
    return y

def phone(shot_path,width,fix_top=0,bezel=16,radius=78,shift=0,dim=False):
    s=Image.open(shot_path).convert('RGB')
    if shift:
        t=Image.new('RGB',s.size,(255,255,255)); t.paste(s,(0,shift)); s=t
        fix_top=max(fix_top,100+shift)
    if dim:
        st=Image.open(R+'today.png').convert('RGB').crop((0,0,1080,100)).point(lambda v:int(v*0.46))
        s.paste(st,(0,0))
    if fix_top:
        strip=Image.open(R+'today.png').convert('RGB').crop((0,0,1080,min(fix_top,100)))
        s.paste(strip,(0,0))
        if fix_top>100:
            ImageDraw.Draw(s).rectangle((0,100,1080,fix_top),fill=(255,255,255))
    sw=width-2*bezel
    sh=int(sw*s.height/s.width)
    s=s.resize((sw,sh),Image.LANCZOS)
    pw,ph=width,sh+2*bezel
    body=Image.new('RGBA',(pw,ph),(0,0,0,0))
    # frame
    fm=rr_mask((pw,ph),radius)
    frame=Image.new('RGBA',(pw,ph),(22,26,30,255))
    body.paste(frame,(0,0),fm)
    # subtle rim highlight
    rim=Image.new('RGBA',(pw,ph),(255,255,255,0))
    rd=ImageDraw.Draw(rim)
    inner=rr_mask((pw-6,ph-6),radius-3)
    ring=ImageChops.subtract(fm.crop((0,0,pw,ph)),Image.new('L',(pw,ph),0))
    # screen
    sm=rr_mask((sw,sh),radius-bezel)
    body.paste(s.convert('RGBA'),(bezel,bezel),sm)
    return body

def place_phone(canvas,ph,x,top,shadow=True):
    if shadow:
        sh=Image.new('RGBA',canvas.size,(0,0,0,0))
        a=Image.new('L',ph.size,0)
        a.paste(ph.getchannel('A').point(lambda v:int(v*0.55)),(0,0))
        layer=Image.new('RGBA',ph.size,(0,0,0,255)); layer.putalpha(a)
        sh.alpha_composite(layer,(x,top+26))
        sh=sh.filter(ImageFilter.GaussianBlur(34))
        canvas.alpha_composite(sh)
    canvas.alpha_composite(ph,(x,top))

def slide(n,c1,c2,title,sub,shot,fix=0,seed=0,extra=None,**kw):
    img=grad((W,H),hexc(c1),hexc(c2),70).convert('RGBA')
    blobs(img,seed)
    y=headline(img,title,sub)
    pw=800
    ph=phone(R+shot,pw,fix,**kw)
    top=max(y+50,470)
    place_phone(img,ph,(W-pw)//2,top)
    if extra: extra(img)
    img.convert('RGB').save(O+f'phone_{n:02d}.png',optimize=True)
    return top

def pill(img,text,cx,cy,fill=(255,255,255,235),color=(20,30,40),fsz=36,icon=True):
    d=ImageDraw.Draw(img)
    f=font(SEMI,fsz)
    tw=d.textlength(text,font=f)
    pad=34; ih=44 if icon else 0
    w=int(tw+2*pad+(ih+14 if icon else 0)); h=84
    x0=int(cx-w/2); y0=int(cy-h/2)
    m=rr_mask((w,h),h//2)
    layer=Image.new('RGBA',(w,h),fill)
    img.paste(layer,(x0,y0),m)
    d=ImageDraw.Draw(img)
    tx=x0+pad
    if icon:
        d.ellipse((tx,cy-ih/2,tx+ih,cy+ih/2),fill=(11,154,104,255))
        d.line((tx+11,cy+1,tx+19,cy+10,tx+34,cy-9),fill=(255,255,255,255),width=5,joint='curve')
        tx+=ih+14
    d.text((tx,cy-fsz*0.72),text,font=f,fill=color)

# ----------------------------------------------------------- 8 screenshots
slide(1,'#14C08F','#087A58','Scroll less.\nDo more.','Your focus score, habits and screen time in one calm place.','today.png',seed=0)
slide(2,'#0FA37F','#075E48','All your resolutions,\nin one place','Add, edit and check off goals. See every streak and your progress at a glance.','mgr_a.png',seed=1)
slide(3,'#7C5CF0','#4527B8','Create a goal\nin seconds','Pick a ready-made template or build your own: daily, weekdays or weekly.','editor_b.png',fix=215,seed=0)
# ---- overlay slide: generic feed behind the real floating pill + panel
def make_feed():
    W2,H2=1080,2400
    f=Image.new('RGB',(W2,H2),(244,245,249)); d=ImageDraw.Draw(f)
    d.rectangle((0,0,W2,230),fill=(255,255,255))
    d.rounded_rectangle((48,128,64+250,176),radius=24,fill=(226,230,238))
    d.ellipse((952,118,952+64,182),fill=(226,230,238))
    cols=[(255,214,196),(200,226,255),(214,240,214),(236,214,250)]
    y=250
    d.rectangle((0,y,W2,y+250),fill=(255,255,255))
    for i in range(5):
        x=48+i*196
        d.ellipse((x-4,y+26,x+140,y+170),outline=(190,150,255),width=6)
        d.ellipse((x+10,y+40,x+126,y+156),fill=cols[i%4])
        d.rounded_rectangle((x+14,y+190,x+120,y+208),radius=9,fill=(226,230,238))
    y=530
    for k in range(3):
        d.rectangle((0,y,W2,y+780),fill=(255,255,255))
        d.ellipse((48,y+36,48+84,y+120),fill=cols[(k+1)%4])
        d.rounded_rectangle((152,y+46,152+300,y+70),radius=12,fill=(226,230,238))
        d.rounded_rectangle((152,y+86,152+190,y+106),radius=10,fill=(238,240,245))
        d.rectangle((0,y+150,W2,y+630),fill=cols[k%4])
        for j in range(4): d.ellipse((60+j*190,y+190+(j%2)*90,60+j*190+260,y+190+(j%2)*90+260),fill=tuple(min(255,c+14) for c in cols[(k+j)%4]))
        for j,xx in enumerate((48,168,288)): d.ellipse((xx,y+660,xx+64,y+724),fill=(226,230,238))
        d.rounded_rectangle((820,y+674,820+210,y+710),radius=18,fill=(238,240,245))
        y+=800
    return f
feed=make_feed()
panel=Image.open(R+'overlay_panel.png').convert('RGBA')
pill=Image.open(R+'overlay_pill.png').convert('RGBA')
def drop(c,im,x,y,blur=22,alpha=110,dy=14):
    sh=Image.new('RGBA',c.size,(0,0,0,0))
    l=Image.new('RGBA',im.size,(0,0,0,255)); l.putalpha(im.getchannel('A').point(lambda v:int(v*alpha/255)))
    sh.alpha_composite(l,(x,y+dy)); c.alpha_composite(sh.filter(ImageFilter.GaussianBlur(blur)))
fc=feed.convert('RGBA')
px=(1080-pill.width)//2
drop(fc,pill,px,132); fc.alpha_composite(pill,(px,132))
drop(fc,panel,121,300,blur=30,alpha=140,dy=22); fc.alpha_composite(panel,(121,300))
fc.convert('RGB').save(R+'overlay_feed.png')
slide(4,'#EF5D7A','#B02348','Your score follows\nyou everywhere','A floating bubble shows your Brain Score and time left, on top of the apps you scroll.','overlay_feed.png',fix=100,seed=0)
slide(5,'#3F8CFF','#1D4ED8','Meet your\nBrain Score','A simple 0–100 guide to how scrolling affects your focus.','brain.png',seed=1,dim=True)
slide(6,'#12B5B0','#0A6C80','See where your\ntime goes','Daily, weekly, monthly and yearly screen time at a glance.','insights_a.png',fix=0,seed=0)
slide(7,'#F5A524','#C9620A','Build streaks\nthat last','Streak shields forgive a slip, so one bad day never erases your progress.','timeline.png',seed=0)

# slide 8: Pro (designed, no phone)
img=grad((W,H),hexc('#0E1416'),hexc('#16302B'),70).convert('RGBA')
blobs(img,1)
glow=Image.new('RGBA',(W,H),(0,0,0,0))
gd=ImageDraw.Draw(glow)
gd.ellipse((140,60,940,860),fill=(20,200,140,60))
img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(120)))
icon=Image.open('E:/fynux/mindshift/assets/icon/app_icon.png').convert('RGBA').resize((250,250),Image.LANCZOS)
m=rr_mask((250,250),58)
ic=Image.new('RGBA',(250,250),(0,0,0,0)); ic.paste(icon,(0,0),m)
img.alpha_composite(ic,((W-250)//2,150))
d=ImageDraw.Draw(img)
f=font(BOLD,100)
for i,l in enumerate(['Try Pro free','for 7 days']):
    tw=d.textlength(l,font=f); d.text(((W-tw)/2,450+i*114),l,font=f,fill=(255,255,255,255))
f2=font(REG,44)
t='Unlock everything. Cancel any time in Google Play.'
for i,l in enumerate(wrap(d,t,f2,820)):
    tw=d.textlength(l,font=f2); d.text(((W-tw)/2,700+i*58),l,font=f2,fill=(255,255,255,215))
items=['Unlimited resolutions','Full history: day, week, month, year','Habits vs scrolling trend charts','Live floating Brain Score bubble','Scroll counter for the apps you limit','Money and mobile-data savings']
card=Image.new('RGBA',(900,6*112+40),(255,255,255,0))
cm=rr_mask(card.size,56)
cl=Image.new('RGBA',card.size,(255,255,255,255))
img.paste(cl,(90,850),cm)
d=ImageDraw.Draw(img)
fi=font(SEMI,40)
for i,t in enumerate(items):
    cy=850+20+56+i*112
    d.ellipse((140,cy-24,188,cy+24),fill=(11,154,104,255))
    d.line((152,cy+1,162,cy+12,178,cy-10),fill=(255,255,255,255),width=6,joint='curve')
    d.text((216,cy-30),t,font=fi,fill=(14,22,32,255))
    if i<5: d.line((140,cy+56,950,cy+56),fill=(232,236,242,255),width=2)
# CTA
bw,bh=900,128
bm=rr_mask((bw,bh),64)
btn=grad((bw,bh),hexc('#16C48F'),hexc('#0B9A68'),0).convert('RGBA')
by=850+card.size[1]+60
img.paste(btn,(90,by),bm)
d=ImageDraw.Draw(img)
fb=font(BOLD,50); tx='Start 7-day free trial'
tw=d.textlength(tx,font=fb); d.text(((W-tw)/2,by+30),tx,font=fb,fill=(255,255,255,255))
img.convert('RGB').save(O+'phone_08.png',optimize=True)

# ------------------------------------------------------- feature graphic
FW,FH=1024,500
fg=grad((FW,FH),hexc('#14C08F'),hexc('#07503F'),25).convert('RGBA')
bl=Image.new('RGBA',(FW,FH),(0,0,0,0)); bd=ImageDraw.Draw(bl)
bd.ellipse((560,-200,1160,400),fill=(255,255,255,30)); bd.ellipse((-120,300,300,720),fill=(255,255,255,20))
fg.alpha_composite(bl.filter(ImageFilter.GaussianBlur(4)))
icon=Image.open('E:/fynux/mindshift/assets/icon/app_icon.png').convert('RGBA').resize((150,150),Image.LANCZOS)
im=rr_mask((150,150),36)
icc=Image.new('RGBA',(150,150),(0,0,0,0)); icc.paste(icon,(0,0),im)
sh=Image.new('RGBA',(FW,FH),(0,0,0,0)); sh.paste((0,0,0,110),(64,70,64+150,70+150),Image.new('L',(150,150),0))
fg.alpha_composite(icc,(64,70))
d=ImageDraw.Draw(fg)
d.text((64,246),'MindShift',font=font(BOLD,76),fill=(255,255,255,255))
d.text((66,338),'Scroll less. Do more.',font=font(SEMI,38),fill=(255,255,255,240))
d.text((66,392),'Habits · Floating score · Insights',font=font(REG,25),fill=(255,255,255,205))
def small(shot,w,fix=0):
    p=phone(R+shot,w,fix,bezel=9,radius=44); return p
p1=small('mgr_a.png',250).rotate(7,expand=True,resample=Image.BICUBIC)
p2raw=small('today.png',270)
p2=p2raw.rotate(-5,expand=True,resample=Image.BICUBIC)
def put(c,ph,x,y):
    sh=Image.new('RGBA',c.size,(0,0,0,0))
    a=ph.getchannel('A').point(lambda v:int(v*.5))
    l=Image.new('RGBA',ph.size,(0,0,0,255)); l.putalpha(a); sh.alpha_composite(l,(x,y+12))
    c.alpha_composite(sh.filter(ImageFilter.GaussianBlur(14))); c.alpha_composite(ph,(x,y))
put(fg,p1,560,70)
put(fg,p2,700,40)
_pl=Image.open(R+'overlay_pill.png').convert('RGBA'); _pl=_pl.resize((200,int(200*_pl.height/_pl.width)),Image.LANCZOS).rotate(-5,expand=True,resample=Image.BICUBIC)
import math
_t=math.radians(5)
_cx=700+p2.width/2; _cy=40+p2.height/2          # centre of the tilted phone
_hh=p2raw.height/2
_top=(_cx+_hh*math.sin(_t), _cy-_hh*math.cos(_t))  # top-centre of the phone
_d=44                                             # how far down the screen
_pc=(_top[0]-_d*math.sin(_t), _top[1]+_d*math.cos(_t))
put(fg,_pl,int(_pc[0]-_pl.width/2),int(_pc[1]-_pl.height/2))
fg.convert('RGB').save(O+'feature_graphic_1024x500.png',optimize=True)
print('done')
