#!/usr/bin/env python3
"""Bounded tests in a disposable Unix-socket-only PostgreSQL cluster; stdlib only."""
import argparse
import csv
from datetime import datetime, timedelta
import hashlib
import json
import os
from pathlib import Path
import pwd
import shutil
import subprocess
import tempfile
import time

import stage1_checks

if not __debug__:
    raise SystemExit("Run without Python optimization so fixture assertions execute")

ROOT = Path(__file__).resolve().parents[1]
p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--output', type=Path, required=True, help='New evidence directory; never overwritten')
p.add_argument('--bindir', type=Path, default=Path('/usr/lib/postgresql/16/bin'))
a = p.parse_args()
a.output = a.output.resolve()
a.output.mkdir(parents=True, exist_ok=False)
base = Path(tempfile.mkdtemp(prefix='owner21-pg-', dir='/tmp'))
uid = pwd.getpwnam('postgres') if os.geteuid() == 0 else None
if uid:
    os.chown(base, uid.pw_uid, uid.pw_gid)

def demote():
    if uid:
        os.setgroups([])
        os.setgid(uid.pw_gid)
        os.setuid(uid.pw_uid)

def server(*args):
    return subprocess.run([str(a.bindir / args[0]), *args[1:]], cwd=base,
                          preexec_fn=demote if uid else None, text=True,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=90, check=True).stdout

socket = base / 'socket'
socket.mkdir()
if uid:
    os.chown(socket, uid.pw_uid, uid.pw_gid)
env = dict(os.environ, PGHOST=str(socket), PGPORT='55421', PGUSER='postgres' if uid else pwd.getpwuid(os.geteuid()).pw_name,
           PGDATABASE='postgres', PGCONNECT_TIMEOUT='5', PGPASSFILE=str(base / 'unused.pgpass'), PGSERVICEFILE='/dev/null',
           PGOPTIONS='-c statement_timeout=60000 -c lock_timeout=3000 -c timezone=UTC')
# Do not inherit service/connection/password selectors from a developer shell.
for key in ('PGSERVICE','PGPASSWORD','PGHOSTADDR'):
    env.pop(key, None)

def sql(label, file=None, command=None, expect_fail=False):
    args=[str(a.bindir/'psql'),'-X','-v','ON_ERROR_STOP=1','-A','-t']
    args += ['-f',str(file)] if file else ['-c',command]
    result=subprocess.run(args,cwd=a.output,env=env,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=90)
    (a.output/(label+'.log')).write_text(result.stdout)
    if (result.returncode != 0) != expect_fail:
        raise RuntimeError(f'{label}: unexpected exit {result.returncode}: {result.stdout[-2000:]}')
    return result.stdout

def practice(n):
    return next(ROOT.glob(f'modules/*/lessons/{n:02d}-*/practice'))

started=False
report={'status':'FAIL','started':time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime()),'transport':'private Unix socket, no TCP','checks':[]}
try:
    (a.output/'initdb.log').write_text(server('initdb','-D',str(base/'data'),'--no-locale','--encoding=UTF8','--auth=trust'))
    (a.output/'start.log').write_text(server('pg_ctl','-D',str(base/'data'),'-l',str(base/'server.log'),'-o',f"-k {socket} -p 55421 -c listen_addresses='' -c max_connections=5 -c shared_buffers=32MB -c max_parallel_workers_per_gather=0",'-w','start'))
    started=True
    report['version']=sql('version',command='SELECT version();').strip()
    for name in ('001_schema.sql','002_seed.sql','003_check.sql'):
        sql(name,file=practice(6)/name)
    sql('schema-checks',file=ROOT/'labs/schema-checks.sql')
    report['checks'].append('schema: 2/2/2/3 rows, 44.25/21.75 totals, nine SQLSTATE-specific invalid writes rejected')
    negative=sql('schema-negative-control',command='BEGIN; ALTER TABLE order_app.customers DROP CONSTRAINT customers_name_nonblank; '+(ROOT/'labs/schema-checks.sql').read_text().replace('\\set ON_ERROR_STOP on','')+' ROLLBACK;',expect_fail=True)
    assert 'accepted blank name' in negative, negative
    report['checks'].append('negative control: removing blank-name constraint makes assertions fail')
    stage1_checks.run(ROOT, a.output, a.bindir, env, sql, report)
    details=sql('lesson12',file=ROOT/'labs/query-checks.sql')
    actual={}
    for block in details.split('CHECK ')[1:]:
        name,*lines=block.splitlines()
        actual[name]=[line for line in lines if '|' in line]
    expected={
        'item-detail': ['1001|2026-01-10 09:00:00+00|paid|1|Ada|MUG|2|12.50|25.00',
                        '1001|2026-01-10 09:00:00+00|paid|1|Ada|BAG|1|30.00|30.00'],
        'empty-order': ['1004|2026-01-13 09:00:00+00|draft|2|Ben||||'],
        'missing-order': [], 'no-orders': [],
        'customer-history': ['1005|2026-01-14 09:00:00+00|canceled|12.50',
                             '1002|2026-01-12 09:00:00+00|paid|18.50',
                             '1001|2026-01-10 09:00:00+00|paid|55.00'],
        'sku': ['40|NOTE|Notebook|5|0|5','20|BAG|Bag|2|2|0'],
        'missing-inventory': ['40|NOTE|Notebook|||'],
        'threshold': ['20|BAG|2|2|0']*2,
        'revenue': ['1|Ada|2|73.50|1','2|Ben|1|30.00|2','3|Cy|0|0.00|3'],
        'exclusive-end': ['1|Ada|1|55.00|1','2|Ben|0|0.00|2','3|Cy|0|0.00|3'],
    }
    assert actual == expected, actual
    challenge=sql('lesson13',file=practice(13)/'challenge13.sql')
    assert '101|30.00|60.00|30.00|60.00|FAIL' in challenge
    assert '101|30.00|30.00|30.00|30.00|PASS' in challenge
    fixed=challenge.split('DEALLOCATE\nPREPARE\n',1)[1].split('PREPARE\n',1)[0]
    assert [line.split('|')[0] for line in fixed.splitlines()]==['104','102','101','103']
    composite=sql('lesson14',file=practice(14)/'composite.sql')
    assert [line.split('|')[0] for line in composite.splitlines() if line[:1].isdigit()]==['105','104','102','107','103']
    special=sql('lesson15',file=practice(15)/'specialized.sql')
    assert '100000|5000' in special and special.count('200|Buyer200@Example.test')==2
    tradeoffs=sql('lesson17',file=practice(17)/'tradeoffs.sql')
    assert {'plain|200000','candidate|200000','t'} <= set(tradeoffs.splitlines())
    assert tradeoffs.count('Execution Time:')==8
    report['checks'].append('lessons12–17: prepared-query result contracts, fan-out and range repair, composite ordering, specialized fixture and matching read/write probes')
    for filename,label in [('00_setup.sql','tuning-setup'),('01_baseline.sql','baseline'),('04_write_probe.sql','write-before'),('02_indexes.sql','indexes'),('03_after.sql','after'),('04_write_probe.sql','write-after')]:
        sql(label,file=practice(18)/filename)
    before=(a.output/'baseline-results.csv').read_bytes()
    after=(a.output/'after-results.csv').read_bytes()
    assert before == after, 'indexed results differ'
    rows=list(csv.reader(before.decode().splitlines()))
    # Independently derived: customer 42 => g % 1000=41; 37*g % 1000=16 => g % 1000=568.
    expected_q1=[['Q1',str(g),str(datetime(2026,1,1)+timedelta(seconds=g)),str(g%10000+500)]
                 for g in range(119041,100040,-1000)]
    assert rows[:-1] == expected_q1, rows[:-1]
    assert rows[-1] == ['Q2','480','480'], rows[-1]
    assert sql('post-probe-counts',command='SELECT (SELECT count(*) FROM tuning_lab.orders),(SELECT count(*) FROM tuning_lab.order_items);').strip()=='120000|480000'
    report['checks'].append('lesson18: ordered 20 IDs and product17=480 lines/480 units; before/after byte-identical; probes rolled back')
    out=sql('lesson19',file=practice(19)/'review19.sql')
    assert out.strip().splitlines()[-2:]==['0','0'],out[-300:]
    report['checks'].append('lesson19: rare/common duplicate-sensitive differences both zero')
    assert 'common|99000' in (a.output/'review19_distribution.txt').read_text()
    assert 'rare|1000' in (a.output/'review19_distribution.txt').read_text()
    report['results_sha256']=hashlib.sha256(before).hexdigest()
    report['status']='PASS'
finally:
    if started:
        (a.output/'stop.log').write_text(server('pg_ctl','-D',str(base/'data'),'-m','fast','-w','stop'))
    if (base/'server.log').exists(): shutil.copyfile(base/'server.log',a.output/'server.log')
    shutil.rmtree(base)
    report['cluster_removed']=not base.exists()
    report['process_status']='stopped' if started else 'not started'
    (a.output/'report.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
