SELECT current_user,rolsuper,rolcreatedb,rolcreaterole,rolinherit,rolreplication,rolbypassrls,
has_database_privilege(current_database(),'CREATE') AS db_create,
has_database_privilege(current_database(),'TEMP') AS db_temp,
has_schema_privilege('public','CREATE') AS public_create,
has_schema_privilege('repair','CREATE') AS repair_create
FROM pg_roles WHERE rolname=current_user;
SELECT tablename,tableowner,has_table_privilege('repair.'||tablename,'SELECT') AS read,
has_table_privilege('repair.'||tablename,'INSERT') AS ins,
has_table_privilege('repair.'||tablename,'UPDATE') AS upd,
has_table_privilege('repair.'||tablename,'DELETE') AS del
FROM pg_tables WHERE schemaname='repair' ORDER BY 1;
SELECT count(*) FROM repair.orders;
