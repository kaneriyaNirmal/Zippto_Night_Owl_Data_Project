/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Analytical Views and Business Logic
 SCRIPT        : 10_Analytical_Views.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 OBJECTIVE
 -------------------------------------------------------------------------------
 Establish a reusable analytical layer containing consistent business
 definitions for revenue analysis, operational performance, customer behaviour,
 experiment evaluation and Power BI reporting.

 ANALYTICAL PRINCIPLES
 -------------------------------------------------------------------------------
 - Use cleaned and validated core tables.
 - Preserve original order-level grain.
 - Attribute refunds to original orders.
 - Exclude cancelled orders from realized financial metrics.
 - Use IST timestamps for all temporal calculations.
 - Define night as 00:00 inclusive to 04:00 exclusive.
 - Define launch as 28 September 2026.
 - Preserve zero-order customers in experiment analysis.
 - Preserve zero-order store-nights in operating analysis.
 - Avoid premature rounding during financial calculations.

 OBSERVATION WINDOW
 -------------------------------------------------------------------------------
 Start Date  : 2026-08-03
 Launch Date : 2026-09-28
 End Date    : 2026-11-22

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--GO


-- ============================================================================
-- STEP 1: ANALYTICAL READINESS VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Validation_Checks,

--    SUM(
--        CASE
--            WHEN validation_status = 'PASS'
--                THEN 1 ELSE 0
--        END
--    ) AS Passed_Checks,

--    SUM(
--        CASE
--            WHEN validation_status = 'FAIL'
--                THEN 1 ELSE 0
--        END
--    ) AS Failed_Checks,

--    CASE
--        WHEN COUNT_BIG(*) = 19
--         AND SUM(
--                CASE
--                    WHEN validation_status = 'PASS'
--                        THEN 1 ELSE 0
--                END
--             ) = 19

--            THEN 'READY FOR ANALYTICAL MODEL'

--        ELSE 'REVIEW REQUIRED'

--    END AS Analytical_Status

--FROM audit.vw_quality_control;


-- ============================================================================
-- STEP 2: MASTER ENRICHED ORDER VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_order_enriched

--AS

--SELECT

--    ---------------------------------------------------------------
--    -- 01. Order identifiers
--    ---------------------------------------------------------------

--    o.order_id,

--    o.customer_id,

--    o.store_id,

--    o.rider_id,

--    ---------------------------------------------------------------
--    -- 02. Geographical attributes
--    ---------------------------------------------------------------

--    o.order_city,

--    c.customer_city,

--    s.store_city,

--    r.rider_city,

--    s.night_enabled AS store_night_enabled,

--    ---------------------------------------------------------------
--    -- 03. Customer attributes
--    ---------------------------------------------------------------

--    c.signup_date,

--    c.signup_year,

--    c.signup_month,

--    c.tenure_at_launch_days,

--    DATEDIFF(
--        DAY,
--        c.signup_date,
--        o.order_date
--    ) AS customer_tenure_days,

--    ---------------------------------------------------------------
--    -- 04. Date attributes
--    ---------------------------------------------------------------

--    o.created_at_ist,

--    o.order_date,

--    d.date_key,

--    d.calendar_year,

--    d.calendar_quarter,

--    d.quarter_label,

--    d.month_number,

--    d.month_name,

--    d.month_short_name,

--    d.year_month,

--    d.year_month_sort,

--    d.day_of_month,

--    d.day_of_week,

--    d.day_name,

--    d.day_short_name,

--    d.is_weekend,

--    d.day_type,

--    ---------------------------------------------------------------
--    -- 05. Weekly attributes
--    ---------------------------------------------------------------

--    d.week_start_date,

--    d.week_end_date,

--    d.observation_week,

--    d.observation_week_label,

--    d.experiment_week,

--    d.experiment_week_label,

--    d.days_since_launch,

--    d.launch_period,

--    d.is_post_launch,

--    ---------------------------------------------------------------
--    -- 06. Hourly attributes
--    ---------------------------------------------------------------

--    o.[hour],

--    rc.hour_label,

--    rc.hour_band,

--    rc.hour_band_sort,

--    o.is_night,

--    CASE
--        WHEN o.is_night = 1
--            THEN 'Night'
--        ELSE 'Day'
--    END AS time_segment,

--    ---------------------------------------------------------------
--    -- 07. Order status
--    ---------------------------------------------------------------

--    o.[status],

--    CAST(
--        CASE
--            WHEN o.[status] = 'DELIVERED'
--                THEN 1 ELSE 0
--        END
--        AS BIT
--    ) AS is_delivered,

--    CAST(
--        CASE
--            WHEN o.[status] = 'CANCELLED'
--                THEN 1 ELSE 0
--        END
--        AS BIT
--    ) AS is_cancelled,

--    ---------------------------------------------------------------
--    -- 08. Delivery performance
--    ---------------------------------------------------------------

--    o.promised_minutes,

--    o.delivered_minutes,

--    o.on_time,

--    CASE
--        WHEN o.[status] = 'DELIVERED'

--            THEN o.delivered_minutes
--                 - o.promised_minutes

--        ELSE NULL

--    END AS delivery_variance_minutes,

--    CASE
--        WHEN o.[status] = 'CANCELLED'
--            THEN NULL

--        WHEN o.delivered_minutes > o.promised_minutes

--            THEN o.delivered_minutes
--                 - o.promised_minutes

--        ELSE 0

--    END AS delay_minutes,

--    CASE
--        WHEN o.[status] = 'CANCELLED'
--            THEN 'Not Applicable'

--        WHEN o.delivered_minutes <= o.promised_minutes
--            THEN 'On Time'

--        ELSE 'Late'

--    END AS delivery_performance,

--    ---------------------------------------------------------------
--    -- 09. Original quoted financial values
--    ---------------------------------------------------------------

--    o.gmv AS quoted_gmv,

--    o.discount AS quoted_discount,

--    o.delivery_fee AS quoted_delivery_fee,

--    o.promo_code,

--    CAST(
--        CASE
--            WHEN o.discount > 0
--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS is_promo_applied,

--    CAST(
--        CASE
--            WHEN o.delivery_fee = 0
--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS has_zero_delivery_fee,

--    ---------------------------------------------------------------
--    -- 10. Delivered financial values
--    ---------------------------------------------------------------

--    CASE
--        WHEN o.[status] = 'DELIVERED'
--            THEN o.gmv
--        ELSE 0
--    END AS gmv,

--    CASE
--        WHEN o.[status] = 'DELIVERED'
--            THEN o.discount
--        ELSE 0
--    END AS discount,

--    CASE
--        WHEN o.[status] = 'DELIVERED'
--            THEN o.delivery_fee
--        ELSE 0
--    END AS delivery_fee,

--    CASE
--        WHEN o.[status] = 'DELIVERED'
--            THEN o.gmv - o.discount
--        ELSE 0
--    END AS discounted_basket_value,

--    CASE
--        WHEN o.[status] = 'DELIVERED'

--            THEN o.gmv
--                 - o.discount
--                 + o.delivery_fee

--        ELSE 0

--    END AS estimated_payment_before_refund,

--    ---------------------------------------------------------------
--    -- 11. Refund attributes
--    ---------------------------------------------------------------

--    o.is_refunded,

--    o.refund_amount,

--    CASE
--        WHEN o.[status] = 'DELIVERED'
--            THEN o.gmv - o.refund_amount
--        ELSE 0
--    END AS net_gmv,

--    CASE
--        WHEN o.[status] = 'DELIVERED'

--            THEN o.gmv
--                 - o.discount
--                 - o.refund_amount

--        ELSE 0

--    END AS discounted_gmv_after_refund,

--    CASE
--        WHEN o.[status] = 'DELIVERED'

--            THEN o.gmv
--                 - o.discount
--                 + o.delivery_fee
--                 - o.refund_amount

--        ELSE 0

--    END AS estimated_payment_after_refund,

--    ---------------------------------------------------------------
--    -- 12. Operational costs
--    ---------------------------------------------------------------

--    o.rider_cost,

--    rc.rider_cost_per_order
--        AS scheduled_rider_cost,

--    ---------------------------------------------------------------
--    -- 13. Experiment allocation
--    ---------------------------------------------------------------

--    e.experiment_group,

--    e.is_treatment,

--    e.assigned_at,

--    CAST(
--        CASE
--            WHEN d.is_post_launch = 1

--             AND o.order_date >= e.assigned_at

--             AND o.is_night = 1

--             AND s.night_enabled = 1

--                THEN 1 ELSE 0

--        END AS BIT
--    ) AS is_experiment_eligible_night_order,

--    ---------------------------------------------------------------
--    -- 14. Statistical quality flags
--    ---------------------------------------------------------------

--    o.is_gmv_outlier,

--    o.is_delivery_outlier

--FROM core.fact_orders AS o

--INNER JOIN core.dim_customers AS c
--    ON o.customer_id = c.customer_id

--INNER JOIN core.dim_stores AS s
--    ON o.store_id = s.store_id

--LEFT JOIN core.dim_riders AS r
--    ON o.rider_id = r.rider_id

--INNER JOIN core.dim_date AS d
--    ON o.order_date = d.calendar_date

--INNER JOIN core.dim_rider_cost AS rc
--    ON o.[hour] = rc.[hour]

--INNER JOIN core.experiment_assignment AS e
--    ON o.customer_id = e.customer_id;
--GO


-- ============================================================================
-- STEP 3: ENRICHED ORDER SAMPLE INSPECTION
-- ============================================================================

--SELECT TOP (20)
--    *

--FROM analytics.vw_order_enriched

--ORDER BY
--    created_at_ist,
--    order_id;


-- Inspect sample delivered night orders
--SELECT TOP (20)
--    order_id,

--    customer_id,

--    order_city,

--    store_id,

--    created_at_ist,

--    [hour],

--    hour_band,

--    time_segment,

--    experiment_group,

--    gmv,

--    discount,

--    delivery_fee,

--    refund_amount,

--    net_gmv,

--    rider_cost,

--    promised_minutes,

--    delivered_minutes,

--    delivery_performance

--FROM analytics.vw_order_enriched

--WHERE is_delivered = 1

--  AND is_night = 1

--  AND is_post_launch = 1

--ORDER BY created_at_ist;


-- Inspect cancelled orders
--SELECT TOP (20)
--    order_id,

--    [status],

--    quoted_gmv,

--    gmv,

--    quoted_discount,

--    discount,

--    quoted_delivery_fee,

--    delivery_fee,

--    net_gmv,

--    rider_cost,

--    delivery_performance

--FROM analytics.vw_order_enriched

--WHERE is_cancelled = 1

--ORDER BY quoted_gmv DESC;



-- ============================================================================
-- STEP 4: ENRICHED VIEW RECONCILIATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Enriched_Rows,

--    COUNT(DISTINCT order_id)
--        AS Unique_Order_IDs,

--    COUNT_BIG(*) - COUNT(DISTINCT order_id)
--        AS Duplicate_Order_Rows,

--    (
--        SELECT COUNT_BIG(*)
--        FROM core.fact_orders
--    ) - COUNT_BIG(*)
--        AS Row_Difference,

--    SUM(CAST(is_delivered AS INT))
--        AS Delivered_Orders,

--    SUM(CAST(is_cancelled AS INT))
--        AS Cancelled_Orders,

--    SUM(CAST(is_refunded AS INT))
--        AS Refunded_Orders,

--    SUM(gmv) AS Total_GMV,

--    SUM(discount) AS Total_Discount,

--    SUM(delivery_fee) AS Total_Delivery_Fee,

--    SUM(refund_amount) AS Total_Refund,

--    SUM(net_gmv) AS Total_Net_GMV

--FROM analytics.vw_order_enriched;



-- ============================================================================
-- STEP 5: DELIVERED ORDERS VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_delivered_orders

--AS

--SELECT
--    *

--FROM analytics.vw_order_enriched

--WHERE [status] = 'DELIVERED';
--GO


-- Validate the view
--SELECT
--    COUNT_BIG(*) AS Delivered_Orders,

--    COUNT(DISTINCT order_id)
--        AS Unique_Orders,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Customers,

--    COUNT(DISTINCT order_city)
--        AS Cities,

--    COUNT(DISTINCT store_id)
--        AS Active_Stores,

--    SUM(gmv) AS Total_GMV,

--    SUM(refund_amount) AS Total_Refund,

--    SUM(net_gmv) AS Net_GMV,

--    CAST(
--        AVG(gmv)
--        AS DECIMAL(18,2)
--    ) AS AOV

--FROM analytics.vw_delivered_orders;


-- ============================================================================
-- STEP 6: POST-LAUNCH DELIVERED ORDERS VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_post_launch_orders

--AS

--SELECT
--    *

--FROM analytics.vw_delivered_orders

--WHERE is_post_launch = 1;
--GO


-- Validate the observation window
--SELECT
--    MIN(order_date) AS First_Order_Date,

--    MAX(order_date) AS Last_Order_Date,

--    COUNT(DISTINCT order_date)
--        AS Active_Days,

--    COUNT(DISTINCT experiment_week)
--        AS Experiment_Weeks,

--    COUNT_BIG(*) AS Delivered_Orders,

--    COUNT(DISTINCT customer_id)
--        AS Active_Customers,

--    SUM(gmv) AS Total_GMV,

--    SUM(discount) AS Total_Discount,

--    SUM(delivery_fee) AS Total_Delivery_Fee,

--    SUM(refund_amount) AS Total_Refund,

--    SUM(net_gmv) AS Net_GMV

--FROM analytics.vw_post_launch_orders;


-- ============================================================================
-- STEP 7: POST-LAUNCH NIGHT ORDERS VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_night_orders

--AS

--SELECT
--    *

--FROM analytics.vw_post_launch_orders

--WHERE is_night = 1;
--GO


-- Validate the night population
--SELECT
--    COUNT_BIG(*) AS Night_Orders,

--    COUNT(DISTINCT customer_id)
--        AS Night_Customers,

--    COUNT(DISTINCT store_id)
--        AS Active_Night_Stores,

--    COUNT(DISTINCT order_city)
--        AS Active_Cities,

--    COUNT(DISTINCT order_date)
--        AS Active_Nights,

--    MIN([hour]) AS Minimum_Hour,

--    MAX([hour]) AS Maximum_Hour,

--    SUM(gmv) AS Night_GMV,

--    SUM(refund_amount) AS Night_Refund,

--    SUM(net_gmv) AS Night_Net_GMV,

--    CAST(
--        AVG(gmv)
--        AS DECIMAL(18,2)
--    ) AS Night_AOV,

--    SUM(
--        CASE
--            WHEN store_night_enabled = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Disabled_Store_Orders

--FROM analytics.vw_night_orders;


-- ============================================================================
-- STEP 8: POST-LAUNCH DAY ORDERS VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_day_orders

--AS

--SELECT
--    *

--FROM analytics.vw_post_launch_orders

--WHERE is_night = 0;
--GO


-- Validate the day population
--SELECT
--    COUNT_BIG(*) AS Day_Orders,

--    COUNT(DISTINCT customer_id)
--        AS Day_Customers,

--    COUNT(DISTINCT store_id)
--        AS Active_Day_Stores,

--    COUNT(DISTINCT order_city)
--        AS Active_Cities,

--    COUNT(DISTINCT order_date)
--        AS Active_Days,

--    MIN([hour]) AS Minimum_Order_Hour,

--    MAX([hour]) AS Maximum_Order_Hour,

--    SUM(gmv) AS Day_GMV,

--    SUM(refund_amount) AS Day_Refund,

--    SUM(net_gmv) AS Day_Net_GMV,

--    CAST(
--        AVG(gmv)
--        AS DECIMAL(18,2)
--    ) AS Day_AOV

--FROM analytics.vw_day_orders;



-- ============================================================================
-- STEP 9: ANALYTICAL POPULATION RECONCILIATION
-- ============================================================================

--WITH Population_Counts AS
--(
--    SELECT
--        (
--            SELECT COUNT_BIG(*)
--            FROM analytics.vw_delivered_orders
--        ) AS All_Deliveries,

--        (
--            SELECT COUNT_BIG(*)
--            FROM analytics.vw_delivered_orders

--            WHERE is_post_launch = 0
--        ) AS Pre_Launch_Deliveries,

--        (
--            SELECT COUNT_BIG(*)
--            FROM analytics.vw_post_launch_orders
--        ) AS Post_Launch_Deliveries,

--        (
--            SELECT COUNT_BIG(*)
--            FROM analytics.vw_night_orders
--        ) AS Night_Deliveries,

--        (
--            SELECT COUNT_BIG(*)
--            FROM analytics.vw_day_orders
--        ) AS Day_Deliveries
--)

--SELECT
--    *,

--    All_Deliveries
--        - Pre_Launch_Deliveries
--        - Post_Launch_Deliveries
--        AS Launch_Population_Difference,

--    Post_Launch_Deliveries
--        - Night_Deliveries
--        - Day_Deliveries
--        AS Time_Segment_Difference,

--    CASE
--        WHEN All_Deliveries =
--             Pre_Launch_Deliveries
--             + Post_Launch_Deliveries

--         AND Post_Launch_Deliveries =
--             Night_Deliveries
--             + Day_Deliveries

--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Population_Counts;



-- ============================================================================
-- STEP 10: NIGHT VS DAY OPERATIONAL COMPARISON
-- ============================================================================

--SELECT
--    time_segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Customers,

--    CAST(
--        100.0 * COUNT_BIG(*) /
--        SUM(COUNT_BIG(*)) OVER ()
--        AS DECIMAL(10,2)
--    ) AS Order_Share_Percentage,

--    SUM(gmv) AS Total_GMV,

--    SUM(net_gmv) AS Net_GMV,

--    CAST(
--        AVG(gmv)
--        AS DECIMAL(18,2)
--    ) AS AOV,

--    CAST(
--        AVG(delivered_minutes)
--        AS DECIMAL(10,2)
--    ) AS Average_Delivery_Minutes,

--    CAST(
--        AVG(
--            CAST(promised_minutes AS DECIMAL(10,2))
--        )
--        AS DECIMAL(10,2)
--    ) AS Average_Promised_Minutes,

--    CAST(
--        100.0 *
--        SUM(CAST(on_time AS INT))
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS On_Time_Percentage,

--    CAST(
--        100.0 * SUM(refund_amount)
--        / NULLIF(SUM(gmv), 0)

--        AS DECIMAL(10,2)
--    ) AS Refund_Rate_Percentage,

--    CAST(
--        AVG(rider_cost)
--        AS DECIMAL(18,2)
--    ) AS Average_Rider_Cost

--FROM analytics.vw_post_launch_orders

--GROUP BY time_segment

--ORDER BY time_segment DESC;


-- ============================================================================
-- STEP 11: COMPLETE STORE NIGHT ACTIVITY VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_store_night_activity

--AS

--WITH Store_Night_Calendar AS
--(
--    SELECT
--        s.store_id,

--        s.store_city,

--        d.calendar_date AS operating_date,

--        d.observation_week,

--        d.experiment_week,

--        d.experiment_week_label,

--        d.week_start_date,

--        d.week_end_date,

--        d.day_name,

--        d.day_of_week,

--        d.is_weekend,

--        d.day_type

--    FROM core.dim_stores AS s

--    CROSS JOIN core.dim_date AS d

--    WHERE s.night_enabled = 1

--      AND d.is_post_launch = 1
--),

--Night_Activity AS
--(
--    SELECT
--        store_id,

--        order_date,

--        COUNT_BIG(*) AS night_orders,

--        COUNT(DISTINCT customer_id)
--            AS unique_customers,

--        SUM(gmv) AS total_gmv,

--        SUM(discount) AS total_discount,

--        SUM(delivery_fee) AS total_delivery_fee,

--        SUM(refund_amount) AS total_refund,

--        SUM(net_gmv) AS net_gmv,

--        SUM(rider_cost) AS total_rider_cost,

--        SUM(CAST(on_time AS INT))
--            AS on_time_orders,

--        SUM(CAST(is_refunded AS INT))
--            AS refunded_orders,

--        AVG(delivered_minutes)
--            AS average_delivery_minutes

--    FROM analytics.vw_night_orders

--    GROUP BY
--        store_id,
--        order_date
--)

--SELECT
--    c.store_id,

--    c.store_city,

--    c.operating_date,

--    c.observation_week,

--    c.experiment_week,

--    c.experiment_week_label,

--    c.week_start_date,

--    c.week_end_date,

--    c.day_name,

--    c.day_of_week,

--    c.is_weekend,

--    c.day_type,

--    COALESCE(n.night_orders, 0)
--        AS night_orders,

--    COALESCE(n.unique_customers, 0)
--        AS unique_customers,

--    COALESCE(n.total_gmv, 0)
--        AS total_gmv,

--    COALESCE(n.total_discount, 0)
--        AS total_discount,

--    COALESCE(n.total_delivery_fee, 0)
--        AS total_delivery_fee,

--    COALESCE(n.total_refund, 0)
--        AS total_refund,

--    COALESCE(n.net_gmv, 0)
--        AS net_gmv,

--    COALESCE(n.total_rider_cost, 0)
--        AS total_rider_cost,

--    COALESCE(n.on_time_orders, 0)
--        AS on_time_orders,

--    COALESCE(n.refunded_orders, 0)
--        AS refunded_orders,

--    n.average_delivery_minutes,

--    CAST(
--        CASE
--            WHEN COALESCE(n.night_orders, 0) = 0
--                THEN 1
--            ELSE 0
--        END AS BIT
--    ) AS is_zero_order_night

--FROM Store_Night_Calendar AS c

--LEFT JOIN Night_Activity AS n
--    ON c.store_id = n.store_id

--   AND c.operating_date = n.order_date;
--GO



-- ============================================================================
-- STEP 12: STORE NIGHT ACTIVITY VALIDATION
-- ============================================================================

--SELECT
--    COALESCE(store_city, 'TOTAL') AS City,

--    COUNT(DISTINCT store_id)
--        AS Night_Enabled_Stores,

--    COUNT_BIG(*) AS Eligible_Store_Nights,

--    SUM(CAST(is_zero_order_night AS INT))
--        AS Zero_Order_Nights,

--    SUM(night_orders) AS Night_Orders,

--    MIN(night_orders)
--        AS Minimum_Orders_Per_Night,

--    MAX(night_orders)
--        AS Maximum_Orders_Per_Night,

--    CAST(
--        AVG(CAST(night_orders AS DECIMAL(18,2)))
--        AS DECIMAL(18,2)
--    ) AS Average_Orders_Per_Store_Night,

--    SUM(total_gmv) AS Total_GMV,

--    SUM(net_gmv) AS Net_GMV,

--    SUM(total_rider_cost) AS Total_Rider_Cost

--FROM analytics.vw_store_night_activity

--GROUP BY ROLLUP(store_city)

--ORDER BY
--    GROUPING(store_city),
--    store_city;


-- Validate store-night uniqueness
--SELECT
--    store_id,

--    operating_date,

--    COUNT_BIG(*) AS Duplicate_Records

--FROM analytics.vw_store_night_activity

--GROUP BY
--    store_id,
--    operating_date

--HAVING COUNT_BIG(*) > 1;



-- ============================================================================
-- STEP 13: STORE NIGHT AGGREGATION RECONCILIATION
-- ============================================================================

--WITH Order_Level AS
--(
--    SELECT
--        COUNT_BIG(*) AS Night_Orders,

--        SUM(gmv) AS GMV,

--        SUM(discount) AS Discount,

--        SUM(delivery_fee) AS Delivery_Fee,

--        SUM(refund_amount) AS Refund,

--        SUM(rider_cost) AS Rider_Cost

--    FROM analytics.vw_night_orders
--),

--Store_Level AS
--(
--    SELECT
--        SUM(night_orders) AS Night_Orders,

--        SUM(total_gmv) AS GMV,

--        SUM(total_discount) AS Discount,

--        SUM(total_delivery_fee) AS Delivery_Fee,

--        SUM(total_refund) AS Refund,

--        SUM(total_rider_cost) AS Rider_Cost

--    FROM analytics.vw_store_night_activity
--)

--SELECT
--    o.Night_Orders - s.Night_Orders
--        AS Order_Difference,

--    o.GMV - s.GMV
--        AS GMV_Difference,

--    o.Discount - s.Discount
--        AS Discount_Difference,

--    o.Delivery_Fee - s.Delivery_Fee
--        AS Fee_Difference,

--    o.Refund - s.Refund
--        AS Refund_Difference,

--    o.Rider_Cost - s.Rider_Cost
--        AS Rider_Cost_Difference,

--    CASE
--        WHEN o.Night_Orders = s.Night_Orders

--         AND o.GMV = s.GMV

--         AND o.Discount = s.Discount

--         AND o.Delivery_Fee = s.Delivery_Fee

--         AND o.Refund = s.Refund

--         AND o.Rider_Cost = s.Rider_Cost

--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Order_Level AS o

--CROSS JOIN Store_Level AS s;



-- ============================================================================
-- STEP 14: CUSTOMER ACTIVITY VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_customer_activity

--AS

--WITH Customer_Aggregation AS
--(
--    SELECT
--        customer_id,

--        COUNT_BIG(*) AS total_delivered_orders,

--        MIN(order_date) AS first_order_date,

--        MAX(order_date) AS last_order_date,

--        COUNT(DISTINCT order_date)
--            AS active_order_days,

--        SUM(gmv) AS lifetime_observed_gmv,

--        SUM(net_gmv) AS lifetime_observed_net_gmv,

--        SUM(refund_amount)
--            AS lifetime_observed_refund,

--        SUM(
--            CASE
--                WHEN is_post_launch = 0
--                    THEN 1 ELSE 0
--            END
--        ) AS pre_launch_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                    THEN 1 ELSE 0
--            END
--        ) AS post_launch_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 0
--                 AND is_night = 0
--                    THEN 1 ELSE 0
--            END
--        ) AS pre_launch_day_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 0
--                    THEN 1 ELSE 0
--            END
--        ) AS post_launch_day_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1
--                    THEN 1 ELSE 0
--            END
--        ) AS post_launch_night_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1
--                    THEN gmv ELSE 0
--            END
--        ) AS post_launch_night_gmv,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 0
--                    THEN gmv ELSE 0
--            END
--        ) AS post_launch_day_gmv,

--        MIN(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1
--                    THEN order_date
--            END
--        ) AS first_night_order_date,

--        MAX(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1
--                    THEN order_date
--            END
--        ) AS last_night_order_date,

--        COUNT(
--            DISTINCT CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1
--                    THEN order_date
--            END
--        ) AS active_night_dates,

--        COUNT(
--            DISTINCT CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1
--                    THEN experiment_week
--            END
--        ) AS active_night_weeks

--    FROM analytics.vw_delivered_orders

--    GROUP BY customer_id
--)

--SELECT
--    c.customer_id,

--    c.customer_city,

--    c.signup_date,

--    c.tenure_at_launch_days,

--    e.experiment_group,

--    e.is_treatment,

--    e.assigned_at,

--    COALESCE(a.total_delivered_orders, 0)
--        AS total_delivered_orders,

--    a.first_order_date,

--    a.last_order_date,

--    COALESCE(a.active_order_days, 0)
--        AS active_order_days,

--    COALESCE(a.lifetime_observed_gmv, 0)
--        AS lifetime_observed_gmv,

--    COALESCE(a.lifetime_observed_net_gmv, 0)
--        AS lifetime_observed_net_gmv,

--    COALESCE(a.lifetime_observed_refund, 0)
--        AS lifetime_observed_refund,

--    COALESCE(a.pre_launch_orders, 0)
--        AS pre_launch_orders,

--    COALESCE(a.post_launch_orders, 0)
--        AS post_launch_orders,

--    COALESCE(a.pre_launch_day_orders, 0)
--        AS pre_launch_day_orders,

--    COALESCE(a.post_launch_day_orders, 0)
--        AS post_launch_day_orders,

--    COALESCE(a.post_launch_night_orders, 0)
--        AS post_launch_night_orders,

--    COALESCE(a.post_launch_night_gmv, 0)
--        AS post_launch_night_gmv,

--    COALESCE(a.post_launch_day_gmv, 0)
--        AS post_launch_day_gmv,

--    a.first_night_order_date,

--    a.last_night_order_date,

--    COALESCE(a.active_night_dates, 0)
--        AS active_night_dates,

--    COALESCE(a.active_night_weeks, 0)
--        AS active_night_weeks,

--    COALESCE(a.post_launch_day_orders, 0)
--        - COALESCE(a.pre_launch_day_orders, 0)
--        AS daytime_order_change,

--    CAST(
--        CASE
--            WHEN COALESCE(
--                a.total_delivered_orders, 0
--            ) >= 1

--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS is_active_customer,

--    CAST(
--        CASE
--            WHEN COALESCE(
--                a.post_launch_night_orders, 0
--            ) >= 1

--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS is_night_customer,

--    CAST(
--        CASE
--            WHEN COALESCE(
--                a.post_launch_night_orders, 0
--            ) >= 2

--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS is_repeat_night_customer,

--    CASE
--        WHEN COALESCE(
--            a.post_launch_orders, 0
--        ) = 0

--            THEN 'Inactive Post-Launch'

--        WHEN COALESCE(
--            a.post_launch_night_orders, 0
--        ) = 0

--            THEN 'Day Only'

--        WHEN COALESCE(
--            a.post_launch_day_orders, 0
--        ) = 0

--            THEN 'Night Only'

--        ELSE 'Day and Night'

--    END AS customer_activity_segment,

--    CASE
--        WHEN COALESCE(
--            a.post_launch_night_orders, 0
--        ) = 0

--            THEN 'No Night Orders'

--        WHEN a.post_launch_night_orders = 1
--            THEN 'One Night Order'

--        WHEN a.post_launch_night_orders BETWEEN 2 AND 3
--            THEN '2-3 Night Orders'

--        WHEN a.post_launch_night_orders BETWEEN 4 AND 5
--            THEN '4-5 Night Orders'

--        ELSE '6+ Night Orders'

--    END AS night_frequency_segment

--FROM core.dim_customers AS c

--INNER JOIN core.experiment_assignment AS e
--    ON c.customer_id = e.customer_id

--LEFT JOIN Customer_Aggregation AS a
--    ON c.customer_id = a.customer_id;
--GO


-- ============================================================================
-- STEP 15: CUSTOMER ACTIVITY VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Customers,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Customers,

--    SUM(CAST(is_active_customer AS INT))
--        AS Customers_With_Deliveries,

--    SUM(
--        CASE WHEN is_active_customer = 0
--            THEN 1 ELSE 0 END
--    ) AS Customers_Without_Deliveries,

--    SUM(CAST(is_night_customer AS INT))
--        AS Night_Customers,

--    SUM(CAST(is_repeat_night_customer AS INT))
--        AS Repeat_Night_Customers,

--    SUM(
--        CASE
--            WHEN post_launch_night_orders = 1
--                THEN 1 ELSE 0
--        END
--    ) AS One_Time_Night_Customers,

--    SUM(total_delivered_orders)
--        AS Total_Delivered_Orders,

--    SUM(pre_launch_orders)
--        AS Total_Pre_Launch_Orders,

--    SUM(post_launch_orders)
--        AS Total_Post_Launch_Orders,

--    SUM(post_launch_night_orders)
--        AS Total_Night_Orders,

--    SUM(post_launch_day_orders)
--        AS Total_Day_Orders,

--    CAST(
--        100.0 *
--        SUM(CAST(is_repeat_night_customer AS INT))
--        /
--        NULLIF(
--            SUM(CAST(is_night_customer AS INT)),
--            0
--        )

--        AS DECIMAL(10,2)
--    ) AS Night_Repeat_Rate_Percentage

--FROM analytics.vw_customer_activity;


-- ============================================================================
-- STEP 16: CUSTOMER ACTIVITY SEGMENTATION
-- ============================================================================

--SELECT
--    customer_activity_segment,

--    COUNT_BIG(*) AS Total_Customers,

--    CAST(
--        100.0 * COUNT_BIG(*) /
--        SUM(COUNT_BIG(*)) OVER ()

--        AS DECIMAL(10,2)
--    ) AS Customer_Percentage,

--    SUM(pre_launch_day_orders)
--        AS Pre_Launch_Day_Orders,

--    SUM(post_launch_day_orders)
--        AS Post_Launch_Day_Orders,

--    SUM(post_launch_night_orders)
--        AS Post_Launch_Night_Orders,

--    CAST(
--        AVG(
--            CAST(
--                pre_launch_day_orders AS DECIMAL(18,4)
--            )
--        )
--        AS DECIMAL(18,2)
--    ) AS Average_Pre_Launch_Day_Orders,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_day_orders AS DECIMAL(18,4)
--            )
--        )
--        AS DECIMAL(18,2)
--    ) AS Average_Post_Launch_Day_Orders,

--    CAST(
--        AVG(
--            CAST(
--                daytime_order_change AS DECIMAL(18,4)
--            )
--        )
--        AS DECIMAL(18,2)
--    ) AS Average_Daytime_Order_Change

--FROM analytics.vw_customer_activity

--GROUP BY customer_activity_segment

--ORDER BY Total_Customers DESC;


-- Inspect night ordering frequency
--SELECT
--    night_frequency_segment,

--    COUNT_BIG(*) AS Customers,

--    SUM(post_launch_night_orders)
--        AS Night_Orders,

--    SUM(post_launch_night_gmv)
--        AS Night_GMV,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_night_orders
--                AS DECIMAL(18,4)
--            )
--        )
--        AS DECIMAL(18,2)
--    ) AS Orders_Per_Customer

--FROM analytics.vw_customer_activity

--GROUP BY night_frequency_segment

--ORDER BY MIN(post_launch_night_orders);


-- ============================================================================
-- STEP 17: INTENTION-TO-TREAT EXPERIMENT POPULATION
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_experiment_population

--AS

--WITH User_Metrics AS
--(
--    SELECT
--        customer_id,

--        -----------------------------------------------------------
--        -- Pre-launch activity
--        -----------------------------------------------------------

--        SUM(
--            CASE
--                WHEN is_post_launch = 0
--                    THEN 1 ELSE 0
--            END
--        ) AS baseline_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 0
--                    THEN gmv ELSE 0
--            END
--        ) AS baseline_gmv,

--        SUM(
--            CASE
--                WHEN is_post_launch = 0
--                    THEN net_gmv ELSE 0
--            END
--        ) AS baseline_net_gmv,

--        -----------------------------------------------------------
--        -- Post-launch overall activity
--        -----------------------------------------------------------

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                    THEN 1 ELSE 0
--            END
--        ) AS post_launch_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                    THEN gmv ELSE 0
--            END
--        ) AS post_launch_gmv,

--        -----------------------------------------------------------
--        -- Post-launch night activity
--        -----------------------------------------------------------

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1

--                    THEN 1 ELSE 0
--            END
--        ) AS night_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1

--                    THEN gmv ELSE 0
--            END
--        ) AS night_gmv,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1

--                    THEN discount ELSE 0
--            END
--        ) AS night_discount,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1

--                    THEN delivery_fee ELSE 0
--            END
--        ) AS night_delivery_fee,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1

--                    THEN refund_amount ELSE 0
--            END
--        ) AS night_refund,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1

--                    THEN net_gmv ELSE 0
--            END
--        ) AS night_net_gmv,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 1

--                    THEN rider_cost ELSE 0
--            END
--        ) AS night_rider_cost,

--        -----------------------------------------------------------
--        -- Post-launch day activity
--        -----------------------------------------------------------

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 0

--                    THEN 1 ELSE 0
--            END
--        ) AS day_orders,

--        SUM(
--            CASE
--                WHEN is_post_launch = 1
--                 AND is_night = 0

--                    THEN gmv ELSE 0
--            END
--        ) AS day_gmv

--    FROM analytics.vw_delivered_orders

--    GROUP BY customer_id
--)

--SELECT
--    e.customer_id,

--    e.experiment_group,

--    e.is_treatment,

--    e.assigned_at,

--    c.customer_city,

--    c.signup_date,

--    c.tenure_at_launch_days,

--    COALESCE(m.baseline_orders, 0)
--        AS baseline_orders,

--    COALESCE(m.baseline_gmv, 0)
--        AS baseline_gmv,

--    COALESCE(m.baseline_net_gmv, 0)
--        AS baseline_net_gmv,

--    COALESCE(m.post_launch_orders, 0)
--        AS post_launch_orders,

--    COALESCE(m.post_launch_gmv, 0)
--        AS post_launch_gmv,

--    COALESCE(m.night_orders, 0)
--        AS night_orders,

--    COALESCE(m.night_gmv, 0)
--        AS night_gmv,

--    COALESCE(m.night_discount, 0)
--        AS night_discount,

--    COALESCE(m.night_delivery_fee, 0)
--        AS night_delivery_fee,

--    COALESCE(m.night_refund, 0)
--        AS night_refund,

--    COALESCE(m.night_net_gmv, 0)
--        AS night_net_gmv,

--    COALESCE(m.night_rider_cost, 0)
--        AS night_rider_cost,

--    COALESCE(m.day_orders, 0)
--        AS day_orders,

--    COALESCE(m.day_gmv, 0)
--        AS day_gmv,

--    CAST(
--        CASE
--            WHEN COALESCE(m.baseline_orders, 0) > 0
--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS baseline_active,

--    CAST(
--        CASE
--            WHEN COALESCE(m.post_launch_orders, 0) > 0
--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS post_launch_converted,

--    CAST(
--        CASE
--            WHEN COALESCE(m.night_orders, 0) > 0
--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS night_converted,

--    CAST(
--        CASE
--            WHEN COALESCE(m.night_orders, 0) >= 2
--                THEN 1 ELSE 0
--        END AS BIT
--    ) AS night_repeat_customer

--FROM core.experiment_assignment AS e

--INNER JOIN core.dim_customers AS c
--    ON e.customer_id = c.customer_id

--LEFT JOIN User_Metrics AS m
--    ON e.customer_id = m.customer_id;
--GO


-- ============================================================================
-- STEP 18: EXPERIMENT POPULATION RECONCILIATION
-- ============================================================================

--SELECT
--    COALESCE(experiment_group, 'TOTAL')
--        AS Experiment_Group,

--    COUNT_BIG(*) AS Assigned_Users,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Users,

--    SUM(CAST(baseline_active AS INT))
--        AS Baseline_Active_Users,

--    SUM(CAST(post_launch_converted AS INT))
--        AS Post_Launch_Active_Users,

--    SUM(CAST(night_converted AS INT))
--        AS Night_Converted_Users,

--    SUM(
--        CASE
--            WHEN night_orders = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Zero_Night_Order_Users,

--    SUM(CAST(night_repeat_customer AS INT))
--        AS Night_Repeat_Users,

--    SUM(night_orders)
--        AS Total_Night_Orders,

--    SUM(day_orders)
--        AS Total_Day_Orders,

--    SUM(post_launch_orders)
--        AS Total_Post_Launch_Orders

--FROM analytics.vw_experiment_population

--GROUP BY ROLLUP(experiment_group)

--ORDER BY
--    GROUPING(experiment_group),
--    experiment_group;


-- ============================================================================
-- STEP 19: PRELIMINARY EXPERIMENT PERFORMANCE
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Assigned_Users,

--    SUM(CAST(night_converted AS INT))
--        AS Converted_Users,

--    SUM(night_orders)
--        AS Night_Orders,

--    CAST(
--        100.0 *
--        SUM(CAST(night_converted AS INT))
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,4)
--    ) AS Night_Conversion_Percentage,

--    CAST(
--        AVG(
--            CAST(night_orders AS DECIMAL(18,8))
--        )
--        AS DECIMAL(18,6)
--    ) AS Night_Orders_Per_Assigned_User,

--    CAST(
--        1.0 * SUM(night_orders)
--        /
--        NULLIF(
--            SUM(CAST(night_converted AS INT)),
--            0
--        )

--        AS DECIMAL(18,4)
--    ) AS Orders_Per_Converted_User,

--    CAST(
--        SUM(night_gmv)
--        / NULLIF(SUM(night_orders), 0)

--        AS DECIMAL(18,2)
--    ) AS Night_AOV,

--    SUM(night_gmv)
--        AS Total_Night_GMV,

--    SUM(night_delivery_fee)
--        AS Total_Night_Delivery_Fees,

--    SUM(night_refund)
--        AS Total_Night_Refund,

--    CAST(
--        100.0 * SUM(night_refund)
--        / NULLIF(SUM(night_gmv), 0)

--        AS DECIMAL(10,2)
--    ) AS Refund_Rate_Percentage

--FROM analytics.vw_experiment_population

--GROUP BY experiment_group

--ORDER BY experiment_group;


-- Calculate the relative lift independently
--WITH Experiment_Metrics AS
--(
--    SELECT
--        experiment_group,

--        AVG(
--            CAST(night_orders AS DECIMAL(20,10))
--        ) AS orders_per_assigned_user

--    FROM analytics.vw_experiment_population

--    GROUP BY experiment_group
--),

--Experiment_Comparison AS
--(
--    SELECT
--        MAX(
--            CASE
--                WHEN experiment_group = 'free_delivery'

--                    THEN orders_per_assigned_user
--            END
--        ) AS treatment_frequency,

--        MAX(
--            CASE
--                WHEN experiment_group = 'control'

--                    THEN orders_per_assigned_user
--            END
--        ) AS control_frequency

--    FROM Experiment_Metrics
--)

--SELECT
--    CAST(
--        treatment_frequency AS DECIMAL(18,6)
--    ) AS Free_Delivery_Frequency,

--    CAST(
--        control_frequency AS DECIMAL(18,6)
--    ) AS Control_Frequency,

--    CAST(
--        treatment_frequency - control_frequency
--        AS DECIMAL(18,6)
--    ) AS Absolute_Increment,

--    CAST(
--        100.0 *
--        (
--            treatment_frequency /
--            NULLIF(control_frequency, 0)
--            - 1
--        )

--        AS DECIMAL(18,4)
--    ) AS Relative_Lift_Percentage

--FROM Experiment_Comparison;



-- ============================================================================
-- STEP 20: EXPERIMENT IMPLEMENTATION VALIDATION
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Night_Orders,

--    SUM(
--        CASE WHEN delivery_fee = 0
--            THEN 1 ELSE 0 END
--    ) AS Zero_Fee_Orders,

--    SUM(
--        CASE WHEN delivery_fee > 0
--            THEN 1 ELSE 0 END
--    ) AS Paid_Fee_Orders,

--    SUM(
--        CASE
--            WHEN experiment_group = 'free_delivery'
--             AND delivery_fee <> 0

--                THEN 1 ELSE 0
--        END
--    ) AS Treatment_Charged_Fee,

--    SUM(
--        CASE
--            WHEN experiment_group = 'control'
--             AND delivery_fee = 0

--                THEN 1 ELSE 0
--        END
--    ) AS Control_Received_Zero_Fee,

--    SUM(
--        CASE
--            WHEN order_date < assigned_at
--                THEN 1 ELSE 0
--        END
--    ) AS Orders_Before_Assignment,

--    SUM(delivery_fee)
--        AS Delivery_Fee_Collected,

--    CAST(
--        AVG(delivery_fee)
--        AS DECIMAL(18,2)
--    ) AS Average_Delivery_Fee

--FROM analytics.vw_night_orders

--GROUP BY experiment_group

--ORDER BY experiment_group;


-- Check for fee waivers outside the experiment window
--SELECT
--    launch_period,

--    time_segment,

--    experiment_group,

--    COUNT_BIG(*) AS Delivered_Orders,

--    SUM(
--        CASE WHEN delivery_fee = 0
--            THEN 1 ELSE 0 END
--    ) AS Zero_Fee_Orders,

--    SUM(
--        CASE
--            WHEN delivery_fee = 0

--             AND NOT
--             (
--                 is_post_launch = 1
--                 AND is_night = 1
--                 AND is_treatment = 1
--             )

--                THEN 1 ELSE 0
--        END
--    ) AS Unexpected_Zero_Fee_Orders

--FROM analytics.vw_delivered_orders

--GROUP BY
--    launch_period,
--    time_segment,
--    experiment_group

--ORDER BY
--    launch_period,
--    time_segment,
--    experiment_group;


-- ============================================================================
-- STEP 21: DAILY PERFORMANCE VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_daily_performance

--AS

--WITH Daily_Orders AS
--(
--    SELECT
--        order_date,

--        COUNT_BIG(*) AS delivered_orders,

--        COUNT(DISTINCT customer_id)
--            AS unique_customers,

--        SUM(
--            CASE WHEN is_night = 1
--                THEN 1 ELSE 0 END
--        ) AS night_orders,

--        SUM(
--            CASE WHEN is_night = 0
--                THEN 1 ELSE 0 END
--        ) AS day_orders,

--        SUM(gmv) AS total_gmv,

--        SUM(discount) AS total_discount,

--        SUM(delivery_fee) AS total_delivery_fee,

--        SUM(refund_amount) AS total_refund,

--        SUM(net_gmv) AS net_gmv,

--        SUM(rider_cost) AS total_rider_cost,

--        SUM(CAST(on_time AS INT))
--            AS on_time_orders,

--        SUM(CAST(is_refunded AS INT))
--            AS refunded_orders,

--        SUM(
--            CASE WHEN is_night = 1
--                THEN gmv ELSE 0 END
--        ) AS night_gmv,

--        SUM(
--            CASE WHEN is_night = 0
--                THEN gmv ELSE 0 END
--        ) AS day_gmv,

--        AVG(delivered_minutes)
--            AS average_delivery_minutes

--    FROM analytics.vw_delivered_orders

--    GROUP BY order_date
--)

--SELECT
--    d.calendar_date AS order_date,

--    d.day_name,

--    d.day_of_week,

--    d.is_weekend,

--    d.day_type,

--    d.year_month,

--    d.week_start_date,

--    d.week_end_date,

--    d.observation_week,

--    d.observation_week_label,

--    d.experiment_week,

--    d.experiment_week_label,

--    d.launch_period,

--    d.is_post_launch,

--    d.days_since_launch,

--    COALESCE(a.delivered_orders, 0)
--        AS delivered_orders,

--    COALESCE(a.unique_customers, 0)
--        AS unique_customers,

--    COALESCE(a.night_orders, 0)
--        AS night_orders,

--    COALESCE(a.day_orders, 0)
--        AS day_orders,

--    COALESCE(a.total_gmv, 0)
--        AS total_gmv,

--    COALESCE(a.total_discount, 0)
--        AS total_discount,

--    COALESCE(a.total_delivery_fee, 0)
--        AS total_delivery_fee,

--    COALESCE(a.total_refund, 0)
--        AS total_refund,

--    COALESCE(a.net_gmv, 0)
--        AS net_gmv,

--    COALESCE(a.total_rider_cost, 0)
--        AS total_rider_cost,

--    COALESCE(a.on_time_orders, 0)
--        AS on_time_orders,

--    COALESCE(a.refunded_orders, 0)
--        AS refunded_orders,

--    COALESCE(a.night_gmv, 0)
--        AS night_gmv,

--    COALESCE(a.day_gmv, 0)
--        AS day_gmv,

--    a.average_delivery_minutes,

--    CAST(
--        a.total_gmv /
--        NULLIF(a.delivered_orders, 0)

--        AS DECIMAL(18,4)
--    ) AS aov,

--    CAST(
--        100.0 * a.on_time_orders /
--        NULLIF(a.delivered_orders, 0)

--        AS DECIMAL(10,4)
--    ) AS on_time_percentage,

--    CAST(
--        100.0 * a.total_refund /
--        NULLIF(a.total_gmv, 0)

--        AS DECIMAL(10,4)
--    ) AS refund_rate_percentage,

--    CAST(
--        100.0 * a.night_orders /
--        NULLIF(a.delivered_orders, 0)

--        AS DECIMAL(10,4)
--    ) AS night_order_share_percentage

--FROM core.dim_date AS d

--LEFT JOIN Daily_Orders AS a
--    ON d.calendar_date = a.order_date;
--GO


-- ============================================================================
-- STEP 22: DAILY PERFORMANCE VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Calendar_Days,

--    COUNT(DISTINCT order_date)
--        AS Unique_Dates,

--    MIN(order_date) AS First_Date,

--    MAX(order_date) AS Last_Date,

--    SUM(delivered_orders)
--        AS Delivered_Orders,

--    SUM(day_orders) AS Day_Orders,

--    SUM(night_orders) AS Night_Orders,

--    SUM(total_gmv) AS Total_GMV,

--    SUM(total_refund) AS Total_Refund,

--    SUM(net_gmv) AS Total_Net_GMV,

--    SUM(on_time_orders) AS On_Time_Orders,

--    SUM(
--        CASE WHEN delivered_orders = 0
--            THEN 1 ELSE 0 END
--    ) AS Zero_Order_Days

--FROM analytics.vw_daily_performance;



-- Inspect the launch transition
--SELECT
--    order_date,

--    day_name,

--    observation_week,

--    experiment_week,

--    launch_period,

--    delivered_orders,

--    day_orders,

--    night_orders,

--    night_order_share_percentage,

--    total_gmv,

--    aov,

--    on_time_percentage

--FROM analytics.vw_daily_performance

--WHERE order_date BETWEEN '20260921' AND '20261004'

--ORDER BY order_date;



-- ============================================================================
-- STEP 23: WEEKLY PERFORMANCE VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_weekly_performance

--AS

--WITH Calendar_Weeks AS
--(
--    SELECT
--        observation_week,

--        observation_week_label,

--        experiment_week,

--        experiment_week_label,

--        launch_period,

--        is_post_launch,

--        MIN(calendar_date) AS week_start_date,

--        MAX(calendar_date) AS week_end_date,

--        COUNT_BIG(*) AS observed_days

--    FROM core.dim_date

--    GROUP BY
--        observation_week,
--        observation_week_label,
--        experiment_week,
--        experiment_week_label,
--        launch_period,
--        is_post_launch
--),

--Weekly_Orders AS
--(
--    SELECT
--        observation_week,

--        COUNT_BIG(*) AS delivered_orders,

--        COUNT(DISTINCT customer_id)
--            AS unique_customers,

--        COUNT(
--            DISTINCT CASE
--                WHEN is_night = 1
--                    THEN customer_id
--            END
--        ) AS unique_night_customers,

--        SUM(
--            CASE WHEN is_night = 1
--                THEN 1 ELSE 0 END
--        ) AS night_orders,

--        SUM(
--            CASE WHEN is_night = 0
--                THEN 1 ELSE 0 END
--        ) AS day_orders,

--        SUM(gmv) AS total_gmv,

--        SUM(net_gmv) AS net_gmv,

--        SUM(discount) AS total_discount,

--        SUM(delivery_fee) AS total_delivery_fee,

--        SUM(refund_amount) AS total_refund,

--        SUM(rider_cost) AS total_rider_cost,

--        SUM(CAST(on_time AS INT))
--            AS on_time_orders,

--        SUM(CAST(is_refunded AS INT))
--            AS refunded_orders,

--        SUM(
--            CASE WHEN is_night = 1
--                THEN gmv ELSE 0 END
--        ) AS night_gmv,

--        SUM(
--            CASE WHEN is_night = 0
--                THEN gmv ELSE 0 END
--        ) AS day_gmv,

--        AVG(delivered_minutes)
--            AS average_delivery_minutes

--    FROM analytics.vw_delivered_orders

--    GROUP BY observation_week
--)

--SELECT
--    c.observation_week,

--    c.observation_week_label,

--    c.experiment_week,

--    c.experiment_week_label,

--    c.week_start_date,

--    c.week_end_date,

--    c.observed_days,

--    c.launch_period,

--    c.is_post_launch,

--    COALESCE(w.delivered_orders, 0)
--        AS delivered_orders,

--    COALESCE(w.unique_customers, 0)
--        AS unique_customers,

--    COALESCE(w.unique_night_customers, 0)
--        AS unique_night_customers,

--    COALESCE(w.night_orders, 0)
--        AS night_orders,

--    COALESCE(w.day_orders, 0)
--        AS day_orders,

--    COALESCE(w.total_gmv, 0)
--        AS total_gmv,

--    COALESCE(w.net_gmv, 0)
--        AS net_gmv,

--    COALESCE(w.total_discount, 0)
--        AS total_discount,

--    COALESCE(w.total_delivery_fee, 0)
--        AS total_delivery_fee,

--    COALESCE(w.total_refund, 0)
--        AS total_refund,

--    COALESCE(w.total_rider_cost, 0)
--        AS total_rider_cost,

--    COALESCE(w.on_time_orders, 0)
--        AS on_time_orders,

--    COALESCE(w.refunded_orders, 0)
--        AS refunded_orders,

--    COALESCE(w.night_gmv, 0)
--        AS night_gmv,

--    COALESCE(w.day_gmv, 0)
--        AS day_gmv,

--    w.average_delivery_minutes,

--    CAST(
--        w.total_gmv /
--        NULLIF(w.delivered_orders, 0)

--        AS DECIMAL(18,4)
--    ) AS aov,

--    CAST(
--        100.0 * w.on_time_orders /
--        NULLIF(w.delivered_orders, 0)

--        AS DECIMAL(10,4)
--    ) AS on_time_percentage,

--    CAST(
--        100.0 * w.total_refund /
--        NULLIF(w.total_gmv, 0)

--        AS DECIMAL(10,4)
--    ) AS refund_rate_percentage,

--    CAST(
--        100.0 * w.night_orders /
--        NULLIF(w.delivered_orders, 0)

--        AS DECIMAL(10,4)
--    ) AS night_order_share_percentage,

--    CAST(
--        1.0 * w.delivered_orders /
--        NULLIF(w.unique_customers, 0)

--        AS DECIMAL(18,4)
--    ) AS orders_per_active_customer

--FROM Calendar_Weeks AS c

--LEFT JOIN Weekly_Orders AS w
--    ON c.observation_week = w.observation_week;
--GO



-- ============================================================================
-- STEP 24: WEEKLY BUSINESS PERFORMANCE
-- ============================================================================

--SELECT
--    observation_week,

--    experiment_week,

--    week_start_date,

--    week_end_date,

--    launch_period,

--    delivered_orders,

--    day_orders,

--    night_orders,

--    unique_customers,

--    unique_night_customers,

--    CAST(total_gmv AS DECIMAL(18,2))
--        AS GMV,

--    CAST(net_gmv AS DECIMAL(18,2))
--        AS Net_GMV,

--    CAST(aov AS DECIMAL(18,2))
--        AS AOV,

--    CAST(
--        night_order_share_percentage
--        AS DECIMAL(10,2)
--    ) AS Night_Order_Share,

--    CAST(
--        on_time_percentage
--        AS DECIMAL(10,2)
--    ) AS On_Time_Percentage,

--    CAST(
--        refund_rate_percentage
--        AS DECIMAL(10,2)
--    ) AS Refund_Rate

--FROM analytics.vw_weekly_performance

--ORDER BY observation_week;


-- ============================================================================
-- STEP 25: WEEK OVER WEEK NIGHT DEMAND TREND
-- ============================================================================

--WITH Weekly_Trend AS
--(
--    SELECT
--        experiment_week,

--        week_start_date,

--        week_end_date,

--        night_orders,

--        unique_night_customers,

--        night_gmv,

--        night_order_share_percentage,

--        LAG(night_orders) OVER
--        (
--            ORDER BY experiment_week
--        ) AS previous_week_orders,

--        LAG(unique_night_customers) OVER
--        (
--            ORDER BY experiment_week
--        ) AS previous_week_customers,

--        LAG(night_gmv) OVER
--        (
--            ORDER BY experiment_week
--        ) AS previous_week_gmv

--    FROM analytics.vw_weekly_performance

--    WHERE is_post_launch = 1
--)

--SELECT
--    experiment_week,

--    week_start_date,

--    week_end_date,

--    night_orders,

--    previous_week_orders,

--    night_orders - previous_week_orders
--        AS Absolute_Order_Change,

--    CAST(
--        100.0 *
--        (night_orders - previous_week_orders)
--        / NULLIF(previous_week_orders, 0)

--        AS DECIMAL(10,2)
--    ) AS Order_Growth_Percentage,

--    unique_night_customers,

--    CAST(
--        100.0 *
--        (
--            unique_night_customers
--            - previous_week_customers
--        )
--        / NULLIF(previous_week_customers, 0)

--        AS DECIMAL(10,2)
--    ) AS Customer_Growth_Percentage,

--    night_gmv,

--    CAST(
--        100.0 *
--        (night_gmv - previous_week_gmv)
--        / NULLIF(previous_week_gmv, 0)

--        AS DECIMAL(10,2)
--    ) AS GMV_Growth_Percentage,

--    CAST(
--        night_order_share_percentage
--        AS DECIMAL(10,2)
--    ) AS Night_Order_Share

--FROM Weekly_Trend

--ORDER BY experiment_week;


-- ============================================================================
-- STEP 26: ANALYTICAL VIEW RECORD COUNT VALIDATION
-- ============================================================================

--WITH View_Validation AS
--(
--    SELECT
--        'vw_order_enriched' AS View_Name,

--        325642 AS Expected_Rows,

--        COUNT_BIG(*) AS Actual_Rows

--    FROM analytics.vw_order_enriched

--    UNION ALL

--    SELECT
--        'vw_delivered_orders',

--        316981,

--        COUNT_BIG(*)

--    FROM analytics.vw_delivered_orders

--    UNION ALL

--    SELECT
--        'vw_post_launch_orders',

--        173726,

--        COUNT_BIG(*)

--    FROM analytics.vw_post_launch_orders

--    UNION ALL

--    SELECT
--        'vw_night_orders',

--        29343,

--        COUNT_BIG(*)

--    FROM analytics.vw_night_orders

--    UNION ALL

--    SELECT
--        'vw_day_orders',

--        144383,

--        COUNT_BIG(*)

--    FROM analytics.vw_day_orders

--    UNION ALL

--    SELECT
--        'vw_store_night_activity',

--        896,

--        COUNT_BIG(*)

--    FROM analytics.vw_store_night_activity

--    UNION ALL

--    SELECT
--        'vw_customer_activity',

--        42000,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_activity

--    UNION ALL

--    SELECT
--        'vw_experiment_population',

--        42000,

--        COUNT_BIG(*)

--    FROM analytics.vw_experiment_population

--    UNION ALL

--    SELECT
--        'vw_daily_performance',

--        112,

--        COUNT_BIG(*)

--    FROM analytics.vw_daily_performance

--    UNION ALL

--    SELECT
--        'vw_weekly_performance',

--        16,

--        COUNT_BIG(*)

--    FROM analytics.vw_weekly_performance
--)

--SELECT
--    View_Name,

--    Expected_Rows,

--    Actual_Rows,

--    Actual_Rows - Expected_Rows
--        AS Row_Difference,

--    CASE
--        WHEN Expected_Rows = Actual_Rows
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM View_Validation

--ORDER BY View_Name;



-- ============================================================================
-- STEP 27: CROSS VIEW FINANCIAL RECONCILIATION
-- ============================================================================

--WITH Financial_Layers AS
--(
--    SELECT
--        'Core Fact Orders' AS Analytical_Layer,

--        COUNT_BIG(*) AS Orders,

--        SUM(gmv) AS GMV,

--        SUM(refund_amount) AS Refund,

--        SUM(gmv - refund_amount) AS Net_GMV

--    FROM core.fact_orders

--    WHERE [status] = 'DELIVERED'

--    UNION ALL

--    SELECT
--        'Delivered Orders View',

--        COUNT_BIG(*),

--        SUM(gmv),

--        SUM(refund_amount),

--        SUM(net_gmv)

--    FROM analytics.vw_delivered_orders

--    UNION ALL

--    SELECT
--        'Customer Activity View',

--        SUM(total_delivered_orders),

--        SUM(lifetime_observed_gmv),

--        SUM(lifetime_observed_refund),

--        SUM(lifetime_observed_net_gmv)

--    FROM analytics.vw_customer_activity

--    UNION ALL

--    SELECT
--        'Daily Performance View',

--        SUM(delivered_orders),

--        SUM(total_gmv),

--        SUM(total_refund),

--        SUM(net_gmv)

--    FROM analytics.vw_daily_performance

--    UNION ALL

--    SELECT
--        'Weekly Performance View',

--        SUM(delivered_orders),

--        SUM(total_gmv),

--        SUM(total_refund),

--        SUM(net_gmv)

--    FROM analytics.vw_weekly_performance
--)

--SELECT
--    Analytical_Layer,

--    Orders,

--    GMV,

--    Refund,

--    Net_GMV,

--    CASE
--        WHEN Orders = 316981

--         AND GMV = 179631206.20

--         AND Refund = 3374553.45

--         AND Net_GMV = 176256652.75

--            THEN 'PASS'

--        ELSE 'FAIL'

--    END AS Reconciliation_Status

--FROM Financial_Layers

--ORDER BY Analytical_Layer;


-- ============================================================================
-- STEP 28: ANALYTICAL VIEW DEPENDENCY INVENTORY
-- ============================================================================

--SELECT DISTINCT

--    OBJECT_SCHEMA_NAME(
--        d.referencing_id
--    ) AS View_Schema,

--    OBJECT_NAME(
--        d.referencing_id
--    ) AS View_Name,

--    d.referenced_schema_name
--        AS Referenced_Schema,

--    d.referenced_entity_name
--        AS Referenced_Object,

--    o.type_desc
--        AS Referenced_Object_Type

--FROM sys.sql_expression_dependencies AS d

--LEFT JOIN sys.objects AS o
--    ON d.referenced_id = o.object_id

--WHERE OBJECT_SCHEMA_NAME(
--        d.referencing_id
--      ) = 'analytics'

--ORDER BY
--    View_Name,
--    Referenced_Schema,
--    Referenced_Object;


-- ============================================================================
-- STEP 29: ANALYTICAL LAYER FINAL CHECKPOINT
-- ============================================================================

--SELECT

--    DB_NAME() AS Database_Name,

--    (
--        SELECT COUNT(*)

--        FROM sys.views

--        WHERE schema_id =
--            SCHEMA_ID('analytics')

--    ) AS Analytical_Views,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_order_enriched

--    ) AS Original_Orders,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_delivered_orders

--    ) AS Delivered_Orders,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_post_launch_orders

--    ) AS Post_Launch_Orders,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_night_orders

--    ) AS Night_Orders,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_day_orders

--    ) AS Day_Orders,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_customer_activity

--    ) AS Customer_Population,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_experiment_population

--    ) AS Experiment_Population,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_store_night_activity

--    ) AS Eligible_Store_Nights,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_daily_performance

--    ) AS Calendar_Days,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_weekly_performance

--    ) AS Observation_Weeks,

--    (
--        SELECT SUM(net_gmv)
--        FROM analytics.vw_delivered_orders

--    ) AS Total_Net_GMV;



