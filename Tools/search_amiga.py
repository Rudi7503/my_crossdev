import os, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / 'amimcp' / 'server'))
from amiga import Amiga

if len(sys.argv) != 2:
    raise SystemExit('Usage: search_amiga.py HOST')
c = Amiga(sys.argv[1], 7846)

def search_dir(path):
    try:
        entries = c.list(path)
    except Exception as e:
        return
    for e in entries:
        name = e['name']
        subpath = path + '/' + name if not path.endswith(':') else path + name
        nl = name.lower()
        if 'matrix' in nl or 'pink' in nl or 'toby' in nl or 'screensaver' in nl or name.endswith('.zip'):
            print("MATCH:", subpath, e)
        if e['is_dir']:
            # avoid deep system recursion
            if name in ['Fonts', 'Locale', 'Classes', 'quiet', 'Rexxc']:
                continue
            search_dir(subpath)

print("Searching Programs: ...")
search_dir("Programs:")
print("Searching ApolloOS: ...")
search_dir("ApolloOS:")
print("Searching RAM: ...")
search_dir("RAM:")
print("Done.")
