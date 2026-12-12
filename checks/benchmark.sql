-- B01. Поступления за один день.
SELECT order_id, device_id, status FROM repair.orders
WHERE opened_on=DATE '2025-05-10' ORDER BY order_id;

-- B02. Последние 12 работ в очереди второго мастера.
SELECT order_id, opened_on, device_id FROM repair.orders
WHERE staff_id=2 AND status='working'
ORDER BY opened_on DESC, order_id DESC LIMIT 12;

-- B03. История устройства для индекса внешнего ключа.
SELECT order_id, opened_on, status FROM repair.orders
WHERE device_id=7 ORDER BY opened_on, order_id;
