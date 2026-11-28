from flask import Blueprint, jsonify, session
from services.database import fetch_all, fetch_one

analytics_bp = Blueprint("analytics", __name__)


@analytics_bp.before_request
def require_login():
    if "user_id" not in session:
        return jsonify(error="Authentication required"), 401


@analytics_bp.route("/api/analytics/overview")
def overview():
    data = fetch_one("""
        SELECT
          (SELECT COUNT(*) FROM customers) total_customers,
          (SELECT COUNT(*) FROM vehicles) total_vehicles,
          (SELECT COUNT(*) FROM work_orders) total_work_orders,
          (SELECT COUNT(*) FROM work_orders WHERE status='completed') completed_work_orders,
          (SELECT COALESCE(SUM(total_amount),0) FROM invoices WHERE status <> 'void') invoiced_revenue,
          (SELECT COALESCE(SUM(amount),0) FROM payments) payments_received,
          (SELECT COALESCE(SUM(outstanding_amount),0) FROM vw_invoice_balances) pending_payments
    """)
    return jsonify(data)


@analytics_bp.route("/api/analytics/monthly-revenue")
def monthly_revenue():
    return jsonify(fetch_all("SELECT * FROM vw_monthly_revenue ORDER BY month"))


@analytics_bp.route("/api/analytics/category-revenue")
def category_revenue():
    return jsonify(fetch_all("SELECT category_name,revenue FROM vw_service_category_performance ORDER BY revenue DESC"))


@analytics_bp.route("/api/analytics/work-orders")
def work_order_status():
    return jsonify(fetch_all("SELECT status,COUNT(*) AS total FROM work_orders GROUP BY status"))


@analytics_bp.route("/api/analytics/most-requested")
def most_requested():
    return jsonify(fetch_all("""
        SELECT s.service_name,COUNT(wos.service_id) AS total_requests
        FROM services s JOIN work_order_services wos ON wos.service_id=s.service_id
        GROUP BY s.service_id,s.service_name ORDER BY total_requests DESC LIMIT 10
    """))


@analytics_bp.route("/api/analytics/inventory")
def inventory():
    return jsonify(fetch_all("""
        SELECT part_name,current_stock,reorder_level,stock_status
        FROM vw_inventory_status ORDER BY current_stock
    """))


@analytics_bp.route("/api/analytics/mechanics")
def mechanics():
    return jsonify(fetch_all("SELECT * FROM vw_mechanic_performance"))


@analytics_bp.route("/api/analytics/top-customers")
def top_customers():
    return jsonify(fetch_all("""
        SELECT c.customer_id,CONCAT(c.first_name,' ',c.last_name) customer_name,
               COALESCE(SUM(i.total_amount),0) spending
        FROM customers c
        LEFT JOIN vehicles v ON v.customer_id=c.customer_id
        LEFT JOIN work_orders wo ON wo.vehicle_id=v.vehicle_id
        LEFT JOIN invoices i ON i.work_order_id=wo.work_order_id
        GROUP BY c.customer_id,c.first_name,c.last_name
        ORDER BY spending DESC LIMIT 10
    """))
