# jizha_poruch – Analytik Essenslieferdienst

**Deutsch** | [English](README.en.md)

## Aufgabe

jizha_poruch («ЇжаПоруч», fiktiv): Essenslieferdienst in 5 Städten der Ukraine. 8 Schlüsselfragen des Managements zu Wachstum, Lieferung, Marketing und neuem Checkout.

## Daten

Zeitraum 2024–2025, Beträge in UAH. 9 Tabellen (Zeilen roh → bereinigt): `orders` 55,078 → 54,938, `customers` 7,025 → 7,000, `restaurants` 186, `couriers` 375, `cities` 5, `weather_daily` 3,798, `marketing_spend` 480, `ab_test_sessions` 32,000, `new_orders` 300. → [Datenwörterbuch](docs/data_dictionary.md) · [ER-Diagramm](docs/er_diagram.svg)

| Problem | Zeilen | Lösung |
|---|---|---|
| Duplikate (`orders` / `customers`) | 140 / 25 | entfernt (`ROW_NUMBER`) |
| Schreibweise uneinheitlich (`payment_method` / `city`) | 600 / 210 | auf 4 Werte / 5 Städte vereinheitlicht |
| Lücken in `gender` | 560 | `unknown`; Lücken in `age` bleiben leer |
| Negativer `discount_uah` / unmögliche Werte | 6 / 45 | `ABS` / auf `NULL` gesetzt |
| Ausreißer (IQR) | 3,064 | markiert (`is_outlier`), nicht gelöscht |

## Schlüsselfragen und Antworten

Umsatz nur `delivered`. Quelle: [sql/03_key_questions.sql](sql/03_key_questions.sql); KF 1 und 6 auch in Google Sheets (Pivot-Tabellen); KF 8: [notebooks/02_model.ipynb](notebooks/02_model.ipynb).

1. **Wachstum und Saisonalität?** Bestellungen +61.0%, GMV +60.8% (19,493,195 UAH in 2025), Ø-Bon ca. 600 UAH; Spitze im Dezember.
2. **Wer bringt das meiste Geld?** Kyiv 41.48% der Serviceeinnahmen 2025; es führen Pizza und Big Patty (Kyiv).
3. **Was treibt Verspätungen?** Schnee 48.16% (klar 24.99%), Stoßzeiten ca. 38%, Fahrrad 41.39%; Entfernung 30.96 → 53.84 Min.
4. **Bewertung und Stornos?** 4.51 → 2.56 bei über 20 Min. Verspätung; Stornos bei Schnee 6.49% (bewölkt 3.54%).
5. **Wertvollster Kanal?** Referral: 1,590.34 UAH pro Kunde bei CAC 100.00 UAH; TikTok −65.28 UAH pro Kunde.
6. **Wirken Promo-Codes?** Höherer Warenwert (FRIDAY15 623.74 vs. 586.23 UAH), weniger Serviceeinnahmen pro Bestellung; 71.17% der WELCOME20-Kunden bestellen erneut.
7. **Neuer Checkout für alle?** Ja: Konversion 11.20% → 12.42% (+1.22 pp, p = 0.0008).
8. **Lieferzeit vorhersagbar?** Ja: XGBoost MAE 4.17 statt 8.53 Min. (−51%).

## Werkzeuge

Google Sheets (Bereinigung, Pivot, `change_log`) · SQL/BigQuery ([sql/](sql/)) · Tableau Public (3 Dashboards + Story) · Python/Colab ([notebooks/](notebooks/))

## Python-Aufgaben

- **EDA und Tests** ([01_eda_tests](notebooks/01_eda_tests.ipynb)): A/B-Test p = 0.0008, Bewertung pünktlich vs. verspätet p < 0.0001, Stornos nach Wetter χ² = 82.28.
- **Modell** ([02_model](notebooks/02_model.ipynb)), zeitliche Aufteilung, Test 10–12/2025: **XGBoost MAE 4.17 Min., R² 0.79** vs. Baseline `promised_time_min` 8.53 Min. (R² 0.17); lineare Modelle 4.58 Min.
- Prognose: [predictions.csv](notebooks/predictions.csv) · Colab: [01_eda_tests](https://colab.research.google.com/drive/1Wovxi_TuqveIoQd6qqcT8TiOfMeVY4z5?usp=sharing) · [02_model](https://colab.research.google.com/drive/1l6E2FKWKyiLeLo3p6-IEsCzwuhjSrRYB?usp=sharing)

## Empfehlungen

1. **Mehr Kuriere zu Stoßzeiten, bei Schnee kein Fahrrad** (Fahrrad 41.39% verspätet).
2. **Lieferzeit per Modell anzeigen:** Fehler 4.17 statt 8.53 Min.
3. **Budget von TikTok zu Referral verlagern:** CAC 100 vs. 414 UAH.
4. **Promo-Codes gezielt einsetzen:** WELCOME20 41.27 statt 140.28 UAH pro Bestellung.
5. **Neuen Checkout für alle einführen:** ca. 390 zusätzliche Bestellungen pro Monat.

## Einschränkungen und nächste Schritte

- Fiktive Daten, nur 2 Jahre, Korrelation ≠ Kausalität; nächste Schritte: Modell live testen, A/B-Test für Promo-Codes.

## Links

- Dashboard: [Tableau Public](https://public.tableau.com/app/profile/roman.luja/viz/jizha_poruch/jizha_poruchErgebnisse20242025)
- Präsentation: [presentation/index.html](presentation/index.html) (PDF: [presentation.pdf](presentation/presentation.pdf))
