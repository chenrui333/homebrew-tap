"""Render without write credentials; transfer verified OCI data, never execute a recipe, with them."""
import base64
import hashlib
import importlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.parse import urlencode

ctl = importlib.import_module('first-bottle')
from first_bottle_artifacts import ROOT, unpack


def render(doc):
    work = Path(os.environ['RUNNER_TEMP'])/'render-bottles'
    work.mkdir()
    os.chdir(work)
    ctl.require(unpack(doc,ctl.api,ctl.gh,True) == doc['bottles'], 'source bytes differ from receipt')
    path = Path(os.environ['TAP'])/doc['path']
    blob, source = ctl.recipe(doc['path'],doc['head'])
    ctl.require(blob == doc['blob'] and path.resolve() == path and path.read_bytes() == source, 'tap does not match original source')
    # --dry-run generates Homebrew's own OCI layout and manifest-pinned bottle stanza.
    # Homebrew requires nonempty package strings even in dry-run. These are not credentials.
    subprocess.run(['brew','pr-upload','--dry-run','--no-commit','--root-url='+ROOT],check=True,
                   env={**os.environ,'HOMEBREW_GITHUB_PACKAGES_USER':'dry-run','HOMEBREW_GITHUB_PACKAGES_TOKEN':'dry-run'})
    result = Path(os.environ['RUNNER_TEMP'])/'first-bottle-layout'
    result.mkdir()
    layout = work/'chenrui333/tap'/(path.stem+'--'+doc['bottles']['version'])
    layout.rename(result/'image')
    (result/'formula.rb').write_bytes(path.read_bytes())


def validate(doc, source, dest):
    layout = dest/'image'
    hashes = {p.name for p in (layout/'blobs/sha256').iterdir()}
    ctl.require(all(re.fullmatch('[a-f0-9]{64}',n) for n in hashes) and len(hashes) <= 16, 'unexpected OCI blob set')
    ctl.require(not any(p.is_symlink() for p in dest.rglob('*')), 'symlink in render output')
    def parse(path):
        ctl.require(path.stat().st_size <= 5*1024**2, 'oversized descriptor')
        return json.loads(path.read_bytes())
    def blob(descriptor, typ, as_json=True):
        ctl.require(descriptor['mediaType'] == 'application/vnd.oci.image.' + typ and not {'urls','data'}.intersection(descriptor) and
                    ctl.DIGEST.fullmatch(descriptor['digest']), 'invalid OCI descriptor')
        sha = descriptor['digest'][7:]
        path = layout/'blobs/sha256'/sha
        with path.open('rb') as f:
            ctl.require(path.stat().st_size == descriptor['size'] and hashlib.file_digest(f,'sha256').hexdigest() == sha, 'corrupt OCI content')
        return parse(path) if as_json else sha
    top, = parse(layout/'index.json')['manifests']
    index = blob(top,'index.v1+json')
    version = doc['bottles']['version']
    name = Path(doc['path']).stem
    expected = doc['bottles']['layers']
    actual = {}
    subjects = []
    for desc in index['manifests']:
        manifest = blob(desc,'manifest.v1+json')
        blob(manifest['config'],'config.v1+json')
        layer, = manifest['layers']
        sha = blob(layer,'layer.v1.tar+gzip',False)
        label = desc['annotations']['org.opencontainers.image.ref.name']
        tag = label.removeprefix(version+'.')
        filename = name+'--'+version+'.'+tag+'.bottle.tar.gz'
        ctl.require(tag in {*expected,'all'} and label == version+'.'+tag and tag not in actual and
                    layer['annotations']['org.opencontainers.image.title'] == filename and desc['annotations']['sh.brew.bottle.digest'] == sha, 'foreign layer')
        actual[tag] = sha
        subjects.append(sha+'  '+filename)
    ctl.require(actual == expected or (set(actual)=={'all'} and set(actual.values())==set(expected.values())), 'render changed source layers')
    formula = (dest/'formula.rb').read_text()
    pattern = r'^  bottle do\n    root_url "https://ghcr\.io/v2/chenrui333/tap"\n    manifest_sha256 "([a-f0-9]{64})"\n((?:    sha256 [^\n]+\n)+)  end\n\n'
    match = re.search(pattern,formula,re.M)
    ctl.require(match and (formula[:match.start()]+formula[match.end():]).encode() == source and
                'sha256:'+match[1] == top['digest'], 'not an exact bottle-only change')
    rows = {}
    for line in match[2].splitlines():
        row = re.fullmatch(r'    sha256 (?:cellar: (?::any(?:_skip_relocation)?|"/(?:usr/local|opt/homebrew|home/linuxbrew/\.linuxbrew)/Cellar"), +)?([a-z0-9_]+): +"([a-f0-9]{64})"',line)
        ctl.require(row and row[1] not in rows, 'unsafe or duplicate bottle DSL')
        rows[row[1]] = row[2]
    ctl.require(rows == actual, 'recipe differs from OCI index')
    return top['digest'],subjects


def registry(doc, dest, digest, subjects):
    name = Path(doc['path']).stem.replace('@','/').replace('+','x')
    pkg = 'chenrui333/tap/'+name
    uri = 'docker://ghcr.io/'+pkg+':'+doc['bottles']['version']
    with tempfile.TemporaryDirectory() as directory:
        auth = str(Path(directory)/'auth.json')
        subprocess.run(['skopeo','login','--authfile',auth,'--username',os.environ['GITHUB_ACTOR'],'--password-stdin','ghcr.io'],
                       input=os.environ['PACKAGE_TOKEN'].encode(),check=True)
        args = ['skopeo','inspect','--authfile',auth,'--raw',uri]
        found = subprocess.run(args,capture_output=True)
        if found.returncode:
            ctl.require(re.search(rb'(?:manifest unknown|name unknown|MANIFEST_UNKNOWN|NAME_UNKNOWN)',found.stderr,re.I),
                        'registry lookup failed; not treating failure as absence')
            subprocess.run(['skopeo','copy','--authfile',auth,'--all','--format','oci','--preserve-digests',
                            'oci:'+str(dest/'image'),uri],check=True)
        raw = subprocess.check_output(args) if found.returncode else found.stdout
        ctl.require('sha256:'+hashlib.sha256(raw).hexdigest() == digest, 'version tag conflicts; never replace it')
    # A private upload is not public availability. No authfile or GitHub credentials in these requests.
    url = 'https://ghcr.io/token?'+urlencode(dict(service='ghcr.io',scope='repository:'+pkg+':pull'))
    args = ['curl','--disable','-fsSL','--max-time','240','--proto','=https','--proto-redir','=https']
    token = json.loads(subprocess.check_output([*args,url]))['token']
    for endpoint,sha in [('manifests/',digest[7:]), *(('blobs/',s.split(' ',1)[0]) for s in subjects)]:
        with tempfile.TemporaryFile() as f:
            subprocess.run([*args,'-H','Authorization: Bearer '+token,'-H','Accept: application/vnd.oci.image.index.v1+json',
                            'https://ghcr.io/v2/'+pkg+'/'+endpoint+'sha256:'+sha], stdout=f,check=True)
            f.seek(0)
            ctl.require(hashlib.file_digest(f,'sha256').hexdigest() == sha, 'anonymous bytes differ from qualified artifact')


def admission(doc):
    p, original = ctl.verified(doc['pr'])
    ctl.require(original == doc and (ctl.LABEL in ctl.labels(p) or os.getenv('MANUAL') == 'true'), 'changed or retired receipt')
    main = ctl.api('git/ref/heads/main')['object']['sha']
    blob, source = ctl.recipe(doc['path'],main)
    ctl.require(blob == doc['blob'], 'main recipe changed; refuse stale metadata')
    return main,source


def metadata(doc, dest, digest, base):
    pr = doc['pr']
    name = Path(doc['path']).stem
    branch = f'automation/first-bottle/{pr}-{doc["head"]}'
    # Create-only Git reference: no force/update path, even on duplicate delivery.
    content = (dest/'formula.rb').read_bytes()
    blob = ctl.api('git/blobs','POST',dict(content=base64.b64encode(content).decode(),encoding='base64'))['sha']
    refs = ctl.api('git/matching-refs/heads/'+branch)
    if not refs:
        tree = ctl.api('git/trees','POST',dict(base_tree=ctl.api('git/commits/'+base)['tree']['sha'],tree=[dict(path=doc['path'],mode='100644',type='blob',sha=blob)]))['sha']
        msg = name+': add first bottle metadata\n\nSigned-off-by: github-actions[bot] <41898282+github-actions[bot]@users.noreply.github.com>'
        commit = ctl.api('git/commits','POST',dict(message=msg,tree=tree,parents=[base],author=dict(name='github-actions[bot]',email='41898282+github-actions[bot]@users.noreply.github.com')))['sha']
        ctl.api('git/refs','POST',dict(ref='refs/heads/'+branch,sha=commit))
    else:
        ctl.require(len(refs)==1 and refs[0]['ref']=='refs/heads/'+branch, 'branch namespace collision')
        head = ctl.api('commits/'+refs[0]['object']['sha'])
        ctl.require(len(head['parents'])==1 and len(head['files'])==1 and head['files'][0]['filename']==doc['path'] and
                    head['files'][0]['sha']==blob and ctl.recipe(doc['path'],head['parents'][0]['sha'])[0]==doc['blob'], 'existing metadata branch differs; never overwrite it')
    prs = ctl.api(f'pulls?state=all&base=main&head=chenrui333:{branch}&per_page=2')
    if prs:
        ctl.require(len(prs)==1 and prs[0]['state']=='open', 'existing metadata PR closed; inspect before recovery')
        print('Review:',prs[0]['html_url'])
        return
    body = (f"Source #{pr}, blob {doc['blob']}, [tested run](https://github.com/{ctl.REPO}/actions/runs/{doc['run']}/attempts/{doc['attempt']}).\n\n"
            f'Anonymous OCI index and layer bytes verified: {digest}. Compare the current main recipe blob with the source above before review/merge. '
            'Close instead of rebasing over changed recipe bytes. No auto-merge or publication labels.')
    result = ctl.api('pulls','POST',dict(head=branch,base='main',draft=True,title=name+': add first bottle metadata',body=body))
    print('Review:',result['html_url'])


if __name__ == '__main__':
    doc = json.loads(os.environ['RECEIPT'])
    dest = Path(os.environ['RUNNER_TEMP'])/'first-bottle-layout'
    if sys.argv[1]=='render':
        render(doc)
    else:
        base,source = admission(doc)
        digest,subjects = validate(doc,source,dest)
        if sys.argv[1]=='inspect':
            (dest.parent/'subjects.txt').write_text('\n'.join(subjects)+'\n')
        elif sys.argv[1]=='publish':
            registry(doc,dest,digest,subjects)
        elif sys.argv[1]=='metadata':
            metadata(doc,dest,digest,base)
