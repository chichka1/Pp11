-- SQLSTATE 42501
BEGIN;
DELETE FROM repair.orders WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
DELETE FROM repair.items WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
UPDATE repair.services SET price=1 WHERE service_id=1;
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
CREATE TABLE repair.forbidden(id int);
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
CREATE TABLE public.forbidden(id int);
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
CREATE ROLE sc1101_forbidden;
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
INSERT INTO repair.orders(device_id,staff_id) VALUES(1,2);
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
UPDATE repair.orders SET status='working' WHERE order_id=1;
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
INSERT INTO repair.items VALUES (1,2,1,100);
ROLLBACK;

-- SQLSTATE 42501
BEGIN;
UPDATE repair.items SET qty=3 WHERE order_id=1;
ROLLBACK;
