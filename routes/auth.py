from flask import Blueprint, jsonify, redirect, render_template, request, session, url_for
from werkzeug.security import check_password_hash
from services.database import fetch_one

auth_bp = Blueprint("auth", __name__)


@auth_bp.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        data = request.get_json(silent=True) or request.form
        username = (data.get("username") or "").strip()
        password = data.get("password") or ""
        user = fetch_one(
            "SELECT user_id,username,password_hash,role,is_active FROM users WHERE username=%s",
            (username,),
        )
        if not user or not user["is_active"] or not check_password_hash(user["password_hash"], password):
            if request.is_json:
                return jsonify(error="Invalid username or password"), 401
            return render_template("login.html", error="Invalid username or password")

        session.clear()
        session["user_id"] = user["user_id"]
        session["username"] = user["username"]
        session["role"] = user["role"]
        if request.is_json:
            return jsonify(message="Login successful", role=user["role"])
        return redirect(url_for("dashboard.index"))
    return render_template("login.html")


@auth_bp.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("auth.login"))


@auth_bp.route("/api/session")
def session_info():
    if "user_id" not in session:
        return jsonify(error="Authentication required"), 401
    return jsonify(
        user_id=session["user_id"],
        username=session["username"],
        role=session["role"],
    )
