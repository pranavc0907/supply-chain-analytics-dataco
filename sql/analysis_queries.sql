-- ============================================================================
-- DataCo Global Supply Chain Analytics — SQL Analysis Queries (MySQL 8.0+)
-- ============================================================================
-- File: sql/analysis_queries.sql
--
-- HOW TO USE:
--   1. Create a database and import data/processed/dataco_cleaned.csv as a
--      table named `dataco_cleaned` (in MySQL Workbench: Table Data Import Wizard).
--   2. Run each query one at a time from Beginner -> Intermediate -> Advanced.
--
-- DATA GRAIN REMINDER (important!):
--   - 1 row in `dataco_cleaned` = 1 product line item (180,519 rows total).
--   - 1 order can have 1 to 5 rows (65,752 unique orders).
--   - Always use COUNT(DISTINCT order_id) when counting orders!
--   - Always filter `is_deliverable = 1` when measuring Late Delivery %!
-- ============================================================================

USE dataco_supply_chain;


-- ============================================================================
-- SECTION A: BEGINNER QUERIES (SELECT, WHERE, ORDER BY, GROUP BY, COUNT, SUM, AVG)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Q1. Preview the dataset
-- Business Question: What does a typical order line item look like?
-- Why it matters: Always inspect real rows before writing summary queries.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    order_date,
    market,
    category_name,
    shipping_mode,
    delivery_status,
    order_item_total AS net_sales,
    order_profit_per_order AS profit
FROM dataco_cleaned
LIMIT 10;


-- ----------------------------------------------------------------------------
-- Q2. Headline business KPIs
-- Business Question: How big is DataCo overall in orders, sales, and profit?
-- Why it matters: Establishes baseline numbers every manager asks for first.
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_line_items,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS total_net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_item_total) / COUNT(DISTINCT order_id), 2) AS avg_order_value,
    ROUND(SUM(order_profit_per_order) / SUM(order_item_total) * 100, 2) AS weighted_margin_pct
FROM dataco_cleaned;


-- ----------------------------------------------------------------------------
-- Q3. Spot the biggest loss-making items
-- Business Question: Which individual line items lost more than $500?
-- Why it matters: Flags extreme losses quickly so operations can inspect them.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    order_date,
    market,
    category_name,
    product_name,
    order_item_discount_rate,
    order_item_total AS net_sales,
    order_profit_per_order AS profit
FROM dataco_cleaned
WHERE order_profit_per_order < -500
ORDER BY order_profit_per_order ASC
LIMIT 15;


-- ----------------------------------------------------------------------------
-- Q4. Top 10 product categories by net sales
-- Business Question: Which categories bring in the most revenue?
-- Why it matters: Helps inventory and marketing prioritize high-revenue lines.
-- ----------------------------------------------------------------------------
SELECT
    category_name,
    COUNT(*) AS line_items,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM dataco_cleaned
GROUP BY category_name
ORDER BY net_sales DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- Q5. Top 10 most profitable products
-- Business Question: Which products earn the highest total profit?
-- Why it matters: High sales do not always mean high profit — protect star SKUs.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    SUM(order_item_quantity) AS units_sold,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM dataco_cleaned
GROUP BY product_name
ORDER BY total_profit DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- Q6. Sales, profit & order volume by market
-- Business Question: Which global markets drive the most orders and revenue?
-- Why it matters: Compares market scale before deciding where to expand/fix.
-- ----------------------------------------------------------------------------
SELECT
    market,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_profit_per_order) / COUNT(DISTINCT order_id), 2) AS profit_per_order
FROM dataco_cleaned
GROUP BY market
ORDER BY total_orders DESC;


-- ----------------------------------------------------------------------------
-- Q7. Order count by order status
-- Business Question: How many orders are completed, pending, canceled, or fraud?
-- Why it matters: Measures operational flow and risk volume at a glance.
-- ----------------------------------------------------------------------------
SELECT
    order_status,
    COUNT(DISTINCT order_id) AS total_orders
FROM dataco_cleaned
GROUP BY order_status
ORDER BY total_orders DESC;


-- ----------------------------------------------------------------------------
-- Q8. Average scheduled vs. actual shipping days by shipping mode
-- Business Question: Which shipping modes actually meet their promised days?
-- Why it matters: Shows whether delays come from couriers or unrealistic SLAs.
-- ----------------------------------------------------------------------------
SELECT
    shipping_mode,
    COUNT(DISTINCT order_id) AS shipped_orders,
    ROUND(AVG(days_for_shipment_scheduled), 2) AS avg_scheduled_days,
    ROUND(AVG(days_for_shipping_real), 2) AS avg_actual_days,
    ROUND(AVG(delay_days), 2) AS avg_delay_days
FROM dataco_cleaned
WHERE is_deliverable = 1
GROUP BY shipping_mode
ORDER BY avg_actual_days ASC;


-- ============================================================================
-- SECTION B: INTERMEDIATE QUERIES (CASE WHEN, Subqueries, CTEs, JOINs)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Q9. Overall late delivery percentage (order grain)
-- Business Question: What % of shipped orders arrive late vs. on time?
-- Why it matters: Core supply chain SLA metric (excludes canceled/fraud orders).
-- ----------------------------------------------------------------------------
SELECT
    COUNT(DISTINCT order_id) AS shipped_orders,
    COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END) AS late_orders,
    COUNT(DISTINCT CASE WHEN is_late = 0 THEN order_id END) AS on_time_orders,
    ROUND(
        COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END)
        / COUNT(DISTINCT order_id) * 100,
        2
    ) AS late_delivery_pct
FROM dataco_cleaned
WHERE is_deliverable = 1;


-- ----------------------------------------------------------------------------
-- Q10. Late delivery % by shipping mode
-- Business Question: Which shipping tier misses its promised SLA most often?
-- Why it matters: Reveals First Class (100% late) & Second Class (80% late).
-- ----------------------------------------------------------------------------
SELECT
    shipping_mode,
    COUNT(DISTINCT order_id) AS shipped_orders,
    COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END) AS late_orders,
    ROUND(
        COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END)
        / COUNT(DISTINCT order_id) * 100,
        2
    ) AS late_delivery_pct,
    ROUND(AVG(days_for_shipment_scheduled), 2) AS avg_scheduled_days,
    ROUND(AVG(days_for_shipping_real), 2) AS avg_actual_days
FROM dataco_cleaned
WHERE is_deliverable = 1
GROUP BY shipping_mode
ORDER BY late_delivery_pct DESC;


-- ----------------------------------------------------------------------------
-- Q11. Does discounting reduce profit margin?
-- Business Question: How do margin % and loss-row % change by discount band?
-- Why it matters: Quantifies margin erosion so teams can set discount limits.
-- ----------------------------------------------------------------------------
SELECT
    discount_band,
    COUNT(*) AS line_items,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_profit_per_order) / SUM(order_item_total) * 100, 2) AS margin_pct,
    ROUND(AVG(CASE WHEN is_loss = 1 THEN 1.0 ELSE 0.0 END) * 100, 2) AS loss_item_pct
FROM dataco_cleaned
GROUP BY discount_band
ORDER BY FIELD(discount_band, '0%', '1%–10%', '11%–20%', '21%+');


-- ----------------------------------------------------------------------------
-- Q12. Revenue exposed to late orders vs. lost on canceled/fraud orders
-- Business Question: How much money is tied to each delivery/risk bucket?
-- Why it matters: Separates "at-risk" late revenue from "lost" cancel/fraud sales.
-- ----------------------------------------------------------------------------
SELECT
    CASE
        WHEN order_status IN ('CANCELED', 'SUSPECTED_FRAUD') THEN 'Lost (Canceled / Fraud)'
        WHEN is_late = 1 THEN 'Exposed (Late Delivery)'
        ELSE 'Healthy (On-Time / Early)'
    END AS delivery_bucket,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM dataco_cleaned
GROUP BY delivery_bucket
ORDER BY net_sales DESC;


-- ----------------------------------------------------------------------------
-- Q13. Products with NEGATIVE net profit OR below average profit (Subquery)
-- Business Question: Which products perform below the average product profit?
-- Why it matters: Uses a subquery to compare every product against the benchmark.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM dataco_cleaned
GROUP BY product_name
HAVING SUM(order_profit_per_order) < (
    SELECT AVG(prod_profit)
    FROM (
        SELECT SUM(order_profit_per_order) AS prod_profit
        FROM dataco_cleaned
        GROUP BY product_name
    ) AS product_totals
)
ORDER BY total_profit ASC
LIMIT 15;


-- ----------------------------------------------------------------------------
-- Q14. Regions performing ABOVE average regional sales (CTE)
-- Business Question: Which regions beat the average regional net sales?
-- Why it matters: CTEs (WITH ...) break complex logic into clean, readable steps.
-- ----------------------------------------------------------------------------
WITH region_sales AS (
    SELECT
        order_region,
        market,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(order_item_total), 2) AS net_sales,
        ROUND(SUM(order_profit_per_order), 2) AS total_profit
    FROM dataco_cleaned
    GROUP BY order_region, market
)
SELECT
    order_region,
    market,
    total_orders,
    net_sales,
    total_profit
FROM region_sales
WHERE net_sales > (SELECT AVG(net_sales) FROM region_sales)
ORDER BY net_sales DESC;


-- ----------------------------------------------------------------------------
-- Q15. Payment type risk concentration (CTE + INNER JOIN)
-- Business Question: Which payment methods drive canceled & fraud orders?
-- Why it matters: Separates order counts and line-item sales cleanly via JOIN.
-- ----------------------------------------------------------------------------
WITH order_risk AS (
    SELECT
        type AS payment_type,
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT CASE WHEN order_status = 'CANCELED' THEN order_id END) AS canceled_orders,
        COUNT(DISTINCT CASE WHEN order_status = 'SUSPECTED_FRAUD' THEN order_id END) AS fraud_orders
    FROM dataco_cleaned
    GROUP BY type
),
payment_sales AS (
    SELECT
        type AS payment_type,
        ROUND(SUM(order_item_total), 2) AS net_sales
    FROM dataco_cleaned
    GROUP BY type
)
SELECT
    r.payment_type,
    r.total_orders,
    r.canceled_orders,
    r.fraud_orders,
    ROUND((r.canceled_orders + r.fraud_orders) / r.total_orders * 100, 2) AS cancel_fraud_pct,
    s.net_sales
FROM order_risk r
INNER JOIN payment_sales s
    ON r.payment_type = s.payment_type
ORDER BY cancel_fraud_pct DESC;


-- ----------------------------------------------------------------------------
-- Q16. Category net profit vs. gross loss rows (LEFT JOIN + COALESCE)
-- Business Question: For every category, how much loss is hidden inside it?
-- Why it matters: LEFT JOIN keeps ALL categories even if one has zero loss rows.
-- ----------------------------------------------------------------------------
WITH all_categories AS (
    SELECT
        category_name,
        ROUND(SUM(order_item_total), 2) AS net_sales,
        ROUND(SUM(order_profit_per_order), 2) AS net_profit
    FROM dataco_cleaned
    GROUP BY category_name
),
loss_only AS (
    SELECT
        category_name,
        COUNT(*) AS loss_rows,
        ROUND(SUM(order_profit_per_order), 2) AS gross_loss
    FROM dataco_cleaned
    WHERE is_loss = 1
    GROUP BY category_name
)
SELECT
    a.category_name,
    a.net_sales,
    a.net_profit,
    COALESCE(l.loss_rows, 0) AS loss_rows,
    COALESCE(l.gross_loss, 0.00) AS gross_loss
FROM all_categories a
LEFT JOIN loss_only l
    ON a.category_name = l.category_name
ORDER BY gross_loss ASC
LIMIT 12;


-- ============================================================================
-- SECTION C: OPTIONAL ADVANCED QUERIES (Window Functions)
-- Skip these if you are still getting comfortable with GROUP BY and JOINs!
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Q17. Rank regions by net sales (RANK)
-- Business Question: Where does each region rank in total revenue?
-- Why it matters: Adds a clear #1, #2, #3 ranking without collapsing rows.
-- ----------------------------------------------------------------------------
SELECT
    order_region,
    market,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    RANK() OVER (ORDER BY SUM(order_item_total) DESC) AS sales_rank
FROM dataco_cleaned
GROUP BY order_region, market
ORDER BY sales_rank
LIMIT 15;


-- ----------------------------------------------------------------------------
-- Q18. Monthly net sales & month-over-month change (LAG)
-- Business Question: How much did sales grow or drop compared to last month?
-- Why it matters: LAG() lets you spot sudden drops (like late-2017 basket shift).
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        order_month,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(order_item_total), 2) AS net_sales
    FROM dataco_cleaned
    GROUP BY order_month
)
SELECT
    order_month,
    total_orders,
    net_sales,
    LAG(net_sales) OVER (ORDER BY order_month) AS prev_month_sales,
    ROUND(
        (net_sales - LAG(net_sales) OVER (ORDER BY order_month))
        / LAG(net_sales) OVER (ORDER BY order_month) * 100,
        2
    ) AS mom_change_pct
FROM monthly_sales
ORDER BY order_month;
