"""Read-only reporting extension for Beauty Store."""
import csv
import io
from flask import Blueprint, Response, abort, render_template, request
from pathlib import Path

def register_reports(app, db, admin_required):
    bp = Blueprint("reports", __name__, template_folder="templates")
    raw = Path(__file__).with_name("reports.sql").read_text(encoding="utf-8")
    reports = [part.strip().split("\n", 1) for part in raw.split("-- report ")[1:]]

    @bp.get("/admin/reports")
    @admin_required
    def dashboard():
        index = request.args.get("report", default=0, type=int)
        if not 0 <= index < len(reports):
            abort(404)
        title, sql = reports[index]
        conn = db()
        try:
            with conn.cursor() as cur:
                cur.execute("SET TRANSACTION READ ONLY")
                cur.execute(sql)
                columns = [c[0] for c in cur.description]
                rows = cur.fetchall()
        finally:
            conn.close()
        if request.args.get("csv") == "1":
            stream = io.StringIO(newline="")
            writer = csv.writer(stream)
            writer.writerow(columns)
            for row in rows:
                values = []
                for key in columns:
                    v = row[key]
                    if isinstance(v, str) and v.lstrip().startswith(("=", "+", "-", "@")):
                        v = "'" + v
                    values.append(v)
                writer.writerow(values)
            return Response(stream.getvalue(), mimetype="text/csv",
                            headers={"Content-Disposition": f"attachment; filename=store-{index}.csv"})
        return render_template("store_reports.html", titles=[r[0] for r in reports],
                               index=index, columns=columns, rows=rows)
    app.register_blueprint(bp)
