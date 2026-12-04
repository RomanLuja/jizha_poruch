# jizha_poruch – Food Delivery Analytics

[Deutsch](README.md) | **English**

Dashboard: [Tableau Public](https://public.tableau.com/app/profile/roman.luja/viz/jizha_poruch/jizha_poruchErgebnisse20242025) · Presentation: [presentation/en/index.html](presentation/en/index.html) · [PDF](presentation/en/presentation.pdf)

## Task

jizha_poruch («ЇжаПоруч», fictional): food delivery service in 5 Ukrainian cities. 8 management key questions on growth, delivery, marketing and the new checkout.

## Data

Period 2024–2025, amounts in UAH. 9 tables (rows raw → clean): `orders` 55,078 → 54,938, `customers` 7,025 → 7,000, `restaurants` 186, `couriers` 375, `cities` 5, `weather_daily` 3,798, `marketing_spend` 480, `ab_test_sessions` 32,000, `new_orders` 300. → [Data dictionary (German)](docs/data_dictionary.md) · [ER diagram](docs/er_diagram.svg)

| Problem | Rows | Solution |
|---|---|---|
| Duplicates (`orders` / `customers`) | 140 / 25 | removed (`ROW_NUMBER`) |
| Inconsistent spelling (`payment_method` / `city`) | 600 / 210 | unified to 4 values / 5 cities |
| Missing `gender` | 560 | `unknown`; missing `age` stays empty |
| Negative `discount_uah` / impossible values | 6 / 45 | `ABS` / set to `NULL` |
| Outliers (IQR) | 3,064 | flagged (`is_outlier`), not deleted |

**Tools:** Google Sheets (cleaning, pivots, `change_log`) · SQL/BigQuery ([sql/](sql/)) · Tableau Public (3 dashboards + story) · Python/Colab ([notebooks/](notebooks/))

## Key questions and answers

Revenue only `delivered`. Source: [sql/03_key_questions.sql](sql/03_key_questions.sql); KQ 1 and 6 also in Google Sheets (pivot tables); KQ 8: [notebooks/02_model.ipynb](notebooks/02_model.ipynb).

1. **Growth and seasonality?** Orders +61.0%, turnover (GMV) +60.8% (19,493,195 UAH in 2025), average order value about 600 UAH; dip in summer, peak in December.
2. **Who brings the most money?** In 2024–2025 Kyiv, Big Patty (162,863 UAH) and Royal Roll (139,135 UAH) lead; pizza and sushi together bring 44.9% of service revenue.
3. **What drives delays?** Snow 48.16% (clear 24.99%), peak hours about 38%, bike 41.39%; distance 30.96 → 53.84 min.
4. **Ratings and cancellations?** 4.51 → 2.56 when more than 20 min late; cancellations in snow 6.49% (cloudy 3.54%).
5. **Most valuable channel?** Referral: 1,590.34 UAH per customer at CAC 100.00 UAH; TikTok −65.28 UAH per customer.
6. **Do promo codes work?** Higher subtotal (FRIDAY15 623.74 vs. 586.23 UAH), less service revenue per order; 71.17% of WELCOME20 customers order again.
7. **New checkout for everyone?** Yes: conversion 11.20% → 12.42% (+1.22 pp, p = 0.0008).
8. **Predictable delivery time?** Yes: XGBoost MAE 4.17 instead of 8.53 min (−51%).

## Python tasks

- **EDA and tests** ([01_eda_tests](notebooks/01_eda_tests.ipynb)): A/B test p = 0.0008, on-time vs. late rating p < 0.0001, cancellations by weather χ² = 82.28.
- **Model** ([02_model](notebooks/02_model.ipynb)), time-based split, test 10–12/2025: **XGBoost MAE 4.17 min, R² 0.79** vs. baseline `promised_time_min` 8.53 min (R² 0.17); linear models 4.58 min.
- Forecast: [predictions.csv](notebooks/predictions.csv) · Colab: [01_eda_tests](https://colab.research.google.com/drive/1Wovxi_TuqveIoQd6qqcT8TiOfMeVY4z5?usp=sharing) · [02_model](https://colab.research.google.com/drive/1l6E2FKWKyiLeLo3p6-IEsCzwuhjSrRYB?usp=sharing)

## Recommendations (by priority)

1. **Roll out the new checkout to everyone:** forecast +49,522 UAH service revenue per month (≈ +594,265 UAH per year).
2. **Shift budget from TikTok to Referral:** 1,000 UAH of advertising in Referral bring +14,903 UAH, in TikTok −158 UAH.
3. **Use promo codes in a targeted way:** up to ≈ +172,000 UAH per year, if these customers also order without a discount.
4. **More couriers at peak hours, scooter instead of bike in snow** (bike 41.39% late).
5. **Show delivery time from the model:** error 4.17 instead of 8.53 min.
6. **Diversification:** keep the leaders, develop other cities, restaurants and cuisines (4–6: costs not in the data).

## Limitations and next steps

- Fictional data, only 2 years, correlation ≠ causation; orders without delivery time (NULL) excluded from the late share; next steps: test the model live, A/B test for promo codes.
