# Phase 5 — Power BI Dashboard: Supply Chain Performance

A single, clean, portfolio-ready interactive Power BI dashboard built directly from **`data/processed/dataco_cleaned.csv`** (one table — no complicated relationships required!).

## Files in This Folder
| File | Purpose |
|------|---------|
| [`dax_measures.dax`](dax_measures.dax) | Copy-paste DAX formulas for the 5 KPI cards + 4 supporting measures |
| [`dataco_theme.json`](dataco_theme.json) | Custom color theme matching the Matplotlib charts |
| [`powerquery/dataco_cleaned.pq`](powerquery/dataco_cleaned.pq) | Power Query (M) loader: typed, column-trimmed import of `dataco_cleaned.csv` (use instead of the plain CSV import in step 1 if you want explicit types) |
| `screenshots/` | Save your finished dashboard screenshot here as `dashboard_overview.png` |

---

## Step-by-Step Build Guide (Power BI Desktop)

### 1. Load Data & Apply Theme
1. Open **Power BI Desktop** → **Get Data → Text/CSV** → select `data/processed/dataco_cleaned.csv`.
2. Click **Transform Data** briefly to double-check data types:
   - `order_date`, `shipping_date` → **Date/Time**
   - `order_item_total`, `order_profit_per_order` → **Decimal Number** (Currency `$`)
   - `order_id`, `is_deliverable`, `is_late`, `is_loss` → **Whole Number**
3. Click **Close & Apply**.
4. Apply the color theme: **View → Themes → Browse for themes** → choose `dashboard/dataco_theme.json`.
5. Click **Home → Enter Data**, create an empty table named **`_Measures`**, then add each measure from [`dax_measures.dax`](dax_measures.dax).

### 2. Dashboard Layout (Single 16:9 Page — 1280 × 720)

```text
+-------------------------------------------------------------------------+
|  DataCo — Supply Chain Performance        [Year] [Market] [Mode] [Seg.] |
+------------+------------+------------+------------+---------------------+
| Total Sales|Total Profit|Total Orders|    AOV     |  Late Delivery %    |
|  $33.05M   |   $3.97M   |   65,752   |  $502.71   |       57.3%         |
+------------+------------+------------+------------+---------------------+
|                                     |                                   |
|   Monthly Sales Trends              |   Delivery Performance            |
|   (Line Chart: order_month)         |   (Donut/Bar: delivery_status)    |
|                                     |                                   |
+------------------------+------------+------------+----------------------+
| Sales by Region        | Profit by Category      | Orders by Ship Mode  |
| (Horizontal Bar, Top10)| (Horizontal Bar, Top 10)| (Clustered Bar)      |
+------------------------+-------------------------+----------------------+
| Product Performance Table (Top & Bottom products: Sales, Profit, Margin)|
+-------------------------------------------------------------------------+
```

### 3. Exact Visual Settings

| Visual | Chart Type | Axis / Category | Value (Measure) | Helpful Setting |
|---|---|---|---|---|
| **KPI Cards (×5)** | Card (new) | — | `Total Sales`, `Total Profit`, `Total Orders`, `Average Order Value`, `Late Delivery %` | Format `%` with 1 decimal; red accent on Late Delivery % |
| **Monthly Sales Trends** | Line Chart | `order_month` | `Total Sales` | Sort by `order_month` ascending; turn on subtle gridlines |
| **Delivery Performance** | Donut or Bar Chart | `delivery_status` | `Total Orders` | Use coral/red for `Late delivery`, teal for `Shipping on time`/`Advance shipping` |
| **Sales by Region** | Clustered Bar Chart | `order_region` | `Total Sales` | Top N filter → Top 10 by `Total Sales` |
| **Profit by Category** | Clustered Bar Chart | `category_name` | `Total Profit` | Top N filter → Top 10 by `Total Profit` |
| **Orders by Shipping Mode** | Clustered Column Chart | `shipping_mode` | `Total Orders` | Turn on Data Labels |
| **Product Performance** | Table | `product_name` | `Total Sales`, `Total Profit`, `Profit Margin %`, `Gross Loss` | Conditional formatting on `Total Profit` (green/red) |

### 4. Slicers (Top Right)
Add compact **Dropdown** slicers for:
- `order_year`
- `market`
- `shipping_mode`
- `customer_segment`

### 5. Sanity Check Before Saving
With **no filters selected**, confirm your 5 KPI cards match Python & SQL exactly:
- **Total Sales:** `$33.05M` (`$33,054,402.38`)
- **Total Profit:** `$3.97M` (`$3,966,902.97`)
- **Total Orders:** `65,752`
- **Average Order Value:** `$502.71`
- **Late Delivery %:** `57.3%` (`57.31%`)

Save as `dashboard/dataco_dashboard.pbix` and export a clean screenshot to `dashboard/screenshots/dashboard_overview.png` to display in `README.md`.
