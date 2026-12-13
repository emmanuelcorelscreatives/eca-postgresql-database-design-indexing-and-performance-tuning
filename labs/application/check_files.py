#!/usr/bin/env python3
"""File-only bridge checks. Does not import or execute the PostgreSQL runner."""
import argparse
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent

def check():
    # Independent arithmetic, not an interpreter for the supplied SQL.
    orders = {
        'ORD-0001': ('C-0001','2026-10-01 12:00:00+00','pending',[(2,1850),(1,725)]),
        'ORD-0002': ('C-0002','2026-10-02 09:30:00+00','paid',[(3,725)]),
        'ORD-0003': ('C-0001','2026-10-01 12:00:00+00','pending',[(1,300),(2,400)]),
        'ORD-0004': ('C-0001','2026-10-02 00:00:00+00','fulfilled',[(1,500)]),
    }
    money = lambda cents: f'{cents//100}.{cents%100:02d}'
    totals = {key:sum(q*p for q,p in row[3]) for key,row in orders.items()}
    assert totals == dict(zip(orders,[4425,2175,1100,500]))
    expected = (HERE/'expected-results.txt').read_text()
    history = sorted((key for key,row in orders.items() if row[0]=='C-0001'
                      and '2026-10-01 12:00:00+00' <= row[1] < '2026-10-02 00:00:00+00'),
                     key=lambda key:(orders[key][1],key), reverse=True)
    assert history == ['ORD-0003','ORD-0001']
    for key in history:
        row=orders[key]
        assert f'{key}|{row[1]}|{row[2]}|{len(row[3])}|{money(totals[key])}' in expected
    assert 'SKU-0001|3|5' in expected and 'SKU-0002|1|1' in expected
    # Arithmetic anti-fanout witness: independent two-child joins duplicate
    # line amounts when joined to an unrelated two-row child relation.
    assert totals['ORD-0001']*2 == 8850 != totals['ORD-0001']
    text=(HERE/'queries.sql').read_text()
    assert text.count('PREPARE app_')==5
    assert 'order_app.inventory' not in text and 'customer_email' not in text
    assert 'ORDER BY i.line_no' in text
    assert 'o.placed_at >= $2 AND o.placed_at < $3' in text
    assert 'o.status = ANY($3)' in text
    for file in ('checks.sql','index-probe.sql'):
        value=(HERE/file).read_text()
        assert '\\ir queries.sql' in value and 'BEGIN;' in value and value.rstrip().endswith('ROLLBACK;')
        for name in ('detail','history','product','demand','paid_rank'):
            assert f'DEALLOCATE app_{name};' in value
    # Validate include references only; this is not SQL parsing or execution.
    for path in HERE.glob('*.sql'):
        for line in path.read_text().splitlines():
            if line.startswith('\\ir '): assert (path.parent/line[4:]).is_file()
    return {'status':'FILE_ONLY_PASS','postgresql_execution':'NOT_RUN',
            'limits':'No SQL parser, engine, plan, rollback, isolation or driver execution proof',
            'checks':['independent integer-cent arithmetic and range/tie expectations',
                      'fixture anti-fanout arithmetic witness','five prepared-query structural contracts',
                      'local include paths and transaction/deallocation guards'],
            'sha256':{p.name:hashlib.sha256(p.read_bytes()).hexdigest()
                      for p in sorted(HERE.iterdir()) if p.is_file()}}

if __name__=='__main__':
    if not __debug__: raise SystemExit('Do not disable assertions with -O')
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,required=True)
    args=parser.parse_args()
    report=check()
    with args.output.open('x') as f: f.write(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))
