"""Steam Deck menu icons in the same style as the others: the spell art (from Gethe/wow-ui-textures, ICONS/),
rounded white frame and a short label. Usage: python3 tools/make_spell_icons.py <ICONS dir> <out dir>
"""
import sys
from PIL import Image, ImageDraw, ImageFont
FONT="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
SRC=sys.argv[1]; OUT=sys.argv[2]
ICONS=[("yb_rebirth","Spell_Nature_Reincarnation.PNG","Rebirth"),
       ("yb_tranquility","Spell_Nature_Tranquility.PNG","Tranq."),
       ("yb_frenzied","Ability_BullRush.PNG","Frenzied"),
       ("yb_heal_me","SPELL_NATURE_HEALINGTOUCH.PNG","Heal me"),
       ("yb_poison","Spell_Nature_NullifyPoison_02.PNG","Poison"),
       ("yb_curse","Spell_Holy_RemoveCurse.PNG","Curse")]
S=4*128
for name,src,label in ICONS:
    ic=Image.open(f"{SRC}/{src}").convert("RGBA")
    w,h=ic.size; c=int(w*0.07)
    ic=ic.crop((c,c,w-c,h-c)).resize((S-2*18,S-2*18),Image.LANCZOS)
    im=Image.new("RGBA",(S,S),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.rounded_rectangle([0,0,S-1,S-1],radius=64,fill=(235,235,235,255))
    mask=Image.new("L",(S-36,S-36),0); ImageDraw.Draw(mask).rounded_rectangle([0,0,S-37,S-37],radius=48,fill=255)
    im.paste(ic,(18,18),mask)
    band=Image.new("RGBA",(S-36,110),(0,0,0,150)); bm=Image.new("L",band.size,0)
    ImageDraw.Draw(bm).rounded_rectangle([0,-60,band.size[0]-1,band.size[1]-1],radius=48,fill=255)
    im.paste(band,(18,S-18-110),Image.composite(band.getchannel("A"),Image.new("L",band.size,0),bm))
    size=96
    while True:
        f=ImageFont.truetype(FONT,size); bb=d.textbbox((0,0),label,font=f,stroke_width=8)
        if bb[2]-bb[0]<=S-60: break
        size-=4
    d=ImageDraw.Draw(im)
    tw,th=bb[2]-bb[0],bb[3]-bb[1]
    d.text(((S-tw)/2-bb[0], S-18-110+(110-th)/2-bb[1]),label,font=f,fill=(255,226,150,255),stroke_width=8,stroke_fill=(0,0,0,255))
    out=im.resize((128,128),Image.LANCZOS)
    out.save(f"{OUT}/{name}.png")
    out.resize((64,64),Image.LANCZOS).save(f"{OUT}/{name}.tga")
print("ok")
