"""CS 480 Team 8 (Gym), D5 front end.

Flask + mysql-connector-python. Every query uses parameterized SQL (%s
placeholders); no ORM.

Run:
    pip install -r requirements.txt
    export DB_USER=root DB_PASSWORD=yourpassword   # see README for all vars
    python app.py
Then open http://127.0.0.1:5000
"""
import os

import mysql.connector
from flask import Flask, render_template, request

app = Flask(__name__)

DB_CONFIG = {
    "host": os.environ.get("DB_HOST", "localhost"),
    "port": int(os.environ.get("DB_PORT", "3306")),
    "user": os.environ.get("DB_USER", "root"),
    "password": os.environ.get("DB_PASSWORD", ""),
    "database": os.environ.get("DB_NAME", "gym"),
}


def get_conn():
    return mysql.connector.connect(**DB_CONFIG)


def run_select(sql, params=()):
    """Run a SELECT and return (column names, rows)."""
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute(sql, params)
        rows = cur.fetchall()
        cols = [d[0] for d in cur.description]
        return cols, rows
    finally:
        conn.close()


# ---------------------------------------------------------------------
# 1. List page: all sessions with class, trainer and how full they are
# ---------------------------------------------------------------------
SESSIONS_SQL = """
SELECT s.session_id, s.session_date, s.start_time, s.room,
       c.name AS class_name, t.name AS trainer_name,
       COUNT(b.member_id) AS booked, s.capacity
FROM session s
JOIN gym_class c ON c.class_id = s.class_id
JOIN trainer   t ON t.trainer_id = s.trainer_id
LEFT JOIN booking b ON b.session_id = s.session_id
GROUP BY s.session_id, s.session_date, s.start_time, s.room,
         c.name, t.name, s.capacity
ORDER BY s.session_date, s.start_time
"""


@app.route("/")
def sessions():
    cols, rows = run_select(SESSIONS_SQL)
    return render_template("table.html", title="Sessions",
                           intro="Every session, with how many spots are booked.",
                           cols=cols, rows=rows)


# ---------------------------------------------------------------------
# 2. Search: members by name or email
# ---------------------------------------------------------------------
MEMBER_SEARCH_SQL = """
SELECT m.member_id, m.name, m.email, p.name AS plan
FROM member m
JOIN membership_plan p ON p.plan_id = m.plan_id
WHERE m.name LIKE %s OR m.email LIKE %s
ORDER BY m.name
"""


@app.route("/members")
def members():
    q = request.args.get("q", "").strip()
    pattern = f"%{q}%"
    cols, rows = run_select(MEMBER_SEARCH_SQL, (pattern, pattern))
    return render_template("members.html", q=q, cols=cols, rows=rows)


# ---------------------------------------------------------------------
# 3. Report: D4 Q11, equipment each class needs (3-table join)
# ---------------------------------------------------------------------
Q11_SQL = """
SELECT c.name AS class_name, e.name AS equipment,
       ce.quantity_needed, e.total_quantity
FROM class_equipment ce
JOIN gym_class c ON c.class_id = ce.class_id
JOIN equipment e ON e.equipment_id = ce.equipment_id
ORDER BY c.name, e.name
"""


@app.route("/report")
def report():
    cols, rows = run_select(Q11_SQL)
    return render_template("table.html", title="Report: equipment per class (D4 Q11)",
                           intro="Runs D4 Q11, a 3-table join of gym_class, "
                                 "class_equipment and equipment.",
                           cols=cols, rows=rows, sql=Q11_SQL.strip())


# ---------------------------------------------------------------------
# 4. Booking insert form: checks capacity, shows DB errors
# ---------------------------------------------------------------------
@app.route("/book", methods=["GET", "POST"])
def book():
    message, ok = None, False
    form = {"member_id": "", "session_id": ""}

    if request.method == "POST":
        form = {k: request.form.get(k, "").strip() for k in form}
        try:
            member_id = int(form["member_id"])
            session_id = int(form["session_id"])
        except ValueError:
            message = "Member ID and Session ID must be whole numbers."
        else:
            message, ok = insert_booking(member_id, session_id)

    _, member_opts = run_select("SELECT member_id, name FROM member ORDER BY member_id")
    _, session_opts = run_select(
        "SELECT s.session_id, s.session_date, c.name FROM session s "
        "JOIN gym_class c ON c.class_id = s.class_id ORDER BY s.session_id")
    return render_template("book.html", message=message, ok=ok, form=form,
                           member_opts=member_opts, session_opts=session_opts)


def insert_booking(member_id, session_id):
    """Insert one booking inside a transaction. Returns (message, ok)."""
    conn = get_conn()
    try:
        conn.start_transaction()
        cur = conn.cursor()

        # Lock the session row so two people can not take the last spot at once.
        cur.execute("SELECT capacity FROM session WHERE session_id = %s FOR UPDATE",
                    (session_id,))
        row = cur.fetchone()
        if row is not None:
            capacity = row[0]
            cur.execute("SELECT COUNT(*) FROM booking WHERE session_id = %s",
                        (session_id,))
            booked = cur.fetchone()[0]
            if booked >= capacity:
                conn.rollback()
                return (f"Session {session_id} is full ({booked}/{capacity}). "
                        "Booking not added.", False)
        # If the session does not exist we still run the INSERT, so the
        # database's foreign key error is shown to the user.

        cur.execute("INSERT INTO booking (member_id, session_id, booked_at, attended) "
                    "VALUES (%s, %s, NOW(), FALSE)",
                    (member_id, session_id))
        conn.commit()
        return f"Booked member {member_id} into session {session_id}.", True
    except mysql.connector.Error as e:
        conn.rollback()
        return f"Database error {e.errno}: {e.msg}", False
    finally:
        conn.close()


@app.errorhandler(mysql.connector.Error)
def db_error(e):
    return render_template("error.html", error=f"Database error {e.errno}: {e.msg}"), 500


if __name__ == "__main__":
    app.run(debug=True)
