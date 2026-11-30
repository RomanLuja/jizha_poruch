# Datenwörterbuch – Projekt «jizha_poruch»

Essenslieferdienst in 5 ukrainischen Städten, Zeitraum 01.01.2024 – 31.12.2025. Alle Geldbeträge in UAH.

- Datentypen: aus BigQuery (`jizha_poruch_db.INFORMATION_SCHEMA.COLUMNS`).
- Beschreibungen: aus der Aufgabenstellung des Abschlussprojekts.
- ER-Diagramm: [`er_diagram.png`](er_diagram.png)

## 1. Tabellen

| Tabelle | Zeilen (roh) | Inhalt | Schlüssel |
|---|---|---|---|
| `orders` | 55 078 | Bestellungen (eine Zeile = eine Bestellung) | PK `order_id`; FK `customer_id`, `restaurant_id`, `courier_id` |
| `customers` | 7 025 | Kunden | PK `customer_id` |
| `restaurants` | 186 | Partnerrestaurants | PK `restaurant_id`; FK `city` |
| `couriers` | 375 | Kuriere | PK `courier_id`; FK `city` |
| `cities` | 5 | Städte mit Koordinaten | PK `city` |
| `weather_daily` | 3 798 | Wetter pro Tag und Stadt (bis 31.01.2026) | PK (`city`, `date`) |
| `marketing_spend` | 480 | Marketingausgaben: Monat × Stadt × Kanal | (`month`, `city`, `channel`) |
| `ab_test_sessions` | 32 000 | Sessions des A/B-Tests für den neuen Checkout, 15.10.–30.11.2025 | PK `session_id`; FK `customer_id` |
| `new_orders` | 300 | Neue Bestellungen Januar 2026 ohne tatsächliche Lieferzeit (für die Prognose, Block 5) | PK `order_id` |

**Verknüpfungen:**
- `orders` hat keine Spalte für die Stadt. Die Stadt einer Bestellung ist die Stadt des Restaurants, sie kommt per JOIN über `restaurant_id`.
- Das Wetter wird über 2 Felder angehängt: Stadt des Restaurants + Datum der Bestellung (`weather_daily.city`, `weather_daily.date`).

## 2. Spalten

### orders

| Spalte | Typ | Beschreibung |
|---|---|---|
| `order_id` | STRING | Bestell-ID (PK) |
| `customer_id` | STRING | Kunde (FK → `customers`) |
| `restaurant_id` | STRING | Restaurant (FK → `restaurants`) |
| `courier_id` | STRING | Kurier (FK → `couriers`) |
| `order_datetime` | TIMESTAMP | Datum und Uhrzeit der Bestellung |
| `platform` | STRING | ios / android / web |
| `payment_method` | STRING | Zahlungsart |
| `items_count` | INT64 | Anzahl der Positionen |
| `subtotal_uah` | FLOAT64 | Wert des Essens |
| `discount_uah` | FLOAT64 | Rabatt durch Promocode |
| `delivery_fee_uah` | FLOAT64 | Liefergebühr |
| `total_uah` | FLOAT64 | Vom Kunden bezahlt: subtotal − discount + delivery_fee |
| `tip_uah` | INT64 | Trinkgeld für den Kurier |
| `promo_code` | STRING | WELCOME20 (erste Bestellung, −20%), FRIDAY15 (Freitag, −15%), FREEDEL (kostenlose Lieferung), SUMMER10 (Sommer 2025, −10%); leer = ohne Promocode |
| `distance_km` | FLOAT64 | Entfernung vom Restaurant zum Kunden (km) |
| `status` | STRING | delivered / cancelled |
| `cancel_reason` | STRING | Grund der Stornierung |
| `prep_time_min` | FLOAT64 | Tatsächliche Zubereitungszeit im Restaurant (Min.) |
| `promised_time_min` | FLOAT64 | Lieferzeit, die die App dem Kunden versprochen hat (Min.) |
| `delivery_time_min` | FLOAT64 | Tatsächliche Zeit von der Bestellung bis zur Lieferung (Min.); größer als versprochen = verspätet |
| `customer_rating` | FLOAT64 | Bewertung des Kunden von 1 bis 5 (nicht alle bewerten, viele leere Werte sind normal) |

### customers

| Spalte | Typ | Beschreibung |
|---|---|---|
| `customer_id` | STRING | Kunden-ID (PK) |
| `signup_date` | DATE | Registrierungsdatum (ab Juni 2023) |
| `city` | STRING | Stadt |
| `age` | FLOAT64 | Alter |
| `gender` | STRING | F / M |
| `acquisition_channel` | STRING | Akquisitionskanal: organic, google_ads, instagram, tiktok, referral |
| `device_os` | STRING | Hauptgerät |
| `loyalty_member` | INT64 | 1 = Mitglied im Treueprogramm (kostenlose Lieferung) |

### restaurants

| Spalte | Typ | Beschreibung |
|---|---|---|
| `restaurant_id` | STRING | Restaurant-ID (PK) |
| `restaurant_name` | STRING | Name des Restaurants |
| `city` | STRING | Stadt (FK → `cities`) |
| `cuisine` | STRING | Küche |
| `price_level` | INT64 | Preisniveau 1–3 |
| `avg_prep_time_min` | FLOAT64 | Angegebene durchschnittliche Zubereitungszeit (Min.) |
| `commission_rate` | FLOAT64 | Anteil von `subtotal_uah`, den das Restaurant an den Service zahlt |
| `partner_since` | DATE | Beginn der Zusammenarbeit |

### couriers

| Spalte | Typ | Beschreibung |
|---|---|---|
| `courier_id` | STRING | Kurier-ID (PK) |
| `city` | STRING | Stadt (FK → `cities`) |
| `vehicle_type` | STRING | bike / scooter / car |
| `employment_type` | STRING | full-time / part-time |
| `hire_date` | DATE | Einstellungsdatum |
| `courier_age` | INT64 | Alter des Kuriers |

### cities

| Spalte | Typ | Beschreibung |
|---|---|---|
| `city` | STRING | Stadt (PK) |
| `region` | STRING | Region |
| `latitude` | FLOAT64 | Breitengrad (für die Karte in Tableau) |
| `longitude` | FLOAT64 | Längengrad (für die Karte in Tableau) |
| `population_k` | INT64 | Einwohner in Tausend |
| `launch_date` | DATE | Start des Service in der Stadt |

### weather_daily

| Spalte | Typ | Beschreibung |
|---|---|---|
| `date` | DATE | Datum (PK zusammen mit `city`) |
| `city` | STRING | Stadt (PK zusammen mit `date`) |
| `condition` | STRING | clear / cloudy / rain / snow |
| `temp_c` | FLOAT64 | Durchschnittstemperatur (°C) |
| `precipitation_mm` | FLOAT64 | Niederschlag (mm) |

### marketing_spend

| Spalte | Typ | Beschreibung |
|---|---|---|
| `month` | DATE | Erster Tag des Monats |
| `city` | STRING | Stadt |
| `channel` | STRING | Akquisitionskanal |
| `spend_uah` | FLOAT64 | Ausgaben (bei referral: Boni für Einladungen); organic hat keine Ausgaben |

### ab_test_sessions

Jede Zeile ist eine Session, in der der Kunde bis zum Checkout gekommen ist.

| Spalte | Typ | Beschreibung |
|---|---|---|
| `session_id` | STRING | Session-ID (PK) |
| `customer_id` | STRING | Kunde (FK → `customers`) |
| `session_datetime` | TIMESTAMP | Datum und Uhrzeit der Session |
| `test_group` | STRING | control (alter Checkout) / treatment (neuer Checkout «mit einem Klick») |
| `device_os` | STRING | Gerät: Android / iOS / Web |
| `city` | STRING | Stadt |
| `checkout_time_sec` | FLOAT64 | Sekunden auf dem Checkout-Bildschirm |
| `converted` | INT64 | 1 = die Session endete mit einer Bestellung |
| `order_value_uah` | FLOAT64 | Bestellwert (nur bei `converted` = 1) |

### new_orders

Neue Bestellungen ohne tatsächliche Lieferzeit (für die Prognose der Lieferzeit, Schlüsselfrage 8). Gleiche Bedeutung wie in `orders`.

| Spalte | Typ | Beschreibung |
|---|---|---|
| `order_id` | STRING | Bestell-ID (PK) |
| `customer_id` | STRING | Kunde |
| `restaurant_id` | STRING | Restaurant |
| `courier_id` | STRING | Kurier |
| `order_datetime` | TIMESTAMP | Datum und Uhrzeit der Bestellung |
| `platform` | STRING | ios / android / web |
| `items_count` | INT64 | Anzahl der Positionen |
| `distance_km` | FLOAT64 | Entfernung vom Restaurant zum Kunden (km) |
| `promised_time_min` | FLOAT64 | Versprochene Lieferzeit (Min.) |

## 3. Abgeleitete Felder (SQL, CTE `orders_clean`)

Bereinigte Daten: `orders_clean` = 54 938 Bestellungen (140 Duplikate entfernt), `customers_clean` = 7 000 Kunden (25 Duplikate entfernt).

| Feld | Bedeutung |
|---|---|
| `city` | Stadt des Restaurants (JOIN mit `restaurants`) |
| `order_date` | Datum der Bestellung: `DATE(order_datetime)` |
| `payment_clean` | `payment_method` vereinheitlicht: `LOWER(TRIM(...))` |
| `discount_clean` | `discount_uah` ohne negative Werte: `ABS(...)` |
| `platform_revenue` | Serviceeinnahmen (nur `status` = 'delivered'), Formel siehe Kapitel 4 |
| `is_late` | 1 = `delivery_time_min` > `promised_time_min`, 0 = pünktlich, NULL = keine Lieferzeit |
| `distance_km`, `delivery_time_min` | Unmögliche Werte (`distance_km` = 0 oder > 50; `delivery_time_min` < 0 oder > 300) sind auf NULL gesetzt: 20 + 19 Werte, die Zeilen bleiben erhalten |

## 4. Metriken

Alle Umsatzmetriken werden nur für `status` = 'delivered' berechnet.

| Metrik | Formel |
|---|---|
| GMV (Umsatz) | Summe `total_uah` |
| Durchschnittlicher Bon (AOV) | GMV / Anzahl gelieferter Bestellungen |
| Serviceeinnahmen (platform revenue) | `subtotal_uah` × `commission_rate` + `delivery_fee_uah` − `discount_uah` |
| Stornoanteil | stornierte / alle Bestellungen |
| Verspätungsanteil | Bestellungen mit `delivery_time_min` > `promised_time_min` / gelieferte Bestellungen |
| CAC (Kundenakquisitionskosten) | Ausgaben des Kanals / Anzahl neuer Kunden aus diesem Kanal |
| Konversion im A/B-Test | Sessions mit `converted` = 1 / alle Sessions der Gruppe |
