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
from first_bottle_artifacts import inspect, ROOT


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
                z.writestr(stem+'.json',json.dumps({'chenrui333/tap/example':dict(formula=f,bottle=dict(root_url=ROOT,rebuild=0,
                           tags={tag:dict(local_filename=local,sha256=sha)}))}))
                z.writestr(stem+'.tar.gz',tarbytes)
                if extra: z.writestr('../foreign','outside')
            with zipfile.ZipFile(archive) as z:
                if ok: self.assertEqual(inspect(z,doc,tag),('1.0',sha,'c'*40))
                else:
                    with self.assertRaises(ValueError): inspect(z,doc,tag)

    def test_worker_cannot_attach_metadata_after_later_recipe_edit(self):
        doc=dict(pr=37,path=self.file['filename'],blob=self.file['sha'])
        with patch.object(ctl,'verified',return_value=(dict(labels=[dict(name=ctl.LABEL)]),doc)), \
             patch.object(ctl,'api',return_value=dict(object=dict(sha='d'*40))),patch.object(ctl,'recipe',return_value=('x'*40,b'new')):
            with self.assertRaisesRegex(ValueError,'main recipe changed'): oci.admission(doc)

    def test_retry_budget_survives_a_new_run_and_never_claims_a_fourth(self):
        pr=dict(merged=True,labels=[dict(name=ctl.LABEL)],merge_commit_sha='d'*40)
        pending=dict(context=ctl.WORK,creator=dict(login='github-actions[bot]'),state='pending')
        with patch.dict(os.environ,{'MANUAL':'false'}), patch.object(ctl,'api',side_effect=[pr,[pending]*3]), \
             patch.object(ctl,'status') as status,patch.object(ctl,'add_label') as terminal,patch.object(ctl,'retire') as retire:
            with self.assertRaisesRegex(ValueError,'attempts exhausted'): ctl.claim(37)
            status.assert_not_called()
            terminal.assert_called_once_with(37,ctl.ISSUE)
            retire.assert_called_once_with(37)

    def test_contributor_merge_message_alone_is_not_a_receipt(self):
        p=dict(self.p,merged=True,merge_commit_sha='f'*40)
        doc=dict(pr=37,head='a'*40,path=self.file['filename'],blob=self.file['sha'],controller=[1,1,2,'0'*64])
        m=dict(parents=[dict(sha='e'*40),dict(sha='a'*40)],files=[self.file],commit=dict(message=ctl.PREFIX+ctl.wire(doc)))
        untrusted=dict(repository=dict(full_name=ctl.REPO),path='.github/workflows/tests.yml',event='pull_request')
        with patch.object(ctl,'api',side_effect=[p,m,[self.file],untrusted]):
            with self.assertRaisesRegex(ValueError,'not a default-branch merge controller'): ctl.verified(37)
