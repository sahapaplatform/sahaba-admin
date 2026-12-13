#!/usr/bin/env python3
"""Point the built bootstrap at CanvasKit on gstatic and keep the service worker off.

The renderer used to come from our own /canvaskit/ copy because the CSP blocked
gstatic. That cost ~1.5 MB of Firebase Hosting bandwidth on every cold load, and
Hosting downloads were at 87% of the monthly limit.

gstatic serves the identical wasm for the same engineRevision, and the loader checks
it against buildConfig.wasmHashes, so only the origin changes, not the bytes.

The service worker stays off: it caches a whole build, and a phone can then keep
running old cached files and stay stuck on the loading splash. The killswitch in
tool/sw_killswitch.js unregisters one left behind by an older build.
"""
import re
import sys

path = sys.argv[1] if len(sys.argv) > 1 else 'build/web/flutter_bootstrap.js'
src = open(path, encoding='utf-8').read()

rev = re.search(r'"engineRevision"\s*:\s*"([0-9a-f]+)"', src)
if not rev:
    sys.exit('strip_sw: engineRevision not found in the built bootstrap')
cdn = f'https://www.gstatic.com/flutter-canvaskit/{rev.group(1)}/'

# 1. No service worker registration.
src, sw = re.subn(r',?\s*serviceWorkerSettings:\s*\{[^{}]*\}', '', src)

# 2. CanvasKit from the CDN instead of our own copy.
src, ck = re.subn(r'canvasKitBaseUrl:\s*["`\'][^"`\']*["`\']', f'canvasKitBaseUrl: "{cdn}"', src)
if ck == 0:
    src = src.replace(
        '_flutter.loader.load({',
        '_flutter.loader.load({\n  config: { canvasKitBaseUrl: "%s" },' % cdn,
        1,
    )
    ck = 1
if ck == 0:
    sys.exit('strip_sw: no _flutter.loader.load call in the built bootstrap')

open(path, 'w', encoding='utf-8').write(src)
print(f'strip_sw: service worker settings removed={sw}, canvaskit -> {cdn}')
