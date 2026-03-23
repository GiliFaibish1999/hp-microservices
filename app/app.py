from flask import Flask, request, render_template, redirect, url_for, session
from werkzeug.security import generate_password_hash, check_password_hash
import sqlite3
import os
import signal
import sys
import mysql.connector

app = Flask(__name__)
app.secret_key = "hogwarts-secret-key"

DB_PATH = os.getenv("DB_PATH", "/data/users.db")

# ---------- DATABASE ----------

def get_db():
    return sqlite3.connect(DB_PATH)

def init_db():
    conn = get_db()
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            username TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL,
            animal TEXT NOT NULL,
            house TEXT NOT NULL,
            views_on_magic TEXT NOT NULL
        )
    """)
    conn.commit()
    conn.close()

init_db()

# ---------- SPELLS EXTERNAL DATABASE CONNECTION ----------

def get_spells_db():
    return mysql.connector.connect(
        host=os.getenv("SPELLS_DB_HOST"),
        user=os.getenv("SPELLS_DB_USER"),
        password=os.getenv("SPELLS_DB_PASSWORD"),
        database=os.getenv("SPELLS_DB_NAME"),
        port=os.getenv("SPELLS_DB_PORT")
    )

# ---------- HEALTH ----------

@app.route("/health")
def health():
    return "OK", 200

@app.route("/ready")
def ready():
    try:
        conn = get_db()
        conn.execute("SELECT 1")
        conn.close()
        return "READY", 200
    except Exception:
        return "NOT READY", 500

@app.route("/check_spells")
def check_spells():
    try:
        conn = get_spells_db()
        cursor = conn.cursor()
        cursor.execute("Select * FROM spells;")
        rows = cursor.fetchall()
        conn.close()
        return f"SPELLS READY: {len(rows)} rows", 200
    except Exception as e:
        return f"SPELLS NOTTT READY: {str(e)}", 500

# ---------- ROUTES ----------

@app.route("/")
def home():
    return render_template("home.html")

@app.route("/signup", methods=["GET", "POST"])
def signup():
    if request.method == "POST":
        data = request.form

        first_name = data.get("First-name")
        last_name = data.get("Last-name")
        username = data.get("username")
        password = data.get("password")
        animal = data.get("Animals")
        house = data.get("houses")
        views = data.get("textarea")

        if not all([first_name, last_name, username, password, animal, house, views]):
            return "All fields required", 400

        hashed = generate_password_hash(password)

        try:
            conn = get_db()
            cursor = conn.cursor()
            cursor.execute("""
                INSERT INTO users
                (first_name, last_name, username, password, animal, house, views_on_magic)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, (first_name, last_name, username, hashed, animal, house, views))
            conn.commit()
            conn.close()

            return redirect(url_for("login"))

        except sqlite3.IntegrityError:
            return "Username already exists", 409

    return render_template("signup.html")

@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        username = request.form.get("username")
        password = request.form.get("password")

        conn = get_db()
        cursor = conn.cursor()
        cursor.execute("SELECT password FROM users WHERE username = ?", (username,))
        user = cursor.fetchone()
        conn.close()

        if user and check_password_hash(user[0], password):
            session["user"] = username
            return redirect(url_for("dashboard"))

        return "Invalid credentials", 401

    return render_template("login.html")

@app.route("/dashboard")
def dashboard():
    if "user" not in session:
        return redirect(url_for("login"))
    return render_template("dashboard.html", username=session["user"])

@app.route("/students")
def students():
    if "user" not in session:
        return redirect(url_for("login"))

    conn = get_db()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT id, first_name, last_name, house, username
        FROM users
    """)
    students = cursor.fetchall()
    conn.close()

    return render_template(
        "students.html",
        students=students,
        current_user=session["user"]
    )

@app.route("/delete_student/<int:student_id>", methods=["POST"])
def delete_student(student_id):
    if "user" not in session:
        return redirect(url_for("login"))

    conn = get_db()
    cursor = conn.cursor()

    cursor.execute("SELECT username FROM users WHERE id = ?", (student_id,))
    target = cursor.fetchone()

    if not target:
        conn.close()
        return "User not found", 404

    if target[0] == session["user"]:
        conn.close()
        return "You cannot delete yourself", 403

    cursor.execute("DELETE FROM users WHERE id = ?", (student_id,))
    conn.commit()
    conn.close()

    return redirect(url_for("students"))

@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("home"))

@app.route("/spells")
def spells():
    if "user" not in session:
        return redirect(url_for("login"))

    filter_type = request.args.get("filter", "all")

    conn = get_spells_db()
    cursor = conn.cursor()

    if filter_type == "mine":
        # Get user house
        user_conn = get_db()
        user_cursor = user_conn.cursor()
        user_cursor.execute(
            "SELECT house FROM users WHERE username = ?",
            (session["user"],)
        )
        house = user_cursor.fetchone()[0]
        user_conn.close()

        color_map = {
            "HUFFLEPUFF": "Yellow",
            "SLYTHERIN": "Green",
            "GRYFFINDOR": "Red",
            "RAVENCLAW": "Blue"
        }

        spell_color = color_map.get(house, None)

        cursor.execute("SELECT * FROM spells WHERE color = %s", (spell_color,))
    else:
        cursor.execute("SELECT * FROM spells")

    spells = cursor.fetchall()
    conn.close()

    return render_template("spells.html", spells=spells)

# ---------- SHUTDOWN ----------

def shutdown_handler(sig, frame):
    sys.exit(0)

signal.signal(signal.SIGTERM, shutdown_handler)
