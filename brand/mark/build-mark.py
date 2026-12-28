# Builds the KotOC mark files: python3 build-mark.py [out-dir]
# Needs rsvg-convert, ImageMagick and Pillow. Edit the shapes here, never the outputs.
import sys, os, subprocess
out = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
AMBER, AMBER_L, GRAPH, WHITE, BLACKISH = '#ffb000', '#b87300', '#15171a', '#ffffff', '#15171a'
SHIELD = 'M0 0H76V44C76 74 58 92 38 104C18 92 0 74 0 44Z'

def glyph(L, Tx, cy, d, ux0, ux1, uy0, uy1):
    h = Tx - L
    chev = f'M{L} {cy-h}L{Tx} {cy}L{L} {cy+h}V{cy+h-d}L{Tx-d} {cy}L{L} {cy-h+d}Z'
    under = f'M{ux0} {uy0}H{ux1}V{uy1}H{ux0}Z'
    return chev + under

# master: perpendicular stroke ~9.9
G_MASTER = glyph(14, 38, 44, 14, 43, 63, 58, 68)
# small sizes (<=32 px): heavier, simpler
G_SMALL = glyph(12, 36, 42, 19, 42, 64, 53, 66)

def mark(g, fill, extra=''):
    return f'<path fill="{fill}" fill-rule="evenodd" d="{SHIELD}{g}"{extra}/>'

def svg(vb, body, title='Knight of the Old Code'):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" role="img" aria-label="{title}">'
            f'<title>{title}</title>{body}</svg>\n')

def w(name, text):
    open(os.path.join(out, name), 'w').write(text)

w('kotoc-mark.svg', svg('0 0 76 104', mark(G_MASTER, AMBER)))
w('kotoc-mark-light.svg', svg('0 0 76 104', mark(G_MASTER, AMBER_L)))
w('kotoc-mark-black.svg', svg('0 0 76 104', mark(G_MASTER, BLACKISH)))
w('kotoc-mark-white.svg', svg('0 0 76 104', mark(G_MASTER, WHITE)))
w('kotoc-mark-current.svg', svg('0 0 76 104', mark(G_MASTER, 'currentColor')))
w('kotoc-mark-small.svg', svg('0 0 76 104', mark(G_SMALL, AMBER)))

# favicon: square viewBox, small glyph, amber on dark tabs, deep amber on light tabs
fav = ('<style>path{fill:' + AMBER_L + '}@media (prefers-color-scheme:dark){path{fill:' + AMBER + '}}</style>'
       '<g transform="translate(14 0)">' + f'<path fill-rule="evenodd" d="{SHIELD}{G_SMALL}"/>' + '</g>')
w('favicon.svg', svg('0 0 104 104', fav))

# avatar: graphite square ground, amber mark sized for a circle crop
def avatar(g, s=0.78, dy=2):
    W = 120
    tx, ty = (W - 76*s)/2, (W - 104*s)/2 + dy
    return svg(f'0 0 {W} {W}', f'<rect width="{W}" height="{W}" fill="{GRAPH}"/>'
               f'<g transform="translate({tx:.2f} {ty:.2f}) scale({s})">{mark(g, AMBER)}</g>')
w('avatar.svg', avatar(G_MASTER))
w('apple-touch-icon.svg', avatar(G_MASTER, s=0.74, dy=1))
w('avatar-small.svg', avatar(G_SMALL, s=0.8, dy=1))

ascii_mark = r"""   _____________
  |             |
  |   \\        |
  |    >>       |
  |   //  ____  |
  |             |
   \           /
    \         /
     `.     .'
       `._.'
"""
w('kotoc-mark.txt', ascii_mark)

def png(src, dst, size):
    subprocess.run(['rsvg-convert', '-w', str(size), '-h', str(size), '-o', os.path.join(out, dst), os.path.join(out, src)], check=True)
png('avatar.svg', 'avatar-500.png', 500)
png('avatar.svg', 'avatar-1024.png', 1024)
png('apple-touch-icon.svg', 'apple-touch-icon.png', 180)
# favicon.ico: hand-hinted 16 px pixel mark, rendered 32 and 48; deep amber reads on light and dark tabs
from PIL import Image
ROWS = {r: (2, 13) for r in range(10)}
ROWS.update({10: (3, 12), 11: (3, 12), 12: (4, 11), 13: (5, 10), 14: (6, 9), 15: (7, 8)})
HOLES = {3: [4, 5], 4: [5, 6], 5: [6, 7], 6: [6, 7], 7: [5, 6, 9, 10, 11], 8: [4, 5, 9, 10, 11]}
img = Image.new('RGBA', (16, 16), (0, 0, 0, 0))
rgb = tuple(int(AMBER_L[i:i+2], 16) for i in (1, 3, 5))
for r, (a, b) in ROWS.items():
    for c in range(a, b + 1):
        if c not in HOLES.get(r, []):
            img.putpixel((c, r), rgb + (255,))
img.save(os.path.join(out, 'favicon-16.png'))
tight = lambda g, fill: svg('-14 0 104 104', mark(g, fill))
w('_fav-small.svg', tight(G_SMALL, AMBER_L)); w('_fav.svg', tight(G_MASTER, AMBER_L))
png('_fav-small.svg', '_ico-32.png', 32); png('_fav.svg', '_ico-48.png', 48)
subprocess.run(['magick', os.path.join(out, 'favicon-16.png'), os.path.join(out, '_ico-32.png'), os.path.join(out, '_ico-48.png'), os.path.join(out, 'favicon.ico')], check=True)
for f in ('_fav-small.svg', '_fav.svg', '_ico-32.png', '_ico-48.png'):
    os.remove(os.path.join(out, f))
