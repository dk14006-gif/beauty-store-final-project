"""Run from the project root with python -m reports.check."""
from app import app, db
from pathlib import Path
from flask import url_for
queries = Path(__file__).with_name('reports.sql').read_text(encoding='utf8').split('-- report ')[1:]
assert len(queries)==6
with app.test_request_context():
    assert url_for('reports.dashboard') == '/admin/reports'
    app.jinja_env.get_template('store_reports.html')
conn = db()
try:
    with conn.cursor() as cur:
        cur.execute('SET TRANSACTION READ ONLY')
        for part in queries:
            name,sql=part.strip().split('\n',1)
            cur.execute(sql)
            print(name,len(cur.fetchall()),'rows')
finally:
    conn.close()
client=app.test_client()
assert client.get('/admin/reports').status_code in (302,303,401,403)
print('6 reports OK. Anonymous access blocked.')
