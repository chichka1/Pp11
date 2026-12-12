-- Один сеанс владельца. D01. Номер для следующих шагов хранится до отключения.
BEGIN;
CREATE TEMP TABLE demo_order (order_id integer PRIMARY KEY);
WITH added AS (
    INSERT INTO repair.orders (device_id,staff_id,opened_on)
    VALUES (1,1,DATE '2026-12-10') RETURNING order_id
)
INSERT INTO demo_order SELECT order_id FROM added;
INSERT INTO repair.items (order_id,service_id,unit_price)
SELECT d.order_id,s.service_id,s.price FROM demo_order d
CROSS JOIN repair.services s WHERE s.service_id IN (1,2);
COMMIT;
SELECT order_id, count(*) AS positions, sum(qty*unit_price) AS amount
FROM repair.items JOIN demo_order USING (order_id) GROUP BY order_id;

-- D02. Завершение с одновременным указанием даты.
UPDATE repair.orders SET status='done',closed_on=DATE '2026-12-11'
WHERE order_id IN (SELECT order_id FROM demo_order)
RETURNING order_id,status,closed_on;

-- D04. Проверяем откат до удаления тестового заказа.
BEGIN;
UPDATE repair.items SET qty=9
WHERE order_id IN (SELECT order_id FROM demo_order) AND service_id=1
RETURNING qty AS during_change;
ROLLBACK;
SELECT qty AS after_rollback FROM repair.items
JOIN demo_order USING (order_id) WHERE service_id=1;

-- D03. Каскадная очистка только тестовых строк.
DELETE FROM repair.orders WHERE order_id IN (SELECT order_id FROM demo_order)
RETURNING order_id;
SELECT count(*) AS remaining FROM repair.items JOIN demo_order USING (order_id);
DROP TABLE demo_order;
