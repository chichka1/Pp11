-- Дополнительные 12 000 заказов до начала демонстрационного периода.
BEGIN;
WITH extra AS (
    INSERT INTO repair.orders (device_id,staff_id,opened_on,due_on,status,closed_on)
    SELECT 1+(n*13+n/31)%30, 1+(n+n/19)%4, d, d+6, state,
           CASE WHEN state='done' THEN d+3 END
    FROM generate_series(1,12000) n
    CROSS JOIN LATERAL (SELECT DATE '2023-01-01'+(n*17)%1340 AS d,
        (ARRAY['done','working','accepted','done','cancelled'])[1+n%5] AS state) t
    ORDER BY n RETURNING order_id
)
INSERT INTO repair.items (order_id,service_id,qty,unit_price)
SELECT e.order_id,s.service_id,1+(e.order_id%3),s.price
FROM extra e CROSS JOIN generate_series(0,1) k
JOIN repair.services s ON true
WHERE s.service_id=1+(e.order_id+3*k)%10;
COMMIT;
ANALYZE repair.orders;
ANALYZE repair.items;
