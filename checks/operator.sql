BEGIN;
INSERT INTO repair.orders(device_id,staff_id) VALUES(1,2) RETURNING order_id AS test_id \gset
INSERT INTO repair.items(order_id,service_id,unit_price) VALUES(:test_id,1,450);
UPDATE repair.orders SET status='working' WHERE order_id=:test_id;
UPDATE repair.items SET qty=2 WHERE order_id=:test_id;
SELECT order_id,status,qty FROM repair.orders JOIN repair.items USING(order_id) WHERE order_id=:test_id;
ROLLBACK;
