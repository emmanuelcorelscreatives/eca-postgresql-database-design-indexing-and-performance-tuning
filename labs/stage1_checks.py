"""Stage1 contract checks invoked inside run.py's disposable cluster only."""
import subprocess
import time


def run(root, output, bindir, env, sql, report):
    base="""INSERT INTO order_app.orders(order_number,customer_id,placed_at,status)
      SELECT 'ORD-0003',customer_id,'2026-12-01+00','pending'
      FROM order_app.customers WHERE customer_code='C-0001';"""
    item="""INSERT INTO order_app.order_items(order_id,line_no,product_id,quantity,unit_price)
      SELECT o.order_id,1,p.product_id,1,10 FROM order_app.orders o
      CROSS JOIN order_app.products p WHERE o.order_number='ORD-0003' AND p.sku='SKU-0001';"""

    def rejected(label, text, state):
        # psql -c cannot mix meta-commands and SQL: set verbosity
        # in a temporary SQL file so SQLSTATE evidence is retained.
        file=output/('stage1-'+label+'.sql')
        file.write_text('\\set VERBOSITY verbose\n'+text+'\n')
        result=sql('stage1-'+label,file=file,expect_fail=True)
        assert state+':' in result, result
        return result

    # Verify migration itself refuses dirty v1 input and rolls back its DDL.
    sql('stage1-dirty-v1',command=base)
    dirty=rejected('migration-dirty-v1',r'\ir '+str(root/'labs/stage1-contract.sql'),'23514')
    assert 'existing empty submitted order' in dirty
    assert sql('stage1-migration-rollback',command='SELECT max(version) FROM order_app.schema_version;').strip()=='1'
    sql('stage1-clean-v1',command="DELETE FROM order_app.orders WHERE order_number='ORD-0003';")
    sql('stage1-contract-migration', file=root/'labs/stage1-contract.sql')
    assert sql('stage1-schema-version',command='SELECT max(version) FROM order_app.schema_version;').strip()=='2'

    # A disabled invariant is a verifier-negative control, rolled back in one
    # session. It demonstrates the original behavior without persisting it.
    control=output/'stage1-disabled-trigger-control.sql'
    control.write_text("""\\set VERBOSITY verbose
BEGIN;
ALTER TABLE order_app.orders DISABLE TRIGGER submitted_order_nonempty;
"""+base+"""
SET CONSTRAINTS ALL IMMEDIATE;
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM order_app.orders o WHERE o.order_number='ORD-0003'
 AND NOT EXISTS(SELECT 1 FROM order_app.order_items i WHERE i.order_id=o.order_id)) THEN
  RAISE EXCEPTION 'negative control did not admit empty order';
 END IF;
END $$;
ROLLBACK;
""")
    sql('stage1-disabled-trigger-control',file=control)
    # Direct COMMIT fails, not just SET CONSTRAINTS IMMEDIATE.
    rejected('empty-commit', 'BEGIN;'+base+'COMMIT;', '23514')
    assert sql('stage1-empty-rollback',command="SELECT count(*) FROM order_app.orders WHERE order_number='ORD-0003';").strip()=='0'
    sql('stage1-atomic-submit',command='BEGIN;'+base+item+'COMMIT;')
    for order,new in [('ORD-0003','fulfilled'),('ORD-0001','cancelled')]:
        result=sql('stage1-state-'+new,command=f"UPDATE order_app.orders SET status='{new}' WHERE order_number='{order}' AND status='pending' RETURNING status;")
        assert new in result.splitlines()
    rejected('invalid-state',"UPDATE order_app.orders SET status='unknown' WHERE order_number='ORD-0003';",'23514')
    rejected('last-delete',"BEGIN; DELETE FROM order_app.order_items WHERE order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003'); COMMIT;",'23514')
    rejected('immediate-last-delete', "BEGIN; SET CONSTRAINTS ALL IMMEDIATE; DELETE FROM order_app.order_items WHERE order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003'); COMMIT;",'23514')
    rejected('last-move',"BEGIN; UPDATE order_app.order_items SET order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0001'),line_no=99 WHERE order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003'); COMMIT;",'23514')
    rejected('truncate','TRUNCATE order_app.order_items;','0A000')
    # Atomic replacement is permitted: intermediate emptiness is not submission.
    sql('stage1-replace',command="BEGIN; DELETE FROM order_app.order_items WHERE order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003');"+item+'COMMIT;')
    # Remove one of two items successfully, then restore it for race tests.
    restore="""INSERT INTO order_app.order_items(order_id,line_no,product_id,quantity,unit_price)
       SELECT o.order_id,2,p.product_id,1,20 FROM order_app.orders o
       CROSS JOIN order_app.products p WHERE o.order_number='ORD-0003' AND p.sku='SKU-0002';"""
    sql('stage1-second-item',command=restore)
    sql('stage1-nonlast-delete',command="DELETE FROM order_app.order_items WHERE line_no=2 AND order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003');")
    sql('stage1-restore-item',command=restore)

    def race(isolation):
        # Keep A's transaction open by leaving stdin open; observe B's actual
        # lock wait, then release A. No timing-only success assumption.
        args=[str(bindir/'psql'),'-X','-v','ON_ERROR_STOP=1','-v','VERBOSITY=verbose','-A','-t']
        tag='owner21-'+isolation.replace(' ','-')
        aenv=dict(env,PGAPPNAME=tag+'-a');benv=dict(env,PGAPPNAME=tag+'-b')
        path=output/('stage1-race-'+isolation.replace(' ','-')+'-a.log')
        log=path.open('w')
        proc_a=subprocess.Popen(args,stdin=subprocess.PIPE,stdout=log,stderr=subprocess.STDOUT,text=True,env=aenv)
        proc_b=None
        try:
            proc_a.stdin.write(f"BEGIN ISOLATION LEVEL {isolation}; DELETE FROM order_app.order_items WHERE line_no=1 AND order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003');\n")
            proc_a.stdin.flush()
            deadline=time.monotonic()+10
            while time.monotonic()<deadline:
                if 'DELETE 1' in path.read_text(): break
                time.sleep(.05)
            else: raise AssertionError('A did not complete deletion')
            command=f"BEGIN ISOLATION LEVEL {isolation}; DELETE FROM order_app.order_items WHERE line_no=2 AND order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003'); COMMIT;"
            proc_b=subprocess.Popen(args+['-c',command],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,env=benv)
            deadline=time.monotonic()+10
            while time.monotonic()<deadline:
                wait=sql('stage1-race-wait-'+tag,command=f"SELECT count(*) FROM pg_stat_activity WHERE application_name='{tag}-b' AND wait_event_type='Lock';")
                if wait.strip()=='1': break
                if proc_b.poll() is not None: raise AssertionError('B exited before lock barrier')
                time.sleep(.05)
            else: raise AssertionError('B never reached parent lock')
            proc_a.stdin.write('COMMIT;\n');proc_a.stdin.close()
            assert proc_a.wait(timeout=15)==0,path.read_text()
            btext=proc_b.communicate(timeout=15)[0]
            (output/('stage1-race-'+isolation.replace(' ','-')+'-b.log')).write_text(btext)
            expected='23514' if isolation=='READ COMMITTED' else '40001'
            assert proc_b.returncode!=0 and expected+':' in btext,btext
            assert sql('stage1-race-survivor-'+tag,command="SELECT count(*) FROM order_app.order_items WHERE order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003');").strip()=='1'
        finally:
            for proc in (proc_a,proc_b):
                if proc is not None and proc.poll() is None:
                    proc.kill();proc.wait(timeout=5)
            log.close()
        # Restore A's line after the surviving B line; both races start with two.
        sql('stage1-race-repopulate-'+tag,command=item)

    race('READ COMMITTED')
    race('REPEATABLE READ')
    # Clean new order through a single transaction, preserving historical seed.
    sql('stage1-delete-whole-order',command="BEGIN; DELETE FROM order_app.order_items WHERE order_id=(SELECT order_id FROM order_app.orders WHERE order_number='ORD-0003'); DELETE FROM order_app.orders WHERE order_number='ORD-0003'; COMMIT;")
    sql('stage1-reset-seed-status',command="UPDATE order_app.orders SET status='pending' WHERE order_number='ORD-0001';")
    sql('stage1-original-seed-checks',file=root/'labs/schema-checks.sql')
    report['checks'].append('Stage1 v2: atomic nonempty submission, fulfilled/cancelled storage, rejected empty commit/last delete/move/TRUNCATE, replacement and whole-order delete, READ COMMITTED + REPEATABLE READ concurrent-removal barriers')
