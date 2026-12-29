"""Build in an isolated copy, validate exported scenes against an empty project."""
import hashlib, json, os, re, shutil, subprocess, tempfile
from pathlib import Path
root = Path(__file__).resolve().parents[1]
out = root/'build'
engine = shutil.which('godot')
if not engine:
    raise SystemExit('Add Godot 4.5.1 to PATH')
if not subprocess.check_output([engine,'--version'],text=True).startswith('4.5.1.stable'):
    raise SystemExit('Wrong Godot version')
projects = [f for f in root.rglob('project.godot') if not set(f.relative_to(root).parts)&{'.git','.godot','build'}]
if projects != [root/'project.godot']:
    raise SystemExit('Nested projects or missing project.godot: '+str(projects))
if out.exists() and any(out.iterdir()):
    raise SystemExit('Move previous build/ away before packaging')
def run(directory,*args):
    result = subprocess.run([engine,'--headless',*args],cwd=directory,stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT,text=True,timeout=600)
    print(result.stdout,flush=True)
    if result.returncode or 'ERROR:' in result.stdout:
        raise SystemExit('Godot failed '+str(args))
with tempfile.TemporaryDirectory() as work:
    src = Path(work)/'src'
    shutil.copytree(root,src,ignore=shutil.ignore_patterns('.git','.godot','build','__pycache__','.DS_Store'))
    cfg = src/'project.godot'
    if 'run/main_scene="res://scenes/level/Level.tscn"' not in cfg.read_text():
        raise SystemExit('Unexpected entry scene')
    digest = hashlib.sha256()
    for f in sorted(src.rglob('*')):
        if f.is_file():
            digest.update(str(f.relative_to(src)).encode()+b'\0'+hashlib.sha256(f.read_bytes()).digest())
    sha = os.environ.get('GITHUB_SHA','')
    if sha and not re.fullmatch('[0-9a-f]{40}',sha):
        raise SystemExit('Invalid commit')
    build = (sha or digest.hexdigest())[:12]
    name = 'belochka-'+build
    version = '2.1.0 '+build
    cfg.write_text(cfg.read_text().replace('config/version="2.1.0"',f'config/version="{version}"'))
    if version not in cfg.read_text(): raise SystemExit('Version injection failed')
    run(src,'--import')
    for scene in ['Tests','Traverse','Trails','Canopy']:
        run(src,'--fixed-fps','120' if scene=='Tests' else '30','tests/'+scene+'.tscn')
    stage = Path(work)/'web'
    stage.mkdir()
    run(src,'--export-release','Web',str(stage/(name+'.html')))
    for suffix in ['html','js','wasm','pck','audio.worklet.js','audio.position.worklet.js']:
        if not (stage/(name+'.'+suffix)).stat().st_size: raise SystemExit('Empty '+suffix)
    empty = Path(work)/'verify'
    empty.mkdir()
    (empty/'project.godot').touch()
    shutil.copy(src/'tools/check_pack.gd',empty)
    run(empty,'--script','check_pack.gd','--',str(stage/(name+'.pck')))
    page = stage/(name+'.html')
    html = page.read_text().replace('lang="en"','lang="ru"')
    for suffix in ['js','wasm','pck']:
        if name+'.'+suffix not in html: raise SystemExit('Unexpected loader')
    probe = (src/'tools/version_check.js').read_text().replace('__AR_BUILD__',build)
    if '</head>' not in html: raise SystemExit('Missing HTML head')
    page.write_text(html.replace('</head>','<script>'+probe+'</script></head>'))
    page.rename(stage/'index.html')
    for path in ['docs/GODOT_COPYRIGHT.txt','docs/GODOT_DEMOS_LICENSE.md','LICENSE.txt','assets/ui/OFL.txt','THIRD_PARTY_NOTICES.md']:
        shutil.copy(src/path,stage)
    manifest = dict(version=version,commit=sha or None,source=digest.hexdigest(),godot='4.5.1',
                    files={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in stage.iterdir()})
    (stage/'version.json').write_text(json.dumps(manifest,indent=2)+'\n')
    shutil.copytree(stage,out,dirs_exist_ok=True)
    print('Ready:',version)
