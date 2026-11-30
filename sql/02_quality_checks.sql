-- =====================================================================
-- 02_quality_checks.sql
-- Datenbank: BigQuery, Dataset jizha_poruch_db
-- (База даних: BigQuery, датасет jizha_poruch_db)
-- =====================================================================

-- ---------------------------------------------------------------------
-- 2.3 (1a) Frage: Wie viele NULL-Werte hat jede Spalte der Tabelle orders?
-- (Питання: скільки значень NULL у кожній колонці таблиці orders?)
-- ---------------------------------------------------------------------
SELECT
  COUNT(*)                              AS total_rows,
  COUNT(*) - COUNT(order_id)            AS order_id_nulls,
  COUNT(*) - COUNT(customer_id)         AS customer_id_nulls,
  COUNT(*) - COUNT(restaurant_id)       AS restaurant_id_nulls,
  COUNT(*) - COUNT(courier_id)          AS courier_id_nulls,
  COUNT(*) - COUNT(order_datetime)      AS order_datetime_nulls,
  COUNT(*) - COUNT(platform)            AS platform_nulls,
  COUNT(*) - COUNT(payment_method)      AS payment_method_nulls,
  COUNT(*) - COUNT(items_count)         AS items_count_nulls,
  COUNT(*) - COUNT(subtotal_uah)        AS subtotal_uah_nulls,
  COUNT(*) - COUNT(discount_uah)        AS discount_uah_nulls,
  COUNT(*) - COUNT(delivery_fee_uah)    AS delivery_fee_uah_nulls,
  COUNT(*) - COUNT(total_uah)           AS total_uah_nulls,
  COUNT(*) - COUNT(tip_uah)             AS tip_uah_nulls,
  COUNT(*) - COUNT(promo_code)          AS promo_code_nulls,
  COUNT(*) - COUNT(distance_km)         AS distance_km_nulls,
  COUNT(*) - COUNT(status)              AS status_nulls,
  COUNT(*) - COUNT(cancel_reason)       AS cancel_reason_nulls,
  COUNT(*) - COUNT(prep_time_min)       AS prep_time_min_nulls,
  COUNT(*) - COUNT(promised_time_min)   AS promised_time_min_nulls,
  COUNT(*) - COUNT(delivery_time_min)   AS delivery_time_min_nulls,
  COUNT(*) - COUNT(customer_rating)     AS customer_rating_nulls
FROM jizha_poruch_db.orders;
-- Ergebnis: 55078 Zeilen. NULL-Werte: courier_id 344, promo_code 44091, cancel_reason 52829,
-- prep_time_min 2249, delivery_time_min 2249, customer_rating 31447; alle anderen Spalten haben keine NULL-Werte.
-- (Результат: 55078 рядків. NULL: courier_id 344, promo_code 44091, cancel_reason 52829,
-- prep_time_min 2249, delivery_time_min 2249, customer_rating 31447; в усіх інших колонках NULL немає.)

-- ---------------------------------------------------------------------
-- 2.3 (1a-2) Frage: Wie verteilen sich die NULL-Werte auf die Bestellstatus?
-- (Питання: як розподіляються NULL за статусами замовлень?)
-- ---------------------------------------------------------------------
SELECT
  status,
  COUNT(*)                              AS orders_total,
  COUNTIF(courier_id IS NULL)           AS courier_id_nulls,
  COUNTIF(prep_time_min IS NULL)        AS prep_time_min_nulls,
  COUNTIF(delivery_time_min IS NULL)    AS delivery_time_min_nulls,
  COUNTIF(cancel_reason IS NULL)        AS cancel_reason_nulls
FROM jizha_poruch_db.orders
GROUP BY status
ORDER BY status;
-- Ergebnis: Es gibt genau zwei Status: cancelled (2249 Bestellungen) und delivered (52829 Bestellungen).
-- Bei allen 2249 stornierten Bestellungen sind prep_time_min und delivery_time_min leer, bei 344 davon
-- zusätzlich courier_id; cancel_reason ist bei ihnen immer gefüllt. Bei den gelieferten Bestellungen sind
-- courier_id, prep_time_min und delivery_time_min nie leer und cancel_reason ist immer leer.
-- Die NULL-Werte sind daher normal.
-- (Результат: є рівно два статуси: cancelled (2249 замовлень) і delivered (52829 замовлень).
-- В усіх 2249 скасованих замовлень порожні prep_time_min і delivery_time_min, у 344 із них
-- додатково порожній courier_id; cancel_reason у них завжди заповнений. У доставлених замовлень
-- courier_id, prep_time_min і delivery_time_min ніколи не порожні, а cancel_reason завжди порожній.
-- Отже, значення NULL нормальні.)

-- ---------------------------------------------------------------------
-- 2.3 (2a) Frage: Gibt es doppelte order_id in der Tabelle orders?
-- (Питання: чи є дублікати order_id у таблиці orders?)
-- ---------------------------------------------------------------------
SELECT
  order_id,
  COUNT(*) AS rows_per_id
FROM jizha_poruch_db.orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY order_id;
-- Ergebnis: 140 order_id kommen doppelt vor (jeweils genau 2 Zeilen pro order_id).
-- Das sind 140 überzählige Zeilen: 55078 - 140 = 54938 eindeutige Bestellungen.
-- (Результат: 140 значень order_id зустрічаються двічі (рівно по 2 рядки на order_id).
-- Це 140 зайвих рядків: 55078 - 140 = 54938 унікальних замовлень.)

-- ---------------------------------------------------------------------
-- 2.3 (1b) Frage: Wie viele NULL-Werte hat jede Spalte der Tabelle customers?
-- (Питання: скільки значень NULL у кожній колонці таблиці customers?)
-- ---------------------------------------------------------------------
SELECT
  COUNT(*)                                AS total_rows,
  COUNT(*) - COUNT(customer_id)           AS customer_id_nulls,
  COUNT(*) - COUNT(signup_date)           AS signup_date_nulls,
  COUNT(*) - COUNT(city)                  AS city_nulls,
  COUNT(*) - COUNT(age)                   AS age_nulls,
  COUNT(*) - COUNT(gender)                AS gender_nulls,
  COUNT(*) - COUNT(acquisition_channel)   AS acquisition_channel_nulls,
  COUNT(*) - COUNT(device_os)             AS device_os_nulls,
  COUNT(*) - COUNT(loyalty_member)        AS loyalty_member_nulls
FROM jizha_poruch_db.customers;
-- Ergebnis: 7025 Zeilen. NULL-Werte: age 382, gender 563; alle anderen Spalten haben keine NULL-Werte.
-- (Результат: 7025 рядків. NULL: age 382, gender 563; в усіх інших колонках NULL немає.)

-- ---------------------------------------------------------------------
-- 2.3 (2b) Frage: Gibt es doppelte customer_id in der Tabelle customers?
-- (Питання: чи є дублікати customer_id у таблиці customers?)
-- ---------------------------------------------------------------------
SELECT
  customer_id,
  COUNT(*) AS rows_per_id
FROM jizha_poruch_db.customers
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY customer_id;
-- Ergebnis: 25 customer_id kommen doppelt vor (jeweils genau 2 Zeilen pro customer_id).
-- Das sind 25 überzählige Zeilen: 7025 - 25 = 7000 eindeutige Kunden.
-- (Результат: 25 значень customer_id зустрічаються двічі (рівно по 2 рядки на customer_id).
-- Це 25 зайвих рядків: 7025 - 25 = 7000 унікальних клієнтів.)

-- ---------------------------------------------------------------------
-- 2.3 (3a) Frage: In welchen Bereichen liegen die Werte (MIN und MAX) in der Tabelle orders?
-- (Питання: у яких діапазонах лежать значення (MIN і MAX) у таблиці orders?)
-- ---------------------------------------------------------------------
SELECT
  MIN(order_datetime)     AS order_datetime_min,
  MAX(order_datetime)     AS order_datetime_max,
  MIN(subtotal_uah)       AS subtotal_uah_min,
  MAX(subtotal_uah)       AS subtotal_uah_max,
  MIN(discount_uah)       AS discount_uah_min,
  MAX(discount_uah)       AS discount_uah_max,
  MIN(delivery_fee_uah)   AS delivery_fee_uah_min,
  MAX(delivery_fee_uah)   AS delivery_fee_uah_max,
  MIN(total_uah)          AS total_uah_min,
  MAX(total_uah)          AS total_uah_max,
  MIN(tip_uah)            AS tip_uah_min,
  MAX(tip_uah)            AS tip_uah_max,
  MIN(distance_km)        AS distance_km_min,
  MAX(distance_km)        AS distance_km_max,
  MIN(delivery_time_min)  AS delivery_time_min_min,
  MAX(delivery_time_min)  AS delivery_time_min_max
FROM jizha_poruch_db.orders;
-- Ergebnis: Bestelldatum von 2024-01-01 bis 2025-12-31 (entspricht dem Datenzeitraum).
-- Normal: subtotal_uah 61 bis 4261, delivery_fee_uah 0 bis 100, total_uah 71 bis 4261, tip_uah 0 bis 100.
-- Unmögliche Werte: discount_uah min -150 (negativer Rabatt), distance_km min 0.0 und max 392.24,
-- delivery_time_min min -30 und max 890. Diese Zeilen werden in 2.4 bereinigt.
-- (Результат: дата замовлення від 2024-01-01 до 2025-12-31 (відповідає періоду даних).
-- Нормально: subtotal_uah від 61 до 4261, delivery_fee_uah від 0 до 100, total_uah від 71 до 4261,
-- tip_uah від 0 до 100. Неможливі значення: discount_uah мін. -150 (від'ємна знижка),
-- distance_km мін. 0.0 і макс. 392.24, delivery_time_min мін. -30 і макс. 890. Ці рядки очищаються в 2.4.)

-- ---------------------------------------------------------------------
-- 2.3 (3b) Frage: In welchen Bereichen liegen signup_date und age in der Tabelle customers?
-- (Питання: у яких діапазонах лежать signup_date і age у таблиці customers?)
-- ---------------------------------------------------------------------
SELECT
  MIN(signup_date)  AS signup_date_min,
  MAX(signup_date)  AS signup_date_max,
  MIN(age)          AS age_min,
  MAX(age)          AS age_max
FROM jizha_poruch_db.customers;
-- Ergebnis: signup_date von 2023-06-02 bis 2025-12-19 (normal, liegt im Datenzeitraum).
-- Unmögliche Werte bei age: Minimum 0.0 und Maximum 150.0 (erlaubt sind nur 16 bis 90).
-- Diese Zeilen werden in 2.4 behandelt.
-- (Результат: signup_date від 2023-06-02 до 2025-12-19 (нормально, у межах періоду даних).
-- Неможливі значення в age: мінімум 0.0 і максимум 150.0 (допустимо лише від 16 до 90).
-- Ці рядки обробляються в 2.4.)

-- ---------------------------------------------------------------------
-- 2.3 (4a) Frage: Welche eindeutigen Werte hat payment_method und wie oft kommt jeder vor?
-- (Питання: які унікальні значення має payment_method і скільки разів зустрічається кожне?)
-- ---------------------------------------------------------------------
SELECT
  payment_method,
  COUNT(*) AS orders_count
FROM jizha_poruch_db.orders
GROUP BY payment_method
ORDER BY orders_count DESC;
-- Ergebnis: 16 verschiedene Schreibweisen statt der 4 richtigen Werte (card, google_pay, apple_pay, cash).
-- 600 Bestellungen haben eine falsche Schreibweise (Großbuchstaben, große Anfangsbuchstaben oder
-- Leerzeichen am Ende): card 267, apple_pay 127, google_pay 109, cash 97. 54478 Bestellungen sind korrekt.
-- Lösung: in 2.4 mit LOWER(TRIM(payment_method)) vereinheitlichen.
-- (Результат: 16 різних написань замість 4 правильних значень (card, google_pay, apple_pay, cash).
-- 600 замовлень мають неправильне написання (великі літери, велика перша літера або
-- пробіл наприкінці): card 267, apple_pay 127, google_pay 109, cash 97. 54478 замовлень записані правильно.
-- Рішення: у 2.4 уніфікувати через LOWER(TRIM(payment_method)).)

-- ------------------------------------------------------------------
-- 2.3 (4b) Frage: Welche eindeutigen Werte hat customers.city und wie oft kommt jeder vor?
-- (Питання: які унікальні значення має customers.city і скільки разів кожне зустрічається?)
-- ------------------------------------------------------------------
SELECT
  city,
  COUNT(*) AS cnt
FROM jizha_poruch_db.customers
GROUP BY city
ORDER BY cnt DESC, city;
-- Ergebnis: 18 verschiedene Schreibweisen für nur 5 Städte (Summe 7025 = alle Kunden).
-- 5 Hauptschreibweisen: Kyiv 2797, Lviv 1225, Odesa 1045, Kharkiv 894, Dnipro 852.
-- 13 fehlerhafte Varianten mit insgesamt 212 Zeilen (3.02 %):
-- Leerzeichen am Rand: " Kyiv" 19, "Lviv " 15 (34 Zeilen);
-- Groß-/Kleinschreibung: KYIV 27, odesa 19, dnipro 17, kyiv 16, kharkiv 13, lviv 12 (104 Zeilen);
-- andere Schreibweisen: Odessa 25, Kharkov 13, Kiev 13, Lvov 13, Dnepr 10 (74 Zeilen).
-- Lösung in 2.4: TRIM, LOWER und CASE WHEN, damit jede Stadt nur eine Schreibweise hat.
-- (Результат: 18 різних написань лише для 5 міст (сума 7025 = усі клієнти).
-- 5 основних написань: Kyiv 2797, Lviv 1225, Odesa 1045, Kharkiv 894, Dnipro 852.
-- 13 помилкових варіантів, разом 212 рядків (3.02 %):
-- пробіли по краях: " Kyiv" 19, "Lviv " 15 (34 рядки);
-- регістр: KYIV 27, odesa 19, dnipro 17, kyiv 16, kharkiv 13, lviv 12 (104 рядки);
-- інші написання: Odessa 25, Kharkov 13, Kiev 13, Lvov 13, Dnepr 10 (74 рядки).
-- Рішення в 2.4: TRIM, LOWER і CASE WHEN, щоб кожне місто мало одне написання.)

-- ------------------------------------------------------------------
-- 2.3 (5) Frage: Für welche Bestellungen gibt es keine Wetterdaten
-- (Stadt des Restaurants + Bestelldatum)?
-- (Питання: для яких замовлень немає погоди (місто ресторану + дата замовлення)?)
-- ------------------------------------------------------------------
SELECT
  COUNT(*) AS orders_without_weather
FROM jizha_poruch_db.orders AS o
JOIN jizha_poruch_db.restaurants AS r
  ON r.restaurant_id = o.restaurant_id
LEFT JOIN jizha_poruch_db.weather_daily AS w
  ON w.city = r.city
 AND w.date = DATE(o.order_datetime)
WHERE w.date IS NULL;
-- Ergebnis: 163 Bestellzeilen ohne Wetterdaten (0.30 % von 55078 Zeilen in orders; Duplikate noch nicht entfernt).
-- Plan: Wetter per LEFT JOIN anhängen, damit diese Bestellungen nicht verloren gehen (Vergleich INNER/LEFT JOIN in 2.9).
-- (Результат: 163 рядки замовлень без погоди (0.30 % від 55078 рядків у orders; дублікати ще не прибрані).
-- План: приєднувати погоду через LEFT JOIN, щоб ці замовлення не губилися (порівняння INNER/LEFT JOIN у 2.9).)

-- ------------------------------------------------------------------
-- 2.3 (5-2) Frage: In welchen Städten und in welchem Datumsbereich fehlen die Wetterdaten
-- für diese Bestellungen?
-- (Питання: у яких містах і в якому діапазоні дат немає погоди для цих замовлень?)
-- ------------------------------------------------------------------
SELECT
  r.city,
  MIN(DATE(o.order_datetime)) AS first_date,
  MAX(DATE(o.order_datetime)) AS last_date,
  COUNT(*) AS rows_without_weather
FROM jizha_poruch_db.orders AS o
JOIN jizha_poruch_db.restaurants AS r
  ON r.restaurant_id = o.restaurant_id
LEFT JOIN jizha_poruch_db.weather_daily AS w
  ON w.city = r.city
 AND w.date = DATE(o.order_datetime)
WHERE w.date IS NULL
GROUP BY r.city
ORDER BY rows_without_weather DESC;
-- Ergebnis: Die 163 Zeilen verteilen sich auf 4 Städte: Lviv 64 (2025-03-21 bis 2025-07-04), Kharkiv 44 (2025-01-09 bis 2025-12-18),
-- Dnipro 32 (2025-01-06 bis 2025-09-14), Odesa 23 (alle am 2025-11-30). Für Kyiv gibt es keine Bestellung ohne Wetter.
-- Alle Daten liegen im Jahr 2025, also nicht nach dem Ende der Wetterdaten (laut Datenbeschreibung 31.01.2026).
-- (Результат: 163 рядки розподіляються на 4 міста: Lviv 64 (2025-03-21 до 2025-07-04), Kharkiv 44 (2025-01-09 до 2025-12-18),
-- Dnipro 32 (2025-01-06 до 2025-09-14), Odesa 23 (усі 2025-11-30). Для Kyiv немає замовлень без погоди.
-- Усі дати у 2025 році, тобто не після кінця даних погоди (за описом даних 31.01.2026).)

-- ------------------------------------------------------------------
-- 2.3 (6) Frage: Bei wie vielen Bestellungen ist total_uah ungleich
-- subtotal_uah - discount_uah + delivery_fee_uah?
-- (Питання: у скількох замовленнях total_uah не дорівнює
-- subtotal_uah - discount_uah + delivery_fee_uah?)
-- ------------------------------------------------------------------
SELECT
  COUNT(*) AS all_rows,
  COUNTIF(total_uah != subtotal_uah - discount_uah + delivery_fee_uah) AS mismatch_exact,
  COUNTIF(ABS(total_uah - (subtotal_uah - discount_uah + delivery_fee_uah)) > 0.01) AS mismatch_over_1_kopeck
FROM jizha_poruch_db.orders;
-- Ergebnis: 6 von 55078 Bestellzeilen (0.01 %) haben total_uah ungleich subtotal_uah - discount_uah + delivery_fee_uah.
-- Mit Toleranz von 0.01 UAH ebenfalls 6 Zeilen, also kein Rundungseffekt.
-- (Результат: 6 з 55078 рядків замовлень (0.01 %) мають total_uah не рівне subtotal_uah - discount_uah + delivery_fee_uah.
-- З допуском 0.01 UAH теж 6 рядків, тобто це не ефект округлення.)

-- ------------------------------------------------------------------
-- 2.3 (6-2) Frage: Welche Bestellungen sind das, bei denen total_uah nicht stimmt?
-- (Питання: які це замовлення, у яких total_uah не збігається?)
-- ------------------------------------------------------------------
SELECT
  order_id,
  subtotal_uah,
  discount_uah,
  delivery_fee_uah,
  total_uah,
  subtotal_uah - discount_uah + delivery_fee_uah AS expected_total_uah
FROM jizha_poruch_db.orders
WHERE total_uah != subtotal_uah - discount_uah + delivery_fee_uah
ORDER BY order_id;
-- Ergebnis: Alle 6 Bestellungen (O004127, O007761, O014312, O033050, O038341, O041481) haben einen negativen discount_uah
-- (-56, -150, -150, -52, -63, -150). Mit dem Betrag ABS(discount_uah) stimmt total_uah in allen 6 Fällen,
-- z.B. O004127: 279 - 56 + 0 = 223.
-- Ursache: falsches Vorzeichen bei discount_uah. Lösung: in orders_clean ABS(discount_uah) verwenden (2.4), Zeilen bleiben erhalten.
-- (Результат: усі 6 замовлень (O004127, O007761, O014312, O033050, O038341, O041481) мають від’ємний discount_uah
-- (-56, -150, -150, -52, -63, -150). З модулем ABS(discount_uah) total_uah сходиться в усіх 6 випадках,
-- напр. O004127: 279 - 56 + 0 = 223.
-- Причина: неправильний знак у discount_uah. Рішення: в orders_clean використати ABS(discount_uah) (2.4), рядки зберігаються.)

-- ------------------------------------------------------------------
-- 2.3 (3c) Frage: Wie viele Zeilen haben unmögliche Werte (Regeln aus Aufgabe 1.6)?
-- (Питання: скільки рядків мають неможливі значення (правила із завдання 1.6)?)
-- ------------------------------------------------------------------
SELECT 'orders.discount_uah < 0' AS problem,
       COUNTIF(discount_uah < 0) AS row_count
FROM jizha_poruch_db.orders
UNION ALL
SELECT 'orders.distance_km = 0 oder > 50',
       COUNTIF(distance_km = 0 OR distance_km > 50)
FROM jizha_poruch_db.orders
UNION ALL
SELECT 'orders.delivery_time_min < 0 oder > 300',
       COUNTIF(delivery_time_min < 0 OR delivery_time_min > 300)
FROM jizha_poruch_db.orders
UNION ALL
SELECT 'customers.age < 16 oder > 90',
       COUNTIF(age < 16 OR age > 90)
FROM jizha_poruch_db.customers;
-- Ergebnis: discount_uah < 0: 6 Zeilen; distance_km = 0 oder > 50: 20 Zeilen;
-- delivery_time_min < 0 oder > 300: 19 Zeilen; age < 16 oder > 90: 6 Zeilen (Rohdaten, Duplikate nicht entfernt).
-- Die 6 negativen Rabatte sind dieselben 6 Bestellungen wie in 2.3 (6-2). Die Behandlung erfolgt in 2.4.
-- (Результат: discount_uah < 0: 6 рядків; distance_km = 0 або > 50: 20 рядків;
-- delivery_time_min < 0 або > 300: 19 рядків; age < 16 або > 90: 6 рядків (сирі дані, дублікати не прибрані).
-- Ці 6 від’ємних знижок — ті самі 6 замовлень, що в 2.3 (6-2). Обробка виконується в 2.4.)

-- ------------------------------------------------------------------
-- 2.4 (a) Frage: Wie viele Zeilen hat orders_clean nach der Bereinigung (vorher 55078)?
-- (Питання: скільки рядків має orders_clean після очищення (раніше 55078)?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT COUNT(*) AS orders_clean_rows
FROM orders_clean;
---- Ergebnis: vorher 55078 Zeilen, nachher 54938 Zeilen (140 weniger).
-- Entfernt wurden nur die 140 Duplikate (55078 -> 54938); wegen unmöglicher Werte wird keine Zeile mehr gelöscht.
-- Die unmöglichen Werte (20 bei distance_km und 19 bei delivery_time_min laut 2.3 (3c)) werden auf NULL gesetzt; die 39 Bestellungen bleiben erhalten.
-- Damit stimmt orders_clean mit Google Sheets (1.6) überein (54938 Zeilen).
-- (Результат: було 55078 рядків, стало 54938 (на 140 менше).
-- Видалено лише 140 дублікатів (55078 -> 54938); через неможливі значення жоден рядок більше не видаляється.
-- Неможливі значення (20 у distance_km і 19 у delivery_time_min за 2.3 (3c)) замінюються на NULL; 39 замовлень лишаються.
-- Тому orders_clean збігається з Google Sheets (1.6) (54938 рядків).)

-- ------------------------------------------------------------------
-- 2.4 (b) Frage: Wie viele Zeilen hat customers_clean nach der Bereinigung (vorher 7025)?
-- (Питання: скільки рядків має customers_clean після очищення (раніше 7025)?)
-- ------------------------------------------------------------------
WITH dedup_customers AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY signup_date) AS rn
  FROM jizha_poruch_db.customers
),
customers_clean AS (
  SELECT
    c.*,
    CASE
      WHEN LOWER(TRIM(c.city)) IN ('kyiv', 'kiev') THEN 'Kyiv'
      WHEN LOWER(TRIM(c.city)) IN ('lviv', 'lvov') THEN 'Lviv'
      WHEN LOWER(TRIM(c.city)) IN ('odesa', 'odessa') THEN 'Odesa'
      WHEN LOWER(TRIM(c.city)) IN ('kharkiv', 'kharkov') THEN 'Kharkiv'
      WHEN LOWER(TRIM(c.city)) IN ('dnipro', 'dnepr') THEN 'Dnipro'
    END AS city_clean,
    CASE WHEN c.age < 16 OR c.age > 90 THEN NULL ELSE c.age END AS age_clean,
    COALESCE(c.gender, 'unknown') AS gender_clean
  FROM dedup_customers AS c
  WHERE c.rn = 1
)
SELECT
  COUNT(*) AS customers_clean_rows,
  COUNTIF(cc.city_clean IS NULL) AS city_unmapped,
  COUNTIF(cc.city_clean IS NOT NULL AND ci.city IS NULL) AS city_not_in_cities,
  COUNTIF(cc.age_clean IS NULL) AS age_null_rows,
  COUNTIF(cc.gender_clean = 'unknown') AS gender_unknown_rows
FROM customers_clean AS cc
LEFT JOIN jizha_poruch_db.cities AS ci
  ON ci.city = cc.city_clean;
-- Ergebnis: vorher 7025 Zeilen, nachher 7000 Zeilen (25 Duplikate entfernt).
-- Alle Städte sind eindeutig zugeordnet: 0 nicht erkannte Städte und 0 Städte, die nicht in cities vorkommen;
-- es bleiben die 5 Städte Kyiv, Lviv, Odesa, Kharkiv, Dnipro.
-- age_clean: 386 leer (380 leer laut Google-Sheets-Log + 6 unmögliche Werte auf NULL gesetzt); gender_clean: 560 mit unknown.
-- Die Zahlen stimmen mit dem Google-Sheets-Log überein.
-- (Результат: було 7025 рядків, стало 7000 (25 дублікатів прибрано).
-- Усі міста розпізнано: 0 нерозпізнаних і 0 міст, яких немає в cities;
-- залишається 5 міст: Kyiv, Lviv, Odesa, Kharkiv, Dnipro.
-- age_clean: 386 порожніх (380 порожніх за логом Google Sheets + 6 неможливих значень замінено на NULL); gender_clean: 560 зі значенням unknown.
-- Числа збігаються з логом Google Sheets.)

-- ------------------------------------------------------------------
-- 2.4 (c) Zusatzprüfung: Welche Werte sind bei distance_km und delivery_time_min unmöglich, und lassen sie sich wiederherstellen?
-- (Додаткова перевірка: які саме значення неможливі в distance_km і delivery_time_min, і чи можна їх відновити?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
)
SELECT
  CASE WHEN distance_km <= 0 OR distance_km > 50 THEN 'distance' ELSE 'time' END AS problem,
  order_id,
  status,
  distance_km,
  delivery_time_min,
  promised_time_min,
  order_datetime
FROM dedup
WHERE rn = 1
  AND (distance_km <= 0 OR distance_km > 50
       OR delivery_time_min < 0 OR delivery_time_min > 300)
ORDER BY problem, distance_km, delivery_time_min;
-- Ergebnis: 39 Bestellungen, alle geliefert (2024: 15, 2025: 24).
-- (Результат: 39 замовлень, усі доставлені (2024: 15, 2025: 24).)
-- distance_km: 20 Werte – 12 × 0.0 km und 8 Werte von 123.7 bis 392.24 km.
-- (distance_km: 20 значень – 12 × 0.0 км і 8 значень від 123.7 до 392.24 км.)
-- delivery_time_min: 19 Werte – 4 negative (−30 bis −1 Min.) und 15 von 426 bis 890 Min. (rund 7 bis 15 Stunden).
-- (delivery_time_min: 19 значень – 4 від'ємні (від −30 до −1 хв) і 15 від 426 до 890 хв (приблизно 7–15 годин).)
-- Eine genaue Wiederherstellung ist nicht möglich: Die Tabelle hat keinen Lieferzeitpunkt, promised_time_min gibt nur grobe Stufen (35, 40, 45 … Min.), und die großen Distanzen sind kein einfacher Faktor 100.
-- (Точно відновити неможливо: у таблиці немає моменту доставки, promised_time_min дає лише грубі ступені (35, 40, 45 … хв), а великі відстані не є простою помилкою ×100.)
-- Entscheidung: Die Werte bleiben NULL (orders_fixed), die Zeilen bleiben erhalten (54938, wie in Google Sheets).
-- (Рішення: значення залишаються NULL (orders_fixed), рядки зберігаються (54938, як у Google Sheets).)
-- Endgültige Entscheidung: Die unmöglichen Werte werden nicht gelöscht, sondern im CTE orders_fixed mit IF(...) auf NULL gesetzt (Filterbedingung wie in 1.6). Die Zeilen bleiben erhalten: 54938, wie in Google Sheets. Analysen zu Zeit und Distanz zeigen diese Bestellungen separat ('no delivery time', 'no distance').
-- (Остаточне рішення: неможливі значення не видаляються, а в CTE orders_fixed замінюються на NULL через IF(...) (умова фільтра як у 1.6). Рядки зберігаються: 54938, як у Google Sheets. В аналізах часу та відстані ці замовлення показано окремо ('no delivery time', 'no distance').)

-- ------------------------------------------------------------------
-- 2.5 (a) Frage: Wie lauten die KPIs je Jahr (2024 und 2025): alle Bestellungen, gelieferte, Stornoanteil, GMV, durchschnittlicher Bon, Serviceeinnahmen, aktive Kunden?
-- (Питання: які KPI за роками (2024 і 2025): усі замовлення, доставлені, частка скасувань, GMV, середній чек, дохід сервісу, активні клієнти?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  EXTRACT(YEAR FROM order_date) AS order_year,
  COUNT(*) AS all_orders,
  COUNTIF(status = 'delivered') AS delivered_orders,
  ROUND(AVG(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END), 4) AS cancel_share,
  ROUND(SUM(CASE WHEN status = 'delivered' THEN total_uah END), 2) AS gmv_uah,
  ROUND(SUM(CASE WHEN status = 'delivered' THEN total_uah END) / COUNTIF(status = 'delivered'), 2) AS avg_check_uah,
  ROUND(SUM(platform_revenue), 2) AS service_revenue_uah,
  COUNT(DISTINCT customer_id) AS active_customers
FROM orders_clean
GROUP BY order_year
ORDER BY order_year;
-- -- Ergebnis: 2024: 21111 Bestellungen, davon 20187 geliefert; Stornoanteil 0.0438 (4.38 %); GMV 12121478 UAH;
-- durchschnittlicher Bon 600.46 UAH; Serviceeinnahmen 2564600.12 UAH; 3229 aktive Kunden.
-- 2025: 33827 Bestellungen, davon 32507 geliefert; Stornoanteil 0.039 (3.90 %); GMV 19493195 UAH;
-- durchschnittlicher Bon 599.66 UAH; Serviceeinnahmen 4127731.22 UAH; 4538 aktive Kunden.
-- Gesamt 2024 + 2025: 52694 geliefert, GMV 31614673 UAH, Serviceeinnahmen 6692331.34 UAH.
-- Kontrolle: 21111 + 33827 = 54938 = Zeilen in orders_clean (siehe 2.4 (a)).
-- (Результат: 2024: 21111 замовлення, з них 20187 доставлено; частка скасувань 0.0438 (4.38 %); GMV 12121478 UAH;
-- середній чек 600.46 UAH; дохід сервісу 2564600.12 UAH; 3229 активних клієнтів.
-- 2025: 33827 замовлень, з них 32507 доставлено; частка скасувань 0.039 (3.90 %); GMV 19493195 UAH;
-- середній чек 599.66 UAH; дохід сервісу 4127731.22 UAH; 4538 активних клієнтів.
-- Разом 2024 + 2025: 52694 доставлено, GMV 31614673 UAH, дохід сервісу 6692331.34 UAH.
-- Перевірка: 21111 + 33827 = 54938 = кількість рядків у orders_clean (див. 2.4 (a)).)

-- ------------------------------------------------------------------
-- 2.5 (b) Frage: Um wie viel Prozent ist das Geschäft 2025 gegenüber 2024 gewachsen?
-- (Питання: на скільки відсотків виріс бізнес у 2025 порівняно з 2024?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
kpi AS (
  SELECT
    EXTRACT(YEAR FROM order_date) AS order_year,
    COUNT(*) AS all_orders,
    COUNTIF(status = 'delivered') AS delivered_orders,
    SUM(CASE WHEN status = 'delivered' THEN total_uah END) AS gmv_uah,
    SUM(CASE WHEN status = 'delivered' THEN total_uah END) / COUNTIF(status = 'delivered') AS avg_check_uah,
    SUM(platform_revenue) AS service_revenue_uah,
    COUNT(DISTINCT customer_id) AS active_customers
  FROM orders_clean
  GROUP BY order_year
)
SELECT
  ROUND((y25.all_orders - y24.all_orders) / y24.all_orders * 100, 2) AS all_orders_growth_pct,
  ROUND((y25.delivered_orders - y24.delivered_orders) / y24.delivered_orders * 100, 2) AS delivered_orders_growth_pct,
  ROUND((y25.gmv_uah - y24.gmv_uah) / y24.gmv_uah * 100, 2) AS gmv_growth_pct,
  ROUND((y25.avg_check_uah - y24.avg_check_uah) / y24.avg_check_uah * 100, 2) AS avg_check_growth_pct,
  ROUND((y25.service_revenue_uah - y24.service_revenue_uah) / y24.service_revenue_uah * 100, 2) AS service_revenue_growth_pct,
  ROUND((y25.active_customers - y24.active_customers) / y24.active_customers * 100, 2) AS active_customers_growth_pct
FROM kpi AS y24
JOIN kpi AS y25
  ON y24.order_year = 2024
 AND y25.order_year = 2025;
 -- Ergebnis: 2025 gegenüber 2024: GMV +60.82 %, Serviceeinnahmen +60.95 %, alle Bestellungen +60.23 %,
-- gelieferte Bestellungen +61.03 %, aktive Kunden +40.54 %, durchschnittlicher Bon -0.13 % (praktisch unverändert).
-- Antwort: Das Geschäft ist um rund 60 % gewachsen (GMV +60.82 %). Das Wachstum kommt aus mehr Bestellungen,
-- nicht aus höheren Bons; die Bestellungen wachsen schneller als die aktiven Kunden (+60.23 % gegenüber +40.54 %).
-- (Результат: 2025 порівняно з 2024: GMV +60.82 %, дохід сервісу +60.95 %, усі замовлення +60.23 %,
-- доставлені замовлення +61.03 %, активні клієнти +40.54 %, середній чек -0.13 % (практично без змін).
-- Відповідь: бізнес виріс приблизно на 60 % (GMV +60.82 %). Зростання дають замовлення, а не більший чек;
-- замовлення ростуть швидше за активних клієнтів (+60.23 % проти +40.54 %).)

-- ------------------------------------------------------------------
-- 2.6 Frage: Wie entwickeln sich die KPIs je Monat, und in welchen Monaten gibt es die meisten und die wenigsten Bestellungen? (Schlüsselfrage 1)
-- (Питання: як змінюються KPI по місяцях і в які місяці замовлень найбільше, а в які найменше? (ключове питання 1))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  DATE_TRUNC(order_date, MONTH) AS order_month,
  COUNT(*) AS all_orders,
  COUNTIF(status = 'delivered') AS delivered_orders,
  ROUND(AVG(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END), 4) AS cancel_share,
  ROUND(SUM(CASE WHEN status = 'delivered' THEN total_uah END), 2) AS gmv_uah,
  ROUND(SUM(CASE WHEN status = 'delivered' THEN total_uah END) / COUNTIF(status = 'delivered'), 2) AS avg_check_uah,
  ROUND(SUM(platform_revenue), 2) AS service_revenue_uah,
  COUNT(DISTINCT customer_id) AS active_customers
FROM orders_clean
GROUP BY order_month
ORDER BY order_month;
-- Ergebnis (gelieferte Bestellungen, wie in Google Sheets 1.9): die meisten im Dezember 2025 (3884), die wenigsten im Januar 2024 (1209).
-- Je Jahr: 2024 Maximum Dezember (2740), Minimum Januar (1209); 2025 Maximum Dezember (3884), Minimum Juli (2183).
-- Muster: In beiden Jahren sind Oktober bis Dezember am stärksten; im Juni/Juli gibt es gegenüber Mai einen Rückgang
-- (2024: 1487 -> 1379/1394; 2025: 2443 -> 2242/2183). Der durchschnittliche Bon liegt in allen Monaten zwischen 584.10 und 624.32 UAH.
-- Kontrolle: gelieferte Bestellungen 20187 (2024) und 32507 (2025), alle Bestellungen 21111 und 33827, wie in 2.5 (a).
-- (Результат (доставлені замовлення, як у Google Sheets 1.9): найбільше у грудні 2025 (3884), найменше у січні 2024 (1209).
-- По роках: 2024 максимум грудень (2740), мінімум січень (1209); 2025 максимум грудень (3884), мінімум липень (2183).
-- Закономірність: в обидва роки найсильніші місяці з жовтня по грудень; у червні/липні спад порівняно з травнем
-- (2024: 1487 -> 1379/1394; 2025: 2443 -> 2242/2183). Середній чек у всі місяці між 584.10 і 624.32 грн.
-- Перевірка: доставлені замовлення 20187 (2024) і 32507 (2025), усі замовлення 21111 і 33827, як у 2.5 (a).)
-- ------------------------------------------------------------------
-- 2.7 (a) Frage: Wie hoch sind GMV, Serviceeinnahmen und durchschnittlicher Bon je Stadt, und wie viele Bestellungen kommen auf 1 000 Einwohner? (Schlüsselfrage 2)
-- (Питання: який GMV, дохід сервісу і середній чек по містах і скільки замовлень припадає на 1 000 жителів? (ключове питання 2))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
city_kpi AS (
  SELECT
    city,
    COUNTIF(status = 'delivered') AS delivered_orders,
    SUM(CASE WHEN status = 'delivered' THEN total_uah END) AS gmv_uah,
    SUM(CASE WHEN status = 'delivered' THEN total_uah END) / COUNTIF(status = 'delivered') AS avg_check_uah,
    SUM(platform_revenue) AS service_revenue_uah
  FROM orders_clean
  GROUP BY city
)
SELECT
  k.city,
  k.delivered_orders,
  ROUND(k.gmv_uah, 2) AS gmv_uah,
  ROUND(k.service_revenue_uah, 2) AS service_revenue_uah,
  ROUND(k.avg_check_uah, 2) AS avg_check_uah,
  c.population_k,
  ROUND(k.delivered_orders / c.population_k, 2) AS orders_per_1000_residents
FROM city_kpi AS k
JOIN jizha_poruch_db.cities AS c
  ON c.city = k.city
ORDER BY k.service_revenue_uah DESC;
-- Ergebnis: Serviceeinnahmen je Stadt (UAH): Kyiv 2736180.35, Lviv 1166088.60, Odesa 1047764.23, Kharkiv 892692.72, Dnipro 849605.44.
-- Kyiv bringt 40.89 % der Serviceeinnahmen, danach Lviv 17.42 %, Odesa 15.66 %, Kharkiv 13.34 %, Dnipro 12.70 %.
-- Durchschnittlicher Bon: am höchsten in Dnipro (655.89 UAH), am niedrigsten in Lviv (561.98 UAH).
-- Bestellungen je 1 000 Einwohner (geliefert): Lviv 13.51, Odesa 7.88, Kyiv 7.35, Dnipro 6.49, Kharkiv 5.07.
-- Kontrolle: Summe geliefert 52694, GMV 31614673 UAH, Serviceeinnahmen 6692331.34 UAH = Summen aus 2.5 (a) (2024 + 2025).
-- (Результат: дохід сервісу по містах (UAH): Kyiv 2736180.35, Lviv 1166088.60, Odesa 1047764.23, Kharkiv 892692.72, Dnipro 849605.44.
-- Kyiv приносить 40.89 % доходу сервісу, далі Lviv 17.42 %, Odesa 15.66 %, Kharkiv 13.34 %, Dnipro 12.70 %.
-- Середній чек: найвищий у Dnipro (655.89 UAH), найнижчий у Lviv (561.98 UAH).
-- Замовлень на 1 000 жителів (доставлені): Lviv 13.51, Odesa 7.88, Kyiv 7.35, Dnipro 6.49, Kharkiv 5.07.
-- Перевірка: сума доставлених 52694, GMV 31614673 UAH, дохід сервісу 6692331.34 UAH = суми з 2.5 (a) (2024 + 2025).))

-- ------------------------------------------------------------------
-- 2.7 (b) Frage: Wie hoch sind GMV, Serviceeinnahmen und durchschnittlicher Bon je Küche (nur Küchen mit mehr als 1 000 gelieferten Bestellungen)? (Schlüsselfrage 2)
-- (Питання: який GMV, дохід сервісу і середній чек по кухнях (лише кухні з понад 1 000 доставлених замовлень)? (ключове питання 2))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  r.cuisine,
  COUNTIF(o.status = 'delivered') AS delivered_orders,
  ROUND(SUM(CASE WHEN o.status = 'delivered' THEN o.total_uah END), 2) AS gmv_uah,
  ROUND(SUM(o.platform_revenue), 2) AS service_revenue_uah,
  ROUND(SUM(CASE WHEN o.status = 'delivered' THEN o.total_uah END) / COUNTIF(o.status = 'delivered'), 2) AS avg_check_uah
FROM orders_clean AS o
JOIN jizha_poruch_db.restaurants AS r
  ON r.restaurant_id = o.restaurant_id
GROUP BY r.cuisine
HAVING COUNTIF(o.status = 'delivered') > 1000
ORDER BY service_revenue_uah DESC;
--- Ergebnis: Alle 9 Küchen haben mehr als 1 000 gelieferte Bestellungen (kleinste: Coffee mit 1476), HAVING schließt daher keine Küche aus.
-- Serviceeinnahmen (UAH): Pizza 1504098.59 (22.47 %), Sushi 1503427.81 (22.46 %), Asian 780937.87, Burgers 709082.46, Ukrainian 704117.45,
-- Healthy 516346.37, Georgian 435340.75, Desserts 416906.83, Coffee 122073.21.
-- Pizza und Sushi liefern zusammen 44.94 % der Serviceeinnahmen. Pizza hat die meisten Bestellungen (11925), Sushi den höchsten GMV (7683889 UAH).
-- Durchschnittlicher Bon: am höchsten Sushi (806.71 UAH), am niedrigsten Coffee (314.81 UAH).
-- Kontrolle: Summe geliefert 52694, GMV 31614673 UAH, Serviceeinnahmen 6692331.34 UAH = Summen aus 2.5 (a).
-- (Результат: усі 9 кухонь мають понад 1 000 доставлених замовлень (найменша: Coffee з 1476), тому HAVING не відсікає жодної кухні.
-- Дохід сервісу (UAH): Pizza 1504098.59 (22.47 %), Sushi 1503427.81 (22.46 %), Asian 780937.87, Burgers 709082.46, Ukrainian 704117.45,
-- Healthy 516346.37, Georgian 435340.75, Desserts 416906.83, Coffee 122073.21.
-- Pizza і Sushi разом дають 44.94 % доходу сервісу. Pizza має найбільше замовлень (11925), Sushi найбільший GMV (7683889 UAH).
-- Середній чек: найвищий у Sushi (806.71 UAH), найнижчий у Coffee (314.81 UAH).
-- Перевірка: сума доставлених 52694, GMV 31614673 UAH, дохід сервісу 6692331.34 UAH = суми з 2.5 (a).)
-- ------------------------------------------------------------------
-- 2.8 (a) Frage: Wie viele Zeilen hat orders_clean, und wie viele nach dem JOIN mit der rohen Tabelle customers (ohne Bereinigung)? Warum werden es mehr?
-- (Питання: скільки рядків у orders_clean і скільки після JOIN із сирою таблицею customers (без очищення)? Чому їх стає більше?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  (SELECT COUNT(*) FROM orders_clean) AS orders_clean_rows,
  (SELECT COUNT(*)
   FROM orders_clean AS o
   JOIN jizha_poruch_db.customers AS c
     ON c.customer_id = o.customer_id) AS rows_after_join_raw_customers;
-- Ergebnis: orders_clean hat 54938 Zeilen; nach dem JOIN mit der rohen Tabelle customers sind es 55133 Zeilen (195 mehr).
-- Grund: In customers kommen 25 customer_id doppelt vor (siehe 2.3). Jede Bestellung dieser Kunden findet zwei passende
-- Kundenzeilen und erscheint daher zweimal; die 195 zusätzlichen Zeilen entsprechen den Bestellungen dieser 25 Kunden.
-- Folge: Summen wie GMV oder Serviceeinnahmen wären zu hoch (Duplikatfalle nach dem JOIN).
-- (Результат: orders_clean має 54938 рядків; після JOIN із сирою таблицею customers стає 55133 рядки (на 195 більше).
-- Причина: у customers 25 customer_id зустрічаються двічі (див. 2.3). Кожне замовлення цих клієнтів знаходить два підходящі
-- рядки клієнта і тому з'являється двічі; 195 зайвих рядків відповідають замовленням цих 25 клієнтів.
-- Наслідок: суми, як-от GMV чи дохід сервісу, були б завищені (пастка дублів після JOIN).)

-- ------------------------------------------------------------------
-- 2.8 (b) Frage: Wie viele Zeilen hat orders_clean nach dem JOIN mit customers_clean? Bleibt die Anzahl gleich?
-- (Питання: скільки рядків має orders_clean після JOIN із customers_clean? Чи лишається кількість такою самою?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
dedup_customers AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY signup_date) AS rn
  FROM jizha_poruch_db.customers
),
customers_clean AS (
  SELECT
    c.*,
    CASE
      WHEN LOWER(TRIM(c.city)) IN ('kyiv', 'kiev') THEN 'Kyiv'
      WHEN LOWER(TRIM(c.city)) IN ('lviv', 'lvov') THEN 'Lviv'
      WHEN LOWER(TRIM(c.city)) IN ('odesa', 'odessa') THEN 'Odesa'
      WHEN LOWER(TRIM(c.city)) IN ('kharkiv', 'kharkov') THEN 'Kharkiv'
      WHEN LOWER(TRIM(c.city)) IN ('dnipro', 'dnepr') THEN 'Dnipro'
    END AS city_clean,
    CASE WHEN c.age < 16 OR c.age > 90 THEN NULL ELSE c.age END AS age_clean,
    COALESCE(c.gender, 'unknown') AS gender_clean
  FROM dedup_customers AS c
  WHERE c.rn = 1
)
SELECT
  (SELECT COUNT(*) FROM orders_clean) AS orders_clean_rows,
  (SELECT COUNT(*)
   FROM orders_clean AS o
   JOIN customers_clean AS c
     ON c.customer_id = o.customer_id) AS rows_after_join_customers_clean;
-- Ergebnis: orders_clean hat 54938 Zeilen; nach dem JOIN mit customers_clean bleiben es 54938 Zeilen (keine zusätzlichen Zeilen).
-- Grund: In customers_clean ist jede customer_id nur einmal vorhanden (Duplikate in 2.4 (b) entfernt, 7000 Kunden),
-- daher findet jede Bestellung genau eine Kundenzeile.
-- Vergleich: Mit der rohen Tabelle customers waren es 55133 Zeilen (+195, siehe 2.8 (a)).
-- Fazit: Vor dem JOIN muss die Tabelle auf der Kundenseite eindeutig sein (ein Schlüssel = eine Zeile), sonst werden Summen doppelt gezählt.
-- (Результат: orders_clean має 54938 рядків; після JOIN із customers_clean лишається 54938 рядків (зайвих рядків немає).
-- Причина: у customers_clean кожен customer_id є лише один раз (дублі прибрано в 2.4 (b), 7000 клієнтів),
-- тому кожне замовлення знаходить рівно один рядок клієнта.
-- Порівняння: із сирою таблицею customers було 55133 рядки (+195, див. 2.8 (a)).
-- Висновок: перед JOIN таблиця з боку клієнтів має бути унікальною (один ключ = один рядок), інакше суми рахуються двічі.)

-- ------------------------------------------------------------------
-- 2.9 Frage: Wie viele Bestellungen verliert der INNER JOIN mit weather_daily, und welche Variante ist für die GMV-Berechnung richtig?
-- (Питання: скільки замовлень «губить» INNER JOIN із weather_daily і який варіант правильний для підрахунку GMV?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  'INNER JOIN' AS join_type,
  COUNT(*) AS rows_count,
  COUNTIF(o.status = 'delivered') AS delivered_orders,
  ROUND(SUM(CASE WHEN o.status = 'delivered' THEN o.total_uah END), 2) AS gmv_uah
FROM orders_clean AS o
JOIN jizha_poruch_db.weather_daily AS w
  ON w.city = o.city
 AND w.date = o.order_date
UNION ALL
SELECT
  'LEFT JOIN' AS join_type,
  COUNT(*) AS rows_count,
  COUNTIF(o.status = 'delivered') AS delivered_orders,
  ROUND(SUM(CASE WHEN o.status = 'delivered' THEN o.total_uah END), 2) AS gmv_uah
FROM orders_clean AS o
LEFT JOIN jizha_poruch_db.weather_daily AS w
  ON w.city = o.city
 AND w.date = o.order_date;
-- Ergebnis: INNER JOIN liefert 54775 Zeilen, LEFT JOIN 54938 Zeilen (= orders_clean). Der INNER JOIN verliert 163 Bestellungen
-- (156 davon geliefert), weil für ihre Stadt und ihr Datum kein Eintrag in weather_daily vorhanden ist (passt zu den 163 Bestellungen ohne Wetter in Google Sheets).
-- GMV: INNER JOIN 31523267 UAH, LEFT JOIN 31614673 UAH; der INNER JOIN lässt 91406 UAH aus (0.29 % des GMV).
-- Antwort: Für die GMV-Berechnung ist der LEFT JOIN richtig. Er behält alle Bestellungen; bei fehlendem Wetter bleibt nur das Wetter leer (NULL).
-- Der INNER JOIN würde GMV und Bestellanzahl zu niedrig ausweisen. Kontrolle: LEFT JOIN = Summen aus 2.5 (a) (52694 geliefert, GMV 31614673 UAH).
-- (Результат: INNER JOIN дає 54775 рядків, LEFT JOIN 54938 рядків (= orders_clean). INNER JOIN «губить» 163 замовлення
-- (156 із них доставлені), бо для їхнього міста і дати немає запису в weather_daily (збігається з 163 замовленнями без погоди в Google Sheets).
-- GMV: INNER JOIN 31523267 UAH, LEFT JOIN 31614673 UAH; INNER JOIN не враховує 91406 UAH (0.29 % GMV).
-- Відповідь: для підрахунку GMV правильний LEFT JOIN. Він зберігає всі замовлення; якщо погоди немає, порожнім (NULL) лишається лише погода.
-- INNER JOIN занизив би GMV і кількість замовлень. Перевірка: LEFT JOIN = суми з 2.5 (a) (52694 доставлених, GMV 31614673 UAH).)

-- ------------------------------------------------------------------
-- 2.10 (1) Frage: Wie lang ist die durchschnittliche Lieferzeit und wie hoch der Anteil verspäteter Lieferungen je Wetter (condition) und Fahrzeugtyp des Kuriers? (Schlüsselfrage 3)
-- (Питання: який середній час доставки і яка частка запізнень за погодою (condition) і типом транспорту кур'єра? (ключове питання 3))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  COALESCE(w.condition, 'no weather data') AS weather_condition,
  c.vehicle_type,
  COUNT(*) AS delivered_orders,
  ROUND(AVG(o.delivery_time_min), 2) AS avg_delivery_time_min,
  ROUND(AVG(o.is_late), 4) AS late_share
FROM orders_clean AS o
LEFT JOIN jizha_poruch_db.weather_daily AS w
  ON w.city = o.city
 AND w.date = o.order_date
LEFT JOIN jizha_poruch_db.couriers AS c
  ON c.courier_id = o.courier_id
WHERE o.status = 'delivered'
GROUP BY weather_condition, c.vehicle_type
ORDER BY weather_condition, c.vehicle_type;
-- Ergebnis (nur gelieferte Bestellungen; Summe aller Zeilen = 52694, wie in 2.5 (a)).
-- Tabelle Wetter x Fahrzeug (Ø Lieferzeit in Min. / Anteil Verspätungen):
-- clear:  bike 39.28 / 0.3492, car 35.6 / 0.2123, scooter 34.11 / 0.1633
-- cloudy: bike 39.21 / 0.3407, car 35.39 / 0.2146, scooter 34.21 / 0.1707
-- rain:   bike 44.07 / 0.5599, car 36.52 / 0.2478, scooter 35.79 / 0.2206
-- snow:   bike 48.68 / 0.7174, car 38.8 / 0.3499, scooter 38.26 / 0.3054
-- Am langsamsten: bike bei snow (48.68 Min., 71.74 % verspätet); am schnellsten: scooter bei clear (34.11 Min., 16.33 % verspätet).
-- Von clear zu snow steigt die Lieferzeit bei bike um 9.4 Min., bei scooter um 4.15 Min., bei car um 3.2 Min.
-- Nicht in der 4 x 3 Tabelle: 549 gelieferte Bestellungen ohne Fahrzeugtyp (vehicle_type = NULL nach dem JOIN)
-- und 156 ohne Wetterdaten (siehe 2.9); sie stehen als eigene Zeilen in der Ausgabe.
-- Hinweis: Ø Lieferzeit und Anteil Verspätungen beruhen nur auf Bestellungen mit gültiger Lieferzeit (leere Zeiten werden nicht mitgerechnet, siehe 2.11 (1)).
-- (Результат (лише доставлені замовлення; сума всіх рядків = 52694, як у 2.5 (a)).
-- Таблиця погода x транспорт (сер. час доставки, хв / частка запізнень):
-- clear:  bike 39.28 / 0.3492, car 35.6 / 0.2123, scooter 34.11 / 0.1633
-- cloudy: bike 39.21 / 0.3407, car 35.39 / 0.2146, scooter 34.21 / 0.1707
-- rain:   bike 44.07 / 0.5599, car 36.52 / 0.2478, scooter 35.79 / 0.2206
-- snow:   bike 48.68 / 0.7174, car 38.8 / 0.3499, scooter 38.26 / 0.3054
-- Найповільніше: bike за snow (48.68 хв, 71.74 % із запізненням); найшвидше: scooter за clear (34.11 хв, 16.33 % із запізненням).
-- Від clear до snow час доставки зростає: bike на 9.4 хв, scooter на 4.15 хв, car на 3.2 хв.
-- Поза таблицею 4 x 3: 549 доставлених замовлень без типу транспорту (vehicle_type = NULL після JOIN)
-- і 156 без даних про погоду (див. 2.9); вони є окремими рядками у виводі.
-- Примітка: сер. час доставки і частка запізнень рахуються лише по замовленнях із коректним часом доставки (порожній час не враховується, див. 2.11 (1)).)

-- ------------------------------------------------------------------
-- 2.10 (1-2) Zusatzprüfung Frage: Warum haben 548 gelieferte Bestellungen keinen Fahrzeugtyp (vehicle_type)?
-- (Додаткова перевірка. Питання: чому 548 доставлених замовлень не мають типу транспорту (vehicle_type)?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  CASE
    WHEN o.courier_id IS NULL THEN 'courier_id is NULL'
    WHEN c.courier_id IS NULL THEN 'courier_id not found in couriers'
    ELSE 'courier found, vehicle_type is NULL'
  END AS reason,
  COUNT(*) AS delivered_orders,
  COUNT(DISTINCT o.courier_id) AS distinct_courier_ids
FROM orders_clean AS o
LEFT JOIN jizha_poruch_db.couriers AS c
  ON c.courier_id = o.courier_id
WHERE o.status = 'delivered'
  AND c.vehicle_type IS NULL
GROUP BY reason
ORDER BY delivered_orders DESC;
-- Ergebnis: Alle 549 gelieferten Bestellungen ohne Fahrzeugtyp gehören zu Kurieren, die in couriers vorhanden sind,
-- bei denen aber vehicle_type leer (NULL) ist; es handelt sich um 4 verschiedene courier_id.
-- Es gibt keine Bestellungen ohne courier_id und keine courier_id, die in couriers fehlt.
-- Das sind 1.04 % der 52694 gelieferten Bestellungen; sie bleiben in 2.10 (1) als Zeilen mit vehicle_type = NULL
-- und gehören nicht zur 4 x 3 Tabelle. Warum vehicle_type bei diesen 4 Kurieren fehlt, geht aus den Daten nicht hervor.
-- (Результат: усі 549 доставлених замовлень без типу транспорту належать кур'єрам, які є в couriers,
-- але в них vehicle_type порожній (NULL); це 4 різні courier_id.
-- Замовлень без courier_id і courier_id, яких немає в couriers, немає.
-- Це 1.04 % від 52694 доставлених замовлень; вони лишаються в 2.10 (1) окремими рядками з vehicle_type = NULL
-- і не входять до таблиці 4 x 3. Чому в цих 4 кур'єрів немає vehicle_type, з даних не видно.)

-- ------------------------------------------------------------------
-- 2.10 (2) Frage: Wie lang ist die durchschnittliche Lieferzeit und wie hoch der Anteil verspäteter Lieferungen je Bestellstunde? (Schlüsselfrage 3)
-- (Питання: який середній час доставки і яка частка запізнень за годиною замовлення? (ключове питання 3))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  EXTRACT(HOUR FROM order_datetime) AS order_hour,
  COUNT(*) AS delivered_orders,
  ROUND(AVG(delivery_time_min), 2) AS avg_delivery_time_min,
  ROUND(AVG(is_late), 4) AS late_share
FROM orders_clean
WHERE status = 'delivered'
GROUP BY order_hour
ORDER BY order_hour;
-- Ergebnis (nur gelieferte Bestellungen; Summe über 24 Stunden = 52694, wie in 2.5 (a)):
-- Langsamste Stunden: 12, 13, 18, 19 und 20 Uhr mit 40.15 bis 40.52 Min. Lieferzeit und 38.20 % bis 39.33 % Verspätungen
-- (12 Uhr: 40.52 Min. / 0.3933; 20 Uhr: 40.37 Min. / 0.3908).
-- Alle anderen Stunden liegen bei 32.98 bis 36.35 Min. und 10.34 % bis 25.95 % Verspätungen.
-- Diese 5 Stunden sind zugleich die Stunden mit den meisten Bestellungen (zwischen 4741 und 5855 pro Stunde).
-- Die ruhigsten Stunden sind nachts (3 Uhr: 31 Bestellungen); wegen der kleinen Anzahl sind ihre Werte weniger belastbar.
-- (Результат (лише доставлені замовлення; сума за 24 години = 52694, як у 2.5 (a)):
-- Найповільніші години: 12, 13, 18, 19 і 20 з часом доставки від 40.15 до 40.52 хв і запізненнями від 38.20 % до 39.33 %
-- (12 год: 40.52 хв / 0.3933; 20 год: 40.37 хв / 0.3908).
-- Усі інші години: від 32.98 до 36.35 хв і від 10.34 % до 25.95 % запізнень.
-- Ці 5 годин водночас мають найбільше замовлень (від 4741 до 5855 за годину).
-- Найспокійніші години вночі (3 год: 31 замовлення); через малу кількість їхні значення менш надійні.)
-- ------------------------------------------------------------------
-- 2.10 (3) Frage: Wie lang ist die durchschnittliche Lieferzeit und wie hoch der Anteil verspäteter Lieferungen je Entfernungsgruppe (0-2, 2-4, 4-6, 6+ km)? (Schlüsselfrage 3)
-- (Питання: який середній час доставки і яка частка запізнень за групами відстані (0-2, 2-4, 4-6, 6+ км)? (ключове питання 3))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  CASE
    WHEN distance_km IS NULL THEN 'no distance'
    WHEN distance_km < 2 THEN '0-2 km'
    WHEN distance_km < 4 THEN '2-4 km'
    WHEN distance_km < 6 THEN '4-6 km'
    ELSE '6+ km'
  END AS distance_group,
  COUNT(*) AS delivered_orders,
  ROUND(AVG(delivery_time_min), 2) AS avg_delivery_time_min,
  ROUND(AVG(is_late), 4) AS late_share
FROM orders_clean
WHERE status = 'delivered'
GROUP BY distance_group
ORDER BY MIN(distance_km) NULLS LAST;
-- Ergebnis (nur gelieferte Bestellungen; Summe der 5 Gruppen = 52694, wie in 2.5 (a)):
-- 0-2 km: 10913 Bestellungen, Ø 30.96 Min., verspätet 0.2895 (28.95 %)
-- 2-4 km: 26910 Bestellungen, Ø 35.66 Min., verspätet 0.2734 (27.34 %)
-- 4-6 km: 10449 Bestellungen, Ø 42.27 Min., verspätet 0.2966 (29.66 %)
-- 6+ km:   4402 Bestellungen, Ø 53.84 Min., verspätet 0.3608 (36.08 %)
-- ohne Entfernung (distance_km = NULL): 20 Bestellungen, Ø 37.3 Min., verspätet 0.3 (30.0 %); sie gehören zu keiner Entfernungsgruppe.
-- Die Lieferzeit steigt mit der Entfernung stetig (von 30.96 auf 53.84 Min., +22.88 Min.).
-- Der Anteil Verspätungen steigt dagegen nur in der Gruppe 6+ km deutlich (36.08 %); in den drei anderen Gruppen liegt er zwischen 27.34 % und 29.66 %.
-- (Результат (лише доставлені замовлення; сума 5 груп = 52694, як у 2.5 (a)):
-- 0-2 км: 10913 замовлень, сер. 30.96 хв, із запізненням 0.2895 (28.95 %)
-- 2-4 км: 26910 замовлень, сер. 35.66 хв, із запізненням 0.2734 (27.34 %)
-- 4-6 км: 10449 замовлень, сер. 42.27 хв, із запізненням 0.2966 (29.66 %)
-- 6+ км:   4402 замовлення, сер. 53.84 хв, із запізненням 0.3608 (36.08 %)
-- без відстані (distance_km = NULL): 20 замовлень, сер. 37.3 хв, із запізненням 0.3 (30.0 %); вони не належать до жодної групи відстані.
-- Час доставки стабільно зростає з відстанню (з 30.96 до 53.84 хв, +22.88 хв).
-- Частка запізнень помітно зростає лише в групі 6+ км (36.08 %); у трьох інших групах вона між 27.34 % і 29.66 %.)
   
-- ------------------------------------------------------------------
-- 2.10 (4) Frage: Wie lang ist die durchschnittliche Lieferzeit und wie hoch der Anteil verspäteter Lieferungen je Erfahrung des Kuriers (unter 60 Tage, 60-180 Tage, über 180 Tage seit hire_date)? (Schlüsselfrage 3)
-- (Питання: який середній час доставки і яка частка запізнень за досвідом кур'єра (до 60 днів, 60-180 днів, понад 180 днів від hire_date)? (ключове питання 3))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
orders_exp AS (
  SELECT
    o.*,
    DATE_DIFF(o.order_date, c.hire_date, DAY) AS days_since_hire
  FROM orders_clean AS o
  LEFT JOIN jizha_poruch_db.couriers AS c
    ON c.courier_id = o.courier_id
  WHERE o.status = 'delivered'
)
SELECT
  CASE
    WHEN days_since_hire IS NULL THEN 'no hire_date'
    WHEN days_since_hire < 0 THEN 'order before hire_date'
    WHEN days_since_hire < 60 THEN 'under 60 days'
    WHEN days_since_hire <= 180 THEN '60-180 days'
    ELSE 'over 180 days'
  END AS experience_group,
  COUNT(*) AS delivered_orders,
  ROUND(AVG(delivery_time_min), 2) AS avg_delivery_time_min,
  ROUND(AVG(is_late), 4) AS late_share
FROM orders_exp
GROUP BY experience_group
ORDER BY MIN(days_since_hire);
-- Ergebnis (nur gelieferte Bestellungen; Summe der 3 Gruppen = 52694, wie in 2.5 (a)):
-- unter 60 Tage:   5369 Bestellungen, Ø 41.59 Min., verspätet 0.4571 (45.71 %)
-- 60-180 Tage:    11421 Bestellungen, Ø 38.52 Min., verspätet 0.322 (32.20 %)
-- über 180 Tage:  35904 Bestellungen, Ø 36.59 Min., verspätet 0.2529 (25.29 %)
-- Je weniger Erfahrung, desto langsamer und unpünktlicher: Kuriere unter 60 Tage brauchen 5.0 Min. länger
-- als Kuriere über 180 Tage, und der Anteil Verspätungen ist um 20.42 Prozentpunkte höher.
-- Es gibt keine Bestellungen ohne hire_date und keine Bestellung vor dem Einstellungsdatum.
-- (Результат (лише доставлені замовлення; сума 3 груп = 52694, як у 2.5 (a)):
-- до 60 днів:      5369 замовлень, сер. 41.59 хв, із запізненням 0.4571 (45.71 %)
-- 60-180 днів:    11421 замовлення, сер. 38.52 хв, із запізненням 0.322 (32.20 %)
-- понад 180 днів: 35904 замовлення, сер. 36.59 хв, із запізненням 0.2529 (25.29 %)
-- Чим менший досвід, тим повільніше і менш пунктуально: кур'єри до 60 днів доставляють на 5.0 хв довше,
-- ніж кур'єри понад 180 днів, а частка запізнень вища на 20.42 відсоткових пункти.
-- Замовлень без hire_date і замовлень до дати найму немає.)

-- ------------------------------------------------------------------
-- 2.11 (1) Frage: Wie hoch ist die durchschnittliche Bewertung (customer_rating) bei pünktlichen und bei verspäteten Lieferungen? (Schlüsselfrage 4)
-- (Питання: яка середня оцінка (customer_rating) для замовлень вчасно і із запізненням? (ключове питання 4))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  CASE
    WHEN is_late = 0 THEN 'on time'
    WHEN is_late = 1 THEN 'late'
    ELSE 'no delivery time'
  END AS delivery_status,
  COUNT(*) AS delivered_orders,
  COUNT(customer_rating) AS rated_orders,
  ROUND(AVG(customer_rating), 2) AS avg_rating
FROM orders_clean
WHERE status = 'delivered'
GROUP BY delivery_status
ORDER BY MIN(is_late) NULLS LAST;
-- Ergebnis (nur gelieferte Bestellungen; 37470 + 15205 + 19 = 52694, wie in 2.5 (a)):
-- Pünktlich: 37470 Bestellungen, davon 16811 mit Bewertung, Ø Bewertung 4.51.
-- Verspätet: 15205 Bestellungen (28.87 % der Lieferungen mit Lieferzeit), davon 6736 mit Bewertung, Ø Bewertung 3.35.
-- Ohne Lieferzeit: 19 Bestellungen (entspricht den 19 unmöglichen Lieferzeiten aus 2.3 (3c), jetzt NULL), davon 10 mit Bewertung, Ø 4.3;
-- sie zählen weder als pünktlich noch als verspätet.
-- Verspätete Lieferungen werden im Schnitt um 1.16 Punkte schlechter bewertet (4.51 gegenüber 3.35).
-- Hinweis: Die Durchschnitte beruhen nur auf Bestellungen mit Bewertung (in beiden Gruppen rund 44 %: 44.87 % und 44.30 %).
-- (Результат (лише доставлені замовлення; 37470 + 15205 + 19 = 52694, як у 2.5 (a)):
-- Вчасно: 37470 замовлень, з них 16811 з оцінкою, сер. оцінка 4.51.
-- Із запізненням: 15205 замовлень (28.87 % доставок із часом доставки), з них 6736 з оцінкою, сер. оцінка 3.35.
-- Без часу доставки: 19 замовлень (відповідає 19 неможливим часам доставки з 2.3 (3c), тепер NULL), з них 10 з оцінкою, сер. 4.3;
-- вони не рахуються ні вчасними, ні запізнілими.
-- Запізнілі доставки в середньому оцінюють на 1.16 бала нижче (4.51 проти 3.35).
-- Примітка: середні рахуються лише по замовленнях з оцінкою (в обох групах близько 44 %: 44.87 % і 44.30 %).)

-- ------------------------------------------------------------------
-- 2.11 (2) Frage: Wie hoch ist die durchschnittliche Bewertung je Größe der Verspätung (pünktlich, bis 10 Min., 10-20 Min., über 20 Min.)? (Schlüsselfrage 4)
-- (Питання: яка середня оцінка за розміром запізнення (вчасно, до 10 хв, 10-20 хв, понад 20 хв)? (ключове питання 4))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  CASE
    WHEN delivery_time_min IS NULL OR promised_time_min IS NULL THEN 'no delivery time'
    WHEN delivery_time_min <= promised_time_min THEN 'on time'
    WHEN delivery_time_min - promised_time_min < 10 THEN 'late up to 10 min'
    WHEN delivery_time_min - promised_time_min <= 20 THEN 'late 10-20 min'
    ELSE 'late over 20 min'
  END AS lateness_group,
  COUNT(*) AS delivered_orders,
  COUNT(customer_rating) AS rated_orders,
  ROUND(AVG(customer_rating), 2) AS avg_rating
FROM orders_clean
WHERE status = 'delivered'
GROUP BY lateness_group
ORDER BY MIN(delivery_time_min - promised_time_min) NULLS LAST;
-- Ergebnis (nur gelieferte Bestellungen; 37470 + 11228 + 3456 + 521 + 19 = 52694, wie in 2.5 (a)):
-- pünktlich:        37470 Bestellungen, 16811 mit Bewertung, Ø 4.51
-- bis 10 Min. spät: 11228 Bestellungen,  5002 mit Bewertung, Ø 3.46
-- 10-20 Min. spät:   3456 Bestellungen,  1522 mit Bewertung, Ø 3.09
-- über 20 Min. spät:  521 Bestellungen,   212 mit Bewertung, Ø 2.56
-- ohne Lieferzeit:     19 Bestellungen,    10 mit Bewertung, Ø 4.3 (zählen weder als pünktlich noch als verspätet)
-- Je größer die Verspätung, desto schlechter die Bewertung. Schon eine Verspätung bis 10 Min. senkt die Bewertung um 1.05 Punkte
-- (4.51 auf 3.46); bei über 20 Min. liegt sie bei 2.56 (1.95 Punkte unter pünktlich).
-- Kontrolle: pünktlich = Zeile aus 2.11 (1); die drei Verspätungsgruppen ergeben 15205 Bestellungen und 6736 Bewertungen.
-- (Результат (лише доставлені замовлення; 37470 + 11228 + 3456 + 521 + 19 = 52694, як у 2.5 (a)):
-- вчасно:              37470 замовлень, 16811 з оцінкою, сер. 4.51
-- запізнення до 10 хв:  11228 замовлень,  5002 з оцінкою, сер. 3.46
-- запізнення 10-20 хв:   3456 замовлень,  1522 з оцінкою, сер. 3.09
-- запізнення понад 20 хв: 521 замовлення,   212 з оцінкою, сер. 2.56
-- без часу доставки:       19 замовлень,    10 з оцінкою, сер. 4.3 (не рахуються ні вчасними, ні запізнілими)
-- Чим більше запізнення, тим нижча оцінка. Навіть запізнення до 10 хв знижує оцінку на 1.05 бала
-- (з 4.51 до 3.46); при запізненні понад 20 хв оцінка 2.56 (на 1.95 бала нижче, ніж вчасно).
-- Перевірка: «вчасно» = рядок із 2.11 (1); три групи запізнення дають 15205 замовлень і 6736 оцінок.)

-- ------------------------------------------------------------------
-- 2.11 (3a) Frage: Wie hoch ist der Stornoanteil je Wetter (condition)? (Schlüsselfrage 4)
-- (Питання: яка частка скасувань за погодою (condition)? (ключове питання 4))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  COALESCE(w.condition, 'no weather data') AS weather_condition,
  COUNT(*) AS all_orders,
  COUNTIF(o.status = 'cancelled') AS cancelled_orders,
  ROUND(AVG(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END), 4) AS cancel_share
FROM orders_clean AS o
LEFT JOIN jizha_poruch_db.weather_daily AS w
  ON w.city = o.city
 AND w.date = o.order_date
GROUP BY weather_condition
ORDER BY cancel_share DESC;
-- Ergebnis (alle Bestellungen; Summe 54938 und 2244 Stornierungen, wie in 2.5 (a); gesamt 4.08 %):
-- snow:            4760 Bestellungen, 309 storniert, Stornoanteil 0.0649 (6.49 %)
-- no weather data:  163 Bestellungen,   7 storniert, Stornoanteil 0.0429 (4.29 %)
-- rain:            9384 Bestellungen, 379 storniert, Stornoanteil 0.0404 (4.04 %)
-- clear:          26155 Bestellungen, 1036 storniert, Stornoanteil 0.0396 (3.96 %)
-- cloudy:         14476 Bestellungen, 513 storniert, Stornoanteil 0.0354 (3.54 %)
-- Bei snow wird am häufigsten storniert (6.49 %), das sind 2.95 Prozentpunkte mehr als bei cloudy (3.54 %).
-- rain (4.04 %) liegt nur wenig über clear (3.96 %).
-- (Результат (усі замовлення; сума 54938 і 2244 скасувань, як у 2.5 (a); загалом 4.08 %):
-- snow:            4760 замовлень,  309 скасовано, частка скасувань 0.0649 (6.49 %)
-- no weather data:  163 замовлення,   7 скасовано, частка скасувань 0.0429 (4.29 %)
-- rain:            9384 замовлення, 379 скасовано, частка скасувань 0.0404 (4.04 %)
-- clear:          26155 замовлень, 1036 скасовано, частка скасувань 0.0396 (3.96 %)
-- cloudy:         14476 замовлень,  513 скасовано, частка скасувань 0.0354 (3.54 %)
-- За snow скасовують найчастіше (6.49 %), це на 2.95 відсоткових пункти більше, ніж за cloudy (3.54 %).
-- rain (4.04 %) лише трохи вище за clear (3.96 %).)

-- ------------------------------------------------------------------
-- 2.11 (3b) Frage: Was sind die häufigsten Stornierungsgründe (cancel_reason)? (Schlüsselfrage 4)
-- (Питання: які найчастіші причини скасування (cancel_reason)? (ключове питання 4))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  COALESCE(cancel_reason, 'no reason given') AS cancel_reason_clean,
  COUNT(*) AS cancelled_orders,
  ROUND(COUNT(*) / (SELECT COUNT(*) FROM orders_clean WHERE status = 'cancelled'), 4) AS share_of_cancellations
FROM orders_clean
WHERE status = 'cancelled'
GROUP BY cancel_reason_clean
ORDER BY cancelled_orders DESC;
-- Ergebnis (nur stornierte Bestellungen; 918 + 653 + 344 + 329 = 2244, wie in 2.11 (3a)):
-- 1. customer_changed_mind: 918 (40.91 % der Stornierungen)
-- 2. long_wait:             653 (29.10 %)
-- 3. courier_not_found:     344 (15.33 %)
-- 4. restaurant_closed:     329 (14.66 %)
-- Die zwei häufigsten Gründe, customer_changed_mind und long_wait, machen zusammen 70.01 % aller Stornierungen aus (1571 von 2244).
-- Es gibt keine stornierte Bestellung ohne Grund. Die Anzahl 344 bei courier_not_found stimmt mit den 344 Bestellungen ohne courier_id überein.
-- (Результат (лише скасовані замовлення; 918 + 653 + 344 + 329 = 2244, як у 2.11 (3a)):
-- 1. customer_changed_mind: 918 (40.91 % скасувань)
-- 2. long_wait:             653 (29.10 %)
-- 3. courier_not_found:     344 (15.33 %)
-- 4. restaurant_closed:     329 (14.66 %)
-- Дві найчастіші причини, customer_changed_mind і long_wait, разом дають 70.01 % усіх скасувань (1571 із 2244).
-- Скасованих замовлень без причини немає. Кількість 344 у courier_not_found збігається з 344 замовленнями без courier_id.)
-- ------------------------------------------------------------------
-- 2.11 (3b-2) Zusatzprüfung Frage: Gehören die 344 Bestellungen ohne courier_id zu den Stornierungen mit dem Grund courier_not_found?
-- (Додаткова перевірка. Питання: чи належать 344 замовлення без courier_id до скасувань із причиною courier_not_found?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  status,
  COALESCE(cancel_reason, '-') AS cancel_reason_clean,
  COUNT(*) AS orders,
  COUNTIF(courier_id IS NULL) AS without_courier_id
FROM orders_clean
GROUP BY status, cancel_reason_clean
ORDER BY status, orders DESC;
-- Ergebnis: Alle 344 Bestellungen ohne courier_id sind stornierte Bestellungen mit dem Grund courier_not_found (344 von 344).
-- Bei den anderen Stornierungsgründen (customer_changed_mind 918, long_wait 653, restaurant_closed 329) fehlt keine courier_id,
-- ebenso bei allen 52694 gelieferten Bestellungen (0 ohne courier_id). Kontrolle: 918 + 653 + 344 + 329 + 52694 = 54938.
-- Fazit: Die leere courier_id ist hier kein Datenfehler, sondern folgt aus dem Grund der Stornierung (kein Kurier gefunden).
-- (Результат: усі 344 замовлення без courier_id — це скасовані замовлення з причиною courier_not_found (344 із 344).
-- В інших причинах скасування (customer_changed_mind 918, long_wait 653, restaurant_closed 329) courier_id не бракує,
-- так само в усіх 52694 доставлених замовлень (0 без courier_id). Перевірка: 918 + 653 + 344 + 329 + 52694 = 54938.
-- Висновок: порожній courier_id тут не помилка даних, а наслідок причини скасування (кур'єра не знайшли).)

-- ------------------------------------------------------------------
-- 2.11 (3b-3) Zusatzprüfung Frage: Welche Werte hat employment_type in der Tabelle couriers, und wie viele Kuriere gibt es je Wert?
-- (Додаткова перевірка. Питання: які значення має employment_type у таблиці couriers і скільки кур'єрів на кожне значення?)
-- ------------------------------------------------------------------
SELECT
  COALESCE(employment_type, 'no value') AS employment_type_clean,
  COUNT(*) AS couriers,
  COUNT(DISTINCT courier_id) AS distinct_courier_ids
FROM jizha_poruch_db.couriers
GROUP BY employment_type_clean
ORDER BY couriers DESC;
-- Ergebnis: employment_type hat 2 Werte: full-time 189 Kuriere und part-time 186 Kuriere (insgesamt 375 Kuriere).
-- Es gibt keine leeren Werte und keine doppelten courier_id (couriers = distinct_courier_ids in beiden Zeilen).
-- Andere Werte (z. B. selbstständig) kommen nicht vor; die Rechtsform der Kuriere geht aus den Daten nicht hervor.
-- (Результат: employment_type має 2 значення: full-time 189 кур'єрів і part-time 186 кур'єрів (разом 375 кур'єрів).
-- Порожніх значень і дублів courier_id немає (couriers = distinct_courier_ids в обох рядках).
-- Інших значень (наприклад, самозайнятий) немає; правова форма роботи кур'єрів з даних не видно.)

-- ------------------------------------------------------------------
-- 2.12 (a) Frage: Wie viele Kunden, Bestellungen je Kunde, GMV je Kunde und Serviceeinnahmen je Kunde gibt es je Akquisekanal (acquisition_channel)? (Schlüsselfrage 5)
-- (Питання: яка кількість клієнтів, замовлень на клієнта, GMV на клієнта і доходу сервісу на клієнта за каналами залучення (acquisition_channel)? (ключове питання 5))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
dedup_customers AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY signup_date) AS rn
  FROM jizha_poruch_db.customers
),
customers_clean AS (
  SELECT
    c.*,
    CASE
      WHEN LOWER(TRIM(c.city)) IN ('kyiv', 'kiev') THEN 'Kyiv'
      WHEN LOWER(TRIM(c.city)) IN ('lviv', 'lvov') THEN 'Lviv'
      WHEN LOWER(TRIM(c.city)) IN ('odesa', 'odessa') THEN 'Odesa'
      WHEN LOWER(TRIM(c.city)) IN ('kharkiv', 'kharkov') THEN 'Kharkiv'
      WHEN LOWER(TRIM(c.city)) IN ('dnipro', 'dnepr') THEN 'Dnipro'
    END AS city_clean,
    CASE WHEN c.age < 16 OR c.age > 90 THEN NULL ELSE c.age END AS age_clean,
    COALESCE(c.gender, 'unknown') AS gender_clean
  FROM dedup_customers AS c
  WHERE c.rn = 1
)
SELECT
  c.acquisition_channel,
  COUNT(DISTINCT c.customer_id) AS customers,
  COUNT(o.order_id) AS all_orders,
  ROUND(COUNT(o.order_id) / COUNT(DISTINCT c.customer_id), 2) AS orders_per_customer,
  ROUND(SUM(CASE WHEN o.status = 'delivered' THEN o.total_uah END), 2) AS gmv_uah,
  ROUND(SUM(CASE WHEN o.status = 'delivered' THEN o.total_uah END) / COUNT(DISTINCT c.customer_id), 2) AS gmv_per_customer,
  ROUND(SUM(o.platform_revenue), 2) AS service_revenue_uah,
  ROUND(SUM(o.platform_revenue) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customers_clean AS c
LEFT JOIN orders_clean AS o
  ON o.customer_id = c.customer_id
GROUP BY c.acquisition_channel
ORDER BY revenue_per_customer DESC;
-- Ergebnis (alle Kunden aus customers_clean; Summen: 7000 Kunden, 54899 Bestellungen, GMV 31593547 UAH, Serviceeinnahmen 6687663.71 UAH, wie in 2.5 (a)):
-- Kanal       Kunden  Bestellungen/Kunde  GMV/Kunde (UAH)  Serviceeinnahmen/Kunde (UAH)
-- referral       875               13.18          7581.35                       1589.84
-- organic       2108                9.53          5470.53                       1177.69
-- google_ads    1529                7.82          4498.75                        958.2
-- instagram     1519                5.54          3206.53                        665.8
-- tiktok         969                3.0           1732.39                        348.33
-- Am meisten Serviceeinnahmen je Kunde bringt referral (1589.84 UAH), am wenigsten tiktok (348.33 UAH, nur 3.0 Bestellungen je Kunde).
-- Der Vergleich mit den Akquisekosten (CAC) folgt in 2.12 (b) und (c).
-- (Результат (усі клієнти з customers_clean; суми: 7000 клієнтів, 54899 замовлень, GMV 31593547 UAH, дохід сервісу 6687663.71 UAH, як у 2.5 (a)):
-- Канал       Клієнтів  Замовлень/клієнт  GMV/клієнт (UAH)  Дохід сервісу/клієнт (UAH)
-- referral       875             13.18           7581.35                     1589.84
-- organic       2108              9.53           5470.53                     1177.69
-- google_ads    1529              7.82           4498.75                      958.2
-- instagram     1519              5.54           3206.53                      665.8
-- tiktok         969              3.0            1732.39                      348.33
-- Найбільше доходу сервісу на клієнта дає referral (1589.84 UAH), найменше tiktok (348.33 UAH, лише 3.0 замовлення на клієнта).
-- Порівняння з витратами на залучення (CAC) буде в 2.12 (b) і (c).)

-- ------------------------------------------------------------------
-- 2.12 (b) Frage: Wie hoch ist der CAC je Akquisekanal (Ausgaben 2024-2025 / Neukunden 2024-2025 des Kanals)? (Schlüsselfrage 5)
-- (Питання: який CAC за каналами залучення (витрати 2024-2025 / нові клієнти каналу, що зареєструвалися в 2024-2025)? (ключове питання 5))
-- ------------------------------------------------------------------
WITH dedup_customers AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY signup_date) AS rn
  FROM jizha_poruch_db.customers
),
customers_clean AS (
  SELECT
    c.*,
    CASE
      WHEN LOWER(TRIM(c.city)) IN ('kyiv', 'kiev') THEN 'Kyiv'
      WHEN LOWER(TRIM(c.city)) IN ('lviv', 'lvov') THEN 'Lviv'
      WHEN LOWER(TRIM(c.city)) IN ('odesa', 'odessa') THEN 'Odesa'
      WHEN LOWER(TRIM(c.city)) IN ('kharkiv', 'kharkov') THEN 'Kharkiv'
      WHEN LOWER(TRIM(c.city)) IN ('dnipro', 'dnepr') THEN 'Dnipro'
    END AS city_clean,
    CASE WHEN c.age < 16 OR c.age > 90 THEN NULL ELSE c.age END AS age_clean,
    COALESCE(c.gender, 'unknown') AS gender_clean
  FROM dedup_customers AS c
  WHERE c.rn = 1
),
channel_spend AS (
  SELECT
    channel,
    SUM(spend_uah) AS spend_uah
  FROM jizha_poruch_db.marketing_spend
  WHERE month >= DATE '2024-01-01'
    AND month <= DATE '2025-12-01'
  GROUP BY channel
),
channel_new_customers AS (
  SELECT
    acquisition_channel AS channel,
    COUNT(*) AS new_customers
  FROM customers_clean
  WHERE signup_date >= DATE '2024-01-01'
    AND signup_date <= DATE '2025-12-31'
  GROUP BY acquisition_channel
),
cac AS (
  SELECT
    COALESCE(n.channel, s.channel) AS channel,
    COALESCE(s.spend_uah, 0) AS spend_uah,
    n.new_customers,
    ROUND(SAFE_DIVIDE(COALESCE(s.spend_uah, 0), n.new_customers), 2) AS cac_uah
  FROM channel_new_customers AS n
  FULL OUTER JOIN channel_spend AS s
    ON s.channel = n.channel
)
SELECT
  channel,
  ROUND(spend_uah, 2) AS spend_uah,
  new_customers,
  cac_uah
FROM cac
ORDER BY cac_uah DESC;
-- Ergebnis (Ausgaben 2024-2025 / Neukunden 2024-2025 je Kanal; Summe: Ausgaben 1399630 UAH, Neukunden 5901):
-- Kanal        Ausgaben (UAH)   Neukunden   CAC (UAH)
-- tiktok            335150.0         810      413.77
-- google_ads        526250.0        1306      402.95
-- instagram         464930.0        1271       365.8
-- referral           73300.0         733       100.0
-- organic                0.0        1781         0.0
-- Am teuersten ist ein Neukunde über tiktok (413.77 UAH), am günstigsten über referral (100.0 UAH).
-- organic hat keine Ausgaben (CAC = 0.0). Der Vergleich mit den Serviceeinnahmen je Kunde folgt in 2.12 (c).
-- (Результат (витрати 2024-2025 / нові клієнти 2024-2025 за каналами; разом: витрати 1399630 UAH, нових клієнтів 5901):
-- Канал        Витрати (UAH)   Нових клієнтів   CAC (UAH)
-- tiktok            335150.0              810      413.77
-- google_ads        526250.0             1306      402.95
-- instagram         464930.0             1271       365.8
-- referral           73300.0              733       100.0
-- organic                0.0             1781         0.0
-- Найдорожчий новий клієнт через tiktok (413.77 UAH), найдешевший через referral (100.0 UAH).
-- organic не має витрат (CAC = 0.0). Порівняння з доходом сервісу на клієнта буде в 2.12 (c).)

-- ------------------------------------------------------------------
-- 2.12 (c) Frage: Wie verhalten sich die Serviceeinnahmen je Kunde zum CAC je Akquisekanal, und welcher Kanal ist am wenigsten effizient? (Schlüsselfrage 5)
-- (Питання: як співвідносяться дохід сервісу на клієнта і CAC за каналами залучення і який канал найменш ефективний? (ключове питання 5))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
dedup_customers AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY signup_date) AS rn
  FROM jizha_poruch_db.customers
),
customers_clean AS (
  SELECT
    c.*,
    CASE
      WHEN LOWER(TRIM(c.city)) IN ('kyiv', 'kiev') THEN 'Kyiv'
      WHEN LOWER(TRIM(c.city)) IN ('lviv', 'lvov') THEN 'Lviv'
      WHEN LOWER(TRIM(c.city)) IN ('odesa', 'odessa') THEN 'Odesa'
      WHEN LOWER(TRIM(c.city)) IN ('kharkiv', 'kharkov') THEN 'Kharkiv'
      WHEN LOWER(TRIM(c.city)) IN ('dnipro', 'dnepr') THEN 'Dnipro'
    END AS city_clean,
    CASE WHEN c.age < 16 OR c.age > 90 THEN NULL ELSE c.age END AS age_clean,
    COALESCE(c.gender, 'unknown') AS gender_clean
  FROM dedup_customers AS c
  WHERE c.rn = 1
),
channel_metrics AS (
  SELECT
    c.acquisition_channel,
    COUNT(DISTINCT c.customer_id) AS customers,
    ROUND(COUNT(o.order_id) / COUNT(DISTINCT c.customer_id), 2) AS orders_per_customer,
    ROUND(SUM(CASE WHEN o.status = 'delivered' THEN o.total_uah END) / COUNT(DISTINCT c.customer_id), 2) AS gmv_per_customer,
    ROUND(SUM(o.platform_revenue) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
  FROM customers_clean AS c
  LEFT JOIN orders_clean AS o
    ON o.customer_id = c.customer_id
  GROUP BY c.acquisition_channel
),
channel_spend AS (
  SELECT
    channel,
    SUM(spend_uah) AS spend_uah
  FROM jizha_poruch_db.marketing_spend
  WHERE month >= DATE '2024-01-01'
    AND month <= DATE '2025-12-01'
  GROUP BY channel
),
channel_new_customers AS (
  SELECT
    acquisition_channel AS channel,
    COUNT(*) AS new_customers
  FROM customers_clean
  WHERE signup_date >= DATE '2024-01-01'
    AND signup_date <= DATE '2025-12-31'
  GROUP BY acquisition_channel
),
cac AS (
  SELECT
    COALESCE(n.channel, s.channel) AS channel,
    COALESCE(s.spend_uah, 0) AS spend_uah,
    n.new_customers,
    ROUND(SAFE_DIVIDE(COALESCE(s.spend_uah, 0), n.new_customers), 2) AS cac_uah
  FROM channel_new_customers AS n
  FULL OUTER JOIN channel_spend AS s
    ON s.channel = n.channel
)
SELECT
  m.acquisition_channel AS channel,
  m.customers,
  m.orders_per_customer,
  m.gmv_per_customer,
  m.revenue_per_customer,
  c.cac_uah,
  ROUND(m.revenue_per_customer - c.cac_uah, 2) AS revenue_minus_cac,
  ROUND(SAFE_DIVIDE(m.revenue_per_customer, c.cac_uah), 2) AS revenue_to_cac
FROM channel_metrics AS m
JOIN cac AS c
  ON c.channel = m.acquisition_channel
ORDER BY revenue_minus_cac;
-- Antwort: Die wertvollsten Kunden kommen über referral (1590.34 UAH Serviceeinnahmen pro Kunde bei CAC 100.00 UAH, Faktor 15.90), während tiktok als einziger Kanal seinen CAC nicht deckt (348.49 UAH Einnahmen bei CAC 413.77 UAH, −65.28 UAH pro Kunde) und damit der am wenigsten effektive Kanal ist.
-- (Відповідь: найцінніші клієнти приходять через referral (1590.34 грн доходу сервісу на клієнта при CAC 100.00 грн, у 15.90 раза більше), тоді як tiktok – єдиний канал, що не окупає CAC (348.49 грн доходу при CAC 413.77 грн, −65.28 грн на клієнта), і тому найменш ефективний.)
-- ------------------------------------------------------------------

-- 2.13 (a) Frage: Wie viele Bestellungen, welcher durchschnittliche subtotal_uah, welche Rabattsumme und welche Serviceeinnahmen gibt es je Promocode und ohne Promocode? (Schlüsselfrage 6)
-- (Питання: яка кількість замовлень, середній subtotal_uah, сума знижок і дохід сервісу за кожним промокодом і без промокоду? (ключове питання 6))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
)
SELECT
  COALESCE(promo_code, 'no_promo') AS promo,
  COUNT(*) AS delivered_orders,
  ROUND(AVG(subtotal_uah), 2) AS avg_subtotal_uah,
  ROUND(SUM(discount_clean), 2) AS discounts_uah,
  ROUND(SUM(platform_revenue), 2) AS service_revenue_uah,
  ROUND(SUM(platform_revenue) / COUNT(*), 2) AS revenue_per_order_uah
FROM orders_clean
WHERE status = 'delivered'
GROUP BY promo
ORDER BY delivered_orders DESC;
-- Ergebnis (nur gelieferte Bestellungen; Summe 52694, wie in 2.5 (a)):
-- Promocode    Bestellungen   Ø subtotal_uah   Rabattsumme (UAH)   Serviceeinnahmen (UAH)   je Bestellung (UAH)
-- no_promo            42205           586.23                 0.0               5920588.28                140.28
-- WELCOME20            3476           597.15            356173.0                143456.16                 41.27
-- FREEDEL              3303           593.23                 0.0                388719.44                117.69
-- FRIDAY15             2352           623.74            220039.0                123886.97                 52.67
-- SUMMER10             1358           614.93             83518.0                115680.49                 85.18
-- Bestellungen mit Promocode: 10489 von 52694 (19.91 %). Alle vier Codes haben einen höheren durchschnittlichen subtotal_uah als Bestellungen ohne Code (586.23);
-- der höchste ist FRIDAY15 (623.74 UAH).
-- Serviceeinnahmen je Bestellung: ohne Code 140.28 UAH, am niedrigsten bei WELCOME20 (41.27 UAH), danach FRIDAY15 (52.67 UAH) und SUMMER10 (85.18 UAH).
-- Bei FREEDEL ist die Rabattsumme 0.0 (kein Wert in discount_uah).
-- Kontrolle: Serviceeinnahmen 6692331.34 UAH = Summe aus 2.5 (a); die Rabattsumme 659730 UAH stimmt mit pivot_promo in Google Sheets überein.
-- (Результат (лише доставлені замовлення; сума 52694, як у 2.5 (a)):
-- Промокод     Замовлень   Сер. subtotal_uah   Сума знижок (UAH)   Дохід сервісу (UAH)   на замовлення (UAH)
-- no_promo         42205              586.23                 0.0            5920588.28                140.28
-- WELCOME20         3476              597.15            356173.0             143456.16                 41.27
-- FREEDEL           3303              593.23                 0.0             388719.44                117.69
-- FRIDAY15          2352              623.74            220039.0             123886.97                 52.67
-- SUMMER10          1358              614.93             83518.0             115680.49                 85.18
-- Замовлень із промокодом: 10489 із 52694 (19.91 %). Усі чотири коди мають вищий середній subtotal_uah, ніж замовлення без коду (586.23);
-- найвищий у FRIDAY15 (623.74 UAH).
-- Дохід сервісу на замовлення: без коду 140.28 UAH, найнижчий у WELCOME20 (41.27 UAH), далі FRIDAY15 (52.67 UAH) і SUMMER10 (85.18 UAH).
-- У FREEDEL сума знижок 0.0 (значення в discount_uah немає).
-- Перевірка: дохід сервісу 6692331.34 UAH = сума з 2.5 (a); сума знижок 659730 UAH збігається з pivot_promo у Google Sheets.)

-- ------------------------------------------------------------------
-- 2.13 (b) Frage: Welcher Anteil der Kunden, die WELCOME20 genutzt haben, hat danach mindestens eine weitere (gelieferte) Bestellung gemacht? (Schlüsselfrage 6)
-- (Питання: яка частка клієнтів, що скористалися WELCOME20, зробила після цього хоча б ще одне (доставлене) замовлення? (ключове питання 6))
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
welcome20_first AS (
  SELECT
    customer_id,
    MIN(order_datetime) AS first_welcome20_datetime
  FROM orders_clean
  WHERE status = 'delivered'
    AND promo_code = 'WELCOME20'
  GROUP BY customer_id
),
repeat_customers AS (
  SELECT DISTINCT w.customer_id
  FROM welcome20_first AS w
  JOIN orders_clean AS o
    ON o.customer_id = w.customer_id
   AND o.status = 'delivered'
   AND o.order_datetime > w.first_welcome20_datetime
)
SELECT
  (SELECT COUNT(*) FROM welcome20_first) AS welcome20_customers,
  (SELECT COUNT(*) FROM repeat_customers) AS with_later_order,
  ROUND(SAFE_DIVIDE((SELECT COUNT(*) FROM repeat_customers), (SELECT COUNT(*) FROM welcome20_first)), 4) AS share_with_later_order;
-- Ergebnis (nur gelieferte Bestellungen): 3476 Kunden haben WELCOME20 in einer gelieferten Bestellung benutzt
-- (= Anzahl der gelieferten WELCOME20-Bestellungen in 2.13 (a); jeder Kunde hat den Code einmal benutzt).
-- Davon haben 2474 danach mindestens eine weitere gelieferte Bestellung gemacht: 71.17 %; 1002 (28.83 %) nicht.
-- Bezugspunkt: erste gelieferte Bestellung mit WELCOME20; als weitere Bestellung zählt jede spätere gelieferte Bestellung
-- (mit oder ohne Code); stornierte Bestellungen zählen nicht.
-- Antwort: 71.17 % der Kunden, die WELCOME20 benutzt haben, bestellen mindestens ein weiteres Mal.
-- (Результат (лише доставлені замовлення): 3476 клієнтів скористалися WELCOME20 у доставленому замовленні
-- (= кількість доставлених замовлень WELCOME20 у 2.13 (a); кожен клієнт використав код один раз).
-- З них 2474 зробили після цього хоча б ще одне доставлене замовлення: 71.17 %; 1002 (28.83 %) не зробили.
-- Точка відліку: перше доставлене замовлення з WELCOME20; наступним вважається будь-яке пізніше доставлене замовлення
-- (з кодом чи без); скасовані замовлення не враховуються.
-- Відповідь: 71.17 % клієнтів, які скористалися WELCOME20, роблять щонайменше ще одне замовлення.)

-- ------------------------------------------------------------------
-- 2.14 (a) Frage: Wie viele Sitzungen, welche Konversionsrate, welcher durchschnittliche Bon und welche Median-Checkout-Zeit hat jede Testgruppe (control / treatment)? Sind die Gruppen ähnlich groß? (Schlüsselfrage 7)
-- (Питання: яка кількість сесій, конверсія, середній чек і медіана часу на checkout у кожній групі (control / treatment)? Чи приблизно однакові за розміром групи? (ключове питання 7))
-- ------------------------------------------------------------------
WITH group_median AS (
  SELECT DISTINCT
    test_group,
    PERCENTILE_CONT(checkout_time_sec, 0.5) OVER (PARTITION BY test_group) AS median_checkout_sec
  FROM jizha_poruch_db.ab_test_sessions
  WHERE checkout_time_sec IS NOT NULL
),
group_stats AS (
  SELECT
    test_group,
    COUNT(*) AS sessions,
    COUNTIF(converted = 1) AS converted_sessions,
    ROUND(AVG(CASE WHEN converted = 1 THEN 1 ELSE 0 END), 4) AS conversion,
    ROUND(AVG(CASE WHEN converted = 1 THEN order_value_uah END), 2) AS avg_check_uah
  FROM jizha_poruch_db.ab_test_sessions
  GROUP BY test_group
)
SELECT
  s.test_group,
  s.sessions,
  s.converted_sessions,
  s.conversion,
  s.avg_check_uah,
  m.median_checkout_sec
FROM group_stats AS s
JOIN group_median AS m
  ON m.test_group = s.test_group
ORDER BY s.test_group;
-- Ergebnis (alle 32000 Sitzungen = 15802 + 16198):
-- Gruppe      Sitzungen  Konversionen  Konversionsrate  Ø Bon (UAH)  Median Checkout-Zeit (Sek.)
-- control         15802          1770            0.112       576.77                         83.0
-- treatment       16198          2012           0.1242       569.33                         70.0
-- Gruppengröße: control 49.38 %, treatment 50.62 % der Sitzungen (Unterschied 396 Sitzungen); die Gruppen sind ungefähr gleich groß.
-- treatment hat die höhere Konversionsrate: 12.42 % gegenüber 11.20 % (+1.22 Prozentpunkte, relativ +10.89 %).
-- Der durchschnittliche Bon ist in treatment um 7.44 UAH niedriger (569.33 gegenüber 576.77; -1.29 %),
-- der Median der Checkout-Zeit um 13.0 Sek. kürzer (70.0 gegenüber 83.0).
-- Ob diese Unterschiede statistisch signifikant sind, wird in Python geprüft (Aufgaben 4.5-4.7).
-- (Результат (усі 32000 сесій = 15802 + 16198):
-- Група       Сесій  Конверсій  Конверсія  Сер. чек (UAH)  Медіана часу на checkout (с)
-- control     15802       1770      0.112          576.77                          83.0
-- treatment   16198       2012     0.1242          569.33                          70.0
-- Розмір груп: control 49.38 %, treatment 50.62 % сесій (різниця 396 сесій); групи приблизно однакові за розміром.
-- treatment має вищу конверсію: 12.42 % проти 11.20 % (+1.22 відсоткових пункти, відносно +10.89 %).
-- Середній чек у treatment нижчий на 7.44 UAH (569.33 проти 576.77; -1.29 %),
-- медіана часу на checkout коротша на 13.0 с (70.0 проти 83.0).
-- Чи статистично значущі ці відмінності, перевіримо в Python (завдання 4.5-4.7).)

-- ------------------------------------------------------------------
-- 2.14 (b) Frage: Dieselben Kennzahlen je Betriebssystem (device_os) und Testgruppe; wie groß sind die Gruppen innerhalb jedes Betriebssystems? (Schlüsselfrage 7)
-- (Питання: ті самі показники в розрізі device_os і групи тесту; які розміри груп усередині кожної ОС? (ключове питання 7))
-- ------------------------------------------------------------------
WITH os_median AS (
  SELECT DISTINCT
    device_os,
    test_group,
    PERCENTILE_CONT(checkout_time_sec, 0.5) OVER (PARTITION BY device_os, test_group) AS median_checkout_sec
  FROM jizha_poruch_db.ab_test_sessions
  WHERE checkout_time_sec IS NOT NULL
),
os_stats AS (
  SELECT
    device_os,
    test_group,
    COUNT(*) AS sessions,
    COUNTIF(converted = 1) AS converted_sessions,
    ROUND(AVG(CASE WHEN converted = 1 THEN 1 ELSE 0 END), 4) AS conversion,
    ROUND(AVG(CASE WHEN converted = 1 THEN order_value_uah END), 2) AS avg_check_uah
  FROM jizha_poruch_db.ab_test_sessions
  GROUP BY device_os, test_group
)
SELECT
  s.device_os,
  s.test_group,
  s.sessions,
  s.converted_sessions,
  s.conversion,
  s.avg_check_uah,
  m.median_checkout_sec
FROM os_stats AS s
JOIN os_median AS m
  ON m.device_os = s.device_os
 AND m.test_group = s.test_group
ORDER BY s.device_os, s.test_group;
-- Ergebnis (alle 32000 Sitzungen; Summen je Gruppe wie in 2.14 (a): control 15802, treatment 16198):
-- OS       Gruppe      Sitzungen  Konversionen  Konversionsrate  Ø Bon (UAH)  Median Checkout-Zeit (Sek.)
-- Android  control          7042           817           0.116       578.27                         83.0
-- Android  treatment        7267           877          0.1207       576.06                         70.0
-- Web      control          2138           195          0.0912       547.43                         83.5
-- Web      treatment        2195           228          0.1039       553.41                         70.0
-- iOS      control          6622           758          0.1145       582.69                         83.0
-- iOS      treatment        6736           907          0.1346       566.82                         70.0
-- Gruppengröße: In jedem Betriebssystem sind die Gruppen ungefähr gleich groß (control 49.21 % bis 49.57 % der Sitzungen).
-- Die Konversionsrate ist in treatment bei allen drei Betriebssystemen höher: Android +0.47, Web +1.27, iOS +2.01 Prozentpunkte
-- (der größte Anstieg bei iOS, der kleinste bei Android).
-- Der durchschnittliche Bon ist in treatment bei Android (-2.21 UAH) und iOS (-15.87 UAH) niedriger, bei Web höher (+5.98 UAH).
-- Der Median der Checkout-Zeit liegt in treatment überall bei 70.0 Sek., in control bei 83.0 Sek. (Web: 83.5 Sek.).
-- Ob die Unterschiede je Betriebssystem statistisch signifikant sind, wird in Python geprüft (Aufgabe 4.8).
-- (Результат (усі 32000 сесій; суми по групах як у 2.14 (a): control 15802, treatment 16198):
-- ОС       Група       Сесій  Конверсій  Конверсія  Сер. чек (UAH)  Медіана часу на checkout (с)
-- Android  control      7042        817      0.116          578.27                          83.0
-- Android  treatment    7267        877     0.1207          576.06                          70.0
-- Web      control      2138        195     0.0912          547.43                          83.5
-- Web      treatment    2195        228     0.1039          553.41                          70.0
-- iOS      control      6622        758     0.1145          582.69                          83.0
-- iOS      treatment    6736        907     0.1346          566.82                          70.0
-- Розмір груп: у кожній ОС групи приблизно однакові за розміром (control 49.21 % - 49.57 % сесій).
-- Конверсія в treatment вища в усіх трьох ОС: Android +0.47, Web +1.27, iOS +2.01 відсоткових пункти
-- (найбільше зростання в iOS, найменше в Android).
-- Середній чек у treatment нижчий в Android (-2.21 UAH) і iOS (-15.87 UAH), вищий у Web (+5.98 UAH).
-- Медіана часу на checkout у treatment скрізь 70.0 с, у control 83.0 с (Web: 83.5 с).
-- Чи статистично значущі відмінності за ОС, перевіримо в Python (завдання 4.8).)   

-- ------------------------------------------------------------------
-- 2.15 Frage: Wie unterscheiden sich der durchschnittliche Bon und der Anteil der Promocodes in der ersten Bestellung eines Kunden und in den folgenden Bestellungen?
-- (Питання: чим відрізняються середній чек і частка промокодів у першому замовленні клієнта та в наступних?)
-- Festlegung (nach Rücksprache mit der Lehrerin): Alle Bestellungen werden nummeriert, die stornierten werden separat ausgewiesen; Bon und Promo-Anteil nur für gelieferte Bestellungen.
-- (Рішення (за порадою викладачки): нумеруються всі замовлення, скасовані показано окремо; чек і частка промокодів — лише для доставлених.)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
numbered AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_datetime) AS order_number
  FROM orders_clean
)
SELECT
  CASE WHEN order_number = 1 THEN 'first order' ELSE 'next orders' END AS order_group,
  COUNT(*) AS all_orders,
  COUNTIF(status = 'cancelled') AS cancelled_orders,
  COUNTIF(status = 'delivered') AS delivered_orders,
  ROUND(AVG(CASE WHEN status = 'delivered' THEN total_uah END), 2) AS avg_check_uah,
  ROUND(AVG(CASE WHEN status = 'delivered'
                 THEN IF(promo_code IS NOT NULL, 1, 0) END), 4) AS promo_share
FROM numbered
GROUP BY order_group
ORDER BY MIN(order_number);
-- Ergebnis: Erste Bestellung: 6292 Bestellungen (260 storniert, 6032 geliefert), Ø-Bon 558.29 UAH, Promo-Anteil 63.21%.
-- (Результат: перше замовлення: 6292 замовлення (260 скасовано, 6032 доставлено), середній чек 558.29 грн, частка промокодів 63.21%.)
-- Folgende Bestellungen: 48646 Bestellungen (1984 storniert, 46662 geliefert), Ø-Bon 605.35 UAH, Promo-Anteil 14.31%.
-- (Наступні замовлення: 48646 замовлень (1984 скасовано, 46662 доставлено), середній чек 605.35 грн, частка промокодів 14.31%.)
-- Kontrolle: 54938 Bestellungen, 2244 storniert, 52694 geliefert – stimmt mit orders_clean überein.
-- (Контроль: 54938 замовлень, 2244 скасовано, 52694 доставлено – збігається з orders_clean.)
-- Fazit: Der Bon ist bei Folgebestellungen um 47.06 UAH (+8.43%) höher, der Promo-Anteil sinkt von 63.21% auf 14.31% (WELCOME20 gilt nur für die erste Bestellung). Der Stornoanteil ist fast gleich (4.13% vs. 4.08%).
-- (Висновок: у наступних замовленнях чек вищий на 47.06 грн (+8.43%), частка промокодів падає з 63.21% до 14.31% (WELCOME20 діє лише на перше замовлення). Частка скасувань майже однакова (4.13% проти 4.08%).)

-- ------------------------------------------------------------------
-- 2.16 Frage: Welche 3 Restaurants haben in jeder Stadt im Jahr 2025 den höchsten GMV?
-- (Питання: які 3 ресторани мають найбільший GMV у кожному місті за 2025 рік?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
restaurant_gmv AS (
  SELECT
    o.city,
    o.restaurant_id,
    r.restaurant_name,
    r.cuisine,
    COUNT(*) AS delivered_orders,
    SUM(o.total_uah) AS gmv_uah
  FROM orders_clean AS o
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = o.restaurant_id
  WHERE o.status = 'delivered'
    AND EXTRACT(YEAR FROM o.order_date) = 2025
  GROUP BY o.city, o.restaurant_id, r.restaurant_name, r.cuisine
),
ranked AS (
  SELECT
    *,
    RANK() OVER (PARTITION BY city ORDER BY gmv_uah DESC) AS rnk
  FROM restaurant_gmv
)
SELECT
  city,
  rnk,
  restaurant_id,
  restaurant_name,
  cuisine,
  delivered_orders,
  ROUND(gmv_uah, 2) AS gmv_uah
FROM ranked
WHERE rnk <= 3
ORDER BY city, rnk;
-- Ergebnis: 15 Zeilen (5 Städte × 3 Restaurants), keine gleichen Ränge.
-- (Результат: 15 рядків (5 міст × 3 ресторани), однакових рангів немає.)
-- Platz 1 pro Stadt (GMV 2025): Dnipro – Little Maki (Sushi) 426252 UAH; Kharkiv – Happy Maki (Sushi) 256745 UAH; Kyiv – Big Patty (Burgers) 424583 UAH; Lviv – Fresh Patty (Burgers) 277945 UAH; Odesa – Lucky Pizzeria (Pizza) 262171 UAH.
-- (1 місце в кожному місті (GMV 2025): Дніпро – Little Maki (Sushi) 426252 грн; Харків – Happy Maki (Sushi) 256745 грн; Київ – Big Patty (Burgers) 424583 грн; Львів – Fresh Patty (Burgers) 277945 грн; Одеса – Lucky Pizzeria (Pizza) 262171 грн.)
-- Unter den 15 Top-Plätzen: Sushi 5, Pizza 4, Burgers 2, Healthy, Asian, Ukrainian und Desserts je 1.
-- (Серед 15 топ-місць: Sushi 5, Pizza 4, Burgers 2, Healthy, Asian, Ukrainian і Desserts по 1.)
-- Fazit: Ein hoher Bon kann weniger Bestellungen ausgleichen – in Kharkiv liegt Happy Maki (330 Bestellungen, Ø 778.02 UAH) vor Golden Pizza (475 Bestellungen, Ø 509.08 UAH).
-- (Висновок: високий чек може компенсувати меншу кількість замовлень – у Харкові Happy Maki (330 замовлень, середній чек 778.02 грн) випереджає Golden Pizza (475 замовлень, середній чек 509.08 грн).)

-- ------------------------------------------------------------------
-- 2.17 Frage: Wie verändert sich der monatliche GMV gegenüber dem Vormonat und gegenüber demselben Monat des Vorjahres (in %)?
-- (Питання: як змінюється місячний GMV порівняно з попереднім місяцем і з тим самим місяцем минулого року (у %)?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
monthly_gmv AS (
  SELECT
    DATE_TRUNC(order_date, MONTH) AS month,
    SUM(total_uah) AS gmv_uah
  FROM orders_clean
  WHERE status = 'delivered'
  GROUP BY month
),
with_lag AS (
  SELECT
    month,
    gmv_uah,
    LAG(gmv_uah) OVER (ORDER BY month) AS gmv_prev_month,
    LAG(gmv_uah, 12) OVER (ORDER BY month) AS gmv_prev_year
  FROM monthly_gmv
)
SELECT
  month,
  ROUND(gmv_uah, 2) AS gmv_uah,
  ROUND(gmv_prev_month, 2) AS gmv_prev_month,
  ROUND(SAFE_DIVIDE(gmv_uah - gmv_prev_month, gmv_prev_month) * 100, 2) AS mom_change_pct,
  ROUND(gmv_prev_year, 2) AS gmv_prev_year,
  ROUND(SAFE_DIVIDE(gmv_uah - gmv_prev_year, gmv_prev_year) * 100, 2) AS yoy_change_pct
FROM with_lag
ORDER BY month;
-- Ergebnis: 24 Monate (01.2024–12.2025), Summe GMV 31614673 UAH (2024: 12121478, 2025: 19493195) – stimmt mit 2.5 überein.
-- (Результат: 24 місяці (01.2024–12.2025), сума GMV 31614673 грн (2024: 12121478, 2025: 19493195) – збігається з 2.5.)
-- Vormonat (MoM): stärkstes Wachstum 10.2024 +22.42%, stärkster Rückgang 04.2025 −11.21%; 7 Monate mit Rückgang (06–07.2024; 01, 02, 04, 06, 07.2025).
-- (До попереднього місяця (MoM): найбільше зростання 10.2024 +22.42%, найбільше падіння 04.2025 −11.21%; 7 місяців зі спадом (06–07.2024; 01, 02, 04, 06, 07.2025).)
-- Vorjahresmonat (YoY): alle 12 Monate 2025 wachsen, das Wachstum verlangsamt sich von +124.5% (01.2025) auf +42.5% (12.2025).
-- (До того самого місяця минулого року (YoY): усі 12 місяців 2025 зростають, зростання сповільнюється з +124.5% (01.2025) до +42.5% (12.2025).)
-- Fazit: Saisonalität – Sommerdelle (Juni–Juli), Wachstum von August bis Dezember; das YoY-Wachstum sinkt, weil die Vergleichsbasis Ende 2024 schon hoch war.
-- (Висновок: сезонність – літній спад (червень–липень), зростання з серпня до грудня; зростання YoY сповільнюється, бо база порівняння наприкінці 2024 вже була високою.)

-- ------------------------------------------------------------------
-- 2.18 (1) Frage: Wie entwickelt sich der kumulierte GMV seit Jahresbeginn?
-- (Питання: як накопичується GMV з початку року?)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
monthly_gmv AS (
  SELECT
    DATE_TRUNC(order_date, MONTH) AS month,
    SUM(total_uah) AS gmv_uah
  FROM orders_clean
  WHERE status = 'delivered'
  GROUP BY month
)
SELECT
  EXTRACT(YEAR FROM month) AS year,
  month,
  ROUND(gmv_uah, 2) AS gmv_uah,
  ROUND(SUM(gmv_uah) OVER (PARTITION BY EXTRACT(YEAR FROM month) ORDER BY month), 2) AS gmv_ytd_uah
FROM monthly_gmv
ORDER BY month;
-- Festlegung: kumulierter GMV auf Monatsebene (24 Zeilen, wie in 2.17), Neustart in jedem Jahr.
-- (Рішення: накопичений GMV на рівні місяців (24 рядки, як у 2.17), з початку кожного року заново.)
-- Ergebnis: Dezember 2024 – 12121478 UAH, Dezember 2025 – 19493195 UAH (= Jahres-GMV aus 2.5).
-- (Результат: грудень 2024 – 12121478 грн, грудень 2025 – 19493195 грн (= річний GMV з 2.5).)
-- Erstes Halbjahr: 2024 – 4955615 UAH (40.88% des Jahres), 2025 – 8921503 UAH (45.77%).
-- (Перше півріччя: 2024 – 4955615 грн (40.88% року), 2025 – 8921503 грн (45.77%).)
-- Fazit: Die zweite Jahreshälfte ist stärker; 2025 übertrifft den gesamten GMV 2024 bereits im September (13253184 UAH).
-- (Висновок: друге півріччя сильніше; у 2025 році GMV уже у вересні перевищив весь GMV 2024 року (13253184 грн).)

-- ------------------------------------------------------------------
-- ------------------------------------------------------------------
-- 2.18 (2) Frage: Wie viele Restaurants erzielen 80% des GMV (Pareto-Regel)?
-- (Питання: скільки ресторанів дають 80% GMV (правило Парето)?)
-- Festlegung: gesamter Zeitraum 2024–2025, nur gelieferte Bestellungen.
-- (Рішення: увесь період 2024–2025, лише доставлені замовлення.)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
restaurant_gmv AS (
  SELECT
    restaurant_id,
    SUM(total_uah) AS gmv_uah
  FROM orders_clean
  WHERE status = 'delivered'
  GROUP BY restaurant_id
),
pareto AS (
  SELECT
    restaurant_id,
    gmv_uah,
    SUM(gmv_uah) OVER (ORDER BY gmv_uah DESC, restaurant_id
                       ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
      / SUM(gmv_uah) OVER () AS cum_share
  FROM restaurant_gmv
)
SELECT
  COUNT(*) AS restaurants_total,
  COUNTIF(cum_share - gmv_uah / (SELECT SUM(gmv_uah) FROM restaurant_gmv) < 0.8) AS restaurants_for_80pct,
  ROUND(COUNTIF(cum_share - gmv_uah / (SELECT SUM(gmv_uah) FROM restaurant_gmv) < 0.8) / COUNT(*), 4) AS share_of_restaurants,
  ROUND(SUM(gmv_uah), 2) AS gmv_total_uah
FROM pareto;
-- Ergebnis: 186 Restaurants mit gelieferten Bestellungen, GMV gesamt 31614673 UAH.
-- (Результат: 186 ресторанів із доставленими замовленнями, загальний GMV 31614673 грн.)
-- 103 Restaurants (55.38%) erzielen 80% des GMV.
-- (103 ресторани (55.38%) дають 80% GMV.)
-- Fazit: Die klassische 80/20-Regel gilt hier nicht – der Umsatz ist relativ gleichmäßig verteilt, die Plattform hängt nicht von wenigen Restaurants ab.
-- (Висновок: класичне правило 80/20 тут не виконується – оборот розподілений досить рівномірно, платформа не залежить від кількох ресторанів.)

-- ------------------------------------------------------------------
-- 2.19 Frage: Wie viele Tage vergehen im Durchschnitt zwischen zwei Bestellungen eines Kunden – nach Akquisitionskanal und nach loyalty_member (1 / 0)?
-- (Питання: скільки днів у середньому минає між двома замовленнями клієнта – за каналами залучення та за loyalty_member (1 / 0)?)
-- Festlegung: alle Bestellungen (auch stornierte), wie in 2.15; Tage = Differenz der Bestelldaten.
-- (Рішення: усі замовлення (зокрема скасовані), як у 2.15; дні = різниця дат замовлень.)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
dedup_customers AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY signup_date) AS rn
  FROM jizha_poruch_db.customers
),
customers_clean AS (
  SELECT
    c.*,
    CASE
      WHEN LOWER(TRIM(c.city)) IN ('kyiv', 'kiev') THEN 'Kyiv'
      WHEN LOWER(TRIM(c.city)) IN ('lviv', 'lvov') THEN 'Lviv'
      WHEN LOWER(TRIM(c.city)) IN ('odesa', 'odessa') THEN 'Odesa'
      WHEN LOWER(TRIM(c.city)) IN ('kharkiv', 'kharkov') THEN 'Kharkiv'
      WHEN LOWER(TRIM(c.city)) IN ('dnipro', 'dnepr') THEN 'Dnipro'
    END AS city_clean,
    CASE WHEN c.age < 16 OR c.age > 90 THEN NULL ELSE c.age END AS age_clean,
    COALESCE(c.gender, 'unknown') AS gender_clean
  FROM dedup_customers AS c
  WHERE c.rn = 1
),
with_next AS (
  SELECT
    o.customer_id,
    o.order_date,
    LEAD(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_datetime) AS next_order_date,
    c.acquisition_channel,
    c.loyalty_member
  FROM orders_clean AS o
  JOIN customers_clean AS c
    ON c.customer_id = o.customer_id
),
gaps AS (
  SELECT
    *,
    DATE_DIFF(next_order_date, order_date, DAY) AS days_to_next
  FROM with_next
  WHERE next_order_date IS NOT NULL
)
SELECT
  'channel' AS dimension,
  acquisition_channel AS segment,
  COUNT(DISTINCT customer_id) AS customers,
  COUNT(*) AS order_pairs,
  ROUND(AVG(days_to_next), 2) AS avg_days_between_orders
FROM gaps
GROUP BY acquisition_channel
UNION ALL
SELECT
  'loyalty_member' AS dimension,
  CAST(loyalty_member AS STRING) AS segment,
  COUNT(DISTINCT customer_id) AS customers,
  COUNT(*) AS order_pairs,
  ROUND(AVG(days_to_next), 2) AS avg_days_between_orders
FROM gaps
GROUP BY loyalty_member
ORDER BY dimension, avg_days_between_orders;
-- Ergebnis: 48646 Bestellpaare von 4563 Kunden mit mindestens 2 Bestellungen (Kontrolle: 54938 − 6292 = 48646, wie in 2.15).
-- (Результат: 48646 пар замовлень від 4563 клієнтів із щонайменше 2 замовленнями (контроль: 54938 − 6292 = 48646, як у 2.15).)
-- Ø Tage bis zur nächsten Bestellung nach Kanal: referral 16.28, organic 19.45, google_ads 19.87, instagram 23.02, tiktok 27.21.
-- (Середня кількість днів до наступного замовлення за каналом: referral 16.28, organic 19.45, google_ads 19.87, instagram 23.02, tiktok 27.21.)
-- Nach loyalty_member: 1 – 17.0 Tage, 0 – 20.77 Tage.
-- (За loyalty_member: 1 – 17.0 дня, 0 – 20.77 дня.)
-- Fazit: Referral-Kunden bestellen am häufigsten, TikTok-Kunden am seltensten (wie in 2.12). Loyalty-Mitglieder bestellen 3.77 Tage früher – das ist ein Zusammenhang, kein Beweis für die Wirkung des Programms.
-- (Висновок: клієнти з referral замовляють найчастіше, з tiktok – найрідше (як у 2.12). Учасники програми лояльності замовляють на 3.77 дня раніше – це зв'язок, а не доказ впливу програми.)


-- ------------------------------------------------------------------
-- KF 1 Frage: Wie haben sich Bestellungen, Umsatz (GMV) und durchschnittlicher Bon 2024–2025 entwickelt? Gibt es Saisonalität?
-- (КП 1 Питання: як змінювалися замовлення, оборот (GMV) і середній чек у 2024–2025 роках? Чи є сезонність?)
-- Festlegung: gleiche Tabelle wie Google Sheets 1.9 (pivot): gelieferte Bestellungen pro Monat.
-- (Рішення: та сама таблиця, що в Google Sheets 1.9 (pivot): доставлені замовлення по місяцях.)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
monthly AS (
  SELECT
    DATE_TRUNC(order_date, MONTH) AS month,
    COUNTIF(status = 'delivered') AS delivered_orders,
    SUM(CASE WHEN status = 'delivered' THEN total_uah END) AS gmv_uah,
    SUM(platform_revenue) AS service_revenue_uah,
    COUNTIF(status = 'cancelled') / COUNT(*) AS cancel_share
  FROM orders_clean
  GROUP BY month
)
SELECT
  FORMAT_DATE('%Y-%m', month) AS month,
  delivered_orders,
  ROUND(gmv_uah, 2) AS gmv_uah,
  ROUND(gmv_uah / delivered_orders, 2) AS avg_check_uah,
  ROUND(service_revenue_uah, 2) AS service_revenue_uah,
  ROUND(cancel_share, 4) AS cancel_share,
  ROUND(SAFE_DIVIDE(gmv_uah - LAG(gmv_uah, 12) OVER (ORDER BY month),
                    LAG(gmv_uah, 12) OVER (ORDER BY month)) * 100, 2) AS gmv_yoy_pct
FROM monthly
ORDER BY month;
-- Antwort: Die gelieferten Bestellungen stiegen von 20187 (2024) auf 32507 (2025, +61.0%), der Umsatz (GMV) von 12121478 auf 19493195 UAH (+60.8%), der durchschnittliche Bon blieb bei rund 600 UAH; Saisonalität: Höhepunkt jeweils im Dezember (2740 und 3884 Bestellungen), Sommerdelle im Juni/Juli (Minimum 2025: 2183 im Juli).
-- (Відповідь: доставлені замовлення зросли з 20187 (2024) до 32507 (2025, +61.0%), оборот (GMV) – з 12121478 до 19493195 грн (+60.8%), середній чек лишився близько 600 грн; сезонність: пік щоразу у грудні (2740 і 3884 замовлення), літній спад у червні/липні (мінімум 2025: 2183 у липні).)
-- ------------------------------------------------------------------

-- ------------------------------------------------------------------
-- KF 2 Frage: Welche Städte, Küchen und Restaurants bringen dem Service die höchsten Serviceeinnahmen (2024, 2025 und 2024–2025)?
-- (КП 2 Питання: які міста, кухні та ресторани приносять сервісу найбільший дохід (2024, 2025 і 2024–2025)?)
-- Festlegung: Serviceeinnahmen (nicht GMV), nur gelieferte Bestellungen; je Zeitraum und Dimension unabhängig die Top 3 (Restaurants landesweit).
-- (Рішення: дохід сервісу (не GMV), лише доставлені замовлення; у кожному періоді та розрізі незалежно топ-3 (ресторани – по всій Україні).)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
base AS (
  SELECT
    CAST(EXTRACT(YEAR FROM o.order_date) AS STRING) AS period,
    o.city,
    r.cuisine,
    o.restaurant_id,
    r.restaurant_name,
    o.total_uah,
    o.platform_revenue
  FROM orders_clean AS o
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = o.restaurant_id
  WHERE o.status = 'delivered'
),
base_periods AS (
  SELECT * FROM base
  UNION ALL
  SELECT '2024-2025' AS period, city, cuisine, restaurant_id, restaurant_name, total_uah, platform_revenue
  FROM base
),
total AS (
  SELECT period, SUM(platform_revenue) AS revenue_total
  FROM base_periods
  GROUP BY period
),
by_city AS (
  SELECT
    period,
    '1 city' AS dimension,
    city AS segment,
    COUNT(*) AS delivered_orders,
    SUM(platform_revenue) AS service_revenue_uah,
    AVG(total_uah) AS avg_check_uah,
    RANK() OVER (PARTITION BY period ORDER BY SUM(platform_revenue) DESC) AS rnk
  FROM base_periods
  GROUP BY period, city
),
by_cuisine AS (
  SELECT
    period,
    '2 cuisine' AS dimension,
    cuisine AS segment,
    COUNT(*) AS delivered_orders,
    SUM(platform_revenue) AS service_revenue_uah,
    AVG(total_uah) AS avg_check_uah,
    RANK() OVER (PARTITION BY period ORDER BY SUM(platform_revenue) DESC) AS rnk
  FROM base_periods
  GROUP BY period, cuisine
),
by_restaurant AS (
  SELECT
    period,
    '3 restaurant' AS dimension,
    CONCAT(restaurant_name, ' (', cuisine, ', ', city, ')') AS segment,
    COUNT(*) AS delivered_orders,
    SUM(platform_revenue) AS service_revenue_uah,
    AVG(total_uah) AS avg_check_uah,
    RANK() OVER (PARTITION BY period ORDER BY SUM(platform_revenue) DESC) AS rnk
  FROM base_periods
  GROUP BY period, restaurant_id, restaurant_name, cuisine, city
),
all_parts AS (
  SELECT * FROM by_city
  UNION ALL
  SELECT * FROM by_cuisine
  UNION ALL
  SELECT * FROM by_restaurant
)
SELECT
  a.dimension,
  a.period,
  a.rnk,
  a.segment,
  a.delivered_orders,
  ROUND(a.service_revenue_uah, 2) AS service_revenue_uah,
  ROUND(a.service_revenue_uah / t.revenue_total, 4) AS revenue_share,
  ROUND(a.avg_check_uah, 2) AS avg_check_uah
FROM all_parts AS a
JOIN total AS t
  ON t.period = a.period
WHERE a.rnk <= 3
ORDER BY a.dimension, a.period, a.rnk;
-- Antwort: Kyiv bringt dem Service in allen Zeiträumen die meisten Einnahmen (2025: 1712378.46 UAH, 41.48%), vor Lviv und Odesa; bei den Küchen führte 2024 und im Gesamtzeitraum Pizza (1504098.59 UAH), 2025 knapp Sushi (928154.86 vs. 925512.46 UAH); das stärkste Restaurant ist in allen Zeiträumen Big Patty (Kyiv, Burgers), 2025 mit 100685.66 UAH (+61.93% zu 2024).
-- (Відповідь: Київ у всіх періодах приносить сервісу найбільше доходу (2025: 1712378.46 грн, 41.48%), далі Львів і Одеса; серед кухонь у 2024 році та за весь період лідирувала Pizza (1504098.59 грн), у 2025 році – з мінімальним відривом Sushi (928154.86 проти 925512.46 грн); найсильніший ресторан у всіх періодах – Big Patty (Київ, Burgers), у 2025 році 100685.66 грн (+61.93% до 2024).)

-- ------------------------------------------------------------------
-- KF 3 Frage: Was beeinflusst die Lieferzeit und den Anteil verspäteter Lieferungen: Entfernung, Wetter, Stunde, Fahrzeugtyp des Kuriers?
-- (КП 3 Питання: що впливає на час доставки і частку запізнень: відстань, погода, година, транспорт кур'єра?)
-- Festlegung: nur gelieferte Bestellungen, Zeitraum 2024–2025 (wie 2.10, Tableau und Python); jeder Faktor separat.
-- (Рішення: лише доставлені замовлення, період 2024–2025 (як 2.10, Tableau і Python); кожен фактор окремо.)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
base AS (
  SELECT
    o.delivery_time_min,
    o.is_late,
    o.distance_km,
    MIN(o.distance_km) OVER () AS dummy,
    CASE
      WHEN o.distance_km IS NULL THEN 'no distance'
      WHEN o.distance_km < 2 THEN '0-2 km'
      WHEN o.distance_km < 4 THEN '2-4 km'
      WHEN o.distance_km < 6 THEN '4-6 km'
      ELSE '6+ km'
    END AS distance_group,
    COALESCE(w.condition, 'no weather data') AS weather_condition,
    EXTRACT(HOUR FROM o.order_datetime) AS order_hour,
    COALESCE(c.vehicle_type, 'no vehicle type') AS vehicle_type
  FROM orders_clean AS o
  LEFT JOIN jizha_poruch_db.weather_daily AS w
    ON w.city = o.city
   AND w.date = o.order_date
  LEFT JOIN jizha_poruch_db.couriers AS c
    ON c.courier_id = o.courier_id
  WHERE o.status = 'delivered'
),
all_factors AS (
  SELECT '1 distance' AS factor, distance_group AS segment, MIN(distance_km) AS sort_key,
         COUNT(*) AS delivered_orders, AVG(delivery_time_min) AS avg_time, AVG(is_late) AS late_share
  FROM base GROUP BY distance_group
  UNION ALL
  SELECT '2 weather', weather_condition, NULL,
         COUNT(*), AVG(delivery_time_min), AVG(is_late)
  FROM base GROUP BY weather_condition
  UNION ALL
  SELECT '3 hour', CAST(order_hour AS STRING), order_hour,
         COUNT(*), AVG(delivery_time_min), AVG(is_late)
  FROM base GROUP BY order_hour
  UNION ALL
  SELECT '4 vehicle', vehicle_type, NULL,
         COUNT(*), AVG(delivery_time_min), AVG(is_late)
  FROM base GROUP BY vehicle_type
)
SELECT
  factor,
  segment,
  delivered_orders,
  ROUND(avg_time, 2) AS avg_delivery_time_min,
  ROUND(late_share, 4) AS late_share
FROM all_factors
ORDER BY factor, sort_key NULLS LAST, avg_time;
-- Antwort: Die Entfernung beeinflusst die Lieferzeit am stärksten (0-2 km 30.96 Min. vs. 6+ km 53.84 Min.), den Verspätungsanteil dagegen vor allem Wetter, Stunde und Fahrzeug: bei Schnee 48.16% (klar 24.99%), in den Spitzenstunden 12–13 und 18–20 Uhr rund 38–39% (sonst meist 18–21%), mit Fahrrad 41.39% (Scooter 18.75%).
-- (Відповідь: відстань найбільше впливає на час доставки (0-2 км 30.96 хв проти 6+ км 53.84 хв), а на частку запізнень – передусім погода, година і транспорт: у снігопад 48.16% (ясно 24.99%), у пікові години 12–13 і 18–20 – близько 38–39% (інакше переважно 18–21%), на велосипеді 41.39% (скутер 18.75%).)

-- ------------------------------------------------------------------
-- KF 4 Frage: Wie hängen Verspätungen und Wetter mit den Kundenbewertungen und den Stornierungen zusammen?
-- (КП 4 Питання: як запізнення і погода пов'язані з оцінками клієнтів і скасуваннями?)
-- Festlegung: Zeitraum 2024–2025; Bewertungen nur gelieferte Bestellungen mit Bewertung; Stornoanteil über alle Bestellungen.
-- (Рішення: період 2024–2025; оцінки – лише доставлені замовлення з оцінкою; частка скасувань – від усіх замовлень.)
-- ------------------------------------------------------------------
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_datetime) AS rn
  FROM jizha_poruch_db.orders
),
orders_fixed AS (
  SELECT
    * EXCEPT (distance_km, delivery_time_min),
    IF(distance_km > 0 AND distance_km <= 50, distance_km, NULL) AS distance_km,
    IF(delivery_time_min BETWEEN 0 AND 300, delivery_time_min, NULL) AS delivery_time_min
  FROM dedup
),
orders_clean AS (
  SELECT
    d.*,
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,
    CASE WHEN d.status = 'delivered'
         THEN d.subtotal_uah * r.commission_rate + d.delivery_fee_uah - ABS(d.discount_uah)
    END AS platform_revenue,
    CASE WHEN d.delivery_time_min IS NULL THEN NULL
         WHEN d.delivery_time_min > d.promised_time_min THEN 1
         ELSE 0
    END AS is_late
  FROM orders_fixed AS d
  JOIN jizha_poruch_db.restaurants AS r
    ON r.restaurant_id = d.restaurant_id
  WHERE d.rn = 1
),
base AS (
  SELECT
    o.*,
    COALESCE(w.condition, 'no weather data') AS weather_condition,
    CASE
      WHEN o.delivery_time_min IS NULL THEN 'no delivery time'
      WHEN o.delivery_time_min <= o.promised_time_min THEN 'on time'
      WHEN o.delivery_time_min - o.promised_time_min < 10 THEN 'late up to 10 min'
      WHEN o.delivery_time_min - o.promised_time_min <= 20 THEN 'late 10-20 min'
      ELSE 'late over 20 min'
    END AS lateness_group
  FROM orders_clean AS o
  LEFT JOIN jizha_poruch_db.weather_daily AS w
    ON w.city = o.city
   AND w.date = o.order_date
),
all_blocks AS (
  -- 1: Bewertung pünktlich / verspätet (2.11 (1))
  SELECT
    '1 rating: on time vs late' AS block,
    CASE WHEN is_late = 0 THEN 'on time' WHEN is_late = 1 THEN 'late' ELSE 'no delivery time' END AS segment,
    COALESCE(MIN(is_late), 2) AS sort_key,
    COUNT(*) AS orders,
    COUNT(customer_rating) AS rated_orders,
    AVG(customer_rating) AS avg_rating,
    CAST(NULL AS INT64) AS cancelled_orders,
    CAST(NULL AS FLOAT64) AS share
  FROM base
  WHERE status = 'delivered'
  GROUP BY segment
  UNION ALL
  -- 2: Bewertung nach Größe der Verspätung (2.11 (2))
  SELECT
    '2 rating by lateness',
    lateness_group,
    COALESCE(MIN(delivery_time_min - promised_time_min), 999),
    COUNT(*),
    COUNT(customer_rating),
    AVG(customer_rating),
    NULL,
    NULL
  FROM base
  WHERE status = 'delivered'
  GROUP BY lateness_group
  UNION ALL
  -- 3: Stornoanteil nach Wetter (2.11 (3a)), share = Stornoanteil
  SELECT
    '3 cancel share by weather',
    weather_condition,
    -AVG(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END),
    COUNT(*),
    NULL,
    NULL,
    COUNTIF(status = 'cancelled'),
    AVG(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END)
  FROM base
  GROUP BY weather_condition
  UNION ALL
  -- 4: Stornierungsgründe (2.11 (3b)), share = Anteil an allen Stornierungen
  SELECT
    '4 cancel reasons',
    COALESCE(cancel_reason, 'no reason given'),
    -COUNT(*),
    NULL,
    NULL,
    NULL,
    COUNT(*),
    COUNT(*) / SUM(COUNT(*)) OVER ()
  FROM base
  WHERE status = 'cancelled'
  GROUP BY COALESCE(cancel_reason, 'no reason given')
)
SELECT
  block,
  segment,
  orders,
  rated_orders,
  ROUND(avg_rating, 2) AS avg_rating,
  cancelled_orders,
  ROUND(share, 4) AS share
FROM all_blocks
ORDER BY block, sort_key;
-- Antwort: Verspätungen senken die Bewertung deutlich (pünktlich 4.51, verspätet 3.35, über 20 Min. nur 2.56), bei Schnee wird am häufigsten storniert (6.49% gegenüber 3.54% bei Bewölkung), und 29.10% aller Stornierungen haben den Grund lange Wartezeit (long_wait).
-- (Відповідь: запізнення помітно знижують оцінку (вчасно 4.51, із запізненням 3.35, понад 20 хв лише 2.56), у снігопад скасовують найчастіше (6.49% проти 3.54% у хмарну погоду), а 29.10% усіх скасувань мають причину довге очікування (long_wait).)

-- ------------------------------------------------------------------
-- KF 7 Frage: Soll der neue Checkout für alle Nutzer eingeführt werden (A/B-Test)?
-- (КП 7 Питання: чи варто запускати новий checkout для всіх користувачів (A/B-тест)?)
-- Grundlage: 2.14 (a) und (b) in einer Tabelle: alle Sessions (all) und je Gerät (device_os); Konversion = Sessions mit converted = 1 / alle Sessions der Gruppe. CSV: kf7.csv
-- (Основа: 2.14 (a) і (b) в одній таблиці: усі сесії (all) і за пристроєм (device_os); конверсія = сесії з converted = 1 / усі сесії групи. CSV: kf7.csv)
-- ------------------------------------------------------------------

WITH sessions AS (
  SELECT 'all' AS device, test_group, converted, order_value_uah, checkout_time_sec
  FROM jizha_poruch_db.ab_test_sessions
  UNION ALL
  SELECT device_os AS device, test_group, converted, order_value_uah, checkout_time_sec
  FROM jizha_poruch_db.ab_test_sessions
),
group_median AS (
  SELECT DISTINCT
    device,
    test_group,
    PERCENTILE_CONT(checkout_time_sec, 0.5) OVER (PARTITION BY device, test_group) AS median_checkout_sec
  FROM sessions
  WHERE checkout_time_sec IS NOT NULL
),
group_stats AS (
  SELECT
    device,
    test_group,
    COUNT(*) AS sessions,
    COUNTIF(converted = 1) AS conversions,
    AVG(CASE WHEN converted = 1 THEN 1 ELSE 0 END) AS conversion_rate,
    AVG(CASE WHEN converted = 1 THEN order_value_uah END) AS avg_order_value_uah
  FROM sessions
  GROUP BY device, test_group
)
SELECT
  s.device,
  s.test_group,
  s.sessions,
  s.conversions,
  ROUND(s.conversion_rate, 4) AS conversion_rate,
  ROUND(s.avg_order_value_uah, 2) AS avg_order_value_uah,
  m.median_checkout_sec
FROM group_stats AS s
JOIN group_median AS m
  ON m.device = s.device
 AND m.test_group = s.test_group
ORDER BY
  CASE s.device WHEN 'all' THEN 0 ELSE 1 END,
  s.device,
  s.test_group;
-- Antwort: Der neue Checkout erhöht die Konversion von 11.20% auf 12.42% (+1.22 Prozentpunkte) und verkürzt die Median-Checkout-Zeit von 83 auf 70 Sek., auf allen drei Geräten (Android +0.47, Web +1.27, iOS +2.01 Prozentpunkte); der durchschnittliche Bon ist mit 569.33 UAH etwas niedriger (−7.44 UAH). Ob die Unterschiede statistisch signifikant sind, wird in Python geprüft.
-- (Відповідь: новий checkout підвищує конверсію з 11.20% до 12.42% (+1.22 відсоткових пункти) і скорочує медіану часу на checkout з 83 до 70 с, на всіх трьох пристроях (Android +0.47, Web +1.27, iOS +2.01 відсоткових пункти); середній чек трохи нижчий – 569.33 грн (−7.44 грн). Чи статистично значущі ці відмінності, перевіримо в Python.)
