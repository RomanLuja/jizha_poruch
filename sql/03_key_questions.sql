-- ==================================================================
-- 03_key_questions.sql
-- Projekt «jizha_poruch»: Schlüsselfragen 1–7 (Aufgabe 2.20)
-- Datenbasis: orders_clean = 54938 Bestellungen (Duplikate entfernt, unmögliche distance_km / delivery_time_min = NULL, wie Google Sheets).
-- Die Ergebnisse jeder Abfrage sind als CSV gespeichert: kf1.csv … kf7.csv.
-- Schlüsselfrage 8 (Prognose der Lieferzeit) wird nur in Python beantwortet.
-- ==================================================================

-- ------------------------------------------------------------------
-- KF 1 Frage: Wie haben sich Bestellungen, Umsatz (GMV) und durchschnittlicher Bon 2024–2025 entwickelt? Gibt es Saisonalität?
-- Festlegung: gleiche Tabelle wie Google Sheets 1.9 (pivot): gelieferte Bestellungen pro Monat. CSV: kf1.csv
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

-- ------------------------------------------------------------------
-- KF 2 Frage: Welche Städte, Küchen und Restaurants bringen dem Service die meisten Einnahmen?
-- Festlegung: Serviceeinnahmen (nicht GMV), nur gelieferte Bestellungen; Zeiträume 2024, 2025 und 2024–2025; je Zeitraum und Dimension unabhängig die Top 3 (Restaurants landesweit). CSV: kf2.csv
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

-- ------------------------------------------------------------------
-- KF 3 Frage: Was beeinflusst die Lieferzeit und den Anteil verspäteter Lieferungen: Entfernung, Wetter, Stunde, Fahrzeugtyp des Kuriers?
-- Festlegung: nur gelieferte Bestellungen, Zeitraum 2024–2025 (wie 2.10, Tableau und Python); jeder Faktor separat. CSV: kf3.csv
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

-- ------------------------------------------------------------------
-- KF 4 Frage: Wie hängen Verspätungen und Wetter mit den Kundenbewertungen und den Stornierungen zusammen?
-- Festlegung: Zeitraum 2024–2025; Bewertungen nur gelieferte Bestellungen mit Bewertung; Stornoanteil über alle Bestellungen. CSV: kf4.csv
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

-- ------------------------------------------------------------------
-- KF 5 Frage: Welche Akquisitionskanäle bringen die wertvollsten Kunden, und wie viel kostet ein Kunde (CAC)?
-- Grundlage: 2.12 (c); Zeitraum 2024–2025. CSV: kf5.csv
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

-- ------------------------------------------------------------------
-- KF 6 (a) Frage: Erhöhen Promocodes den Bon, und was bringen sie dem Service ein?
-- Grundlage: 2.13 (a); nur gelieferte Bestellungen, 2024–2025. CSV: kf6a.csv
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

-- ------------------------------------------------------------------
-- KF 6 (b) Frage: Erhöhen Promocodes die Wiederholungskäufe (Kunden mit WELCOME20, die danach erneut bestellen)?
-- Festlegung: Als Wiederholungskauf zählt nur eine weitere gelieferte Bestellung – eine stornierte Bestellung ist kein Kauf (wie bei GMV und AOV). CSV: kf6b.csv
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
-- Antwort (KF 6): Alle vier Promocodes haben einen höheren durchschnittlichen subtotal_uah als Bestellungen ohne Code (586.23 UAH; am höchsten FRIDAY15 mit 623.74 UAH), senken aber die Serviceeinnahmen pro Bestellung (ohne Code 140.28 UAH, WELCOME20 nur 41.27 UAH); 71.17% der Kunden mit WELCOME20 (2474 von 3476) machen mindestens eine weitere gelieferte Bestellung.

-- ------------------------------------------------------------------
-- KF 7 Frage: Soll der neue Checkout für alle Nutzer eingeführt werden (A/B-Test)?
-- Grundlage: 2.14 (a) und (b) in einer Tabelle: alle Sessions (all) und je Gerät (device_os); Konversion = Sessions mit converted = 1 / alle Sessions der Gruppe. CSV: kf7.csv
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
-- Antwort: Der neue Checkout erhöht die Konversion von 11.20% auf 12.42% (+1.22 Prozentpunkte) und verkürzt die Median-Checkout-Zeit von 83 auf 70 Sek., auf allen drei Geräten (Android +0.47, Web +1.27, iOS +2.02 Prozentpunkte); der durchschnittliche Bon ist mit 569.33 UAH etwas niedriger (−7.44 UAH). Ob die Unterschiede statistisch signifikant sind, wird in Python geprüft.