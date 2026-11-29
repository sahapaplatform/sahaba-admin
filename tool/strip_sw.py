#!/usr/bin/env python3
"""Turn off Flutter's deprecated service worker in a built flutter_bootstrap.js.

The service worker caches a whole build. When a new build ships, a phone can keep
running the old cached files and stay stuck on the loading splash. The loader in
dist/ therefore registers no service worker, and the app loads fresh files.
"""
import re
import sys

path = sys.argv[1] if len(sys.argv) > 1 else 'build/web/flutter_bootstrap.js'
src = open(path, encoding='utf-8').read()

pattern = re.compile(
    r"_flutter\.loader\.load\(\{\s*serviceWorkerSettings:\s*\{.*?\}\s*\}\s*\)\s*;",
    re.S,
)
replacement = (
    '_flutter.loader.load({\n'
    '  config: { canvasKitBaseUrl: "/canvaskit/" }\n'
    '});'
)
new, n = pattern.subn(replacement, src)
if n != 1:
    sys.exit(f'strip_sw: expected 1 loader block, replaced {n}')
open(path, 'w', encoding='utf-8').write(new)
print('strip_sw: service worker disabled')
