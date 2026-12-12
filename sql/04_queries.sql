-- Q01. Активные заказы, принятые за первую неделю декабря.
SELECT order_id, opened_on, status, due_on
FROM repair.orders
WHERE status IN ('accepted','working')
  AND opened_on >= DATE '2026-12-01' AND opened_on < DATE '2026-12-08'
ORDER BY opened_on, order_id;

-- Q02. Поиск по фрагменту модели без учёта регистра.
SELECT device_id, serial_no, model FROM repair.devices
WHERE model ILIKE '%orION%' ORDER BY device_id;

-- Q03. Карточка каждого заказа с клиентом, устройством и мастером.
SELECT o.order_id, c.full_name AS client, d.model, d.serial_no,
       m.full_name AS technician
FROM repair.orders o JOIN repair.devices d USING (device_id)
JOIN repair.clients c USING (client_id)
JOIN repair.staff m USING (staff_id) ORDER BY o.order_id;

-- Q04. Все клиенты, включая клиентов без обращений.
SELECT c.client_id, c.full_name, count(o.order_id) AS orders_count
FROM repair.clients c LEFT JOIN repair.devices d USING (client_id)
LEFT JOIN repair.orders o USING (device_id)
GROUP BY c.client_id, c.full_name ORDER BY c.client_id;

-- Q05. Сумма по зафиксированным ценам. Пустой заказ даёт ноль.
SELECT o.order_id, coalesce(sum(i.qty*i.unit_price),0) AS total
FROM repair.orders o LEFT JOIN repair.items i USING (order_id)
GROUP BY o.order_id ORDER BY o.order_id;

-- Q06. Мастера с пятью и более завершёнными заказами.
SELECT m.staff_id, m.full_name, count(*) AS completed
FROM repair.staff m JOIN repair.orders o USING (staff_id)
WHERE o.status='done' GROUP BY m.staff_id, m.full_name
HAVING count(*)>=5 ORDER BY completed DESC, m.staff_id;

-- Q07. Заказы дороже среднего среди заказов с позициями.
WITH totals AS (
    SELECT order_id, sum(qty*unit_price) AS amount
    FROM repair.items GROUP BY order_id
)
SELECT order_id, amount FROM totals
WHERE amount > (SELECT avg(amount) FROM totals)
ORDER BY amount DESC, order_id;

-- Q08. Просроченные активные заказы на контрольную дату.
SELECT order_id, due_on, status, DATE '2026-12-12'-due_on AS days_late
FROM repair.orders
WHERE status IN ('accepted','working') AND due_on < DATE '2026-12-12'
ORDER BY due_on, order_id;

-- Q09. Пять самых востребованных услуг по числу единиц без отмен.
SELECT s.title, sum(i.qty) AS units
FROM repair.services s JOIN repair.items i USING (service_id)
JOIN repair.orders o USING (order_id) WHERE o.status<>'cancelled'
GROUP BY s.service_id, s.title ORDER BY units DESC, s.service_id LIMIT 5;

-- Q10. Заказы, принятые в декабре, и сумма по завершённым из них.
WITH bill AS (
    SELECT order_id, sum(qty*unit_price) AS amount
    FROM repair.items GROUP BY order_id
)
SELECT count(*) AS total,
       count(*) FILTER (WHERE status='accepted') AS accepted,
       count(*) FILTER (WHERE status='working') AS working,
       count(*) FILTER (WHERE status='done') AS done,
       count(*) FILTER (WHERE status='cancelled') AS cancelled,
       coalesce(sum(amount) FILTER (WHERE status='done'),0) AS revenue
FROM repair.orders LEFT JOIN bill USING (order_id)
WHERE opened_on>=DATE '2026-12-01' AND opened_on<DATE '2027-01-01';
