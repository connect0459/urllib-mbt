#!/usr/bin/env python3
"""Generate a sorted-range table of Bidi_Class values for the RFC 5893
Bidi rule in IDNA validation.

Usage: python3 tools/gen_bidi_class.py [path/to/DerivedBidiClass.txt]
"""
import re
import sys


def output_path() -> str:
    return 'internal/idna/bidi_class.mbt'


CLASSES = (
    'L', 'R', 'AL', 'EN', 'ES', 'ET', 'AN', 'CS', 'NSM', 'BN', 'B', 'S', 'WS',
    'ON', 'LRE', 'LRO', 'RLE', 'RLO', 'PDF', 'LRI', 'RLI', 'FSI', 'PDI',
)
DEFAULT_CLASS = 'L'

path = sys.argv[1] if len(sys.argv) > 1 else '/tmp/DerivedBidiClass.txt'
version = None
entries = []
with open(path) as f:
    for line in f:
        if version is None:
            m = re.match(r'#\s*DerivedBidiClass-(\S+)\.txt', line)
            if m:
                version = m.group(1)
        if '#' in line:
            line = line[:line.index('#')]
        line = line.strip()
        if not line:
            continue
        cp_range, bidi_class = (x.strip() for x in line.split(';'))
        if bidi_class not in CLASSES:
            sys.exit(f'error: unknown Bidi_Class {bidi_class!r}')
        lo, _, hi = cp_range.partition('..')
        entries.append((int(lo, 16), int(hi or lo, 16), bidi_class))
if version is None:
    sys.exit('error: version header not found in ' + path)

entries.sort()
ranges = []
for s, e, c in entries:
    if c == DEFAULT_CLASS:
        continue
    if ranges and s == ranges[-1][1] + 1 and c == ranges[-1][2]:
        ranges[-1] = (ranges[-1][0], e, c)
    else:
        ranges.append((s, e, c))

with open(output_path(), 'w') as f:
    f.write('// AUTO-GENERATED FILE — do not edit by hand.\n')
    f.write(f'// Source: DerivedBidiClass.txt (Unicode {version}): non-{DEFAULT_CLASS} Bidi_Class ranges.\n')
    f.write('\n')
    f.write('///|\n')
    f.write('#derive(Eq)\n')
    f.write('priv enum BidiClass {\n')
    for c in CLASSES:
        f.write(f'  {c}\n')
    f.write('}\n')
    f.write('\n')
    f.write('///|\n')
    f.write('let bidi_class_ranges : Array[(Int32, Int32, BidiClass)] = [\n')
    for s, e, c in ranges:
        f.write(f'  ({s}, {e}, {c}),\n')
    f.write(']\n')
    f.write('\n')
    f.write('///|\n')
    f.write('fn bidi_class(cp : Int32) -> BidiClass {\n')
    f.write('  let arr = bidi_class_ranges\n')
    f.write('  let mut lo = 0\n')
    f.write('  let mut hi = arr.length()\n')
    f.write('  while lo < hi {\n')
    f.write('    let mid = (lo + hi) / 2\n')
    f.write('    let (s, e, c) = arr[mid]\n')
    f.write('    if cp < s {\n')
    f.write('      hi = mid\n')
    f.write('    } else if cp > e {\n')
    f.write('      lo = mid + 1\n')
    f.write('    } else {\n')
    f.write('      return c\n')
    f.write('    }\n')
    f.write('  }\n')
    f.write(f'  {DEFAULT_CLASS}\n')
    f.write('}\n')
