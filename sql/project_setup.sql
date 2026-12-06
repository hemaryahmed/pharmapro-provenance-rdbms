
-- 1) DROP 

BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER trg_audit_medicine_price'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER trg_audit_orders_status'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

BEGIN EXECUTE IMMEDIATE 'DROP TABLE audit_orders';   EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE audit_medicine'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE payments';    EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE order_items'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE orders';      EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE medicine';    EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE customer';    EXCEPTION WHEN OTHERS THEN NULL; END;
/

BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_audit_medicine'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_audit_orders';   EXCEPTION WHEN OTHERS THEN NULL; END;
/


-- 2) MAIN TABLES 

-- CUSTOMER TABLE

CREATE TABLE Customer (
  customer_id_pk NUMBER NOT NULL,
  name           VARCHAR2(80)  NOT NULL,
  email          VARCHAR2(120) NOT NULL,
  phone          VARCHAR2(20)  NOT NULL,
  CONSTRAINT pk_customer PRIMARY KEY (customer_id_pk)
);

-- MEDICINE TABLE
CREATE TABLE Medicine (
  medicine_id    NUMBER NOT NULL,
  medicine_name  VARCHAR2(100) NOT NULL,
  company        VARCHAR2(100) NOT NULL,
  price          NUMBER(10,2)  NOT NULL,
  expiry_date    DATE          NOT NULL,
  CONSTRAINT pk_medicine PRIMARY KEY (medicine_id)
);

-- ORDERS TABLE
CREATE TABLE Orders (
  order_id        NUMBER NOT NULL,
  order_date      DATE   NOT NULL,
  status          VARCHAR2(20) NOT NULL,
  customer_id_pk  NUMBER NOT NULL,
  CONSTRAINT pk_orders PRIMARY KEY (order_id),
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id_pk)
    REFERENCES Customer(customer_id_pk)
);

-- ORDER_ITEMS TABLE
CREATE TABLE Order_Items (
  order_id    NUMBER NOT NULL,
  medicine_id NUMBER NOT NULL,
  quantity    NUMBER NOT NULL,
  CONSTRAINT pk_order_items PRIMARY KEY (order_id, medicine_id),
  CONSTRAINT fk_oi_orders FOREIGN KEY (order_id) REFERENCES Orders(order_id),
  CONSTRAINT fk_oi_medicine FOREIGN KEY (medicine_id) REFERENCES Medicine(medicine_id)
);

-- PAYMENTS TABLE
CREATE TABLE Payments (
  payment_id   NUMBER NOT NULL,
  order_id     NUMBER NOT NULL,
  amount       NUMBER(10,2) NOT NULL,
  payment_date DATE NOT NULL,
  method       VARCHAR2(20) NOT NULL,
  CONSTRAINT pk_payments PRIMARY KEY (payment_id),
  CONSTRAINT fk_payments_orders FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);


-- 3) AUDIT TABLES + SEQUENCES 

CREATE SEQUENCE seq_audit_medicine START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_audit_orders   START WITH 1 INCREMENT BY 1;

-- AUDIT_MEDICINE 
CREATE TABLE Audit_Medicine (
  audit_id        NUMBER PRIMARY KEY,
  medicine_id     NUMBER NOT NULL,
  operation_type  VARCHAR2(10) NOT NULL,    -- INSERT/UPDATE/DELETE
  old_price       NUMBER(10,2),
  new_price       NUMBER(10,2),
  performed_by    VARCHAR2(30) NOT NULL,
  operation_time  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

-- AUDIT_ORDERS 
CREATE TABLE Audit_Orders (
  audit_id        NUMBER PRIMARY KEY,
  order_id        NUMBER NOT NULL,
  operation_type  VARCHAR2(10) NOT NULL,    -- INSERT/UPDATE/DELETE
  old_status      VARCHAR2(20),
  new_status      VARCHAR2(20),
  performed_by    VARCHAR2(30) NOT NULL,
  operation_time  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);


-- 4) TRIGGERS 


-- Trigger 1: Medicine price change audit
CREATE OR REPLACE TRIGGER trg_audit_medicine_price
AFTER INSERT OR UPDATE OR DELETE ON Medicine
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    INSERT INTO Audit_Medicine (audit_id, medicine_id, operation_type, old_price, new_price, performed_by)
    VALUES (seq_audit_medicine.NEXTVAL, :NEW.medicine_id, 'INSERT', NULL, :NEW.price, USER);

  ELSIF UPDATING THEN

    IF NVL(:OLD.price, -1) <> NVL(:NEW.price, -1) THEN
      INSERT INTO Audit_Medicine (audit_id, medicine_id, operation_type, old_price, new_price, performed_by)
      VALUES (seq_audit_medicine.NEXTVAL, :NEW.medicine_id, 'UPDATE', :OLD.price, :NEW.price, USER);
    END IF;

  ELSIF DELETING THEN
    INSERT INTO Audit_Medicine (audit_id, medicine_id, operation_type, old_price, new_price, performed_by)
    VALUES (seq_audit_medicine.NEXTVAL, :OLD.medicine_id, 'DELETE', :OLD.price, NULL, USER);
  END IF;
END;
/


-- Trigger 2: Orders status audit
CREATE OR REPLACE TRIGGER trg_audit_orders_status
AFTER INSERT OR UPDATE OR DELETE ON Orders
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    INSERT INTO Audit_Orders (audit_id, order_id, operation_type, old_status, new_status, performed_by)
    VALUES (seq_audit_orders.NEXTVAL, :NEW.order_id, 'INSERT', NULL, :NEW.status, USER);

  ELSIF UPDATING THEN
    IF NVL(:OLD.status, 'X') <> NVL(:NEW.status, 'X') THEN
      INSERT INTO Audit_Orders (audit_id, order_id, operation_type, old_status, new_status, performed_by)
      VALUES (seq_audit_orders.NEXTVAL, :NEW.order_id, 'UPDATE', :OLD.status, :NEW.status, USER);
    END IF;

  ELSIF DELETING THEN
    INSERT INTO Audit_Orders (audit_id, order_id, operation_type, old_status, new_status, performed_by)
    VALUES (seq_audit_orders.NEXTVAL, :OLD.order_id, 'DELETE', :OLD.status, NULL, USER);
  END IF;
END;
/



-- 5) SAMPLE DATA 

-- 10 Customers

INSERT INTO Customer VALUES (1, 'Rahim',  'rahim@gmail.com',  '01700000001');
INSERT INTO Customer VALUES (2, 'Karim',  'karim@gmail.com',  '01700000002');
INSERT INTO Customer VALUES (3, 'Asha',   'asha@gmail.com',   '01700000003');
INSERT INTO Customer VALUES (4, 'Riya',   'riya@gmail.com',   '01700000004');
INSERT INTO Customer VALUES (5, 'Nila',   'nila@gmail.com',   '01700000005');
INSERT INTO Customer VALUES (6, 'Siam',   'siam@gmail.com',   '01700000006');
INSERT INTO Customer VALUES (7, 'Tania',  'tania@gmail.com',  '01700000007');
INSERT INTO Customer VALUES (8, 'Hasan',  'hasan@gmail.com',  '01700000008');
INSERT INTO Customer VALUES (9, 'Mitu',   'mitu@gmail.com',   '01700000009');
INSERT INTO Customer VALUES (10,'Jamil',  'jamil@gmail.com',  '01700000010');

-- 10 Medicines
INSERT INTO Medicine VALUES (101, 'Napa',          'Beximco', 10.00,  DATE '2027-12-31');
INSERT INTO Medicine VALUES (102, 'Seclo',         'Square',  120.00, DATE '2027-10-15');
INSERT INTO Medicine VALUES (103, 'Insulin',       'Novo',    850.00, DATE '2026-05-20');
INSERT INTO Medicine VALUES (104, 'Ace',           'Square',  15.00,  DATE '2027-08-10');
INSERT INTO Medicine VALUES (105, 'Ceevit',        'ACME',    80.00,  DATE '2027-06-30');
INSERT INTO Medicine VALUES (106, 'Napa Extra',    'Beximco', 25.00,  DATE '2027-09-25');
INSERT INTO Medicine VALUES (107, 'Pantonix',      'Incepta', 200.00, DATE '2027-11-11');
INSERT INTO Medicine VALUES (108, 'Histacin',      'Renata',  90.00,  DATE '2027-05-05');
INSERT INTO Medicine VALUES (109, 'Azithrocin',    'Square',  300.00, DATE '2027-04-15');
INSERT INTO Medicine VALUES (110, 'Amodis',        'ACME',    60.00,  DATE '2027-03-20');

-- 10 Orders
INSERT INTO Orders VALUES (1001, SYSDATE, 'PENDING',   1);
INSERT INTO Orders VALUES (1002, SYSDATE, 'PENDING',   2);
INSERT INTO Orders VALUES (1003, SYSDATE, 'PENDING',   3);
INSERT INTO Orders VALUES (1004, SYSDATE, 'PENDING',   4);
INSERT INTO Orders VALUES (1005, SYSDATE, 'PENDING',   5);
INSERT INTO Orders VALUES (1006, SYSDATE, 'PENDING',   6);
INSERT INTO Orders VALUES (1007, SYSDATE, 'PENDING',   7);
INSERT INTO Orders VALUES (1008, SYSDATE, 'PENDING',   8);
INSERT INTO Orders VALUES (1009, SYSDATE, 'PENDING',   9);
INSERT INTO Orders VALUES (1010, SYSDATE, 'PENDING',  10);

-- 10 Order items 
INSERT INTO Order_Items VALUES (1001, 101, 2);
INSERT INTO Order_Items VALUES (1001, 103, 1);
INSERT INTO Order_Items VALUES (1002, 102, 1);
INSERT INTO Order_Items VALUES (1003, 104, 3);
INSERT INTO Order_Items VALUES (1004, 105, 2);
INSERT INTO Order_Items VALUES (1005, 106, 4);
INSERT INTO Order_Items VALUES (1006, 107, 1);
INSERT INTO Order_Items VALUES (1007, 108, 2);
INSERT INTO Order_Items VALUES (1008, 109, 1);
INSERT INTO Order_Items VALUES (1009, 110, 5);

-- 10 payments
INSERT INTO Payments VALUES (5001, 1001, 200.00, SYSDATE, 'CASH');
INSERT INTO Payments VALUES (5002, 1002, 120.00, SYSDATE, 'BKASH');
INSERT INTO Payments VALUES (5003, 1003, 45.00,  SYSDATE, 'NAGAD');
INSERT INTO Payments VALUES (5004, 1004, 80.00,  SYSDATE, 'CASH');
INSERT INTO Payments VALUES (5005, 1005, 100.00, SYSDATE, 'BKASH');
INSERT INTO Payments VALUES (5006, 1006, 60.00,  SYSDATE, 'CASH');
INSERT INTO Payments VALUES (5007, 1007, 90.00,  SYSDATE, 'NAGAD');
INSERT INTO Payments VALUES (5008, 1008, 300.00, SYSDATE, 'BKASH');
INSERT INTO Payments VALUES (5009, 1009, 150.00, SYSDATE, 'CASH');
INSERT INTO Payments VALUES (5010, 1010, 70.00,  SYSDATE, 'BKASH');

COMMIT;
