# Builds the KotOC design tokens: python3 build-tokens.py [out-dir]
# Writes tokens.json (W3C Design Tokens format) and tokens.css, with contrast
# and color-blind separation recorded, and exits non-zero if a check fails.
# The values below are the source; edit them here, never in the outputs.
import itertools, json, math, os, sys

out = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))

# ---- color math -------------------------------------------------------------
def _rgb(h): h = h.lstrip('#'); return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
def _lin(c): return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def _gam(v): return 12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055
def _hex(rgb): return '#' + ''.join(f'{round(min(1, max(0, v)) * 255):02x}' for v in rgb)
def lum(h): r, g, b = map(_lin, _rgb(h)); return 0.2126 * r + 0.7152 * g + 0.0722 * b
def contrast(a, b):
    x, y = sorted([lum(a), lum(b)], reverse=True)
    return round((x + 0.05) / (y + 0.05), 2)
def _lab(h):
    r, g, b = map(_lin, _rgb(h))
    X = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    Y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    Z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
    f = lambda t: t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    return 116 * f(Y) - 16, 500 * (f(X) - f(Y)), 200 * (f(Y) - f(Z))
def delta_e(a, b): return math.dist(_lab(a), _lab(b))
# Machado, Oliveira and Fernandes 2009, severity 1.0 (full dichromacy)
_CVD = {
    'deuteranopia': [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]],
    'protanopia': [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
    'tritanopia': [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]],
}
def simulate(h, kind):
    c = [_lin(v) for v in _rgb(h)]; m = _CVD[kind]
    return _hex([_gam(max(0, min(1, sum(m[i][j] * c[j] for j in range(3))))) for i in range(3)])
def worst_delta(a, b):
    return round(min([delta_e(a, b)] + [delta_e(simulate(a, k), simulate(b, k)) for k in _CVD]), 1)
def _oklab(h):
    r, g, b = map(_lin, _rgb(h))
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    return (0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)
def _from_oklab(L, a, b):
    l, m, s = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3, (L - 0.1055613458 * a - 0.0638541728 * b) ** 3, (L - 0.0894841775 * a - 1.2914855480 * b) ** 3
    return _hex([_gam(max(0, v)) for v in (4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
                                          -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
                                          -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)])
def mix(a, b, t):  # t of a, mixed in OKLab so tints keep their hue
    return _from_oklab(*[x * t + y * (1 - t) for x, y in zip(_oklab(a), _oklab(b))])

# ---- source values ------------------------------------------------------------
# Amber and slate.
THEMES = {
    'dark': {
        'ground': '#15171a', 'surface': '#1e2125', 'line': '#33373d', 'control-border': '#646b74',
        'code-ground': '#101215',
        'text-strong': '#f2f4f5', 'text-body': '#d6dadf', 'text-soft': '#a7aeb6', 'text-muted': '#878f98',
        'accent': '#ffb000', 'accent-text': '#ffbf3a',
        'good': '#5fbf7f', 'warning': '#ff8a3d', 'error': '#f06a6a',
        'series': ['#ffb000', '#87b1fd', '#d94f8c', '#0a9cbc', '#9163d5', '#7a8189'],
        'diverging-ends': ('#87b1fd', '#ffb000'), 'diverging-mid': '#3a3f46',
    },
    'light': {
        'ground': '#f3f4f2', 'surface': '#ffffff', 'line': '#d9dcdf', 'control-border': '#787f88',
        'code-ground': '#eceeeb',
        'text-strong': '#121417', 'text-body': '#2c3137', 'text-soft': '#4e555d', 'text-muted': '#626a74',
        'accent': '#b87300', 'accent-text': '#8f5400',
        'good': '#1f7a45', 'warning': '#ad500a', 'error': '#c0262d',
        'series': ['#b87300', '#013191', '#d0306e', '#158eab', '#9163d5', '#373e45'],
        'diverging-ends': ('#013191', '#b87300'), 'diverging-mid': '#d9dcdf',
    },
}
SERIES_NAMES = ['amber', 'blue', 'pink', 'cyan', 'violet', 'slate']

NOTES = {
    'ground': 'Page background.',
    'surface': 'Cards, panels, callouts and the nav.',
    'line': 'Hairlines and dividers. Decorative only, never the only edge of a control.',
    'control-border': 'Borders of inputs, buttons and other controls (3:1 on ground, WCAG 1.4.11).',
    'code-ground': 'Code block and build-log background.',
    'text-strong': 'Headings and the post title.',
    'text-body': 'Post body and UI text.',
    'text-soft': 'Secondary text: dek, captions under figures.',
    'text-muted': 'Labels, meta lines, dates. Still 4.5:1 for small text.',
    'accent': 'The brand amber as a fill: the mark, buttons, the cursor, focus rings, chart series 1. Not for small text in light (use accent-text).',
    'accent-text': 'Links and amber text on either ground.',
    'good': 'Status only: success, passing gates.',
    'warning': 'Status only, and the "gotcha" callout. Orange so it never reads as the accent.',
    'error': 'Status only: failures, form errors. Never decoration.',
}

TYPE = {
    'family': {
        'heading': ('"Concourse", "Source Sans 3", "Segoe UI", system-ui, sans-serif', 'Headings, nav, labels, UI and callout labels.'),
        'body': ('"Equity", "Source Serif 4", Georgia, serif', 'Post body text.'),
        'mono': ('"Triplicate", "Courier Prime", ui-monospace, monospace', 'Code, meta lines, the prompt nav and the build log.'),
    },
    # Major third (1.25) on an 18 px body: Equity is a book face and wants room.
    'size': {'xs': '0.79rem', 'sm': '0.889rem', 'body': '1.125rem', 'lg': '1.406rem', 'xl': '1.758rem', '2xl': '2.197rem', '3xl': '2.747rem'},
    'line-height': {'tight': '1.15', 'heading': '1.25', 'body': '1.6', 'code': '1.5'},
    'weight': {'regular': '400', 'medium': '500', 'bold': '700'},
    'measure': ('68ch', 'Max line length for post body text.'),
}
SPACE = {'0': '0', '1': '0.25rem', '2': '0.5rem', '3': '0.75rem', '4': '1rem', '5': '1.5rem', '6': '2rem', '7': '3rem', '8': '4rem', '9': '6rem'}
RADIUS = {'none': ('0', 'The mark is square-cut; most edges stay sharp.'), 'sm': ('2px', 'Inline code, tags, inputs.'),
          'md': ('4px', 'Buttons, code blocks, callouts, cards.'), 'full': ('999px', 'Avatars and the circle crop only.')}
MOTION = {'fast': ('120ms', 'Hover and focus details.'), 'base': ('200ms', 'Menus and reveals.'),
          'cursor-blink': ('1060ms', 'The one blinking cursor on the home page; still under prefers-reduced-motion.'),
          'ease': ('cubic-bezier(0.2, 0, 0, 1)', 'Default easing.')}

# ---- derived scales -------------------------------------------------------------
def derived(t):
    p = THEMES[t]
    seq = [mix(p['accent'], p['surface'], s) for s in (0.2, 0.4, 0.6, 0.8, 1.0)]
    lo, hi = p['diverging-ends']; mid = p['diverging-mid']
    div = [lo, mix(lo, mid, 0.5), mid, mix(hi, mid, 0.5), hi]
    return seq, div

# ---- checks -----------------------------------------------------------------------
failures = []
def need(ok, msg):
    if not ok: failures.append(msg)

def color_tokens(t):
    p = THEMES[t]; g, s = p['ground'], p['surface']
    group = {}
    for k, note in NOTES.items():
        v = p[k]
        ext = {'contrast': {'ground': contrast(v, g), 'surface': contrast(v, s)}}
        group[k] = {'$value': v, '$type': 'color', '$description': note, '$extensions': {'dev.kotoc': ext}}
    for k in ('text-strong', 'text-body', 'text-soft', 'text-muted', 'accent-text', 'good', 'warning', 'error'):
        need(min(contrast(p[k], g), contrast(p[k], s), contrast(p[k], p['code-ground'])) >= 4.5, f'{t} {k} under 4.5:1 as text')
    need(min(contrast(p['accent'], g), contrast(p['accent'], s)) >= 3, f'{t} accent fill under 3:1')
    need(contrast(p['control-border'], g) >= 3 and contrast(p['control-border'], s) >= 3, f'{t} control-border under 3:1')

    series = {}
    for i, (name, v) in enumerate(zip(SERIES_NAMES, p['series']), 1):
        c = min(contrast(v, g), contrast(v, s))
        need(c >= 3, f'{t} series {i} under 3:1')
        for st in ('good', 'warning', 'error'):
            need(i == 1 or delta_e(v, p[st]) >= 28, f'{t} series {i} too close to {st}')
        series[str(i)] = {'$value': v, '$type': 'color', '$description': f'{name}' + (' (the accent)' if i == 1 else ''),
                          '$extensions': {'dev.kotoc': {'contrast': {'ground': contrast(v, g), 'surface': contrast(v, s)}}}}
    pairs = {}
    for (i, a), (j, b) in itertools.combinations(enumerate(p['series'], 1), 2):
        n, w = round(delta_e(a, b), 1), worst_delta(a, b)
        pairs[f'{i}-{j}'] = {'normal': n, 'worst-color-blind': w}
        need(n >= 30, f'{t} series {i}-{j} too close for normal vision ({n})')
        if j <= 3: need(w >= 30, f'{t} series {i}-{j} too close for color blindness ({w})')
    need(p['series'][0] == p['accent'], f'{t} series 1 is not the accent')

    seq, div = derived(t)
    return {
        **group,
        'data': {
            '$description': 'Chart series, only to mark data, never buttons or links. Ordered most distinct first; 1 to 3 stay apart for every common kind of color blindness. Charts with 4 or more series also label lines directly.',
            **series,
            '$extensions': {'dev.kotoc': {'delta-e': pairs}},
        },
        'sequential': {'$description': 'Amber intensity, dim to full, for heatmaps.',
                       **{str(i): {'$value': v, '$type': 'color'} for i, v in enumerate(seq, 1)}},
        'diverging': {'$description': 'Below target (blue) to above (amber) with a neutral midpoint. Never red against green.',
                      **{str(i): {'$value': v, '$type': 'color'} for i, v in enumerate(div, 1)}},
    }

tokens = {
    '$description': 'Knight of the Old Code design tokens. Built by build-tokens.py; do not edit by hand.',
    'color': {t: color_tokens(t) for t in THEMES},
    'font': {
        'family': {k: {'$value': v, '$type': 'fontFamily', '$description': d} for k, (v, d) in TYPE['family'].items()},
        'size': {k: {'$value': v, '$type': 'dimension'} for k, v in TYPE['size'].items()},
        'line-height': {k: {'$value': float(v), '$type': 'number'} for k, v in TYPE['line-height'].items()},
        'weight': {k: {'$value': int(v), '$type': 'fontWeight'} for k, v in TYPE['weight'].items()},
        'measure': {'$value': TYPE['measure'][0], '$type': 'dimension', '$description': TYPE['measure'][1]},
    },
    'space': {k: {'$value': v, '$type': 'dimension'} for k, v in SPACE.items()},
    'radius': {k: {'$value': v, '$type': 'dimension', '$description': d} for k, (v, d) in RADIUS.items()},
    'motion': {k: {'$value': v, '$type': 'cubicBezier' if k == 'ease' else 'duration', '$description': d} for k, (v, d) in MOTION.items()},
}

# ---- CSS ------------------------------------------------------------------------------
def css_colors(t):
    p = THEMES[t]; seq, div = derived(t); lines = []
    for k in NOTES: lines.append(f'  --color-{k}: {p[k]};')
    for i, v in enumerate(p['series'], 1): lines.append(f'  --color-data-{i}: {v};')
    for i, v in enumerate(seq, 1): lines.append(f'  --color-seq-{i}: {v};')
    for i, v in enumerate(div, 1): lines.append(f'  --color-div-{i}: {v};')
    return '\n'.join(lines)

rest = []
for k, (v, _) in TYPE['family'].items(): rest.append(f'  --font-{k}: {v};')
for k, v in TYPE['size'].items(): rest.append(f'  --text-{k}: {v};')
for k, v in TYPE['line-height'].items(): rest.append(f'  --leading-{k}: {v};')
for k, v in TYPE['weight'].items(): rest.append(f'  --weight-{k}: {v};')
rest.append(f'  --measure: {TYPE["measure"][0]};')
for k, v in SPACE.items(): rest.append(f'  --space-{k}: {v};')
for k, (v, _) in RADIUS.items(): rest.append(f'  --radius-{k}: {v};')
for k, (v, _) in MOTION.items(): rest.append(f'  --motion-{k}: {v};')

css = f"""/* Knight of the Old Code tokens. Built by build-tokens.py; do not edit by hand. */
:root {{
  color-scheme: dark light;
{chr(10).join(rest)}
}}
:root, [data-theme="dark"] {{
{css_colors('dark')}
}}
@media (prefers-color-scheme: light) {{
  :root:not([data-theme="dark"]) {{
{chr(10).join('  ' + l for l in css_colors('light').splitlines())}
  }}
}}
[data-theme="light"] {{
{css_colors('light')}
}}
@media (prefers-reduced-motion: reduce) {{
  :root {{ --motion-fast: 0ms; --motion-base: 0ms; }}
}}
"""

if failures:
    print('Checks failed:\n  ' + '\n  '.join(failures)); sys.exit(1)
with open(os.path.join(out, 'tokens.json'), 'w') as f: json.dump(tokens, f, indent=2); f.write('\n')
with open(os.path.join(out, 'tokens.css'), 'w') as f: f.write(css)
print(f'ok: tokens.json and tokens.css written to {out}')
