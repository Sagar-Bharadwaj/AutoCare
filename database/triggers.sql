USE autocare_db;

DROP TRIGGER IF EXISTS trg_parts_used_before_insert;
DELIMITER //
CREATE TRIGGER trg_parts_used_before_insert
BEFORE INSERT ON parts_used
FOR EACH ROW
BEGIN
  DECLARE v_stock INT;
  SELECT current_stock INTO v_stock FROM spare_parts
  WHERE spare_part_id = NEW.spare_part_id FOR UPDATE;
  IF v_stock IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Spare part not found';
  END IF;
  IF NEW.quantity > v_stock THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient spare-part stock';
  END IF;
END //

DROP TRIGGER IF EXISTS trg_parts_used_after_insert //
CREATE TRIGGER trg_parts_used_after_insert
AFTER INSERT ON parts_used
FOR EACH ROW
BEGIN
  UPDATE spare_parts
  SET current_stock = current_stock - NEW.quantity
  WHERE spare_part_id = NEW.spare_part_id;
  INSERT INTO inventory_transactions(
    spare_part_id, transaction_type, quantity_change,
    reference_type, reference_id, notes
  ) VALUES (
    NEW.spare_part_id, 'issue', -NEW.quantity,
    'work_order', NEW.work_order_id, 'Parts consumed in work order'
  );
END //

DROP TRIGGER IF EXISTS trg_purchase_items_after_insert //
CREATE TRIGGER trg_purchase_items_after_insert
AFTER INSERT ON purchase_order_items
FOR EACH ROW
BEGIN
  IF (SELECT status FROM purchase_orders WHERE purchase_order_id=NEW.purchase_order_id)='received' THEN
    UPDATE spare_parts
    SET current_stock = current_stock + NEW.quantity
    WHERE spare_part_id = NEW.spare_part_id;
    INSERT INTO inventory_transactions(
      spare_part_id, transaction_type, quantity_change,
      reference_type, reference_id, notes
    ) VALUES (
      NEW.spare_part_id, 'purchase', NEW.quantity,
      'purchase_order', NEW.purchase_order_id, 'Parts received through purchase order'
    );
  END IF;
END //

DROP TRIGGER IF EXISTS trg_payment_before_insert //
CREATE TRIGGER trg_payment_before_insert
BEFORE INSERT ON payments
FOR EACH ROW
BEGIN
  DECLARE v_total DECIMAL(12,2);
  DECLARE v_paid DECIMAL(12,2);
  SELECT total_amount INTO v_total FROM invoices
  WHERE invoice_id = NEW.invoice_id;
  IF v_total IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invoice not found';
  END IF;
  SELECT COALESCE(SUM(amount), 0) INTO v_paid
  FROM payments WHERE invoice_id = NEW.invoice_id;
  IF NEW.amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment amount must be positive';
  END IF;
  IF v_paid + NEW.amount > v_total THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment exceeds outstanding amount';
  END IF;
END //
DELIMITER ;
