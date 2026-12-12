# Сервисный центр · УП.11.01

PostgreSQL **17.8** (Windows x64, UTF8, локаль C), клиент psql 17.8. Используйте PostgreSQL 17 и клиентские утилиты той же версии. Все имена и адреса в БД вымышлены. Интерфейс проекта — SQL. [Отчёт](report/report.pdf) · [ER](design/erd.pdf) · [Словарь](design/data_dictionary.md) · [Приёмка A01–A13](evidence/acceptance.md).

База service_lab, схема repair. Владелец устройства определяется через devices. Заказ относится к одному устройству и мастеру. Услуги входят в заказ через items. Тариф копируется в unit_price при оформлении. Текущая цена не участвует в пересчёте старых заказов. Стоимость отменённого заказа в Q05 — оценка позиций, в Q10 учитываются только завершённые.

## Подготовка

Чистый выделенный локальный кластер. Не запускайте на чужой базе. Команды ниже выполняются в PowerShell из корня проекта с утилитами PostgreSQL в PATH. Задайте локальный порт и имя своего администратора вместо примера. На стенде применялись свободные локальные порты, SCRAM и администратор lab_admin. Для полного сценария владелец создаёт базы, схемы и роли и управляет правами в созданных им базах. На общем сервере согласуйте с администратором создание БД и уникальные имена ролей до запуска. Не изменяйте существующие роли. Файлы рассчитаны на однократное исполнение. Для повторения используйте новый чистый экземпляр.

```powershell
$env:PGHOST='127.0.0.1'
$env:PGPORT='5432'
$env:PGUSER='lab_admin'
$env:PGCLIENTENCODING='UTF8'
chcp.com 65001
```

Вводите пароль по запросу клиента. Не указывайте пароли в командной строке, SQL, снимках и репозитории. При ошибке остановитесь и проверьте сообщение. Сначала выполните только 01 в подключении к postgres вне транзакции. Далее меняется целевая база.

```powershell
psql -X -v ON_ERROR_STOP=1 -d postgres -f sql/01_create_database.sql
$env:PGDATABASE='service_lab'
psql -X -v ON_ERROR_STOP=1 -f sql/02_schema.sql
psql -X -v ON_ERROR_STOP=1 -f sql/03_seed.sql
psql -X -v ON_ERROR_STOP=1 -f sql/04_queries.sql
psql -X -v ON_ERROR_STOP=1 -f sql/05_dml_transactions.sql
```

До нагрузки ожидаются 20 клиентов, 30 устройств, 5 сотрудников, 10 услуг, 50 заказов, 100 позиций. В Q08 контрольная дата 12.12.2026. В Q10 месяц задаётся датой приёма. [Результаты запросов](evidence/queries.txt) относятся к демонстрационному набору. Сценарий 05 выполняется целиком в одном подключении. Он удаляет только свой тестовый заказ, D04 предшествует D03. Не запускайте дополнительные вставки до генерации нагрузки, если нужны те же номера заказов. Пропуски в последовательностях допустимы.

## Замеры

```powershell
psql -X -v ON_ERROR_STOP=1 -f sql/06_benchmark_data.sql
psql -X -v ON_ERROR_STOP=1 -f checks/explain.sql -o before.txt
psql -X -v ON_ERROR_STOP=1 -f checks/benchmark.sql -o rows_before.txt
psql -X -v ON_ERROR_STOP=1 -f sql/07_indexes.sql
psql -X -v ON_ERROR_STOP=1 -f checks/explain.sql -o after.txt
psql -X -v ON_ERROR_STOP=1 -f checks/benchmark.sql -o rows_after.txt
(Get-FileHash rows_before.txt).Hash -eq (Get-FileHash rows_after.txt).Hash
```

Сценарии 06 и 07 завершаются ANALYZE. До и после используются одни и те же условия. Контрольные строки и SHA-256 вывода psql в формате -A без подвала приведены в [протоколе](evidence/benchmark.txt). Формат локальной печати может отличаться. Сравнивайте два своих файла. Планы [до](evidence/plans_before.txt) и [после](evidence/plans_after.txt).

Индекс | Задача | Результат одного запуска, мс
---|---|---
I01 ix_device (device_id) | B03, история устройства | 5,147 → 2,787
I02 ix_opened (opened_on) | B01, приём за день, также период Q01 | 2,630 → 0,792
I03 ix_queue (staff_id, status, opened_on DESC, order_id DESC) | B02, 12 последних работ мастера | 6,717 → 0,397

Для B02 индекс обеспечивает нужный порядок. Для B01 и B03 осталась сортировка. Это время исполнения без планирования. Набор содержит 12 050 заказов и 24 100 позиций.

## Роли и отдельные проверки

```powershell
psql -X -v ON_ERROR_STOP=1 -f sql/08_roles.sql
psql -X
```

В интерактивном psql владельца задайте два разных пароля локально при помощи команд ниже. Для подключений к учебному кластеру используется scram-sha-256. В SQL-файлах паролей нет.

```text
\password sc1101_2v_op
\password sc1101_2v_ro
\q
```

У обеих ролей есть CONNECT, USAGE схемы и чтение шести таблиц. Только оператору также доступны INSERT и UPDATE для orders и items и USAGE последовательности номера заказа. Прав на DELETE, изменение справочников, DDL, создание ролей и временных таблиц нет. Проверяйте разными входами, без SET ROLE.

```powershell
psql -X -U sc1101_2v_op -v ON_ERROR_STOP=1 -f checks/access.sql -f checks/operator.sql
psql -X -U sc1101_2v_ro -v ON_ERROR_STOP=1 -f checks/access.sql
```

Следующие три команды предназначены только для негативных проверок после развёртывания. Ошибки здесь ожидаемы. Каждый блок заключён в транзакцию с откатом, продолжение после ошибки нужно для перехода к следующему блоку. На стенде каждый блок также проверен в отдельном сеансе с остановкой при первой ошибке. Закрытие соединения отменяет открытую транзакцию.

```powershell
psql -X -v VERBOSITY=verbose -v ON_ERROR_STOP=0 -f checks/constraints.sql
psql -X -U sc1101_2v_op -v VERBOSITY=verbose -v ON_ERROR_STOP=0 -f checks/operator_denied.sql
psql -X -U sc1101_2v_ro -v VERBOSITY=verbose -v ON_ERROR_STOP=0 -f checks/reader_denied.sql
```

## Резервное копирование и проверка

Исходный файл [database.dump](backup/database.dump) содержит структуру и данные без GRANT и паролей. Команда создания новой копии ниже пишет в отдельный файл. Для восстановления комплектного дампа выполните команды после pg_dump. Нужны полномочия создания БД, владения новыми объектами и назначения прав. Не используйте --clean и не восстанавливайте поверх оригинала.

```powershell
pg_dump -Fc -O -x -d service_lab -f local_copy.dump
psql -X -v ON_ERROR_STOP=1 -d postgres -c "CREATE DATABASE service_check TEMPLATE template0;"
pg_restore -e -O -x -d service_check backup/database.dump
psql -X -v ON_ERROR_STOP=1 -d service_check -f checks/grants.sql
psql -X -v ON_ERROR_STOP=1 -d service_lab -f checks/verify.sql -o source.txt
psql -X -v ON_ERROR_STOP=1 -d service_check -f checks/verify.sql -o restored.txt
(Get-FileHash source.txt).Hash -eq (Get-FileHash restored.txt).Hash
psql -X -U sc1101_2v_ro -d service_check -f checks/access.sql
```

При переносе на другой экземпляр заранее создайте две роли командами CREATE ROLE из 08, назначьте пароли локально. Если имена согласованы другие, замените их в grants.sql и командах подключения. После восстановления примените только checks/grants.sql в нужной БД. Владельцем объектов станет выполняющий восстановление пользователь. Сверьте таблицы, ключи, ограничения, индексы и суммы содержимого строк по [оригиналу](evidence/original.txt) и [копии](evidence/restore.txt). MD5 здесь служит только для сравнения наборов данных. Тестовые вставки со снятием изменений могут продвигать последовательности.

Полный повтор 01–08 на втором чистом экземпляре описан в [replay.txt](evidence/replay.txt). Проект не требует веб-сервера или приложений. Подписанные документы хранятся отдельно от публичного проекта.
