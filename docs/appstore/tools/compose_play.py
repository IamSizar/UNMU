"""Google Play assets: 1080x2160 phone screenshots, 1024x500 feature graphic, 512 icon.
Uses the live captures in docs/appstore/raw with the iOS status bar cropped off."""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont
R='/Users/zaidaqrawi/Documents/Projects/UNMU/docs/appstore/'
A=R+'../../assets/'
FONT=A+'fonts/Medel.ttf'
OUT=R+'play/'; os.makedirs(OUT,exist_ok=True)
TEAL=(0,183,183); INK=(15,27,45); MUTED=(74,85,103)
SHOTS=[('stock','Know if a stock\nis halal','A clear Shariah grade, A to F'),
 ('discover','Screen stocks\nworldwide','US, GCC, MENA, Europe and Asia'),
 ('zakat','Zakat and\npurification, done','Calculators for Muslim investors'),
 ('guides','Learn how\nscreening works','Free guides from the UNMU team'),
 ('social','Follow verified\nexperts','Insights and communities in one place'),
 ('indexes','Track the\nmarkets','Indices and sentiment at a glance')]
STATUS_BAR_PX=190  # iPhone status bar + notch area in a 1320x2868 capture
def gradient(w,h,top):
    img=Image.new('RGB',(w,h)); d=ImageDraw.Draw(img)
    for y in range(h):
        t=y/h; d.line([(0,y),(w,y)],fill=tuple(int(top[k]*(1-t)+255*t) for k in range(3)))
    return img
ET_BLUE='/Users/zaidaqrawi/Documents/Projects/UNMU/docs/appstore/brand/easytech-logo-blue.png'
ET_WHITE='/Users/zaidaqrawi/Documents/Projects/UNMU/docs/appstore/brand/easytech-logo-white.png'
def powered_by(img, y, logo_path, size, color, cx=None):
    """Draw 'Powered by <Easy Technology logo>' centred at cx (default middle) on row y."""
    d=ImageDraw.Draw(img); f=ImageFont.truetype(FONT,size)
    logo=Image.open(logo_path).convert('RGBA'); lh=int(size*1.9)
    logo=logo.resize((int(logo.width*lh/logo.height),lh),Image.LANCZOS)
    label='Powered by'; tw=d.textlength(label,font=f); gap=int(size*0.5)
    total=tw+gap+logo.width; x=(img.width-total)/2 if cx is None else cx-total/2
    d.text((x,y+(lh-size)/2-size*0.12),label,font=f,fill=color)
    img.alpha_composite(logo,(int(x+tw+gap),int(y)))
def rounded(im,r):
    m=Image.new('L',im.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,*im.size),r,fill=255); im.putalpha(m); return im
def screenshot(i,key,title,sub,W=1080,H=2160):
    img=gradient(W,H,(230,250,250) if i%2==0 else (235,244,255)).convert('RGBA'); d=ImageDraw.Draw(img)
    ft=ImageFont.truetype(FONT,92); fs=ImageFont.truetype(FONT,40); y=170
    for line in title.split('\n'):
        w=d.textlength(line,font=ft); d.text(((W-w)/2,y),line,font=ft,fill=INK); y+=108
    w=d.textlength(sub,font=fs); d.text(((W-w)/2,y+16),sub,font=fs,fill=MUTED)
    powered_by(img,62,ET_BLUE,30,MUTED)
    shot=Image.open(R+'raw/'+key+'.png').convert('RGBA')
    shot=shot.crop((0,STATUS_BAR_PX,shot.width,shot.height))
    sw=int(W*0.80); sh=int(shot.height*sw/shot.width); shot=rounded(shot.resize((sw,sh),Image.LANCZOS),56)
    bez=18; frame=Image.new('RGBA',(sw+2*bez,sh+2*bez),(0,0,0,0))
    ImageDraw.Draw(frame).rounded_rectangle((0,0,frame.width-1,frame.height-1),56+bez,fill=(24,28,36,255))
    frame.alpha_composite(shot,(bez,bez)); fx=(W-frame.width)//2; fy=y+110
    sh_=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(sh_).rounded_rectangle((fx+8,fy+30,fx+frame.width-8,fy+frame.height+30),80,fill=(15,27,45,70))
    img.alpha_composite(sh_.filter(ImageFilter.GaussianBlur(30))); img.alpha_composite(frame,(fx,fy))
    p=OUT+f'phone-{i+1:02d}-{key}.png'; img.convert('RGB').save(p,optimize=True); return p
def feature():
    W,H=1024,500; img=gradient(W,H,(0,150,150)).convert('RGBA')
    img=Image.new('RGBA',(W,H),(0,0,0,0)); base=Image.new('RGB',(W,H)); d=ImageDraw.Draw(base)
    for x in range(W):
        t=x/W; d.line([(x,0),(x,H)],fill=(int(0*(1-t)+15*t),int(183*(1-t)+27*t),int(183*(1-t)+45*t)))
    img=base.convert('RGBA'); d=ImageDraw.Draw(img)
    icon=Image.open(A+'branding/unmu_icon_ios.png').convert('RGBA').resize((200,200),Image.LANCZOS)
    img.alpha_composite(rounded(icon,44),(70,150))
    ft=ImageFont.truetype(FONT,70); fs=ImageFont.truetype(FONT,34)
    d.text((310,170),'Halal investing,',font=ft,fill=(255,255,255)); d.text((310,250),'made clear',font=ft,fill=(255,255,255))
    d.text((312,345),'Shariah grades  ·  Zakat  ·  Purification',font=fs,fill=(220,245,245))
    powered_by(img,420,ET_WHITE,22,(220,245,245),cx=W-170)
    p=OUT+'feature-graphic-1024x500.png'; img.convert('RGB').save(p,optimize=True); return p
def icon():
    p=OUT+'icon-512.png'; Image.open(A+'branding/unmu_icon_ios.png').convert('RGB').resize((512,512),Image.LANCZOS).save(p); return p
for i,(k,t,s) in enumerate(SHOTS): print(screenshot(i,k,t,s))
print(feature()); print(icon())
