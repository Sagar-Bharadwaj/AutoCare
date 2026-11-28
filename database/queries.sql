USE autocare_db;

-- 1. All customers
SELECT * FROM customers ORDER BY last_name, first_name;
-- 2. Vehicles for customer 1
SELECT * FROM vehicles WHERE customer_id=1;
-- 3. Scheduled appointments
SELECT * FROM appointments WHERE status='scheduled' ORDER BY appointment_datetime;
-- 4. Inner join appointments with customer and vehicle
SELECT a.appointment_id,c.first_name,c.last_name,v.registration_number,a.appointment_datetime
FROM appointments a INNER JOIN customers c ON c.customer_id=a.customer_id
INNER JOIN vehicles v ON v.vehicle_id=a.vehicle_id;
-- 5. Left join outstanding invoices
SELECT wo.work_order_id,i.invoice_number,i.total_amount
FROM work_orders wo LEFT JOIN invoices i ON i.work_order_id=wo.work_order_id;
-- 6. Work orders with mechanics
SELECT wo.work_order_id,wo.status,CONCAT(s.first_name,' ',s.last_name) mechanic
FROM work_orders wo LEFT JOIN staff s ON s.staff_id=wo.mechanic_id;
-- 7. Nested subquery: customers with invoices over average
SELECT DISTINCT c.customer_id,CONCAT(c.first_name,' ',c.last_name) customer_name
FROM customers c JOIN vehicles v ON v.customer_id=c.customer_id
JOIN work_orders wo ON wo.vehicle_id=v.vehicle_id JOIN invoices i ON i.work_order_id=wo.work_order_id
WHERE i.total_amount>(SELECT AVG(total_amount) FROM invoices);
-- 8. Correlated subquery: latest appointment per vehicle
SELECT v.vehicle_id,v.registration_number,
(SELECT MAX(a.appointment_datetime) FROM appointments a WHERE a.vehicle_id=v.vehicle_id) latest_appointment
FROM vehicles v;
-- 9. Count vehicles per customer
SELECT c.customer_id,CONCAT(c.first_name,' ',c.last_name) name,COUNT(v.vehicle_id) vehicle_count
FROM customers c LEFT JOIN vehicles v ON v.customer_id=c.customer_id
GROUP BY c.customer_id,c.first_name,c.last_name;
-- 10. Customer spending
SELECT c.customer_id,CONCAT(c.first_name,' ',c.last_name) name,SUM(i.total_amount) spending
FROM customers c JOIN vehicles v ON v.customer_id=c.customer_id
JOIN work_orders wo ON wo.vehicle_id=v.vehicle_id JOIN invoices i ON i.work_order_id=wo.work_order_id
GROUP BY c.customer_id,c.first_name,c.last_name ORDER BY spending DESC;
-- 11. Repeat customers
SELECT c.customer_id,CONCAT(c.first_name,' ',c.last_name) name,COUNT(wo.work_order_id) completed_jobs
FROM customers c JOIN vehicles v ON v.customer_id=c.customer_id
JOIN work_orders wo ON wo.vehicle_id=v.vehicle_id
WHERE wo.status='completed'
GROUP BY c.customer_id,c.first_name,c.last_name HAVING COUNT(wo.work_order_id)>1;
-- 12. Most requested services
SELECT s.service_name,COUNT(wos.service_id) times_requested,SUM(wos.quantity*wos.unit_price) revenue
FROM services s JOIN work_order_services wos ON wos.service_id=s.service_id
GROUP BY s.service_id,s.service_name ORDER BY times_requested DESC;
-- 13. Work order status counts
SELECT status,COUNT(*) total FROM work_orders GROUP BY status;
-- 14. Low stock parts
SELECT * FROM vw_inventory_status WHERE stock_status IN ('LOW_STOCK','OUT_OF_STOCK');
-- 15. Most consumed parts
SELECT sp.part_name,SUM(pu.quantity) quantity_used,SUM(pu.quantity*pu.unit_price) part_cost
FROM spare_parts sp JOIN parts_used pu ON pu.spare_part_id=sp.spare_part_id
GROUP BY sp.spare_part_id,sp.part_name ORDER BY quantity_used DESC;
-- 16. Monthly revenue
SELECT * FROM vw_monthly_revenue ORDER BY month;
-- 17. Outstanding invoice balances
SELECT invoice_number,total_amount,amount_paid,outstanding_amount
FROM vw_invoice_balances WHERE outstanding_amount>0;
-- 18. Average invoice
SELECT AVG(total_amount) average_invoice FROM invoices;
-- 19. Purchase expenditure
SELECT SUM(quantity*unit_cost) purchase_expenditure FROM purchase_order_items;
-- 20. Inventory movements
SELECT spare_part_id,transaction_type,SUM(quantity_change) net_movement
FROM inventory_transactions GROUP BY spare_part_id,transaction_type;
-- 21. Mechanic workload
SELECT mechanic_name,assigned_jobs,completed_jobs,avg_completion_hours
FROM vw_mechanic_performance;
-- 22. Revenue by category
SELECT category_name,revenue FROM vw_service_category_performance ORDER BY revenue DESC;
-- 23. Service monthly demand
SELECT DATE_FORMAT(received_at,'%Y-%m') month,COUNT(*) work_orders
FROM work_orders GROUP BY DATE_FORMAT(received_at,'%Y-%m') ORDER BY month;
-- 24. Average work order cost
SELECT AVG(v.total_amount) avg_completed_work_order_cost
FROM vw_invoice_balances v JOIN invoices i ON i.invoice_id=v.invoice_id;
-- 25. Business overview
SELECT
(SELECT COUNT(*) FROM customers) total_customers,
(SELECT COUNT(*) FROM vehicles) total_vehicles,
(SELECT COUNT(*) FROM work_orders) total_work_orders,
(SELECT COUNT(*) FROM work_orders WHERE status='completed') completed_work_orders,
(SELECT COALESCE(SUM(total_amount),0) FROM invoices WHERE status<> 'void') invoiced_revenue,
(SELECT COALESCE(SUM(outstanding_amount),0) FROM vw_invoice_balances) pending_payments;
