"""Stage only generated Flutter Web files and the three hosting files."""
import re
import shutil
import sys
from pathlib import Path

repo = Path(__file__).resolve().parents[1]
web = repo / 'flutter_app/build/web'
out = Path(sys.argv[1]).resolve()
if not out.is_dir() or any(out.iterdir()) or repo in out.parents or out == repo:
    sys.exit('Use an empty mktemp directory outside the repository')
for required in ['index.html', 'flutter_bootstrap.js', 'main.dart.js', 'manifest.json',
                 'assets/FontManifest.json', 'canvaskit/canvaskit.wasm']:
    if not (web / required).is_file():
        sys.exit('Incomplete release')
if b'<base href="/">' not in (web / 'index.html').read_bytes():
    sys.exit('Expected root base href')
if b'https://ukmc-smart-task-api-marselinusbayu145.wasmer.app' not in (web / 'main.dart.js').read_bytes():
    sys.exit('Missing production API URL')
files = {}
for path in web.rglob('*'):
    if path.is_symlink() or path.suffix.lower() in {'.dart','.php','.pem','.key','.sql','.env','.yaml'} or (
        path.name.startswith('.') and path.name != '.last_build_id'):
        sys.exit('Unexpected file: ' + str(path.relative_to(web)))
    if path.is_file():
        files[Path('public') / path.relative_to(web)] = path
for name in ['app.yaml','wasmer.toml','settings/config.toml']:
    files[Path(name)] = repo / 'web_hosting' / name
for rel, src in files.items():
    if src.resolve() != src or re.search(rb'TASKS_ACCESS_CODE_SHA256|DB_PASSWORD|PRIVATE KEY-----|Bearer [a-zA-Z0-9_-]{24,}', src.read_bytes()):
        sys.exit('Review ' + str(rel))
    (out / rel).parent.mkdir(exist_ok=True, parents=True)
    shutil.copyfile(src, out / rel)
print(len(files)-3, 'release files and 3 hosting files staged')
