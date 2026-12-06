-- =====================================================================
-- Alternative trigger set: one trigger per operation (6 triggers).
-- project_setup.sql already creates two combined audit triggers.
-- Use EITHER those OR this file, not both, or every change is logged twice.
-- To switch to this version, first run:
--   DROP TRIGGER trg_audit_medicine_price;
--   DROP TRIGGER trg_audit_orders_status;
-- =====================================================================

-- Trigger 1: Medicine INSERT

CREATE OR REPLACE TRIGGER trg_med_insert
AFTER INSERT ON Medicine
FOR EACH ROW
BEGIN
  INSERT INTO Audit_Medicine
  VALUES (
    seq_audit_medicine.NEXTVAL,
    :NEW.medicine_id,
    'INSERT',
    NULL,
    :NEW.price,
    USER,
    SYSTIMESTAMP
  );
END;
/


-- Trigger 2: Medicine UPDATE (Price Change)

CREATE OR REPLACE TRIGGER trg_med_update
AFTER UPDATE OF price ON Medicine
FOR EACH ROW
BEGIN
  INSERT INTO Audit_Medicine
  VALUES (
    seq_audit_medicine.NEXTVAL,
    :OLD.medicine_id,
    'UPDATE',
    :OLD.price,
    :NEW.price,
    USER,
    SYSTIMESTAMP
  );
END;
/



-- Trigger 3: Medicine DELETE

CREATE OR REPLACE TRIGGER trg_med_delete
AFTER DELETE ON Medicine
FOR EACH ROW
BEGIN
  INSERT INTO Audit_Medicine
  VALUES (
    seq_audit_medicine.NEXTVAL,
    :OLD.medicine_id,
    'DELETE',
    :OLD.price,
    NULL,
    USER,
    SYSTIMESTAMP
  );
END;
/



-- Trigger 4: Orders INSERT

CREATE OR REPLACE TRIGGER trg_order_insert
AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
  INSERT INTO Audit_Orders
  VALUES (
    seq_audit_orders.NEXTVAL,
    :NEW.order_id,
    'INSERT',
    NULL,
    :NEW.status,
    USER,
    SYSTIMESTAMP
  );
END;
/



-- Trigger 5: Orders UPDATE (Status Change)

CREATE OR REPLACE TRIGGER trg_order_update
AFTER UPDATE OF status ON Orders
FOR EACH ROW
BEGIN
  INSERT INTO Audit_Orders
  VALUES (
    seq_audit_orders.NEXTVAL,
    :OLD.order_id,
    'UPDATE',
    :OLD.status,
    :NEW.status,
    USER,
    SYSTIMESTAMP
  );
END;
/


-- Trigger 6: Orders DELETE

CREATE OR REPLACE TRIGGER trg_order_delete
AFTER DELETE ON Orders
FOR EACH ROW
BEGIN
  INSERT INTO Audit_Orders
  VALUES (
    seq_audit_orders.NEXTVAL,
    :OLD.order_id,
    'DELETE',
    :OLD.status,
    NULL,
    USER,
    SYSTIMESTAMP
  );
END;
/


COMMIT;



-- To see the audit tables:
-- SELECT * FROM Audit_Medicine;
-- SELECT * FROM Audit_Orders;

