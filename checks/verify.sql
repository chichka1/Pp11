SELECT table_name,column_name,data_type,is_nullable,is_identity,column_default
FROM information_schema.columns WHERE table_schema='repair'
ORDER BY table_name, ordinal_position;
SELECT conrelid::regclass,conname,pg_get_constraintdef(oid)
FROM pg_constraint WHERE connamespace='repair'::regnamespace
ORDER BY conrelid::regclass::text,conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='repair' ORDER BY 1;

SELECT 'clients' AS relation,count(*),md5(string_agg(to_jsonb(t)::text,',' ORDER BY client_id)) AS digest FROM repair.clients t;
SELECT 'devices' AS relation,count(*),md5(string_agg(to_jsonb(t)::text,',' ORDER BY device_id)) AS digest FROM repair.devices t;
SELECT 'staff' AS relation,count(*),md5(string_agg(to_jsonb(t)::text,',' ORDER BY staff_id)) AS digest FROM repair.staff t;
SELECT 'services' AS relation,count(*),md5(string_agg(to_jsonb(t)::text,',' ORDER BY service_id)) AS digest FROM repair.services t;
SELECT 'orders' AS relation,count(*),md5(string_agg(to_jsonb(t)::text,',' ORDER BY order_id)) AS digest FROM repair.orders t;
SELECT 'items' AS relation,count(*),md5(string_agg(to_jsonb(t)::text,',' ORDER BY order_id,service_id)) AS digest FROM repair.items t;
