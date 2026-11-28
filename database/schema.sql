CREATE DATABASE IF NOT EXISTS autocare_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE autocare_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS inventory_transactions;
DROP TABLE IF EXISTS parts_used;
DROP TABLE IF EXISTS purchase_order_items;
DROP TABLE IF EXISTS purchase_orders;
DROP TABLE IF EXISTS spare_parts;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS work_order_services;
DROP TABLE IF EXISTS work_orders;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS service_categories;
DROP TABLE IF EXISTS vehicles;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(80) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin','mechanic','customer') NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL UNIQUE,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  phone VARCHAR(20) NOT NULL UNIQUE,
  email VARCHAR(120) NULL UNIQUE,
  address VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_customers_user FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE vehicles (
  vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  registration_number VARCHAR(20) NOT NULL UNIQUE,
  make VARCHAR(60) NOT NULL,
  model VARCHAR(60) NOT NULL,
  manufacture_year SMALLINT NOT NULL,
  vin VARCHAR(17) NULL UNIQUE,
  color VARCHAR(30) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT chk_vehicle_year CHECK (manufacture_year BETWEEN 1900 AND 2100),
  CONSTRAINT fk_vehicles_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE staff (
  staff_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL UNIQUE,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  phone VARCHAR(20) NOT NULL UNIQUE,
  email VARCHAR(120) NULL UNIQUE,
  position VARCHAR(60) NOT NULL,
  is_mechanic BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_staff_user FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE service_categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE services (
  service_id INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  service_name VARCHAR(100) NOT NULL,
  description VARCHAR(255) NULL,
  standard_price DECIMAL(12,2) NOT NULL,
  estimated_minutes INT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT chk_service_price CHECK (standard_price >= 0),
  CONSTRAINT chk_service_minutes CHECK (estimated_minutes > 0),
  CONSTRAINT fk_services_category FOREIGN KEY (category_id) REFERENCES service_categories(category_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE appointments (
  appointment_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  vehicle_id INT NOT NULL,
  appointment_datetime DATETIME NOT NULL,
  status ENUM('scheduled','confirmed','completed','cancelled','no_show') NOT NULL DEFAULT 'scheduled',
  notes VARCHAR(500) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_appointments_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_appointments_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE work_orders (
  work_order_id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NULL UNIQUE,
  vehicle_id INT NOT NULL,
  mechanic_id INT NULL,
  status ENUM('pending','in_progress','completed','cancelled','on_hold') NOT NULL DEFAULT 'pending',
  received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  started_at DATETIME NULL,
  completed_at DATETIME NULL,
  odometer_reading INT NULL,
  customer_notes VARCHAR(500) NULL,
  mechanic_notes VARCHAR(500) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT chk_odometer CHECK (odometer_reading IS NULL OR odometer_reading >= 0),
  CONSTRAINT fk_wo_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_wo_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_wo_mechanic FOREIGN KEY (mechanic_id) REFERENCES staff(staff_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE work_order_services (
  work_order_id INT NOT NULL,
  service_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  unit_price DECIMAL(12,2) NOT NULL,
  notes VARCHAR(255) NULL,
  PRIMARY KEY (work_order_id, service_id),
  CONSTRAINT chk_wo_service_qty CHECK (quantity > 0),
  CONSTRAINT chk_wo_service_price CHECK (unit_price >= 0),
  CONSTRAINT fk_wos_work_order FOREIGN KEY (work_order_id) REFERENCES work_orders(work_order_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_wos_service FOREIGN KEY (service_id) REFERENCES services(service_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE suppliers (
  supplier_id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_name VARCHAR(100) NOT NULL UNIQUE,
  contact_name VARCHAR(100) NULL,
  phone VARCHAR(20) NOT NULL,
  email VARCHAR(120) NULL,
  address VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE spare_parts (
  spare_part_id INT AUTO_INCREMENT PRIMARY KEY,
  part_code VARCHAR(30) NOT NULL UNIQUE,
  part_name VARCHAR(100) NOT NULL,
  description VARCHAR(255) NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  current_stock INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 5,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT chk_part_price CHECK (unit_price >= 0),
  CONSTRAINT chk_part_stock CHECK (current_stock >= 0),
  CONSTRAINT chk_reorder_level CHECK (reorder_level >= 0)
) ENGINE=InnoDB;

CREATE TABLE purchase_orders (
  purchase_order_id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_id INT NOT NULL,
  status ENUM('draft','ordered','received','cancelled') NOT NULL DEFAULT 'ordered',
  order_date DATE NOT NULL,
  expected_date DATE NULL,
  received_date DATE NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_po_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE purchase_order_items (
  purchase_order_id INT NOT NULL,
  spare_part_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_cost DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (purchase_order_id, spare_part_id),
  CONSTRAINT chk_po_qty CHECK (quantity > 0),
  CONSTRAINT chk_po_cost CHECK (unit_cost >= 0),
  CONSTRAINT fk_poi_po FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(purchase_order_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_poi_part FOREIGN KEY (spare_part_id) REFERENCES spare_parts(spare_part_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE parts_used (
  work_order_id INT NOT NULL,
  spare_part_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  used_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (work_order_id, spare_part_id),
  CONSTRAINT chk_parts_used_qty CHECK (quantity > 0),
  CONSTRAINT chk_parts_used_price CHECK (unit_price >= 0),
  CONSTRAINT fk_pu_wo FOREIGN KEY (work_order_id) REFERENCES work_orders(work_order_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_pu_part FOREIGN KEY (spare_part_id) REFERENCES spare_parts(spare_part_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE inventory_transactions (
  transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  spare_part_id INT NOT NULL,
  transaction_type ENUM('purchase','issue','adjustment','return') NOT NULL,
  quantity_change INT NOT NULL,
  reference_type VARCHAR(30) NOT NULL,
  reference_id INT NULL,
  notes VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_inventory_change CHECK (quantity_change <> 0),
  CONSTRAINT fk_inventory_part FOREIGN KEY (spare_part_id) REFERENCES spare_parts(spare_part_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE invoices (
  invoice_id INT AUTO_INCREMENT PRIMARY KEY,
  work_order_id INT NOT NULL UNIQUE,
  invoice_number VARCHAR(30) NOT NULL UNIQUE,
  invoice_date DATE NOT NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  tax_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  total_amount DECIMAL(12,2) NOT NULL,
  status ENUM('draft','issued','partially_paid','paid','void') NOT NULL DEFAULT 'issued',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_invoice_totals CHECK (subtotal >= 0 AND tax_amount >= 0 AND discount_amount >= 0 AND total_amount >= 0),
  CONSTRAINT fk_invoice_wo FOREIGN KEY (work_order_id) REFERENCES work_orders(work_order_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  invoice_id INT NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  method ENUM('cash','card','upi','bank_transfer','other') NOT NULL,
  reference_number VARCHAR(50) NULL,
  notes VARCHAR(255) NULL,
  CONSTRAINT chk_payment_amount CHECK (amount > 0),
  CONSTRAINT fk_payment_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;
