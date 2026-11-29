# CS 480 Team 8: Gym Database

A MySQL database for a gym: members, membership plans, trainers, classes, sessions, bookings and equipment. It comes with a small Flask web front end.

## Files

| File | What it is |
|---|---|
| `schema.sql` | D3 schema. It creates the `gym` database and all tables. |
| `data.sql` | Sample data: 25 members, 20 trainers, 20 classes, 30 sessions and 81 bookings. |
| `queries.sql` | D4 queries Q1–Q12. |
| `frontend/` | D5 web app (Flask + mysql-connector-python). |
| `docs/` | D3 schema PDF and other docs. |

## 1. Set up the database

You need MySQL 8 (or MariaDB 10.5+).

```bash
mysql -u root -p < schema.sql
mysql -u root -p < data.sql
mysql -u root -p gym < queries.sql     # optional: runs the D4 queries
```

`schema.sql` drops and recreates the `gym` database. Running it again resets everything.

## 2. Run the front end

Python 3.9+.

```bash
cd frontend
pip install -r requirements.txt
```

Set your MySQL login. These are the only settings the app reads:

| Variable | Default |
|---|---|
| `DB_HOST` | `localhost` |
| `DB_PORT` | `3306` |
| `DB_USER` | `root` |
| `DB_PASSWORD` | *(empty)* |
| `DB_NAME` | `gym` |

macOS / Linux:
```bash
export DB_PASSWORD=yourpassword
python app.py
```

Windows (PowerShell):
```powershell
$env:DB_PASSWORD="yourpassword"
python app.py
```

Then open http://127.0.0.1:5000

## 3. Pages

| Page | URL | What it does |
|---|---|---|
| Sessions (list) | `/` | Every session with class, trainer, room, and booked vs. capacity. |
| Member search | `/members?q=...` | Searches members by name or email. The match is partial, so `park` finds Alice Park. |
| Report | `/report` | Runs D4 **Q11** (equipment each class needs, 3-table join) and shows the SQL. |
| Book a session | `/book` | Inserts a row into `booking`. See below. |

### Booking form

1. It opens a transaction and locks the session row (`SELECT ... FOR UPDATE`).
2. It counts the session's current bookings. If the session is full, it rolls back and shows "Session X is full".
3. Otherwise it inserts the booking and commits.
4. Any MySQL error is rolled back and shown on the page with its error code.

Things to try in the demo:

| Input | Result |
|---|---|
| Member 24, session 23 | Booked |
| Same again | `Database error 1062: Duplicate entry` (primary key) |
| Member 999, session 23 | `Database error 1452` (foreign key on member) |
| Member 24, session 21, then member 25, session 21 | The first fills the session (5/5); the second says "Session 21 is full" |
| Letters instead of numbers | "Member ID and Session ID must be whole numbers." |

To reset the data after a demo, run `schema.sql` and `data.sql` again.

## Notes

- All SQL in the app is parameterized (`%s` placeholders passed to `cursor.execute`). Nothing is built by string formatting, so input like `' OR 1=1 --` in the search box just finds no members. There is no ORM.
- Each request opens its own connection and closes it when done.
