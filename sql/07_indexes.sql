-- I01. История ремонтов одного устройства (B03).
CREATE INDEX ix_device ON repair.orders (device_id);
-- I02. Журнал приёма за короткий период (B01, Q01).
CREATE INDEX ix_opened ON repair.orders (opened_on);
-- I03. Последние заказы мастера с заданным статусом (B02).
CREATE INDEX ix_queue ON repair.orders
    (staff_id, status, opened_on DESC, order_id DESC);
ANALYZE repair.orders;
ANALYZE repair.items;
