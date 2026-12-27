/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Data Integrity and Reconciliation
 SCRIPT        : 09_Data_Integrity_and_Reconciliation.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 OBJECTIVE
 -------------------------------------------------------------------------------
 Establish a reproducible audit trail connecting raw data, Python cleaning,
 SQL staging tables and the final analytical database.

 VALIDATION SCOPE
 -------------------------------------------------------------------------------
 01. Raw transaction preservation
 02. Duplicate transaction verification
 03. UTC timestamp identification
 04. Test transaction verification
 05. Refund consolidation
 06. Dataset reconciliation
 07. Financial reconciliation
 08. Referential integrity
 09. Data quality exception reporting
 10. Final audit dashboard preparation

 BUSINESS QUESTIONS SUPPORTED
 -------------------------------------------------------------------------------
 Q10. How many duplicate order rows were removed?
 Q11. How many raw rows have timestamps in UTC?

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--SET XACT_ABORT ON;
--GO


-- ============================================================================
-- STEP 1: CREATE RAW ORDER AUDIT TABLE
-- ============================================================================

--IF OBJECT_ID('audit.raw_orders', 'U') IS NULL
--BEGIN

--    CREATE TABLE audit.raw_orders
--    (
--        order_id VARCHAR(50) NULL,

--        customer_id VARCHAR(50) NULL,

--        store_id VARCHAR(50) NULL,

--        rider_id VARCHAR(50) NULL,

--        city VARCHAR(100) NULL,

--        created_at VARCHAR(100) NULL,

--        source_system VARCHAR(50) NULL,

--        [status] VARCHAR(50) NULL,

--        gmv VARCHAR(50) NULL,

--        discount VARCHAR(50) NULL,

--        delivery_fee VARCHAR(50) NULL,

--        promo_code VARCHAR(100) NULL,

--        promised_minutes VARCHAR(50) NULL,

--        delivered_minutes VARCHAR(50) NULL,

--        is_test VARCHAR(30) NULL
--    );

--    PRINT 'audit.raw_orders created successfully.';

--END;
--GO


-- ============================================================================
-- STEP 2: CREATE RAW RIDER AUDIT TABLE
-- ============================================================================

--IF OBJECT_ID('audit.raw_riders', 'U') IS NULL
--BEGIN

--    CREATE TABLE audit.raw_riders
--    (
--        rider_id VARCHAR(50) NULL,

--        city VARCHAR(100) NULL
--    );

--    PRINT 'audit.raw_riders created successfully.';

--END;
--GO


-- ============================================================================
-- STEP 3: IMPORT RAW ORDER TRANSACTIONS
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM audit.raw_orders
--    )
--    BEGIN

--        BULK INSERT audit.raw_orders

--        FROM 'A:\Zippto\Raw_Data\orders.csv'

--        WITH
--        (
--            FORMAT = 'CSV',
--            FIRSTROW = 2,
--            FIELDQUOTE = '"',
--            FIELDTERMINATOR = ',',
--            ROWTERMINATOR = '0x0a',
--            CODEPAGE = '65001',
--            KEEPNULLS,
--            TABLOCK
--        );

--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM audit.raw_orders
--    ) <> 340249

--    BEGIN

--        THROW 54001, 'Raw order count mismatch.', 1;

--    END;

--    COMMIT TRANSACTION;

--    PRINT 'Raw orders imported and validated successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO


-- Verify the import
--SELECT TOP (10) *
--FROM audit.raw_orders;

--SELECT
--    COUNT_BIG(*) AS Raw_Transactions,

--    COUNT(DISTINCT order_id)
--        AS Unique_Transaction_IDs,

--    COUNT_BIG(*) - COUNT(DISTINCT order_id)
--        AS Excess_Transaction_Copies

--FROM audit.raw_orders;


-- ============================================================================
-- STEP 4: IMPORT RAW RIDERS
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM audit.raw_riders
--    )
--    BEGIN

--        BULK INSERT audit.raw_riders

--        FROM 'A:\Zippto\Raw_Data\riders.csv'

--        WITH
--        (
--            FORMAT = 'CSV',
--            FIRSTROW = 2,
--            FIELDQUOTE = '"',
--            FIELDTERMINATOR = ',',
--            ROWTERMINATOR = '0x0a',
--            CODEPAGE = '65001',
--            KEEPNULLS,
--            TABLOCK
--        );

--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM audit.raw_riders
--    ) <> 240

--    BEGIN

--        THROW 54002, 'Raw rider count mismatch.', 1;

--    END;

--    COMMIT TRANSACTION;

--    PRINT 'Raw riders imported successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO


-- ============================================================================
-- STEP 5: RAW TO CLEANED RIDER COMPARISON
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Compared_Riders,

--    SUM(
--        CASE WHEN r.rider_id IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_In_Raw,

--    SUM(
--        CASE WHEN c.rider_id IS NULL
--            THEN 1 ELSE 0 END
--    ) AS Missing_In_Cleaned,

--    SUM(
--        CASE
--            WHEN
--                REPLACE(r.city, CHAR(13), '')
--                    COLLATE Latin1_General_100_BIN2
--                <>
--                REPLACE(c.rider_city, CHAR(13), '')
--                    COLLATE Latin1_General_100_BIN2

--              OR DATALENGTH(
--                    REPLACE(r.city, CHAR(13), '')
--                 ) <>
--                 DATALENGTH(
--                    REPLACE(c.rider_city, CHAR(13), '')
--                 )

--              OR r.city IS NULL
--              OR c.rider_city IS NULL

--                THEN 1 ELSE 0
--        END
--    ) AS Actual_City_Differences

--FROM audit.raw_riders AS r

--FULL OUTER JOIN staging.riders AS c
--    ON r.rider_id = c.rider_id;


-- ============================================================================
-- STEP 6: CREATE QUALITY AUDIT SOURCE TABLE
-- ============================================================================

--IF OBJECT_ID('audit.quality_audit_source', 'U') IS NULL
--BEGIN

--    CREATE TABLE audit.quality_audit_source
--    (
--        dataset VARCHAR(100) NULL,

--        quality_check VARCHAR(300) NULL,

--        affected_rows VARCHAR(50) NULL,

--        corrective_action VARCHAR(1000) NULL,

--        rows_before VARCHAR(50) NULL,

--        rows_after VARCHAR(50) NULL,

--        audit_status VARCHAR(50) NULL,

--        audit_id VARCHAR(30) NULL,

--        category VARCHAR(200) NULL,

--        financial_impact_inr VARCHAR(100) NULL
--    );

--    PRINT 'Quality audit source table created successfully.';

--END;
--GO


-- ============================================================================
-- STEP 7: IMPORT MASTER DATA QUALITY AUDIT
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM audit.quality_audit_source
--    )
--    BEGIN

--        BULK INSERT audit.quality_audit_source

--        FROM 'A:\Zippto\Audit_Data\master_data_quality_audit.csv'

--        WITH
--        (
--            FORMAT = 'CSV',
--            FIRSTROW = 2,
--            FIELDQUOTE = '"',
--            FIELDTERMINATOR = ',',
--            ROWTERMINATOR = '0x0a',
--            CODEPAGE = '65001',
--            KEEPNULLS,
--            TABLOCK
--        );

--    END;

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM audit.quality_audit_source
--    ) <> 143

--    BEGIN

--        THROW 54003, 'Master audit row count mismatch.', 1;

--    END;

--    IF
--    (
--        SELECT COUNT(DISTINCT audit_id)
--        FROM audit.quality_audit_source
--    ) <> 143

--    BEGIN

--        THROW 54004, 'Audit identifier uniqueness failure.', 1;

--    END;

--    COMMIT TRANSACTION;

--    PRINT 'Master quality audit imported successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO


-- Validate the imported quality records.

--SELECT
--    dataset,

--    COUNT_BIG(*) AS Total_Quality_Checks,

--    COUNT(DISTINCT audit_id)
--        AS Unique_Audit_IDs,

--    COUNT(DISTINCT audit_status)
--        AS Unique_Statuses

--FROM audit.quality_audit_source

--GROUP BY dataset

--ORDER BY dataset;


-- ============================================================================
-- STEP 8: CORRECTED DATA QUALITY AUDIT VIEW
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_data_quality_audit

--AS

--WITH Rider_Comparison AS
--(
--    SELECT
--        COUNT_BIG(*) AS Compared_Riders,

--        SUM(
--            CASE
--                WHEN r.rider_id IS NULL
--                  OR c.rider_id IS NULL
--                  OR r.city IS NULL
--                  OR c.rider_city IS NULL

--                  OR REPLACE(r.city, CHAR(13), '')
--                        COLLATE Latin1_General_100_BIN2
--                     <>
--                     REPLACE(c.rider_city, CHAR(13), '')
--                        COLLATE Latin1_General_100_BIN2

--                  OR DATALENGTH(
--                        REPLACE(r.city, CHAR(13), '')
--                     ) <>
--                     DATALENGTH(
--                        REPLACE(c.rider_city, CHAR(13), '')
--                     )

--                    THEN 1 ELSE 0
--            END
--        ) AS City_Differences

--    FROM audit.raw_riders AS r

--    FULL OUTER JOIN staging.riders AS c
--        ON r.rider_id = c.rider_id
--)

--SELECT
--    TRIM(a.audit_id) AS audit_id,

--    TRIM(a.dataset) AS dataset,

--    COALESCE(
--        NULLIF(TRIM(a.category), ''),
--        'General Validation'
--    ) AS category,

--    TRIM(a.quality_check) AS quality_check,

--    CONVERT(
--        BIGINT,
--        NULLIF(TRIM(a.affected_rows), '')
--    ) AS original_affected_rows,

--    CASE
--        WHEN a.audit_id = 'QA-142'
--            THEN r.City_Differences

--        ELSE CONVERT(
--            BIGINT,
--            NULLIF(TRIM(a.affected_rows), '')
--        )
--    END AS affected_rows,

--    CONVERT(
--        BIGINT,
--        NULLIF(TRIM(a.rows_before), '')
--    ) AS rows_before,

--    CONVERT(
--        BIGINT,
--        NULLIF(TRIM(a.rows_after), '')
--    ) AS rows_after,

--    TRIM(a.corrective_action)
--        AS original_corrective_action,

--    CASE
--        WHEN a.audit_id = 'QA-142'
--         AND r.Compared_Riders = 240
--         AND r.City_Differences = 0

--            THEN 'Raw and cleaned rider city labels match. No city case correction required.'

--        WHEN a.audit_id = 'QA-142'

--            THEN 'Review raw and exported rider city differences.'

--        ELSE TRIM(a.corrective_action)

--    END AS corrective_action,

--    TRIM(a.audit_status) AS original_status,

--    CASE
--        WHEN a.audit_id = 'QA-142'
--         AND r.Compared_Riders = 240
--         AND r.City_Differences = 0

--            THEN 'PASS'

--        WHEN a.audit_id = 'QA-142'

--            THEN 'REVIEW'

--        ELSE TRIM(a.audit_status)

--    END AS audit_status,

--    CONVERT(
--        DECIMAL(18,2),
--        NULLIF(
--            TRIM(
--                REPLACE(
--                    a.financial_impact_inr,
--                    CHAR(13),
--                    ''
--                )
--            ),
--            ''
--        )
--    ) AS financial_impact_inr,

--    CASE
--        WHEN a.audit_id = 'QA-142'

--            THEN 'SQL Reverified'

--        WHEN a.dataset = 'riders'

--            THEN 'Reconstructed Audit'

--        ELSE 'Colab Quality Export'

--    END AS evidence_source

--FROM audit.quality_audit_source AS a

--CROSS JOIN Rider_Comparison AS r;
--GO


-- Inspect the corrected record
--SELECT
--    audit_id,

--    dataset,

--    quality_check,

--    original_affected_rows,

--    affected_rows,

--    original_status,

--    audit_status,

--    corrective_action,

--    evidence_source

--FROM audit.vw_data_quality_audit

--WHERE audit_id = 'QA-142';


-- ============================================================================
-- STEP 9: CONSOLIDATED DATA QUALITY SUMMARY
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_quality_summary

--AS

--SELECT
--    dataset,

--    COUNT_BIG(*) AS total_checks,

--    SUM(
--        CASE WHEN audit_status = 'PASS'
--            THEN 1 ELSE 0 END
--    ) AS passed_checks,

--    SUM(
--        CASE WHEN audit_status = 'FIXED'
--            THEN 1 ELSE 0 END
--    ) AS fixed_checks,

--    SUM(
--        CASE WHEN audit_status = 'TRANSFORMED'
--            THEN 1 ELSE 0 END
--    ) AS transformed_checks,

--    SUM(
--        CASE WHEN audit_status = 'EXCLUDED'
--            THEN 1 ELSE 0 END
--    ) AS excluded_checks,

--    SUM(
--        CASE WHEN audit_status = 'CONSOLIDATED'
--            THEN 1 ELSE 0 END
--    ) AS consolidated_checks,

--    SUM(
--        CASE WHEN audit_status = 'PRESERVED'
--            THEN 1 ELSE 0 END
--    ) AS preserved_checks,

--    SUM(
--        CASE WHEN audit_status = 'REVIEW'
--            THEN 1 ELSE 0 END
--    ) AS review_checks,

--    SUM(
--        CASE WHEN audit_status = 'FAIL'
--            THEN 1 ELSE 0 END
--    ) AS failed_checks

--FROM audit.vw_data_quality_audit

--GROUP BY dataset;
--GO


-- Execute the view
--SELECT *
--FROM audit.vw_quality_summary
--ORDER BY dataset;


-- ============================================================================
-- STEP 10: DATA QUALITY EXCEPTION REPORT
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_quality_exceptions

--AS

--SELECT
--    audit_id,

--    dataset,

--    category,

--    quality_check,

--    affected_rows,

--    rows_before,

--    rows_after,

--    rows_before - rows_after
--        AS rows_removed_or_consolidated,

--    corrective_action,

--    audit_status,

--    financial_impact_inr,

--    evidence_source

--FROM audit.vw_data_quality_audit

--WHERE audit_status IN
--(
--    'FIXED',
--    'EXCLUDED',
--    'CONSOLIDATED',
--    'PRESERVED',
--    'REVIEW',
--    'FAIL'
--);
--GO


-- Display the exceptions
--SELECT
--    *

--FROM audit.vw_quality_exceptions

--ORDER BY
--    CASE audit_status
--        WHEN 'FAIL' THEN 1
--        WHEN 'REVIEW' THEN 2
--        WHEN 'EXCLUDED' THEN 3
--        WHEN 'CONSOLIDATED' THEN 4
--        WHEN 'FIXED' THEN 5
--        WHEN 'PRESERVED' THEN 6
--        ELSE 7
--    END,

--    affected_rows DESC;


-- isolate unresolved business exceptions
--SELECT
--    quality_check,

--    affected_rows,

--    corrective_action,

--    financial_impact_inr,

--    audit_status

--FROM audit.vw_quality_exceptions

--WHERE audit_status IN ('REVIEW', 'FAIL')

--ORDER BY affected_rows DESC;


-- ============================================================================
-- STEP 11: RAW DUPLICATE TRANSACTION ANALYSIS
-- ============================================================================

--WITH Transaction_Groups AS
--(
--    SELECT
--        order_id,

--        COUNT_BIG(*) AS Transaction_Copies,

--        COUNT(DISTINCT source_system)
--            AS Source_System_Count

--    FROM audit.raw_orders

--    GROUP BY order_id
--)

--SELECT
--    SUM(Transaction_Copies)
--        AS Total_Raw_Transactions,

--    COUNT_BIG(*)
--        AS Unique_Transaction_IDs,

--    SUM(Transaction_Copies - 1)
--        AS Duplicate_Rows_Removed,

--    SUM(
--        CASE WHEN Transaction_Copies > 1
--            THEN 1 ELSE 0 END
--    ) AS Duplicated_Transaction_IDs,

--    SUM(
--        CASE
--            WHEN Transaction_Copies > 1
--             AND Source_System_Count > 1
--                THEN 1 ELSE 0
--        END
--    ) AS Cross_System_Duplicate_IDs,

--    SUM(
--        CASE
--            WHEN Transaction_Copies > 1
--             AND Source_System_Count = 1
--                THEN 1 ELSE 0
--        END
--    ) AS Same_System_Duplicate_IDs,

--    MAX(Transaction_Copies)
--        AS Maximum_Copies_Per_ID,

--    CAST(
--        100.0 * SUM(Transaction_Copies - 1)
--        / SUM(Transaction_Copies)
--        AS DECIMAL(10,4)
--    ) AS Duplicate_Percentage

--FROM Transaction_Groups;


-- ============================================================================
-- STEP 12: DUPLICATE BUSINESS VALUE CONSISTENCY
-- ============================================================================

--WITH Duplicate_Validation AS
--(
--    SELECT
--        order_id,

--        COUNT_BIG(*) AS Copies,

--        COUNT(
--            DISTINCT COALESCE(TRIM(customer_id), '<NULL>')
--        ) AS Customer_Variations,

--        COUNT(
--            DISTINCT COALESCE(TRIM(store_id), '<NULL>')
--        ) AS Store_Variations,

--        COUNT(
--            DISTINCT COALESCE(TRIM(rider_id), '<NULL>')
--        ) AS Rider_Variations,

--        COUNT(
--            DISTINCT COALESCE(TRIM([status]), '<NULL>')
--        ) AS Status_Variations,

--        COUNT(
--            DISTINCT CONVERT(DECIMAL(18,2), gmv)
--        ) AS GMV_Variations,

--        COUNT(
--            DISTINCT CONVERT(DECIMAL(18,2), discount)
--        ) AS Discount_Variations,

--        COUNT(
--            DISTINCT CONVERT(DECIMAL(18,2), delivery_fee)
--        ) AS Fee_Variations,

--        COUNT(
--            DISTINCT LOWER(
--                TRIM(REPLACE(is_test, CHAR(13), ''))
--            )
--        ) AS Test_Flag_Variations

--    FROM audit.raw_orders

--    GROUP BY order_id

--    HAVING COUNT_BIG(*) > 1
--)

--SELECT
--    COUNT_BIG(*) AS Duplicate_IDs,

--    SUM(
--        CASE
--            WHEN Customer_Variations > 1
--              OR Store_Variations > 1
--              OR Rider_Variations > 1
--              OR Status_Variations > 1
--              OR GMV_Variations > 1
--              OR Discount_Variations > 1
--              OR Fee_Variations > 1
--              OR Test_Flag_Variations > 1

--                THEN 1 ELSE 0
--        END
--    ) AS Conflicting_Duplicate_IDs

--FROM Duplicate_Validation;


-- ============================================================================
-- STEP 13: RAW TIMEZONE DISTRIBUTION
-- ============================================================================

--SELECT
--    source_system,

--    COUNT_BIG(*) AS Total_Rows,

--    SUM(
--        CASE
--            WHEN RIGHT(
--                UPPER(TRIM(created_at)),
--                1
--            ) = 'Z'

--                THEN 1 ELSE 0
--        END
--    ) AS UTC_Rows,

--    SUM(
--        CASE
--            WHEN RIGHT(
--                UPPER(TRIM(created_at)),
--                1
--            ) <> 'Z'

--             AND TRY_CONVERT(
--                    DATETIME2(0),
--                    created_at,
--                    120
--                 ) IS NOT NULL

--                THEN 1 ELSE 0
--        END
--    ) AS Local_IST_Rows,

--    MIN(created_at)
--        AS Earliest_Raw_Timestamp,

--    MAX(created_at)
--        AS Latest_Raw_Timestamp

--FROM audit.raw_orders

--GROUP BY source_system

--ORDER BY source_system;


-- ============================================================================
-- STEP 14: RAW TIMESTAMP NORMALIZATION VIEW
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_raw_timestamp_validation

--AS

--WITH Parsed_Timestamps AS
--(
--    SELECT
--        order_id,

--        source_system,

--        created_at AS raw_timestamp,

--        CASE
--            WHEN RIGHT(
--                UPPER(TRIM(created_at)),
--                1
--            ) = 'Z'
--                THEN 1
--            ELSE 0
--        END AS is_utc,

--        CASE
--            WHEN RIGHT(
--                UPPER(TRIM(created_at)),
--                1
--            ) = 'Z'

--                THEN TRY_CONVERT(
--                    DATETIME2(0),
--                    LEFT(TRIM(created_at), 19),
--                    126
--                )

--            ELSE TRY_CONVERT(
--                DATETIME2(0),
--                TRIM(created_at),
--                120
--            )

--        END AS raw_clock_time

--    FROM audit.raw_orders
--),

--Normalized_Timestamps AS
--(
--    SELECT
--        *,

--        CASE
--            WHEN is_utc = 1

--                THEN DATEADD(
--                    MINUTE,
--                    330,
--                    raw_clock_time
--                )

--            ELSE raw_clock_time

--        END AS corrected_ist_timestamp

--    FROM Parsed_Timestamps
--)

--SELECT
--    order_id,

--    source_system,

--    raw_timestamp,

--    is_utc,

--    raw_clock_time,

--    corrected_ist_timestamp,

--    CASE
--        WHEN raw_clock_time IS NULL THEN NULL

--        WHEN DATEPART(
--            HOUR,
--            raw_clock_time
--        ) < 4
--            THEN 1
--        ELSE 0
--    END AS original_night_flag,

--    CASE
--        WHEN corrected_ist_timestamp IS NULL THEN NULL

--        WHEN DATEPART(
--            HOUR,
--            corrected_ist_timestamp
--        ) < 4
--            THEN 1
--        ELSE 0
--    END AS corrected_night_flag,

--    CASE
--        WHEN CAST(raw_clock_time AS DATE)
--             <> CAST(corrected_ist_timestamp AS DATE)

--            THEN 1
--        ELSE 0
--    END AS date_rollover

--FROM Normalized_Timestamps;
--GO


-- ============================================================================
-- STEP 15: TIMEZONE CORRECTION IMPACT
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Raw_Records,

--    SUM(is_utc) AS UTC_Records_Converted,

--    SUM(
--        CASE WHEN is_utc = 0
--            THEN 1 ELSE 0 END
--    ) AS IST_Records_Preserved,

--    SUM(date_rollover) AS Date_Rollovers,

--    SUM(
--        CASE
--            WHEN original_night_flag = 1
--             AND corrected_night_flag = 0

--                THEN 1 ELSE 0
--        END
--    ) AS False_Night_Classifications,

--    SUM(
--        CASE
--            WHEN original_night_flag = 0
--             AND corrected_night_flag = 1

--                THEN 1 ELSE 0
--        END
--    ) AS Missed_Night_Classifications,

--    SUM(
--        CASE
--            WHEN original_night_flag
--                 <> corrected_night_flag

--                THEN 1 ELSE 0
--        END
--    ) AS Total_Classification_Changes,

--    SUM(
--        CASE
--            WHEN corrected_ist_timestamp IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Timestamps

--FROM audit.vw_raw_timestamp_validation;


-- ============================================================================
-- STEP 16: DUPLICATE TIMESTAMP CONSISTENCY
-- ============================================================================

--WITH Duplicate_Timestamps AS
--(
--    SELECT
--        order_id,

--        COUNT_BIG(*) AS Copies,

--        COUNT(DISTINCT raw_timestamp)
--            AS Raw_Timestamp_Variations,

--        COUNT(DISTINCT corrected_ist_timestamp)
--            AS Corrected_Timestamp_Variations,

--        COUNT_BIG(corrected_ist_timestamp)
--            AS Valid_Timestamps

--    FROM audit.vw_raw_timestamp_validation

--    GROUP BY order_id

--    HAVING COUNT_BIG(*) > 1
--)

--SELECT
--    COUNT_BIG(*) AS Duplicate_Order_IDs,

--    SUM(
--        CASE
--            WHEN Raw_Timestamp_Variations > 1
--                THEN 1 ELSE 0
--        END
--    ) AS Different_Raw_Timestamp_Representations,

--    SUM(
--        CASE
--            WHEN Corrected_Timestamp_Variations > 1
--              OR Copies <> Valid_Timestamps

--                THEN 1 ELSE 0
--        END
--    ) AS Unresolved_Timestamp_Conflicts

--FROM Duplicate_Timestamps;


-- ============================================================================
-- STEP 17: TEST TRANSACTION RECONCILIATION
-- ============================================================================

--WITH Raw_Test_Transactions AS
--(
--    SELECT
--        order_id,

--        [status],

--        CONVERT(
--            DECIMAL(18,2),
--            gmv
--        ) AS gmv,

--        CONVERT(
--            DECIMAL(18,2),
--            discount
--        ) AS discount,

--        CONVERT(
--            DECIMAL(18,2),
--            delivery_fee
--        ) AS delivery_fee

--    FROM audit.raw_orders

--    WHERE LOWER(
--        TRIM(REPLACE(is_test, CHAR(13), ''))
--    ) IN ('true', '1')
--),

--Unique_Test_Transactions AS
--(
--    SELECT
--        order_id,

--        MAX([status]) AS [status],

--        MAX(gmv) AS gmv,

--        MAX(discount) AS discount,

--        MAX(delivery_fee) AS delivery_fee

--    FROM Raw_Test_Transactions

--    GROUP BY order_id
--)

--SELECT
--    (
--        SELECT COUNT_BIG(*)
--        FROM Raw_Test_Transactions
--    ) AS Raw_Test_Rows,

--    COUNT_BIG(*) AS Unique_Test_Transactions,

--    (
--        SELECT COUNT_BIG(*)
--        FROM Raw_Test_Transactions
--    ) - COUNT_BIG(*) AS Duplicate_Test_Copies,

--    SUM(
--        CASE WHEN [status] = 'DELIVERED'
--            THEN 1 ELSE 0 END
--    ) AS Delivered_Test_Orders,

--    SUM(
--        CASE WHEN [status] = 'CANCELLED'
--            THEN 1 ELSE 0 END
--    ) AS Cancelled_Test_Orders,

--    SUM(
--        CASE WHEN [status] = 'DELIVERED'
--            THEN gmv ELSE 0 END
--    ) AS Delivered_Test_GMV,

--    SUM(
--        CASE WHEN [status] = 'DELIVERED'
--            THEN discount ELSE 0 END
--    ) AS Delivered_Test_Discount,

--    SUM(
--        CASE WHEN [status] = 'DELIVERED'
--            THEN delivery_fee ELSE 0 END
--    ) AS Delivered_Test_Fees

--FROM Unique_Test_Transactions;


-- Verify that no test transactions remain in the core table
--SELECT
--    COUNT_BIG(*) AS Remaining_Test_Orders

--FROM core.fact_orders AS f

--WHERE EXISTS
--(
--    SELECT 1

--    FROM audit.raw_orders AS r

--    WHERE r.order_id = f.order_id

--      AND LOWER(
--            TRIM(
--                REPLACE(r.is_test, CHAR(13), '')
--            )
--          ) IN ('true', '1')
--);


-- ============================================================================
-- STEP 18: ORDER CLEANING RECONCILIATION VIEW
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_order_cleaning_reconciliation

--AS

--WITH Raw_Transactions AS
--(
--    SELECT
--        order_id,

--        UPPER(TRIM([status])) AS order_status,

--        CASE
--            WHEN LOWER(
--                TRIM(REPLACE(is_test, CHAR(13), ''))
--            ) IN ('true', '1')

--                THEN 1 ELSE 0
--        END AS test_flag

--    FROM audit.raw_orders
--),

--Unique_Transactions AS
--(
--    SELECT
--        order_id,

--        MAX(order_status) AS order_status,

--        MAX(test_flag) AS test_flag

--    FROM Raw_Transactions

--    GROUP BY order_id
--),

--Record_Counts AS
--(
--    SELECT
--        (
--            SELECT COUNT_BIG(*)
--            FROM Raw_Transactions
--        ) AS raw_rows,

--        (
--            SELECT COUNT_BIG(*)
--            FROM Unique_Transactions
--        ) AS deduplicated_rows,

--        (
--            SELECT COUNT_BIG(*)
--            FROM Unique_Transactions
--            WHERE test_flag = 0
--        ) AS non_test_rows,

--        (
--            SELECT COUNT_BIG(*)
--            FROM Unique_Transactions

--            WHERE test_flag = 0

--              AND order_status <> 'REFUNDED'
--        ) AS original_orders,

--        (
--            SELECT COUNT_BIG(*)
--            FROM core.fact_orders
--        ) AS core_orders
--)

--SELECT
--    v.stage_number,

--    v.cleaning_stage,

--    v.rows_before,

--    v.rows_after,

--    v.rows_before - v.rows_after
--        AS rows_removed_or_consolidated,

--    CAST(
--        100.0 * v.rows_after /
--        NULLIF(c.raw_rows, 0)
--        AS DECIMAL(10,4)
--    ) AS cumulative_retention_percentage

--FROM Record_Counts AS c

--CROSS APPLY
--(
--    VALUES

--    (
--        1,
--        'Raw Transactions',
--        c.raw_rows,
--        c.raw_rows
--    ),

--    (
--        2,
--        'Duplicate Removal',
--        c.raw_rows,
--        c.deduplicated_rows
--    ),

--    (
--        3,
--        'Test Transaction Removal',
--        c.deduplicated_rows,
--        c.non_test_rows
--    ),

--    (
--        4,
--        'Refund Consolidation',
--        c.non_test_rows,
--        c.original_orders
--    ),

--    (
--        5,
--        'Core Orders Reconciliation',
--        c.original_orders,
--        c.core_orders
--    )

--) AS v
--(
--    stage_number,
--    cleaning_stage,
--    rows_before,
--    rows_after
--);
--GO


-- Execute the reconciliation view
--SELECT *
--FROM audit.vw_order_cleaning_reconciliation
--ORDER BY stage_number;



-- ============================================================================
-- STEP 20: DATASET LEVEL RECORD RECONCILIATION
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_dataset_reconciliation

--AS

--WITH Dataset_Counts AS
--(
--    SELECT
--        'riders' AS dataset,

--        (
--            SELECT COUNT_BIG(*)
--            FROM audit.raw_riders
--        ) AS raw_rows,

--        (
--            SELECT COUNT_BIG(*)
--            FROM staging.riders
--        ) AS staging_rows,

--        (
--            SELECT COUNT_BIG(*)
--            FROM core.dim_riders
--        ) AS core_rows

--    UNION ALL

--    SELECT
--        'stores',

--        (
--            SELECT MAX(rows_before)
--            FROM audit.vw_data_quality_audit
--            WHERE dataset = 'stores'
--        ),

--        (SELECT COUNT_BIG(*) FROM staging.stores),

--        (SELECT COUNT_BIG(*) FROM core.dim_stores)

--    UNION ALL

--    SELECT
--        'customers',

--        (
--            SELECT MAX(rows_before)
--            FROM audit.vw_data_quality_audit
--            WHERE dataset = 'customers'
--        ),

--        (SELECT COUNT_BIG(*) FROM staging.customers),

--        (SELECT COUNT_BIG(*) FROM core.dim_customers)

--    UNION ALL

--    SELECT
--        'experiment_assignment',

--        (
--            SELECT MAX(rows_before)
--            FROM audit.vw_data_quality_audit
--            WHERE dataset = 'experiment_assignment'
--        ),

--        (
--            SELECT COUNT_BIG(*)
--            FROM staging.experiment_assignment
--        ),

--        (
--            SELECT COUNT_BIG(*)
--            FROM core.experiment_assignment
--        )

--    UNION ALL

--    SELECT
--        'cost_rider_by_hour',

--        (
--            SELECT MAX(rows_before)
--            FROM audit.vw_data_quality_audit
--            WHERE dataset = 'cost_rider_by_hour'
--        ),

--        (SELECT COUNT_BIG(*) FROM staging.rider_cost),

--        (SELECT COUNT_BIG(*) FROM core.dim_rider_cost)

--    UNION ALL

--    SELECT
--        'orders',

--        (SELECT COUNT_BIG(*) FROM audit.raw_orders),

--        (SELECT COUNT_BIG(*) FROM staging.orders),

--        (SELECT COUNT_BIG(*) FROM core.fact_orders)
--)

--SELECT
--    dataset,

--    raw_rows,

--    staging_rows,

--    core_rows,

--    raw_rows - core_rows
--        AS cleaning_row_difference,

--    staging_rows - core_rows
--        AS sql_transfer_difference,

--    CAST(
--        100.0 * core_rows /
--        NULLIF(raw_rows, 0)
--        AS DECIMAL(10,4)
--    ) AS retention_percentage,

--    CASE
--        WHEN dataset IN ('orders', 'riders')
--            THEN 'Raw CSV'
--        ELSE 'Colab Audit'
--    END AS raw_count_source,

--    CASE
--        WHEN raw_rows IS NULL
--          OR staging_rows <> core_rows
--            THEN 'FAIL'

--        WHEN dataset = 'orders'
--         AND raw_rows - core_rows <> 14607
--            THEN 'FAIL'

--        WHEN dataset <> 'orders'
--         AND raw_rows <> core_rows
--            THEN 'REVIEW'

--        ELSE 'PASS'
--    END AS validation_status

--FROM Dataset_Counts;
--GO


-- Execute the view
--SELECT	*
--FROM audit.vw_dataset_reconciliation
--ORDER BY dataset;


-- ============================================================================
-- STEP 21: RAW TO CORE FINANCIAL RECONCILIATION
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_financial_reconciliation

--AS

--WITH Unique_Raw_Transactions AS
--(
--    SELECT
--        order_id,

--        MAX(UPPER(TRIM([status])))
--            AS order_status,

--        MAX(CONVERT(DECIMAL(18,2), gmv))
--            AS gmv,

--        MAX(CONVERT(DECIMAL(18,2), discount))
--            AS discount,

--        MAX(CONVERT(DECIMAL(18,2), delivery_fee))
--            AS delivery_fee,

--        MAX(
--            CASE
--                WHEN LOWER(
--                    TRIM(REPLACE(is_test, CHAR(13), ''))
--                ) IN ('true', '1')

--                    THEN 1 ELSE 0
--            END
--        ) AS test_flag

--    FROM audit.raw_orders

--    GROUP BY order_id
--),

--Raw_Financials AS
--(
--    SELECT
--        SUM(
--            CASE WHEN order_status = 'DELIVERED'
--                THEN gmv ELSE 0 END
--        ) AS delivered_gmv,

--        SUM(
--            CASE WHEN order_status = 'DELIVERED'
--                THEN discount ELSE 0 END
--        ) AS total_discount,

--        SUM(
--            CASE WHEN order_status = 'DELIVERED'
--                THEN delivery_fee ELSE 0 END
--        ) AS total_delivery_fee,

--        SUM(
--            CASE WHEN order_status = 'REFUNDED'
--                THEN -gmv ELSE 0 END
--        ) AS total_refund,

--        SUM(
--            CASE
--                WHEN order_status IN
--                    ('DELIVERED', 'REFUNDED')

--                    THEN gmv ELSE 0
--            END
--        ) AS net_gmv

--    FROM Unique_Raw_Transactions

--    WHERE test_flag = 0
--),

--Core_Financials AS
--(
--    SELECT
--        SUM(gmv) AS delivered_gmv,

--        SUM(discount) AS total_discount,

--        SUM(delivery_fee) AS total_delivery_fee,

--        SUM(refund_amount) AS total_refund,

--        SUM(gmv - refund_amount) AS net_gmv

--    FROM core.fact_orders

--    WHERE [status] = 'DELIVERED'
--),

--Financial_Comparison AS
--(
--    SELECT
--        v.metric,

--        CAST(
--            v.raw_value AS DECIMAL(20,2)
--        ) AS raw_reconstructed_inr,

--        CAST(
--            v.core_value AS DECIMAL(20,2)
--        ) AS core_value_inr

--    FROM Raw_Financials AS r

--    CROSS JOIN Core_Financials AS c

--    CROSS APPLY
--    (
--        VALUES

--        (
--            'Delivered GMV',
--            r.delivered_gmv,
--            c.delivered_gmv
--        ),

--        (
--            'Total Discount',
--            r.total_discount,
--            c.total_discount
--        ),

--        (
--            'Delivery Fee',
--            r.total_delivery_fee,
--            c.total_delivery_fee
--        ),

--        (
--            'Refund Amount',
--            r.total_refund,
--            c.total_refund
--        ),

--        (
--            'Net GMV',
--            r.net_gmv,
--            c.net_gmv
--        )

--    ) AS v(metric, raw_value, core_value)
--)

--SELECT
--    metric,

--    raw_reconstructed_inr,

--    core_value_inr,

--    raw_reconstructed_inr - core_value_inr
--        AS difference_inr,

--    CASE
--        WHEN raw_reconstructed_inr = core_value_inr
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS validation_status

--FROM Financial_Comparison;
--GO


-- Execute the view
--SELECT
--    *

--FROM audit.vw_financial_reconciliation

--ORDER BY metric;


-- ============================================================================
-- STEP 22: FINANCIAL IMPACT OF DUPLICATE RECORDS
-- ============================================================================

--WITH Duplicate_Impact AS
--(
--    SELECT
--        order_id,

--        COUNT_BIG(*) AS Copies,

--        MAX(CONVERT(DECIMAL(18,2), gmv))
--            AS GMV,

--        MAX(CONVERT(DECIMAL(18,2), discount))
--            AS Discount,

--        MAX(CONVERT(DECIMAL(18,2), delivery_fee))
--            AS Delivery_Fee

--    FROM audit.raw_orders

--    WHERE UPPER(TRIM([status])) = 'DELIVERED'

--      AND LOWER(
--            TRIM(REPLACE(is_test, CHAR(13), ''))
--          ) IN ('false', '0')

--    GROUP BY order_id

--    HAVING COUNT_BIG(*) > 1
--)

--SELECT
--    SUM(Copies - 1)
--        AS Duplicate_Delivered_Non_Test_Rows,

--    SUM((Copies - 1) * GMV)
--        AS GMV_Overstatement_INR,

--    SUM((Copies - 1) * Discount)
--        AS Discount_Overstatement_INR,

--    SUM((Copies - 1) * Delivery_Fee)
--        AS Delivery_Fee_Overstatement_INR

--FROM Duplicate_Impact;


-- ============================================================================
-- STEP 23: REFERENTIAL INTEGRITY MONITORING
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_referential_integrity

--AS

--WITH Integrity_Checks AS
--(
--    SELECT
--        'Orders to Customers' AS relationship_name,

--        COUNT_BIG(*) AS invalid_records

--    FROM core.fact_orders AS o

--    LEFT JOIN core.dim_customers AS c
--        ON o.customer_id = c.customer_id

--    WHERE c.customer_id IS NULL

--    UNION ALL

--    SELECT
--        'Orders to Stores',

--        COUNT_BIG(*)

--    FROM core.fact_orders AS o

--    LEFT JOIN core.dim_stores AS s
--        ON o.store_id = s.store_id

--    WHERE s.store_id IS NULL

--    UNION ALL

--    SELECT
--        'Orders to Riders',

--        COUNT_BIG(*)

--    FROM core.fact_orders AS o

--    LEFT JOIN core.dim_riders AS r
--        ON o.rider_id = r.rider_id

--    WHERE o.rider_id IS NOT NULL

--      AND r.rider_id IS NULL

--    UNION ALL

--    SELECT
--        'Orders to Date Dimension',

--        COUNT_BIG(*)

--    FROM core.fact_orders AS o

--    LEFT JOIN core.dim_date AS d
--        ON o.order_date = d.calendar_date

--    WHERE d.calendar_date IS NULL

--    UNION ALL

--    SELECT
--        'Orders to Rider Cost',

--        COUNT_BIG(*)

--    FROM core.fact_orders AS o

--    LEFT JOIN core.dim_rider_cost AS rc
--        ON o.[hour] = rc.[hour]

--    WHERE rc.[hour] IS NULL

--    UNION ALL

--    SELECT
--        'Orders to Experiment Assignment',

--        COUNT_BIG(*)

--    FROM core.fact_orders AS o

--    LEFT JOIN core.experiment_assignment AS e
--        ON o.customer_id = e.customer_id

--    WHERE e.customer_id IS NULL

--    UNION ALL

--    SELECT
--        'Experiment Assignment to Customers',

--        COUNT_BIG(*)

--    FROM core.experiment_assignment AS e

--    LEFT JOIN core.dim_customers AS c
--        ON e.customer_id = c.customer_id

--    WHERE c.customer_id IS NULL

--    UNION ALL

--    SELECT
--        'Customers to Experiment Assignment',

--        COUNT_BIG(*)

--    FROM core.dim_customers AS c

--    LEFT JOIN core.experiment_assignment AS e
--        ON c.customer_id = e.customer_id

--    WHERE e.customer_id IS NULL

--    UNION ALL

--    SELECT
--        'Refunds to Original Orders',

--        COUNT_BIG(*)

--    FROM core.fact_refunds AS f

--    LEFT JOIN core.fact_orders AS o
--        ON f.original_order_id = o.order_id

--    WHERE o.order_id IS NULL

--    UNION ALL

--    SELECT
--        'Refunded Orders to Refunds',

--        COUNT_BIG(*)

--    FROM core.fact_orders AS o

--    WHERE o.is_refunded = 1

--      AND NOT EXISTS
--      (
--          SELECT 1

--          FROM core.fact_refunds AS f

--          WHERE f.original_order_id = o.order_id
--      )
--)

--SELECT
--    relationship_name,

--    invalid_records,

--    CASE
--        WHEN invalid_records = 0
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS validation_status

--FROM Integrity_Checks;
--GO


-- Execute the view
--SELECT
--    *

--FROM audit.vw_referential_integrity

--ORDER BY relationship_name;



-- ============================================================================
-- STEP 24: AUTOMATED QUALITY CONTROL VIEW
-- ============================================================================

--CREATE OR ALTER VIEW audit.vw_quality_control

--AS

--WITH Quality_Checks AS
--(
--    SELECT
--        'Raw Orders' AS quality_check,

--        CAST(340249 AS BIGINT) AS expected_value,

--        COUNT_BIG(*) AS actual_value

--    FROM audit.raw_orders

--    UNION ALL

--    SELECT
--        'Duplicate Rows Removed',

--        3702,

--        COUNT_BIG(*) - COUNT_BIG(DISTINCT order_id)

--    FROM audit.raw_orders

--    UNION ALL

--    SELECT
--        'Raw UTC Timestamps',

--        102224,

--        COUNT_BIG(*)

--    FROM audit.raw_orders

--    WHERE RIGHT(UPPER(TRIM(created_at)), 1) = 'Z'

--    UNION ALL

--    SELECT
--        'Unique Test Transactions',

--        900,

--        COUNT_BIG(DISTINCT order_id)

--    FROM audit.raw_orders

--    WHERE LOWER(
--        TRIM(REPLACE(is_test, CHAR(13), ''))
--    ) IN ('true', '1')

--    UNION ALL

--    SELECT
--        'Core Orders',

--        325642,

--        COUNT_BIG(*)

--    FROM core.fact_orders

--    UNION ALL

--    SELECT
--        'Delivered Orders',

--        316981,

--        COUNT_BIG(*)

--    FROM core.fact_orders

--    WHERE [status] = 'DELIVERED'

--    UNION ALL

--    SELECT
--        'Cancelled Orders',

--        8661,

--        COUNT_BIG(*)

--    FROM core.fact_orders

--    WHERE [status] = 'CANCELLED'

--    UNION ALL

--    SELECT
--        'Refund Transactions',

--        10005,

--        COUNT_BIG(*)

--    FROM core.fact_refunds

--    UNION ALL

--    SELECT
--        'Duplicate Core Order IDs',

--        0,

--        COUNT_BIG(*) - COUNT_BIG(DISTINCT order_id)

--    FROM core.fact_orders

--    UNION ALL

--    SELECT
--        'Customers',

--        42000,

--        COUNT_BIG(*)

--    FROM core.dim_customers

--    UNION ALL

--    SELECT
--        'Experiment Participants',

--        42000,

--        COUNT_BIG(*)

--    FROM core.experiment_assignment

--    UNION ALL

--    SELECT
--        'Night Enabled Stores',

--        16,

--        COUNT_BIG(*)

--    FROM core.dim_stores

--    WHERE night_enabled = 1

--    UNION ALL

--    SELECT
--        'Calendar Days',

--        112,

--        COUNT_BIG(*)

--    FROM core.dim_date

--    UNION ALL

--    SELECT
--        'Post Launch Calendar Days',

--        56,

--        COUNT_BIG(*)

--    FROM core.dim_date

--    WHERE is_post_launch = 1

--    UNION ALL

--    SELECT
--        'Eligible Store Nights',

--        896,

--        COUNT_BIG(*)

--    FROM core.dim_stores AS s

--    CROSS JOIN core.dim_date AS d

--    WHERE s.night_enabled = 1

--      AND d.is_post_launch = 1

--    UNION ALL

--    SELECT
--        'Referential Integrity Failures',

--        0,

--        COUNT_BIG(*)

--    FROM audit.vw_referential_integrity

--    WHERE validation_status = 'FAIL'

--    UNION ALL

--    SELECT
--        'Financial Reconciliation Failures',

--        0,

--        COUNT_BIG(*)

--    FROM audit.vw_financial_reconciliation

--    WHERE validation_status = 'FAIL'

--    UNION ALL

--    SELECT
--        'Data Quality Audit Records',

--        143,

--        COUNT_BIG(*)

--    FROM audit.vw_data_quality_audit

--    UNION ALL

--    SELECT
--        'Unresolved Audit Failures',

--        0,

--        COUNT_BIG(*)

--    FROM audit.vw_data_quality_audit

--    WHERE audit_status = 'FAIL'
--)

--SELECT
--    quality_check,

--    expected_value,

--    actual_value,

--    actual_value - expected_value
--        AS difference,

--    CASE
--        WHEN actual_value = expected_value
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS validation_status

--FROM Quality_Checks;
--GO


-- Execute the quality control view.
--SELECT
--    *

--FROM audit.vw_quality_control

--ORDER BY
--    CASE
--        WHEN validation_status = 'FAIL'
--            THEN 1
--        ELSE 2
--    END,

--    quality_check;



-- ============================================================================
-- STEP 25: FINAL DATA QUALITY SCORECARD
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_SQL_Validation_Checks,

--    SUM(
--        CASE WHEN validation_status = 'PASS'
--            THEN 1 ELSE 0 END
--    ) AS Passed_SQL_Checks,

--    SUM(
--        CASE WHEN validation_status = 'FAIL'
--            THEN 1 ELSE 0 END
--    ) AS Failed_SQL_Checks,

--    CAST(
--        100.0 *
--        SUM(
--            CASE WHEN validation_status = 'PASS'
--                THEN 1 ELSE 0 END
--        ) / COUNT_BIG(*)

--        AS DECIMAL(10,2)
--    ) AS SQL_Validation_Pass_Percentage,

--    (
--        SELECT COUNT_BIG(*)
--        FROM audit.vw_data_quality_audit
--    ) AS Historical_Quality_Checks,

--    (
--        SELECT COUNT_BIG(*)
--        FROM audit.vw_data_quality_audit
--        WHERE audit_status = 'REVIEW'
--    ) AS Business_Exceptions_For_Review,

--    (
--        SELECT COUNT_BIG(*)
--        FROM audit.vw_financial_reconciliation
--        WHERE validation_status = 'FAIL'
--    ) AS Financial_Failures,

--    (
--        SELECT SUM(invalid_records)
--        FROM audit.vw_referential_integrity
--    ) AS Referential_Integrity_Issues,

--    CASE
--        WHEN SUM(
--                CASE WHEN validation_status = 'FAIL'
--                    THEN 1 ELSE 0 END
--             ) > 0

--            THEN 'VALIDATION FAILED'

--        WHEN EXISTS
--        (
--            SELECT 1
--            FROM audit.vw_data_quality_audit
--            WHERE audit_status = 'REVIEW'
--        )

--            THEN 'READY WITH DOCUMENTED EXCEPTIONS'

--        ELSE 'READY FOR ANALYSIS'

--    END AS Analytical_Readiness

--FROM audit.vw_quality_control;


-- ============================================================================
-- STEP 26: AUDIT SCHEMA OBJECT INVENTORY
-- ============================================================================

--SELECT
--    s.name AS Schema_Name,

--    o.name AS Object_Name,

--    o.type_desc AS Object_Type,

--    o.create_date AS Created_At

--FROM sys.objects AS o

--INNER JOIN sys.schemas AS s
--    ON o.schema_id = s.schema_id

--WHERE s.name = 'audit'

--  AND o.[type] IN ('U', 'V')

--ORDER BY
--    o.type_desc,
--    o.name;




