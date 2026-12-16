"""Build and inspect the private API package in an empty mktemp directory."""
from pathlib import Path
import re
import sys
import argparse
import json
from urllib.parse import urlsplit

src = Path(__file__).resolve().parents[1] / 'backend_api'
parser = argparse.ArgumentParser()
parser.add_argument('directory', type=Path)
parser.add_argument('--enable-access', action='store_true')
parser.add_argument('--origin')
args = parser.parse_args()
out = args.directory.resolve()
if out == src.parent or not out.is_dir() or any(out.iterdir()) or src.parent in out.parents:
    sys.exit('Use an empty directory outside the repository')

def replace_once(text, old, new):
    if text.count(old) != 1:
        sys.exit('Unexpected source layout. Review staging rules.')
    return text.replace(old, new)

files = {}
for name in ['config.php', 'health.php', 'tasks.php', 'router.php',
             'src/access.php', 'src/http.php', 'src/TaskValidator.php', 'src/task.php']:
    path = src / name
    if path.resolve() != path:
        sys.exit('Unexpected symlink')
    files['runtime/' + name] = path.read_text()

if "requireTaskAccess();" not in files['runtime/tasks.php'].split("require __DIR__ . '/config.php';")[0]:
    sys.exit('Missing task access guard')
manifest = replace_once((src / 'wasmer.toml').read_text(), '"/app" = "."', '"/app" = "runtime"')
files['wasmer.toml'] = replace_once(manifest, '[package]', '[package]\nprivate = true')
app = replace_once((src / 'app.yaml.example').read_text(),
                   '<GANTI_DENGAN_NAMESPACE_WASMER>', 'marselinusbayu145')
mode = '0' if args.enable_access else '1'
files['app.yaml'] = app + f'env:\n  TASKS_MAINTENANCE: "{mode}"\n'
if args.origin:
    url = urlsplit(args.origin)
    if args.origin != "http://127.0.0.1:8765" and (not url.hostname or url.username is not None or url.scheme != 'https'
            or args.origin != 'https://' + url.netloc or any(c in args.origin for c in '*,\\ ')):
        sys.exit('Expected an exact HTTPS origin or http://127.0.0.1:8765')
    files['app.yaml'] += '  CORS_ALLOWED_ORIGINS: ' + json.dumps(args.origin) + '\n'
secret = re.compile(r"""(?ix)-----BEGIN\s+[^\n]*PRIVATE\s+KEY|bearer\s+\S+|://[^/\s]+:[^/\s]+@|
    (?:password|secret|token|api_key|db_host|db_username)\s*['"]?\s*(?:=>|:|=)\s*['"]?[\w./+-]+|
    [A-Za-z0-9_+/=-]{40,}""")
for name, text in files.items():
    if secret.search(text):
        sys.exit('Review possible secret in ' + name)
    path = out / name
    path.parent.mkdir(exist_ok=True)
    path.write_text(text)
inventory = sorted(str(p.relative_to(out)) for p in out.rglob('*') if not p.is_dir())
if inventory != sorted(files):
    sys.exit('Unexpected file inventory')
print(*inventory, sep='\n')
print('Allowlist and secret scan PASS')
