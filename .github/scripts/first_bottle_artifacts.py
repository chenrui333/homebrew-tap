"""Read only the two canonical files for this formula out of each sealed Actions ZIP."""
import hashlib
import json
import os
import re
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path

ROOT = 'https://ghcr.io/v2/chenrui333/tap'
REPO = 'chenrui333/homebrew-tap'


def check(ok, reason):
    if not ok:
        raise ValueError(reason)


def install_hash(tab,size,installed,paths):
    # Homebrew's GitHubPackages builder takes this Linux OS version from the tab and
    # removes its trailing " LTS" in place before serializing sh.brew.tab. Compare that
    # one documented representation difference, not an unchecked subset of the tab.
    built=tab.get('built_on') or {}
    if built.get('os')=='Linux' and str(built.get('os_version','')).endswith(' LTS'):
        tab={**tab,'built_on':{**built,'os_version':built['os_version'].removesuffix(' LTS')}}
    payload=json.dumps([tab,str(size),str(installed),paths or ''],sort_keys=True,separators=(',',':'))
    return hashlib.sha256(payload.encode()).hexdigest()


def inspect(z, doc, tag, directory=None):
    name = Path(doc['path']).stem
    members = z.namelist()
    check(len(members) == len(set(members)) <= 100 and not any('/' in n or '\\' in n for n in members), 'ambiguous or nested bottle archive')
    files = [n for n in members if n.endswith('.bottle.json')]
    check(len(files) == 1 and z.getinfo(files[0]).file_size <= 16*1024**2, 'missing or excessive bottle JSON')
    raw = z.read(files[0])
    data = json.loads(raw)
    key = 'chenrui333/tap/' + name
    check(set(data) == {key}, 'wrong formula')
    f,b = data[key]['formula'],data[key]['bottle']
    version = f['pkg_version']
    check(re.fullmatch('[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}',version) and f['name'] == name and
          f['path'] == 'Library/Taps/chenrui333/homebrew-tap/' + doc['path'] and f['tap_git_path'] == doc['path'] and
          re.fullmatch('[0-9a-f]{40}',f['tap_git_revision']) and b['root_url'] == ROOT and b['rebuild'] == 0 and
          set(b['tags']) == {tag}, 'wrong formula version, path, rebuild, or platform')
    info = b['tags'][tag]
    stem = f'{name}--{version}.{tag}.bottle'
    filename = stem + '.tar.gz'
    check(files[0] == stem+'.json' and info['local_filename'] == filename and re.fullmatch('[0-9a-f]{64}',info['sha256']) and
          [n for n in members if n.endswith('.tar.gz')] == [filename] and 0 < z.getinfo(filename).file_size <= 2**31,
          'wrong bottle filename or digest')
    with z.open(filename) as stream:
        check(hashlib.file_digest(stream,'sha256').hexdigest() == info['sha256'], 'bottle byte mismatch')
    for skipped in [n for n in members if n.startswith('skipped_or_failed_formulae-')]:
        check(z.getinfo(skipped).file_size <= 16384 and not z.read(skipped).strip(), 'skipped or failed formula')
    if directory is not None:
        (directory/files[0]).write_bytes(raw)
        with z.open(filename) as src, (directory/filename).open('xb') as dst:
            shutil.copyfileobj(src,dst)
    cellar = info.get('cellar', b.get('cellar'))
    check(cellar in ('any','any_skip_relocation','/opt/homebrew/Cellar','/usr/local/Cellar','/home/linuxbrew/.linuxbrew/Cellar'), 'unsupported bottle cellar')
    tab=info['tab']
    check(isinstance(tab,dict) and tab and isinstance(tab.get('runtime_dependencies',[]),list), 'missing install tab')
    args=(z.getinfo(filename).file_size,info['installed_size'],','.join(info.get('path_exec_files') or []))
    install=install_hash(tab,*args)
    return version, info['sha256'], f['tap_git_revision'], cellar, install


def unpack(doc, api, gh, materialize=False):
    del gh
    layers, cellars, install, revisions, versions = {}, {}, {}, set(), set()
    for tag,(aid,digest) in doc['bundles'].items():
        check(type(aid) is int and aid > 0, 'invalid artifact ID')
        with tempfile.TemporaryFile() as archive:
            subprocess.run(['gh','api',f'repos/{REPO}/actions/artifacts/{aid}/zip'],check=True,stdout=archive)
            archive.seek(0)
            check('sha256:' + hashlib.file_digest(archive,'sha256').hexdigest() == digest, 'archive digest mismatch')
            with zipfile.ZipFile(archive) as z:
                v,layers[tag],rev,cellars[tag],install[tag] = inspect(z,doc,tag,Path.cwd() if materialize else None)
                revisions.add(rev)
                versions.add(v)
    check(len(versions) == len(revisions) == 1, 'mixed tested versions or checkouts')
    tested, = revisions
    if tested != doc['head']:
        parents = api('commits/' + tested)['parents']
        check(len(parents)==2 and parents[1]['sha'] == doc['head'], 'unrelated test merge')
    check(api(f"contents/{doc['path']}?ref={tested}")['sha'] == doc['blob'], 'tested checkout had different recipe')
    return dict(version=versions.pop(), layers=layers, cellars=cellars, install=install, tested=tested)
