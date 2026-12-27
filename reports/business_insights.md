# Business Insights & Recommendations — DataCo Supply Chain Analytics

**Analysis Period:** `2015-01-01` to `2018-01-31` (`37` months)  
**Dataset Scope:** `180,519` order line items · `65,752` unique orders · `5` global markets · `23` regions

---

## 1. Headline KPIs

| KPI | Value | Notes |
|-----|-------|-------|
| **Total Orders** | **65,752** | `62,897` shipped · `2,855` canceled/fraud |
| **Total Net Sales** | **$33.05M** (`$33,054,402.38`) | After discounts (`order_item_total`) |
| **Total Profit** | **$3.97M** (`$3,966,902.97`) | **12.00%** weighted profit margin |
| **Average Order Value (AOV)** | **$502.71** | Net sales ÷ unique orders |
| **Profit per Order** | **$60.33** | Total profit ÷ unique orders |
| **Late Delivery %** | **57.31%** | `36,048` late of `62,897` shipped orders |

---

## 2. Key Findings

### Delivery Performance & Shipping Modes
- **Late deliveries are a shipping-SLA problem, not a regional problem:** Late rates sit almost flat across all 5 markets — from **56.55%** (*Africa*) to **57.68%** (*Pacific Asia*).
- **Promised delivery windows don't match actual transit times:**
  - **First Class:** Promised `1.0` day vs. actual **`2.0` days** → **`100.00%` late** (`9,602` orders).
  - **Second Class:** Promised `2.0` days vs. actual **`4.0` days** → **`79.99%` late** (`9,803` orders).
  - **Same Day:** **`48.37%` late** (`1,648` orders) — orders placed **before `12:00` noon** are **`0.0%` late**, while orders placed **`12:00–23:59`** are **`100.0%` late**!
  - **Standard Class:** Promised `4.0` days vs. actual **`3.99` days** → **`39.85%` late** (`14,995` orders), making it the most reliable tier.
- Together, **First Class and Second Class account for `19,405` late orders (`53.8%` of all late deliveries)**.

### Profitability & Discounting
- **Hidden loss rows nearly rival total net profit:** Only **3 products** have negative net total profit (*SOLE E35 Elliptical*: `-$965.12`, *Bushnell Pro X7 Jolt Slope Rangefinder*: `-$255.95`, *SOLE E25 Elliptical*: `-$169.56`). Yet **`33,784` individual line items (`18.71%`) lose money**, totaling **`-$3.88M` (`-$3,883,547.35`) in gross negative profit**.
- **Largest gross loss categories:** *Fishing* (`-$728.6K`), *Cleats* (`-$452.6K`), *Camping & Hiking* (`-$443.1K`), and *Cardio Equipment* (`-$402.6K`) — the same high-volume categories driving top revenue.
- **Discounts erode margin steadily:** Weighted profit margin drops from **`13.09%`** (`0%` discount) to **`12.03%`** (`1%–10%`), **`11.88%`** (`11%–20%`), and **`11.65%`** (`21%+`). Because even `0%` discount rows still lose money **`18.38%`** of the time, pricing and product costs should be reviewed alongside discount rules.

### Regional Performance
- **Top revenue regions:** *Western Europe* (`$5.30M`) and *Central America* (`$5.09M`) generate nearly **one-third** of global net sales.
- **Volume vs. profitability gap in Pacific Asia:** *Pacific Asia* is **#2 in orders (`17,577`)**, yet earns only **`$48.80` profit per order** — **`$11.53` below** the global average (`$60.33`) and **`25.8%` below** *USCA* (`$65.78`).

### Operational & Risk Issues
- **Revenue exposed vs. revenue lost:**
  - **Late deliveries (exposed, not assumed 100% lost):** **`$18.08M`** net sales (`$2.14M` profit).
  - **`CANCELED` (`1,367`) + `SUSPECTED_FRAUD` (`1,488`) (lost):** **`$1.41M`** net sales (`$160.5K` profit).
- **100% of cancellations and suspected fraud come from `TRANSFER`:** `TRANSFER` accounts for `18,077` orders with a **`15.79%` combined cancel/fraud rate**. *DEBIT*, *PAYMENT*, and *CASH* show `0.00%` canceled or suspected fraud.

---

## 3. Actionable Recommendations

| Priority | Action | Supporting Data | Expected Impact |
|---|---|---|---|
| **1** | **Recalibrate promised SLAs & add a Same Day noon cutoff.** Update First Class promise (`1d → 2d`), review Second Class (`2d → 4d` or speed up dispatch), and disable Same Day after `11:59`. | First + Second Class = `19,405` late orders (`53.8%` of delays); Same Day after `12:00` = `100%` late. | Aligns customer expectations and cuts artificial SLA misses drastically. |
| **2** | **Audit losing transactions in top 4 categories & cap deep discounts.** Review unit costs and restrict `21%+` discounts on low-margin SKUs. | `33,784` loss rows = `-$3.88M` gross loss; margin falls `1.44 pp` from `0%` to `21%+` discount. | Reducing gross loss rows by just **10%** recovers **~$388K** in profit. |
| **3** | **Add verification before fulfilling `TRANSFER` orders.** Require payment confirmation or a quick review check before shipping. | `100%` of `CANCELED` & `SUSPECTED_FRAUD` orders (`2,855` orders) use `TRANSFER`. | Screens **`$1.41M`** revenue / **`$160.5K`** profit at risk before dispatch. |
| **4** | **Improve Pacific Asia basket size & margins.** Test bundle offers or minimum-order incentives in Pacific Asia. | `17,577` orders earning `$48.80`/order vs. `$60.33` global avg. | Closing the gap to the global avg adds **~$203K** profit. |

---

## 4. Data Limitations (Honest Notes)
1. **Late-2017 basket-size shift:** From `2015-01` to `2017-09`, orders averaged **`3.00` items/order** (`~$930K–$1.03M`/mo). From `2017-10` to `2018-01`, monthly order count rose while items/order dropped to **`1.02`**, reducing `2018-01` net sales to **`$297,952`**.
2. **Payment type ↔ order status pattern:** In this dataset, `TRANSFER` holds all `CANCELED`, `SUSPECTED_FRAUD`, `PENDING`, and `PROCESSING` orders; `DEBIT` holds all `COMPLETE` and `ON_HOLD`; `PAYMENT` holds all `PAYMENT_REVIEW` and `PENDING_PAYMENT`; `CASH` is 100% `CLOSED`. Real-world verification is required before deploying strict payment blocking rules.
3. **Exposed ≠ Lost:** Revenue on late deliveries (`$18.08M`) represents orders *at risk* of customer dissatisfaction or refunds — not 100% lost revenue.
4. **Static historical snapshot:** Data ends on `2018-01-31` and does not include product cost breakdown, carrier fees, or return/refund flags.

---

## 5. Future Scope — End-to-End Prototype Roadmap
*Planned next steps (not implemented yet) to turn this static analysis into an interactive end-to-end prototype:*

| Stage | Prototype Upgrade | Value Added |
|---|---|---|
| **1. Data Pipeline** | Automated Python ETL script loading validated data into MySQL/PostgreSQL | Eliminates manual notebook runs for new data drops |
| **2. Backend & Schema** | Normalized relational tables (`customers`, `products`, `orders`, `order_items`) + lightweight FastAPI layer | Enables real-time KPI queries from apps and dashboards |
| **3. Predictive Layer** | Pre-shipment late-delivery risk model & monthly demand forecasting | Flags risky orders *before* they ship instead of only reporting delays after |
| **4. Frontend / App** | Interactive **Streamlit** app or auto-refreshed **Power BI Service** dashboard | Lets teams filter live metrics, review `TRANSFER` orders, and simulate SLA changes |
| **5. Monitoring** | Automated data-quality checks & anomaly alerts (e.g., basket-size drops) | Catches data shifts like late 2017 immediately |

