/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Core Dimension Tables
 SCRIPT        : 06_Core_Dimension_Tables.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 OBJECTIVE
 -------------------------------------------------------------------------------
 Create a structured relational foundation for business analysis,
 contribution margin calculations, experiment evaluation and Power BI.

 DIMENSION TABLES
 -------------------------------------------------------------------------------
 01. core.dim_riders
 02. core.dim_stores
 03. core.dim_customers
 04. core.dim_rider_cost
 05. core.experiment_assignment

 DESIGN PRINCIPLES
 -------------------------------------------------------------------------------
 - Preserve original business identifiers.
 - Enforce primary key uniqueness.
 - Enforce referential integrity.
 - Use appropriate SQL Server data types.
 - Preserve all experiment participants.
 - Maintain separate staging and analytical layers.
 - Prevent invalid business values through constraints.
 - Preserve financial precision.

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--SET XACT_ABORT ON;
--GO

-- ============================================================================
-- STEP 1: EXISTING CORE TABLE INSPECTION
-- ============================================================================

--SELECT
--    s.name AS Schema_Name,
--    t.name AS Table_Name,
--    t.create_date AS Created_At,
--    t.modify_date AS Modified_At

--FROM sys.tables AS t

--INNER JOIN sys.schemas AS s
--    ON t.schema_id = s.schema_id

--WHERE s.name = 'core'

--ORDER BY t.name;

-- ============================================================================
-- STEP 2: COLUMN LENGTH PROFILING
-- ============================================================================

--SELECT
--    'Riders' AS Dataset,
--    'rider_id' AS Column_Name,
--    MAX(LEN(TRIM(rider_id))) AS Maximum_Length,
--    20 AS Proposed_Length
--FROM staging.riders

--UNION ALL

--SELECT
--    'Riders',
--    'rider_city',
--    MAX(LEN(TRIM(rider_city))),
--    50
--FROM staging.riders

--UNION ALL

--SELECT
--    'Stores',
--    'store_id',
--    MAX(LEN(TRIM(store_id))),
--    20
--FROM staging.stores

--UNION ALL

--SELECT
--    'Stores',
--    'store_city',
--    MAX(LEN(TRIM(store_city))),
--    50
--FROM staging.stores

--UNION ALL

--SELECT
--    'Customers',
--    'customer_id',
--    MAX(LEN(TRIM(customer_id))),
--    20
--FROM staging.customers

--UNION ALL

--SELECT
--    'Customers',
--    'customer_city',
--    MAX(LEN(TRIM(customer_city))),
--    50
--FROM staging.customers

--UNION ALL

--SELECT
--    'Rider Cost',
--    'hour_label',
--    MAX(LEN(TRIM(hour_label))),
--    30
--FROM staging.rider_cost

--UNION ALL

--SELECT
--    'Rider Cost',
--    'hour_band',
--    MAX(LEN(TRIM(hour_band))),
--    30
--FROM staging.rider_cost

--UNION ALL

--SELECT
--    'Experiment',
--    'experiment_group',
--    MAX(LEN(TRIM(experiment_group))),
--    30
--FROM staging.experiment_assignment

--ORDER BY Dataset, Column_Name;


-- ============================================================================
-- STEP 3: CREATE RIDER DIMENSION
-- ============================================================================

--IF OBJECT_ID('core.dim_riders', 'U') IS NULL
--BEGIN

--    CREATE TABLE core.dim_riders
--    (
--        rider_id VARCHAR(20) NOT NULL,

--        rider_city VARCHAR(50) NOT NULL,

--        CONSTRAINT PK_dim_riders
--            PRIMARY KEY CLUSTERED (rider_id),

--        CONSTRAINT CK_dim_riders_id
--            CHECK (LEN(TRIM(rider_id)) > 0),

--        CONSTRAINT CK_dim_riders_city
--            CHECK
--            (
--                rider_city IN
--                (
--                    'Bengaluru',
--                    'Gurugram',
--                    'Hyderabad',
--                    'Mumbai'
--                )
--            )
--    );

--    PRINT 'core.dim_riders created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'core.dim_riders already exists.';

--END;
--GO


-- ============================================================================
-- STEP 4: LOAD RIDER DIMENSION
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM core.dim_riders
--    )
--    BEGIN

--        INSERT INTO core.dim_riders
--        (
--            rider_id,
--            rider_city
--        )

--        SELECT
--            TRIM(rider_id),

--            CASE UPPER(
--                TRIM(REPLACE(rider_city, CHAR(13), ''))
--            )
--                WHEN 'BENGALURU' THEN 'Bengaluru'
--                WHEN 'GURUGRAM' THEN 'Gurugram'
--                WHEN 'HYDERABAD' THEN 'Hyderabad'
--                WHEN 'MUMBAI' THEN 'Mumbai'
--            END

--        FROM staging.riders;

--        PRINT 'Rider records inserted successfully.';

--    END;

--    IF (SELECT COUNT_BIG(*) FROM core.dim_riders) <> 240
--    BEGIN
--        THROW 51001, 'Rider dimension count mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT 'Rider dimension validated successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO

-- ============================================================================
-- STEP 5: RIDER DIMENSION VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Riders,

--    COUNT(DISTINCT rider_id) AS Unique_Riders,

--    COUNT(DISTINCT rider_city) AS Unique_Cities,

--    COUNT_BIG(*) - COUNT(DISTINCT rider_id)
--        AS Duplicate_Riders

--FROM core.dim_riders;

--SELECT
--    rider_city,

--    COUNT_BIG(*) AS Total_Riders,

--    CAST(
--        100.0 * COUNT_BIG(*) /
--        SUM(COUNT_BIG(*)) OVER ()
--        AS DECIMAL(10,2)
--    ) AS Rider_Percentage

--FROM core.dim_riders

--GROUP BY rider_city

--ORDER BY Total_Riders DESC;

-- ============================================================================
-- STEP 6: CREATE STORE DIMENSION
-- ============================================================================

--IF OBJECT_ID('core.dim_stores', 'U') IS NULL
--BEGIN

--    CREATE TABLE core.dim_stores
--    (
--        store_id VARCHAR(20) NOT NULL,

--        store_city VARCHAR(50) NOT NULL,

--        night_enabled BIT NOT NULL,

--        CONSTRAINT PK_dim_stores
--            PRIMARY KEY CLUSTERED (store_id),

--        CONSTRAINT CK_dim_stores_id
--            CHECK (LEN(TRIM(store_id)) > 0),

--        CONSTRAINT CK_dim_stores_city
--            CHECK
--            (
--                store_city IN
--                (
--                    'Bengaluru',
--                    'Gurugram',
--                    'Hyderabad',
--                    'Mumbai'
--                )
--            )
--    );

--    PRINT 'core.dim_stores created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'core.dim_stores already exists.';

--END;
--GO


-- ============================================================================
-- STEP 7: LOAD STORE DIMENSION
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM core.dim_stores
--    )
--    BEGIN

--        INSERT INTO core.dim_stores
--        (
--            store_id,
--            store_city,
--            night_enabled
--        )

--        SELECT
--            TRIM(store_id),

--            TRIM(store_city),

--            CASE LOWER(
--                TRIM(REPLACE(night_enabled, CHAR(13), ''))
--            )
--                WHEN 'true' THEN 1
--                WHEN 'false' THEN 0
--                WHEN '1' THEN 1
--                WHEN '0' THEN 0
--            END

--        FROM staging.stores;

--        PRINT 'Store records inserted successfully.';

--    END;

--    IF (SELECT COUNT_BIG(*) FROM core.dim_stores) <> 28
--    BEGIN
--        THROW 51002, 'Store dimension count mismatch.', 1;
--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.dim_stores
--        WHERE night_enabled = 1
--    ) <> 16
--    BEGIN
--        THROW 51003, 'Night-enabled store count mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT 'Store dimension validated successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO

-- ============================================================================
-- STEP 8: STORE DIMENSION VALIDATION
-- ============================================================================

--SELECT
--    COALESCE(store_city, 'TOTAL') AS Store_City,

--    COUNT_BIG(*) AS Total_Stores,

--    SUM(
--        CASE WHEN night_enabled = 1
--            THEN 1 ELSE 0 END
--    ) AS Night_Enabled_Stores,

--    SUM(
--        CASE WHEN night_enabled = 0
--            THEN 1 ELSE 0 END
--    ) AS Night_Disabled_Stores,

--    CAST(
--        100.0 *
--        SUM(CASE WHEN night_enabled = 1 THEN 1 ELSE 0 END)
--        / COUNT_BIG(*)
--        AS DECIMAL(10,2)
--    ) AS Night_Enabled_Percentage

--FROM core.dim_stores

--GROUP BY ROLLUP(store_city)

--ORDER BY
--    GROUPING(store_city),
--    store_city;

-- ============================================================================
-- STEP 9: CREATE CUSTOMER DIMENSION
-- ============================================================================

--IF OBJECT_ID('core.dim_customers', 'U') IS NULL
--BEGIN

--    CREATE TABLE core.dim_customers
--    (
--        customer_id VARCHAR(20) NOT NULL,

--        customer_city VARCHAR(50) NOT NULL,

--        signup_date DATE NOT NULL,

--        signup_year SMALLINT NOT NULL,

--        signup_month CHAR(7) NOT NULL,

--        tenure_at_launch_days INT NOT NULL,

--        CONSTRAINT PK_dim_customers
--            PRIMARY KEY CLUSTERED (customer_id),

--        CONSTRAINT CK_dim_customers_id
--            CHECK (LEN(TRIM(customer_id)) > 0),

--        CONSTRAINT CK_dim_customers_city
--            CHECK
--            (
--                customer_city IN
--                (
--                    'Bengaluru',
--                    'Gurugram',
--                    'Hyderabad',
--                    'Mumbai'
--                )
--            ),

--        CONSTRAINT CK_dim_customers_signup_year
--            CHECK
--            (
--                signup_year = YEAR(signup_date)
--            ),

--        CONSTRAINT CK_dim_customers_signup_month
--            CHECK
--            (
--                signup_month =
--                    CONVERT(CHAR(7), signup_date, 120)
--            )
--    );

--    PRINT 'core.dim_customers created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'core.dim_customers already exists.';

--END;
--GO

-- ============================================================================
-- STEP 10: LOAD CUSTOMER DIMENSION
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM core.dim_customers
--    )
--    BEGIN

--        INSERT INTO core.dim_customers
--        (
--            customer_id,
--            customer_city,
--            signup_date,
--            signup_year,
--            signup_month,
--            tenure_at_launch_days
--        )

--        SELECT
--            TRIM(customer_id),

--            TRIM(customer_city),

--            TRY_CONVERT(
--                DATE,
--                NULLIF(TRIM(signup_date), ''),
--                23
--            ),

--            TRY_CONVERT(
--                SMALLINT,
--                NULLIF(TRIM(signup_year), '')
--            ),

--            TRIM(signup_month),

--            TRY_CONVERT(
--                INT,
--                NULLIF(
--                    TRIM(
--                        REPLACE(
--                            tenure_at_launch_days,
--                            CHAR(13),
--                            ''
--                        )
--                    ),
--                    ''
--                )
--            )

--        FROM staging.customers;

--        PRINT 'Customer records inserted successfully.';

--    END;

--    IF (SELECT COUNT_BIG(*) FROM core.dim_customers) <> 42000
--    BEGIN
--        THROW 51004, 'Customer dimension count mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT 'Customer dimension validated successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO

-- ============================================================================
-- STEP 11: CUSTOMER DIMENSION VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Customers,

--    COUNT(DISTINCT customer_id) AS Unique_Customers,

--    COUNT(DISTINCT customer_city) AS Unique_Cities,

--    MIN(signup_date) AS Earliest_Signup,

--    MAX(signup_date) AS Latest_Signup,

--    MIN(tenure_at_launch_days) AS Minimum_Tenure,

--    MAX(tenure_at_launch_days) AS Maximum_Tenure,

--    CAST(
--        AVG(CAST(tenure_at_launch_days AS DECIMAL(18,2)))
--        AS DECIMAL(18,2)
--    ) AS Average_Tenure,

--    SUM(
--        CASE
--            WHEN signup_date > '20260928'
--                THEN 1 ELSE 0
--        END
--    ) AS Customers_After_Launch_Date,

--    SUM(
--        CASE
--            WHEN tenure_at_launch_days < 0
--                THEN 1 ELSE 0
--        END
--    ) AS Negative_Tenure_Customers

--FROM core.dim_customers;



-- Compare stored tenure with signup and launch dates

--SELECT
--    COUNT_BIG(*) AS Total_Customers,

--    SUM(
--        CASE
--            WHEN tenure_at_launch_days <>
--                 DATEDIFF(DAY, signup_date, '20260928')
--                THEN 1
--            ELSE 0
--        END
--    ) AS Tenure_Mismatch,

--    SUM(
--        CASE
--            WHEN signup_year <> YEAR(signup_date)
--                THEN 1 ELSE 0
--        END
--    ) AS Signup_Year_Mismatch,

--    SUM(
--        CASE
--            WHEN signup_month <>
--                 CONVERT(CHAR(7), signup_date, 120)
--                THEN 1 ELSE 0
--        END
--    ) AS Signup_Month_Mismatch

--FROM core.dim_customers;


--SELECT
--    customer_city,

--    COUNT_BIG(*) AS Total_Customers,

--    CAST(
--        100.0 * COUNT_BIG(*) /
--        SUM(COUNT_BIG(*)) OVER ()
--        AS DECIMAL(10,2)
--    ) AS Customer_Percentage

--FROM core.dim_customers

--GROUP BY customer_city

--ORDER BY Total_Customers DESC;

-- ============================================================================
-- STEP 12: CREATE HOURLY RIDER COST DIMENSION
-- ============================================================================

--IF OBJECT_ID('core.dim_rider_cost', 'U') IS NULL
--BEGIN

--    CREATE TABLE core.dim_rider_cost
--    (
--        [hour] TINYINT NOT NULL,

--        hour_label VARCHAR(30) NOT NULL,

--        hour_band VARCHAR(30) NOT NULL,

--        hour_band_sort TINYINT NOT NULL,

--        is_night BIT NOT NULL,

--        rider_cost_per_order DECIMAL(18,2) NOT NULL,

--        CONSTRAINT PK_dim_rider_cost
--            PRIMARY KEY CLUSTERED ([hour]),

--        CONSTRAINT CK_dim_rider_cost_hour
--            CHECK ([hour] BETWEEN 0 AND 23),

--        CONSTRAINT CK_dim_rider_cost_amount
--            CHECK (rider_cost_per_order > 0),

--        CONSTRAINT CK_dim_rider_cost_sort
--            CHECK (hour_band_sort > 0),

--        CONSTRAINT CK_dim_rider_cost_night
--            CHECK
--            (
--                ([hour] BETWEEN 0 AND 3 AND is_night = 1)
--                OR
--                ([hour] BETWEEN 4 AND 23 AND is_night = 0)
--            )
--    );

--    PRINT 'core.dim_rider_cost created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'core.dim_rider_cost already exists.';

--END;
--GO


-- ============================================================================
-- STEP 13: LOAD HOURLY RIDER COST DIMENSION
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM core.dim_rider_cost
--    )
--    BEGIN

--        INSERT INTO core.dim_rider_cost
--        (
--            [hour],
--            hour_label,
--            hour_band,
--            hour_band_sort,
--            is_night,
--            rider_cost_per_order
--        )

--        SELECT
--            TRY_CONVERT(
--                TINYINT,
--                NULLIF(TRIM([hour]), '')
--            ),

--            TRIM(hour_label),

--            TRIM(hour_band),

--            TRY_CONVERT(
--                TINYINT,
--                NULLIF(TRIM(hour_band_sort), '')
--            ),

--            CASE LOWER(TRIM(is_night))
--                WHEN 'true' THEN 1
--                WHEN 'false' THEN 0
--                WHEN '1' THEN 1
--                WHEN '0' THEN 0
--            END,

--            TRY_CONVERT(
--                DECIMAL(18,2),
--                NULLIF(
--                    TRIM(
--                        REPLACE(
--                            rider_cost_per_order,
--                            CHAR(13),
--                            ''
--                        )
--                    ),
--                    ''
--                )
--            )

--        FROM staging.rider_cost;

--        PRINT 'Hourly rider costs inserted successfully.';

--    END;

--    IF (SELECT COUNT_BIG(*) FROM core.dim_rider_cost) <> 24
--    BEGIN
--        THROW 51005, 'Hourly rider cost count mismatch.', 1;
--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.dim_rider_cost
--        WHERE is_night = 1
--    ) <> 4
--    BEGIN
--        THROW 51006, 'Night hour count mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT 'Hourly rider cost dimension validated successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO

-- ============================================================================
-- STEP 14: HOURLY RIDER COST VALIDATION
-- ============================================================================

--SELECT
--    [hour],
--    hour_label,
--    hour_band,
--    hour_band_sort,
--    is_night,
--    rider_cost_per_order

--FROM core.dim_rider_cost

--ORDER BY [hour];

--SELECT
--    hour_band,

--    hour_band_sort,

--    is_night,

--    COUNT_BIG(*) AS Total_Hours,

--    MIN([hour]) AS Starting_Hour,

--    MAX([hour]) AS Last_Included_Hour,

--    MIN(rider_cost_per_order) AS Minimum_Cost,

--    MAX(rider_cost_per_order) AS Maximum_Cost,

--    CAST(
--        AVG(rider_cost_per_order)
--        AS DECIMAL(18,2)
--    ) AS Average_Cost

--FROM core.dim_rider_cost

--GROUP BY
--    hour_band,
--    hour_band_sort,
--    is_night

--ORDER BY hour_band_sort;


--SELECT
--    COUNT_BIG(*) AS Total_Hours,

--    COUNT(DISTINCT [hour]) AS Unique_Hours,

--    MIN([hour]) AS Minimum_Hour,

--    MAX([hour]) AS Maximum_Hour,

--    SUM(CAST(is_night AS INT)) AS Night_Hours,

--    COUNT_BIG(*) - SUM(CAST(is_night AS INT))
--        AS Non_Night_Hours,

--    COUNT(DISTINCT rider_cost_per_order)
--        AS Unique_Cost_Levels

--FROM core.dim_rider_cost;

-- ============================================================================
-- STEP 15: CREATE EXPERIMENT ASSIGNMENT TABLE
-- ============================================================================

--IF OBJECT_ID('core.experiment_assignment', 'U') IS NULL
--BEGIN

--    CREATE TABLE core.experiment_assignment
--    (
--        customer_id VARCHAR(20) NOT NULL,

--        experiment_group VARCHAR(30) NOT NULL,

--        assigned_at DATE NOT NULL,

--        is_treatment BIT NOT NULL,

--        CONSTRAINT PK_experiment_assignment
--            PRIMARY KEY CLUSTERED (customer_id),

--        CONSTRAINT FK_experiment_assignment_customer
--            FOREIGN KEY (customer_id)
--            REFERENCES core.dim_customers(customer_id),

--        CONSTRAINT CK_experiment_assignment_group
--            CHECK
--            (
--                experiment_group IN
--                (
--                    'control',
--                    'free_delivery'
--                )
--            ),

--        CONSTRAINT CK_experiment_assignment_mapping
--            CHECK
--            (
--                (
--                    experiment_group = 'control'
--                    AND is_treatment = 0
--                )
--                OR
--                (
--                    experiment_group = 'free_delivery'
--                    AND is_treatment = 1
--                )
--            )
--    );

--    PRINT 'core.experiment_assignment created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'core.experiment_assignment already exists.';

--END;
--GO

-- ============================================================================
-- STEP 16: LOAD EXPERIMENT ASSIGNMENT TABLE
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM core.experiment_assignment
--    )
--    BEGIN

--        INSERT INTO core.experiment_assignment
--        (
--            customer_id,
--            experiment_group,
--            assigned_at,
--            is_treatment
--        )

--        SELECT
--            TRIM(customer_id),

--            LOWER(TRIM(experiment_group)),

--            TRY_CONVERT(
--                DATE,
--                NULLIF(TRIM(assigned_at), ''),
--                23
--            ),

--            CASE TRIM(
--                REPLACE(is_treatment, CHAR(13), '')
--            )
--                WHEN '1' THEN 1
--                WHEN '0' THEN 0
--            END

--        FROM staging.experiment_assignment;

--        PRINT 'Experiment assignments inserted successfully.';

--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.experiment_assignment
--    ) <> 42000
--    BEGIN
--        THROW 51007, 'Experiment assignment count mismatch.', 1;
--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.experiment_assignment
--        WHERE is_treatment = 1
--    ) <> 21098
--    BEGIN
--        THROW 51008, 'Treatment population mismatch.', 1;
--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.experiment_assignment
--        WHERE is_treatment = 0
--    ) <> 20902
--    BEGIN
--        THROW 51009, 'Control population mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT 'Experiment assignment validated successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO

-- ============================================================================
-- STEP 17: EXPERIMENT POPULATION VALIDATION
-- ============================================================================

--SELECT
--    experiment_group,

--    is_treatment,

--    MIN(assigned_at) AS Earliest_Assignment,

--    MAX(assigned_at) AS Latest_Assignment,

--    COUNT_BIG(*) AS Assigned_Users,

--    COUNT(DISTINCT customer_id) AS Unique_Users,

--    CAST(
--        100.0 * COUNT_BIG(*) /
--        SUM(COUNT_BIG(*)) OVER ()
--        AS DECIMAL(10,2)
--    ) AS Assignment_Percentage

--FROM core.experiment_assignment

--GROUP BY
--    experiment_group,
--    is_treatment

--ORDER BY is_treatment DESC;


--SELECT
--    COUNT_BIG(*) AS Total_Customers,

--    COUNT_BIG(e.customer_id) AS Assigned_Customers,

--    COUNT_BIG(*) - COUNT_BIG(e.customer_id)
--        AS Unassigned_Customers,

--    COUNT(DISTINCT e.customer_id)
--        AS Unique_Assigned_Customers

--FROM core.dim_customers AS c

--LEFT JOIN core.experiment_assignment AS e
--    ON c.customer_id = e.customer_id;


-- ============================================================================
-- STEP 18: ZERO-ORDER CUSTOMER PRESERVATION
-- ============================================================================

--WITH Customer_Activity AS
--(
--    SELECT
--        customer_id,

--        COUNT_BIG(*) AS Total_Orders,

--        SUM(
--            CASE
--                WHEN [status] = 'DELIVERED'
--                    THEN 1 ELSE 0
--            END
--        ) AS Delivered_Orders,

--        SUM(
--            CASE
--                WHEN [status] = 'CANCELLED'
--                    THEN 1 ELSE 0
--            END
--        ) AS Cancelled_Orders

--    FROM staging.orders

--    GROUP BY customer_id
--)

--SELECT
--    COALESCE(e.experiment_group, 'TOTAL')
--        AS Experiment_Group,

--    COUNT_BIG(*) AS Assigned_Users,

--    SUM(
--        CASE
--            WHEN a.customer_id IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Users_Without_Orders,

--    SUM(
--        CASE
--            WHEN a.Total_Orders > 0
--             AND a.Delivered_Orders = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Cancelled_Only_Users,

--    SUM(
--        CASE
--            WHEN a.Delivered_Orders > 0
--                THEN 1 ELSE 0
--        END
--    ) AS Users_With_Delivered_Orders,

--    SUM(
--        CASE
--            WHEN COALESCE(a.Delivered_Orders, 0) = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Users_Without_Delivered_Orders

--FROM core.experiment_assignment AS e

--LEFT JOIN Customer_Activity AS a
--    ON e.customer_id = a.customer_id

--GROUP BY ROLLUP(e.experiment_group)

--ORDER BY
--    GROUPING(e.experiment_group),
--    e.experiment_group;


-- ============================================================================
-- STEP 19: SUPPORTING NON-CLUSTERED INDEXES
-- ============================================================================

--IF NOT EXISTS
--(
--    SELECT 1
--    FROM sys.indexes
--    WHERE object_id = OBJECT_ID('core.dim_customers')
--      AND name = 'IX_dim_customers_city'
--)
--BEGIN

--    CREATE NONCLUSTERED INDEX IX_dim_customers_city

--    ON core.dim_customers
--    (
--        customer_city
--    )

--    INCLUDE
--    (
--        signup_date,
--        tenure_at_launch_days
--    );

--    PRINT 'Customer city index created successfully.';

--END;
--GO

--IF NOT EXISTS
--(
--    SELECT 1
--    FROM sys.indexes
--    WHERE object_id =
--          OBJECT_ID('core.experiment_assignment')

--      AND name = 'IX_experiment_assignment_group'
--)
--BEGIN

--    CREATE NONCLUSTERED INDEX IX_experiment_assignment_group

--    ON core.experiment_assignment
--    (
--        experiment_group
--    )

--    INCLUDE
--    (
--        is_treatment,
--        assigned_at
--    );

--    PRINT 'Experiment group index created successfully.';

--END;
--GO


-- ============================================================================
-- STEP 20: PRIMARY KEY INSPECTION
-- ============================================================================

--SELECT
--    s.name AS Schema_Name,

--    t.name AS Table_Name,

--    kc.name AS Primary_Key_Name,

--    c.name AS Primary_Key_Column

--FROM sys.key_constraints AS kc

--INNER JOIN sys.tables AS t
--    ON kc.parent_object_id = t.object_id

--INNER JOIN sys.schemas AS s
--    ON t.schema_id = s.schema_id

--INNER JOIN sys.index_columns AS ic
--    ON kc.parent_object_id = ic.object_id
--   AND kc.unique_index_id = ic.index_id

--INNER JOIN sys.columns AS c
--    ON ic.object_id = c.object_id
--   AND ic.column_id = c.column_id

--WHERE kc.[type] = 'PK'
--  AND s.name = 'core'

--ORDER BY t.name;


-- ============================================================================
-- STEP 21: FOREIGN KEY INSPECTION
-- ============================================================================

--SELECT
--    fk.name AS Foreign_Key_Name,

--    OBJECT_SCHEMA_NAME(fk.parent_object_id)
--        AS Parent_Schema,

--    OBJECT_NAME(fk.parent_object_id)
--        AS Parent_Table,

--    COL_NAME(
--        fkc.parent_object_id,
--        fkc.parent_column_id
--    ) AS Parent_Column,

--    OBJECT_NAME(fk.referenced_object_id)
--        AS Referenced_Table,

--    COL_NAME(
--        fkc.referenced_object_id,
--        fkc.referenced_column_id
--    ) AS Referenced_Column,

--    fk.is_disabled AS Is_Disabled,

--    fk.is_not_trusted AS Is_Not_Trusted

--FROM sys.foreign_keys AS fk

--INNER JOIN sys.foreign_key_columns AS fkc
--    ON fk.object_id = fkc.constraint_object_id

--WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) = 'core'

--ORDER BY Parent_Table;

-- ============================================================================
-- STEP 22: CHECK CONSTRAINT INSPECTION
-- ============================================================================

--SELECT
--    OBJECT_NAME(parent_object_id) AS Table_Name,

--    name AS Constraint_Name,

--    definition AS Constraint_Definition,

--    is_disabled,

--    is_not_trusted

--FROM sys.check_constraints

--WHERE OBJECT_SCHEMA_NAME(parent_object_id) = 'core'

--ORDER BY
--    Table_Name,
--    Constraint_Name;


-- ============================================================================
-- STEP 23: DIMENSION DATA TYPE INSPECTION
-- ============================================================================

--SELECT
--    TABLE_SCHEMA AS Schema_Name,

--    TABLE_NAME AS Table_Name,

--    ORDINAL_POSITION AS Column_Position,

--    COLUMN_NAME AS Column_Name,

--    DATA_TYPE AS Data_Type,

--    CHARACTER_MAXIMUM_LENGTH AS Maximum_Length,

--    NUMERIC_PRECISION AS Numeric_Precision,

--    NUMERIC_SCALE AS Numeric_Scale,

--    IS_NULLABLE AS Nullable

--FROM INFORMATION_SCHEMA.COLUMNS

--WHERE TABLE_SCHEMA = 'core'

--ORDER BY
--    TABLE_NAME,
--    ORDINAL_POSITION;


-- ============================================================================
-- STEP 24: STAGING TO CORE RECONCILIATION
-- ============================================================================

--WITH Reconciliation AS
--(
--    SELECT
--        'Riders' AS Dataset,

--        (SELECT COUNT_BIG(*) FROM staging.riders)
--            AS Staging_Rows,

--        (SELECT COUNT_BIG(*) FROM core.dim_riders)
--            AS Core_Rows

--    UNION ALL

--    SELECT
--        'Stores',

--        (SELECT COUNT_BIG(*) FROM staging.stores),

--        (SELECT COUNT_BIG(*) FROM core.dim_stores)

--    UNION ALL

--    SELECT
--        'Customers',

--        (SELECT COUNT_BIG(*) FROM staging.customers),

--        (SELECT COUNT_BIG(*) FROM core.dim_customers)

--    UNION ALL

--    SELECT
--        'Rider Cost',

--        (SELECT COUNT_BIG(*) FROM staging.rider_cost),

--        (SELECT COUNT_BIG(*) FROM core.dim_rider_cost)

--    UNION ALL

--    SELECT
--        'Experiment Assignment',

--        (
--            SELECT COUNT_BIG(*)
--            FROM staging.experiment_assignment
--        ),

--        (
--            SELECT COUNT_BIG(*)
--            FROM core.experiment_assignment
--        )
--)

--SELECT
--    COALESCE(Dataset, 'TOTAL') AS Dataset,

--    SUM(Staging_Rows) AS Staging_Rows,

--    SUM(Core_Rows) AS Core_Rows,

--    SUM(Staging_Rows) - SUM(Core_Rows)
--        AS Row_Difference,

--    CAST(
--        100.0 * SUM(Core_Rows) /
--        NULLIF(SUM(Staging_Rows), 0)
--        AS DECIMAL(10,2)
--    ) AS Retention_Percentage,

--    CASE
--        WHEN SUM(ABS(Staging_Rows - Core_Rows)) = 0
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Reconciliation

--GROUP BY ROLLUP(Dataset)

--ORDER BY
--    GROUPING(Dataset),
--    Dataset;


-- ============================================================================
-- STEP 25: CORE DIMENSION MODEL CHECKPOINT
-- ============================================================================

SELECT

    DB_NAME() AS Database_Name,

    (
        SELECT COUNT(*)
        FROM sys.tables
        WHERE schema_id = SCHEMA_ID('core')
    ) AS Core_Tables,

    (
        SELECT COUNT_BIG(*)
        FROM core.dim_riders
    ) AS Total_Riders,

    (
        SELECT COUNT_BIG(*)
        FROM core.dim_stores
    ) AS Total_Stores,

    (
        SELECT COUNT_BIG(*)
        FROM core.dim_stores
        WHERE night_enabled = 1
    ) AS Night_Enabled_Stores,

    (
        SELECT COUNT_BIG(*)
        FROM core.dim_customers
    ) AS Total_Customers,

    (
        SELECT COUNT_BIG(*)
        FROM core.dim_rider_cost
    ) AS Hourly_Cost_Records,

    (
        SELECT COUNT_BIG(*)
        FROM core.experiment_assignment
    ) AS Assigned_Users,

    (
        SELECT COUNT_BIG(*)
        FROM core.experiment_assignment
        WHERE is_treatment = 1
    ) AS Treatment_Users,

    (
        SELECT COUNT_BIG(*)
        FROM core.experiment_assignment
        WHERE is_treatment = 0
    ) AS Control_Users,

    (
        SELECT COUNT(*)
        FROM sys.key_constraints

        WHERE [type] = 'PK'
          AND OBJECT_SCHEMA_NAME(parent_object_id) = 'core'
    ) AS Primary_Keys,

    (
        SELECT COUNT(*)
        FROM sys.foreign_keys

        WHERE OBJECT_SCHEMA_NAME(parent_object_id) = 'core'
    ) AS Foreign_Keys,

    (
        SELECT COUNT(*)
        FROM sys.check_constraints

        WHERE OBJECT_SCHEMA_NAME(parent_object_id) = 'core'
    ) AS Check_Constraints,

    (
        SELECT COUNT(*)
        FROM sys.indexes AS i

        INNER JOIN sys.tables AS t
            ON i.object_id = t.object_id

        WHERE t.schema_id = SCHEMA_ID('core')
          AND i.[type] = 2
          AND i.is_hypothetical = 0
    ) AS Non_Clustered_Indexes;