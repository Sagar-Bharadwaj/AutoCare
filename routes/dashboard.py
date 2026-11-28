from flask import Blueprint, redirect, render_template, session, url_for

dashboard_bp = Blueprint("dashboard", __name__)


@dashboard_bp.before_request
def require_login():
    if "user_id" not in session:
        return redirect(url_for("auth.login"))


@dashboard_bp.route("/")
def index():
    return render_template("dashboard.html")


@dashboard_bp.route("/<page>")
def management_page(page):
    allowed = {
        "customers": "Customer Management",
        "vehicles": "Vehicle Management",
        "appointments": "Appointments",
        "staff": "Staff & Mechanics",
        "services": "Services",
        "work-orders": "Work Orders",
        "inventory": "Inventory",
        "suppliers": "Suppliers",
        "invoices": "Invoices & Payments",
        "reports": "Reports & Analytics",
        "history": "Customer Service History",
    }
    if not page.startswith("api") and page in allowed:
        return render_template("management.html", page=page, title=allowed[page])
    return redirect(url_for("dashboard.index"))
