import copy
import hashlib
import importlib
import io
import json
import os
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import Mock, patch

ctl = importlib.import_module('first-bottle')
oci = importlib.import_module('first-bottle-oci')
from first_bottle_artifacts import inspect, install_hash, ROOT


class SourceFirst(unittest.TestCase):
    def setUp(self):
        self.p = dict(number=37, head=dict(ref='add-example',repo=dict(full_name=ctl.REPO),sha='a'*40),
                      base=dict(ref='main',repo=dict(full_name=ctl.REPO)), user=dict(type='User'),state='open',
                      changed_files=1,draft=False,labels=[],title='example 1.0 (new formula)')
        self.file = dict(filename='Formula/e/example.rb',status='added',sha='b'*40)
        self.run = dict(id=123,run_attempt=2,head_sha='a'*40,head_branch='add-example',head_repository=dict(full_name=ctl.REPO),
                        repository=dict(full_name=ctl.REPO),event='pull_request',path='.github/workflows/tests.yml',status='completed',
                        conclusion='success',run_started_at='2026-10-03T00:00:00Z')
        self.jobs = [dict(name=n,run_id=123,run_attempt=2,conclusion='success',steps=[dict(name='Route PR #37 at '+'a'*40,conclusion='success')])
                     for n in ['tap-syntax','set-environment','formula-conclusion','label-pr']]
        self.arts = []
        for idx,runner in enumerate(['ubuntu-24.04','ubuntu-24.04-arm']):
            self.jobs.append(dict(self.jobs[0],name='build-formula ('+runner+')', labels=[runner],
                                  started_at='2026-10-03T00:00:00Z',completed_at='2026-10-03T00:05:00Z'))
            self.arts.append(dict(id=idx+10,name='bottles_'+runner,created_at='2026-10-03T00:04:00Z',expired=False,
                                  size_in_bytes=456,workflow_run=dict(id=123,head_sha='a'*40),digest='sha256:'+str(idx)*64))

    def test_only_plain_same_repo_additions_route(self):
        with patch.object(ctl,'api',return_value=[self.file]), patch.object(ctl,'recipe',return_value=('b'*40,b'class Example < Formula\nend\n')):
            self.assertEqual(ctl.files_for(self.p),self.file)
            for label in ctl.EXCLUDE:
                self.assertIsNone(ctl.files_for(dict(self.p,labels=[dict(name=label)])))
            for override in [dict(draft=True),dict(changed_files=2),dict(head=dict(ref='feature',repo=dict(full_name='other/fork')))]:
                self.assertIsNone(ctl.files_for(dict(self.p,**override)))
            for status in ['modified','renamed','deleted']:
                with patch.object(ctl,'api',return_value=[dict(self.file,status=status)]):
                    self.assertIsNone(ctl.files_for(self.p))

    def test_full_green_attempt_selects_one_immutable_artifact_per_job(self):
        args = (self.p,self.file,self.run,self.jobs,self.arts)
        self.assertEqual(ctl.inventory(*args)['bundles']['arm64_linux'],[11,'sha256:'+'1'*64])
        for replacement in [[], self.arts[:1], self.arts+self.arts[:1], [dict(self.arts[0],expired=True),self.arts[1]],
                            self.arts+[dict(self.arts[0],name='failed-bottles_ubuntu-24.04')],
                            [dict(self.arts[0],created_at='2026-09-30T00:00:00Z'),self.arts[1]]]:
            with self.assertRaises(ValueError): ctl.inventory(*args[:-1],replacement)
        for change in [dict(conclusion='failure'),dict(run_attempt=1),dict(steps=[])]:
            jobs=copy.deepcopy(self.jobs)
            jobs[3].update(change)
            with self.assertRaises(ValueError): ctl.inventory(*args[:3],jobs,self.arts)

    def test_zip_binds_exact_packaged_bytes_and_forbids_path_substitution(self):
        tag='arm64_linux'
        stem='example--1.0.'+tag+'.bottle'
        tar=b'qualified test bytes'
        sha=hashlib.sha256(tar).hexdigest()
        doc=dict(path=self.file['filename'])
        f=dict(name='example',pkg_version='1.0',path='Library/Taps/chenrui333/homebrew-tap/'+doc['path'],
               tap_git_path=doc['path'],tap_git_revision='c'*40)
        for tarbytes,local,extra,ok in [(tar,stem+'.tar.gz',False,True),(b'other',stem+'.tar.gz',False,False),
                                        (tar,'../other.tar.gz',False,False),(tar,stem+'.tar.gz',True,False)]:
            archive=io.BytesIO()
            with zipfile.ZipFile(archive,'w') as z:
                z.writestr(stem+'.json',json.dumps({'chenrui333/tap/example':dict(formula=f,bottle=dict(root_url=ROOT,rebuild=0,cellar='any',
                           tags={tag:dict(local_filename=local,sha256=sha,installed_size=19,tab=dict(runtime_dependencies=[]))}))}))
                z.writestr(stem+'.tar.gz',tarbytes)
                if extra: z.writestr('../foreign','outside')
            with zipfile.ZipFile(archive) as z:
                if ok: self.assertEqual(inspect(z,doc,tag)[:4],('1.0',sha,'c'*40,'any'))
                else:
                    with self.assertRaises(ValueError): inspect(z,doc,tag)

    def test_worker_cannot_attach_metadata_after_later_recipe_edit(self):
        doc=dict(pr=37,path=self.file['filename'],blob=self.file['sha'])
        with patch.object(ctl,'verified',return_value=(dict(labels=[dict(name=ctl.LABEL)]),doc)), \
             patch.object(ctl,'api',return_value=dict(object=dict(sha='d'*40))),patch.object(ctl,'recipe',return_value=('x'*40,b'new')),patch.object(ctl,'proposal',return_value=None):
            with self.assertRaisesRegex(ValueError,'main recipe changed'): oci.admission(doc)

    def test_retry_budget_survives_a_new_run_and_never_claims_a_fourth(self):
        pr=dict(merged=True,labels=[dict(name=ctl.LABEL)],merge_commit_sha='d'*40)
        pending=dict(description='Attempt 3: validating',creator=dict(login='github-actions[bot]'),state='PENDING')
        with patch.dict(os.environ,{'MANUAL':'false'}), patch.object(ctl,'api',return_value=pr), patch.object(ctl,'work_status',return_value=pending), \
             patch.object(ctl,'status') as status,patch.object(ctl,'add_label') as terminal,patch.object(ctl,'retire') as retire:
            with self.assertRaisesRegex(ValueError,'attempts exhausted'): ctl.claim(37)
            self.assertEqual(status.call_args.args[2],'failure')
            terminal.assert_called_once_with(37,ctl.ISSUE)
            retire.assert_called_once_with(37)

    def test_contributor_merge_message_alone_is_not_a_receipt(self):
        p=dict(self.p,merged=True,merge_commit_sha='f'*40)
        doc=dict(pr=37,head='a'*40,path=self.file['filename'],blob=self.file['sha'],controller=[1,1,2,'0'*64])
        m=dict(parents=[dict(sha='e'*40),dict(sha='a'*40)],files=[self.file],commit=dict(message=ctl.PREFIX+ctl.wire(doc)))
        untrusted=dict(repository=dict(full_name=ctl.REPO),path='.github/workflows/tests.yml',event='pull_request')
        with patch.object(ctl,'api',side_effect=[p,m,[self.file],untrusted]):
            with self.assertRaisesRegex(ValueError,'not a default-branch merge controller'): ctl.verified(37)

    def test_uploader_and_registry_do_not_gate_source_checks(self):
        checks=[dict(name=n,bucket='pass',workflow='Build and Test Formulae') for n in ('tap-syntax','formula-conclusion')]
        review=dict(reviewDecision='',reviewRequests=[],latestReviews=[])
        for bucket,rc in [('pending',8),('fail',1)]:
            rows=checks+[dict(name='pr-pull',bucket=bucket,workflow='brew pr-pull')]
            error=ctl.subprocess.CalledProcessError(rc,'gh',json.dumps(rows).encode())
            with patch.object(ctl,'gh',side_effect=[error,json.dumps(review)]): self.assertTrue(ctl.ready(37))
        for blocked in [dict(review,reviewRequests=['team']),dict(review,latestReviews=[dict(state='CHANGES_REQUESTED')])]:
            with patch.object(ctl,'gh',side_effect=[json.dumps(checks),json.dumps(blocked)]): self.assertFalse(ctl.ready(37))
        with patch.object(ctl,'gh',side_effect=ctl.subprocess.CalledProcessError(1,'gh')):
            with self.assertRaises(ctl.subprocess.CalledProcessError): ctl.ready(37)

    def test_duplicate_delivery_and_explicit_holds_do_not_consume_budget(self):
        for names,state in [([ctl.LABEL,'in progress'],None),([ctl.LABEL,'CI-hold-published-head'],None),
                            ([],dict(creator=dict(login='github-actions[bot]'),description='Attempt 2: complete',state='SUCCESS'))]:
            p=dict(self.p,merged=True,merge_commit_sha='d'*40,labels=[dict(name=n) for n in names])
            with patch.object(ctl,'api',return_value=p),patch.object(ctl,'work_status',return_value=state),\
                 patch.object(ctl,'status') as status,patch.object(ctl,'retire'):
                ctl.claim(37)
                status.assert_not_called()

    def test_rendered_oci_is_bound_to_source_bytes_cellar_and_dsl_scope(self):
        with tempfile.TemporaryDirectory() as folder:
            dest=Path(folder)
            image=dest/'image'
            blobs=image/'blobs/sha256'
            blobs.mkdir(parents=True)
            def descriptor(data,typ):
                if not isinstance(data,bytes): data=json.dumps(data).encode()
                sha=hashlib.sha256(data).hexdigest()
                (blobs/sha).write_bytes(data)
                return dict(mediaType='application/vnd.oci.image.'+typ,digest='sha256:'+sha,size=len(data))
            layer=descriptor(b'tested bottle bytes','layer.v1.tar+gzip')
            sha=layer['digest'][7:]
            filename='example--1.0.arm64_linux.bottle.tar.gz'
            layer['annotations']={'org.opencontainers.image.title':filename}
            tab=dict(runtime_dependencies=[])
            annotations={'org.opencontainers.image.ref.name':'1.0.arm64_linux','sh.brew.bottle.digest':sha,'sh.brew.tab':json.dumps(tab),'sh.brew.bottle.size':str(layer['size']),'sh.brew.bottle.installed_size':'29'}
            manifest=descriptor(dict(schemaVersion=2,config=descriptor({},'config.v1+json'),layers=[layer],annotations=annotations),'manifest.v1+json')
            manifest['annotations']=annotations
            manifest['platform']=dict(os='linux',architecture='arm64')
            top=descriptor(dict(schemaVersion=2,annotations={'org.opencontainers.image.title':'chenrui333/tap/example'},manifests=[manifest]),'index.v1+json')
            root=dict(schemaVersion=2,manifests=[top])
            (image/'oci-layout').write_text('{"imageLayoutVersion":"1.0.0"}')
            (image/'index.json').write_text(json.dumps(root))
            digest=top['digest']
            block=f'  bottle do\n    root_url "{ROOT}"\n    manifest_sha256 "{digest[7:]}"\n    sha256 cellar: :any, arm64_linux: "{sha}"\n  end\n\n'
            doc=dict(path=self.file['filename'],bottles=dict(version='1.0',layers=dict(arm64_linux=sha),cellars=dict(arm64_linux='any'),
                     install=dict(arm64_linux=install_hash(tab,layer['size'],29,None))))
            src='class Example < Formula\n  def install\n  end\nend\n'
            rendered=src.replace('  def install',block+'  def install')
            formula=dest/'formula.rb'
            formula.write_text(rendered)
            self.assertEqual(oci.validate(doc,src.encode(),dest),(digest,[sha+'  '+filename]))
            for invalid in [rendered.replace(':any,',':any_skip_relocation,'),rendered.replace('\n','\r\n'),
                            src.replace('  def install\n','  def install\n'+block)]:
                formula.write_bytes(invalid.encode())
                with self.assertRaises((ValueError,ctl.subprocess.CalledProcessError)): oci.validate(doc,src.encode(),dest)
            formula.write_text(rendered)
            (image/'index.json').write_text(json.dumps(root).replace('"mediaType":','"MEDIATYPE":"unrelated", "mediaType":'))
            with self.assertRaisesRegex(ValueError,'ambiguous OCI JSON'): oci.validate(doc,src.encode(),dest)

    def test_private_denied_or_conflicting_registry_cannot_reach_publication(self):
        doc=dict(path=self.file['filename'],bottles=dict(version='1.0'))
        for code,stdout,stderr in [(1,b'',b'unauthorized'),(0,b'other tag',b'')]:
            calls=[]
            def run(args,**kwargs):
                calls.append(args[:2])
                return ctl.subprocess.CompletedProcess(args,code if args[1]=='inspect' else 0,stdout,stderr)
            with patch.dict(os.environ,dict(GITHUB_ACTOR='unit',PACKAGE_TOKEN='fixture-only')),patch.object(oci.subprocess,'run',side_effect=run):
                with self.assertRaises(ValueError): oci.registry(doc,Path('/unused'),'sha256:'+'0'*64,[])
                self.assertNotIn(['skopeo','copy'],calls)

    def test_removed_label_after_inspection_revokes_automatic_transfer(self):
        with patch.dict(os.environ,{'MANUAL':'false'}),patch.object(ctl,'api',return_value=dict(merged=True,labels=[])) as api:
            with self.assertRaisesRegex(ValueError,'retired intake'): oci.live_target(dict(pr=37),Path('/unused'))
            api.assert_called_once_with('pulls/37')

    def test_merged_metadata_duplicate_requires_exact_blob_before_registry(self):
        doc=dict(pr=37,path=self.file['filename'],blob='b'*40)
        existing=dict(head=dict(sha='e'*40),merged=True)
        with tempfile.TemporaryDirectory() as directory:
            dest=Path(directory)
            (dest/'formula.rb').write_bytes(b'qualified exact recipe')
            p=dict(merged=True,labels=[dict(name=ctl.LABEL)])
            tip=dict(parents=[dict(sha='a'*40)],files=[dict(filename=doc['path'],status='modified',sha='c'*40)])
            with patch.object(ctl,'api',side_effect=[p,dict(object=dict(sha='d'*40)),tip]),\
                 patch.object(ctl,'recipe',return_value=('c'*40,b'changed')),patch.object(ctl,'proposal',return_value=existing):
                with self.assertRaisesRegex(ValueError,'metadata tip differs'): oci.live_target(doc,dest)

    def test_linux_os_release_spelling_does_not_hide_other_tab_differences(self):
        tab=dict(built_on=dict(os='Linux',os_version='Ubuntu 24.04 LTS'),runtime_dependencies=[])
        same=dict(tab,built_on=dict(os='Linux',os_version='Ubuntu 24.04'))
        self.assertEqual(install_hash(tab,1,2,None),install_hash(same,1,2,None))
        self.assertNotEqual(install_hash(tab,1,2,None),install_hash(dict(same,runtime_dependencies=['foreign']),1,2,None))

    def test_current_main_merge_is_exactly_the_qualified_addition(self):
        # Real Git histories: a clean source branch can stay unchanged across unrelated main pushes.
        with tempfile.TemporaryDirectory() as repo:
            def git(*args, data=None):
                return ctl.bare_git(repo,*args,data=data).decode().strip()
            git('init','--bare','--quiet','--template=')
            def blob(value): return git('hash-object','-w','--stdin',data=value.encode())
            def commit(entries, parent=None):
                tree=git('mktree',data=''.join(f'{mode} {typ} {oid}\t{name}\n' for name,mode,typ,oid in entries).encode())
                return git('-c','user.name=fixture','-c','user.email=test@example.org','commit-tree',tree,
                           *(['-p',parent] if parent else []),'-m','CI test')
            original=('other','100644','blob',blob('base'))
            advanced=('other','100644','blob',blob('unrelated advance'))
            expected=blob('qualified source')
            def directory(mode='100644', oid=expected):
                tree=git('mktree',data=f'{mode} blob {oid}\texample.rb\n'.encode())
                return ('Formula','040000','tree',tree)
            base=commit([original])
            head=commit([original,directory()],base)
            main=commit([advanced],base)
            doc=dict(path='Formula/example.rb',blob=expected,head=head)
            ctl.require_single_addition(repo,main,doc)
            for bad_base,bad_head in [
                (commit([advanced,directory()],base),head),  # independently added, even identical
                (commit([advanced,directory(oid=blob('conflict'))],base),head),
                (main,commit([original,directory(),('extra','100644','blob',expected)],base)),
                (main,commit([original,directory('120000')],base)),
                (main,commit([original,directory(oid=blob('other bytes'))],base)),
            ]:
                with self.subTest(base=bad_base,head=bad_head), self.assertRaises((ValueError,ctl.subprocess.CalledProcessError)):
                    ctl.require_single_addition(repo,bad_base,dict(doc,head=bad_head))
