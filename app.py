from contextlib import closing
import json
import os
import secrets
import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from flask import Flask, request, jsonify, render_template, send_from_directory

ROOT = Path(__file__).resolve().parent
app = Flask(__name__, template_folder=str(ROOT), static_folder=None)
app.config["MAX_CONTENT_LENGTH"] = 128000
program = json.loads((ROOT / "program.json").read_text("utf8"))
names = {str(p["no"]): p["presenter"] for day in program["items_by_date"].values() for p in day}
codes = json.loads(os.getenv("VOTER_CODES", "{}"))
admin = os.getenv("ADMIN_PASSWORD")
folder = os.getenv("RAILWAY_VOLUME_MOUNT_PATH") or os.getenv("VOTE_DIR")
if os.getenv("RAILWAY_ENVIRONMENT_ID") and not folder:
    raise RuntimeError("Attach a persistent volume")
db = Path(folder or ROOT) / "r8.sqlite3"


def connect():
    con = sqlite3.connect(db, timeout=10)
    con.execute("CREATE TABLE IF NOT EXISTS votes (name TEXT PRIMARY KEY, stamp TEXT, ballot TEXT)")
    return con


def matches(value, expected):
    return bool(expected and isinstance(value, str) and
                secrets.compare_digest(value.encode(), expected.encode()))


@app.before_request
def protect():
    if request.path in ("/results.html", "/api/results"):
        auth = request.authorization
        if not auth or auth.username != "admin" or not matches(auth.password, admin):
            return "", 401, {"WWW-Authenticate": 'Basic realm="Results"'}


@app.after_request
def prevent_cache(response):
    response.headers["Cache-Control"] = "no-store"
    return response


@app.get("/health")
def health():
    if not codes or not admin:
        return jsonify(ok=False), 503
    with closing(connect()):
        return jsonify(ok=True)


@app.get("/")
@app.get("/index.html")
def index():
    return render_template("index.html", program=program)


@app.get("/results.html")
def results():
    return send_from_directory(ROOT, "results.html")


@app.post("/submit_vote")
def submit():
    body = request.get_json(silent=True)
    if not isinstance(body, dict):
        return "", 400
    name = body.get("evaluatorName")
    if not isinstance(name, str) or not matches(body.get("code"), codes.get(name)):
        return "", 403
    rows = body.get("results")
    if not isinstance(rows, list) or not rows:
        return "", 400
    ballot = {}
    for row in rows:
        if not isinstance(row, dict):
            return "", 400
        pid, score = row.get("presenterId"), row.get("score")
        if not isinstance(pid, str) or pid not in names or pid in ballot:
            return "", 400
        if score != "-" and not (type(score) is int and 0 <= score <= 5):
            return "", 400
        ballot[pid] = score
    stamp = datetime.now(timezone.utc).isoformat()
    with closing(connect()) as con, con:
        con.execute("INSERT OR REPLACE INTO votes VALUES (?,?,?)", (name, stamp, json.dumps(ballot)))
    return jsonify(ok=True, path=stamp)


@app.get("/api/results")
def aggregate():
    with closing(connect()) as con, con:
        records = con.execute("SELECT * FROM votes ORDER BY stamp").fetchall()
    raw, ranking = [], []
    details = {pid: [] for pid in names}
    for name, stamp, data in records:
        rows = []
        for pid, score in json.loads(data).items():
            rows.append(dict(presenterId=pid, presenter=names[pid], score=score))
            if score != "-":
                details[pid].append(dict(evaluatorName=name, score=score))
        raw.append(dict(evaluatorName=name, timestamp=stamp, results=rows))
    for pid, votes in details.items():
        if votes:
            total = sum(v["score"] for v in votes)
            ranking.append(dict(presenterId=pid, presenter=names[pid], details=votes,
                                totalScore=total, voteCount=len(votes), avgScore=total/len(votes)))
    ranking.sort(key=lambda p: (-p["avgScore"], -p["voteCount"]))
    return jsonify(ok=True, all_presenters=ranking, totalEvaluators=len(raw),
                   lastUpdated=records[-1][1] if records else "-", rawVotes=raw if request.args.get("raw") else [])


if __name__ == "__main__":
    from waitress import serve
    serve(app, host="127.0.0.1", port=5058)
