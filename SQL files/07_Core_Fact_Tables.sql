/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Core Fact Tables
 SCRIPT        : 07_Core_Fact_Tables.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 OBJECTIVE
 -------------------------------------------------------------------------------
 Create validated transactional fact tables supporting financial analysis,
 delivery performance, customer behaviour, experiment evaluation and
 Power BI reporting.

 FACT TABLES
 -------------------------------------------------------------------------------
 01. core.fact_orders
     Grain: One record per original order.

 02. core.fact_refunds
     Grain: One record per refund transaction.

 BUSINESS RULES
 -------------------------------------------------------------------------------
 - Preserve delivered and cancelled original orders.
 - Preserve original quoted financial amounts.
 - Attribute refunds to their original orders.
 - Prevent duplicate refund deductions.
 - Use IST timestamps for temporal analysis.
 - Retain statistical outliers.
 - Maintain exact financial precision.
 - Enforce referential integrity.

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--SET XACT_ABORT ON;
--GO


-- ============================================================================
-- STEP 1: FACT TABLE PREREQUISITE VALIDATION
-- ============================================================================

--SELECT
--    Table_Name,

--    CASE
--        WHEN OBJECT_ID(Table_Name, 'U') IS NOT NULL
--            THEN 'AVAILABLE'
--        ELSE 'MISSING'
--    END AS Table_Status

--FROM
--(
--    VALUES
--        ('core.dim_customers'),
--        ('core.dim_stores'),
--        ('core.dim_riders'),
--        ('core.dim_rider_cost'),
--        ('core.experiment_assignment'),
--        ('core.cost_parameters'),
--        ('staging.orders'),
--        ('staging.refund_links')

--) AS Required_Tables(Table_Name)

--ORDER BY Table_Name;

-- ============================================================================
-- STEP 2: CONDITIONAL NULL VALIDATION
-- ============================================================================

--SELECT
--    [status],

--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE WHEN NULLIF(TRIM(rider_id), '') IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_Rider_ID,

--    SUM(
--        CASE WHEN NULLIF(TRIM(delivered_minutes), '') IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_Delivery_Duration,

--    SUM(
--        CASE WHEN NULLIF(TRIM(on_time), '') IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_On_Time_Flag,

--    SUM(
--        CASE WHEN NULLIF(TRIM(rider_cost), '') IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_Rider_Cost,

--    SUM(
--        CASE WHEN NULLIF(TRIM(promo_code), '') IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_Promo_Code,

--    SUM(
--        CASE WHEN NULLIF(TRIM(refund_id), '') IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_Refund_ID,

--    SUM(
--        CASE
--            WHEN NULLIF(
--                TRIM(REPLACE(is_delivery_outlier, CHAR(13), '')),
--                ''
--            ) IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Delivery_Outlier_Flag

--FROM staging.orders

--GROUP BY [status]

--ORDER BY [status];


-- ============================================================================
-- STEP 3: TRANSACTIONAL COLUMN LENGTH PROFILING
-- ============================================================================

--SELECT
--    MAX(LEN(TRIM(order_id))) AS Max_Order_ID_Length,

--    MAX(LEN(TRIM(customer_id))) AS Max_Customer_ID_Length,

--    MAX(LEN(TRIM(store_id))) AS Max_Store_ID_Length,

--    MAX(LEN(TRIM(rider_id))) AS Max_Rider_ID_Length,

--    MAX(LEN(TRIM(order_city))) AS Max_City_Length,

--    MAX(LEN(TRIM([status]))) AS Max_Status_Length,

--    MAX(LEN(TRIM(promo_code))) AS Max_Promo_Code_Length,

--    MAX(LEN(TRIM(refund_id))) AS Max_Refund_ID_Length

--FROM staging.orders;

--SELECT
--    MAX(LEN(TRIM(refund_id)))
--        AS Max_Refund_ID_Length,

--    MAX(LEN(TRIM(original_order_id)))
--        AS Max_Original_Order_ID_Length,

--    MAX(LEN(TRIM(refund_type)))
--        AS Max_Refund_Type_Length,

--    MAX(LEN(TRIM(refund_classification)))
--        AS Max_Refund_Classification_Length

--FROM staging.refund_links;

-- ============================================================================
-- STEP 4: CREATE ORDERS FACT TABLE
-- ============================================================================

--IF OBJECT_ID('core.fact_orders', 'U') IS NULL
--BEGIN

--    CREATE TABLE core.fact_orders
--    (
--        -----------------------------------------------------------
--        -- 01. Transaction identifiers
--        -----------------------------------------------------------

--        order_id VARCHAR(20) NOT NULL,

--        customer_id VARCHAR(20) NOT NULL,

--        store_id VARCHAR(20) NOT NULL,

--        rider_id VARCHAR(20) NULL,

--        -----------------------------------------------------------
--        -- 02. Geographical attributes
--        -----------------------------------------------------------

--        order_city VARCHAR(50) NOT NULL,

--        -----------------------------------------------------------
--        -- 03. Temporal attributes
--        -----------------------------------------------------------

--        created_at_ist DATETIME2(0) NOT NULL,

--        order_date DATE NOT NULL,

--        [hour] TINYINT NOT NULL,

--        is_night BIT NOT NULL,

--        is_post_launch BIT NOT NULL,

--        -----------------------------------------------------------
--        -- 04. Order and delivery attributes
--        -----------------------------------------------------------

--        [status] VARCHAR(20) NOT NULL,

--        promised_minutes SMALLINT NOT NULL,

--        delivered_minutes DECIMAL(10,2) NULL,

--        on_time BIT NULL,

--        -----------------------------------------------------------
--        -- 05. Financial attributes
--        -----------------------------------------------------------

--        gmv DECIMAL(18,2) NOT NULL,

--        discount DECIMAL(18,2) NOT NULL,

--        delivery_fee DECIMAL(18,2) NOT NULL,

--        promo_code VARCHAR(50) NULL,

--        -----------------------------------------------------------
--        -- 06. Refund attributes
--        -----------------------------------------------------------

--        is_refunded BIT NOT NULL,

--        refund_amount DECIMAL(18,2) NOT NULL,

--        -----------------------------------------------------------
--        -- 07. Operational costs
--        -----------------------------------------------------------

--        rider_cost DECIMAL(18,2) NULL,

--        -----------------------------------------------------------
--        -- 08. Statistical quality flags
--        -----------------------------------------------------------

--        is_gmv_outlier BIT NOT NULL,

--        is_delivery_outlier BIT NULL,

--        -----------------------------------------------------------
--        -- 09. Primary key
--        -----------------------------------------------------------

--        CONSTRAINT PK_fact_orders
--            PRIMARY KEY CLUSTERED (order_id),

--        -----------------------------------------------------------
--        -- 10. Foreign keys
--        -----------------------------------------------------------

--        CONSTRAINT FK_fact_orders_customer
--            FOREIGN KEY (customer_id)
--            REFERENCES core.dim_customers(customer_id),

--        CONSTRAINT FK_fact_orders_store
--            FOREIGN KEY (store_id)
--            REFERENCES core.dim_stores(store_id),

--        CONSTRAINT FK_fact_orders_rider
--            FOREIGN KEY (rider_id)
--            REFERENCES core.dim_riders(rider_id),

--        CONSTRAINT FK_fact_orders_rider_cost
--            FOREIGN KEY ([hour])
--            REFERENCES core.dim_rider_cost([hour]),

--        -----------------------------------------------------------
--        -- 11. Order status validation
--        -----------------------------------------------------------

--        CONSTRAINT CK_fact_orders_status
--            CHECK
--            (
--                [status] IN ('DELIVERED', 'CANCELLED')
--            ),

--        -----------------------------------------------------------
--        -- 12. Temporal consistency
--        -----------------------------------------------------------

--        CONSTRAINT CK_fact_orders_date
--            CHECK
--            (
--                order_date = CAST(created_at_ist AS DATE)
--            ),

--        CONSTRAINT CK_fact_orders_hour
--            CHECK
--            (
--                [hour] = DATEPART(HOUR, created_at_ist)
--            ),

--        CONSTRAINT CK_fact_orders_night
--            CHECK
--            (
--                ([hour] BETWEEN 0 AND 3 AND is_night = 1)
--                OR
--                ([hour] BETWEEN 4 AND 23 AND is_night = 0)
--            ),

--        CONSTRAINT CK_fact_orders_launch
--            CHECK
--            (
--                (
--                    order_date >= '20260928'
--                    AND is_post_launch = 1
--                )
--                OR
--                (
--                    order_date < '20260928'
--                    AND is_post_launch = 0
--                )
--            ),

--        -----------------------------------------------------------
--        -- 13. Financial consistency
--        -----------------------------------------------------------

--        CONSTRAINT CK_fact_orders_gmv
--            CHECK (gmv > 0),

--        CONSTRAINT CK_fact_orders_discount
--            CHECK
--            (
--                discount >= 0
--                AND discount <= gmv
--            ),

--        CONSTRAINT CK_fact_orders_delivery_fee
--            CHECK (delivery_fee >= 0),

--        CONSTRAINT CK_fact_orders_refund_amount
--            CHECK
--            (
--                refund_amount >= 0
--                AND refund_amount <= gmv
--            ),

--        CONSTRAINT CK_fact_orders_refund_flag
--            CHECK
--            (
--                (is_refunded = 1 AND refund_amount > 0)
--                OR
--                (is_refunded = 0 AND refund_amount = 0)
--            ),

--        CONSTRAINT CK_fact_orders_cancelled_refund
--            CHECK
--            (
--                [status] <> 'CANCELLED'
--                OR
--                (
--                    is_refunded = 0
--                    AND refund_amount = 0
--                )
--            ),

--        -----------------------------------------------------------
--        -- 14. Promotional consistency
--        -----------------------------------------------------------

--        CONSTRAINT CK_fact_orders_promo
--            CHECK
--            (
--                (
--                    discount > 0
--                    AND promo_code IS NOT NULL
--                    AND LEN(TRIM(promo_code)) > 0
--                )
--                OR
--                (
--                    discount = 0
--                    AND promo_code IS NULL
--                )
--            ),

--        -----------------------------------------------------------
--        -- 15. Delivery consistency
--        -----------------------------------------------------------

--        CONSTRAINT CK_fact_orders_promise
--            CHECK (promised_minutes > 0),

--        CONSTRAINT CK_fact_orders_delivery
--            CHECK
--            (
--                (
--                    [status] = 'DELIVERED'
--                    AND rider_id IS NOT NULL
--                    AND delivered_minutes IS NOT NULL
--                    AND delivered_minutes > 0
--                    AND on_time IS NOT NULL
--                )
--                OR
--                (
--                    [status] = 'CANCELLED'
--                    AND delivered_minutes IS NULL
--                    AND on_time IS NULL
--                )
--            ),

--        CONSTRAINT CK_fact_orders_on_time
--            CHECK
--            (
--                [status] = 'CANCELLED'
--                OR
--                (
--                    delivered_minutes <= promised_minutes
--                    AND on_time = 1
--                )
--                OR
--                (
--                    delivered_minutes > promised_minutes
--                    AND on_time = 0
--                )
--            ),

--        -----------------------------------------------------------
--        -- 16. Rider cost consistency
--        -----------------------------------------------------------

--        CONSTRAINT CK_fact_orders_rider_cost
--            CHECK
--            (
--                (
--                    [status] = 'DELIVERED'
--                    AND rider_cost IS NOT NULL
--                    AND rider_cost > 0
--                )
--                OR
--                (
--                    [status] = 'CANCELLED'
--                    AND
--                    (
--                        rider_cost IS NULL
--                        OR rider_cost = 0
--                    )
--                )
--            )
--    );

--    PRINT 'core.fact_orders created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'core.fact_orders already exists.';

--END;
--GO

-- ============================================================================
-- STEP 5: PRE-LOAD FOREIGN KEY COMPATIBILITY
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE WHEN c.customer_id IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Invalid_Customers,

--    SUM(
--        CASE WHEN s.store_id IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Invalid_Stores,

--    SUM(
--        CASE
--            WHEN NULLIF(TRIM(o.rider_id), '') IS NOT NULL
--             AND r.rider_id IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Riders,

--    SUM(
--        CASE WHEN rc.[hour] IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Invalid_Hour_Mapping

--FROM staging.orders AS o

--LEFT JOIN core.dim_customers AS c
--    ON TRIM(o.customer_id) = c.customer_id

--LEFT JOIN core.dim_stores AS s
--    ON TRIM(o.store_id) = s.store_id

--LEFT JOIN core.dim_riders AS r
--    ON NULLIF(TRIM(o.rider_id), '') = r.rider_id

--LEFT JOIN core.dim_rider_cost AS rc
--    ON TRY_CONVERT(
--        TINYINT,
--        NULLIF(TRIM(o.[hour]), '')
--    ) = rc.[hour];


-- ============================================================================
-- STEP 6: LOAD ORDERS FACT TABLE
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM core.fact_orders
--    )
--    BEGIN

--        INSERT INTO core.fact_orders
--        (
--            order_id,
--            customer_id,
--            store_id,
--            rider_id,
--            order_city,
--            created_at_ist,
--            order_date,
--            [hour],
--            is_night,
--            is_post_launch,
--            [status],
--            promised_minutes,
--            delivered_minutes,
--            on_time,
--            gmv,
--            discount,
--            delivery_fee,
--            promo_code,
--            is_refunded,
--            refund_amount,
--            rider_cost,
--            is_gmv_outlier,
--            is_delivery_outlier
--        )

--        SELECT
--            TRIM(order_id),

--            TRIM(customer_id),

--            TRIM(store_id),

--            NULLIF(TRIM(rider_id), ''),

--            TRIM(order_city),

--            CONVERT(
--                DATETIME2(0),
--                NULLIF(TRIM(created_at_ist), ''),
--                120
--            ),

--            CAST(
--                CONVERT(
--                    DATETIME2(0),
--                    NULLIF(TRIM(order_date), ''),
--                    120
--                ) AS DATE
--            ),

--            CONVERT(
--                TINYINT,
--                NULLIF(TRIM([hour]), '')
--            ),

--            CONVERT(
--                BIT,
--                NULLIF(TRIM(is_night), '')
--            ),

--            CONVERT(
--                BIT,
--                NULLIF(TRIM(is_post_launch), '')
--            ),

--            UPPER(TRIM([status])),

--            CONVERT(
--                SMALLINT,
--                NULLIF(TRIM(promised_minutes), '')
--            ),

--            CONVERT(
--                DECIMAL(10,2),
--                NULLIF(TRIM(delivered_minutes), '')
--            ),

--            CONVERT(
--                BIT,
--                NULLIF(TRIM(on_time), '')
--            ),

--            CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(gmv), '')
--            ),

--            CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(discount), '')
--            ),

--            CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(delivery_fee), '')
--            ),

--            NULLIF(TRIM(promo_code), ''),

--            CONVERT(
--                BIT,
--                NULLIF(TRIM(is_refunded), '')
--            ),

--            CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(refund_amount), '')
--            ),

--            CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(rider_cost), '')
--            ),

--            CONVERT(
--                BIT,
--                NULLIF(TRIM(is_gmv_outlier), '')
--            ),

--            CONVERT(
--                BIT,
--                NULLIF(
--                    TRIM(
--                        REPLACE(
--                            is_delivery_outlier,
--                            CHAR(13),
--                            ''
--                        )
--                    ),
--                    ''
--                )
--            )

--        FROM staging.orders;

--        PRINT 'Order records inserted successfully.';

--    END;

--    -----------------------------------------------------------
--    -- Validate total order count
--    -----------------------------------------------------------

--    IF (SELECT COUNT_BIG(*) FROM core.fact_orders) <> 325642
--    BEGIN
--        THROW 52001, 'Total order count mismatch.', 1;
--    END;

--    -----------------------------------------------------------
--    -- Validate delivered order count
--    -----------------------------------------------------------

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.fact_orders
--        WHERE [status] = 'DELIVERED'
--    ) <> 316981
--    BEGIN
--        THROW 52002, 'Delivered order count mismatch.', 1;
--    END;

--    -----------------------------------------------------------
--    -- Validate cancelled order count
--    -----------------------------------------------------------

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.fact_orders
--        WHERE [status] = 'CANCELLED'
--    ) <> 8661
--    BEGIN
--        THROW 52003, 'Cancelled order count mismatch.', 1;
--    END;

--    -----------------------------------------------------------
--    -- Validate refunded order count
--    -----------------------------------------------------------

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.fact_orders
--        WHERE is_refunded = 1
--    ) <> 10005
--    BEGIN
--        THROW 52004, 'Refunded order count mismatch.', 1;
--    END;

--    -----------------------------------------------------------
--    -- Validate delivered GMV
--    -----------------------------------------------------------

--    IF
--    (
--        SELECT SUM(gmv)
--        FROM core.fact_orders
--        WHERE [status] = 'DELIVERED'
--    ) <> 179631206.20
--    BEGIN
--        THROW 52005, 'Delivered GMV mismatch.', 1;
--    END;

--    -----------------------------------------------------------
--    -- Validate total refunds
--    -----------------------------------------------------------

--    IF
--    (
--        SELECT SUM(refund_amount)
--        FROM core.fact_orders
--    ) <> 3374553.45
--    BEGIN
--        THROW 52006, 'Refund amount mismatch.', 1;
--    END;

--    -----------------------------------------------------------
--    -- Validate delivered discounts
--    -----------------------------------------------------------

--    IF
--    (
--        SELECT SUM(discount)
--        FROM core.fact_orders
--        WHERE [status] = 'DELIVERED'
--    ) <> 3707360.81
--    BEGIN
--        THROW 52007, 'Discount amount mismatch.', 1;
--    END;

--    -----------------------------------------------------------
--    -- Validate delivered fees
--    -----------------------------------------------------------

--    IF
--    (
--        SELECT SUM(delivery_fee)
--        FROM core.fact_orders
--        WHERE [status] = 'DELIVERED'
--    ) <> 4654295.00
--    BEGIN
--        THROW 52008, 'Delivery fee mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT '==============================================';
--    PRINT 'FACT ORDERS LOADED AND VALIDATED SUCCESSFULLY';
--    PRINT '==============================================';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    SELECT
--        ERROR_NUMBER() AS Error_Number,
--        ERROR_LINE() AS Error_Line,
--        ERROR_MESSAGE() AS Error_Message;

--    THROW;

--END CATCH;
--GO


-- ============================================================================
-- STEP 7: FACT ORDERS SAMPLE INSPECTION
-- ============================================================================

--SELECT TOP (20)
--    *

--FROM core.fact_orders

--ORDER BY
--    created_at_ist,
--    order_id;

-- Check the latest orders.
--SELECT TOP (20)
--    *

--FROM core.fact_orders

--ORDER BY
--    created_at_ist DESC,
--    order_id DESC;

-- Check sample refunded orders.
--SELECT TOP (20)
--    order_id,
--    customer_id,
--    order_city,
--    created_at_ist,
--    [status],
--    gmv,
--    discount,
--    delivery_fee,
--    refund_amount,
--    gmv - refund_amount AS Net_GMV

--FROM core.fact_orders

--WHERE is_refunded = 1

--ORDER BY refund_amount DESC;

-- ============================================================================
-- STEP 8: ORDER POPULATION VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    COUNT(DISTINCT order_id) AS Unique_Orders,

--    COUNT_BIG(*) - COUNT(DISTINCT order_id)
--        AS Duplicate_Orders,

--    SUM(
--        CASE WHEN [status] = 'DELIVERED'
--            THEN 1 ELSE 0 END
--    ) AS Delivered_Orders,

--    SUM(
--        CASE WHEN [status] = 'CANCELLED'
--            THEN 1 ELSE 0 END
--    ) AS Cancelled_Orders,

--    SUM(
--        CASE WHEN is_refunded = 1
--            THEN 1 ELSE 0 END
--    ) AS Refunded_Orders,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND is_refunded = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Non_Refunded_Delivered_Orders,

--    COUNT(DISTINCT customer_id) AS Ordering_Customers,

--    COUNT(
--        DISTINCT CASE
--            WHEN [status] = 'DELIVERED'
--                THEN customer_id
--        END
--    ) AS Delivered_Customers,

--    COUNT(DISTINCT store_id) AS Active_Stores,

--    COUNT(DISTINCT rider_id) AS Active_Riders,

--    COUNT(DISTINCT order_city) AS Active_Cities

--FROM core.fact_orders;


-- ============================================================================
-- STEP 9: ORDER FINANCIAL RECONCILIATION
-- ============================================================================

--SELECT
--    [status],

--    COUNT_BIG(*) AS Total_Orders,

--    SUM(gmv) AS Original_GMV,

--    SUM(discount) AS Total_Discount,

--    SUM(delivery_fee) AS Total_Delivery_Fee,

--    SUM(refund_amount) AS Total_Refund,

--    SUM(gmv - refund_amount) AS Quoted_GMV_After_Refund,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--                THEN gmv - refund_amount
--            ELSE 0
--        END
--    ) AS Realized_Net_GMV,

--    SUM(rider_cost) AS Total_Rider_Cost

--FROM core.fact_orders

--GROUP BY [status]

--ORDER BY [status];


-- ============================================================================
-- STEP 10: TEMPORAL AND DELIVERY VALIDATION
-- ============================================================================

--SELECT
--    MIN(order_date) AS First_Order_Date,

--    MAX(order_date) AS Last_Order_Date,

--    COUNT(DISTINCT order_date) AS Active_Days,

--    SUM(
--        CASE
--            WHEN [hour] <> DATEPART(HOUR, created_at_ist)
--                THEN 1 ELSE 0
--        END
--    ) AS Hour_Mismatch,

--    SUM(
--        CASE
--            WHEN is_night <>
--                CASE
--                    WHEN [hour] < 4 THEN 1
--                    ELSE 0
--                END
--                THEN 1 ELSE 0
--        END
--    ) AS Night_Flag_Mismatch,

--    SUM(
--        CASE
--            WHEN is_post_launch <>
--                CASE
--                    WHEN order_date >= '20260928'
--                        THEN 1 ELSE 0
--                END
--                THEN 1 ELSE 0
--        END
--    ) AS Launch_Flag_Mismatch,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND on_time = 1
--                THEN 1 ELSE 0
--        END
--    ) AS On_Time_Orders,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND is_gmv_outlier = 1
--                THEN 1 ELSE 0
--        END
--    ) AS Delivered_GMV_Outliers,

--    SUM(
--        CASE
--            WHEN [status] = 'DELIVERED'
--             AND is_delivery_outlier = 1
--                THEN 1 ELSE 0
--        END
--    ) AS Delivery_Outliers

--FROM core.fact_orders;


-- ============================================================================
-- STEP 11: CREATE REFUND FACT TABLE
-- ============================================================================

--IF OBJECT_ID('core.fact_refunds', 'U') IS NULL
--BEGIN

--    CREATE TABLE core.fact_refunds
--    (
--        -----------------------------------------------------------
--        -- 01. Refund identifiers
--        -----------------------------------------------------------

--        refund_id VARCHAR(30) NOT NULL,

--        original_order_id VARCHAR(20) NOT NULL,

--        -----------------------------------------------------------
--        -- 02. Refund timestamp
--        -----------------------------------------------------------

--        refund_at_ist DATETIME2(0) NOT NULL,

--        -----------------------------------------------------------
--        -- 03. Refund financial attributes
--        -----------------------------------------------------------

--        refund_amount DECIMAL(18,2) NOT NULL,

--        refund_type VARCHAR(50) NOT NULL,

--        refund_classification VARCHAR(100) NOT NULL,

--        refund_percentage_of_gmv DECIMAL(10,4) NOT NULL,

--        excess_basket_inr DECIMAL(18,2) NOT NULL,

--        excess_payment_inr DECIMAL(18,2) NOT NULL,

--        -----------------------------------------------------------
--        -- 04. Processing attributes
--        -----------------------------------------------------------

--        refund_processing_hours DECIMAL(12,4) NOT NULL,

--        different_refund_date BIT NOT NULL,

--        -----------------------------------------------------------
--        -- 05. Primary key
--        -----------------------------------------------------------

--        CONSTRAINT PK_fact_refunds
--            PRIMARY KEY CLUSTERED (refund_id),

--        -----------------------------------------------------------
--        -- 06. Foreign key
--        -----------------------------------------------------------

--        CONSTRAINT FK_fact_refunds_order
--            FOREIGN KEY (original_order_id)
--            REFERENCES core.fact_orders(order_id),

--        -----------------------------------------------------------
--        -- 07. Financial constraints
--        -----------------------------------------------------------

--        CONSTRAINT CK_fact_refunds_amount
--            CHECK (refund_amount > 0),

--        CONSTRAINT CK_fact_refunds_percentage
--            CHECK
--            (
--                refund_percentage_of_gmv BETWEEN 0 AND 100
--            ),

--        CONSTRAINT CK_fact_refunds_excess_basket
--            CHECK (excess_basket_inr >= 0),

--        CONSTRAINT CK_fact_refunds_excess_payment
--            CHECK (excess_payment_inr >= 0),

--        CONSTRAINT CK_fact_refunds_excess_consistency
--            CHECK
--            (
--                excess_payment_inr <= excess_basket_inr
--            ),

--        -----------------------------------------------------------
--        -- 08. Processing constraints
--        -----------------------------------------------------------

--        CONSTRAINT CK_fact_refunds_processing
--            CHECK (refund_processing_hours >= 0),

--        CONSTRAINT CK_fact_refunds_type
--            CHECK
--            (
--                refund_type IN
--                (
--                    'Full GMV Refund',
--                    'Partial GMV Refund'
--                )
--            ),

--        CONSTRAINT CK_fact_refunds_classification
--            CHECK
--            (
--                refund_classification IN
--                (
--                    'Within Discounted Basket',
--                    'Above Basket Within Payment',
--                    'Above Estimated Payment'
--                )
--            )
--    );

--    PRINT 'core.fact_refunds created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'core.fact_refunds already exists.';

--END;
--GO


-- ============================================================================
-- STEP 12: REFUND PRE-LOAD VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Refunds,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                DATETIME2(0),
--                NULLIF(TRIM(refund_at_ist), ''),
--                120
--            ) IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Refund_Timestamp,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                DECIMAL(10,4),
--                NULLIF(TRIM(refund_percentage_of_gmv), '')
--            ) IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Refund_Percentage,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(excess_basket_inr), '')
--            ) IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Excess_Basket,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(excess_payment_inr), '')
--            ) IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Excess_Payment,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                DECIMAL(12,4),
--                NULLIF(TRIM(refund_processing_hours), '')
--            ) IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Processing_Hours,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                BIT,
--                NULLIF(
--                    TRIM(
--                        REPLACE(
--                            different_refund_date,
--                            CHAR(13),
--                            ''
--                        )
--                    ),
--                    ''
--                )
--            ) IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Date_Flag

--FROM staging.refund_links;


-- ============================================================================
-- STEP 13: LOAD REFUND FACT TABLE
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM core.fact_refunds
--    )
--    BEGIN

--        INSERT INTO core.fact_refunds
--        (
--            refund_id,
--            original_order_id,
--            refund_at_ist,
--            refund_amount,
--            refund_type,
--            refund_classification,
--            refund_percentage_of_gmv,
--            excess_basket_inr,
--            excess_payment_inr,
--            refund_processing_hours,
--            different_refund_date
--        )

--        SELECT
--            TRIM(refund_id),

--            TRIM(original_order_id),

--            CONVERT(
--                DATETIME2(0),
--                NULLIF(TRIM(refund_at_ist), ''),
--                120
--            ),

--            CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(refund_amount), '')
--            ),

--            TRIM(refund_type),

--            TRIM(refund_classification),

--            CONVERT(
--                DECIMAL(10,4),
--                NULLIF(TRIM(refund_percentage_of_gmv), '')
--            ),

--            CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(excess_basket_inr), '')
--            ),

--            CONVERT(
--                DECIMAL(18,2),
--                NULLIF(TRIM(excess_payment_inr), '')
--            ),

--            CONVERT(
--                DECIMAL(12,4),
--                NULLIF(TRIM(refund_processing_hours), '')
--            ),

--            CONVERT(
--                BIT,
--                NULLIF(
--                    TRIM(
--                        REPLACE(
--                            different_refund_date,
--                            CHAR(13),
--                            ''
--                        )
--                    ),
--                    ''
--                )
--            )

--        FROM staging.refund_links;

--        PRINT 'Refund records inserted successfully.';

--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.fact_refunds
--    ) <> 10005
--    BEGIN
--        THROW 52009, 'Refund transaction count mismatch.', 1;
--    END;

--    IF
--    (
--        SELECT COUNT(DISTINCT original_order_id)
--        FROM core.fact_refunds
--    ) <> 10005
--    BEGIN
--        THROW 52010, 'Unexpected multiple refund orders.', 1;
--    END;

--    IF
--    (
--        SELECT SUM(refund_amount)
--        FROM core.fact_refunds
--    ) <> 3374553.45
--    BEGIN
--        THROW 52011, 'Refund financial mismatch.', 1;
--    END;

--    IF EXISTS
--    (
--        SELECT 1

--        FROM core.fact_refunds AS f

--        INNER JOIN core.fact_orders AS o
--            ON f.original_order_id = o.order_id

--        WHERE o.[status] <> 'DELIVERED'
--           OR o.is_refunded <> 1
--           OR f.refund_amount <> o.refund_amount
--           OR f.refund_at_ist < o.created_at_ist
--    )
--    BEGIN
--        THROW 52012, 'Refund and original order mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT '===============================================';
--    PRINT 'FACT REFUNDS LOADED AND VALIDATED SUCCESSFULLY';
--    PRINT '===============================================';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    SELECT
--        ERROR_NUMBER() AS Error_Number,
--        ERROR_LINE() AS Error_Line,
--        ERROR_MESSAGE() AS Error_Message;

--    THROW;

--END CATCH;
--GO


-- ============================================================================
-- STEP 14: REFUND CLASSIFICATION VALIDATION
-- ============================================================================

--SELECT
--    refund_type,

--    COUNT_BIG(*) AS Total_Refunds,

--    SUM(refund_amount) AS Total_Refund_INR,

--    CAST(
--        AVG(refund_amount)
--        AS DECIMAL(18,2)
--    ) AS Average_Refund_INR,

--    CAST(
--        AVG(refund_percentage_of_gmv)
--        AS DECIMAL(10,2)
--    ) AS Average_Refund_Percentage

--FROM core.fact_refunds

--GROUP BY refund_type

--ORDER BY Total_Refunds DESC;


-- refund classifications.
--SELECT
--    refund_classification,

--    COUNT_BIG(*) AS Total_Refunds,

--    SUM(refund_amount) AS Total_Refund_INR,

--    SUM(excess_basket_inr) AS Excess_Basket_INR,

--    SUM(excess_payment_inr) AS Excess_Payment_INR

--FROM core.fact_refunds

--GROUP BY refund_classification

--ORDER BY Total_Refunds DESC;


-- ============================================================================
-- STEP 15: INDEPENDENT REFUND EXCEPTION VALIDATION
-- ============================================================================

--WITH Refund_Check AS
--(
--    SELECT
--        o.order_id,

--        o.gmv,

--        o.discount,

--        o.delivery_fee,

--        f.refund_amount,

--        f.refund_classification,

--        f.excess_basket_inr,

--        f.excess_payment_inr,

--        o.gmv - o.discount
--            AS Discounted_Basket,

--        o.gmv - o.discount + o.delivery_fee
--            AS Estimated_Payment

--    FROM core.fact_refunds AS f

--    INNER JOIN core.fact_orders AS o
--        ON f.original_order_id = o.order_id
--),

--Recalculated AS
--(
--    SELECT
--        *,

--        CASE
--            WHEN refund_amount > Estimated_Payment
--                THEN 'Above Estimated Payment'

--            WHEN refund_amount > Discounted_Basket
--                THEN 'Above Basket Within Payment'

--            ELSE 'Within Discounted Basket'

--        END AS Calculated_Classification,

--        CASE
--            WHEN refund_amount > Discounted_Basket
--                THEN refund_amount - Discounted_Basket
--            ELSE 0
--        END AS Calculated_Excess_Basket,

--        CASE
--            WHEN refund_amount > Estimated_Payment
--                THEN refund_amount - Estimated_Payment
--            ELSE 0
--        END AS Calculated_Excess_Payment

--    FROM Refund_Check
--)

--SELECT
--    COUNT_BIG(*) AS Total_Refunds,

--    SUM(
--        CASE WHEN refund_amount > gmv
--            THEN 1 ELSE 0 END
--    ) AS Refunds_Above_GMV,

--    SUM(
--        CASE WHEN refund_amount > Discounted_Basket
--            THEN 1 ELSE 0 END
--    ) AS Refunds_Above_Discounted_Basket,

--    SUM(
--        CASE WHEN refund_amount > Estimated_Payment
--            THEN 1 ELSE 0 END
--    ) AS Refunds_Above_Estimated_Payment,

--    SUM(Calculated_Excess_Basket)
--        AS Total_Excess_Basket_INR,

--    SUM(Calculated_Excess_Payment)
--        AS Total_Excess_Payment_INR,

--    SUM(
--        CASE
--            WHEN refund_classification <>
--                 Calculated_Classification
--                THEN 1 ELSE 0
--        END
--    ) AS Classification_Mismatch,

--    SUM(
--        CASE
--            WHEN excess_basket_inr <>
--                 Calculated_Excess_Basket
--                THEN 1 ELSE 0
--        END
--    ) AS Excess_Basket_Mismatch,

--    SUM(
--        CASE
--            WHEN excess_payment_inr <>
--                 Calculated_Excess_Payment
--                THEN 1 ELSE 0
--        END
--    ) AS Excess_Payment_Mismatch

--FROM Recalculated;


-- ============================================================================
-- STEP 16: REFUND PROCESSING VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Refunds,

--    MIN(f.refund_processing_hours)
--        AS Minimum_Processing_Hours,

--    MAX(f.refund_processing_hours)
--        AS Maximum_Processing_Hours,

--    CAST(
--        AVG(f.refund_processing_hours)
--        AS DECIMAL(12,2)
--    ) AS Average_Processing_Hours,

--    SUM(
--        CASE
--            WHEN f.refund_at_ist < o.created_at_ist
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_Before_Order,

--    SUM(
--        CASE
--            WHEN ABS(
--                f.refund_processing_hours -
--                DATEDIFF_BIG(
--                    SECOND,
--                    o.created_at_ist,
--                    f.refund_at_ist
--                ) / 3600.0
--            ) > 0.0001
--                THEN 1 ELSE 0
--        END
--    ) AS Processing_Duration_Mismatch,

--    SUM(
--        CASE
--            WHEN f.different_refund_date <>
--                CASE
--                    WHEN CAST(f.refund_at_ist AS DATE)
--                         <> o.order_date
--                        THEN 1 ELSE 0
--                END
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_Date_Flag_Mismatch

--FROM core.fact_refunds AS f

--INNER JOIN core.fact_orders AS o
--    ON f.original_order_id = o.order_id;


-- ============================================================================
-- STEP 17: DELIVERED ORDER ANALYTICS INDEX
-- ============================================================================

--IF NOT EXISTS
--(
--    SELECT 1
--    FROM sys.indexes
--    WHERE object_id = OBJECT_ID('core.fact_orders')
--      AND name = 'IX_fact_orders_delivered_analysis'
--)
--BEGIN

--    CREATE NONCLUSTERED INDEX
--        IX_fact_orders_delivered_analysis

--    ON core.fact_orders
--    (
--        order_date,
--        is_night,
--        order_city
--    )

--    INCLUDE
--    (
--        customer_id,
--        store_id,
--        [hour],
--        gmv,
--        discount,
--        delivery_fee,
--        refund_amount,
--        rider_cost,
--        on_time
--    )

--    WHERE [status] = 'DELIVERED';

--    PRINT 'Delivered order analytics index created.';

--END;
--GO


-- ============================================================================
-- STEP 18: CUSTOMER BEHAVIOUR INDEX
-- ============================================================================

--IF NOT EXISTS
--(
--    SELECT 1
--    FROM sys.indexes
--    WHERE object_id = OBJECT_ID('core.fact_orders')
--      AND name = 'IX_fact_orders_customer_activity'
--)
--BEGIN

--    CREATE NONCLUSTERED INDEX
--        IX_fact_orders_customer_activity

--    ON core.fact_orders
--    (
--        customer_id,
--        order_date,
--        is_night
--    )

--    INCLUDE
--    (
--        [status],
--        created_at_ist,
--        gmv,
--        discount,
--        delivery_fee,
--        refund_amount,
--        rider_cost
--    );

--    PRINT 'Customer activity index created.';

--END;
--GO


-- ============================================================================
-- STEP 19: STORE NIGHT ANALYSIS INDEX
-- ============================================================================

--IF NOT EXISTS
--(
--    SELECT 1
--    FROM sys.indexes
--    WHERE object_id = OBJECT_ID('core.fact_orders')
--      AND name = 'IX_fact_orders_store_night'
--)
--BEGIN

--    CREATE NONCLUSTERED INDEX
--        IX_fact_orders_store_night

--    ON core.fact_orders
--    (
--        store_id,
--        order_date
--    )

--    INCLUDE
--    (
--        order_city,
--        gmv,
--        discount,
--        delivery_fee,
--        refund_amount,
--        rider_cost
--    )

--    WHERE [status] = 'DELIVERED'
--      AND is_night = 1;

--    PRINT 'Store night index created.';

--END;
--GO


-- ============================================================================
-- STEP 20: REFUND ORDER LOOKUP INDEX
-- ============================================================================

--IF NOT EXISTS
--(
--    SELECT 1
--    FROM sys.indexes
--    WHERE object_id = OBJECT_ID('core.fact_refunds')
--      AND name = 'IX_fact_refunds_original_order'
--)
--BEGIN

--    CREATE NONCLUSTERED INDEX
--        IX_fact_refunds_original_order

--    ON core.fact_refunds
--    (
--        original_order_id
--    )

--    INCLUDE
--    (
--        refund_amount,
--        refund_at_ist,
--        refund_type,
--        refund_classification
--    );

--    PRINT 'Refund lookup index created.';

--END;
--GO


-- ============================================================================
-- STEP 21: ORDER TO REFUND RELATIONSHIP VALIDATION
-- ============================================================================

--WITH Refund_Aggregation AS
--(
--    SELECT
--        original_order_id,

--        COUNT_BIG(*) AS Refund_Transactions,

--        SUM(refund_amount) AS Total_Refund_Amount

--    FROM core.fact_refunds

--    GROUP BY original_order_id
--)

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    SUM(
--        CASE
--            WHEN o.is_refunded = 1
--             AND r.original_order_id IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Refund_Links,

--    SUM(
--        CASE
--            WHEN o.is_refunded = 0
--             AND r.original_order_id IS NOT NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Unexpected_Refund_Links,

--    SUM(
--        CASE
--            WHEN r.Refund_Transactions > 1
--                THEN 1 ELSE 0
--        END
--    ) AS Multiple_Refund_Orders,

--    SUM(
--        CASE
--            WHEN o.refund_amount <>
--                 COALESCE(r.Total_Refund_Amount, 0)
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_Amount_Mismatch,

--    SUM(o.refund_amount)
--        AS Orders_Refund_Total,

--    SUM(COALESCE(r.Total_Refund_Amount, 0))
--        AS Refund_Fact_Total,

--    SUM(o.refund_amount) -
--    SUM(COALESCE(r.Total_Refund_Amount, 0))
--        AS Financial_Difference

--FROM core.fact_orders AS o

--LEFT JOIN Refund_Aggregation AS r
--    ON o.order_id = r.original_order_id;


-- ============================================================================
-- STEP 22: ROW LEVEL STAGING TO CORE RECONCILIATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Compared_Records,

--    SUM(
--        CASE WHEN s.order_id IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_In_Staging,

--    SUM(
--        CASE WHEN f.order_id IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_In_Core,

--    SUM(
--        CASE
--            WHEN TRIM(s.customer_id) <> f.customer_id
--                THEN 1 ELSE 0
--        END
--    ) AS Customer_Mismatch,

--    SUM(
--        CASE
--            WHEN TRIM(s.store_id) <> f.store_id
--                THEN 1 ELSE 0
--        END
--    ) AS Store_Mismatch,

--    SUM(
--        CASE
--            WHEN ISNULL(NULLIF(TRIM(s.rider_id), ''), '')
--                 <> ISNULL(f.rider_id, '')
--                THEN 1 ELSE 0
--        END
--    ) AS Rider_Mismatch,

--    SUM(
--        CASE
--            WHEN TRIM(s.order_city) <> f.order_city
--                THEN 1 ELSE 0
--        END
--    ) AS City_Mismatch,

--    SUM(
--        CASE
--            WHEN CONVERT(
--                DATETIME2(0),
--                s.created_at_ist,
--                120
--            ) <> f.created_at_ist
--                THEN 1 ELSE 0
--        END
--    ) AS Timestamp_Mismatch,

--    SUM(
--        CASE
--            WHEN TRIM(s.[status]) <> f.[status]
--                THEN 1 ELSE 0
--        END
--    ) AS Status_Mismatch,

--    SUM(
--        CASE
--            WHEN CONVERT(DECIMAL(18,2), s.gmv) <> f.gmv
--                THEN 1 ELSE 0
--        END
--    ) AS GMV_Mismatch,

--    SUM(
--        CASE
--            WHEN CONVERT(DECIMAL(18,2), s.discount)
--                 <> f.discount
--                THEN 1 ELSE 0
--        END
--    ) AS Discount_Mismatch,

--    SUM(
--        CASE
--            WHEN CONVERT(DECIMAL(18,2), s.delivery_fee)
--                 <> f.delivery_fee
--                THEN 1 ELSE 0
--        END
--    ) AS Delivery_Fee_Mismatch,

--    SUM(
--        CASE
--            WHEN CONVERT(DECIMAL(18,2), s.refund_amount)
--                 <> f.refund_amount
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_Mismatch,

--    SUM(
--        CASE
--            WHEN ISNULL(
--                CONVERT(
--                    DECIMAL(18,2),
--                    NULLIF(TRIM(s.rider_cost), '')
--                ),
--                -1
--            ) <> ISNULL(f.rider_cost, -1)
--                THEN 1 ELSE 0
--        END
--    ) AS Rider_Cost_Mismatch

--FROM staging.orders AS s

--FULL OUTER JOIN core.fact_orders AS f
--    ON TRIM(s.order_id) = f.order_id;


-- ============================================================================
-- STEP 23: THREE-WAY FINANCIAL RECONCILIATION
-- ============================================================================

--WITH Staging_Financials AS
--(
--    SELECT
--        SUM(CONVERT(DECIMAL(18,2), gmv))
--            AS Delivered_GMV,

--        SUM(CONVERT(DECIMAL(18,2), discount))
--            AS Total_Discount,

--        SUM(CONVERT(DECIMAL(18,2), delivery_fee))
--            AS Total_Delivery_Fee,

--        SUM(CONVERT(DECIMAL(18,2), refund_amount))
--            AS Total_Refund,

--        SUM(CONVERT(DECIMAL(18,2), gmv_after_refund))
--            AS Net_GMV

--    FROM staging.orders

--    WHERE [status] = 'DELIVERED'
--),

--Core_Financials AS
--(
--    SELECT
--        SUM(gmv) AS Delivered_GMV,

--        SUM(discount) AS Total_Discount,

--        SUM(delivery_fee) AS Total_Delivery_Fee,

--        SUM(refund_amount) AS Total_Refund,

--        SUM(gmv - refund_amount) AS Net_GMV

--    FROM core.fact_orders

--    WHERE [status] = 'DELIVERED'
--),

--Reconciliation AS
--(
--    SELECT
--        v.Metric,

--        CAST(v.Python_Value AS DECIMAL(20,2))
--            AS Python_Value,

--        CAST(v.Staging_Value AS DECIMAL(20,2))
--            AS Staging_Value,

--        CAST(v.Core_Value AS DECIMAL(20,2))
--            AS Core_Value

--    FROM Staging_Financials AS s

--    CROSS JOIN Core_Financials AS c

--    CROSS APPLY
--    (
--        VALUES

--        (
--            'Delivered GMV',
--            179631206.20,
--            s.Delivered_GMV,
--            c.Delivered_GMV
--        ),

--        (
--            'Total Discount',
--            3707360.81,
--            s.Total_Discount,
--            c.Total_Discount
--        ),

--        (
--            'Total Delivery Fee',
--            4654295.00,
--            s.Total_Delivery_Fee,
--            c.Total_Delivery_Fee
--        ),

--        (
--            'Total Refund',
--            3374553.45,
--            s.Total_Refund,
--            c.Total_Refund
--        ),

--        (
--            'Net GMV',
--            176256652.75,
--            s.Net_GMV,
--            c.Net_GMV
--        )

--    ) AS v
--    (
--        Metric,
--        Python_Value,
--        Staging_Value,
--        Core_Value
--    )
--)

--SELECT
--    Metric,

--    Python_Value AS Python_INR,

--    Staging_Value AS Staging_INR,

--    Core_Value AS Core_INR,

--    Python_Value - Core_Value
--        AS Python_Core_Difference,

--    Staging_Value - Core_Value
--        AS Staging_Core_Difference,

--    CASE
--        WHEN Python_Value = Staging_Value
--         AND Staging_Value = Core_Value
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Reconciliation_Status

--FROM Reconciliation;


-- ============================================================================
-- STEP 24: DATABASE CONSTRAINT VALIDATION
-- ============================================================================

--DBCC CHECKCONSTRAINTS ('core.fact_orders')
--WITH ALL_CONSTRAINTS, NO_INFOMSGS;
--GO

--DBCC CHECKCONSTRAINTS ('core.fact_refunds')
--WITH ALL_CONSTRAINTS, NO_INFOMSGS;
--GO

-- Check whether any constraint is disabled or untrusted.
--SELECT
--    OBJECT_NAME(parent_object_id) AS Table_Name,

--    name AS Constraint_Name,

--    'CHECK' AS Constraint_Type,

--    is_disabled,

--    is_not_trusted

--FROM sys.check_constraints

--WHERE parent_object_id IN
--(
--    OBJECT_ID('core.fact_orders'),
--    OBJECT_ID('core.fact_refunds')
--)

--UNION ALL

--SELECT
--    OBJECT_NAME(parent_object_id),

--    name,

--    'FOREIGN KEY',

--    is_disabled,

--    is_not_trusted

--FROM sys.foreign_keys

--WHERE parent_object_id IN
--(
--    OBJECT_ID('core.fact_orders'),
--    OBJECT_ID('core.fact_refunds')
--)

--ORDER BY Table_Name, Constraint_Type;


-- ============================================================================
-- STEP 25: FACT TABLE INDEX INSPECTION
-- ============================================================================

--SELECT
--    t.name AS Table_Name,

--    i.name AS Index_Name,

--    i.type_desc AS Index_Type,

--    i.is_primary_key AS Is_Primary_Key,

--    i.is_unique AS Is_Unique,

--    i.has_filter AS Is_Filtered,

--    i.filter_definition AS Filter_Condition,

--    i.is_disabled AS Is_Disabled

--FROM sys.indexes AS i

--INNER JOIN sys.tables AS t
--    ON i.object_id = t.object_id

--WHERE t.schema_id = SCHEMA_ID('core')

--  AND t.name IN
--  (
--      'fact_orders',
--      'fact_refunds'
--  )

--  AND i.index_id > 0

--ORDER BY
--    t.name,
--    i.index_id;

-- ============================================================================
-- STEP 26: CORE FACT TABLE CHECKPOINT
-- ============================================================================

SELECT

    DB_NAME() AS Database_Name,

    (
        SELECT COUNT(*)
        FROM sys.tables
        WHERE schema_id = SCHEMA_ID('core')
    ) AS Core_Tables,

    COUNT_BIG(*) AS Total_Orders,

    COUNT(DISTINCT order_id)
        AS Unique_Orders,

    SUM(
        CASE WHEN [status] = 'DELIVERED'
            THEN 1 ELSE 0 END
    ) AS Delivered_Orders,

    SUM(
        CASE WHEN [status] = 'CANCELLED'
            THEN 1 ELSE 0 END
    ) AS Cancelled_Orders,

    SUM(
        CASE WHEN is_refunded = 1
            THEN 1 ELSE 0 END
    ) AS Refunded_Orders,

    (
        SELECT COUNT_BIG(*)
        FROM core.fact_refunds
    ) AS Refund_Transactions,

    SUM(
        CASE WHEN [status] = 'DELIVERED'
            THEN gmv ELSE 0 END
    ) AS Delivered_GMV,

    SUM(
        CASE WHEN [status] = 'DELIVERED'
            THEN discount ELSE 0 END
    ) AS Total_Discount,

    SUM(
        CASE WHEN [status] = 'DELIVERED'
            THEN delivery_fee ELSE 0 END
    ) AS Total_Delivery_Fee,

    SUM(refund_amount)
        AS Total_Refund,

    SUM(
        CASE WHEN [status] = 'DELIVERED'
            THEN gmv - refund_amount ELSE 0 END
    ) AS Net_GMV,

    COUNT(DISTINCT order_date)
        AS Observation_Days,

    (
        SELECT COUNT(*)
        FROM sys.foreign_keys
        WHERE OBJECT_SCHEMA_NAME(parent_object_id) = 'core'
    ) AS Core_Foreign_Keys

FROM core.fact_orders;
