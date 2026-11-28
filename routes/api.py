from flask import Blueprint, jsonify, request, session
from services.database import fetch_all, fetch_one, execute

api_bp = Blueprint("api", __name__)

RESOURCE_QUERIES = {
    "customers": ("SELECT * FROM customers ORDER BY customer_id DESC", "SELECT * FROM customers WHERE customer_id=%s",
                  "INSERT INTO customers(first_name,last_name,phone,email,address) VALUES(%s,%s,%s,%s,%s)",
                  "DELETE FROM customers WHERE customer_id=%s"),
    "vehicles": ("SELECT v.*,CONCAT(c.first_name,' ',c.last_name) owner_name FROM vehicles v JOIN customers c ON c.customer_id=v.customer_id ORDER BY v.vehicle_id DESC",
                 "SELECT * FROM vehicles WHERE vehicle_id=%s",
                 "INSERT INTO vehicles(customer_id,registration_number,make,model,manufacture_year,vin,color) VALUES(%s,%s,%s,%s,%s,%s,%s)",
                 "DELETE FROM vehicles WHERE vehicle_id=%s"),
    "appointments": ("SELECT a.*,CONCAT(c.first_name,' ',c.last_name) customer_name,v.registration_number FROM appointments a JOIN customers c ON c.customer_id=a.customer_id JOIN vehicles v ON v.vehicle_id=a.vehicle_id ORDER BY a.appointment_datetime DESC",
                     "SELECT * FROM appointments WHERE appointment_id=%s",
                     "INSERT INTO appointments(customer_id,vehicle_id,appointment_datetime,status,notes) VALUES(%s,%s,%s,%s,%s)",
                     "DELETE FROM appointments WHERE appointment_id=%s"),
    "staff": ("SELECT * FROM staff ORDER BY staff_id",
              "SELECT * FROM staff WHERE staff_id=%s",
              "INSERT INTO staff(first_name,last_name,phone,email,position,is_mechanic) VALUES(%s,%s,%s,%s,%s,%s)",
              "DELETE FROM staff WHERE staff_id=%s"),
    "services": ("SELECT s.*,c.category_name FROM services s JOIN service_categories c ON c.category_id=s.category_id ORDER BY s.service_id",
                 "SELECT * FROM services WHERE service_id=%s",
                 "INSERT INTO services(category_id,service_name,description,standard_price,estimated_minutes) VALUES(%s,%s,%s,%s,%s)",
                 "DELETE FROM services WHERE service_id=%s"),
    "work-orders": ("SELECT wo.*,v.registration_number,CONCAT(s.first_name,' ',s.last_name) mechanic_name FROM work_orders wo JOIN vehicles v ON v.vehicle_id=wo.vehicle_id LEFT JOIN staff s ON s.staff_id=wo.mechanic_id ORDER BY wo.work_order_id DESC",
                    "SELECT * FROM work_orders WHERE work_order_id=%s",
                    "INSERT INTO work_orders(appointment_id,vehicle_id,mechanic_id,status,odometer_reading,customer_notes) VALUES(%s,%s,%s,%s,%s,%s)",
                    "DELETE FROM work_orders WHERE work_order_id=%s"),
    "inventory": ("SELECT * FROM vw_inventory_status",
                  "SELECT * FROM spare_parts WHERE spare_part_id=%s",
                  "INSERT INTO spare_parts(part_code,part_name,description,unit_price,current_stock,reorder_level) VALUES(%s,%s,%s,%s,%s,%s)",
                  "DELETE FROM spare_parts WHERE spare_part_id=%s"),
    "suppliers": ("SELECT * FROM suppliers ORDER BY supplier_name",
                  "SELECT * FROM suppliers WHERE supplier_id=%s",
                  "INSERT INTO suppliers(supplier_name,contact_name,phone,email,address) VALUES(%s,%s,%s,%s,%s)",
                  "DELETE FROM suppliers WHERE supplier_id=%s"),
    "invoices": ("SELECT i.*,c.first_name,c.last_name,v.registration_number,COALESCE(paid.amount_paid,0) amount_paid,i.total_amount-COALESCE(paid.amount_paid,0) outstanding_amount FROM invoices i JOIN work_orders wo ON wo.work_order_id=i.work_order_id JOIN vehicles v ON v.vehicle_id=wo.vehicle_id JOIN customers c ON c.customer_id=v.customer_id LEFT JOIN (SELECT invoice_id,SUM(amount) amount_paid FROM payments GROUP BY invoice_id) paid ON paid.invoice_id=i.invoice_id ORDER BY i.invoice_id DESC",
                 "SELECT * FROM invoices WHERE invoice_id=%s",
                 "INSERT INTO invoices(work_order_id,invoice_number,invoice_date,subtotal,tax_amount,discount_amount,total_amount,status) VALUES(%s,%s,%s,%s,%s,%s,%s,%s)",
                 "DELETE FROM invoices WHERE invoice_id=%s"),
}

FIELD_PARAMS = {
    "customers": ("first_name","last_name","phone","email","address"),
    "vehicles": ("customer_id","registration_number","make","model","manufacture_year","vin","color"),
    "appointments": ("customer_id","vehicle_id","appointment_datetime","status","notes"),
    "staff": ("first_name","last_name","phone","email","position","is_mechanic"),
    "services": ("category_id","service_name","description","standard_price","estimated_minutes"),
    "work-orders": ("appointment_id","vehicle_id","mechanic_id","status","odometer_reading","customer_notes"),
    "inventory": ("part_code","part_name","description","unit_price","current_stock","reorder_level"),
    "suppliers": ("supplier_name","contact_name","phone","email","address"),
    "invoices": ("work_order_id","invoice_number","invoice_date","subtotal","tax_amount","discount_amount","total_amount","status"),
}


@api_bp.before_request
def require_login():
    if "user_id" not in session:
        return jsonify(error="Authentication required"), 401


@api_bp.route("/api/<resource>", methods=["GET", "POST"])
def resource_collection(resource):
    if resource not in RESOURCE_QUERIES:
        return jsonify(error="Unknown resource"), 404
    list_query, _, insert_query, _ = RESOURCE_QUERIES[resource]
    if request.method == "GET":
        return jsonify(fetch_all(list_query))
    if session["role"] not in ("admin", "mechanic"):
        if resource not in ("history",):
            return jsonify(error="Permission denied"), 403
    data = request.get_json(silent=True) or {}
    params = tuple(data.get(field) or None for field in FIELD_PARAMS[resource])
    try:
        inserted_id = execute(insert_query, params)
        return jsonify(id=inserted_id, message="Record created"), 201
    except Exception as exc:
        return jsonify(error=str(exc)), 400


@api_bp.route("/api/<resource>/<int:item_id>", methods=["GET", "DELETE"])
def resource_item(resource, item_id):
    if resource not in RESOURCE_QUERIES:
        return jsonify(error="Unknown resource"), 404
    _, get_query, _, delete_query = RESOURCE_QUERIES[resource]
    if request.method == "GET":
        item = fetch_one(get_query, (item_id,))
        return jsonify(item) if item else (jsonify(error="Not found"), 404)
    if session["role"] != "admin":
        return jsonify(error="Permission denied"), 403
    try:
        execute(delete_query, (item_id,))
        return jsonify(message="Record deleted")
    except Exception as exc:
        return jsonify(error=str(exc)), 400


@api_bp.route("/api/history")
def history():
    if session["role"] == "customer":
        rows = fetch_all("""
            SELECT h.* FROM vw_customer_service_history h
            JOIN vehicles v ON v.vehicle_id=h.vehicle_id
            JOIN customers c ON c.customer_id=v.customer_id
            JOIN users u ON u.user_id=c.user_id
            WHERE u.user_id=%s
        """, (session["user_id"],))
    else:
        rows = fetch_all("SELECT * FROM vw_customer_service_history")
    return jsonify(rows)
