USE autocare_db;

DROP PROCEDURE IF EXISTS create_work_order;
DELIMITER //
CREATE PROCEDURE create_work_order(
  IN p_appointment_id INT,
  IN p_vehicle_id INT,
  IN p_mechanic_id INT,
  IN p_odometer INT,
  OUT p_work_order_id INT
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  START TRANSACTION;
  INSERT INTO work_orders (
    appointment_id, vehicle_id, mechanic_id, status, odometer_reading
  ) VALUES (
    p_appointment_id, p_vehicle_id, p_mechanic_id, 'pending', p_odometer
  );
  SET p_work_order_id = LAST_INSERT_ID();
  IF p_appointment_id IS NOT NULL THEN
    UPDATE appointments SET status = 'completed'
    WHERE appointment_id = p_appointment_id;
  END IF;
  COMMIT;
END //

DROP PROCEDURE IF EXISTS record_parts_usage //
CREATE PROCEDURE record_parts_usage(
  IN p_work_order_id INT,
  IN p_spare_part_id INT,
  IN p_quantity INT
)
BEGIN
  DECLARE v_price DECIMAL(12,2);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  SELECT unit_price INTO v_price FROM spare_parts
  WHERE spare_part_id = p_spare_part_id FOR UPDATE;
  IF v_price IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Spare part not found';
  END IF;
  START TRANSACTION;
  INSERT INTO parts_used (
    work_order_id, spare_part_id, quantity, unit_price
  ) VALUES (
    p_work_order_id, p_spare_part_id, p_quantity, v_price
  );
  COMMIT;
END //

DROP PROCEDURE IF EXISTS generate_invoice //
CREATE PROCEDURE generate_invoice(
  IN p_work_order_id INT,
  IN p_tax_percent DECIMAL(5,2),
  OUT p_invoice_id INT
)
BEGIN
  DECLARE v_subtotal DECIMAL(12,2);
  DECLARE v_tax DECIMAL(12,2);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  START TRANSACTION;
  SELECT COALESCE(SUM(quantity * unit_price), 0)
    + COALESCE((SELECT SUM(quantity * unit_price) FROM parts_used WHERE work_order_id = p_work_order_id), 0)
  INTO v_subtotal
  FROM work_order_services
  WHERE work_order_id = p_work_order_id;

  SET v_tax = ROUND(v_subtotal * p_tax_percent / 100, 2);
  INSERT INTO invoices (
    work_order_id, invoice_number, invoice_date,
    subtotal, tax_amount, discount_amount, total_amount, status
  ) VALUES (
    p_work_order_id, CONCAT('INV-', LPAD(p_work_order_id, 6, '0'), '-', LPAD(YEAR(CURDATE()), 4, '0')),
    CURDATE(), v_subtotal, v_tax, 0, v_subtotal + v_tax, 'issued'
  );
  SET p_invoice_id = LAST_INSERT_ID();
  COMMIT;
END //

DROP PROCEDURE IF EXISTS record_payment //
CREATE PROCEDURE record_payment(
  IN p_invoice_id INT,
  IN p_amount DECIMAL(12,2),
  IN p_method VARCHAR(20),
  IN p_reference VARCHAR(50)
)
BEGIN
  DECLARE v_total DECIMAL(12,2);
  DECLARE v_paid DECIMAL(12,2);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  START TRANSACTION;
  SELECT total_amount INTO v_total FROM invoices WHERE invoice_id = p_invoice_id FOR UPDATE;
  IF v_total IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invoice not found';
  END IF;
  SELECT COALESCE(SUM(amount), 0) INTO v_paid FROM payments WHERE invoice_id = p_invoice_id;
  IF v_paid + p_amount > v_total THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment exceeds outstanding invoice amount';
  END IF;
  INSERT INTO payments(invoice_id, amount, method, reference_number)
  VALUES (p_invoice_id, p_amount, p_method, p_reference);
  IF v_paid + p_amount = v_total THEN
    UPDATE invoices SET status = 'paid' WHERE invoice_id = p_invoice_id;
  ELSE
    UPDATE invoices SET status = 'partially_paid' WHERE invoice_id = p_invoice_id;
  END IF;
  COMMIT;
END //
DELIMITER ;
