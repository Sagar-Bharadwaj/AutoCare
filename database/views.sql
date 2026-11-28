USE autocare_db;

CREATE OR REPLACE VIEW vw_customer_service_history AS
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) customer_name,
       v.vehicle_id, v.registration_number, v.make, v.model,
       wo.work_order_id, wo.status work_order_status,
       wo.received_at, wo.completed_at,
       COALESCE(i.invoice_number,'Not Generated') invoice_number,
       COALESCE(i.total_amount,0) invoice_amount
FROM customers c
JOIN vehicles v ON v.customer_id=c.customer_id
LEFT JOIN work_orders wo ON wo.vehicle_id=v.vehicle_id
LEFT JOIN invoices i ON i.work_order_id=wo.work_order_id;

CREATE OR REPLACE VIEW vw_monthly_revenue AS
SELECT DATE_FORMAT(invoice_date,'%Y-%m') month,
       SUM(subtotal) invoiced_subtotal,
       SUM(tax_amount) tax_invoiced,
       SUM(total_amount) invoiced_revenue
FROM invoices
WHERE status <> 'void'
GROUP BY DATE_FORMAT(invoice_date,'%Y-%m');

CREATE OR REPLACE VIEW vw_mechanic_performance AS
SELECT s.staff_id, CONCAT(s.first_name,' ',s.last_name) mechanic_name,
       COUNT(CASE WHEN wo.status='completed' THEN 1 END) completed_jobs,
       COUNT(*) assigned_jobs,
       AVG(CASE WHEN wo.completed_at IS NOT NULL
           THEN TIMESTAMPDIFF(MINUTE,wo.started_at,wo.completed_at)/60 END) avg_completion_hours
FROM staff s
LEFT JOIN work_orders wo ON wo.mechanic_id=s.staff_id
WHERE s.is_mechanic=TRUE
GROUP BY s.staff_id,s.first_name,s.last_name;

CREATE OR REPLACE VIEW vw_inventory_status AS
SELECT spare_part_id, part_code, part_name, unit_price,
       current_stock, reorder_level,
       CASE WHEN current_stock=0 THEN 'OUT_OF_STOCK'
            WHEN current_stock<=reorder_level THEN 'LOW_STOCK'
            ELSE 'IN_STOCK' END stock_status
FROM spare_parts;

CREATE OR REPLACE VIEW vw_service_category_performance AS
SELECT sc.category_id, sc.category_name,
       COUNT(wos.service_id) service_lines,
       SUM(wos.quantity) quantity_sold,
       SUM(wos.quantity*wos.unit_price) revenue
FROM service_categories sc
JOIN services s ON s.category_id=sc.category_id
LEFT JOIN work_order_services wos ON wos.service_id=s.service_id
GROUP BY sc.category_id,sc.category_name;

CREATE OR REPLACE VIEW vw_invoice_balances AS
SELECT i.invoice_id,i.invoice_number,i.work_order_id,i.total_amount,
       COALESCE(SUM(p.amount),0) amount_paid,
       i.total_amount-COALESCE(SUM(p.amount),0) outstanding_amount,
       i.status
FROM invoices i
LEFT JOIN payments p ON p.invoice_id=i.invoice_id
GROUP BY i.invoice_id,i.invoice_number,i.work_order_id,i.total_amount,i.status;
