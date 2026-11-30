-- =====================================================================
-- 01_load.sql
-- Datenbank: BigQuery, Projekt project-jizha-poruch, Dataset jizha_poruch_db
-- (База даних: BigQuery, проєкт project-jizha-poruch, датасет jizha_poruch_db)
-- =====================================================================

-- Laden: Alle 9 CSV-Dateien wurden über "Create table -> Upload" mit aktivierter
-- Option "Auto detect" in BigQuery geladen.
-- (Завантаження: усі 9 CSV-файлів завантажено в BigQuery через "Create table -> Upload"
-- з увімкненою опцією "Auto detect".)
-- Tabellen: ab_test_sessions, cities, couriers, customers, marketing_spend,
-- new_orders, orders, restaurants, weather_daily.
-- (Таблиці: ab_test_sessions, cities, couriers, customers, marketing_spend,
-- new_orders, orders, restaurants, weather_daily.)


-- ---------------------------------------------------------------------
-- 2.1 (a) Frage: Wie viele Zeilen hat die Tabelle orders und stimmt die Zahl
-- mit dem Blatt README überein?
-- (Питання: скільки рядків у таблиці orders і чи збігається це число з аркушем README?)
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS row_count
FROM jizha_poruch_db.orders;
-- Ergebnis: 55078 Zeilen, die Zahl stimmt mit dem Blatt README überein.
-- (Результат: 55078 рядків, число збігається з аркушем README.)


-- ---------------------------------------------------------------------
-- 2.1 (b) Frage: Stimmt die Zeilenanzahl aller 9 geladenen Tabellen mit dem
-- Blatt README überein?
-- (Питання: чи збігається кількість рядків у всіх 9 завантажених таблицях з аркушем README?)
-- ---------------------------------------------------------------------
SELECT 'ab_test_sessions' AS table_name, COUNT(*) AS row_count FROM jizha_poruch_db.ab_test_sessions
UNION ALL SELECT 'cities',          COUNT(*) FROM jizha_poruch_db.cities
UNION ALL SELECT 'couriers',        COUNT(*) FROM jizha_poruch_db.couriers
UNION ALL SELECT 'customers',       COUNT(*) FROM jizha_poruch_db.customers
UNION ALL SELECT 'marketing_spend', COUNT(*) FROM jizha_poruch_db.marketing_spend
UNION ALL SELECT 'new_orders',      COUNT(*) FROM jizha_poruch_db.new_orders
UNION ALL SELECT 'orders',          COUNT(*) FROM jizha_poruch_db.orders
UNION ALL SELECT 'restaurants',     COUNT(*) FROM jizha_poruch_db.restaurants
UNION ALL SELECT 'weather_daily',   COUNT(*) FROM jizha_poruch_db.weather_daily;
-- Ergebnis: Alle 9 Tabellen stimmen mit dem Blatt README überein
-- (ab_test_sessions 32000, cities 5, couriers 375, customers 7025, marketing_spend 480,
-- new_orders 300, orders 55078, restaurants 186, weather_daily 3798).
-- (Результат: усі 9 таблиць збігаються з аркушем README
-- (ab_test_sessions 32000, cities 5, couriers 375, customers 7025, marketing_spend 480,
-- new_orders 300, orders 55078, restaurants 186, weather_daily 3798).)


-- ---------------------------------------------------------------------
-- 2.1 (c) Frage: Haben die Spalten aller 9 Tabellen die richtigen Datentypen?
-- (Питання: чи мають колонки всіх 9 таблиць правильні типи даних?)
-- ---------------------------------------------------------------------
WITH numbered_cols AS (
  SELECT
    ROW_NUMBER() OVER (ORDER BY table_name, ordinal_position) AS row_num,
    table_name,
    column_name,
    data_type
  FROM `project-jizha-poruch.jizha_poruch_db.INFORMATION_SCHEMA.COLUMNS`
)
SELECT row_num, table_name, column_name, data_type
FROM numbered_cols
ORDER BY row_num;
-- Ergebnis: Das Ergebnis enthält 76 Spalten, so viele wie laut Blatt README. Datumsfelder
-- haben den Typ DATE bzw. TIMESTAMP, Beträge und numerische Kennzahlen haben einen
-- numerischen Typ (INT64 bzw. FLOAT64).
-- (Результат: у результаті 76 колонок, стільки ж, скільки за аркушем README. Поля дат
-- мають тип DATE або TIMESTAMP, суми та числові показники мають числовий тип
-- (INT64 або FLOAT64).)