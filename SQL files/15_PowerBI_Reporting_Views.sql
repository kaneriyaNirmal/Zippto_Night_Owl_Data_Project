/*
============================================================
 PROJECT     : Zippto Night Owl
 PHASE       : 15
 FILE        : 15_PowerBI_Reporting_Views.sql
 AUTHOR      : Nirmal Kaneriya

 OBJECTIVE
 -----------------------------------------------------------
 Prepare a dedicated reporting layer for Power BI Desktop.

 BUSINESS PURPOSE
 -----------------------------------------------------------
 1. Provide consistent KPI definitions.
 2. Support interactive dashboard filtering.
 3. Enable city and store-level drill-down.
 4. Preserve order-level financial accuracy.
 5. Support experiment and customer behaviour analysis.
 6. Prevent duplicate counting across reporting tables.
 7. Maintain traceability to validated analytical views.

 DATA SOURCE
 -----------------------------------------------------------
 SQL Server - Zippto_Night_Owl

 DEPENDENCIES
 -----------------------------------------------------------
 Phase 01 through Phase 14 SQL objects.

 TARGET SCHEMA
 -----------------------------------------------------------
 reporting

 TARGET APPLICATION
 -----------------------------------------------------------
 Microsoft Power BI Desktop
============================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--GO

--SELECT
--    DB_NAME() AS Database_Name,
--    CAST(
--        SERVERPROPERTY('ProductVersion')
--        AS VARCHAR(50)
--    ) AS SQL_Server_Version,
--    GETDATE() AS Execution_Timestamp,
--    'Phase 15 - Power BI Reporting Layer'
--        AS Current_Phase;
--GO


-- =========================================================
-- STEP 02
-- Verify existing database objects
-- =========================================================

--SELECT
--    s.name AS Schema_Name,

--    COUNT(
--        CASE
--            WHEN o.type = 'U' THEN 1
--        END
--    ) AS Total_Tables,

--    COUNT(
--        CASE
--            WHEN o.type = 'V' THEN 1
--        END
--    ) AS Total_Views,

--    COUNT(
--        CASE
--            WHEN o.type = 'P' THEN 1
--        END
--    ) AS Total_Stored_Procedures

--FROM sys.schemas AS s

--LEFT JOIN sys.objects AS o
--    ON s.schema_id = o.schema_id
--    AND o.is_ms_shipped = 0

--WHERE s.name IN
--(
--    'staging',
--    'core',
--    'audit',
--    'analytics',
--    'reporting'
--)

--GROUP BY
--    s.name

--ORDER BY
--    CASE s.name
--        WHEN 'staging' THEN 1
--        WHEN 'core' THEN 2
--        WHEN 'audit' THEN 3
--        WHEN 'analytics' THEN 4
--        WHEN 'reporting' THEN 5
--    END;
--GO


-- =========================================================
-- STEP 03
-- Validate Power BI reporting dependencies
-- =========================================================

--;WITH Required_Objects AS
--(
--    SELECT *
--    FROM
--    (
--        VALUES

--        ('core', 'dim_date'),
--        ('core', 'dim_stores'),
--        ('core', 'dim_customers'),
--        ('core', 'dim_rider_cost'),
--        ('core', 'dim_riders'),
--        ('core', 'experiment_assignment'),
--        ('core', 'fact_orders'),
--        ('core', 'fact_refunds'),

--        ('analytics', 'vw_order_enriched'),
--        ('analytics', 'vw_delivered_orders'),
--        ('analytics', 'vw_post_launch_orders'),
--        ('analytics', 'vw_night_orders'),
--        ('analytics', 'vw_day_orders'),

--        ('analytics', 'vw_daily_performance'),
--        ('analytics', 'vw_weekly_performance'),

--        ('analytics', 'vw_order_economics'),
--        ('analytics', 'vw_store_night_economics'),
--        ('analytics', 'vw_unit_economics_summary'),
--        ('analytics', 'vw_city_night_profitability'),
--        ('analytics', 'vw_store_night_profitability'),

--        ('analytics', 'vw_experiment_user_metrics'),
--        ('analytics', 'vw_experiment_effect_summary'),
--        ('analytics', 'vw_experiment_user_week'),
--        ('analytics', 'vw_experiment_weekly_effect'),
--        ('analytics', 'vw_experiment_novelty'),

--        ('analytics', 'vw_customer_behaviour'),
--        ('analytics', 'vw_night_customer_cohort'),
--        ('analytics', 'vw_night_cohort_retention'),
--        ('analytics', 'vw_night_retention_summary'),
--        ('analytics', 'vw_daytime_spillover_summary'),

--        ('reporting', 'vw_business_answer_table')

--    ) AS Required
--    (
--        Schema_Name,
--        Object_Name
--    )
--)

--SELECT
--    r.Schema_Name,
--    r.Object_Name,

--    CASE
--        WHEN o.object_id IS NOT NULL
--        THEN 'AVAILABLE'
--        ELSE 'MISSING'
--    END AS Availability_Status,

--    o.type_desc AS Object_Type

--FROM Required_Objects AS r

--LEFT JOIN sys.schemas AS s
--    ON r.Schema_Name = s.name

--LEFT JOIN sys.objects AS o
--    ON s.schema_id = o.schema_id
--    AND r.Object_Name = o.name
--    AND o.type IN ('U', 'V')

--ORDER BY
--    Availability_Status DESC,
--    r.Schema_Name,
--    r.Object_Name;
--GO



-- =========================================================
-- STEP 04
-- Inspect dimension table structures
-- =========================================================

--SELECT
--    TABLE_SCHEMA,
--    TABLE_NAME,
--    ORDINAL_POSITION,
--    COLUMN_NAME,
--    DATA_TYPE,
--    CHARACTER_MAXIMUM_LENGTH,
--    NUMERIC_PRECISION,
--    NUMERIC_SCALE,
--    IS_NULLABLE

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE TABLE_SCHEMA = 'core'

--AND TABLE_NAME IN
--(
--    'dim_date',
--    'dim_stores',
--    'dim_customers',
--    'dim_rider_cost',
--    'dim_riders',
--    'experiment_assignment'
--)

--ORDER BY
--    TABLE_NAME,
--    ORDINAL_POSITION;
--GO



-- =========================================================
-- STEP 05
-- Inspect operational and financial analytical views
-- =========================================================

--SELECT
--    TABLE_NAME,
--    ORDINAL_POSITION,
--    COLUMN_NAME,
--    DATA_TYPE,
--    NUMERIC_PRECISION,
--    NUMERIC_SCALE,
--    IS_NULLABLE

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE TABLE_SCHEMA = 'analytics'

--AND TABLE_NAME IN
--(
--    'vw_order_enriched',
--    'vw_delivered_orders',
--    'vw_post_launch_orders',
--    'vw_order_economics',
--    'vw_store_night_economics',
--    'vw_daily_performance',
--    'vw_weekly_performance'
--)

--ORDER BY
--    TABLE_NAME,
--    ORDINAL_POSITION;
--GO



-- =========================================================
-- STEP 06
-- Inspect experiment and customer behaviour views
-- =========================================================

--SELECT
--    TABLE_NAME,
--    ORDINAL_POSITION,
--    COLUMN_NAME,
--    DATA_TYPE,
--    NUMERIC_PRECISION,
--    NUMERIC_SCALE,
--    IS_NULLABLE

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE TABLE_SCHEMA = 'analytics'

--AND TABLE_NAME IN
--(
--    'vw_experiment_user_metrics',
--    'vw_experiment_user_week',
--    'vw_experiment_weekly_effect',
--    'vw_experiment_effect_summary',
--    'vw_experiment_novelty',
--    'vw_customer_behaviour',
--    'vw_night_customer_cohort',
--    'vw_night_cohort_retention',
--    'vw_night_retention_summary',
--    'vw_daytime_spillover_summary'
--)

--ORDER BY
--    TABLE_NAME,
--    ORDINAL_POSITION;
--GO



-- =========================================================
-- STEP 07
-- Generate compact source column inventory
-- =========================================================

--SELECT
--    TABLE_SCHEMA AS Schema_Name,
--    TABLE_NAME AS Object_Name,

--    COUNT(*) AS Total_Columns,

--    STRING_AGG(
--        CAST(
--            CONCAT(
--                COLUMN_NAME,
--                ' (',
--                DATA_TYPE,
--                ')'
--            )
--            AS NVARCHAR(MAX)
--        ),
--        ', '
--    ) WITHIN GROUP
--    (
--        ORDER BY ORDINAL_POSITION
--    ) AS Column_Inventory

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE
--(
--    TABLE_SCHEMA = 'core'

--    AND TABLE_NAME IN
--    (
--        'dim_date',
--        'dim_stores',
--        'dim_customers',
--        'dim_rider_cost',
--        'dim_riders',
--        'experiment_assignment'
--    )
--)

--OR
--(
--    TABLE_SCHEMA = 'analytics'

--    AND TABLE_NAME IN
--    (
--        'vw_order_enriched',
--        'vw_delivered_orders',
--        'vw_post_launch_orders',
--        'vw_order_economics',
--        'vw_store_night_economics',
--        'vw_daily_performance',
--        'vw_weekly_performance',
--        'vw_experiment_user_metrics',
--        'vw_experiment_user_week',
--        'vw_experiment_weekly_effect',
--        'vw_experiment_effect_summary',
--        'vw_experiment_novelty',
--        'vw_customer_behaviour',
--        'vw_night_customer_cohort',
--        'vw_night_cohort_retention',
--        'vw_night_retention_summary',
--        'vw_daytime_spillover_summary'
--    )
--)

--GROUP BY
--    TABLE_SCHEMA,
--    TABLE_NAME

--ORDER BY
--    TABLE_SCHEMA,
--    TABLE_NAME;
--GO



-- =========================================================
-- STEP 08
-- Validate source record counts
-- =========================================================

--;WITH Source_Validation AS
--(
--    SELECT
--        'Calendar Dates' AS Metric,
--        COUNT_BIG(*) AS Actual_Count,
--        CAST(112 AS BIGINT) AS Expected_Count
--    FROM core.dim_date

--    UNION ALL

--    SELECT
--        'Stores',
--        COUNT_BIG(*),
--        28
--    FROM core.dim_stores

--    UNION ALL

--    SELECT
--        'Night Enabled Stores',
--        COUNT_BIG(*),
--        16
--    FROM core.dim_stores
--    WHERE night_enabled = 1

--    UNION ALL

--    SELECT
--        'Riders',
--        COUNT_BIG(*),
--        240
--    FROM core.dim_riders

--    UNION ALL

--    SELECT
--        'Hourly Rider Cost Records',
--        COUNT_BIG(*),
--        24
--    FROM core.dim_rider_cost

--    UNION ALL

--    SELECT
--        'Experiment Assigned Users',
--        COUNT_BIG(*),
--        42000
--    FROM core.experiment_assignment

--    UNION ALL

--    SELECT
--        'Cleaned Orders',
--        COUNT_BIG(*),
--        325642
--    FROM core.fact_orders

--    UNION ALL

--    SELECT
--        'Refund Records',
--        COUNT_BIG(*),
--        10005
--    FROM core.fact_refunds

--    UNION ALL

--    SELECT
--        'Delivered Orders',
--        COUNT_BIG(*),
--        316981
--    FROM analytics.vw_delivered_orders

--    UNION ALL

--    SELECT
--        'Post Launch Delivered Orders',
--        COUNT_BIG(*),
--        173726
--    FROM analytics.vw_post_launch_orders

--    UNION ALL

--    SELECT
--        'Night Orders',
--        COUNT_BIG(*),
--        29343
--    FROM analytics.vw_night_orders

--    UNION ALL

--    SELECT
--        'Day Orders Since Launch',
--        COUNT_BIG(*),
--        144383
--    FROM analytics.vw_day_orders

--    UNION ALL

--    SELECT
--        'Order Economics Records',
--        COUNT_BIG(*),
--        173726
--    FROM analytics.vw_order_economics

--    UNION ALL

--    SELECT
--        'Store Night Economics Records',
--        COUNT_BIG(*),
--        896
--    FROM analytics.vw_store_night_economics

--    UNION ALL

--    SELECT
--        'Experiment User Records',
--        COUNT_BIG(*),
--        42000
--    FROM analytics.vw_experiment_user_metrics

--    UNION ALL

--    SELECT
--        'Experiment User Week Records',
--        COUNT_BIG(*),
--        336000
--    FROM analytics.vw_experiment_user_week

--    UNION ALL

--    SELECT
--        'Daily Performance Records',
--        COUNT_BIG(*),
--        112
--    FROM analytics.vw_daily_performance

--    UNION ALL

--    SELECT
--        'Weekly Performance Records',
--        COUNT_BIG(*),
--        16
--    FROM analytics.vw_weekly_performance

--    UNION ALL

--    SELECT
--        'Official Business Answers',
--        COUNT_BIG(*),
--        12
--    FROM reporting.vw_business_answer_table
--)

--SELECT
--    Metric,
--    Expected_Count,
--    Actual_Count,

--    Actual_Count - Expected_Count
--        AS Record_Difference,

--    CASE
--        WHEN Actual_Count = Expected_Count
--        THEN 'PASS'
--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM Source_Validation

--ORDER BY
--    CASE
--        WHEN Actual_Count = Expected_Count
--        THEN 1
--        ELSE 0
--    END,
--    Metric;
--GO



-- =========================================================
-- STEP 09
-- Validate financial control totals
-- =========================================================

--SELECT
--    CASE
--        WHEN GROUPING(is_night) = 1
--        THEN 'Overall'
--        WHEN is_night = 1
--        THEN 'Night'
--        ELSE 'Day'
--    END AS Time_Segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Customers,

--    CAST(
--        SUM(gmv)
--        AS DECIMAL(18,2)
--    ) AS Total_GMV,

--    CAST(
--        SUM(discount)
--        AS DECIMAL(18,2)
--    ) AS Total_Discount,

--    CAST(
--        SUM(delivery_fee)
--        AS DECIMAL(18,2)
--    ) AS Total_Delivery_Fee,

--    CAST(
--        SUM(refund_amount)
--        AS DECIMAL(18,2)
--    ) AS Total_Refund,

--    CAST(
--        SUM(net_gmv)
--        AS DECIMAL(18,2)
--    ) AS Net_GMV,

--    CAST(
--        SUM(rider_cost)
--        AS DECIMAL(18,2)
--    ) AS Total_Rider_Cost,

--    CAST(
--        SUM(packaging_cost)
--        AS DECIMAL(18,2)
--    ) AS Total_Packaging_Cost,

--    CAST(
--        SUM(allocated_night_store_cost)
--        AS DECIMAL(18,2)
--    ) AS Allocated_Store_Cost,

--    CAST(
--        SUM(contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Total_Contribution_Margin,

--    CAST(
--        SUM(gmv) /
--        NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(18,2)
--    ) AS Average_Order_Value,

--    CAST(
--        SUM(contribution_margin) /
--        NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(18,2)
--    ) AS Contribution_Margin_Per_Order,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN on_time = 1 THEN 1
--                ELSE 0
--            END
--        ) /
--        NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(10,2)
--    ) AS On_Time_Percentage,

--    CAST(
--        100.0 *
--        SUM(refund_amount) /
--        NULLIF(SUM(gmv), 0)
--        AS DECIMAL(10,2)
--    ) AS Refund_Rate_Percentage

--FROM analytics.vw_order_economics

--GROUP BY
--    GROUPING SETS
--    (
--        (is_night),
--        ()
--    )

--ORDER BY
--    GROUPING(is_night),
--    is_night DESC;
--GO



-- =========================================================
-- STEP 10
-- Create Power BI date dimension
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_dim_date
--AS

--WITH Date_Numbers AS
--(
--    SELECT
--        a.n + (b.n * 10) + (c.n * 100) AS day_number

--    FROM
--        (VALUES
--            (0),(1),(2),(3),(4),
--            (5),(6),(7),(8),(9)
--        ) AS a(n)

--    CROSS JOIN
--        (VALUES
--            (0),(1),(2),(3),(4),
--            (5),(6),(7),(8),(9)
--        ) AS b(n)

--    CROSS JOIN
--        (VALUES (0),(1)) AS c(n)
--),

--Calendar_Dates AS
--(
--    SELECT
--        DATEADD(
--            DAY,
--            day_number,
--            CAST('20260803' AS DATE)
--        ) AS calendar_date

--    FROM Date_Numbers

--    WHERE day_number < 140
--),

--Calendar_Attributes AS
--(
--    SELECT
--        calendar_date,

--        DATEDIFF(
--            DAY,
--            '20260803',
--            calendar_date
--        ) AS day_index,

--        DATEDIFF(
--            DAY,
--            '20260803',
--            calendar_date
--        ) % 7 + 1 AS weekday_number

--    FROM Calendar_Dates
--)

--SELECT

--    CONVERT(
--        INT,
--        CONVERT(CHAR(8), calendar_date, 112)
--    ) AS date_key,

--    calendar_date,

--    YEAR(calendar_date) AS calendar_year,

--    DATEPART(
--        QUARTER,
--        calendar_date
--    ) AS calendar_quarter,

--    CONCAT(
--        'Q',
--        DATEPART(QUARTER, calendar_date)
--    ) AS quarter_label,

--    MONTH(calendar_date) AS month_number,

--    DATENAME(
--        MONTH,
--        calendar_date
--    ) AS month_name,

--    LEFT(
--        DATENAME(MONTH, calendar_date),
--        3
--    ) AS month_short_name,

--    CONVERT(
--        CHAR(7),
--        calendar_date,
--        120
--    ) AS year_month,

--    YEAR(calendar_date) * 100
--        + MONTH(calendar_date)
--        AS year_month_sort,

--    DAY(calendar_date) AS day_of_month,

--    weekday_number AS day_of_week,

--    CHOOSE(
--        weekday_number,
--        'Monday',
--        'Tuesday',
--        'Wednesday',
--        'Thursday',
--        'Friday',
--        'Saturday',
--        'Sunday'
--    ) AS day_name,

--    CHOOSE(
--        weekday_number,
--        'Mon',
--        'Tue',
--        'Wed',
--        'Thu',
--        'Fri',
--        'Sat',
--        'Sun'
--    ) AS day_short_name,

--    CAST(
--        CASE
--            WHEN weekday_number IN (6,7)
--            THEN 1
--            ELSE 0
--        END AS BIT
--    ) AS is_weekend,

--    CASE
--        WHEN weekday_number IN (6,7)
--        THEN 'Weekend'
--        ELSE 'Weekday'
--    END AS day_type,

--    DATEADD(
--        DAY,
--        1 - weekday_number,
--        calendar_date
--    ) AS week_start_date,

--    DATEADD(
--        DAY,
--        7 - weekday_number,
--        calendar_date
--    ) AS week_end_date,

--    day_index / 7 + 1 AS calendar_week,

--    CONCAT(
--        'Week ',
--        RIGHT(
--            '0' + CAST(
--                day_index / 7 + 1 AS VARCHAR(2)
--            ),
--            2
--        )
--    ) AS calendar_week_label,

--    CASE
--        WHEN day_index < 112
--        THEN day_index / 7 + 1
--    END AS observation_week,

--    CASE
--        WHEN day_index BETWEEN 56 AND 111
--        THEN (day_index - 56) / 7 + 1
--    END AS experiment_week,

--    CASE
--        WHEN day_index BETWEEN 56 AND 111
--        THEN CONCAT(
--            'Week ',
--            (day_index - 56) / 7 + 1
--        )
--    END AS experiment_week_label,

--    CASE
--        WHEN day_index >= 112
--        THEN (day_index - 112) / 7 + 1
--    END AS forecast_week,

--    CASE
--        WHEN day_index < 56
--        THEN 'Pre-Launch'

--        WHEN day_index < 112
--        THEN 'Post-Launch'

--        ELSE 'Forecast'
--    END AS launch_period,

--    CASE
--        WHEN day_index < 56 THEN 1
--        WHEN day_index < 112 THEN 2
--        ELSE 3
--    END AS launch_period_sort,

--    CAST(
--        CASE
--            WHEN day_index BETWEEN 56 AND 111
--            THEN 1
--            ELSE 0
--        END AS BIT
--    ) AS is_post_launch,

--    CAST(
--        CASE
--            WHEN day_index < 112
--            THEN 1
--            ELSE 0
--        END AS BIT
--    ) AS is_historical,

--    CAST(
--        CASE
--            WHEN day_index >= 112
--            THEN 1
--            ELSE 0
--        END AS BIT
--    ) AS is_forecast,

--    CASE
--        WHEN day_index < 112
--        THEN 'Actual'
--        ELSE 'Forecast'
--    END AS data_period,

--    DATEDIFF(
--        DAY,
--        '20260928',
--        calendar_date
--    ) AS days_since_launch

--FROM Calendar_Attributes;
--GO



-- =========================================================
-- STEP 11
-- Validate Power BI date dimension
-- =========================================================

--SELECT
--    COUNT(*) AS Total_Dates,

--    COUNT(DISTINCT date_key)
--        AS Unique_Date_Keys,

--    COUNT(DISTINCT calendar_date)
--        AS Unique_Dates,

--    MIN(calendar_date)
--        AS Start_Date,

--    MAX(calendar_date)
--        AS End_Date,

--    COUNT(DISTINCT calendar_week)
--        AS Total_Weeks,

--    COUNT(DISTINCT observation_week)
--        AS Historical_Weeks,

--    COUNT(DISTINCT experiment_week)
--        AS Experiment_Weeks,

--    COUNT(DISTINCT forecast_week)
--        AS Forecast_Weeks,

--    SUM(
--        CASE
--            WHEN is_historical = 1
--            THEN 1 ELSE 0
--        END
--    ) AS Historical_Days,

--    SUM(
--        CASE
--            WHEN is_forecast = 1
--            THEN 1 ELSE 0
--        END
--    ) AS Forecast_Days

--FROM reporting.vw_pbi_dim_date;
--GO


-- Validate individual periods
--SELECT
--    launch_period,

--    MIN(calendar_date) AS Start_Date,

--    MAX(calendar_date) AS End_Date,

--    COUNT(*) AS Total_Days,

--    COUNT(DISTINCT calendar_week)
--        AS Total_Weeks,

--    SUM(
--        CASE
--            WHEN is_weekend = 1
--            THEN 1 ELSE 0
--        END
--    ) AS Weekend_Days,

--    SUM(
--        CASE
--            WHEN is_weekend = 0
--            THEN 1 ELSE 0
--        END
--    ) AS Weekdays

--FROM reporting.vw_pbi_dim_date

--GROUP BY
--    launch_period,
--    launch_period_sort

--ORDER BY
--    launch_period_sort;
--GO


-- Preview the date dimension
--SELECT *
--FROM reporting.vw_pbi_dim_date

--WHERE calendar_date IN
--(
--    '20260803',
--    '20260927',
--    '20260928',
--    '20261122',
--    '20261123',
--    '20261220'
--)

--ORDER BY calendar_date;
--GO


-- =========================================================
-- STEP 12
-- Create Power BI city dimension
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_dim_city
--AS

--WITH City_Master AS
--(
--    SELECT
--        store_city AS city,

--        COUNT(*) AS total_stores,

--        SUM(
--            CASE
--                WHEN night_enabled = 1
--                THEN 1
--                ELSE 0
--            END
--        ) AS night_enabled_stores,

--        SUM(
--            CASE
--                WHEN night_enabled = 0
--                THEN 1
--                ELSE 0
--            END
--        ) AS day_only_stores

--    FROM core.dim_stores

--    GROUP BY
--        store_city
--)

--SELECT
--    city AS city_key,

--    city,

--    CASE city
--        WHEN 'Bengaluru' THEN 'Karnataka'
--        WHEN 'Mumbai' THEN 'Maharashtra'
--        WHEN 'Hyderabad' THEN 'Telangana'
--        WHEN 'Gurugram' THEN 'Haryana'
--        ELSE NULL
--    END AS state_name,

--    'India' AS country_name,

--    CONCAT(
--        city,
--        ', India'
--    ) AS map_location,

--    total_stores,

--    night_enabled_stores,

--    day_only_stores,

--    CAST(
--        100.0 * night_enabled_stores /
--        NULLIF(total_stores, 0)
--        AS DECIMAL(10,2)
--    ) AS night_store_coverage_pct,

--    CASE city
--        WHEN 'Bengaluru' THEN 1
--        WHEN 'Gurugram' THEN 2
--        WHEN 'Hyderabad' THEN 3
--        WHEN 'Mumbai' THEN 4
--        ELSE 99
--    END AS city_sort

--FROM City_Master;
--GO


-- =========================================================
-- STEP 13
-- Validate Power BI city dimension
-- =========================================================

--SELECT
--    COUNT(*) AS Total_Cities,

--    COUNT(DISTINCT city_key)
--        AS Unique_City_Keys,

--    SUM(total_stores)
--        AS Total_Stores,

--    SUM(night_enabled_stores)
--        AS Night_Enabled_Stores,

--    SUM(day_only_stores)
--        AS Day_Only_Stores,

--    SUM(
--        CASE
--            WHEN city_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_City_Keys,

--    SUM(
--        CASE
--            WHEN state_name IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Unmapped_States

--FROM reporting.vw_pbi_dim_city;
--GO



-- =========================================================
-- STEP 14
-- Create Power BI store dimension
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_dim_store
--AS

--SELECT
--    s.store_id AS store_key,

--    s.store_id,

--    s.store_city AS city_key,

--    s.store_city,

--    s.night_enabled,

--    CASE
--        WHEN s.night_enabled = 1
--        THEN 'Night Enabled'

--        WHEN s.night_enabled = 0
--        THEN 'Day Only'

--        ELSE 'Unknown'
--    END AS store_type,

--    CASE
--        WHEN s.night_enabled = 1
--        THEN 'Yes'

--        WHEN s.night_enabled = 0
--        THEN 'No'

--        ELSE 'Unknown'
--    END AS night_enabled_label,

--    CONCAT(
--        s.store_city,
--        ' - ',
--        s.store_id
--    ) AS store_display_name

--FROM core.dim_stores AS s;
--GO


-- =========================================================
-- STEP 15
-- Validate Power BI store dimension
-- =========================================================

--SELECT
--    COUNT(*) AS Total_Stores,

--    COUNT(DISTINCT store_key)
--        AS Unique_Store_Keys,

--    COUNT(DISTINCT city_key)
--        AS Total_Cities,

--    SUM(
--        CASE
--            WHEN night_enabled = 1
--            THEN 1 ELSE 0
--        END
--    ) AS Night_Enabled_Stores,

--    SUM(
--        CASE
--            WHEN night_enabled = 0
--            THEN 1 ELSE 0
--        END
--    ) AS Day_Only_Stores,

--    SUM(
--        CASE
--            WHEN store_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Store_Keys,

--    SUM(
--        CASE
--            WHEN store_type = 'Unknown'
--            THEN 1 ELSE 0
--        END
--    ) AS Unknown_Store_Types

--FROM reporting.vw_pbi_dim_store;
--GO


-- =========================================================
-- STEP 16
-- Create Power BI hour dimension
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_dim_hour
--AS

--SELECT
--    r.[hour] AS hour_key,

--    r.[hour] AS order_hour,

--    r.hour_label,

--    CONCAT(
--        RIGHT(
--            '0' + CAST(r.[hour] AS VARCHAR(2)),
--            2
--        ),
--        ':00 - ',
--        RIGHT(
--            '0' + CAST(r.[hour] AS VARCHAR(2)),
--            2
--        ),
--        ':59'
--    ) AS hour_range,

--    r.hour_band,

--    r.hour_band_sort,

--    r.is_night,

--    CASE
--        WHEN r.[hour] BETWEEN 0 AND 3
--        THEN 'Night'
--        ELSE 'Day'
--    END AS time_segment,

--    CASE
--        WHEN r.[hour] BETWEEN 0 AND 3
--        THEN 1
--        ELSE 2
--    END AS time_segment_sort,

--    CASE
--        WHEN r.[hour] BETWEEN 0 AND 3
--        THEN '00:00 - 03:59'

--        ELSE '04:00 - 23:59'
--    END AS time_segment_range,

--    CASE
--        WHEN r.[hour] < 12
--        THEN 'AM'
--        ELSE 'PM'
--    END AS am_pm,

--    r.rider_cost_per_order

--FROM core.dim_rider_cost AS r;
--GO


-- =========================================================
-- STEP 17
-- Validate Power BI hour dimension
-- =========================================================


--SELECT
--    COUNT(*) AS Total_Hours,

--    COUNT(DISTINCT hour_key)
--        AS Unique_Hours,

--    MIN(hour_key)
--        AS Minimum_Hour,

--    MAX(hour_key)
--        AS Maximum_Hour,

--    SUM(
--        CASE
--            WHEN time_segment = 'Night'
--            THEN 1 ELSE 0
--        END
--    ) AS Night_Hours,

--    SUM(
--        CASE
--            WHEN time_segment = 'Day'
--            THEN 1 ELSE 0
--        END
--    ) AS Day_Hours,

--    SUM(
--        CASE
--            WHEN rider_cost_per_order IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Rider_Cost,

--    SUM(
--        CASE
--            WHEN is_night IS NULL THEN 1

--            WHEN hour_key BETWEEN 0 AND 3
--                 AND is_night <> 1 THEN 1

--            WHEN hour_key BETWEEN 4 AND 23
--                 AND is_night <> 0 THEN 1

--            ELSE 0
--        END
--    ) AS Night_Classification_Mismatch

--FROM reporting.vw_pbi_dim_hour;
--GO


-- =========================================================
-- STEP 18
-- Create Power BI experiment dimension
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_dim_experiment
--AS

--SELECT
--    experiment_group AS experiment_key,

--    experiment_group,

--    is_treatment,

--    CASE
--        WHEN experiment_group = 'free_delivery'
--        THEN 'Free Delivery'

--        WHEN experiment_group = 'control'
--        THEN 'Control'

--        ELSE 'Unknown'
--    END AS experiment_label,

--    CASE
--        WHEN experiment_group = 'free_delivery'
--        THEN 'Treatment'

--        WHEN experiment_group = 'control'
--        THEN 'Control'

--        ELSE 'Unknown'
--    END AS experiment_type,

--    CASE
--        WHEN experiment_group = 'control'
--        THEN 1

--        WHEN experiment_group = 'free_delivery'
--        THEN 2

--        ELSE 99
--    END AS experiment_sort,

--    CASE
--        WHEN experiment_group = 'free_delivery'
--        THEN 'Night delivery fee waived'

--        WHEN experiment_group = 'control'
--        THEN 'Standard night delivery fee'

--        ELSE 'Unknown'
--    END AS experiment_description

--FROM core.experiment_assignment

--GROUP BY
--    experiment_group,
--    is_treatment;
--GO


-- Validate experiment population
--SELECT
--    e.experiment_label,

--    COUNT(a.customer_id)
--        AS Assigned_Customers,

--    COUNT(DISTINCT a.customer_id)
--        AS Unique_Customers,

--    CAST(
--        100.0 * COUNT(a.customer_id)
--        /
--        NULLIF(
--            SUM(COUNT(a.customer_id)) OVER(),
--            0
--        )
--        AS DECIMAL(10,2)
--    ) AS Assignment_Percentage

--FROM reporting.vw_pbi_dim_experiment AS e

--LEFT JOIN core.experiment_assignment AS a
--    ON e.experiment_key = a.experiment_group

--GROUP BY
--    e.experiment_label,
--    e.experiment_sort

--ORDER BY
--    e.experiment_sort;
--GO


-- =========================================================
-- STEP 20
-- Create Power BI customer dimension
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_dim_customer
--AS

--SELECT
--    c.customer_id AS customer_key,

--    c.customer_id,

--    c.customer_city,

--    c.signup_date,

--    YEAR(c.signup_date)
--        AS signup_year,

--    MONTH(c.signup_date)
--        AS signup_month,

--    CONVERT(
--        CHAR(7),
--        c.signup_date,
--        120
--    ) AS signup_year_month,

--    c.tenure_at_launch_days,

--    CASE
--        WHEN c.tenure_at_launch_days IS NULL
--        THEN 'Unknown'

--        WHEN c.tenure_at_launch_days < 0
--        THEN 'Joined After Launch'

--        WHEN c.tenure_at_launch_days < 30
--        THEN '0-29 Days'

--        WHEN c.tenure_at_launch_days < 90
--        THEN '30-89 Days'

--        WHEN c.tenure_at_launch_days < 180
--        THEN '90-179 Days'

--        WHEN c.tenure_at_launch_days < 365
--        THEN '180-364 Days'

--        ELSE '365+ Days'
--    END AS customer_tenure_band,

--    CASE
--        WHEN c.tenure_at_launch_days IS NULL
--        THEN 99

--        WHEN c.tenure_at_launch_days < 0
--        THEN 0

--        WHEN c.tenure_at_launch_days < 30
--        THEN 1

--        WHEN c.tenure_at_launch_days < 90
--        THEN 2

--        WHEN c.tenure_at_launch_days < 180
--        THEN 3

--        WHEN c.tenure_at_launch_days < 365
--        THEN 4

--        ELSE 5
--    END AS customer_tenure_sort,

--    CASE
--        WHEN a.customer_id IS NOT NULL
--        THEN 'Assigned'

--        ELSE 'Not Assigned'
--    END AS assignment_status,

--    CAST(
--        CASE
--            WHEN a.customer_id IS NOT NULL
--            THEN 1
--            ELSE 0
--        END AS BIT
--    ) AS is_experiment_assigned

--FROM core.dim_customers AS c

--LEFT JOIN core.experiment_assignment AS a
--    ON c.customer_id = a.customer_id;
--GO


-- =========================================================
-- STEP 21
-- Validate Power BI customer dimension
-- =========================================================

--SELECT
--    COUNT(*) AS Total_Customers,

--    COUNT(DISTINCT customer_key)
--        AS Unique_Customer_Keys,

--    COUNT(DISTINCT customer_city)
--        AS Total_Cities,

--    SUM(
--        CASE
--            WHEN customer_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Customer_Keys,

--    SUM(
--        CASE
--            WHEN signup_date IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Signup_Dates,

--    SUM(
--        CASE
--            WHEN customer_tenure_band = 'Unknown'
--            THEN 1 ELSE 0
--        END
--    ) AS Unknown_Tenure,

--    SUM(
--        CASE
--            WHEN is_experiment_assigned = 1
--            THEN 1 ELSE 0
--        END
--    ) AS Experiment_Assigned_Customers,

--    SUM(
--        CASE
--            WHEN is_experiment_assigned = 0
--            THEN 1 ELSE 0
--        END
--    ) AS Unassigned_Customers

--FROM reporting.vw_pbi_dim_customer;
--GO


-- =========================================================
-- STEP 22
-- Validate all reporting dimension keys
-- =========================================================

--;WITH Dimension_Validation AS
--(
--    SELECT
--        'Date Dimension' AS Dimension_Name,

--        COUNT_BIG(*) AS Total_Rows,

--        COUNT_BIG(DISTINCT date_key)
--            AS Unique_Keys,

--        COUNT_BIG(*) - COUNT_BIG(date_key)
--            AS Missing_Keys

--    FROM reporting.vw_pbi_dim_date

--    UNION ALL

--    SELECT
--        'City Dimension',
--        COUNT_BIG(*),
--        COUNT_BIG(DISTINCT city_key),
--        COUNT_BIG(*) - COUNT_BIG(city_key)

--    FROM reporting.vw_pbi_dim_city

--    UNION ALL

--    SELECT
--        'Store Dimension',
--        COUNT_BIG(*),
--        COUNT_BIG(DISTINCT store_key),
--        COUNT_BIG(*) - COUNT_BIG(store_key)

--    FROM reporting.vw_pbi_dim_store

--    UNION ALL

--    SELECT
--        'Customer Dimension',
--        COUNT_BIG(*),
--        COUNT_BIG(DISTINCT customer_key),
--        COUNT_BIG(*) - COUNT_BIG(customer_key)

--    FROM reporting.vw_pbi_dim_customer

--    UNION ALL

--    SELECT
--        'Hour Dimension',
--        COUNT_BIG(*),
--        COUNT_BIG(DISTINCT hour_key),
--        COUNT_BIG(*) - COUNT_BIG(hour_key)

--    FROM reporting.vw_pbi_dim_hour

--    UNION ALL

--    SELECT
--        'Experiment Dimension',
--        COUNT_BIG(*),
--        COUNT_BIG(DISTINCT experiment_key),
--        COUNT_BIG(*) - COUNT_BIG(experiment_key)

--    FROM reporting.vw_pbi_dim_experiment
--)

--SELECT
--    Dimension_Name,

--    Total_Rows,

--    Unique_Keys,

--    Missing_Keys,

--    Total_Rows - Unique_Keys - Missing_Keys
--        AS Duplicate_Keys,

--    CASE
--        WHEN Total_Rows > 0
--             AND Total_Rows = Unique_Keys
--             AND Missing_Keys = 0
--        THEN 'PASS'

--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM Dimension_Validation

--ORDER BY Dimension_Name;
--GO



-- =========================================================
-- STEP 23
-- Validate order-to-dimension relationships
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Total_Order_Rows,

--    COUNT_BIG(DISTINCT o.order_id)
--        AS Unique_Order_IDs,

--    SUM(
--        CASE
--            WHEN d.date_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Date_Relationships,

--    SUM(
--        CASE
--            WHEN c.city_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_City_Relationships,

--    SUM(
--        CASE
--            WHEN s.store_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Store_Relationships,

--    SUM(
--        CASE
--            WHEN cu.customer_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Customer_Relationships,

--    SUM(
--        CASE
--            WHEN h.hour_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Hour_Relationships

--FROM analytics.vw_order_enriched AS o

--LEFT JOIN reporting.vw_pbi_dim_date AS d
--    ON CAST(o.created_at_ist AS DATE)
--       = d.calendar_date

--LEFT JOIN reporting.vw_pbi_dim_city AS c
--    ON o.order_city = c.city_key

--LEFT JOIN reporting.vw_pbi_dim_store AS s
--    ON o.store_id = s.store_key

--LEFT JOIN reporting.vw_pbi_dim_customer AS cu
--    ON o.customer_id = cu.customer_key

--LEFT JOIN reporting.vw_pbi_dim_hour AS h
--    ON DATEPART(HOUR, o.created_at_ist)
--       = h.hour_key;
--GO



-- =========================================================
-- STEP 24
-- Validate post-launch experiment relationships
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Post_Launch_Orders,

--    COUNT_BIG(DISTINCT o.order_id)
--        AS Unique_Orders,

--    SUM(
--        CASE
--            WHEN e.experiment_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Experiment_Relationships,

--    SUM(
--        CASE
--            WHEN e.experiment_key = 'free_delivery'
--            THEN 1 ELSE 0
--        END
--    ) AS Free_Delivery_Orders,

--    SUM(
--        CASE
--            WHEN e.experiment_key = 'control'
--            THEN 1 ELSE 0
--        END
--    ) AS Control_Orders

--FROM analytics.vw_order_economics AS o

--LEFT JOIN reporting.vw_pbi_dim_experiment AS e
--    ON o.experiment_group = e.experiment_key;
--GO


-- Validate night experiment distribution
--SELECT
--    e.experiment_label,

--    COUNT_BIG(*) AS Night_Orders,

--    COUNT(DISTINCT o.customer_id)
--        AS Night_Customers,

--    CAST(
--        SUM(o.gmv)
--        AS DECIMAL(18,2)
--    ) AS Night_GMV,

--    CAST(
--        SUM(o.delivery_fee)
--        AS DECIMAL(18,2)
--    ) AS Delivery_Fee_Collected,

--    CAST(
--        SUM(o.contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Contribution_Margin

--FROM analytics.vw_order_economics AS o

--INNER JOIN reporting.vw_pbi_dim_experiment AS e
--    ON o.experiment_group = e.experiment_key

--WHERE o.is_night = 1

--GROUP BY
--    e.experiment_label,
--    e.experiment_sort

--ORDER BY
--    e.experiment_sort;
--GO



-- =========================================================
-- STEP 25
-- Generate Power BI dimension inventory
-- =========================================================

--SELECT
--    v.TABLE_SCHEMA AS Schema_Name,

--    v.TABLE_NAME AS View_Name,

--    COUNT(c.COLUMN_NAME) AS Total_Columns,

--    'Dimension' AS Model_Type,

--    'Created' AS Object_Status

--FROM INFORMATION_SCHEMA.VIEWS AS v

--INNER JOIN INFORMATION_SCHEMA.COLUMNS AS c
--    ON v.TABLE_SCHEMA = c.TABLE_SCHEMA
--    AND v.TABLE_NAME = c.TABLE_NAME

--WHERE v.TABLE_SCHEMA = 'reporting'

--AND v.TABLE_NAME LIKE 'vw[_]pbi[_]dim[_]%'

--GROUP BY
--    v.TABLE_SCHEMA,
--    v.TABLE_NAME

--ORDER BY
--    v.TABLE_NAME;
--GO


-- =========================================================
-- STEP 26
-- Create Power BI order-level reporting fact
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_fact_orders
--AS

--SELECT
--    o.*,

--    CONVERT(
--        INT,
--        CONVERT(
--            CHAR(8),
--            CAST(o.created_at_ist AS DATE),
--            112
--        )
--    ) AS pbi_date_key,

--    o.customer_id AS pbi_customer_key,

--    o.store_id AS pbi_store_key,

--    o.order_city AS pbi_city_key,

--    DATEPART(
--        HOUR,
--        o.created_at_ist
--    ) AS pbi_hour_key,

--    a.experiment_group AS pbi_experiment_key,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_delivered_count,

--    CAST(
--        CASE
--            WHEN o.status = 'CANCELLED'
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_cancelled_count,

--    CAST(
--        CASE
--            WHEN DATEPART(HOUR, o.created_at_ist)
--                 BETWEEN 0 AND 3
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_night_flag,

--    CASE
--        WHEN DATEPART(HOUR, o.created_at_ist)
--             BETWEEN 0 AND 3
--        THEN 'Night'

--        ELSE 'Day'
--    END AS pbi_time_segment,

--    CAST(
--        CASE
--            WHEN o.created_at_ist >= '20260928'
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_post_launch_flag,

--    CASE
--        WHEN o.created_at_ist >= '20260928'
--        THEN 'Post-Launch'

--        ELSE 'Pre-Launch'
--    END AS pbi_launch_period,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--                 AND DATEPART(HOUR, o.created_at_ist)
--                     BETWEEN 0 AND 3
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_night_delivered_count,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--                 AND DATEPART(HOUR, o.created_at_ist)
--                     BETWEEN 4 AND 23
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_day_delivered_count,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--                 AND o.delivered_minutes
--                     <= o.promised_minutes
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_on_time_count,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--                 AND o.delivered_minutes
--                     > o.promised_minutes
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_late_count,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--                 AND o.refund_amount > 0
--            THEN 1
--            ELSE 0
--        END AS INT
--    ) AS pbi_refunded_count,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--            THEN o.gmv
--            ELSE 0
--        END AS DECIMAL(18,2)
--    ) AS pbi_delivered_gmv,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--            THEN o.discount
--            ELSE 0
--        END AS DECIMAL(18,2)
--    ) AS pbi_delivered_discount,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--            THEN o.delivery_fee
--            ELSE 0
--        END AS DECIMAL(18,2)
--    ) AS pbi_delivered_fee,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--            THEN COALESCE(o.refund_amount, 0)
--            ELSE 0
--        END AS DECIMAL(18,2)
--    ) AS pbi_delivered_refund,

--    CAST(
--        CASE
--            WHEN o.status = 'DELIVERED'
--            THEN o.gmv - COALESCE(o.refund_amount, 0)
--            ELSE 0
--        END AS DECIMAL(18,2)
--    ) AS pbi_delivered_net_gmv

--FROM analytics.vw_order_enriched AS o

--LEFT JOIN core.experiment_assignment AS a
--    ON o.customer_id = a.customer_id;
--GO


-- =========================================================
-- STEP 27.1
-- Validate order reporting fact records
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    COUNT_BIG(DISTINCT order_id)
--        AS Unique_Orders,

--    COUNT_BIG(*)
--        - COUNT_BIG(DISTINCT order_id)
--        AS Duplicate_Orders,

--    SUM(pbi_delivered_count)
--        AS Delivered_Orders,

--    SUM(pbi_cancelled_count)
--        AS Cancelled_Orders,

--    SUM(pbi_refunded_count)
--        AS Refunded_Orders,

--    SUM(pbi_on_time_count)
--        AS On_Time_Orders,

--    SUM(pbi_late_count)
--        AS Late_Orders,

--    SUM(pbi_delivered_count)
--        - SUM(pbi_on_time_count)
--        - SUM(pbi_late_count)
--        AS Unclassified_Deliveries

--FROM reporting.vw_pbi_fact_orders;
--GO


-- =========================================================
-- STEP 27.2
-- Validate financial control totals
-- =========================================================

--SELECT
--    SUM(pbi_delivered_gmv)
--        AS Total_Delivered_GMV,

--    SUM(pbi_delivered_discount)
--        AS Total_Discount,

--    SUM(pbi_delivered_fee)
--        AS Total_Delivery_Fee,

--    SUM(pbi_delivered_refund)
--        AS Total_Refund,

--    SUM(pbi_delivered_net_gmv)
--        AS Total_Net_GMV,

--    SUM(pbi_delivered_gmv)
--        - SUM(pbi_delivered_refund)
--        - SUM(pbi_delivered_net_gmv)
--        AS Reconciliation_Difference

--FROM reporting.vw_pbi_fact_orders;
--GO


-- =========================================================
-- STEP 27.3
-- Validate post-launch dashboard KPIs
-- =========================================================

--SELECT
--    pbi_time_segment AS Time_Segment,

--    SUM(pbi_delivered_count)
--        AS Delivered_Orders,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Customers,

--    SUM(pbi_delivered_gmv)
--        AS Total_GMV,

--    SUM(pbi_delivered_net_gmv)
--        AS Net_GMV,

--    CAST(
--        SUM(pbi_delivered_gmv)
--        /
--        NULLIF(SUM(pbi_delivered_count), 0)
--        AS DECIMAL(18,2)
--    ) AS AOV,

--    CAST(
--        100.0 * SUM(pbi_on_time_count)
--        /
--        NULLIF(SUM(pbi_delivered_count), 0)
--        AS DECIMAL(10,2)
--    ) AS On_Time_Percentage,

--    CAST(
--        100.0 * SUM(pbi_delivered_refund)
--        /
--        NULLIF(SUM(pbi_delivered_gmv), 0)
--        AS DECIMAL(10,2)
--    ) AS Refund_Rate_Percentage

--FROM reporting.vw_pbi_fact_orders

--WHERE pbi_post_launch_flag = 1
--    AND pbi_delivered_count = 1

--GROUP BY
--    pbi_time_segment

--ORDER BY
--    pbi_time_segment DESC;
--GO


-- =========================================================
-- STEP 28
-- Create Power BI unit economics fact
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_fact_economics
--AS

--SELECT
--    e.order_id,

--    e.customer_id AS pbi_customer_key,

--    e.store_id AS pbi_store_key,

--    e.order_city AS pbi_city_key,

--    e.[hour] AS pbi_hour_key,

--    e.experiment_group AS pbi_experiment_key,

--    CONVERT(
--        INT,
--        CONVERT(CHAR(8), e.order_date, 112)
--    ) AS pbi_date_key,

--    e.rider_id,

--    e.created_at_ist,

--    e.order_date,

--    e.hour_label,

--    e.hour_band,

--    e.is_night,

--    CASE
--        WHEN e.is_night = 1
--        THEN 'Night'
--        ELSE 'Day'
--    END AS time_segment,

--    e.experiment_week,

--    e.is_treatment,

--    e.gmv,

--    e.discount,

--    e.delivery_fee,

--    e.refund_amount,

--    e.net_gmv,

--    e.promo_code,

--    e.is_refunded,

--    e.goods_margin_rate,

--    e.discounted_basket,

--    e.goods_margin,

--    e.net_revenue,

--    e.rider_cost,

--    e.packaging_cost,

--    e.variable_fulfilment_cost,

--    e.variable_contribution_margin,

--    e.store_night_orders,

--    e.allocated_night_store_cost,

--    e.total_operating_cost,

--    e.contribution_margin,

--    e.refund_adjusted_goods_margin,

--    e.refund_adjusted_net_revenue,

--    e.refund_adjusted_variable_cm,

--    e.refund_adjusted_contribution_margin,

--    e.contribution_status,

--    e.is_margin_positive,

--    e.promised_minutes,

--    e.delivered_minutes,

--    e.on_time,

--    CAST(1 AS INT)
--        AS delivered_order_count,

--    CAST(
--        CASE
--            WHEN e.contribution_margin > 0
--            THEN 1 ELSE 0
--        END AS INT
--    ) AS profitable_order_count,

--    CAST(
--        CASE
--            WHEN e.contribution_margin < 0
--            THEN 1 ELSE 0
--        END AS INT
--    ) AS loss_making_order_count,

--    CAST(
--        CASE
--            WHEN e.contribution_margin = 0
--            THEN 1 ELSE 0
--        END AS INT
--    ) AS break_even_order_count

--FROM analytics.vw_order_economics AS e;
--GO


-- =========================================================
-- STEP 29.1
-- Validate economics fact granularity
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Total_Records,

--    COUNT_BIG(DISTINCT order_id)
--        AS Unique_Orders,

--    COUNT_BIG(*)
--        - COUNT_BIG(DISTINCT order_id)
--        AS Duplicate_Orders,

--    SUM(delivered_order_count)
--        AS Delivered_Orders,

--    SUM(profitable_order_count)
--        AS Profitable_Orders,

--    SUM(loss_making_order_count)
--        AS Loss_Making_Orders,

--    SUM(break_even_order_count)
--        AS Break_Even_Orders,

--    SUM(delivered_order_count)
--        - SUM(profitable_order_count)
--        - SUM(loss_making_order_count)
--        - SUM(break_even_order_count)
--        AS Unclassified_Orders

--FROM reporting.vw_pbi_fact_economics;
--GO


-- =========================================================
-- STEP 29.2
-- Validate financial reporting KPIs
-- =========================================================

--SELECT
--    time_segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    CAST(
--        SUM(gmv)
--        AS DECIMAL(18,2)
--    ) AS Total_GMV,

--    CAST(
--        SUM(net_revenue)
--        AS DECIMAL(18,2)
--    ) AS Net_Revenue,

--    CAST(
--        SUM(rider_cost)
--        AS DECIMAL(18,2)
--    ) AS Rider_Cost,

--    CAST(
--        SUM(packaging_cost)
--        AS DECIMAL(18,2)
--    ) AS Packaging_Cost,

--    CAST(
--        SUM(variable_contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Variable_CM,

--    CAST(
--        SUM(allocated_night_store_cost)
--        AS DECIMAL(18,2)
--    ) AS Night_Store_Cost,

--    CAST(
--        SUM(contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Total_CM,

--    CAST(
--        SUM(contribution_margin)
--        /
--        NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        SUM(refund_adjusted_contribution_margin)
--        /
--        NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(18,2)
--    ) AS Refund_Adjusted_CM_Per_Order

--FROM reporting.vw_pbi_fact_economics

--GROUP BY time_segment

--ORDER BY time_segment DESC;
--GO


-- =========================================================
-- STEP 29.3
-- Validate city-level night profitability
-- =========================================================

--SELECT
--    pbi_city_key AS City,

--    COUNT_BIG(*) AS Night_Orders,

--    CAST(
--        SUM(gmv)
--        AS DECIMAL(18,2)
--    ) AS Night_GMV,

--    CAST(
--        SUM(contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Total_CM,

--    CAST(
--        SUM(contribution_margin)
--        /
--        NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        SUM(variable_contribution_margin)
--        /
--        NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order

--FROM reporting.vw_pbi_fact_economics

--WHERE is_night = 1

--GROUP BY
--    pbi_city_key

--ORDER BY
--    CM_Per_Order ASC;
--GO


-- =========================================================
-- STEP 30
-- Create Power BI store-night economics fact
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_fact_store_night
--AS

--SELECT
--    s.*,

--    CONVERT(
--        INT,
--        CONVERT(CHAR(8), s.operating_date, 112)
--    ) AS pbi_date_key,

--    s.store_id AS pbi_store_key,

--    s.store_city AS pbi_city_key,

--    CONCAT(
--        s.store_id,
--        '_',
--        CONVERT(CHAR(8), s.operating_date, 112)
--    ) AS pbi_store_night_key,

--    CAST(1 AS INT)
--        AS pbi_store_night_count,

--    CAST(
--        CASE
--            WHEN s.night_orders = 0
--            THEN 1 ELSE 0
--        END AS INT
--    ) AS pbi_zero_order_night_count,

--    CAST(
--        CASE
--            WHEN s.night_orders > 0
--            THEN 1 ELSE 0
--        END AS INT
--    ) AS pbi_active_store_night_count,

--    CAST(
--        CASE
--            WHEN s.total_contribution_margin > 0
--            THEN 1 ELSE 0
--        END AS INT
--    ) AS pbi_profitable_store_night_count,

--    CAST(
--        CASE
--            WHEN s.total_contribution_margin < 0
--            THEN 1 ELSE 0
--        END AS INT
--    ) AS pbi_loss_store_night_count,

--    CASE
--        WHEN s.night_orders = 0
--        THEN 'Zero Orders'

--        WHEN s.total_contribution_margin > 0
--        THEN 'Profitable'

--        WHEN s.total_contribution_margin < 0
--        THEN 'Loss Making'

--        WHEN s.total_contribution_margin = 0
--        THEN 'Break Even'

--        ELSE 'Review'
--    END AS pbi_store_night_status

--FROM analytics.vw_store_night_economics AS s;
--GO


-- =========================================================
-- STEP 31.1
-- Validate store-night completeness
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Total_Store_Nights,

--    COUNT_BIG(DISTINCT pbi_store_night_key)
--        AS Unique_Store_Nights,

--    COUNT(DISTINCT pbi_store_key)
--        AS Night_Enabled_Stores,

--    COUNT(DISTINCT operating_date)
--        AS Operating_Days,

--    SUM(pbi_active_store_night_count)
--        AS Active_Store_Nights,

--    SUM(pbi_zero_order_night_count)
--        AS Zero_Order_Store_Nights,

--    SUM(night_orders)
--        AS Total_Night_Orders,

--    CAST(
--        SUM(fixed_cost_per_store_night)
--        AS DECIMAL(18,2)
--    ) AS Total_Fixed_Cost,

--    CAST(
--        SUM(total_contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Total_Contribution_Margin

--FROM reporting.vw_pbi_fact_store_night;
--GO


-- =========================================================
-- STEP 31.2
-- Validate individual store coverage
-- =========================================================

--SELECT
--    pbi_city_key AS City,

--    pbi_store_key AS Store_ID,

--    COUNT(*) AS Operating_Nights,

--    SUM(night_orders)
--        AS Night_Orders,

--    SUM(pbi_zero_order_night_count)
--        AS Zero_Order_Nights,

--    CAST(
--        SUM(fixed_cost_per_store_night)
--        AS DECIMAL(18,2)
--    ) AS Total_Fixed_Cost,

--    CAST(
--        SUM(total_variable_cm)
--        AS DECIMAL(18,2)
--    ) AS Total_Variable_CM,

--    CAST(
--        SUM(total_contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Total_CM,

--    CASE
--        WHEN COUNT(*) = 56
--             AND COUNT(DISTINCT operating_date) = 56
--             AND SUM(fixed_cost_per_store_night)
--                 = 128800
--        THEN 'PASS'

--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM reporting.vw_pbi_fact_store_night

--GROUP BY
--    pbi_city_key,
--    pbi_store_key

--ORDER BY
--    Total_CM DESC;
--GO


-- =========================================================
-- STEP 32
-- Reconcile order and store-night financial facts
-- =========================================================

--;WITH Order_Level AS
--(
--    SELECT
--        COUNT_BIG(*) AS Night_Orders,

--        SUM(variable_contribution_margin)
--            AS Variable_CM,

--        SUM(allocated_night_store_cost)
--            AS Allocated_Fixed_Cost,

--        SUM(contribution_margin)
--            AS Total_CM

--    FROM reporting.vw_pbi_fact_economics

--    WHERE is_night = 1
--),

--Store_Level AS
--(
--    SELECT
--        SUM(night_orders)
--            AS Night_Orders,

--        SUM(total_variable_cm)
--            AS Variable_CM,

--        SUM(fixed_cost_per_store_night)
--            AS Total_Fixed_Cost,

--        SUM(total_contribution_margin)
--            AS Total_CM,

--        SUM(
--            CASE
--                WHEN night_orders = 0
--                THEN fixed_cost_per_store_night
--                ELSE 0
--            END
--        ) AS Unallocated_Fixed_Cost

--    FROM reporting.vw_pbi_fact_store_night
--),

--Reconciliation AS
--(
--    SELECT
--        'Night Orders' AS Metric,

--        CAST(o.Night_Orders AS DECIMAL(24,6))
--            AS Order_Level_Value,

--        CAST(s.Night_Orders AS DECIMAL(24,6))
--            AS Store_Level_Value

--    FROM Order_Level AS o
--    CROSS JOIN Store_Level AS s

--    UNION ALL

--    SELECT
--        'Variable Contribution Margin',

--        CAST(o.Variable_CM AS DECIMAL(24,6)),

--        CAST(s.Variable_CM AS DECIMAL(24,6))

--    FROM Order_Level AS o
--    CROSS JOIN Store_Level AS s

--    UNION ALL

--    SELECT
--        'Total Fixed Store Cost',

--        CAST(
--            o.Allocated_Fixed_Cost
--            + s.Unallocated_Fixed_Cost
--            AS DECIMAL(24,6)
--        ),

--        CAST(
--            s.Total_Fixed_Cost
--            AS DECIMAL(24,6)
--        )

--    FROM Order_Level AS o
--    CROSS JOIN Store_Level AS s

--    UNION ALL

--    SELECT
--        'Total Contribution Margin',

--        CAST(
--            o.Total_CM
--            - s.Unallocated_Fixed_Cost
--            AS DECIMAL(24,6)
--        ),

--        CAST(
--            s.Total_CM
--            AS DECIMAL(24,6)
--        )

--    FROM Order_Level AS o
--    CROSS JOIN Store_Level AS s
--)

--SELECT
--    Metric,

--    CAST(
--        Order_Level_Value AS DECIMAL(24,2)
--    ) AS Order_Level_Value,

--    CAST(
--        Store_Level_Value AS DECIMAL(24,2)
--    ) AS Store_Level_Value,

--    CAST(
--        Order_Level_Value - Store_Level_Value
--        AS DECIMAL(24,2)
--    ) AS Difference,

--    CASE
--        WHEN ABS(
--            Order_Level_Value
--            - Store_Level_Value
--        ) < 0.01
--        THEN 'PASS'

--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM Reconciliation;
--GO


-- =========================================================
-- STEP 33
-- Create Power BI experiment user fact
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_fact_experiment
--AS

--SELECT
--    e.*,

--    e.customer_id AS pbi_customer_key,

--    a.experiment_group AS pbi_experiment_key,

--    c.customer_city AS pbi_customer_city,

--    CAST(1 AS INT)
--        AS pbi_assigned_user_count

--FROM analytics.vw_experiment_user_metrics AS e

--LEFT JOIN core.experiment_assignment AS a
--    ON e.customer_id = a.customer_id

--LEFT JOIN core.dim_customers AS c
--    ON e.customer_id = c.customer_id;
--GO


-- =========================================================
-- STEP 34
-- Validate experiment reporting population
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Total_Records,

--    COUNT_BIG(DISTINCT pbi_customer_key)
--        AS Unique_Customers,

--    COUNT_BIG(*)
--        - COUNT_BIG(DISTINCT pbi_customer_key)
--        AS Duplicate_Customers,

--    SUM(pbi_assigned_user_count)
--        AS Assigned_Users,

--    SUM(
--        CASE
--            WHEN pbi_experiment_key = 'control'
--            THEN 1 ELSE 0
--        END
--    ) AS Control_Users,

--    SUM(
--        CASE
--            WHEN pbi_experiment_key = 'free_delivery'
--            THEN 1 ELSE 0
--        END
--    ) AS Free_Delivery_Users,

--    SUM(
--        CASE
--            WHEN pbi_experiment_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Assignments,

--    SUM(
--        CASE
--            WHEN pbi_customer_city IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Customer_Cities

--FROM reporting.vw_pbi_fact_experiment;
--GO


-- =========================================================
-- STEP 35
-- Create Power BI weekly experiment fact
-- =========================================================

--CREATE OR ALTER VIEW
--    reporting.vw_pbi_fact_experiment_weekly
--AS

--SELECT
--    w.*,

--    w.customer_id AS pbi_customer_key,

--    a.experiment_group AS pbi_experiment_key,

--    c.customer_city AS pbi_customer_city,

--    CONCAT(
--        w.customer_id,
--        '_W',
--        w.experiment_week
--    ) AS pbi_customer_week_key,

--    DATEADD(
--        DAY,
--        (w.experiment_week - 1) * 7,
--        CAST('20260928' AS DATE)
--    ) AS pbi_week_start_date,

--    DATEADD(
--        DAY,
--        (w.experiment_week - 1) * 7 + 6,
--        CAST('20260928' AS DATE)
--    ) AS pbi_week_end_date,

--    CONVERT(
--        INT,
--        CONVERT(
--            CHAR(8),
--            DATEADD(
--                DAY,
--                (w.experiment_week - 1) * 7,
--                CAST('20260928' AS DATE)
--            ),
--            112
--        )
--    ) AS pbi_week_start_date_key,

--    CONCAT(
--        'Week ',
--        w.experiment_week
--    ) AS pbi_week_label,

--    CASE
--        WHEN w.experiment_week BETWEEN 1 AND 4
--        THEN 'Early Period'

--        WHEN w.experiment_week BETWEEN 5 AND 8
--        THEN 'Late Period'

--        ELSE 'Review'
--    END AS pbi_experiment_period,

--    CAST(1 AS INT)
--        AS pbi_assigned_user_week_count

--FROM analytics.vw_experiment_user_week AS w

--LEFT JOIN core.experiment_assignment AS a
--    ON w.customer_id = a.customer_id

--LEFT JOIN core.dim_customers AS c
--    ON w.customer_id = c.customer_id;
--GO


-- =========================================================
-- STEP 36.1
-- Validate experiment user-week granularity
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Total_User_Week_Records,

--    COUNT_BIG(DISTINCT pbi_customer_week_key)
--        AS Unique_User_Week_Records,

--    COUNT_BIG(DISTINCT pbi_customer_key)
--        AS Unique_Customers,

--    COUNT(DISTINCT experiment_week)
--        AS Experiment_Weeks,

--    MIN(pbi_week_start_date)
--        AS First_Week_Start,

--    MAX(pbi_week_end_date)
--        AS Last_Week_End,

--    COUNT_BIG(*)
--        - COUNT_BIG(DISTINCT pbi_customer_week_key)
--        AS Duplicate_User_Week_Records

--FROM reporting.vw_pbi_fact_experiment_weekly;
--GO


-- =========================================================
-- STEP 36.2
-- Validate weekly experiment group consistency
-- =========================================================

--SELECT
--    experiment_week,

--    pbi_week_label,

--    pbi_experiment_period,

--    COUNT_BIG(*) AS Assigned_Users,

--    COUNT(DISTINCT pbi_customer_key)
--        AS Unique_Customers,

--    SUM(
--        CASE
--            WHEN pbi_experiment_key = 'control'
--            THEN 1 ELSE 0
--        END
--    ) AS Control_Users,

--    SUM(
--        CASE
--            WHEN pbi_experiment_key = 'free_delivery'
--            THEN 1 ELSE 0
--        END
--    ) AS Free_Delivery_Users,

--    CASE
--        WHEN COUNT_BIG(*) = 42000

--            AND COUNT(DISTINCT pbi_customer_key)
--                = 42000

--            AND SUM(
--                CASE
--                    WHEN pbi_experiment_key = 'control'
--                    THEN 1 ELSE 0
--                END
--            ) = 20902

--            AND SUM(
--                CASE
--                    WHEN pbi_experiment_key = 'free_delivery'
--                    THEN 1 ELSE 0
--                END
--            ) = 21098

--        THEN 'PASS'

--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM reporting.vw_pbi_fact_experiment_weekly

--GROUP BY
--    experiment_week,
--    pbi_week_label,
--    pbi_experiment_period

--ORDER BY
--    experiment_week;
--GO


-- =========================================================
-- STEP 37
-- Create Power BI customer behaviour fact
-- =========================================================

--CREATE OR ALTER VIEW
--    reporting.vw_pbi_fact_customer_behaviour
--AS

--SELECT
--    b.*,

--    b.customer_id AS pbi_customer_key,

--    a.experiment_group AS pbi_experiment_key,

--    c.customer_city AS pbi_customer_city,

--    CAST(1 AS INT)
--        AS pbi_customer_count

--FROM analytics.vw_customer_behaviour AS b

--LEFT JOIN core.experiment_assignment AS a
--    ON b.customer_id = a.customer_id

--LEFT JOIN core.dim_customers AS c
--    ON b.customer_id = c.customer_id;
--GO


-- =========================================================
-- STEP 38
-- Validate customer behaviour fact
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Total_Customers,

--    COUNT_BIG(DISTINCT pbi_customer_key)
--        AS Unique_Customers,

--    COUNT_BIG(*)
--        - COUNT_BIG(DISTINCT pbi_customer_key)
--        AS Duplicate_Customers,

--    SUM(pbi_customer_count)
--        AS Customer_Count,

--    COUNT(DISTINCT pbi_customer_city)
--        AS Total_Cities,

--    SUM(
--        CASE
--            WHEN pbi_customer_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Customer_Keys,

--    SUM(
--        CASE
--            WHEN pbi_experiment_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Experiment_Keys,

--    SUM(
--        CASE
--            WHEN pbi_customer_city IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Customer_Cities

--FROM reporting.vw_pbi_fact_customer_behaviour;
--GO


-- =========================================================
-- STEP 39
-- Create Power BI retention cohort fact
-- =========================================================

--CREATE OR ALTER VIEW reporting.vw_pbi_fact_retention
--AS

--SELECT
--    r.*

--FROM analytics.vw_night_cohort_retention AS r;
--GO


-- =========================================================
-- STEP 40
-- Validate retention reporting fact
-- =========================================================

--SELECT
--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_night_cohort_retention
--    ) AS Original_Retention_Records,

--    (
--        SELECT COUNT_BIG(*)
--        FROM reporting.vw_pbi_fact_retention
--    ) AS Reporting_Retention_Records,

--    (
--        SELECT COUNT_BIG(*)
--        FROM reporting.vw_pbi_fact_retention
--    )
--    -
--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_night_cohort_retention
--    ) AS Record_Difference;
--GO


-- Preview retention data
--SELECT TOP (50) *
--FROM reporting.vw_pbi_fact_retention;
--GO


-- Inspect retention fields
--SELECT
--    ORDINAL_POSITION,
--    COLUMN_NAME,
--    DATA_TYPE,
--    NUMERIC_PRECISION,
--    NUMERIC_SCALE,
--    IS_NULLABLE

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE TABLE_SCHEMA = 'reporting'

--AND TABLE_NAME = 'vw_pbi_fact_retention'

--ORDER BY ORDINAL_POSITION;
--GO


-- =========================================================
-- STEP 41
-- Validate Power BI reporting view inventory
-- =========================================================

--;WITH Expected_Views AS
--(
--    SELECT *
--    FROM
--    (
--        VALUES

--        (1, 'Dimension', 'vw_pbi_dim_date'),
--        (2, 'Dimension', 'vw_pbi_dim_city'),
--        (3, 'Dimension', 'vw_pbi_dim_store'),
--        (4, 'Dimension', 'vw_pbi_dim_customer'),
--        (5, 'Dimension', 'vw_pbi_dim_hour'),
--        (6, 'Dimension', 'vw_pbi_dim_experiment'),

--        (7, 'Fact', 'vw_pbi_fact_orders'),
--        (8, 'Fact', 'vw_pbi_fact_economics'),
--        (9, 'Fact', 'vw_pbi_fact_store_night'),
--        (10, 'Fact', 'vw_pbi_fact_experiment'),
--        (11, 'Fact', 'vw_pbi_fact_experiment_weekly'),
--        (12, 'Fact', 'vw_pbi_fact_customer_behaviour'),
--        (13, 'Fact', 'vw_pbi_fact_retention')

--    ) AS Expected
--    (
--        View_Number,
--        Model_Type,
--        View_Name
--    )
--)

--SELECT
--    e.View_Number,

--    e.Model_Type,

--    e.View_Name,

--    COUNT(c.COLUMN_NAME)
--        AS Total_Columns,

--    CASE
--        WHEN v.TABLE_NAME IS NOT NULL
--             AND COUNT(c.COLUMN_NAME) > 0
--        THEN 'AVAILABLE'

--        ELSE 'MISSING'
--    END AS View_Status

--FROM Expected_Views AS e

--LEFT JOIN INFORMATION_SCHEMA.VIEWS AS v
--    ON e.View_Name = v.TABLE_NAME
--    AND v.TABLE_SCHEMA = 'reporting'

--LEFT JOIN INFORMATION_SCHEMA.COLUMNS AS c
--    ON v.TABLE_SCHEMA = c.TABLE_SCHEMA
--    AND v.TABLE_NAME = c.TABLE_NAME

--GROUP BY
--    e.View_Number,
--    e.Model_Type,
--    e.View_Name,
--    v.TABLE_NAME

--ORDER BY e.View_Number;
--GO


-- =========================================================
-- STEP 42
-- Generate complete Power BI reporting column inventory
-- =========================================================

--SELECT
--    TABLE_SCHEMA AS Schema_Name,

--    TABLE_NAME AS View_Name,

--    CASE
--        WHEN TABLE_NAME LIKE 'vw[_]pbi[_]dim[_]%'
--        THEN 'Dimension'

--        WHEN TABLE_NAME LIKE 'vw[_]pbi[_]fact[_]%'
--        THEN 'Fact'

--        ELSE 'Other'
--    END AS Model_Type,

--    ORDINAL_POSITION AS Column_Position,

--    COLUMN_NAME AS Column_Name,

--    DATA_TYPE AS Data_Type,

--    CHARACTER_MAXIMUM_LENGTH
--        AS Maximum_Length,

--    NUMERIC_PRECISION
--        AS Numeric_Precision,

--    NUMERIC_SCALE
--        AS Numeric_Scale,

--    IS_NULLABLE AS Nullable,

--    CASE
--        WHEN COLUMN_NAME LIKE '%[_]key'
--        THEN 'Relationship Key'

--        WHEN DATA_TYPE IN
--        (
--            'date',
--            'datetime',
--            'datetime2'
--        )
--        THEN 'Date or Time'

--        WHEN COLUMN_NAME LIKE '%[_]sort'
--        THEN 'Sorting Column'

--        WHEN DATA_TYPE = 'bit'
--        THEN 'Boolean Flag'

--        WHEN DATA_TYPE IN
--        (
--            'decimal',
--            'numeric',
--            'float',
--            'money'
--        )
--        THEN 'Numeric Metric'

--        WHEN DATA_TYPE IN
--        (
--            'int',
--            'bigint',
--            'smallint',
--            'tinyint'
--        )
--        THEN 'Integer Attribute or Metric'

--        ELSE 'Descriptive Attribute'
--    END AS Suggested_Usage

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE TABLE_SCHEMA = 'reporting'

--AND
--(
--    TABLE_NAME LIKE 'vw[_]pbi[_]dim[_]%'

--    OR

--    TABLE_NAME LIKE 'vw[_]pbi[_]fact[_]%'
--)

--ORDER BY
--    Model_Type,
--    TABLE_NAME,
--    ORDINAL_POSITION;
--GO


-- =========================================================
-- STEP 43
-- Verify Power BI reporting view availability
-- =========================================================

--USE Zippto_Night_Owl;
--GO

--SELECT
--    COUNT(*) AS Total_PowerBI_Views,

--    SUM(
--        CASE
--            WHEN TABLE_NAME LIKE 'vw[_]pbi[_]dim[_]%'
--            THEN 1 ELSE 0
--        END
--    ) AS Dimension_Views,

--    SUM(
--        CASE
--            WHEN TABLE_NAME LIKE 'vw[_]pbi[_]fact[_]%'
--            THEN 1 ELSE 0
--        END
--    ) AS Fact_Views,

--    CASE
--        WHEN COUNT(*) = 13

--        AND SUM(
--            CASE
--                WHEN TABLE_NAME LIKE 'vw[_]pbi[_]dim[_]%'
--                THEN 1 ELSE 0
--            END
--        ) = 6

--        AND SUM(
--            CASE
--                WHEN TABLE_NAME LIKE 'vw[_]pbi[_]fact[_]%'
--                THEN 1 ELSE 0
--            END
--        ) = 7

--        THEN 'PASS'

--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM INFORMATION_SCHEMA.VIEWS

--WHERE TABLE_SCHEMA = 'reporting'

--AND TABLE_NAME LIKE 'vw[_]pbi[_]%';
--GO



-- =========================================================
-- STEP 44
-- Initialize final reporting validation framework
-- =========================================================

--DROP TABLE IF EXISTS #PBI_Validation;
--GO

--CREATE TABLE #PBI_Validation
--(
--    Validation_ID INT IDENTITY(1,1),

--    Validation_Category VARCHAR(100),

--    Validation_Name VARCHAR(200),

--    Expected_Value DECIMAL(28,6),

--    Actual_Value DECIMAL(28,6),

--    Allowed_Tolerance DECIMAL(18,6)
--);
--GO


-- Insert record count validations
--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Record Count',
--    'Date Dimension',
--    140,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_dim_date

--UNION ALL

--SELECT
--    'Record Count',
--    'City Dimension',
--    4,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_dim_city

--UNION ALL

--SELECT
--    'Record Count',
--    'Store Dimension',
--    28,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_dim_store

--UNION ALL

--SELECT
--    'Record Count',
--    'Customer Dimension',
--    (SELECT COUNT_BIG(*) FROM core.dim_customers),
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_dim_customer

--UNION ALL

--SELECT
--    'Record Count',
--    'Hour Dimension',
--    24,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_dim_hour

--UNION ALL

--SELECT
--    'Record Count',
--    'Experiment Dimension',
--    2,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_dim_experiment

--UNION ALL

--SELECT
--    'Record Count',
--    'Orders Fact',
--    325642,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_fact_orders

--UNION ALL

--SELECT
--    'Record Count',
--    'Economics Fact',
--    173726,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_fact_economics

--UNION ALL

--SELECT
--    'Record Count',
--    'Store Night Fact',
--    896,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_fact_store_night

--UNION ALL

--SELECT
--    'Record Count',
--    'Experiment Fact',
--    42000,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_fact_experiment

--UNION ALL

--SELECT
--    'Record Count',
--    'Experiment Weekly Fact',
--    336000,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_fact_experiment_weekly

--UNION ALL

--SELECT
--    'Record Count',
--    'Customer Behaviour Fact',
--    42000,
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_fact_customer_behaviour

--UNION ALL

--SELECT
--    'Record Count',
--    'Retention Fact',
--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_night_cohort_retention
--    ),
--    COUNT_BIG(*),
--    0
--FROM reporting.vw_pbi_fact_retention;
--GO


-- Display validation results
--SELECT
--    Validation_ID,

--    Validation_Name,

--    CAST(Expected_Value AS BIGINT)
--        AS Expected_Rows,

--    CAST(Actual_Value AS BIGINT)
--        AS Actual_Rows,

--    CAST(
--        Actual_Value - Expected_Value
--        AS BIGINT
--    ) AS Difference,

--    CASE
--        WHEN Actual_Value = Expected_Value
--        THEN 'PASS'
--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM #PBI_Validation

--WHERE Validation_Category = 'Record Count'

--ORDER BY Validation_ID;
--GO


-- =========================================================
-- STEP 45
-- Validate order fact foreign key integrity
-- =========================================================

--DROP TABLE IF EXISTS #Order_Relationship_Check;
--GO

--SELECT
--    COUNT_BIG(*) AS Joined_Rows,

--    COUNT_BIG(DISTINCT o.order_id)
--        AS Unique_Orders,

--    SUM(
--        CASE WHEN d.date_key IS NULL
--        THEN 1 ELSE 0 END
--    ) AS Missing_Date,

--    SUM(
--        CASE WHEN c.city_key IS NULL
--        THEN 1 ELSE 0 END
--    ) AS Missing_City,

--    SUM(
--        CASE WHEN s.store_key IS NULL
--        THEN 1 ELSE 0 END
--    ) AS Missing_Store,

--    SUM(
--        CASE WHEN cu.customer_key IS NULL
--        THEN 1 ELSE 0 END
--    ) AS Missing_Customer,

--    SUM(
--        CASE WHEN h.hour_key IS NULL
--        THEN 1 ELSE 0 END
--    ) AS Missing_Hour,

--    SUM(
--        CASE
--            WHEN o.pbi_post_launch_flag = 1
--                 AND e.experiment_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Post_Launch_Experiment,

--    SUM(
--        CASE
--            WHEN o.pbi_city_key <> s.city_key
--            THEN 1 ELSE 0
--        END
--    ) AS Store_City_Mismatch

--INTO #Order_Relationship_Check

--FROM reporting.vw_pbi_fact_orders AS o

--LEFT JOIN reporting.vw_pbi_dim_date AS d
--    ON o.pbi_date_key = d.date_key

--LEFT JOIN reporting.vw_pbi_dim_city AS c
--    ON o.pbi_city_key = c.city_key

--LEFT JOIN reporting.vw_pbi_dim_store AS s
--    ON o.pbi_store_key = s.store_key

--LEFT JOIN reporting.vw_pbi_dim_customer AS cu
--    ON o.pbi_customer_key = cu.customer_key

--LEFT JOIN reporting.vw_pbi_dim_hour AS h
--    ON o.pbi_hour_key = h.hour_key

--LEFT JOIN reporting.vw_pbi_dim_experiment AS e
--    ON o.pbi_experiment_key = e.experiment_key;
--GO

--SELECT *
--FROM #Order_Relationship_Check;
--GO


-- Save validation results
--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Order Relationships',
--    v.Check_Name,
--    v.Expected,
--    v.Actual,
--    0

--FROM #Order_Relationship_Check AS r

--CROSS APPLY
--(
--    VALUES
--    ('Joined Order Rows', 325642, r.Joined_Rows),
--    ('Unique Order IDs', 325642, r.Unique_Orders),
--    ('Missing Date Keys', 0, r.Missing_Date),
--    ('Missing City Keys', 0, r.Missing_City),
--    ('Missing Store Keys', 0, r.Missing_Store),
--    ('Missing Customer Keys', 0, r.Missing_Customer),
--    ('Missing Hour Keys', 0, r.Missing_Hour),
--    ('Missing Experiment Keys', 0,
--        r.Missing_Post_Launch_Experiment),
--    ('Store City Mismatch', 0,
--        r.Store_City_Mismatch)

--) AS v(Check_Name, Expected, Actual);
--GO


-- =========================================================
-- STEP 46.1
-- Validate economics fact relationships
-- =========================================================

--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Economics Relationships',
--    'Invalid Economics Dimension Keys',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_economics AS f

--LEFT JOIN reporting.vw_pbi_dim_date AS d
--    ON f.pbi_date_key = d.date_key

--LEFT JOIN reporting.vw_pbi_dim_city AS c
--    ON f.pbi_city_key = c.city_key

--LEFT JOIN reporting.vw_pbi_dim_store AS s
--    ON f.pbi_store_key = s.store_key

--LEFT JOIN reporting.vw_pbi_dim_customer AS cu
--    ON f.pbi_customer_key = cu.customer_key

--LEFT JOIN reporting.vw_pbi_dim_hour AS h
--    ON f.pbi_hour_key = h.hour_key

--LEFT JOIN reporting.vw_pbi_dim_experiment AS e
--    ON f.pbi_experiment_key = e.experiment_key

--WHERE d.date_key IS NULL
--    OR c.city_key IS NULL
--    OR s.store_key IS NULL
--    OR cu.customer_key IS NULL
--    OR h.hour_key IS NULL
--    OR e.experiment_key IS NULL
--    OR d.is_post_launch <> 1;
--GO


-- =========================================================
-- STEP 46.2
-- Validate store-night fact relationships
-- =========================================================

--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Store Night Relationships',
--    'Invalid Store Night Dimension Keys',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_store_night AS f

--LEFT JOIN reporting.vw_pbi_dim_date AS d
--    ON f.pbi_date_key = d.date_key

--LEFT JOIN reporting.vw_pbi_dim_store AS s
--    ON f.pbi_store_key = s.store_key

--LEFT JOIN reporting.vw_pbi_dim_city AS c
--    ON f.pbi_city_key = c.city_key

--WHERE d.date_key IS NULL
--    OR s.store_key IS NULL
--    OR c.city_key IS NULL
--    OR s.night_enabled <> 1
--    OR d.is_post_launch <> 1
--    OR s.city_key <> f.pbi_city_key;
--GO


-- =========================================================
-- STEP 46.3
-- Validate complete night operating calendar
-- =========================================================

--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Store Night Relationships',
--    'Missing Store Night Combinations',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_dim_store AS s

--CROSS JOIN reporting.vw_pbi_dim_date AS d

--LEFT JOIN reporting.vw_pbi_fact_store_night AS f
--    ON s.store_key = f.pbi_store_key
--    AND d.date_key = f.pbi_date_key

--WHERE s.night_enabled = 1
--    AND d.is_post_launch = 1
--    AND f.pbi_store_night_key IS NULL;
--GO



-- =========================================================
-- STEP 47
-- Validate customer and experiment relationships
-- =========================================================

--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Experiment Relationships',
--    'Missing Assigned Customers',
--    0,
--    COUNT_BIG(*),
--    0

--FROM core.experiment_assignment AS a

--LEFT JOIN reporting.vw_pbi_fact_experiment AS f
--    ON a.customer_id = f.pbi_customer_key

--WHERE f.pbi_customer_key IS NULL

--UNION ALL

--SELECT
--    'Experiment Relationships',
--    'Incorrect Experiment Assignment',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_experiment AS f

--LEFT JOIN core.experiment_assignment AS a
--    ON f.pbi_customer_key = a.customer_id

--WHERE a.customer_id IS NULL
--    OR f.pbi_experiment_key IS NULL
--    OR f.pbi_experiment_key <> a.experiment_group

--UNION ALL

--SELECT
--    'Experiment Relationships',
--    'Duplicate Experiment Customers',
--    0,
--    COUNT_BIG(*)
--        - COUNT_BIG(DISTINCT pbi_customer_key),
--    0

--FROM reporting.vw_pbi_fact_experiment

--UNION ALL

--SELECT
--    'Experiment Relationships',
--    'Customers Without Eight Experiment Weeks',
--    0,
--    COUNT_BIG(*),
--    0

--FROM
--(
--    SELECT
--        a.customer_id

--    FROM core.experiment_assignment AS a

--    LEFT JOIN reporting.vw_pbi_fact_experiment_weekly AS w
--        ON a.customer_id = w.pbi_customer_key

--    GROUP BY a.customer_id

--    HAVING COUNT(w.pbi_customer_key) <> 8
--        OR COUNT(DISTINCT w.experiment_week) <> 8
--        OR MIN(w.experiment_week) <> 1
--        OR MAX(w.experiment_week) <> 8

--) AS Invalid_Weeks

--UNION ALL

--SELECT
--    'Experiment Relationships',
--    'Weekly Assignment Mismatches',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_experiment_weekly AS w

--LEFT JOIN core.experiment_assignment AS a
--    ON w.pbi_customer_key = a.customer_id

--WHERE a.customer_id IS NULL
--    OR w.pbi_experiment_key IS NULL
--    OR w.pbi_experiment_key <> a.experiment_group

--UNION ALL

--SELECT
--    'Customer Relationships',
--    'Missing Customer Behaviour Records',
--    0,
--    COUNT_BIG(*),
--    0

--FROM core.experiment_assignment AS a

--LEFT JOIN reporting.vw_pbi_fact_customer_behaviour AS b
--    ON a.customer_id = b.pbi_customer_key

--WHERE b.pbi_customer_key IS NULL;
--GO


-- Display results
--SELECT
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,

--    CASE
--        WHEN Actual_Value = Expected_Value
--        THEN 'PASS'
--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM #PBI_Validation

--WHERE Validation_Category IN
--(
--    'Experiment Relationships',
--    'Customer Relationships'
--);
--GO


-- =========================================================
-- STEP 48
-- Cross-fact reconciliation
-- SQL Server compatible execution version
-- =========================================================

--DROP TABLE IF EXISTS #Cross_Fact_Check;
--GO

--;WITH Delivered_Orders AS
--(
--    SELECT
--        order_id,
--        pbi_date_key,
--        pbi_customer_key,
--        pbi_store_key,
--        pbi_city_key,
--        pbi_hour_key,
--        pbi_experiment_key,
--        pbi_delivered_gmv,
--        pbi_delivered_discount,
--        pbi_delivered_fee,
--        pbi_delivered_refund,
--        pbi_delivered_net_gmv

--    FROM reporting.vw_pbi_fact_orders

--    WHERE pbi_delivered_count = 1
--        AND pbi_post_launch_flag = 1
--),

--Order_Comparison AS
--(
--    SELECT
--        o.order_id AS Operational_Order_ID,

--        e.order_id AS Financial_Order_ID,

--        CASE
--            WHEN EXISTS
--            (
--                SELECT
--                    o.pbi_date_key,
--                    o.pbi_customer_key,
--                    o.pbi_store_key,
--                    o.pbi_city_key,
--                    o.pbi_hour_key,
--                    o.pbi_experiment_key

--                EXCEPT

--                SELECT
--                    e.pbi_date_key,
--                    e.pbi_customer_key,
--                    e.pbi_store_key,
--                    e.pbi_city_key,
--                    e.pbi_hour_key,
--                    e.pbi_experiment_key
--            )
--            THEN 1 ELSE 0
--        END AS Dimension_Mismatch,

--        CASE
--            WHEN EXISTS
--            (
--                SELECT
--                    o.pbi_delivered_gmv,
--                    o.pbi_delivered_discount,
--                    o.pbi_delivered_fee,
--                    o.pbi_delivered_refund,
--                    o.pbi_delivered_net_gmv

--                EXCEPT

--                SELECT
--                    e.gmv,
--                    e.discount,
--                    e.delivery_fee,
--                    e.refund_amount,
--                    e.net_gmv
--            )
--            THEN 1 ELSE 0
--        END AS Financial_Mismatch

--    FROM Delivered_Orders AS o

--    FULL OUTER JOIN reporting.vw_pbi_fact_economics AS e
--        ON o.order_id = e.order_id
--)

--SELECT
--    COUNT_BIG(*) AS Reconciled_Rows,

--    SUM(
--        CASE
--            WHEN Operational_Order_ID IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_From_Orders,

--    SUM(
--        CASE
--            WHEN Financial_Order_ID IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_From_Economics,

--    SUM(Dimension_Mismatch)
--        AS Dimension_Mismatch,

--    SUM(Financial_Mismatch)
--        AS Financial_Mismatch

--INTO #Cross_Fact_Check

--FROM Order_Comparison;
--GO

--SELECT *
--FROM #Cross_Fact_Check;
--GO


-- Save reconciliation results
--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Cross Fact Reconciliation',
--    v.Check_Name,
--    v.Expected,
--    v.Actual,
--    0

--FROM #Cross_Fact_Check AS f

--CROSS APPLY
--(
--    VALUES
--    ('Reconciled Orders', 173726, f.Reconciled_Rows),
--    ('Missing Operational Orders', 0, f.Missing_From_Orders),
--    ('Missing Financial Orders', 0, f.Missing_From_Economics),
--    ('Dimension Key Mismatches', 0, f.Dimension_Mismatch),
--    ('Financial Value Mismatches', 0, f.Financial_Mismatch)

--) AS v(Check_Name, Expected, Actual);
--GO


-- =========================================================
-- STEP 49
-- Create dashboard KPI benchmark
-- =========================================================

--DROP TABLE IF EXISTS #Dashboard_KPI;
--GO

--;WITH Customer_Orders AS
--(
--    SELECT
--        CASE
--            WHEN GROUPING(pbi_time_segment) = 1
--            THEN 'Overall'
--            ELSE pbi_time_segment
--        END AS Time_Segment,

--        pbi_customer_key,

--        COUNT_BIG(*) AS Customer_Orders

--    FROM reporting.vw_pbi_fact_orders

--    WHERE pbi_post_launch_flag = 1
--        AND pbi_delivered_count = 1

--    GROUP BY GROUPING SETS
--    (
--        (pbi_time_segment, pbi_customer_key),
--        (pbi_customer_key)
--    )
--),

--Customer_Metrics AS
--(
--    SELECT
--        Time_Segment,

--        COUNT_BIG(*) AS Unique_Customers,

--        SUM(
--            CASE
--                WHEN Customer_Orders >= 2
--                THEN 1 ELSE 0
--            END
--        ) AS Repeat_Customers

--    FROM Customer_Orders

--    GROUP BY Time_Segment
--),

--Operational_Metrics AS
--(
--    SELECT
--        CASE
--            WHEN GROUPING(pbi_time_segment) = 1
--            THEN 'Overall'
--            ELSE pbi_time_segment
--        END AS Time_Segment,

--        COUNT_BIG(*) AS Delivered_Orders,

--        SUM(pbi_delivered_gmv) AS GMV,

--        SUM(pbi_delivered_net_gmv) AS Net_GMV,

--        SUM(pbi_delivered_refund) AS Refund_Amount,

--        SUM(pbi_on_time_count) AS On_Time_Orders

--    FROM reporting.vw_pbi_fact_orders

--    WHERE pbi_post_launch_flag = 1
--        AND pbi_delivered_count = 1

--    GROUP BY GROUPING SETS
--    (
--        (pbi_time_segment),
--        ()
--    )
--),

--Financial_Metrics AS
--(
--    SELECT
--        CASE
--            WHEN GROUPING(time_segment) = 1
--            THEN 'Overall'
--            ELSE time_segment
--        END AS Time_Segment,

--        SUM(variable_contribution_margin)
--            AS Variable_CM

--    FROM reporting.vw_pbi_fact_economics

--    GROUP BY GROUPING SETS
--    (
--        (time_segment),
--        ()
--    )
--),

--Fixed_Cost AS
--(
--    SELECT
--        SUM(fixed_cost_per_store_night)
--            AS Total_Fixed_Cost

--    FROM reporting.vw_pbi_fact_store_night
--)

--SELECT
--    o.Time_Segment,

--    o.Delivered_Orders,

--    c.Unique_Customers,

--    c.Repeat_Customers,

--    CAST(o.GMV AS DECIMAL(18,2))
--        AS GMV,

--    CAST(o.Net_GMV AS DECIMAL(18,2))
--        AS Net_GMV,

--    CAST(
--        o.GMV / NULLIF(o.Delivered_Orders, 0)
--        AS DECIMAL(18,2)
--    ) AS AOV,

--    CAST(
--        f.Variable_CM
--        - CASE
--            WHEN o.Time_Segment IN ('Night', 'Overall')
--            THEN x.Total_Fixed_Cost
--            ELSE 0
--          END
--        AS DECIMAL(18,2)
--    ) AS Total_Contribution_Margin,

--    CAST(
--        (
--            f.Variable_CM
--            - CASE
--                WHEN o.Time_Segment IN ('Night', 'Overall')
--                THEN x.Total_Fixed_Cost
--                ELSE 0
--              END
--        )
--        / NULLIF(o.Delivered_Orders, 0)
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        100.0 * c.Repeat_Customers
--        / NULLIF(c.Unique_Customers, 0)
--        AS DECIMAL(10,2)
--    ) AS Repeat_Rate_Pct,

--    CAST(
--        100.0 * o.On_Time_Orders
--        / NULLIF(o.Delivered_Orders, 0)
--        AS DECIMAL(10,2)
--    ) AS On_Time_Pct,

--    CAST(
--        100.0 * o.Refund_Amount
--        / NULLIF(o.GMV, 0)
--        AS DECIMAL(10,2)
--    ) AS Refund_Rate_Pct

--INTO #Dashboard_KPI

--FROM Operational_Metrics AS o

--INNER JOIN Customer_Metrics AS c
--    ON o.Time_Segment = c.Time_Segment

--INNER JOIN Financial_Metrics AS f
--    ON o.Time_Segment = f.Time_Segment

--CROSS JOIN Fixed_Cost AS x;
--GO

--SELECT *
--FROM #Dashboard_KPI

--ORDER BY
--    CASE Time_Segment
--        WHEN 'Overall' THEN 1
--        WHEN 'Night' THEN 2
--        WHEN 'Day' THEN 3
--    END;
--GO


-- =========================================================
-- STEP 50.1
-- Reconcile official business KPI answers
-- =========================================================

--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Business Answers',
--    'Q01 Delivered Orders',
--    316981,
--    SUM(pbi_delivered_count),
--    0

--FROM reporting.vw_pbi_fact_orders

--UNION ALL

--SELECT
--    'Business Answers',
--    'Q03 Night Order Share Percentage',
--    16.89,

--    CAST(
--        100.0 * SUM(pbi_night_delivered_count)
--        / NULLIF(SUM(pbi_delivered_count), 0)
--        AS DECIMAL(10,2)
--    ),

--    0

--FROM reporting.vw_pbi_fact_orders

--WHERE pbi_post_launch_flag = 1;
--GO


--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Business Answers',

--    v.Metric,

--    v.Expected_Value,

--    v.Actual_Value,

--    0

--FROM #Dashboard_KPI AS k

--CROSS APPLY
--(
--    VALUES

--    (
--        CONCAT('Q04 ', k.Time_Segment, ' AOV'),

--        CASE
--            WHEN k.Time_Segment = 'Night'
--            THEN 475.08 ELSE 575.30
--        END,

--        k.AOV
--    ),

--    (
--        CONCAT('Q05 ', k.Time_Segment, ' On Time Percentage'),

--        CASE
--            WHEN k.Time_Segment = 'Night'
--            THEN 80.31 ELSE 66.58
--        END,

--        k.On_Time_Pct
--    ),

--    (
--        CONCAT('Q06 ', k.Time_Segment, ' CM Per Order'),

--        CASE
--            WHEN k.Time_Segment = 'Night'
--            THEN -21.52 ELSE 97.17
--        END,

--        k.CM_Per_Order
--    ),

--    (
--        CONCAT('Q09 ', k.Time_Segment, ' Refund Rate'),

--        CASE
--            WHEN k.Time_Segment = 'Night'
--            THEN 2.72 ELSE 1.81
--        END,

--        k.Refund_Rate_Pct
--    )

--) AS v(Metric, Expected_Value, Actual_Value)

--WHERE k.Time_Segment IN ('Night', 'Day');
--GO


--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Business Answers',
--    'Q08 Night Repeat Rate',
--    85.72,
--    Repeat_Rate_Pct,
--    0

--FROM #Dashboard_KPI

--WHERE Time_Segment = 'Night';
--GO


-- =========================================================
-- STEP 50.2
-- Validate Q02 city-level net GMV
-- =========================================================

--;WITH Expected_City_GMV AS
--(
--    SELECT *
--    FROM
--    (
--        VALUES
--        ('Bengaluru', 32123771.74),
--        ('Mumbai',    29164027.49),
--        ('Gurugram',  17017372.66),
--        ('Hyderabad', 16815852.52)

--    ) AS v(City, Expected_Net_GMV)
--),

--Actual_City_GMV AS
--(
--    SELECT
--        pbi_city_key AS City,

--        SUM(pbi_delivered_net_gmv)
--            AS Actual_Net_GMV

--    FROM reporting.vw_pbi_fact_orders

--    WHERE pbi_post_launch_flag = 1
--        AND pbi_delivered_count = 1

--    GROUP BY pbi_city_key
--)

--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Business Answers',

--    CONCAT('Q02 ', e.City, ' Net GMV'),

--    e.Expected_Net_GMV,

--    a.Actual_Net_GMV,

--    0

--FROM Expected_City_GMV AS e

--LEFT JOIN Actual_City_GMV AS a
--    ON e.City = a.City;
--GO


-- =========================================================
-- STEP 50.3
-- Validate Q07 worst performing night city
-- =========================================================

--;WITH City_Economics AS
--(
--    SELECT
--        pbi_city_key AS City,

--        CAST(
--            SUM(total_contribution_margin)
--            / NULLIF(SUM(night_orders), 0)
--            AS DECIMAL(18,2)
--        ) AS CM_Per_Order

--    FROM reporting.vw_pbi_fact_store_night

--    GROUP BY pbi_city_key
--),

--Ranked_Cities AS
--(
--    SELECT
--        City,

--        CM_Per_Order,

--        RANK() OVER
--        (
--            ORDER BY CM_Per_Order ASC
--        ) AS Loss_Rank

--    FROM City_Economics
--)

--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Business Answers',
--    'Q07 Hyderabad Worst Night CM',
--    -52.14,

--    MAX(
--        CASE
--            WHEN City = 'Hyderabad'
--                 AND Loss_Rank = 1
--            THEN CM_Per_Order
--        END
--    ),

--    0

--FROM Ranked_Cities;
--GO


-- =========================================================
-- STEP 50.4
-- Validate Q12 experiment frequency and lift
-- =========================================================

--DROP TABLE IF EXISTS #Experiment_Benchmark;
--GO

--;WITH Assigned_Users AS
--(
--    SELECT
--        pbi_experiment_key,

--        COUNT(DISTINCT pbi_customer_key)
--            AS Assigned_Users

--    FROM reporting.vw_pbi_fact_experiment

--    GROUP BY pbi_experiment_key
--),

--Night_Orders AS
--(
--    SELECT
--        pbi_experiment_key,

--        COUNT_BIG(*) AS Night_Orders

--    FROM reporting.vw_pbi_fact_orders

--    WHERE pbi_delivered_count = 1
--        AND pbi_post_launch_flag = 1
--        AND pbi_night_flag = 1

--    GROUP BY pbi_experiment_key
--)

--SELECT
--    a.pbi_experiment_key AS Experiment_Group,

--    a.Assigned_Users,

--    COALESCE(n.Night_Orders, 0)
--        AS Night_Orders,

--    CAST(
--        1.0 * COALESCE(n.Night_Orders, 0)
--        / NULLIF(a.Assigned_Users, 0)
--        AS DECIMAL(18,10)
--    ) AS Night_Orders_Per_Assigned_User

--INTO #Experiment_Benchmark

--FROM Assigned_Users AS a

--LEFT JOIN Night_Orders AS n
--    ON a.pbi_experiment_key = n.pbi_experiment_key;
--GO

--SELECT *
--FROM #Experiment_Benchmark;
--GO


--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Business Answers',

--    'Q12 Night Order Frequency Lift Percentage',

--    14.86,

--    CAST(
--        100.0 *
--        (
--            MAX(
--                CASE
--                    WHEN Experiment_Group = 'free_delivery'
--                    THEN Night_Orders_Per_Assigned_User
--                END
--            )
--            /
--            NULLIF(
--                MAX(
--                    CASE
--                        WHEN Experiment_Group = 'control'
--                        THEN Night_Orders_Per_Assigned_User
--                    END
--                ),
--                0
--            )
--            - 1
--        )
--        AS DECIMAL(10,2)
--    ),

--    0

--FROM #Experiment_Benchmark;
--GO


--SELECT
--    Validation_Name,

--    Expected_Value,

--    Actual_Value,

--    Actual_Value - Expected_Value
--        AS Difference,

--    CASE
--        WHEN ABS(Actual_Value - Expected_Value)
--             <= Allowed_Tolerance
--        THEN 'PASS'

--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM #PBI_Validation

--WHERE Validation_Category = 'Business Answers'

--ORDER BY Validation_Name;
--GO


--SELECT *
--FROM reporting.vw_business_answer_table;
--GO


-- =========================================================
-- STEP 51
-- Validate financial reporting integrity
-- =========================================================

--INSERT INTO #PBI_Validation
--(
--    Validation_Category,
--    Validation_Name,
--    Expected_Value,
--    Actual_Value,
--    Allowed_Tolerance
--)

--SELECT
--    'Financial Integrity',
--    'Historical Delivered GMV',
--    179631206.20,
--    SUM(pbi_delivered_gmv),
--    0

--FROM reporting.vw_pbi_fact_orders

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Historical Discounts',
--    3707360.81,
--    SUM(pbi_delivered_discount),
--    0

--FROM reporting.vw_pbi_fact_orders

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Historical Delivery Fees',
--    4654295.00,
--    SUM(pbi_delivered_fee),
--    0

--FROM reporting.vw_pbi_fact_orders

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Historical Refunds',
--    3374553.45,
--    SUM(pbi_delivered_refund),
--    0

--FROM reporting.vw_pbi_fact_orders

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Historical Net GMV',
--    176256652.75,
--    SUM(pbi_delivered_net_gmv),
--    0

--FROM reporting.vw_pbi_fact_orders

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Total Night Store Cost',
--    2060800.00,
--    SUM(fixed_cost_per_store_night),
--    0

--FROM reporting.vw_pbi_fact_store_night

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Total Night Contribution Margin',
--    -631513.43,

--    CAST(
--        SUM(total_contribution_margin)
--        AS DECIMAL(18,2)
--    ),

--    0.01

--FROM reporting.vw_pbi_fact_store_night

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Day Orders With Night Store Cost',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_economics

--WHERE is_night = 0
--    AND COALESCE(allocated_night_store_cost, 0) <> 0

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Cancelled Orders Including Delivered GMV',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_orders

--WHERE pbi_cancelled_count = 1
--    AND pbi_delivered_gmv <> 0

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Invalid Refund Amounts',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_orders

--WHERE pbi_delivered_refund < 0
--    OR pbi_delivered_refund > pbi_delivered_gmv

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Incorrect Store Night Fixed Costs',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_store_night

--WHERE fixed_cost_per_store_night IS NULL
--    OR fixed_cost_per_store_night <> 2300

--UNION ALL

--SELECT
--    'Financial Integrity',
--    'Incorrect Packaging Costs',
--    0,
--    COUNT_BIG(*),
--    0

--FROM reporting.vw_pbi_fact_economics

--WHERE packaging_cost IS NULL
--    OR packaging_cost <> 7;
--GO


-- Display financial validation
--SELECT
--    Validation_Name,

--    CAST(Expected_Value AS DECIMAL(24,2))
--        AS Expected_Value,

--    CAST(Actual_Value AS DECIMAL(24,2))
--        AS Actual_Value,

--    CAST(
--        Actual_Value - Expected_Value
--        AS DECIMAL(24,2)
--    ) AS Difference,

--    CASE
--        WHEN ABS(Actual_Value - Expected_Value)
--             <= Allowed_Tolerance
--        THEN 'PASS'

--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM #PBI_Validation

--WHERE Validation_Category = 'Financial Integrity'

--ORDER BY Validation_ID;
--GO



-- =========================================================
-- STEP 52
-- Validate dashboard filter readiness
-- =========================================================

--SELECT
--    COUNT_BIG(*) AS Delivered_Orders,

--    COUNT(DISTINCT o.pbi_city_key)
--        AS Available_Cities,

--    COUNT(DISTINCT o.pbi_store_key)
--        AS Active_Stores,

--    COUNT(DISTINCT o.pbi_hour_key)
--        AS Available_Hours,

--    COUNT(DISTINCT h.hour_band)
--        AS Available_Hour_Bands,

--    COUNT(DISTINCT d.experiment_week)
--        AS Available_Experiment_Weeks,

--    COUNT(DISTINCT o.pbi_experiment_key)
--        AS Available_Experiment_Groups,

--    COUNT(DISTINCT o.pbi_time_segment)
--        AS Available_Time_Segments,

--    SUM(
--        CASE
--            WHEN o.pbi_city_key IS NULL
--                OR h.hour_band IS NULL
--                OR d.experiment_week IS NULL
--                OR o.pbi_experiment_key IS NULL
--            THEN 1 ELSE 0
--        END
--    ) AS Missing_Mandatory_Filter_Values

--FROM reporting.vw_pbi_fact_orders AS o

--LEFT JOIN reporting.vw_pbi_dim_date AS d
--    ON o.pbi_date_key = d.date_key

--LEFT JOIN reporting.vw_pbi_dim_hour AS h
--    ON o.pbi_hour_key = h.hour_key

--WHERE o.pbi_delivered_count = 1
--    AND o.pbi_post_launch_flag = 1;
--GO



-- =========================================================
-- STEP 52.1
-- Simulate Power BI slicer interaction
-- =========================================================

--SELECT
--    o.pbi_city_key AS City,

--    h.time_segment AS Time_Segment,

--    e.experiment_label AS Experiment_Group,

--    d.experiment_week_label AS Experiment_Week,

--    COUNT_BIG(*) AS Delivered_Orders,

--    COUNT(DISTINCT o.pbi_customer_key)
--        AS Unique_Customers,

--    SUM(o.pbi_delivered_gmv)
--        AS Total_GMV,

--    CAST(
--        SUM(o.pbi_delivered_gmv)
--        / NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(18,2)
--    ) AS AOV,

--    CAST(
--        100.0 * SUM(o.pbi_on_time_count)
--        / NULLIF(COUNT_BIG(*), 0)
--        AS DECIMAL(10,2)
--    ) AS On_Time_Percentage

--FROM reporting.vw_pbi_fact_orders AS o

--INNER JOIN reporting.vw_pbi_dim_date AS d
--    ON o.pbi_date_key = d.date_key

--INNER JOIN reporting.vw_pbi_dim_hour AS h
--    ON o.pbi_hour_key = h.hour_key

--INNER JOIN reporting.vw_pbi_dim_experiment AS e
--    ON o.pbi_experiment_key = e.experiment_key

--WHERE o.pbi_delivered_count = 1
--    AND o.pbi_city_key = 'Bengaluru'
--    AND h.time_segment = 'Night'
--    AND e.experiment_key = 'free_delivery'
--    AND d.experiment_week = 1

--GROUP BY
--    o.pbi_city_key,
--    h.time_segment,
--    e.experiment_label,
--    d.experiment_week_label;
--GO


-- =========================================================
-- STEP 53
-- Generate Power BI column review recommendations
-- =========================================================

--SELECT
--    TABLE_NAME AS Reporting_View,

--    ORDINAL_POSITION AS Column_Position,

--    COLUMN_NAME AS Column_Name,

--    DATA_TYPE AS SQL_Data_Type,

--    CASE
--        WHEN COLUMN_NAME LIKE 'pbi[_]%[_]key'
--        THEN 'Relationship Key'

--        WHEN COLUMN_NAME LIKE '%[_]sort'
--        THEN 'Sorting Attribute'

--        WHEN COLUMN_NAME LIKE '%[_]count'
--        THEN 'Aggregation Field'

--        WHEN COLUMN_NAME LIKE '%[_]id'
--        THEN 'Identifier'

--        WHEN DATA_TYPE IN
--        (
--            'date',
--            'datetime',
--            'datetime2'
--        )
--        THEN 'Date Attribute'

--        WHEN DATA_TYPE = 'bit'
--        THEN 'Boolean Attribute'

--        WHEN DATA_TYPE IN
--        (
--            'decimal',
--            'numeric',
--            'money',
--            'float'
--        )
--        THEN 'Numeric Metric'

--        ELSE 'Descriptive Attribute'
--    END AS Column_Category,

--    CASE
--        WHEN COLUMN_NAME LIKE 'pbi[_]%[_]key'
--        THEN 'Keep and hide after relationship'

--        WHEN COLUMN_NAME LIKE '%[_]sort'
--        THEN 'Keep for sorting'

--        WHEN COLUMN_NAME = 'order_id'
--        THEN 'Keep for reconciliation and drill-through'

--        WHEN COLUMN_NAME IN
--        (
--            'source_system',
--            'created_at',
--            'is_test'
--        )
--        THEN 'Review for exclusion'

--        WHEN TABLE_NAME LIKE 'vw[_]pbi[_]fact[_]%'
--             AND COLUMN_NAME IN
--             (
--                 'day_name',
--                 'day_type',
--                 'year_month',
--                 'hour_label',
--                 'hour_band',
--                 'week_start_date',
--                 'week_end_date'
--             )
--        THEN 'Review overlap with dimensions'

--        ELSE 'Review against dashboard requirements'

--    END AS Import_Recommendation

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE TABLE_SCHEMA = 'reporting'

--AND TABLE_NAME LIKE 'vw[_]pbi[_]%'

--ORDER BY
--    TABLE_NAME,
--    ORDINAL_POSITION;
--GO



-- =========================================================
-- STEP 54.1
-- Final Power BI reporting validation report
-- =========================================================

--SELECT
--    Validation_ID,

--    Validation_Category,

--    Validation_Name,

--    Expected_Value,

--    Actual_Value,

--    Actual_Value - Expected_Value
--        AS Difference,

--    Allowed_Tolerance,

--    CASE
--        WHEN Actual_Value IS NULL
--             OR Expected_Value IS NULL
--        THEN 'REVIEW'

--        WHEN ABS(Actual_Value - Expected_Value)
--             <= Allowed_Tolerance
--        THEN 'PASS'

--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM #PBI_Validation

--ORDER BY
--    Validation_ID;
--GO


-- =========================================================
-- STEP 54.2
-- Category-level validation summary
-- =========================================================

--SELECT
--    Validation_Category,

--    COUNT(*) AS Total_Checks,

--    SUM(
--        CASE
--            WHEN ABS(Actual_Value - Expected_Value)
--                 <= Allowed_Tolerance
--            THEN 1 ELSE 0
--        END
--    ) AS Passed_Checks,

--    SUM(
--        CASE
--            WHEN Actual_Value IS NULL
--                OR Expected_Value IS NULL
--                OR ABS(Actual_Value - Expected_Value)
--                   > Allowed_Tolerance
--            THEN 1 ELSE 0
--        END
--    ) AS Review_Required,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN ABS(Actual_Value - Expected_Value)
--                     <= Allowed_Tolerance
--                THEN 1 ELSE 0
--            END
--        )
--        / NULLIF(COUNT(*), 0)
--        AS DECIMAL(10,2)
--    ) AS Pass_Percentage

--FROM #PBI_Validation

--GROUP BY Validation_Category

--ORDER BY Validation_Category;
--GO


-- =========================================================
-- STEP 54.4
-- Reporting readiness assessment
-- =========================================================

--;WITH Validation_Summary AS
--(
--    SELECT
--        COUNT(*) AS Total_Checks,

--        SUM(
--            CASE
--                WHEN ABS(Actual_Value - Expected_Value)
--                     <= Allowed_Tolerance
--                THEN 1 ELSE 0
--            END
--        ) AS Passed_Checks,

--        SUM(
--            CASE
--                WHEN Actual_Value IS NULL
--                    OR Expected_Value IS NULL
--                    OR ABS(Actual_Value - Expected_Value)
--                       > Allowed_Tolerance
--                THEN 1 ELSE 0
--            END
--        ) AS Review_Checks

--    FROM #PBI_Validation
--),

--View_Summary AS
--(
--    SELECT
--        COUNT(*) AS Total_Views

--    FROM INFORMATION_SCHEMA.VIEWS

--    WHERE TABLE_SCHEMA = 'reporting'
--        AND TABLE_NAME LIKE 'vw[_]pbi[_]%'
--)

--SELECT
--    DB_NAME() AS Database_Name,

--    v.Total_Views AS PowerBI_Views,

--    s.Total_Checks,

--    s.Passed_Checks,

--    s.Review_Checks,

--    CAST(
--        100.0 * s.Passed_Checks
--        / NULLIF(s.Total_Checks, 0)
--        AS DECIMAL(10,2)
--    ) AS Validation_Pass_Percentage,

--    CASE
--        WHEN s.Total_Checks = 65
--            AND s.Review_Checks = 0
--            AND s.Passed_Checks = s.Total_Checks
--            AND v.Total_Views = 13

--        THEN 'READY FOR POWER BI IMPORT'

--        ELSE 'REVIEW REQUIRED'
--    END AS Readiness_Status,

--    GETDATE() AS Validation_Timestamp

--FROM Validation_Summary AS s

--CROSS JOIN View_Summary AS v;
--GO


-- =========================================================
-- STEP 55
-- Generate final Power BI reporting metadata
-- =========================================================

--SELECT
--    TABLE_SCHEMA AS Schema_Name,

--    TABLE_NAME AS SQL_View_Name,

--    CASE
--        WHEN TABLE_NAME LIKE 'vw[_]pbi[_]dim[_]%'
--        THEN 'Dimension'

--        WHEN TABLE_NAME LIKE 'vw[_]pbi[_]fact[_]%'
--        THEN 'Fact'

--        ELSE 'Other'
--    END AS Model_Type,

--    ORDINAL_POSITION AS Column_Position,

--    COLUMN_NAME AS Column_Name,

--    DATA_TYPE AS SQL_Data_Type,

--    CHARACTER_MAXIMUM_LENGTH
--        AS Maximum_Length,

--    NUMERIC_PRECISION,

--    NUMERIC_SCALE,

--    IS_NULLABLE,

--    CASE
--        WHEN DATA_TYPE IN
--        (
--            'int',
--            'bigint',
--            'smallint',
--            'tinyint'
--        )
--        THEN 'Whole Number'

--        WHEN DATA_TYPE IN
--        (
--            'decimal',
--            'numeric',
--            'float',
--            'real'
--        )
--        THEN 'Decimal Number'

--        WHEN DATA_TYPE IN
--        (
--            'money',
--            'smallmoney'
--        )
--        THEN 'Fixed Decimal Number'

--        WHEN DATA_TYPE = 'date'
--        THEN 'Date'

--        WHEN DATA_TYPE IN
--        (
--            'datetime',
--            'datetime2',
--            'smalldatetime'
--        )
--        THEN 'Date/Time'

--        WHEN DATA_TYPE = 'bit'
--        THEN 'True/False'

--        ELSE 'Text'
--    END AS Suggested_PowerBI_Type

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE TABLE_SCHEMA = 'reporting'

--AND TABLE_NAME LIKE 'vw[_]pbi[_]%'

--ORDER BY
--    Model_Type,
--    SQL_View_Name,
--    Column_Position;
--GO


