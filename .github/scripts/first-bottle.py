"""Source-first intake controller. No Homebrew, checkout of PR code, or registry access here."""
import base64
import hashlib
import io
import zipfile
import json
import os
import re
import subprocess
import sys
from pathlib import Path

REPO = 'chenrui333/homebrew-tap'
LABEL = 'CI-first-bottle'
ISSUE = 'bottle-publish-issue'
WORK = 'homebrew-tap/first-bottle-worker'
PREFIX = 'First-bottle-v1: '
PATH = re.compile(r'Formula/(?:[a-z0-9]/)?[a-z0-9][a-z0-9._+-]*(?:@[a-z0-9][a-z0-9._+-]*)?\.rb')
SHA = re.compile('[0-9a-f]{40}')
DIGEST = re.compile('sha256:[0-9a-f]{64}')
PLATFORMS = {'ubuntu-24.04': 'x86_64_linux', 'ubuntu-24.04-arm': 'arm64_linux',
             'macos-15': 'arm64_sequoia', 'macos-26': 'arm64_tahoe'}
EXCLUDE = {'CI-hold-published-head', 'in progress', 'CI-syntax-only', 'CI-no-bottles',
           'CI-published-bottle-commits', 'pr-pull'}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def gh(*args, data=None, token=None):
    env = os.environ if not token else {**os.environ, 'GH_TOKEN': token}
    return subprocess.check_output(['gh', *args], input=data, env=env)


def api(path, method='GET', data=None, token=None):
    args = ['api', '-X', method, f'repos/{REPO}/{path}']
    raw = gh(*args, *(['--input', '-'] if data is not None else []),
             data=json.dumps(data).encode() if data is not None else None, token=token)
    return json.loads(raw) if raw.strip() else None


def out(k, v):
    with open(os.environ['GITHUB_OUTPUT'], 'a') as f:
        print(f'{k}={v}', file=f)


def labels(p):
    return {i['name'] for i in p['labels']}


def same(p):
    return (p['head']['repo'] or {}).get('full_name') == REPO and p['base']['repo']['full_name'] == REPO and p['base']['ref'] == 'main'


def shape(p):
    return (same(p) and p['changed_files'] == 1 and p['user']['type'] != 'Bot' and
            p['state'] == 'open' and not p['draft'] and not EXCLUDE.intersection(labels(p)) and
            not p['head']['ref'].startswith('automation/first-bottle/') and p['head']['ref'] != 'main' and
            not re.search(r'[$' + chr(96) + r';]', p['title']))


def addition(p):
    files = api(f"pulls/{p['number']}/files?per_page=2")
    if len(files) != 1 or files[0]['status'] != 'added' or not PATH.fullmatch(files[0]['filename']):
        return None
    return files[0]


def recipe(path, ref):
    item = api(f'contents/{path}?ref={ref}')
    require(item['type'] == 'file' and item['path'] == path and item['encoding'] == 'base64', 'unexpected recipe object')
    return item['sha'], base64.b64decode(item['content'])


def files_for(p):
    f = addition(p) if shape(p) else None
    if f:
        blob, text = recipe(f['filename'], p['head']['sha'])
        if blob == f['sha'] and not re.search(rb'^\s*bottle\s+(?:do|\{)', text, re.M):
            return f
    return None


def add_label(pr, label):
    api(f'issues/{pr}/labels', 'POST', {'labels': [label]})


def route(pr):
    p = api(f'pulls/{pr}')
    require(p['head']['sha'] == os.environ['HEAD'], 'superseded label-pr job')
    if not files_for(p):
        if LABEL in labels(p):
            api(f'issues/{pr}/labels/{LABEL}', 'DELETE')
        return
    # Provision only the new queue label. Never rewrite an existing label.
    if LABEL not in labels(p):
        r = subprocess.run(['gh', 'label', 'create', LABEL, '--repo', REPO, '--color', '1d76db',
                            '--description', 'Qualified source-first intake or pending first publication'], capture_output=True)
        if r.returncode:
            api(f'labels/{LABEL}')  # A concurrent intake may have created it.
    add_label(pr, LABEL)
    out('source', 'true')


def collection(page, key):
    values = page[key]
    require(len(values) == page['total_count'] == len({v['id'] for v in values}), f'incomplete {key} (one page maximum)')
    return values


def newest(head):
    rows = collection(api(f'actions/workflows/tests.yml/runs?head_sha={head}&per_page=100'), 'workflow_runs')
    return max(rows, key=lambda r: (r['created_at'], r['id']))


def inventory(p, f, r, jobs, arts):
    head = p['head']['sha']
    require(r['status'] == 'completed' and r['conclusion'] == 'success' and r['event'] == 'pull_request' and
            r['path'] == '.github/workflows/tests.yml' and r['head_sha'] == head and
            r['head_branch'] == p['head']['ref'] and r['head_repository']['full_name'] == r['repository']['full_name'] == REPO,
            'not a successful matching source run')
    require(all(j['run_id'] == r['id'] and j['run_attempt'] == r['run_attempt'] and j['conclusion'] == 'success' for j in jobs),
            'need a complete green attempt; rerun all jobs, not failed jobs only')
    by_name = {j['name']: j for j in jobs}
    require({'tap-syntax', 'set-environment', 'formula-conclusion', 'label-pr'} <= by_name.keys() and
            any(s['name'] == f"Route PR #{p['number']} at {head}" and s['conclusion'] == 'success' for s in by_name['label-pr']['steps']),
            'absent PR-specific source qualification')
    builds = {j['labels'][0]: j for j in jobs if j['name'].startswith('build-formula (') and len(j['labels']) == 1}
    require(set(builds) in ({'ubuntu-24.04','ubuntu-24.04-arm'},{'macos-15','macos-26'},set(PLATFORMS)) and
            len(builds) == sum(j['name'].startswith('build-formula') for j in jobs), 'unsupported or incomplete build matrix')
    require(not any(a['name'].startswith('failed-bottles') and a['created_at'] >= r['run_started_at'] for a in arts), 'failed platform artifact')
    bundles = {}
    for runner, job in sorted(builds.items()):
        candidates = [a for a in arts if a['name'] == 'bottles_' + runner and job['started_at'] <= a['created_at'] <= job['completed_at']]
        require(len(candidates) == 1, 'missing or ambiguous artifact for ' + runner)
        a, = candidates
        require(a['workflow_run']['id'] == r['id'] and a['workflow_run']['head_sha'] == head and not a['expired'] and
                DIGEST.fullmatch(a['digest']) and 0 < a['size_in_bytes'] <= 2**31, 'expired, oversized or unbound archive')
        bundles[PLATFORMS[runner]] = [a['id'], a['digest']]
    return dict(pr=p['number'], head=head, path=f['filename'], blob=f['sha'], run=r['id'], attempt=r['run_attempt'], bundles=bundles)


def collect(p, f, r):
    rid, att = r['id'], r['run_attempt']
    jobs = collection(api(f'actions/runs/{rid}/attempts/{att}/jobs?per_page=100'), 'jobs')
    arts = collection(api(f'actions/runs/{rid}/artifacts?per_page=100'), 'artifacts')
    return inventory(p, f, r, jobs, arts)


def wire(doc):
    return json.dumps(doc, sort_keys=True, separators=(',', ':'))


def status(sha, context, state, desc):
    api(f'statuses/{sha}', 'POST', dict(context=context, state=state, description=desc,
        target_url=f"https://github.com/{REPO}/actions/runs/{os.environ['GITHUB_RUN_ID']}"))


def ready(pr):
    checks = json.loads(gh('pr', 'checks', str(pr), '--repo', REPO, '--json', 'name,bucket,workflow'))
    checks = [c for c in checks if c['workflow'] not in ('brew formula-merge', 'brew pr-pull') and c['name'] != 'merge-ready']
    return ({'tap-syntax','formula-conclusion'} <= {c['name'] for c in checks if c['bucket'] == 'pass'} and
            all(c['bucket'] in ('pass', 'skipping') for c in checks) and
            json.loads(gh('pr','view',str(pr),'--repo',REPO,'--json','reviewDecision'))['reviewDecision'] not in ('CHANGES_REQUESTED','REVIEW_REQUIRED'))


def prepare(pr):
    p = api(f'pulls/{pr}')
    if not shape(p) or LABEL not in labels(p) or p['head']['sha'] != os.environ['HEAD']:
        return
    f = files_for(p)
    require(f, 'not a bottle-free single addition')
    r = newest(p['head']['sha'])
    if r['status'] != 'completed' or not ready(pr):
        print('Waiting for current source checks/review; no merge.')
        return
    doc = collect(p,f,r)
    # Inspect the exact archives, not just a green test-bot exit or a bottles_* name.
    from first_bottle_artifacts import unpack
    doc['bottles'] = unpack(doc, api, gh, materialize=False)
    (Path(os.environ['RUNNER_TEMP'])/'receipt.json').write_text(wire(doc))
    out('qualified','true')


def merge(pr):
    doc = json.loads((Path(os.environ['RUNNER_TEMP'])/'receipt.json').read_text())
    doc['controller'] = [int(os.environ['GITHUB_RUN_ID']),int(os.environ['GITHUB_RUN_ATTEMPT']),int(os.environ['INTENT_ID']),os.environ['INTENT_DIGEST'].removeprefix('sha256:')]
    if 'CI-no-fail-fast' not in labels(api(f'pulls/{pr}')):
        add_label(pr,'CI-no-fail-fast')
    p = api(f'pulls/{pr}')
    current = newest(doc['head'])
    if not shape(p) or not {LABEL,'CI-no-fail-fast'} <= labels(p) or p['head']['sha'] != doc['head'] or not ready(pr):
        return
    require((current['id'],current['run_attempt'],current['conclusion']) == (doc['run'],doc['attempt'],'success'), 'source attempt changed')
    gh('pr','merge',str(pr),'--repo',REPO,'--merge','--match-head-commit',doc['head'],'--body', PREFIX + wire(doc))


def verified(pr):
    p = api(f'pulls/{pr}')
    require(same(p) and p['merged'] and p['changed_files'] == 1 and not {'in progress','CI-hold-published-head'}.intersection(labels(p)), 'not an unheld, merged same-repository intake')
    m = api('commits/' + p['merge_commit_sha'])
    require(len(m['parents']) == 2 and m['parents'][1]['sha'] == p['head']['sha'], 'not the original two-parent merge')
    lines = [l[len(PREFIX):] for l in m['commit']['message'].splitlines() if l.startswith(PREFIX)]
    require(len(lines) == 1, 'missing or ambiguous receipt')
    doc = json.loads(lines[0])
    f = addition(p)
    require(f and (doc['pr'],doc['head'],doc['path'],doc['blob']) == (pr,p['head']['sha'],f['filename'],f['sha']), 'PR or source mismatch')
    require(len(m['files']) == 1 and (m['files'][0]['status'],m['files'][0]['filename'],m['files'][0]['sha']) == ('added',doc['path'],doc['blob']), 'merge changed the qualified recipe')
    run, attempt, aid, digest = doc['controller']
    require(all(type(n) is int and n>0 for n in (run,attempt,aid)) and re.fullmatch('[0-9a-f]{64}',digest), 'invalid controller identity')
    controller = api(f'actions/runs/{run}/attempts/{attempt}')
    require(controller['repository']['full_name'] == REPO and controller['path'] == '.github/workflows/formula-merge.yml' and
            controller['event'] in ('pull_request_target','workflow_run','workflow_dispatch') and
            (controller['event'] != 'workflow_dispatch' or controller['head_branch'] == 'main'), 'not a default-branch merge controller')
    a = api(f'actions/artifacts/{aid}')
    require(a['workflow_run']['id']==run and a['name']==f'first-bottle-intent-{run}-{attempt}-{pr}' and a['digest']=='sha256:'+digest and
            not a['expired'] and 0<a['size_in_bytes']<32768, 'controller artifact unavailable or unrelated')
    archive = gh('api',f'repos/{REPO}/actions/artifacts/{aid}/zip')
    require(hashlib.sha256(archive).hexdigest()==digest, 'invalid controller archive digest')
    with zipfile.ZipFile(io.BytesIO(archive)) as z:
        require(z.namelist()==['receipt.json'] and z.getinfo('receipt.json').file_size<32768 and
                z.read('receipt.json') == wire({k:v for k,v in doc.items() if k!='controller'}).encode(), 'receipt not issued by controller')
    rid, att = doc['run'], doc['attempt']
    require(type(rid) is int and type(att) is int and min(rid,att)>0, 'invalid source run')
    r = api(f'actions/runs/{rid}/attempts/{att}')
    require(collect(p,f,r) == {k:v for k,v in doc.items() if k not in ('bottles','controller')}, 'original attempt/artifact inventory changed')
    return p, doc


def select():
    if os.getenv('PR'):
        return int(os.environ['PR'])
    # Oldest first. A closed, unmerged PR is retired, not dispatched indefinitely.
    issues = api(f'issues?state=closed&labels={LABEL}&sort=created&direction=asc&per_page=1')
    return issues[0]['number'] if issues else None


def retire(pr):
    if LABEL in labels(api(f'pulls/{pr}')):
        api(f'issues/{pr}/labels/{LABEL}', 'DELETE')


def claim(pr):
    p = api(f'pulls/{pr}')
    if not p['merged']:
        if p['state'] == 'closed':
            retire(pr)
        return
    require(LABEL in labels(p) or os.getenv('MANUAL') == 'true', 'not a pending intake')
    sha = p['merge_commit_sha']
    # This is a per-merge budget, not per workflow run. Claim BEFORE touching archives or GHCR.
    history = api(f'commits/{sha}/statuses?per_page=100')
    require(len(history) < 100, 'status history truncated; inspect manually')
    records = [s for s in history if s['context'] == WORK and s['creator']['login'] == 'github-actions[bot]']
    if records and records[0]['state'] == 'success':
        retire(pr)
        return
    count = sum(s['state'] == 'pending' for s in records)
    if count >= 3 and os.getenv('MANUAL') != 'true':
        add_label(pr, ISSUE)
        retire(pr)
        raise ValueError('automatic attempts exhausted; inspect original PR and dispatch explicitly')
    status(sha, WORK, 'pending', 'Validating original receipt and publishing attempt ' + str(count+1))
    out('pr',pr)
    out('merge',sha)
    out('last',str(count+1 >= 3).lower())
    p,doc = verified(pr)
    main = api('git/ref/heads/main')['object']['sha']
    require(recipe(doc['path'],main)[0] == doc['blob'], 'recipe changed since intake; do not attach stale bottles')
    out('receipt',wire(doc))


def finish(pr):
    ok = os.environ['RESULT'] == 'success'
    sha = os.environ['MERGE']
    require(SHA.fullmatch(sha) and api(f'pulls/{pr}')['merge_commit_sha'] == sha, 'merge changed')
    status(sha,WORK,'success' if ok else 'failure','Verified public bytes and opened review PR' if ok else 'Not published for install: inspect job log and recovery policy')
    if ok or os.environ.get('LAST') == 'true':
        if not ok:
            add_label(pr, ISSUE)
        retire(pr)


if __name__ == '__main__':
    require(os.environ['GITHUB_REPOSITORY'] == REPO, 'wrong repository')
    command = sys.argv[1]
    pr = select() if command == 'claim' else int(os.environ['PR'])
    if pr:
        {'route': route, 'prepare': prepare, 'merge': merge, 'claim': claim, 'finish': finish}[command](pr)
