#!/usr/bin/env python3
"""Chip art: the Vorctis Digital logo on Metal4 in the free lower-right corner of the tile.

    python3 gen_art.py art/vorctis_logo.png     # logo PNG: light outline strokes on a dark background

Writes ART_vorctis.mag (Metal4 rectangles, origin = tile origin), adds `use ART_vorctis xart` to
tt_um_singulardroid_davis.mag (again after `make gen`, which rewrites the top cell), and merges the same cell
into ../../gds/tt_um_singulardroid_davis.gds (run again after `make update_gds`). Running it twice changes nothing.

Placement: x 268.6..344.6, y 62.5..81.5 um is empty on every layer and lies above the lowest Metal5 power stripe
(ends at y 62.05), so the art is not hidden by the Tiny Tapeout grid. The art is floating metal, connected to nothing.
Rules (gf180mcu Metal4): width and space >= 0.28 um (euclidean), area >= 0.1444 um2, 5 nm grid. "Vorctis" is the
outlined word with a 0.30 um line (solid where a stroke is too narrow for two lines and a gap); "DIGITAL" is
enlarged x1.2 and letter-spaced so its strokes and gaps clear the rules. The script checks all of this.
"""
import os, sys, re, numpy as np, klayout.db as db
from PIL import Image
from scipy import ndimage as nd
from scipy.optimize import brentq
HERE=os.path.dirname(os.path.abspath(__file__))
SRC=sys.argv[1] if len(sys.argv)>1 else os.path.join(HERE,'art','vorctis_logo.png')
TOP='tt_um_singulardroid_davis'
GDS=os.path.join(HERE,'..','..','gds',TOP+'.gds')
BOX=(268.6,62.5,344.6,81.5)   # empty on every layer (>= 0.95 um clear), above the Metal5 stripe, 2 um inside the tile edge
WMAX=75.0                     # art width, um
LINE=0.30                     # Metal4 outline width, um (rule: >= 0.28)
DSCALE=1.2                    # "DIGITAL" slightly enlarged vs. the source
TRACK=0.35                    # extra space between the DIGITAL letters, um (the source kerns T-A to ~0.2 um)
q=0.025                       # raster step, um (on the 0.005 um manufacturing grid)
a=np.array(Image.open(SRC).convert('RGB')).astype(int); S=a.max(2)>90
lab,n=nd.label(S,structure=np.ones((3,3)))
objs=nd.find_objects(lab)
# split: "DIGITAL" = small components right of the big letters, the rest = "Vorctis"
big=[i+1 for i,o in enumerate(objs) if (o[0].stop-o[0].start)>100 or o[1].start<1960]
Sv=np.isin(lab,big); Sd=S&~Sv
# glyph bodies of the outlined word: even-odd fill of every outline ring
body=np.zeros_like(S)
for i in big:
    o=objs[i-1]; m=lab[o]==i
    body[o]^=nd.binary_fill_holes(m)
Sv2=Sv
G=body|Sv2
ysv,xsv=np.nonzero(Sv); ysd,xsd=np.nonzero(Sd)
vx0,vx1,vy0,vy1=xsv.min(),xsv.max()+1,ysv.min(),ysv.max()+1
dx0,dx1,dy0,dy1=xsd.min(),xsd.max()+1,ysd.min(),ysd.max()+1
dl=sorted([i+1 for i,o in enumerate(objs) if i+1 not in big],key=lambda i:objs[i-1][1].start)
# solve s so that Vorctis + DIGITAL (with tracking) spans WMAX
span=lambda s:max((vx1-vx0)*s,(dx0-vx0)*s+(dx1-dx0)*s*DSCALE+TRACK*(len(dl)-1))
s=brentq(lambda s:span(s)-WMAX,1e-4,1.0); tot_px=span(s)/s                                 # um per source pixel
Wg=int(round((BOX[2]-BOX[0])/q)); Hg=int(round((BOX[3]-BOX[1])/q))
out=np.zeros((Hg,Wg),bool)
art_h=max(vy1,dy0+(dy1-dy0)*DSCALE)-vy0
ox=((BOX[2]-BOX[0])-tot_px*s)/2; oy=((BOX[3]-BOX[1])-art_h*s)/2   # um offsets inside the box (from top-left)
def place(mask,x0,y0,sc):          # resample a source mask into the target raster at scale sc (um/px)
    sub=mask[y0:,x0:]; ys,xs=np.nonzero(sub); hh,ww=ys.max()+1,xs.max()+1; sub=sub[:hh,:ww]
    tw,th=int(round(ww*sc/q)),int(round(hh*sc/q))
    im=Image.fromarray((sub*255).astype('uint8')).resize((tw,th),Image.BOX)
    return np.array(im)>=128,tw,th
# outlined "Vorctis"
gv,tw,th=place(G,vx0,vy0,s); X=int(round(ox/q)); Y=int(round(oy/q))
body_t=np.zeros_like(out); body_t[Y:Y+th,X:X+tw]=gv
# "DIGITAL", enlarged, strokes thickened (source strokes ~0.2 um at this scale -> ~0.38 um)
dmask=np.zeros_like(out)
for j,i in enumerate(dl):
    o=objs[i-1]; m=np.zeros_like(S); m[o]=lab[o]==i
    g,w_,h_=place(m,o[1].start,o[0].start,s*DSCALE)
    xx=X+int(round(((dx0-vx0)*s+(o[1].start-dx0)*s*DSCALE+j*TRACK)/q)); yy=Y+int(round(((dy0-vy0)*s+(o[0].start-dy0)*s*DSCALE)/q))
    dmask[yy:yy+h_,xx:xx+w_]|=g
U=0.005; k=int(round(q/U)); bx=int(round(BOX[0]/U)); by=int(round(BOX[3]/U))
def toreg(m):
    reg=db.Region()
    for yy in range(m.shape[0]):
        e=np.flatnonzero(np.diff(np.r_[0,m[yy].astype(int),0]))
        for s0,s1 in zip(e[::2],e[1::2]): reg.insert(db.Box(int(bx+s0*k),int(by-(yy+1)*k),int(bx+s1*k),int(by-yy*k)))
    return reg.merged()
u=lambda v:int(round(v/U))          # um -> 5 nm units (exact vector geometry from here on)
body=toreg(body_t)
interior=body.sized(-u(LINE))
interior=interior.sized(-u(0.145)).sized(u(0.145))   # drop interior slivers < 0.29 um: solid there
metal=body-interior
metal+=toreg(dmask).sized(u(0.07))
metal=metal.sized(u(0.145)).sized(-u(0.145))          # close gaps < 0.29 um
metal=metal.sized(-u(0.145)).sized(u(0.145))          # remove parts < 0.29 um
reg=metal.merged()
# patch euclidean width/space/notch spots at stepped diagonals with small boxes (keeps the shapes Manhattan)
for it in range(20):
    ep=db.EdgePairs()
    ep+=reg.width_check(u(0.29)); ep+=reg.space_check(u(0.29)); ep+=reg.notch_check(u(0.29))
    if ep.count()==0: break
    fix=db.Region()
    for e in ep.each(): fix.insert(e.bbox().enlarged(u(0.06),u(0.06)))
    reg=(reg+fix).merged()
print('patch iterations',it,'remaining',ep.count())
# region in 5 nm units, written with dbu 0.001

# ---- self-check of the art
um=lambda v:int(round(v/U))
assert reg.width_check(um(0.28)).count()==0 and reg.space_check(um(0.28)).count()==0 and reg.notch_check(um(0.28)).count()==0
assert min(p.area() for p in reg.each())*U*U>=0.1444
assert all(r.left>=um(BOX[0]) and r.right<=um(BOX[2]) and r.bottom>=um(BOX[1]) and r.top<=um(BOX[3]) for r in [reg.bbox()])
# ---- Magic cell (magscale 1 10: 1 unit = 0.005 um, same as U)
rects=sorted((b.left,b.bottom,b.right,b.top) for b in (p.bbox() for p in reg.decompose_trapezoids_to_region().each()))
with open(os.path.join(HERE,'ART_vorctis.mag'),'w') as f:
    f.write('magic\ntech gf180mcuD\nmagscale 1 10\ntimestamp 1796600000\n<< metal4 >>\n')
    for rr in rects: f.write('rect %d %d %d %d\n'%rr)
    f.write('<< end >>\n')
bb=reg.bbox()
use='use ART_vorctis  xart\ntimestamp 1796600000\ntransform 1 0 0 0 1 0\nbox %d %d %d %d\n'%(bb.left,bb.bottom,bb.right,bb.top)
topmag=os.path.join(HERE,TOP+'.mag'); t=open(topmag).read()
t=re.sub(r'use ART_vorctis  xart\n(?:[^\n]*\n){3}','',t)
t=t.replace('<< labels >>\n',use+'<< labels >>\n',1) if '<< labels >>\n' in t else t.replace('<< properties >>\n',use+'<< properties >>\n',1)
open(topmag,'w').write(t)
# ---- GDS: replace/insert the art cell in the submitted layout
ly=db.Layout(); ly.read(GDS); top=ly.cell(TOP)
old=ly.cell('ART_vorctis')
if old is not None: ly.delete_cell(old.cell_index())
c=ly.create_cell('ART_vorctis')
c.shapes(ly.layer(46,0)).insert(reg.transformed(db.ICplxTrans(U/ly.dbu)))
top.insert(db.CellInstArray(c.cell_index(),db.Trans()))
L=ly.layer(46,0); m4=db.Region(top.begin_shapes_rec(L)).merged(); r=lambda v:int(round(v/ly.dbu))
art=db.Region(c.begin_shapes_rec(L)); rest=db.Region(top.begin_shapes_rec(L))-art
assert art.separation_check(rest,r(0.9)).count()==0, 'art too close to existing Metal4'
assert m4.width_check(r(0.28)).count()==0 and m4.space_check(r(0.28)).count()==0
opt=db.SaveLayoutOptions(); opt.gds2_libname=TOP if not ly.meta_info_value('libname') else ly.meta_info_value('libname')
ly.write(GDS,opt)
print('ART_vorctis: %.2f x %.2f um at (%.2f, %.2f), %d polygons, %d Magic rects; GDS and %s.mag updated'%(
    bb.width()*U,bb.height()*U,bb.left*U,bb.bottom*U,reg.count(),len(rects),TOP))
