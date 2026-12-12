-- SQLSTATE 23503
BEGIN;
INSERT INTO repair.orders(device_id,staff_id) VALUES(-1,1);
ROLLBACK;

-- SQLSTATE 23505
BEGIN;
INSERT INTO repair.clients(full_name,email) VALUES ('Тест','client1@example.test');
ROLLBACK;

-- SQLSTATE 23502
BEGIN;
UPDATE repair.orders SET staff_id=NULL WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 23514
BEGIN;
UPDATE repair.items SET qty=0 WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 23514
BEGIN;
UPDATE repair.orders SET status='done' WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 23514
BEGIN;
UPDATE repair.orders SET status='bad' WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 23514
BEGIN;
UPDATE repair.orders SET due_on=opened_on-1 WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 23514
BEGIN;
UPDATE repair.orders SET status='done',closed_on=opened_on-1 WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 23514
BEGIN;
UPDATE repair.services SET price=-1 WHERE service_id=1;
ROLLBACK;

-- SQLSTATE 23503
BEGIN;
DELETE FROM repair.devices WHERE device_id=1;
ROLLBACK;

-- SQLSTATE 23503
BEGIN;
INSERT INTO repair.orders(device_id,staff_id) VALUES(1,1);
INSERT INTO repair.items(order_id,service_id,unit_price) VALUES (currval('repair.orders_order_id_seq'),-1,450);
ROLLBACK;
