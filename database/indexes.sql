USE autocare_db;

CREATE INDEX idx_customers_name ON customers(last_name, first_name);
CREATE INDEX idx_vehicles_customer ON vehicles(customer_id);
CREATE INDEX idx_appointments_customer ON appointments(customer_id);
CREATE INDEX idx_appointments_vehicle ON appointments(vehicle_id);
CREATE INDEX idx_appointments_datetime ON appointments(appointment_datetime);
CREATE INDEX idx_work_orders_vehicle ON work_orders(vehicle_id);
CREATE INDEX idx_work_orders_mechanic_status ON work_orders(mechanic_id, status);
CREATE INDEX idx_work_orders_received ON work_orders(received_at);
CREATE INDEX idx_services_category ON services(category_id);
CREATE INDEX idx_parts_code ON spare_parts(part_code);
CREATE INDEX idx_inventory_part ON inventory_transactions(spare_part_id, created_at);
CREATE INDEX idx_payments_invoice ON payments(invoice_id);
CREATE INDEX idx_invoices_status ON invoices(status);
