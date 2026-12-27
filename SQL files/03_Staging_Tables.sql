/*==========================================================
 PROJECT      : Zippto Night Owl
 MODULE       : Staging Table Creation
 AUTHOR       : Nirmal Kaneriya
 DATABASE     : Zippto_Night_Owl
 SQL VERSION  : SQL Server 2022

 PURPOSE:
 Create staging tables matching the exact structure
 and column sequence of the cleaned CSV datasets.
==========================================================*/

USE Zippto_Night_Owl;
GO

------------------------------------------------------------
-- 01. RIDERS STAGING TABLE
------------------------------------------------------------

--IF OBJECT_ID(
--    N'staging.riders',
--    N'U'
--) IS NULL
--BEGIN
--    CREATE TABLE staging.riders
--    (
--        rider_id       VARCHAR(30) NULL,
--        rider_city     VARCHAR(100) NULL
--    );
--    PRINT 'staging.riders created successfully.';
--END;
--GO


------------------------------------------------------------
-- 02. STORES STAGING TABLE
------------------------------------------------------------

--IF OBJECT_ID(
--    N'staging.stores',
--    N'U'
--) IS NULL
--BEGIN
--    CREATE TABLE staging.stores
--    (
--        store_id           VARCHAR(30) NULL,
--        store_city         VARCHAR(100) NULL,
--        night_enabled      VARCHAR(10) NULL
--    );
--    PRINT 'staging.stores created successfully.';
--END;
--GO

------------------------------------------------------------
-- 03. CUSTOMERS STAGING TABLE
------------------------------------------------------------

--IF OBJECT_ID(
--    N'staging.customers',
--    N'U'
--) IS NULL
--BEGIN
--    CREATE TABLE staging.customers
--    (
--        customer_id               VARCHAR(30) NULL,
--        customer_city             VARCHAR(100) NULL,
--        signup_date               VARCHAR(30) NULL,
--        signup_year               VARCHAR(10) NULL,
--        signup_month              VARCHAR(15) NULL,
--        tenure_at_launch_days     VARCHAR(20) NULL
--    );
--    PRINT 'staging.customers created successfully.';
--END;
--GO

------------------------------------------------------------
-- 04. EXPERIMENT ASSIGNMENT STAGING TABLE
------------------------------------------------------------

--IF OBJECT_ID(
--    N'staging.experiment_assignment',
--    N'U'
--) IS NULL
--BEGIN
--    CREATE TABLE staging.experiment_assignment
--    (
--        customer_id          VARCHAR(30) NULL,
--        experiment_group     VARCHAR(50) NULL,
--        assigned_at          VARCHAR(30) NULL,
--        is_treatment         VARCHAR(10) NULL
--    );
--    PRINT 'staging.experiment_assignment created successfully.';
--END;
--GO

------------------------------------------------------------
-- 05. RIDER COST STAGING TABLE
------------------------------------------------------------

--IF OBJECT_ID(
--    N'staging.rider_cost',
--    N'U'
--) IS NULL
--BEGIN
--    CREATE TABLE staging.rider_cost
--    (
--        [hour]                   VARCHAR(10) NULL,
--        hour_label               VARCHAR(30) NULL,
--        hour_band                VARCHAR(50) NULL,
--        hour_band_sort           VARCHAR(10) NULL,
--        is_night                 VARCHAR(10) NULL,
--        rider_cost_per_order     VARCHAR(30) NULL
--    );
--    PRINT 'staging.rider_cost created successfully.';
--END;
--GO


------------------------------------------------------------
-- 06. ORDERS STAGING TABLE
------------------------------------------------------------

--IF OBJECT_ID(
--    N'staging.orders',
--    N'U'
--) IS NULL
--BEGIN
--    CREATE TABLE staging.orders
--    (
--        ----------------------------------------------------
--        -- Identification and location
--        ----------------------------------------------------

--        order_id                       VARCHAR(30) NULL,
--        customer_id                    VARCHAR(30) NULL,
--        store_id                       VARCHAR(30) NULL,
--        rider_id                       VARCHAR(30) NULL,
--        order_city                     VARCHAR(100) NULL,

--        ----------------------------------------------------
--        -- Date and time
--        ----------------------------------------------------

--        created_at_ist                 VARCHAR(40) NULL,
--        order_date                     VARCHAR(40) NULL,
--        year_month                     VARCHAR(15) NULL,
--        [hour]                         VARCHAR(10) NULL,
--        hour_band                      VARCHAR(50) NULL,
--        hour_band_sort                 VARCHAR(10) NULL,
--        day_of_week                    VARCHAR(20) NULL,
--        day_of_week_sort               VARCHAR(10) NULL,
--        is_weekend                     VARCHAR(10) NULL,
--        week_start_date                VARCHAR(40) NULL,
--        observation_week               VARCHAR(10) NULL,
--        experiment_week                VARCHAR(10) NULL,
--        launch_period                  VARCHAR(30) NULL,
--        is_post_launch                 VARCHAR(10) NULL,
--        is_night                       VARCHAR(10) NULL,
--        time_segment                   VARCHAR(30) NULL,

--        ----------------------------------------------------
--        -- Order and delivery performance
--        ----------------------------------------------------

--        [status]                       VARCHAR(30) NULL,
--        is_delivered                   VARCHAR(10) NULL,
--        is_cancelled                   VARCHAR(10) NULL,
--        promised_minutes               VARCHAR(20) NULL,
--        delivered_minutes              VARCHAR(20) NULL,
--        on_time                        VARCHAR(10) NULL,
--        delivery_variance_minutes      VARCHAR(20) NULL,
--        delay_minutes                  VARCHAR(20) NULL,
--        delivery_performance           VARCHAR(50) NULL,

--        ----------------------------------------------------
--        -- Financial information
--        ----------------------------------------------------

--        gmv                            VARCHAR(40) NULL,
--        discount                       VARCHAR(40) NULL,
--        delivery_fee                   VARCHAR(40) NULL,
--        promo_code                     VARCHAR(50) NULL,
--        is_promo_applied               VARCHAR(10) NULL,
--        has_zero_delivery_fee          VARCHAR(10) NULL,
--        delivered_gmv                  VARCHAR(40) NULL,
--        delivered_discount             VARCHAR(40) NULL,
--        delivered_delivery_fee         VARCHAR(40) NULL,
--        discounted_basket_value        VARCHAR(40) NULL,
--        estimated_payment_before_refund VARCHAR(40) NULL,
--        gmv_after_refund               VARCHAR(40) NULL,
--        rider_cost                     VARCHAR(40) NULL,

--        ----------------------------------------------------
--        -- Refund information
--        ----------------------------------------------------

--        is_refunded                    VARCHAR(10) NULL,
--        refund_id                      VARCHAR(30) NULL,
--        refund_at_ist                  VARCHAR(40) NULL,
--        refund_amount                  VARCHAR(40) NULL,
--        refund_type                    VARCHAR(50) NULL,
--        refund_classification          VARCHAR(100) NULL,
--        refund_processing_hours        VARCHAR(30) NULL,
--        refund_above_discounted_basket VARCHAR(10) NULL,
--        refund_above_estimated_payment VARCHAR(10) NULL,
--        excess_payment_inr             VARCHAR(40) NULL,

--        ----------------------------------------------------
--        -- Experiment and operational attributes
--        ----------------------------------------------------

--        experiment_group               VARCHAR(50) NULL,
--        is_treatment                   VARCHAR(10) NULL,
--        experiment_eligible_order      VARCHAR(10) NULL,
--        assigned_at                    VARCHAR(40) NULL,
--        customer_tenure_days           VARCHAR(20) NULL,
--        store_night_enabled            VARCHAR(10) NULL,

--        ----------------------------------------------------
--        -- Data quality indicators
--        ----------------------------------------------------
--        is_gmv_outlier                 VARCHAR(10) NULL,
--        is_delivery_outlier            VARCHAR(10) NULL
--    );
--    PRINT 'staging.orders created successfully.';
--END;
--GO


------------------------------------------------------------
-- 07. REFUND LINKS STAGING TABLE
------------------------------------------------------------

--IF OBJECT_ID(
--    N'staging.refund_links',
--    N'U'
--) IS NULL
--BEGIN
--    CREATE TABLE staging.refund_links
--    (
--        refund_id                      VARCHAR(30) NULL,
--        original_order_id              VARCHAR(30) NULL,
--        customer_id                    VARCHAR(30) NULL,
--        store_id                       VARCHAR(30) NULL,
--        order_city                     VARCHAR(100) NULL,
--        order_at_ist                   VARCHAR(40) NULL,
--        refund_at_ist                  VARCHAR(40) NULL,
--        original_gmv                   VARCHAR(40) NULL,
--        original_discount              VARCHAR(40) NULL,
--        original_delivery_fee          VARCHAR(40) NULL,
--        refund_amount                  VARCHAR(40) NULL,
--        refund_type                    VARCHAR(50) NULL,
--        refund_classification          VARCHAR(100) NULL,
--        refund_percentage_of_gmv       VARCHAR(40) NULL,
--        excess_basket_inr              VARCHAR(40) NULL,
--        excess_payment_inr             VARCHAR(40) NULL,
--        refund_processing_hours        VARCHAR(30) NULL,
--        different_refund_date          VARCHAR(10) NULL
--    );
--    PRINT 'staging.refund_links created successfully.';
--END;
--GO


------------------------------------------------------------
-- STAGING TABLE STRUCTURE VALIDATION
------------------------------------------------------------

--SELECT
--    s.name AS Schema_Name,
--    t.name AS Table_Name,
--    COUNT(c.column_id) AS Total_Columns
--FROM sys.tables AS t

--INNER JOIN sys.schemas AS s
--    ON t.schema_id = s.schema_id
--INNER JOIN sys.columns AS c
--    ON t.object_id = c.object_id

--WHERE s.name = 'staging'
--GROUP BY
--    s.name,
--    t.name
--ORDER BY
--    t.name;
--GO

------------------------------------------------------------
-- Automated structure validation
------------------------------------------------------------

;WITH ExpectedStructure AS
(
    SELECT *
    FROM
    (
        VALUES

        ('customers', 6),
        ('experiment_assignment', 4),
        ('orders', 61),
        ('refund_links', 18),
        ('rider_cost', 6),
        ('riders', 2),
        ('stores', 3)

    ) AS v(Table_Name, Expected_Columns)
),

ActualStructure AS
(
    SELECT
        t.name AS Table_Name,
        COUNT(c.column_id) AS Actual_Columns
    FROM sys.tables AS t
    INNER JOIN sys.schemas AS s
        ON t.schema_id = s.schema_id
    INNER JOIN sys.columns AS c
        ON t.object_id = c.object_id

    WHERE s.name = 'staging'
    GROUP BY t.name
)

SELECT
    e.Table_Name,
    e.Expected_Columns,
    ISNULL(a.Actual_Columns, 0)
        AS Actual_Columns,

    CASE
        WHEN e.Expected_Columns = a.Actual_Columns
            THEN 'PASS'
        ELSE 'FAIL'
    END AS Validation_Status
FROM ExpectedStructure AS e
LEFT JOIN ActualStructure AS a
    ON e.Table_Name = a.Table_Name
ORDER BY e.Table_Name;
GO