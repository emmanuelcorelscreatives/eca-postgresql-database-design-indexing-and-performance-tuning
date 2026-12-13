#!/usr/bin/env python3
"""Check lesson 36 files only; no database or SQL interpreter."""
import argparse
import csv
from decimal import Decimal
import hashlib
import json
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent


def check():
    with (HERE/'batch.csv').open(newline='') as stream:
        rows = list(csv.reader(stream))
    assert rows[0] == ['line_no','order_no_raw','customer_no_raw','amount_raw','channel_raw']
    data = rows[1:]
    assert len(data) == 7 and all(len(row) == 5 for row in data)
    assert [row[0] for row in data] == list(map(str, range(1, 8)))
    assert data[0][-1] == ' PARTNER ' and data[1][1] == ' ORD-103 '
    orders = {'ORD-100':('C-01',Decimal('40.00'),'web'),
              'ORD-101':('C-02',Decimal('20.00'),'web')}
    decisions = []
    for index, ref, customer, raw_amount, channel in data:
        ref, customer, channel = ref.strip(), customer.strip(), channel.strip().lower()
        amount = Decimal(raw_amount) if re.fullmatch(r'[0-9]{1,9}(\.[0-9]{1,2})?',raw_amount) else None
        reason = ('invalid amount format' if amount is None else
                  'nonpositive amount' if amount <= 0 else
                  'unsupported channel' if channel not in ('web','partner') else
                  'unknown customer' if customer not in ('C-01','C-02') else
                  'existing order number' if ref in orders else None)
        if reason is None:
            orders[ref] = customer, amount, channel
        decisions.append(f'decision|{index}|'+('accepted|(null)' if reason is None else f'rejected|{reason}'))
    expected = ['version|1','version|2','version|3',*decisions]
    for customer in ('C-01','C-02'):
        amounts = [amount for c,amount,_ in orders.values() if c == customer]
        expected.append(f'total|{customer}|{len(amounts)}|{sum(amounts):.2f}')
    expected.extend(f'raw|{i}|{ref}|{channel}|' for i,ref,_,_,channel in data[:2])
    assert ('\n'.join(expected)+'\n').encode() == (HERE/'expected-report.txt').read_bytes()
    for name in ('setup','01_expand','02_transition','03_import'):
        text = (HERE/f'{name}.sql').read_text()
        assert '\nBEGIN;\n' in text and text.endswith('COMMIT;\n')
    for path in HERE.rglob('*.sql'):
        text = path.read_text()
        assert '\\set ON_ERROR_STOP on' in text and "'10s'" in text and "'2s'" in text
        assert 'Verified course plan date:' not in text
        for include in re.findall(r'^\\ir (.*)$',text,re.M):
            assert (path.parent/include).is_file()
    runner = (HERE/'run.sh').read_text()
    for path in re.findall(r'^step \S+ (\S+)$',runner,re.M):
        assert (HERE/f'{path}.sql').is_file()
    return {'status':'FILE_ONLY_PASS','sql_execution':'NOT_RUN','expected_labels':len(expected),
            'coverage':'CSV shape/raw bytes as parsed, independent sample decisions/totals, transaction/timeout/include/step text only',
            'files':{p.relative_to(HERE).as_posix():hashlib.sha256(p.read_bytes()).hexdigest()
                     for p in sorted(HERE.rglob('*')) if p.is_file()}}


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Do not disable assertions')
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,required=True)
    args=parser.parse_args()
    report=check()
    with args.output.open('x') as out:
        json.dump(report,out,indent=2)
        out.write('\n')
    print(report['status'])
