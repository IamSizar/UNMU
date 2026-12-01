"""Compose 1320x2868 App Store marketing screenshots from raw captures."""
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont
R='/Users/zaidaqrawi/Documents/Projects/UNMU/docs/appstore/'
FONT=R+'../../assets/fonts/Medel.ttf'
W,H=1320,2868
TEAL=(0,183,183); INK=(15,27,45); MUTED=(74,85,103)
SHOTS=[
 ('stock','Know if a stock\nis halal','A clear Shariah grade, A to F'),
 ('discover','Screen stocks\nworldwide','US, GCC, MENA, Europe and Asia'),
 ('zakat','Zakat and\npurification, done','Calculators for Muslim investors'),
 ('guides','Learn how\nscreening works','Free guides from the UNMU team'),
 ('social','Follow verified\nexperts','Insights and communities in one place'),
 ('indexes','Track the\nmarkets','Indices and sentiment at a glance'),
]
def bg(i):
    top=(230,250,250) if i%2==0 else (235,244,255)
    img=Image.new('RGB',(W,H),top); d=ImageDraw.Draw(img)
    for y in range(H):
        t=y/H; c=tuple(int(top[k]*(1-t)+255*t) for k in range(3)); d.line([(0,y),(W,y)],fill=c)
    glow=Image.new('L',(W,H),0); ImageDraw.Draw(glow).ellipse((W-700,-300,W+300,700),fill=90)
    glow=glow.filter(ImageFilter.GaussianBlur(160))
    img=Image.composite(Image.new('RGB',(W,H),TEAL),img,glow.point(lambda v:v//2))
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
def compose(i,key,title,sub):
    img=bg(i).convert('RGBA'); d=ImageDraw.Draw(img)
    ft=ImageFont.truetype(FONT,124); fs=ImageFont.truetype(FONT,54)
    y=250
    for line in title.split('\n'):
        w=d.textlength(line,font=ft); d.text(((W-w)/2,y),line,font=ft,fill=INK); y+=146
    w=d.textlength(sub,font=fs); d.text(((W-w)/2,y+24),sub,font=fs,fill=MUTED)
    powered_by(img,95,ET_BLUE,40,MUTED)
    shot=Image.open(R+'raw/'+key+'.png').convert('RGBA')
    sw=int(W*0.80); sh=int(shot.height*sw/shot.width); shot=rounded(shot.resize((sw,sh),Image.LANCZOS),96)
    bez=24; frame=Image.new('RGBA',(sw+2*bez,sh+2*bez),(0,0,0,0))
    ImageDraw.Draw(frame).rounded_rectangle((0,0,sw+2*bez-1,sh+2*bez-1),96+bez,fill=(20,24,32,255))
    frame.alpha_composite(shot,(bez,bez))
    fx=(W-frame.width)//2; fy=y+150
    sh_=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(sh_).rounded_rectangle((fx+10,fy+40,fx+frame.width-10,fy+frame.height+40),120,fill=(15,27,45,70))
    img.alpha_composite(sh_.filter(ImageFilter.GaussianBlur(40)))
    img.alpha_composite(frame,(fx,fy))
    out=R+f'marketing/{i+1:02d}-{key}.png'
    img.convert('RGB').save(out,optimize=True); return out
import os; os.makedirs(R+'marketing',exist_ok=True)
for i,(k,t,s) in enumerate(SHOTS): print(compose(i,k,t,s))
