import re
import sqlite3
from datetime import date
from pathlib import Path

from flask import Flask, flash, redirect, render_template, request, url_for
from jinja2 import FileSystemLoader

BASE = Path(__file__).parent
DB_PATH = BASE / "device_manager.db"

app = Flask(__name__)
app.secret_key = "change-me-for-real-use"  # needed for flash messages
# Find templates in ./templates/ OR in the same folder as app.py.
app.jinja_loader = FileSystemLoader([str(BASE / "templates"), str(BASE)])

CONDITIONS = ["Excellent", "Good", "Fair", "Poor"]

PEOPLE = {
    "students": {"table": "Students", "id": "studentId",
                 "assign": "Student_Device_Assignment", "label": "Student"},
    "teachers": {"table": "Teachers", "id": "teacherId",
                 "assign": "Teacher_Device_Assignment", "label": "Teacher"},
}


# database
def get_db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


def init_db():
    """Build the database from schema.sql + seed.sql if it doesn't exist yet."""
    if DB_PATH.exists():
        return
    conn = sqlite3.connect(DB_PATH)
    conn.executescript((BASE / "schema.sql").read_text())
    conn.executescript((BASE / "seed.sql").read_text())
    conn.commit()
    conn.close()


def next_id(conn, table, column):
    """The schema has plain INT primary keys (no auto-increment), so pick the next id."""
    return conn.execute(f"SELECT COALESCE(MAX({column}), 0) + 1 FROM {table}").fetchone()[0]


def today():
    return date.today().isoformat()


def available_devices(conn):
    """Devices that nobody currently holds."""
    return conn.execute(
        """SELECT * FROM Devices
           WHERE deviceId NOT IN (SELECT deviceId FROM Student_Device_Assignment WHERE returnedDate IS NULL)
             AND deviceId NOT IN (SELECT deviceId FROM Teacher_Device_Assignment WHERE returnedDate IS NULL)
           ORDER BY assetTag"""
    ).fetchall()


# queries
def load_queries():
    """Split queries.sql into [{name, about, sql}, ...]."""
    text = (BASE / "queries.sql").read_text()
    blocks = re.split(r"^-- name:\s*", text, flags=re.MULTILINE)[1:]
    queries = []
    for block in blocks:
        name, _, rest = block.partition("\n")
        about_match = re.match(r"-- about:\s*(.*)\n", rest)
        about = about_match.group(1) if about_match else ""
        sql = rest[about_match.end():] if about_match else rest
        queries.append(
            {"name": name.strip(), "about": about, "sql": sql.strip()})
    return queries


# pages
@app.route("/")
def home():
    conn = get_db()
    def one(sql): return conn.execute(sql).fetchone()[0]
    stats = {
        "students": one("SELECT COUNT(*) FROM Students"),
        "teachers": one("SELECT COUNT(*) FROM Teachers"),
        "devices": one("SELECT COUNT(*) FROM Devices"),
        "checked_out": one(
            """SELECT (SELECT COUNT(*) FROM Student_Device_Assignment WHERE returnedDate IS NULL)
                    + (SELECT COUNT(*) FROM Teacher_Device_Assignment WHERE returnedDate IS NULL)"""),
        "available": len(available_devices(conn)),
        "poor": one("SELECT COUNT(*) FROM Devices WHERE condition = 'Poor'"),
    }
    conn.close()
    return render_template("home.html", stats=stats)


@app.route("/queries")
def queries():
    conn = get_db()
    results = []
    for q in load_queries():
        cur = conn.execute(q["sql"])
        results.append(
            {**q, "columns": [c[0] for c in cur.description], "rows": cur.fetchall()})
    conn.close()
    return render_template("queries.html", results=results)


def people_page(kind):
    cfg = PEOPLE[kind]
    conn = get_db()
    try:
        if request.method == "POST":
            first = request.form.get("firstName", "").strip()
            last = request.form.get("lastName", "").strip()
            email = request.form.get("email", "").strip().lower()
            if not (first and last and email):
                flash("First name, last name and email are all required.", "error")
            elif "@" not in email:
                flash("Please enter a valid email address.", "error")
            else:
                try:
                    conn.execute(
                        f"INSERT INTO {cfg['table']} ({cfg['id']}, firstName, lastName, email, createdAt) "
                        "VALUES (?, ?, ?, ?, ?)",
                        (next_id(conn, cfg["table"], cfg["id"]),
                         first, last, email, today()),
                    )
                    conn.commit()
                    flash(
                        f"Added {cfg['label'].lower()} {first} {last}.", "success")
                except sqlite3.IntegrityError:
                    flash("That email address is already in use.", "error")
            return redirect(url_for(kind))

        rows = conn.execute(
            f"""SELECT p.{cfg['id']} AS id, p.firstName, p.lastName, p.email, p.createdAt,
                       (SELECT COUNT(*) FROM {cfg['assign']} a
                        WHERE a.{cfg['id']} = p.{cfg['id']} AND a.returnedDate IS NULL) AS devicesHeld
                FROM {cfg['table']} p
                ORDER BY p.lastName, p.firstName"""
        ).fetchall()
    finally:
        conn.close()
    return render_template("people.html", kind=kind, label=cfg["label"], rows=rows)


@app.route("/students", methods=["GET", "POST"])
def students():
    return people_page("students")


@app.route("/teachers", methods=["GET", "POST"])
def teachers():
    return people_page("teachers")


@app.route("/devices", methods=["GET", "POST"])
def devices():
    conn = get_db()
    try:
        if request.method == "POST":
            f = {k: request.form.get(k, "").strip() for k in
                 ("deviceName", "assetTag", "serialNum", "location", "condition",
                  "battery", "damage", "notes")}
            error = None
            if not all(f[k] for k in ("deviceName", "assetTag", "serialNum", "location")):
                error = "Device name, asset tag, serial number and location are required."
            elif f["condition"] not in CONDITIONS:
                error = "Please choose a condition."
            elif not f["battery"].isdigit() or not 0 <= int(f["battery"]) <= 100:
                error = "Battery must be a whole number from 0 to 100."
            elif conn.execute("SELECT 1 FROM Devices WHERE assetTag = ? OR serialNum = ?",
                              (f["assetTag"], f["serialNum"])).fetchone():
                error = "A device with that asset tag or serial number already exists."

            if error:
                flash(error, "error")
            else:
                conn.execute(
                    """INSERT INTO Devices (deviceId, deviceName, assetTag, serialNum, location,
                                            condition, battery, damage, notes)
                       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)""",
                    (next_id(conn, "Devices", "deviceId"), f["deviceName"], f["assetTag"],
                     f["serialNum"], f["location"], f["condition"], f"{int(f['battery'])}%",
                     f["damage"] or "None", f["notes"]),
                )
                conn.commit()
                flash(
                    f"Added device {f['assetTag']} ({f['deviceName']}).", "success")
            return redirect(url_for("devices"))

        rows = conn.execute(
            """SELECT d.*, h.holderName, h.holderType
               FROM Devices d
               LEFT JOIN (
                   SELECT a.deviceId, s.firstName || ' ' || s.lastName AS holderName, 'Student' AS holderType
                   FROM Student_Device_Assignment a JOIN Students s ON s.studentId = a.studentId
                   WHERE a.returnedDate IS NULL
                   UNION ALL
                   SELECT a.deviceId, t.firstName || ' ' || t.lastName, 'Teacher'
                   FROM Teacher_Device_Assignment a JOIN Teachers t ON t.teacherId = a.teacherId
                   WHERE a.returnedDate IS NULL
               ) h ON h.deviceId = d.deviceId
               ORDER BY d.deviceId"""
        ).fetchall()
    finally:
        conn.close()
    return render_template("devices.html", rows=rows, conditions=CONDITIONS)


@app.route("/assign", methods=["GET", "POST"])
def assign():
    conn = get_db()
    try:
        if request.method == "POST":
            holder = request.form.get("holder", "")
            device_id = request.form.get("deviceId", "")
            kind, _, person_id = holder.partition(":")

            if not device_id.isdigit() or kind not in ("student", "teacher") or not person_id.isdigit():
                flash("Please choose both a device and a person.", "error")
                return redirect(url_for("assign"))

            device = next((d for d in available_devices(conn)
                          if d["deviceId"] == int(device_id)), None)
            cfg = PEOPLE[kind + "s"]
            person = conn.execute(
                f"SELECT firstName, lastName FROM {cfg['table']} WHERE {cfg['id']} = ?", (
                    person_id,)
            ).fetchone()

            if device is None:
                flash(
                    "That device is not available (it may already be checked out).", "error")
            elif person is None:
                flash("That person could not be found.", "error")
            else:
                conn.execute(
                    f"""INSERT INTO {cfg['assign']} (assignmentId, deviceId, {cfg['id']}, assignedDate)
                        VALUES (?, ?, ?, ?)""",
                    (next_id(conn, cfg["assign"], "assignmentId"),
                     device["deviceId"], int(person_id), today()),
                )
                conn.execute("UPDATE Devices SET assignedDate = ?, returnedDate = NULL WHERE deviceId = ?",
                             (today(), device["deviceId"]))
                conn.commit()
                flash(
                    f"Assigned {device['assetTag']} to {person['firstName']} {person['lastName']}.", "success")
                if device["condition"] == "Poor":
                    flash(f"Heads up: {device['assetTag']} is in Poor condition"
                          f"{' (' + device['damage'] + ')' if device['damage'] != 'None' else ''}.", "warning")
            return redirect(url_for("assign"))

        current = conn.execute(
            """SELECT * FROM (
               SELECT 'student' AS kind, a.assignmentId, d.assetTag, d.deviceName,
                      s.firstName || ' ' || s.lastName AS holder, 'Student' AS holderType, a.assignedDate
               FROM Student_Device_Assignment a
               JOIN Devices d ON d.deviceId = a.deviceId
               JOIN Students s ON s.studentId = a.studentId
               WHERE a.returnedDate IS NULL
               UNION ALL
               SELECT 'teacher', a.assignmentId, d.assetTag, d.deviceName,
                      t.firstName || ' ' || t.lastName, 'Teacher', a.assignedDate
               FROM Teacher_Device_Assignment a
               JOIN Devices d ON d.deviceId = a.deviceId
               JOIN Teachers t ON t.teacherId = a.teacherId
               WHERE a.returnedDate IS NULL
               ) ORDER BY assignedDate DESC, assetTag"""
        ).fetchall()
        history = conn.execute(
            """SELECT * FROM (
               SELECT d.assetTag, d.deviceName, s.firstName || ' ' || s.lastName AS holder,
                      'Student' AS holderType, a.assignedDate, a.returnedDate
               FROM Student_Device_Assignment a
               JOIN Devices d ON d.deviceId = a.deviceId
               JOIN Students s ON s.studentId = a.studentId
               WHERE a.returnedDate IS NOT NULL
               UNION ALL
               SELECT d.assetTag, d.deviceName, t.firstName || ' ' || t.lastName,
                      'Teacher', a.assignedDate, a.returnedDate
               FROM Teacher_Device_Assignment a
               JOIN Devices d ON d.deviceId = a.deviceId
               JOIN Teachers t ON t.teacherId = a.teacherId
               WHERE a.returnedDate IS NOT NULL
               ) ORDER BY returnedDate DESC, assetTag
               LIMIT 15"""
        ).fetchall()
        free = available_devices(conn)
        student_list = conn.execute(
            "SELECT studentId AS id, firstName, lastName FROM Students ORDER BY lastName, firstName").fetchall()
        teacher_list = conn.execute(
            "SELECT teacherId AS id, firstName, lastName FROM Teachers ORDER BY lastName, firstName").fetchall()
    finally:
        conn.close()
    return render_template("assign.html", current=current, history=history, free=free,
                           student_list=student_list, teacher_list=teacher_list)


@app.route("/return/<kind>/<int:assignment_id>", methods=["POST"])
def return_device(kind, assignment_id):
    if kind not in ("student", "teacher"):
        return redirect(url_for("assign"))
    cfg = PEOPLE[kind + "s"]
    conn = get_db()
    try:
        row = conn.execute(
            f"SELECT deviceId FROM {cfg['assign']} WHERE assignmentId = ? AND returnedDate IS NULL",
            (assignment_id,),
        ).fetchone()
        if row is None:
            flash("That assignment was not found or was already returned.", "error")
        else:
            conn.execute(f"UPDATE {cfg['assign']} SET returnedDate = ? WHERE assignmentId = ?",
                         (today(), assignment_id))
            conn.execute(
                "UPDATE Devices SET returnedDate = ? WHERE deviceId = ?", (today(), row["deviceId"]))
            conn.commit()
            tag = conn.execute(
                "SELECT assetTag FROM Devices WHERE deviceId = ?", (row["deviceId"],)).fetchone()[0]
            flash(f"Device {tag} marked as returned.", "success")
    finally:
        conn.close()
    return redirect(url_for("assign"))


if __name__ == "__main__":
    init_db()
    app.run(debug=True)
