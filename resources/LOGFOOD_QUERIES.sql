-- ============================================================================
-- Databricks Account Optimization — Logfood SQL Queries
-- All queries parameterized with {platform_account_id} and {customer_name}
-- Source: Validated against Campbell Soup engagement (April 2026)
-- Target: central-logfood-prodtools-azure-westus workspace
-- ============================================================================

-- ============================================================================
-- STEP 3: CONSUMPTION ANALYSIS
-- ============================================================================

-- 3A: SKU Breakdown (Last 12 Months)
-- Returns: discounted spend by SKU, DBUs, percentage of total
SELECT
    sku_name,
    SUM(usage_quantity) AS total_dbus,
    SUM(usage_amount_in_dollars) AS discounted_spend,
    ROUND(SUM(usage_amount_in_dollars) / total.total_spend * 100, 1) AS pct_of_total
FROM main.fin_live_gold.paid_usage_metering pum
CROSS JOIN (
    SELECT SUM(usage_amount_in_dollars) AS total_spend
    FROM main.fin_live_gold.paid_usage_metering
    WHERE platform_account_id = '{platform_account_id}'
      AND usage_date >= DATE_ADD(CURRENT_DATE(), -365)
) total
WHERE pum.platform_account_id = '{platform_account_id}'
  AND pum.usage_date >= DATE_ADD(CURRENT_DATE(), -365)
GROUP BY sku_name, total.total_spend
ORDER BY discounted_spend DESC;


-- 3B: Monthly Spend Trend (Last 12 Months)
-- Returns: monthly discounted spend, MoM growth percentage
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', usage_date) AS month,
        SUM(usage_amount_in_dollars) AS discounted_spend
    FROM main.fin_live_gold.paid_usage_metering
    WHERE platform_account_id = '{platform_account_id}'
      AND usage_date >= DATE_ADD(CURRENT_DATE(), -365)
    GROUP BY DATE_TRUNC('month', usage_date)
)
SELECT
    month,
    discounted_spend,
    ROUND(
        (discounted_spend - LAG(discounted_spend) OVER (ORDER BY month))
        / LAG(discounted_spend) OVER (ORDER BY month) * 100, 1
    ) AS mom_growth_pct
FROM monthly
ORDER BY month;


-- 3C: Workspace Breakdown (Last 6 Months)
-- Returns: spend per workspace, percentage of total
SELECT
    workspace_name,
    workspace_id,
    SUM(usage_amount_in_dollars) AS discounted_spend,
    ROUND(SUM(usage_amount_in_dollars) / total.total_spend * 100, 1) AS pct_of_total
FROM main.fin_live_gold.paid_usage_metering pum
CROSS JOIN (
    SELECT SUM(usage_amount_in_dollars) AS total_spend
    FROM main.fin_live_gold.paid_usage_metering
    WHERE platform_account_id = '{platform_account_id}'
      AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
) total
WHERE pum.platform_account_id = '{platform_account_id}'
  AND pum.usage_date >= DATE_ADD(CURRENT_DATE(), -180)
GROUP BY workspace_name, workspace_id, total.total_spend
ORDER BY discounted_spend DESC;


-- 3D: Product Type Breakdown (Last 6 Months, Annualized)
-- CRITICAL: Uses product_type, not just sku_name (prevents PredOpt misattribution)
-- See VALIDATION_CHECKS.md Rule #2
SELECT
    product_type,
    SUM(usage_amount_in_dollars) AS six_month_spend,
    SUM(usage_amount_in_dollars) * 2 AS annualized_spend,
    ROUND(SUM(usage_amount_in_dollars) / total.total_spend * 100, 1) AS pct_of_total
FROM main.fin_live_gold.paid_usage_metering pum
CROSS JOIN (
    SELECT SUM(usage_amount_in_dollars) AS total_spend
    FROM main.fin_live_gold.paid_usage_metering
    WHERE platform_account_id = '{platform_account_id}'
      AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
) total
WHERE pum.platform_account_id = '{platform_account_id}'
  AND pum.usage_date >= DATE_ADD(CURRENT_DATE(), -180)
GROUP BY product_type, total.total_spend
ORDER BY six_month_spend DESC;


-- 3E: Day-of-Week Spend Pattern (Last 6 Months)
-- Returns: weekday vs weekend average daily spend
SELECT
    CASE
        WHEN DAYOFWEEK(usage_date) IN (1, 7) THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    ROUND(AVG(daily_spend), 2) AS avg_daily_spend
FROM (
    SELECT
        usage_date,
        SUM(usage_amount_in_dollars) AS daily_spend
    FROM main.fin_live_gold.paid_usage_metering
    WHERE platform_account_id = '{platform_account_id}'
      AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
    GROUP BY usage_date
) daily
GROUP BY CASE WHEN DAYOFWEEK(usage_date) IN (1, 7) THEN 'Weekend' ELSE 'Weekday' END;


-- 3F: Serverless vs Classic Split (Last 6 Months)
-- Returns: serverless adoption percentage by workload type
SELECT
    CASE
        WHEN LOWER(sku_name) LIKE '%serverless%' THEN 'Serverless'
        ELSE 'Classic'
    END AS compute_type,
    SUM(usage_amount_in_dollars) AS discounted_spend,
    ROUND(SUM(usage_amount_in_dollars) / total.total_spend * 100, 1) AS pct_of_total
FROM main.fin_live_gold.paid_usage_metering pum
CROSS JOIN (
    SELECT SUM(usage_amount_in_dollars) AS total_spend
    FROM main.fin_live_gold.paid_usage_metering
    WHERE platform_account_id = '{platform_account_id}'
      AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
) total
WHERE pum.platform_account_id = '{platform_account_id}'
  AND pum.usage_date >= DATE_ADD(CURRENT_DATE(), -180)
GROUP BY CASE WHEN LOWER(sku_name) LIKE '%serverless%' THEN 'Serverless' ELSE 'Classic' END, total.total_spend
ORDER BY discounted_spend DESC;


-- 3G: Feature Adoption (Model Serving, Lakebase, FMs, Vector Search, etc.)
-- Returns: spend on platform features beyond core compute
SELECT
    product_type,
    SUM(usage_amount_in_dollars) AS six_month_spend,
    SUM(usage_amount_in_dollars) * 2 AS annualized_spend
FROM main.fin_live_gold.paid_usage_metering
WHERE platform_account_id = '{platform_account_id}'
  AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
  AND product_type NOT IN ('JOBS', 'SQL', 'ALL_PURPOSE', 'INTERACTIVE')
GROUP BY product_type
ORDER BY six_month_spend DESC;


-- ============================================================================
-- STEP 4: SQL WAREHOUSE AUDIT
-- ============================================================================

-- 4A: SQL Warehouse Inventory
-- Source: eng_dbsql.clusters (Logfood)
-- Returns: all SQL endpoints with size, autostop, status, query counts, latencies
SELECT
    c.workspace_id,
    c.endpoint_id,
    c.endpoint_name,
    c.cluster_size AS size,
    c.num_clusters AS workers,
    c.auto_stop_mins,
    c.state AS status,
    c.num_queries_28d AS queries_28d,
    ROUND(c.p50_latency_ms / 1000.0, 2) AS p50_latency_sec,
    ROUND(c.p90_latency_ms / 1000.0, 2) AS p90_latency_sec,
    c.cache_hit_rate_pct
FROM eng_dbsql.clusters c
WHERE c.platform_account_id = '{platform_account_id}'
ORDER BY c.num_queries_28d DESC;


-- 4B: SQL Warehouse Query Performance
-- Source: eng_dbsql.commands_v2 (Logfood)
-- Returns: query patterns by source (PowerBI, notebooks, Genie, etc.)
SELECT
    c.source AS query_source,
    COUNT(*) AS query_count,
    ROUND(SUM(c.dbu_cost), 2) AS dbu_cost,
    ROUND(AVG(c.duration_ms) / 1000.0, 2) AS avg_duration_sec,
    c.workspace_id
FROM eng_dbsql.commands_v2 c
WHERE c.platform_account_id = '{platform_account_id}'
  AND c.start_time >= DATE_ADD(CURRENT_DATE(), -28)
GROUP BY c.source, c.workspace_id
ORDER BY dbu_cost DESC;


-- 4C: SQL Warehouse Cost by Workspace (T91d)
-- Source: workspace_metrics (Logfood)
-- Returns: SQL spend per workspace, cost/query, endpoint counts
-- NOTE: "sql_serverless_gc_dollars" = General Compute, NOT garbage collection
-- See VALIDATION_CHECKS.md Rule #3
SELECT
    workspace_name,
    workspace_id,
    ROUND(sql_serverless_dollars, 2) AS sql_spend_t91d,
    total_queries_t91d,
    ROUND(sql_serverless_dollars / NULLIF(total_queries_t91d, 0), 4) AS cost_per_query,
    num_sql_endpoints
FROM workspace_metrics
WHERE platform_account_id = '{platform_account_id}'
ORDER BY sql_serverless_dollars DESC;


-- 4D: SQL Warehouse Idle Time Analysis
-- Returns: weekend vs weekday SQL spend ratio (high ratio = always-on warehouses)
WITH daily_sql AS (
    SELECT
        usage_date,
        DAYOFWEEK(usage_date) AS dow,
        SUM(usage_amount_in_dollars) AS daily_spend
    FROM main.fin_live_gold.paid_usage_metering
    WHERE platform_account_id = '{platform_account_id}'
      AND usage_date >= DATE_ADD(CURRENT_DATE(), -90)
      AND LOWER(sku_name) LIKE '%sql%'
    GROUP BY usage_date
)
SELECT
    CASE WHEN dow IN (1, 7) THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    ROUND(AVG(daily_spend), 2) AS avg_daily_sql_spend,
    COUNT(*) AS num_days
FROM daily_sql
GROUP BY CASE WHEN dow IN (1, 7) THEN 'Weekend' ELSE 'Weekday' END;


-- ============================================================================
-- STEP 5: MANAGED TABLE ANALYSIS
-- ============================================================================

-- 5A: Table Inventory (Managed vs External)
-- Source: mirror_table_mc_tables (Logfood)
-- Returns: counts of managed, external, views by format
SELECT
    table_type,
    data_source_format,
    COUNT(*) AS table_count,
    ROUND(COUNT(*) / total.total_count * 100, 1) AS pct_of_total
FROM mirror_table_mc_tables t
CROSS JOIN (
    SELECT COUNT(*) AS total_count
    FROM mirror_table_mc_tables
    WHERE platform_account_id = '{platform_account_id}'
) total
WHERE t.platform_account_id = '{platform_account_id}'
GROUP BY table_type, data_source_format, total.total_count
ORDER BY table_count DESC;


-- 5B: Managed Table Storage Analysis
-- Source: mirror_table_mc_tables (Logfood)
-- Returns: storage stats for managed tables
SELECT
    COUNT(*) AS managed_tables_with_size,
    ROUND(SUM(total_size_bytes) / (1024*1024*1024*1024.0), 2) AS total_storage_tb,
    ROUND(MAX(total_size_bytes) / (1024*1024*1024*1024.0), 2) AS largest_table_tb,
    ROUND(AVG(total_size_bytes) / (1024*1024*1024.0), 2) AS avg_table_size_gb,
    ROUND(PERCENTILE(total_size_bytes, 0.90) / (1024*1024*1024.0), 2) AS p90_table_size_gb,
    ROUND(PERCENTILE(total_size_bytes, 0.99) / (1024*1024*1024.0), 2) AS p99_table_size_gb
FROM mirror_table_mc_tables
WHERE platform_account_id = '{platform_account_id}'
  AND table_type = 'MANAGED'
  AND total_size_bytes IS NOT NULL
  AND total_size_bytes > 0;


-- 5C: Top Tables by Size (for VACUUM prioritization)
-- Returns: largest managed tables, whether VACUUM has been run
SELECT
    catalog_name,
    schema_name,
    table_name,
    ROUND(total_size_bytes / (1024*1024*1024.0), 2) AS size_gb,
    last_vacuum_time,
    last_optimize_time,
    predictive_optimization_enabled
FROM mirror_table_mc_tables
WHERE platform_account_id = '{platform_account_id}'
  AND table_type = 'MANAGED'
  AND total_size_bytes IS NOT NULL
ORDER BY total_size_bytes DESC
LIMIT 20;


-- 5D: Predictive Optimization Coverage
-- Source: insights_by_workspaces_v4 (Logfood)
-- CRITICAL: PO cost is the ACTUAL cost from product_type filtering, not the SKU total
-- See VALIDATION_CHECKS.md Rule #2
SELECT
    workspace_name,
    po_enabled_table_count,
    total_managed_table_count,
    ROUND(po_enabled_table_count / NULLIF(total_managed_table_count, 0) * 100, 1) AS po_coverage_pct,
    po_monthly_cost_dollars
FROM insights_by_workspaces_v4
WHERE platform_account_id = '{platform_account_id}';


-- 5E: Table Maintenance Coverage (VACUUM, Clustering)
-- Returns: maintenance feature adoption rates
SELECT
    COUNT(*) AS total_managed,
    SUM(CASE WHEN last_vacuum_time IS NOT NULL THEN 1 ELSE 0 END) AS vacuum_count,
    ROUND(SUM(CASE WHEN last_vacuum_time IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS vacuum_pct,
    SUM(CASE WHEN liquid_clustering_enabled = true THEN 1 ELSE 0 END) AS clustering_count,
    ROUND(SUM(CASE WHEN liquid_clustering_enabled = true THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS clustering_pct,
    SUM(CASE WHEN predictive_optimization_enabled = true THEN 1 ELSE 0 END) AS po_count,
    ROUND(SUM(CASE WHEN predictive_optimization_enabled = true THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS po_pct
FROM mirror_table_mc_tables
WHERE platform_account_id = '{platform_account_id}'
  AND table_type = 'MANAGED';


-- 5F: Lakehouse Maturity Score
-- Source: gold_lakehouse_scores (Logfood)
-- Returns: overall platform maturity metrics
SELECT *
FROM gold_lakehouse_scores
WHERE platform_account_id = '{platform_account_id}';


-- 5G: UC Revenue & Managed Tables Penetration
-- Source: insights_by_workspaces_v4 (Logfood)
-- Returns: UC revenue percentage, managed table revenue percentage
SELECT
    workspace_name,
    uc_revenue_pct,
    managed_table_revenue_pct,
    total_weekly_revenue
FROM insights_by_workspaces_v4
WHERE platform_account_id = '{platform_account_id}'
ORDER BY total_weekly_revenue DESC;


-- ============================================================================
-- STEP 6: CLASSIC JOBS ANALYSIS
-- ============================================================================

-- 6A: Classic vs Serverless Jobs Split (Last 6 Months)
-- Returns: monthly trend of classic vs serverless jobs spend
SELECT
    DATE_TRUNC('month', usage_date) AS month,
    CASE
        WHEN LOWER(sku_name) LIKE '%serverless%' THEN 'Serverless Jobs'
        ELSE 'Classic Jobs'
    END AS compute_type,
    SUM(usage_amount_in_dollars) AS discounted_spend
FROM main.fin_live_gold.paid_usage_metering
WHERE platform_account_id = '{platform_account_id}'
  AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
  AND product_type = 'JOBS'
GROUP BY DATE_TRUNC('month', usage_date),
    CASE WHEN LOWER(sku_name) LIKE '%serverless%' THEN 'Serverless Jobs' ELSE 'Classic Jobs' END
ORDER BY month, compute_type;


-- 6B: Classic Jobs Annual Spend (for savings calculation)
-- Returns: annualized classic jobs spend
SELECT
    SUM(usage_amount_in_dollars) AS six_month_classic_spend,
    SUM(usage_amount_in_dollars) * 2 AS annualized_classic_spend
FROM main.fin_live_gold.paid_usage_metering
WHERE platform_account_id = '{platform_account_id}'
  AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
  AND product_type = 'JOBS'
  AND LOWER(sku_name) NOT LIKE '%serverless%';


-- 6C: Serverless Jobs Migration Progress
-- Returns: serverless as % of total jobs spend, monthly
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', usage_date) AS month,
        SUM(CASE WHEN LOWER(sku_name) LIKE '%serverless%' THEN usage_amount_in_dollars ELSE 0 END) AS serverless_spend,
        SUM(usage_amount_in_dollars) AS total_jobs_spend
    FROM main.fin_live_gold.paid_usage_metering
    WHERE platform_account_id = '{platform_account_id}'
      AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
      AND product_type = 'JOBS'
    GROUP BY DATE_TRUNC('month', usage_date)
)
SELECT
    month,
    serverless_spend,
    total_jobs_spend,
    ROUND(serverless_spend / NULLIF(total_jobs_spend, 0) * 100, 1) AS serverless_pct
FROM monthly
ORDER BY month;


-- ============================================================================
-- SUPPLEMENTAL: PREDICTIVE OPTIMIZATION VERIFICATION
-- ============================================================================

-- PREDOPT: Verify actual PredOpt cost (prevent 380x overcount)
-- CRITICAL: Must filter by product_type, NOT just sku_name
-- See VALIDATION_CHECKS.md Rule #2 and Appendix_PredOpt_Correction.md
SELECT
    DATE_TRUNC('month', usage_date) AS month,
    product_type,
    SUM(usage_amount_in_dollars) AS monthly_spend
FROM main.fin_live_gold.paid_usage_metering
WHERE platform_account_id = '{platform_account_id}'
  AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
  AND sku_name LIKE '%SERVERLESS%COMPUTE%'
GROUP BY DATE_TRUNC('month', usage_date), product_type
ORDER BY month, monthly_spend DESC;


-- ============================================================================
-- SUPPLEMENTAL: STORAGE COST VERIFICATION
-- ============================================================================

-- STORAGE: Verify storage costs (usually negligible)
-- See VALIDATION_CHECKS.md Rule #4
SELECT
    sku_name,
    SUM(usage_amount_in_dollars) AS six_month_spend,
    SUM(usage_amount_in_dollars) * 2 AS annualized_spend
FROM main.fin_live_gold.paid_usage_metering
WHERE platform_account_id = '{platform_account_id}'
  AND usage_date >= DATE_ADD(CURRENT_DATE(), -180)
  AND LOWER(sku_name) LIKE '%storage%'
GROUP BY sku_name
ORDER BY six_month_spend DESC;
