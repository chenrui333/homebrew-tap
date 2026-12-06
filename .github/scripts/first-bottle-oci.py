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
from first_bottle_artifacts import ROOT, install_hash, unpack


def render(doc):
    work = Path(os.environ['RUNNER_TEMP'])/'render-bottles'
    work.mkdir()
    os.chdir(work)
    ctl.require(unpack(doc,ctl.api,ctl.gh,True) == doc['bottles'], 'source bytes differ from receipt')
    path = Path(os.environ['TAP']).resolve()/doc['path']
    blob, source = ctl.recipe(doc['path'],doc['head'])
    ctl.require(blob == doc['blob'] and path.resolve() == path, 'tap does not match original source')
    # Render the immutable input, including on recovery after the metadata PR already merged.
    path.write_bytes(source)
    # Keep a platform's own install tab even for byte-identical tarballs. The normal :all
    # optimization can select just one platform's metadata despite different dependencies.
    subprocess.run(['brew','bottle','--merge','--write','--no-commit','--no-all-checks','--root-url='+ROOT,
                    *sorted(p.name for p in work.glob('*.bottle.json'))],check=True)
    # Use Homebrew's native OCI layout builder, without merging the tags again, committing,
    # or talking to GHCR. The required nonempty package strings are not credentials.
    subprocess.run(['brew','pr-upload','--dry-run','--upload-only','--root-url='+ROOT],check=True,
                   env={**os.environ,'HOMEBREW_GITHUB_PACKAGES_USER':'dry-run','HOMEBREW_GITHUB_PACKAGES_TOKEN':'dry-run'})
    result = Path(os.environ['RUNNER_TEMP'])/'first-bottle-layout'
    result.mkdir()
    layout = work/'chenrui333/tap'/(path.stem+'--'+doc['bottles']['version'])
    layout.rename(result/'image')
    top, = json.loads((result/'image/index.json').read_bytes())['manifests']
    digest=top['digest']
    ctl.require(ctl.DIGEST.fullmatch(digest), 'missing Homebrew image index')
    root_line=f'    root_url "{ROOT}"\n'.encode()
    rendered=path.read_bytes()
    ctl.require(rendered.count(root_line)==1,'could not locate unique Homebrew bottle root')
    (result/'formula.rb').write_bytes(rendered.replace(root_line,root_line+f'    manifest_sha256 "{digest[7:]}"\n'.encode()))


def validate(doc, source, dest):
    layout = dest/'image'
    hashes = {p.name for p in (layout/'blobs/sha256').iterdir()}
    ctl.require(all(re.fullmatch('[a-f0-9]{64}',n) for n in hashes) and len(hashes) <= 16, 'unexpected OCI blob set')
    ctl.require(not any(p.is_symlink() for p in dest.rglob('*')), 'symlink in render output')
    def pairs(items):
        keys = [k.casefold() for k,_ in items]
        ctl.require(len(keys)==len(set(keys)), 'ambiguous OCI JSON keys')
        return dict(items)
    def keys(obj, allowed, required=()):
        ctl.require(isinstance(obj,dict) and set(required)<=obj.keys()<=set(allowed),'unsupported OCI fields')
    def parse(path):
        ctl.require(path.stat().st_size <= 5*1024**2, 'oversized descriptor')
        return json.loads(path.read_bytes(),object_pairs_hook=pairs)
    consumed = set()
    def blob(descriptor, typ, as_json=True):
        keys(descriptor,('mediaType','digest','size','annotations','platform'),('mediaType','digest','size'))
        if 'annotations' in descriptor:
            ctl.require(all(isinstance(v,str) for v in descriptor['annotations'].values()),'unexpected annotation value')
        if 'platform' in descriptor:
            keys(descriptor['platform'],('os','architecture','os.version'))
        ctl.require(descriptor['mediaType'] == 'application/vnd.oci.image.' + typ and not {'urls','data'}.intersection(descriptor) and
                    ctl.DIGEST.fullmatch(descriptor['digest']), 'invalid OCI descriptor')
        sha = descriptor['digest'][7:]
        consumed.add(sha)
        path = layout/'blobs/sha256'/sha
        with path.open('rb') as f:
            ctl.require(path.stat().st_size == descriptor['size'] and hashlib.file_digest(f,'sha256').hexdigest() == sha, 'corrupt OCI content')
        return parse(path) if as_json else sha
    ctl.require(set(p.name for p in layout.iterdir())=={'oci-layout','index.json','blobs'} and
                set(p.name for p in (layout/'blobs').iterdir())=={'sha256'} and
                parse(layout/'oci-layout')=={'imageLayoutVersion':'1.0.0'}, 'unexpected OCI layout')
    root=parse(layout/'index.json')
    keys(root,('schemaVersion','manifests'),('schemaVersion','manifests'))
    top, = root['manifests']
    index = blob(top,'index.v1+json')
    keys(index,('schemaVersion','manifests','annotations'),('schemaVersion','manifests','annotations'))
    ctl.require(index['annotations']['org.opencontainers.image.title']=='chenrui333/tap/'+Path(doc['path']).stem and
                root['schemaVersion']==index['schemaVersion']==2, 'wrong package index')
    version = doc['bottles']['version']
    name = Path(doc['path']).stem
    expected = doc['bottles']['layers']
    actual = {}
    subjects = []
    for desc in index['manifests']:
        manifest = blob(desc,'manifest.v1+json')
        keys(manifest,('schemaVersion','config','layers','annotations'),('schemaVersion','config','layers'))
        ctl.require(manifest['schemaVersion']==2,'wrong manifest version')
        blob(manifest['config'],'config.v1+json')
        layer, = manifest['layers']
        sha = blob(layer,'layer.v1.tar+gzip',False)
        label = desc['annotations']['org.opencontainers.image.ref.name']
        tag = label.removeprefix(version+'.')
        filename = name+'--'+version+'.'+tag+'.bottle.tar.gz'
        ctl.require(tag in expected and label == version+'.'+tag and tag not in actual and
                    layer['annotations']['org.opencontainers.image.title'] == filename and desc['annotations']['sh.brew.bottle.digest'] == sha, 'foreign layer')
        # Homebrew can read either the index descriptor or the individual manifest to install a
        # bottle. Both need the SAME qualified tab (including runtime dependencies), paths and sizes.
        annotations=desc['annotations']
        child=manifest['annotations']
        ctl.require(all(child.get(k)==v for k,v in annotations.items()), 'child manifest disagrees with index')
        for attrs in (annotations,child):
            tab=json.loads(attrs['sh.brew.tab'],object_pairs_hook=pairs)
            fingerprint=install_hash(tab,attrs['sh.brew.bottle.size'],attrs['sh.brew.bottle.installed_size'],attrs.get('sh.brew.path_exec_files'))
            seals=doc['bottles']['install']
            platform=desc['platform']
            ctl.require(fingerprint==seals[tag], 'install tab, sizes or executable paths differ for '+tag)
            ctl.require(platform['os']==('linux' if tag.endswith('_linux') else 'darwin') and
                        platform['architecture']==('amd64' if tag=='x86_64_linux' else 'arm64'),'wrong OCI platform for '+tag)
        actual[tag] = sha
        subjects.append(sha+'  '+filename)
    ctl.require(actual == expected, 'render changed source layers')
    ctl.require(consumed==hashes, 'unreferenced OCI blobs')
    formula = (dest/'formula.rb').read_bytes().decode('utf-8')
    pattern = r'^  bottle do\n    root_url "https://ghcr\.io/v2/chenrui333/tap"\n    manifest_sha256 "([a-f0-9]{64})"\n((?:    sha256 [^\n]+\n)+)  end\n\n'
    match = re.search(pattern,formula,re.M)
    ctl.require(match and (formula[:match.start()]+formula[match.end():]).encode() == source and
                'sha256:'+match[1] == top['digest'], 'not an exact bottle-only change')
    # Parse (never evaluate) the proposed Ruby. Indentation is not Ruby scope: a heredoc,
    # method body or nested conditional can contain an identical-looking stanza.
    check_scope = '''require "ripper"
      ast = Ripper.sexp(STDIN.read) or abort "invalid recipe"
      line = Integer(ARGV.fetch(0))
      classes = ast.fetch(1).select { |n| n.first == :class }
      abort "not a top-level formula bottle block" unless classes.one? && classes.first.fetch(3).fetch(1).any? { |n|
        n.first == :method_add_block && n[1] == [:method_add_arg, [:fcall, [:@ident, "bottle", [line, 2]]], []]
      }'''
    subprocess.run(['ruby','--disable-gems','-e',check_scope,str(formula[:match.start()].count('\n')+1)],input=formula.encode(),check=True)
    rows = {}
    for line in match[2].splitlines():
        row = re.fullmatch(r'    sha256 +(?:cellar: :(any(?:_skip_relocation)?), +)?([a-z0-9_]+): +"([a-f0-9]{64})"',line)
        ctl.require(row and row[2] not in rows, 'unsafe or duplicate bottle DSL')
        cellars = doc['bottles']['cellars']
        cellar = cellars[row[2]]
        ctl.require(row[1]==cellar or (row[1] is None and cellar.startswith('/')), 'cellar changed')
        rows[row[2]] = row[3]
    ctl.require(rows == actual, 'recipe differs from OCI index')
    return top['digest'],subjects


def registry(doc, dest, digest, subjects, verify_only=False):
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
            ctl.require(not verify_only, 'merged metadata tag unavailable; refusing to recreate it during recovery')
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
    index=json.loads((dest/'image/blobs/sha256'/digest[7:]).read_bytes())
    for endpoint,sha in [('manifests/',digest[7:]), *(('manifests/',m['digest'][7:]) for m in index['manifests']), *(('blobs/',s.split(' ',1)[0]) for s in subjects)]:
        with tempfile.TemporaryFile() as f:
            probe = subprocess.run([*args,'-H','Authorization: Bearer '+token,'-H','Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json',
                                    'https://ghcr.io/v2/'+pkg+'/'+endpoint+'sha256:'+sha], stdout=f)
            ctl.require(probe.returncode == 0, 'anonymous access denied or unavailable; inspect package visibility without changing it automatically')
            f.seek(0)
            ctl.require(hashlib.file_digest(f,'sha256').hexdigest() == sha, 'anonymous bytes differ from qualified artifact')


def admission(doc):
    p, original = ctl.verified(doc['pr'])
    ctl.require(original == doc and (ctl.LABEL in ctl.labels(p) or os.getenv('MANUAL') == 'true'), 'changed or retired receipt')
    main = ctl.api('git/ref/heads/main')['object']['sha']
    return main,ctl.current_source(doc,main)


def check_tip(doc,base,blob,sha):
    head = ctl.api('commits/'+sha)
    ctl.require(len(head['parents'])==1 and len(head['files'])==1 and
                (head['files'][0]['filename'],head['files'][0]['status'],head['files'][0]['sha'])==(doc['path'],'modified',blob),
                'existing metadata tip differs; never overwrite it')
    parent = head['parents'][0]['sha']
    ancestry = ctl.api(f'compare/{parent}...{base}?per_page=1')
    ctl.require(ancestry['merge_base_commit']['sha']==parent and ctl.recipe(doc['path'],parent)[0]==doc['blob'],
                'metadata tip contains unrelated ancestry')


def check_proposal(doc,base,blob,existing):
    check_tip(doc,base,blob,existing['head']['sha'])
    files=ctl.api(f"pulls/{existing['number']}/files?per_page=2")
    ctl.require(len(files)==1 and (files[0]['filename'],files[0]['sha'],files[0]['status'])==(doc['path'],blob,'modified'),
                'full metadata PR diff changed')
    if existing['merged']:
        ctl.require(ctl.recipe(doc['path'],base)[0]==blob and ctl.recipe(doc['path'],existing['merge_commit_sha'])[0]==blob,
                    'merged metadata is not exactly the verified bytes on main')
    else:
        ctl.require(existing['state']=='open' and existing['draft'] and ctl.recipe(doc['path'],base)[0]==doc['blob'],
                    'metadata PR closed, no longer a draft, or source changed; inspect before recovery')


def live_target(doc,dest):
    p = ctl.api(f"pulls/{doc['pr']}")
    ctl.require(p['merged'] and not {'in progress','CI-hold-published-head'}.intersection(ctl.labels(p)) and
                (ctl.LABEL in ctl.labels(p) or os.getenv('MANUAL')=='true'), 'held or retired intake')
    base = ctl.api('git/ref/heads/main')['object']['sha']
    content=(dest/'formula.rb').read_bytes()
    blob=hashlib.sha1(f'blob {len(content)}\0'.encode()+content).hexdigest()
    existing=ctl.proposal(doc)
    if existing:
        check_proposal(doc,base,blob,existing)
        # Never write a tag a second time once a coherent metadata proposal exists.
        kind='merged' if existing['merged'] else 'draft'
        return base,f"{kind}:{existing['number']}:{existing['head']['sha']}"
    ctl.require(ctl.recipe(doc['path'],base)[0]==doc['blob'],'main changed since source admission')
    branch=ctl.branch_for(doc)
    refs=ctl.api('git/matching-refs/heads/'+branch)
    if refs:
        ctl.require(len(refs)==1 and refs[0]['ref']=='refs/heads/'+branch, 'orphan branch namespace collision')
        check_tip(doc,base,blob,refs[0]['object']['sha'])
        return base,'orphan:'+refs[0]['object']['sha']
    return base,'fresh'


def metadata(doc, dest, digest, base, mode):
    pr = doc['pr']
    name = Path(doc['path']).stem
    branch = ctl.branch_for(doc)
    # Create-only Git reference: no force/update path, even on duplicate delivery.
    content = (dest/'formula.rb').read_bytes()
    blob = hashlib.sha1(f'blob {len(content)}\0'.encode()+content).hexdigest()
    existing = ctl.proposal(doc)
    if existing:
        kind='merged' if existing['merged'] else 'draft'
        ctl.require(mode==f"{kind}:{existing['number']}:{existing['head']['sha']}",'metadata proposal changed during verification')
        check_proposal(doc,base,blob,existing)
        print('Review:',existing['html_url'])
        return
    ctl.require(ctl.recipe(doc['path'],base)[0]==doc['blob'], 'main changed; do not open metadata PR')
    refs = ctl.api('git/matching-refs/heads/'+branch)
    if not refs:
        ctl.require(mode=='fresh','verified metadata branch was removed')
        ctl.require(ctl.api('git/blobs','POST',dict(content=base64.b64encode(content).decode(),encoding='base64'))['sha']==blob,'Git object differs')
        tree = ctl.api('git/trees','POST',dict(base_tree=ctl.api('git/commits/'+base)['tree']['sha'],tree=[dict(path=doc['path'],mode='100644',type='blob',sha=blob)]))['sha']
        msg = name+': add first bottle metadata\n\nSigned-off-by: github-actions[bot] <41898282+github-actions[bot]@users.noreply.github.com>'
        commit = ctl.api('git/commits','POST',dict(message=msg,tree=tree,parents=[base],author=dict(name='github-actions[bot]',email='41898282+github-actions[bot]@users.noreply.github.com')))['sha']
        ctl.api('git/refs','POST',dict(ref='refs/heads/'+branch,sha=commit))
    else:
        ctl.require(len(refs)==1 and refs[0]['ref']=='refs/heads/'+branch, 'branch namespace collision')
        commit=refs[0]['object']['sha']
        ctl.require(mode=='orphan:'+commit,'metadata branch changed during verification')
        check_tip(doc,base,blob,commit)
    body = (f"Source #{pr}, blob {doc['blob']}, [tested run](https://github.com/{ctl.REPO}/actions/runs/{doc['run']}/attempts/{doc['attempt']}).\n\n"
            f'Anonymous OCI index and layer bytes verified: {digest}. Compare the current main recipe blob with the source above before review/merge. '
            'Close instead of rebasing over changed recipe bytes. No auto-merge or publication labels.')
    result = ctl.api('pulls','POST',dict(head=branch,base='main',draft=True,title=name+': add first bottle metadata',body=body))
    created=ctl.api(f"pulls/{result['number']}")
    ctl.require(ctl.same(created) and created['head']['sha']==commit and created['head']['ref']==branch and created['draft'] and created['changed_files']==1,'created metadata PR tip or state changed')
    check_proposal(doc,ctl.api('git/ref/heads/main')['object']['sha'],blob,created)
    print('Review:',created['html_url'])


if __name__ == '__main__':
    doc = json.loads(os.environ['RECEIPT'])
    dest = Path(os.environ['RUNNER_TEMP'])/'first-bottle-layout'
    if sys.argv[1]=='render':
        render(doc)
    else:
        cmd = sys.argv[1]
        plan = dest.parent/'first-bottle-verified.json'
        if cmd=='inspect':
            base,source = admission(doc)
            digest,subjects = validate(doc,source,dest)
            _,mode=live_target(doc,dest)
            ctl.out('verify_only',str(mode!='fresh').lower())
            plan.write_text(json.dumps(dict(receipt=doc,digest=digest,subjects=subjects,mode=mode,
                recipe=hashlib.sha256((dest/'formula.rb').read_bytes()).hexdigest())))
            (dest.parent/'subjects.txt').write_text('\n'.join(subjects)+'\n')
        else:
            # No untrusted process runs in this job. Revalidate live state, not the large sealed layers.
            verified=json.loads(plan.read_bytes())
            ctl.require(verified['receipt']==doc and verified['recipe']==hashlib.sha256((dest/'formula.rb').read_bytes()).hexdigest(), 'render plan changed')
            # Recheck archive availability/receipt and the live target at both external write boundaries.
            admission(doc)
            base,mode=live_target(doc,dest)
            ctl.require(mode==verified['mode'],'proposal or branch changed since inspection; refuse to switch write modes')
            if cmd=='publish':
                registry(doc,dest,verified['digest'],verified['subjects'],mode!='fresh')
            elif cmd=='metadata':
                metadata(doc,dest,verified['digest'],base,mode)
            else:
                raise ValueError('unknown operation')
