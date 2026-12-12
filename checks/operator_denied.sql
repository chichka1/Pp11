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
