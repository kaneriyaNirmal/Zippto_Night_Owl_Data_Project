/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Staging Data Validation
 SCRIPT        : 05_Staging_Data_Validation.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 OBJECTIVE
 -------------------------------------------------------------------------------
 Validate the integrity, completeness, consistency and data type compatibility
 of cleaned datasets imported from Google Colab.

 VALIDATION SCOPE
 -------------------------------------------------------------------------------
 01. Record completeness
 02. Primary key uniqueness
 03. Mandatory field validation
 04. Data type compatibility
 05. Referential integrity
 06. Temporal consistency
 07. Night order classification
 08. Experiment assignment integrity
 09. Refund reconciliation
 10. Financial consistency

 DATA HANDLING POLICY
 -------------------------------------------------------------------------------
 All staging records are preserved during validation.
 No source records are updated or deleted.

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--GO

-- ============================================================================
-- STEP 1: STAGING TABLE COMPLETENESS
-- ============================================================================

--WITH Dataset_Counts AS
--(
--    SELECT
--        'riders' AS Dataset,
--        240 AS Expected_Rows,
--        COUNT_BIG(*) AS Actual_Rows
--    FROM staging.riders

--    UNION ALL

--    SELECT
--        'stores',
--        28,
--        COUNT_BIG(*)
--    FROM staging.stores

--    UNION ALL

--    SELECT
--        'customers',
--        42000,
--        COUNT_BIG(*)
--    FROM staging.customers

--    UNION ALL

--    SELECT
--        'experiment_assignment',
--        42000,
--        COUNT_BIG(*)
--    FROM staging.experiment_assignment

--    UNION ALL

--    SELECT
--        'rider_cost',
--        24,
--        COUNT_BIG(*)
--    FROM staging.rider_cost

--    UNION ALL

--    SELECT
--        'orders',
--        325642,
--        COUNT_BIG(*)
--    FROM staging.orders

--    UNION ALL

--    SELECT
--        'refund_links',
--        10005,
--        COUNT_BIG(*)
--    FROM staging.refund_links
--)

--SELECT
--    Dataset,
--    Expected_Rows,
--    Actual_Rows,
--    Actual_Rows - Expected_Rows AS Difference,

--    CASE
--        WHEN Expected_Rows = Actual_Rows
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Dataset_Counts
--ORDER BY Dataset;

-- ============================================================================
-- STEP 2: PRIMARY KEY VALIDATION
-- ============================================================================

--WITH Key_Validation AS
--(
--    SELECT
--        'Riders' AS Dataset,
--        COUNT_BIG(*) AS Total_Rows,
--        COUNT_BIG(NULLIF(TRIM(rider_id), '')) AS Valid_Keys,
--        COUNT_BIG(DISTINCT NULLIF(TRIM(rider_id), '')) AS Unique_Keys
--    FROM staging.riders

--    UNION ALL

--    SELECT
--        'Stores',
--        COUNT_BIG(*),
--        COUNT_BIG(NULLIF(TRIM(store_id), '')),
--        COUNT_BIG(DISTINCT NULLIF(TRIM(store_id), ''))
--    FROM staging.stores

--    UNION ALL

--    SELECT
--        'Customers',
--        COUNT_BIG(*),
--        COUNT_BIG(NULLIF(TRIM(customer_id), '')),
--        COUNT_BIG(DISTINCT NULLIF(TRIM(customer_id), ''))
--    FROM staging.customers

--    UNION ALL

--    SELECT
--        'Experiment Assignment',
--        COUNT_BIG(*),
--        COUNT_BIG(NULLIF(TRIM(customer_id), '')),
--        COUNT_BIG(DISTINCT NULLIF(TRIM(customer_id), ''))
--    FROM staging.experiment_assignment

--    UNION ALL

--    SELECT
--        'Rider Cost',
--        COUNT_BIG(*),
--        COUNT_BIG(TRY_CONVERT(INT, NULLIF(TRIM([hour]), ''))),
--        COUNT_BIG(DISTINCT
--            TRY_CONVERT(INT, NULLIF(TRIM([hour]), '')))
--    FROM staging.rider_cost

--    UNION ALL

--    SELECT
--        'Orders',
--        COUNT_BIG(*),
--        COUNT_BIG(NULLIF(TRIM(order_id), '')),
--        COUNT_BIG(DISTINCT NULLIF(TRIM(order_id), ''))
--    FROM staging.orders

--    UNION ALL

--    SELECT
--        'Refund Links',
--        COUNT_BIG(*),
--        COUNT_BIG(NULLIF(TRIM(refund_id), '')),
--        COUNT_BIG(DISTINCT NULLIF(TRIM(refund_id), ''))
--    FROM staging.refund_links
--)

--SELECT
--    Dataset,
--    Total_Rows,
--    Unique_Keys,
--    Total_Rows - Valid_Keys AS Missing_Or_Invalid_Keys,
--    Valid_Keys - Unique_Keys AS Duplicate_Keys,

--    CASE
--        WHEN Total_Rows = Unique_Keys
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Key_Validation
--ORDER BY Dataset;

-- ============================================================================
-- STEP 3: MANDATORY ORDER FIELD VALIDATION
-- ============================================================================

--SELECT
--    v.Column_Name,

--    COUNT_BIG(*) AS Total_Rows,

--    SUM(
--        CASE
--            WHEN NULLIF(TRIM(v.Column_Value), '') IS NULL
--                THEN 1
--            ELSE 0
--        END
--    ) AS Missing_Values,

--    CASE
--        WHEN COUNT_BIG(*) =
--             COUNT_BIG(NULLIF(TRIM(v.Column_Value), ''))
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM staging.orders AS o

--CROSS APPLY
--(
--    VALUES
--        ('order_id', o.order_id),
--        ('customer_id', o.customer_id),
--        ('store_id', o.store_id),
--        ('order_city', o.order_city),
--        ('created_at_ist', o.created_at_ist),
--        ('order_date', o.order_date),
--        ('hour', o.[hour]),
--        ('hour_band', o.hour_band),
--        ('status', o.[status]),
--        ('promised_minutes', o.promised_minutes),
--        ('gmv', o.gmv),
--        ('discount', o.discount),
--        ('delivery_fee', o.delivery_fee),
--        ('refund_amount', o.refund_amount),
--        ('is_night', o.is_night),
--        ('is_post_launch', o.is_post_launch),
--        ('experiment_group', o.experiment_group),
--        ('assigned_at', o.assigned_at),
--        ('is_treatment', o.is_treatment)

--) AS v(Column_Name, Column_Value)

--GROUP BY v.Column_Name

--ORDER BY Missing_Values DESC, v.Column_Name;


-- ============================================================================
-- STEP 4: NUMERIC DATA TYPE COMPATIBILITY
-- ============================================================================

--WITH Numeric_Validation AS
--(
--    SELECT
--        v.Column_Name,
--        NULLIF(TRIM(v.Column_Value), '') AS Column_Value

--    FROM staging.orders AS o

--    CROSS APPLY
--    (
--        VALUES
--            ('gmv', o.gmv),
--            ('discount', o.discount),
--            ('delivery_fee', o.delivery_fee),
--            ('delivered_gmv', o.delivered_gmv),
--            ('delivered_discount', o.delivered_discount),
--            ('delivered_delivery_fee', o.delivered_delivery_fee),
--            ('discounted_basket_value', o.discounted_basket_value),
--            ('estimated_payment_before_refund',
--                o.estimated_payment_before_refund),
--            ('gmv_after_refund', o.gmv_after_refund),
--            ('rider_cost', o.rider_cost),
--            ('refund_amount', o.refund_amount),
--            ('excess_payment_inr', o.excess_payment_inr),
--            ('delivered_minutes', o.delivered_minutes),
--            ('delay_minutes', o.delay_minutes),
--            ('delivery_variance_minutes',
--                o.delivery_variance_minutes),
--            ('refund_processing_hours',
--                o.refund_processing_hours)

--    ) AS v(Column_Name, Column_Value)
--)

--SELECT
--    Column_Name,

--    COUNT_BIG(*) AS Total_Rows,

--    COUNT_BIG(Column_Value) AS Non_Null_Values,

--    COUNT_BIG(*) - COUNT_BIG(Column_Value)
--        AS Null_Values,

--    SUM(
--        CASE
--            WHEN Column_Value IS NOT NULL
--             AND TRY_CONVERT(DECIMAL(18,2), Column_Value) IS NULL
--                THEN 1
--            ELSE 0
--        END
--    ) AS Conversion_Errors,

--    CASE
--        WHEN COUNT_BIG(Column_Value) =
--             COUNT_BIG(TRY_CONVERT(DECIMAL(18,2), Column_Value))
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Numeric_Validation

--GROUP BY Column_Name

--ORDER BY Conversion_Errors DESC, Column_Name;


-- ============================================================================
-- STEP 5: DATE AND DATETIME COMPATIBILITY
-- ============================================================================

--WITH Date_Validation AS
--(
--    SELECT
--        v.Column_Name,
--        NULLIF(TRIM(v.Column_Value), '') AS Column_Value

--    FROM staging.orders AS o

--    CROSS APPLY
--    (
--        VALUES
--            ('created_at_ist', o.created_at_ist),
--            ('order_date', o.order_date),
--            ('week_start_date', o.week_start_date),
--            ('refund_at_ist', o.refund_at_ist),
--            ('assigned_at', o.assigned_at)

--    ) AS v(Column_Name, Column_Value)
--)

--SELECT
--    Column_Name,

--    COUNT_BIG(*) AS Total_Rows,

--    COUNT_BIG(Column_Value) AS Available_Values,

--    COUNT_BIG(*) - COUNT_BIG(Column_Value)
--        AS Missing_Values,

--    SUM(
--        CASE
--            WHEN Column_Value IS NOT NULL
--             AND TRY_CONVERT(DATETIME2(0), Column_Value, 120) IS NULL
--                THEN 1
--            ELSE 0
--        END
--    ) AS Conversion_Errors,

--    MIN(TRY_CONVERT(DATETIME2(0), Column_Value, 120))
--        AS Minimum_Date,

--    MAX(TRY_CONVERT(DATETIME2(0), Column_Value, 120))
--        AS Maximum_Date,

--    CASE
--        WHEN COUNT_BIG(Column_Value) =
--             COUNT_BIG(
--                TRY_CONVERT(DATETIME2(0), Column_Value, 120)
--             )
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Date_Validation

--GROUP BY Column_Name

--ORDER BY Column_Name;


-- ============================================================================
-- STEP 6: BOOLEAN FIELD VALIDATION
-- ============================================================================

--WITH Boolean_Validation AS
--(
--    SELECT
--        v.Column_Name,

--        NULLIF(
--            LOWER(
--                TRIM(
--                    REPLACE(v.Column_Value, CHAR(13), '')
--                )
--            ),
--            ''
--        ) AS Column_Value

--    FROM staging.orders AS o

--    CROSS APPLY
--    (
--        VALUES
--            ('is_weekend', o.is_weekend),
--            ('is_post_launch', o.is_post_launch),
--            ('is_night', o.is_night),
--            ('is_delivered', o.is_delivered),
--            ('is_cancelled', o.is_cancelled),
--            ('on_time', o.on_time),
--            ('is_promo_applied', o.is_promo_applied),
--            ('has_zero_delivery_fee', o.has_zero_delivery_fee),
--            ('is_refunded', o.is_refunded),
--            ('refund_above_discounted_basket',
--                o.refund_above_discounted_basket),
--            ('refund_above_estimated_payment',
--                o.refund_above_estimated_payment),
--            ('is_treatment', o.is_treatment),
--            ('experiment_eligible_order',
--                o.experiment_eligible_order),
--            ('store_night_enabled', o.store_night_enabled),
--            ('is_gmv_outlier', o.is_gmv_outlier),
--            ('is_delivery_outlier', o.is_delivery_outlier)

--    ) AS v(Column_Name, Column_Value)
--)

--SELECT
--    Column_Name,

--    SUM(
--        CASE WHEN Column_Value IN ('true', '1')
--            THEN 1 ELSE 0 END
--    ) AS True_Count,

--    SUM(
--        CASE WHEN Column_Value IN ('false', '0')
--            THEN 1 ELSE 0 END
--    ) AS False_Count,

--    SUM(
--        CASE WHEN Column_Value IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Null_Count,

--    SUM(
--        CASE
--            WHEN Column_Value NOT IN ('true', 'false', '1', '0')
--                THEN 1
--            ELSE 0
--        END
--    ) AS Invalid_Values,

--    CASE
--        WHEN SUM(
--            CASE
--                WHEN Column_Value NOT IN ('true', 'false', '1', '0')
--                    THEN 1
--                ELSE 0
--            END
--        ) = 0
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Boolean_Validation

--GROUP BY Column_Name

--ORDER BY Column_Name;


-- ============================================================================
-- STEP 6: REFERENTIAL INTEGRITY VALIDATION
-- ============================================================================

--WITH Referential_Validation AS
--(
--    SELECT
--        'Orders to Customers' AS Relationship_Name,
--        COUNT_BIG(*) AS Orphan_Records

--    FROM staging.orders AS o

--    LEFT JOIN staging.customers AS c
--        ON o.customer_id = c.customer_id

--    WHERE c.customer_id IS NULL

--    UNION ALL

--    SELECT
--        'Orders to Stores',
--        COUNT_BIG(*)

--    FROM staging.orders AS o

--    LEFT JOIN staging.stores AS s
--        ON o.store_id = s.store_id

--    WHERE s.store_id IS NULL

--    UNION ALL

--    SELECT
--        'Delivered Orders to Riders',
--        COUNT_BIG(*)

--    FROM staging.orders AS o

--    LEFT JOIN staging.riders AS r
--        ON o.rider_id = r.rider_id

--    WHERE o.[status] = 'DELIVERED'
--      AND r.rider_id IS NULL

--    UNION ALL

--    SELECT
--        'Orders to Experiment Assignment',
--        COUNT_BIG(*)

--    FROM staging.orders AS o

--    LEFT JOIN staging.experiment_assignment AS e
--        ON o.customer_id = e.customer_id

--    WHERE e.customer_id IS NULL

--    UNION ALL

--    SELECT
--        'Orders to Hourly Rider Cost',
--        COUNT_BIG(*)

--    FROM staging.orders AS o

--    LEFT JOIN staging.rider_cost AS rc
--        ON TRY_CONVERT(INT, NULLIF(TRIM(o.[hour]), '')) =
--           TRY_CONVERT(INT, NULLIF(TRIM(rc.[hour]), ''))

--    WHERE rc.[hour] IS NULL

--    UNION ALL

--    SELECT
--        'Refunds to Original Orders',
--        COUNT_BIG(*)

--    FROM staging.refund_links AS f

--    LEFT JOIN staging.orders AS o
--        ON f.original_order_id = o.order_id

--    WHERE o.order_id IS NULL

--    UNION ALL

--    SELECT
--        'Experiment Assignment to Customers',
--        COUNT_BIG(*)

--    FROM staging.experiment_assignment AS e

--    LEFT JOIN staging.customers AS c
--        ON e.customer_id = c.customer_id

--    WHERE c.customer_id IS NULL

--    UNION ALL

--    SELECT
--        'Customers to Experiment Assignment',
--        COUNT_BIG(*)

--    FROM staging.customers AS c

--    LEFT JOIN staging.experiment_assignment AS e
--        ON c.customer_id = e.customer_id

--    WHERE e.customer_id IS NULL
--)

--SELECT
--    Relationship_Name,
--    Orphan_Records,

--    CASE
--        WHEN Orphan_Records = 0
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Referential_Validation

--ORDER BY Relationship_Name;


-- ============================================================================
-- STEP 7: GEOGRAPHICAL CONSISTENCY
-- ============================================================================

--WITH City_Validation AS
--(
--    SELECT
--        o.order_id,

--        UPPER(TRIM(o.order_city)) AS Order_City,

--        UPPER(TRIM(s.store_city)) AS Store_City,

--        UPPER(
--            TRIM(REPLACE(r.rider_city, CHAR(13), ''))
--        ) AS Rider_City,

--        UPPER(TRIM(c.customer_city)) AS Customer_City

--    FROM staging.orders AS o

--    LEFT JOIN staging.stores AS s
--        ON o.store_id = s.store_id

--    LEFT JOIN staging.riders AS r
--        ON o.rider_id = r.rider_id

--    LEFT JOIN staging.customers AS c
--        ON o.customer_id = c.customer_id
--)

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE WHEN Order_City <> Store_City
--            THEN 1 ELSE 0 END
--    ) AS Store_City_Mismatch,

--    SUM(
--        CASE WHEN Order_City <> Rider_City
--            THEN 1 ELSE 0 END
--    ) AS Rider_City_Mismatch,

--    SUM(
--        CASE WHEN Order_City <> Customer_City
--            THEN 1 ELSE 0 END
--    ) AS Customer_City_Mismatch

--FROM City_Validation;


-- ============================================================================
-- STEP 8: OBSERVATION PERIOD VALIDATION
-- ============================================================================

--WITH Order_Dates AS
--(
--    SELECT
--        TRY_CONVERT(
--            DATETIME2(0),
--            NULLIF(TRIM(created_at_ist), ''),
--            120
--        ) AS Order_Timestamp

--    FROM staging.orders
--)

--SELECT
--    MIN(Order_Timestamp) AS First_Order_Timestamp,

--    MAX(Order_Timestamp) AS Last_Order_Timestamp,

--    MIN(CAST(Order_Timestamp AS DATE))
--        AS Observation_Start,

--    MAX(CAST(Order_Timestamp AS DATE))
--        AS Observation_End,

--    COUNT(DISTINCT CAST(Order_Timestamp AS DATE))
--        AS Active_Days,

--    DATEDIFF(
--        DAY,
--        MIN(Order_Timestamp),
--        MAX(Order_Timestamp)
--    ) + 1 AS Calendar_Days,

--    COUNT(
--        DISTINCT CASE
--            WHEN Order_Timestamp < '20260928'
--                THEN CAST(Order_Timestamp AS DATE)
--        END
--    ) AS Pre_Launch_Days,

--    COUNT(
--        DISTINCT CASE
--            WHEN Order_Timestamp >= '20260928'
--                THEN CAST(Order_Timestamp AS DATE)
--        END
--    ) AS Post_Launch_Days

--FROM Order_Dates;


-- ============================================================================
-- STEP 9: NIGHT AND LAUNCH CLASSIFICATION VALIDATION
-- ============================================================================

--WITH Temporal_Check AS
--(
--    SELECT
--        order_id,

--        TRY_CONVERT(
--            DATETIME2(0),
--            NULLIF(TRIM(created_at_ist), ''),
--            120
--        ) AS Order_Timestamp,

--        TRY_CONVERT(
--            DATE,
--            TRY_CONVERT(DATETIME2(0), order_date, 120)
--        ) AS Stored_Order_Date,

--        TRY_CONVERT(INT, NULLIF(TRIM([hour]), ''))
--            AS Stored_Hour,

--        TRY_CONVERT(BIT, NULLIF(TRIM(is_night), ''))
--            AS Stored_Night_Flag,

--        TRY_CONVERT(BIT, NULLIF(TRIM(is_post_launch), ''))
--            AS Stored_Launch_Flag

--    FROM staging.orders
--),

--Recalculated AS
--(
--    SELECT
--        *,

--        DATEPART(HOUR, Order_Timestamp)
--            AS Calculated_Hour,

--        CAST(Order_Timestamp AS DATE)
--            AS Calculated_Date,

--        CASE
--            WHEN DATEPART(HOUR, Order_Timestamp) < 4
--                THEN 1
--            ELSE 0
--        END AS Calculated_Night_Flag,

--        CASE
--            WHEN Order_Timestamp >= '20260928'
--                THEN 1
--            ELSE 0
--        END AS Calculated_Launch_Flag

--    FROM Temporal_Check
--)

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE
--            WHEN Order_Timestamp IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Timestamps,

--    SUM(
--        CASE
--            WHEN Stored_Order_Date IS NULL
--              OR Stored_Order_Date <> Calculated_Date
--                THEN 1 ELSE 0
--        END
--    ) AS Order_Date_Mismatch,

--    SUM(
--        CASE
--            WHEN Stored_Hour IS NULL
--              OR Stored_Hour <> Calculated_Hour
--                THEN 1 ELSE 0
--        END
--    ) AS Hour_Mismatch,

--    SUM(
--        CASE
--            WHEN Stored_Night_Flag IS NULL
--              OR Stored_Night_Flag <> Calculated_Night_Flag
--                THEN 1 ELSE 0
--        END
--    ) AS Night_Classification_Mismatch,

--    SUM(
--        CASE
--            WHEN Stored_Launch_Flag IS NULL
--              OR Stored_Launch_Flag <> Calculated_Launch_Flag
--                THEN 1 ELSE 0
--        END
--    ) AS Launch_Classification_Mismatch

--FROM Recalculated;


-- ============================================================================
-- STEP 10: EXPERIMENT ASSIGNMENT CONSISTENCY
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE
--            WHEN e.customer_id IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Assignments,

--    SUM(
--        CASE
--            WHEN NULLIF(TRIM(o.experiment_group), '') IS NULL
--              OR NULLIF(TRIM(e.experiment_group), '') IS NULL
--              OR LOWER(TRIM(o.experiment_group)) <>
--                 LOWER(TRIM(e.experiment_group))
--                THEN 1 ELSE 0
--        END
--    ) AS Experiment_Group_Mismatch,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(BIT, o.is_treatment) IS NULL
--              OR TRY_CONVERT(BIT, e.is_treatment) IS NULL
--              OR TRY_CONVERT(BIT, o.is_treatment) <>
--                 TRY_CONVERT(BIT, e.is_treatment)
--                THEN 1 ELSE 0
--        END
--    ) AS Treatment_Flag_Mismatch,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(DATETIME2(0), o.assigned_at, 120)
--                 IS NULL
--              OR TRY_CONVERT(DATE, e.assigned_at, 23)
--                 IS NULL
--              OR CAST(
--                    TRY_CONVERT(DATETIME2(0), o.assigned_at, 120)
--                    AS DATE
--                 ) <> TRY_CONVERT(DATE, e.assigned_at, 23)
--                THEN 1 ELSE 0
--        END
--    ) AS Assignment_Date_Mismatch

--FROM staging.orders AS o

--LEFT JOIN staging.experiment_assignment AS e
--    ON o.customer_id = e.customer_id;

-- Validate experiment group distribution

--SELECT
--    experiment_group,
--    is_treatment,
--    assigned_at,

--    COUNT_BIG(*) AS Assigned_Users,

--    CAST(
--        100.0 * COUNT_BIG(*) /
--        SUM(COUNT_BIG(*)) OVER ()
--        AS DECIMAL(10,2)
--    ) AS Assignment_Percentage

--FROM staging.experiment_assignment

--GROUP BY
--    experiment_group,
--    is_treatment,
--    assigned_at

--ORDER BY Assigned_Users DESC;


-- ============================================================================
-- STEP 11: REFUND CONSOLIDATION VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Refund_Records,

--    COUNT(DISTINCT f.refund_id)
--        AS Unique_Refund_IDs,

--    COUNT(DISTINCT f.original_order_id)
--        AS Unique_Original_Orders,

--    SUM(
--        CASE WHEN o.order_id IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Orphan_Refunds,

--    SUM(
--        CASE WHEN o.[status] <> 'DELIVERED'
--            THEN 1 ELSE 0 END
--    ) AS Refund_On_Non_Delivered_Order,

--    SUM(
--        CASE
--            WHEN o.refund_id IS NULL
--              OR f.refund_id <> o.refund_id
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_ID_Mismatch,

--    SUM(
--        CASE
--            WHEN f.customer_id <> o.customer_id
--                THEN 1 ELSE 0
--        END
--    ) AS Customer_Mismatch,

--    SUM(
--        CASE
--            WHEN f.store_id <> o.store_id
--                THEN 1 ELSE 0
--        END
--    ) AS Store_Mismatch,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(DECIMAL(18,2), f.refund_amount)
--                 IS NULL
--              OR TRY_CONVERT(DECIMAL(18,2), o.refund_amount)
--                 IS NULL
--              OR TRY_CONVERT(DECIMAL(18,2), f.refund_amount) <>
--                 TRY_CONVERT(DECIMAL(18,2), o.refund_amount)
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_Amount_Mismatch,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(DATETIME2(0), f.refund_at_ist, 120)
--                 <
--                 TRY_CONVERT(DATETIME2(0), o.created_at_ist, 120)
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_Before_Order,

--    SUM(
--        TRY_CONVERT(DECIMAL(18,2), f.refund_amount)
--    ) AS Total_Refund_INR

--FROM staging.refund_links AS f

--LEFT JOIN staging.orders AS o
--    ON f.original_order_id = o.order_id;

-- Refunded orders without supporting refund records

--SELECT
--    COUNT_BIG(*) AS Missing_Refund_Links

--FROM staging.orders AS o

--LEFT JOIN staging.refund_links AS f
--    ON o.order_id = f.original_order_id
--   AND o.refund_id = f.refund_id

--WHERE TRY_CONVERT(BIT, o.is_refunded) = 1
--  AND f.refund_id IS NULL;

-- ============================================================================
-- STEP 12: RIDER COST MAPPING VALIDATION
-- ============================================================================

--WITH Rider_Cost_Check AS
--(
--    SELECT
--        o.order_id,
--        o.[status],

--        DATEPART(
--            HOUR,
--            TRY_CONVERT(DATETIME2(0), o.created_at_ist, 120)
--        ) AS Order_Hour,

--        TRY_CONVERT(
--            DECIMAL(18,2),
--            NULLIF(TRIM(o.rider_cost), '')
--        ) AS Recorded_Rider_Cost,

--        TRY_CONVERT(
--            DECIMAL(18,2),
--            NULLIF(TRIM(rc.rider_cost_per_order), '')
--        ) AS Expected_Rider_Cost

--    FROM staging.orders AS o

--    LEFT JOIN staging.rider_cost AS rc
--        ON DATEPART(
--            HOUR,
--            TRY_CONVERT(DATETIME2(0), o.created_at_ist, 120)
--        ) = TRY_CONVERT(INT, rc.[hour])
--)

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND Recorded_Rider_Cost IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Delivered_Rider_Cost,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND Expected_Rider_Cost IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Cost_Mapping,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND Recorded_Rider_Cost <> Expected_Rider_Cost
--                THEN 1 ELSE 0
--        END
--    ) AS Rider_Cost_Mismatch,

--    SUM(
--        CASE
--            WHEN [status] = 'CANCELLED'
--             AND COALESCE(Recorded_Rider_Cost, 0) <> 0
--                THEN 1 ELSE 0
--        END
--    ) AS Cancelled_Orders_With_Rider_Cost,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--                THEN Recorded_Rider_Cost
--            ELSE 0
--        END
--    ) AS Total_Recorded_Rider_Cost,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--                THEN Expected_Rider_Cost
--            ELSE 0
--        END
--    ) AS Total_Expected_Rider_Cost

--FROM Rider_Cost_Check;


-- ============================================================================
-- STEP 13: DELIVERY PERFORMANCE VALIDATION
-- ============================================================================

--WITH Delivery_Check AS
--(
--    SELECT
--        order_id,
--        [status],

--        TRY_CONVERT(
--            INT,
--            NULLIF(TRIM(promised_minutes), '')
--        ) AS Promised_Minutes,

--        TRY_CONVERT(
--            DECIMAL(10,2),
--            NULLIF(TRIM(delivered_minutes), '')
--        ) AS Delivered_Minutes,

--        TRY_CONVERT(
--            BIT,
--            NULLIF(TRIM(on_time), '')
--        ) AS Stored_On_Time

--    FROM staging.orders
--)

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE WHEN [status] = 'DELIVERED'
--            THEN 1 ELSE 0 END
--    ) AS Delivered_Orders,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND Delivered_Minutes IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Delivery_Duration,

--    SUM(
--        CASE
--            WHEN [status] = 'CANCELLED'
--             AND Delivered_Minutes IS NOT NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Cancelled_With_Duration,

--    SUM(
--        CASE
--            WHEN Promised_Minutes IS NULL
--              OR Promised_Minutes NOT IN (10, 15)
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Promised_Duration,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND Delivered_Minutes <= 0
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Delivery_Duration,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND Delivered_Minutes <= Promised_Minutes
--                THEN 1 ELSE 0
--        END
--    ) AS Recalculated_On_Time_Orders,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND (
--                    Stored_On_Time IS NULL
--                    OR Stored_On_Time <>
--                        CASE
--                            WHEN Delivered_Minutes <= Promised_Minutes
--                                THEN 1
--                            ELSE 0
--                        END
--                 )
--                THEN 1 ELSE 0
--        END
--    ) AS On_Time_Flag_Mismatch,

--    SUM(
--        CASE
--            WHEN [status] = 'CANCELLED'
--             AND Stored_On_Time IS NOT NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Cancelled_With_On_Time_Flag

--FROM Delivery_Check;

-- ============================================================================
-- STEP 14: FINANCIAL CALCULATION VALIDATION
-- ============================================================================

--WITH Financial_Data AS
--(
--    SELECT
--        order_id,
--        [status],

--        TRY_CONVERT(DECIMAL(18,2), gmv) AS GMV,

--        TRY_CONVERT(DECIMAL(18,2), discount)
--            AS Discount,

--        TRY_CONVERT(DECIMAL(18,2), delivery_fee)
--            AS Delivery_Fee,

--        TRY_CONVERT(DECIMAL(18,2), refund_amount)
--            AS Refund_Amount,

--        TRY_CONVERT(DECIMAL(18,2), delivered_gmv)
--            AS Delivered_GMV,

--        TRY_CONVERT(DECIMAL(18,2), delivered_discount)
--            AS Delivered_Discount,

--        TRY_CONVERT(DECIMAL(18,2), delivered_delivery_fee)
--            AS Delivered_Delivery_Fee,

--        TRY_CONVERT(DECIMAL(18,2), gmv_after_refund)
--            AS Stored_Net_GMV

--    FROM staging.orders
--),

--Recalculated AS
--(
--    SELECT
--        *,

--        CASE
--            WHEN [status] = 'DELIVERED'
--                THEN GMV
--            ELSE 0
--        END AS Expected_Delivered_GMV,

--        CASE
--            WHEN [status] = 'DELIVERED'
--                THEN Discount
--            ELSE 0
--        END AS Expected_Delivered_Discount,

--        CASE
--            WHEN [status] = 'DELIVERED'
--                THEN Delivery_Fee
--            ELSE 0
--        END AS Expected_Delivery_Fee,

--        CASE
--            WHEN [status] = 'DELIVERED'
--                THEN GMV - Refund_Amount
--            ELSE 0
--        END AS Expected_Net_GMV

--    FROM Financial_Data
--)

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE
--            WHEN Delivered_GMV IS NULL
--              OR Delivered_GMV <> Expected_Delivered_GMV
--                THEN 1 ELSE 0
--        END
--    ) AS Delivered_GMV_Mismatch,

--    SUM(
--        CASE
--            WHEN Delivered_Discount IS NULL
--              OR Delivered_Discount <> Expected_Delivered_Discount
--                THEN 1 ELSE 0
--        END
--    ) AS Discount_Mismatch,

--    SUM(
--        CASE
--            WHEN Delivered_Delivery_Fee IS NULL
--              OR Delivered_Delivery_Fee <> Expected_Delivery_Fee
--                THEN 1 ELSE 0
--        END
--    ) AS Delivery_Fee_Mismatch,

--    SUM(
--        CASE
--            WHEN Stored_Net_GMV IS NULL
--              OR Stored_Net_GMV <> Expected_Net_GMV
--                THEN 1 ELSE 0
--        END
--    ) AS Net_GMV_Mismatch,

--    SUM(
--        CASE
--            WHEN Refund_Amount > GMV
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_Above_GMV,

--    SUM(
--        CASE
--            WHEN [status] = 'CANCELLED'
--             AND Refund_Amount <> 0
--                THEN 1 ELSE 0
--        END
--    ) AS Cancelled_With_Refund,

--    SUM(Stored_Net_GMV) AS Stored_Net_GMV,

--    SUM(Expected_Net_GMV) AS Recalculated_Net_GMV,

--    SUM(Stored_Net_GMV) - SUM(Expected_Net_GMV)
--        AS Financial_Difference_INR

--FROM Recalculated;


-- ============================================================================
-- STEP 15: NIGHT STORE CONFIGURATION
-- ============================================================================

--SELECT
--    store_city,

--    COUNT_BIG(*) AS Total_Stores,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(BIT, night_enabled) = 1
--                THEN 1 ELSE 0
--        END
--    ) AS Night_Enabled_Stores,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(BIT, night_enabled) = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Night_Disabled_Stores,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(BIT, night_enabled) IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Configuration

--FROM staging.stores

--GROUP BY GROUPING SETS
--(
--    (store_city),
--    ()
--)

--ORDER BY GROUPING(store_city), store_city;


-- Validate night orders against store configuration

--WITH Night_Orders AS
--(
--    SELECT
--        o.order_id,
--        o.store_id,

--        TRY_CONVERT(
--            DATETIME2(0),
--            o.created_at_ist,
--            120
--        ) AS Order_Timestamp,

--        TRY_CONVERT(BIT, s.night_enabled)
--            AS Night_Enabled

--    FROM staging.orders AS o

--    LEFT JOIN staging.stores AS s
--        ON o.store_id = s.store_id

--    WHERE o.[status] = 'DELIVERED'
--)

--SELECT
--    COUNT_BIG(*) AS Delivered_Night_Orders,

--    COUNT(DISTINCT store_id) AS Active_Night_Stores,

--    SUM(
--        CASE
--            WHEN Night_Enabled = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Orders_From_Disabled_Stores,

--    SUM(
--        CASE
--            WHEN Night_Enabled IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Store_Configuration

--FROM Night_Orders

--WHERE Order_Timestamp >= '20260928'
--  AND DATEPART(HOUR, Order_Timestamp) < 4;

-- ============================================================================
-- STEP 16: REFERENCE DATA TYPE VALIDATION
-- ============================================================================

WITH Reference_Checks AS
(
    SELECT
        'Customers - Signup Date' AS Quality_Check,

        COUNT_BIG(*) AS Invalid_Rows

    FROM staging.customers

    WHERE TRY_CONVERT(
        DATE, NULLIF(TRIM(signup_date), ''), 23
    ) IS NULL

    UNION ALL

    SELECT
        'Customers - Signup Year',
        COUNT_BIG(*)

    FROM staging.customers

    WHERE TRY_CONVERT(
        INT, NULLIF(TRIM(signup_year), '')
    ) IS NULL

    UNION ALL

    SELECT
        'Customers - Launch Tenure',
        COUNT_BIG(*)

    FROM staging.customers

    WHERE TRY_CONVERT(
        INT, NULLIF(TRIM(tenure_at_launch_days), '')
    ) IS NULL

    UNION ALL

    SELECT
        'Stores - Night Enabled',
        COUNT_BIG(*)

    FROM staging.stores

    WHERE NULLIF(TRIM(night_enabled), '') IS NULL
       OR LOWER(TRIM(night_enabled))
          NOT IN ('true', 'false', '0', '1')

    UNION ALL

    SELECT
        'Experiment - Assignment Date',
        COUNT_BIG(*)

    FROM staging.experiment_assignment

    WHERE TRY_CONVERT(
        DATE, NULLIF(TRIM(assigned_at), ''), 23
    ) IS NULL

    UNION ALL

    SELECT
        'Experiment - Treatment Flag',
        COUNT_BIG(*)

    FROM staging.experiment_assignment

    WHERE NULLIF(TRIM(is_treatment), '') IS NULL
       OR TRIM(is_treatment) NOT IN ('0', '1')

    UNION ALL

    SELECT
        'Experiment - Group Mapping',
        COUNT_BIG(*)

    FROM staging.experiment_assignment

    WHERE experiment_group IS NULL
       OR experiment_group NOT IN ('control', 'free_delivery')
       OR (experiment_group = 'control' AND is_treatment <> '0')
       OR (experiment_group = 'free_delivery' AND is_treatment <> '1')

    UNION ALL

    SELECT
        'Rider Cost - Hour Range',
        COUNT_BIG(*)

    FROM staging.rider_cost

    WHERE TRY_CONVERT(INT, NULLIF(TRIM([hour]), '')) IS NULL
       OR TRY_CONVERT(INT, [hour]) NOT BETWEEN 0 AND 23

    UNION ALL

    SELECT
        'Rider Cost - Cost Amount',
        COUNT_BIG(*)

    FROM staging.rider_cost

    WHERE TRY_CONVERT(
        DECIMAL(18,2),
        NULLIF(TRIM(rider_cost_per_order), '')
    ) IS NULL

       OR TRY_CONVERT(DECIMAL(18,2), rider_cost_per_order) <= 0

    UNION ALL

    SELECT
        'Refund Links - Refund Amount',
        COUNT_BIG(*)

    FROM staging.refund_links

    WHERE TRY_CONVERT(
        DECIMAL(18,2),
        NULLIF(TRIM(refund_amount), '')
    ) IS NULL

       OR TRY_CONVERT(DECIMAL(18,2), refund_amount) <= 0
)

SELECT
    Quality_Check,
    Invalid_Rows,

    CASE
        WHEN Invalid_Rows = 0
            THEN 'PASS'
        ELSE 'REVIEW'
    END AS Validation_Status

FROM Reference_Checks

ORDER BY Invalid_Rows DESC, Quality_Check;