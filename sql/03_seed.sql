-- Вымышленные лица, адреса в зарезервированном домене.
BEGIN;
INSERT INTO repair.clients (full_name, email)
SELECT person, 'client' || n || '@example.test'
FROM unnest(ARRAY['Анна Лесова','Илья Мирный','Олег Южный','Лидия Липова',
'Фёдор Громов','Дина Майская','Глеб Рыбаков','Иван Поляков','Яна Лукина',
'Лев Тихий','Роман Лесков','Инна Туманова','Зоя Синица','Артём Ветров',
'Вера Долина','Ева Невская','Семён Борин','Лада Смирнова','Марк Орлов',
'Павел Лучин']) WITH ORDINALITY AS t(person,n) ORDER BY n;

INSERT INTO repair.devices (client_id, model, serial_no)
SELECT 1+(n-1)%19, (ARRAY['Ноутбук Orion','Планшет Nova','Телефон Luna',
'Монитор Vega','Принтер Echo'])[1+(n-1)%5] || ' ' || (10+n%7),
'SC-' || lpad(n::text,5,'0') FROM generate_series(1,30) n ORDER BY n;

INSERT INTO repair.staff (full_name,specialty) VALUES
('Пётр Вишнёв','Электроника'),('Нина Летова','Диагностика'),
('Макар Степной','Механика'),('Ольга Соснова','Питание'),
('Борис Камышев','Стажировка');

INSERT INTO repair.services (title,price) VALUES
('Диагностика',450),('Чистка корпуса',600),('Замена разъёма',1250),
('Восстановление контакта',850),('Ремонт платы',3200),
('Замена кабеля',540),('Пайка элемента',980),('Настройка',750),
('Сборка корпуса',1100),('Ремонт блока питания',2150);

INSERT INTO repair.orders (device_id,staff_id,opened_on,due_on,status,closed_on)
SELECT 1+(n-1)%30, 1+(n-1)%4, d,
       CASE WHEN n%7<>0 THEN d+4 END, state,
       CASE WHEN state='done' THEN d+2 END
FROM generate_series(1,50) n
CROSS JOIN LATERAL (SELECT date '2026-11-15'+(n-1)/2 AS d,
    (ARRAY['accepted','working','done','done','cancelled'])[1+(n-1)%5] AS state) t
ORDER BY n;

INSERT INTO repair.items (order_id,service_id,qty,unit_price)
SELECT o.order_id, s.service_id,
       CASE WHEN s.service_id IN (4,7) THEN 2 ELSE 1 END, s.price
FROM repair.orders o CROSS JOIN generate_series(0,1) k
JOIN repair.services s ON true
WHERE s.service_id=1+(o.order_id-1+3*k)%10
ORDER BY o.order_id,s.service_id;
COMMIT;
