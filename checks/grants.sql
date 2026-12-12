-- Общая часть для исходной БД и восстановления. psql под владельцем.
BEGIN;
SELECT current_database() AS target_db \gset
REVOKE ALL ON DATABASE :"target_db" FROM PUBLIC;
REVOKE ALL ON SCHEMA public,repair FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA repair FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA repair FROM PUBLIC;
GRANT CONNECT ON DATABASE :"target_db" TO sc1101_2v_op, sc1101_2v_ro;
GRANT USAGE ON SCHEMA repair TO sc1101_2v_op, sc1101_2v_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA repair TO sc1101_2v_op, sc1101_2v_ro;
GRANT INSERT, UPDATE ON repair.orders, repair.items TO sc1101_2v_op;
GRANT USAGE ON SEQUENCE repair.orders_order_id_seq TO sc1101_2v_op;
COMMIT;
