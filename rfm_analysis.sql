-- ================================================
-- PROJECT: RFM Customer Segmentation Analysis
-- Author: Rushil Beladiya
-- Date: May 2026
-- Dataset: E-Commerce Data (Kaggle) - 541,909 rows
-- Tools: SQLite / sqliteonline.com
-- ================================================


-- ================================================
-- STEP 1: DATA EXPLORATION
-- ================================================

-- Preview the dataset
SELECT * FROM data LIMIT 5;

-- Check total rows and data quality
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN c7 IS NULL OR c7 = '' THEN 1 ELSE 0 END) AS null_customerID,
    SUM(CASE WHEN CAST(c4 AS REAL) <= 0 THEN 1 ELSE 0 END) AS negative_quantity,
    SUM(CASE WHEN CAST(c6 AS REAL) <= 0 THEN 1 ELSE 0 END) AS zero_price,
    SUM(CASE WHEN c1 LIKE 'C%' THEN 1 ELSE 0 END) AS cancellations
FROM data
WHERE c1 != 'InvoiceNo';

-- Check date range
SELECT 
    MIN(c5) AS earliest_date,
    MAX(c5) AS latest_date
FROM data
WHERE c1 != 'InvoiceNo';


-- ================================================
-- STEP 2: DATA CLEANING
-- ================================================

-- Preview clean data
SELECT 
    c7 AS customer_id,
    c5 AS invoice_date,
    c1 AS invoice_no,
    CAST(c4 AS REAL) AS quantity,
    CAST(c6 AS REAL) AS unit_price,
    CAST(c4 AS REAL) * CAST(c6 AS REAL) AS revenue
FROM data
WHERE c1 != 'InvoiceNo'
AND c7 != '' AND c7 IS NOT NULL
AND CAST(c4 AS REAL) > 0
AND CAST(c6 AS REAL) > 0
AND c1 NOT LIKE 'C%'
LIMIT 10;


-- ================================================
-- STEP 3: RFM ANALYSIS — TOP 20 CUSTOMERS
-- ================================================

WITH clean_data AS (
    SELECT 
        c7 AS customer_id,
        c5 AS invoice_date,
        c1 AS invoice_no,
        CAST(c4 AS REAL) AS quantity,
        CAST(c6 AS REAL) AS unit_price,
        CAST(c4 AS REAL) * CAST(c6 AS REAL) AS revenue
    FROM data
    WHERE c1 != 'InvoiceNo'
    AND c7 != '' AND c7 IS NOT NULL
    AND CAST(c4 AS REAL) > 0
    AND CAST(c6 AS REAL) > 0
    AND c1 NOT LIKE 'C%'
),
rfm_base AS (
    SELECT 
        customer_id,
        MAX(invoice_date) AS last_purchase_date,
        COUNT(DISTINCT invoice_no) AS frequency,
        ROUND(SUM(revenue), 2) AS monetary
    FROM clean_data
    GROUP BY customer_id
),
rfm_scored AS (
    SELECT 
        customer_id,
        last_purchase_date,
        frequency,
        monetary,
        CASE 
            WHEN last_purchase_date >= '9/1/2011' THEN 4
            WHEN last_purchase_date >= '6/1/2011' THEN 3
            WHEN last_purchase_date >= '3/1/2011' THEN 2
            ELSE 1
        END AS recency_score,
        CASE 
            WHEN frequency >= 50 THEN 4
            WHEN frequency >= 20 THEN 3
            WHEN frequency >= 5  THEN 2
            ELSE 1
        END AS frequency_score,
        CASE 
            WHEN monetary >= 10000 THEN 4
            WHEN monetary >= 3000  THEN 3
            WHEN monetary >= 1000  THEN 2
            ELSE 1
        END AS monetary_score
    FROM rfm_base
)
SELECT 
    customer_id,
    last_purchase_date,
    frequency,
    monetary,
    recency_score,
    frequency_score,
    monetary_score,
    (recency_score + frequency_score + monetary_score) AS rfm_total,
    CASE 
        WHEN (recency_score + frequency_score + monetary_score) >= 10 THEN 'Champion'
        WHEN (recency_score + frequency_score + monetary_score) >= 8  THEN 'Loyal Customer'
        WHEN (recency_score + frequency_score + monetary_score) >= 6  THEN 'Potential Loyalist'
        WHEN (recency_score + frequency_score + monetary_score) >= 4  THEN 'New Customer'
        ELSE 'At Risk'
    END AS customer_segment
FROM rfm_scored
ORDER BY rfm_total DESC
LIMIT 20;


-- ================================================
-- STEP 4: CUSTOMER SEGMENT DISTRIBUTION
-- ================================================

WITH clean_data AS (
    SELECT 
        c7 AS customer_id,
        c5 AS invoice_date,
        c1 AS invoice_no,
        CAST(c4 AS REAL) * CAST(c6 AS REAL) AS revenue
    FROM data
    WHERE c1 != 'InvoiceNo'
    AND c7 != '' AND c7 IS NOT NULL
    AND CAST(c4 AS REAL) > 0
    AND CAST(c6 AS REAL) > 0
    AND c1 NOT LIKE 'C%'
),
rfm_base AS (
    SELECT 
        customer_id,
        MAX(invoice_date) AS last_purchase_date,
        COUNT(DISTINCT invoice_no) AS frequency,
        ROUND(SUM(revenue), 2) AS monetary
    FROM clean_data
    GROUP BY customer_id
),
rfm_scored AS (
    SELECT 
        customer_id,
        CASE 
            WHEN last_purchase_date >= '9/1/2011' THEN 4
            WHEN last_purchase_date >= '6/1/2011' THEN 3
            WHEN last_purchase_date >= '3/1/2011' THEN 2
            ELSE 1
        END AS recency_score,
        CASE 
            WHEN frequency >= 50 THEN 4
            WHEN frequency >= 20 THEN 3
            WHEN frequency >= 5  THEN 2
            ELSE 1
        END AS frequency_score,
        CASE 
            WHEN monetary >= 10000 THEN 4
            WHEN monetary >= 3000  THEN 3
            WHEN monetary >= 1000  THEN 2
            ELSE 1
        END AS monetary_score
    FROM rfm_base
),
segmented AS (
    SELECT 
        customer_id,
        (recency_score + frequency_score + monetary_score) AS rfm_total,
        CASE 
            WHEN (recency_score + frequency_score + monetary_score) >= 10 THEN 'Champion'
            WHEN (recency_score + frequency_score + monetary_score) >= 8  THEN 'Loyal Customer'
            WHEN (recency_score + frequency_score + monetary_score) >= 6  THEN 'Potential Loyalist'
            WHEN (recency_score + frequency_score + monetary_score) >= 4  THEN 'New Customer'
            ELSE 'At Risk'
        END AS customer_segment
    FROM rfm_scored
)
SELECT 
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS percentage
FROM segmented
GROUP BY customer_segment
ORDER BY total_customers DESC;


-- ================================================
-- STEP 5: REVENUE BREAKDOWN BY SEGMENT
-- ================================================

WITH clean_data AS (
    SELECT 
        c7 AS customer_id,
        c5 AS invoice_date,
        c1 AS invoice_no,
        CAST(c4 AS REAL) * CAST(c6 AS REAL) AS revenue
    FROM data
    WHERE c1 != 'InvoiceNo'
    AND c7 != '' AND c7 IS NOT NULL
    AND CAST(c4 AS REAL) > 0
    AND CAST(c6 AS REAL) > 0
    AND c1 NOT LIKE 'C%'
),
rfm_base AS (
    SELECT 
        customer_id,
        MAX(invoice_date) AS last_purchase_date,
        COUNT(DISTINCT invoice_no) AS frequency,
        ROUND(SUM(revenue), 2) AS monetary
    FROM clean_data
    GROUP BY customer_id
),
rfm_scored AS (
    SELECT 
        customer_id,
        monetary,
        frequency,
        CASE 
            WHEN last_purchase_date >= '9/1/2011' THEN 4
            WHEN last_purchase_date >= '6/1/2011' THEN 3
            WHEN last_purchase_date >= '3/1/2011' THEN 2
            ELSE 1
        END AS recency_score,
        CASE 
            WHEN frequency >= 50 THEN 4
            WHEN frequency >= 20 THEN 3
            WHEN frequency >= 5  THEN 2
            ELSE 1
        END AS frequency_score,
        CASE 
            WHEN monetary >= 10000 THEN 4
            WHEN monetary >= 3000  THEN 3
            WHEN monetary >= 1000  THEN 2
            ELSE 1
        END AS monetary_score
    FROM rfm_base
)
SELECT 
    CASE 
        WHEN (recency_score + frequency_score + monetary_score) >= 10 THEN 'Champion'
        WHEN (recency_score + frequency_score + monetary_score) >= 8  THEN 'Loyal Customer'
        WHEN (recency_score + frequency_score + monetary_score) >= 6  THEN 'Potential Loyalist'
        WHEN (recency_score + frequency_score + monetary_score) >= 4  THEN 'New Customer'
        ELSE 'At Risk'
    END AS customer_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(monetary), 2) AS avg_revenue,
    ROUND(AVG(frequency), 1) AS avg_orders,
    ROUND(SUM(monetary), 2) AS total_revenue
FROM rfm_scored
GROUP BY customer_segment
ORDER BY total_revenue DESC;
