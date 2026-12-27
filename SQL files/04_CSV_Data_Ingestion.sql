USE Zippto_Night_Owl;
GO

--SELECT 'Customers' AS Table_Name,
--       COUNT_BIG(*) AS Total_Rows
--FROM staging.customers

--UNION ALL
--SELECT 'Experiment Assignment',
--       COUNT_BIG(*)
--FROM staging.experiment_assignment

--UNION ALL
--SELECT 'Orders',
--       COUNT_BIG(*)
--FROM staging.orders

--UNION ALL
--SELECT 'Refund Links',
--       COUNT_BIG(*)
--FROM staging.refund_links

--UNION ALL
--SELECT 'Rider Cost',
--       COUNT_BIG(*)
--FROM staging.rider_cost

--UNION ALL
--SELECT 'Riders',
--       COUNT_BIG(*)
--FROM staging.riders

--UNION ALL
--SELECT 'Stores',
--       COUNT_BIG(*)
--FROM staging.stores;
--GO


------------------------------------------------------------
-- 01. IMPORT RIDERS DATASET
------------------------------------------------------------

--USE Zippto_Night_Owl;
--GO

--SET XACT_ABORT ON;

--BEGIN TRY
--    BEGIN TRANSACTION;

--    IF EXISTS (SELECT 1 FROM staging.riders)
--        THROW 50010, 'Riders table already contains data.', 1;
--    BULK INSERT staging.riders
--    FROM 'A:\Zippto\Cleaned_Data\dim_riders.csv'

--    WITH
--    (
--        FORMAT = 'CSV',
--        FIRSTROW = 2,
--        FIELDQUOTE = '"',
--        FIELDTERMINATOR = ',',
--        ROWTERMINATOR = '0x0d0a',
--        CODEPAGE = '65001',
--        KEEPNULLS,
--        TABLOCK
--    );
--    IF (SELECT COUNT_BIG(*) FROM staging.riders) <> 240
--        THROW 50011, 'Rider row count validation failed.', 1;
--    COMMIT TRANSACTION;
--    PRINT 'PASS: 240 rider records imported successfully.';
--END TRY

--BEGIN CATCH
--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;
--    THROW;
--END CATCH;
--GO

--SELECT TOP (10) *
--FROM staging.riders
--ORDER BY rider_id;
--GO

--SELECT
--    rider_city,
--    COUNT(*) AS Total_Riders,
--    COUNT(DISTINCT rider_id) AS Unique_Riders
--FROM staging.riders
--GROUP BY rider_city
--ORDER BY rider_city;
--GO


/*==========================================================
 IMPORT REMAINING CLEANED DATASETS
==========================================================*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--SET XACT_ABORT ON;

--DECLARE @BasePath NVARCHAR(500) =
--    N'A:\Zippto\Cleaned_Data\';

--DECLARE @ImportList TABLE
--(
--    Import_ID INT PRIMARY KEY,
--    Table_Name SYSNAME,
--    File_Name NVARCHAR(255),
--    Expected_Rows BIGINT
--);

--INSERT INTO @ImportList
--(
--    Import_ID,
--    Table_Name,
--    File_Name,
--    Expected_Rows
--)

--VALUES
--(
--    1,
--    'stores',
--    'stores_cleaned.csv',
--    28
--),
--(
--    2,
--    'customers',
--    'customers_cleaned.csv',
--    42000
--),
--(
--    3,
--    'experiment_assignment',
--    'experiment_assignment_cleaned.csv',
--    42000
--),
--(
--    4,
--    'rider_cost',
--    'cost_rider_by_hour_cleaned.csv',
--    24
--),
--(
--    5,
--    'refund_links',
--    'orders_refund_links.csv',
--    10005
--),
--(
--    6,
--    'orders',
--    'orders_cleaned.csv',
--    325642
--);

--DECLARE @CurrentID INT = 1;
--DECLARE @TableName SYSNAME;
--DECLARE @FileName NVARCHAR(255);
--DECLARE @ExpectedRows BIGINT;
--DECLARE @ActualRows BIGINT;
--DECLARE @SQL NVARCHAR(MAX);
--DECLARE @FullPath NVARCHAR(1000);
--DECLARE @ErrorMessage NVARCHAR(2048);
--WHILE @CurrentID <= 6

--BEGIN
--    SELECT
--        @TableName = Table_Name,
--        @FileName = File_Name,
--        @ExpectedRows = Expected_Rows
--    FROM @ImportList
--    WHERE Import_ID = @CurrentID;

--    SET @FullPath = @BasePath + @FileName;
--    SET @SQL =
--        N'SELECT @Rows = COUNT_BIG(*) FROM staging.'
--        + QUOTENAME(@TableName);

--    EXEC sys.sp_executesql
--        @SQL,
--        N'@Rows BIGINT OUTPUT',
--        @Rows = @ActualRows OUTPUT;

--    -- Skip existing imports with expected row counts

--    IF @ActualRows = @ExpectedRows
--    BEGIN
--        PRINT CONCAT(
--            'SKIPPED: staging.',
--            @TableName,
--            ' already contains ',
--            @ActualRows,
--            ' records.'
--        );
--        SET @CurrentID = @CurrentID + 1;
--        CONTINUE;
--    END;

--    -- Stop if an existing table has unexpected data

--    IF @ActualRows <> 0
--    BEGIN
--        SET @ErrorMessage = CONCAT(
--            'Unexpected existing records in staging.',
--            @TableName,
--            '. Verify before reimporting.'
--        );
--        THROW 50020, @ErrorMessage, 1;
--    END;

--    BEGIN TRY
--        BEGIN TRANSACTION;
--        PRINT CONCAT(
--            'Importing staging.',
--            @TableName
--        );

--        SET @SQL =
--            N'BULK INSERT staging.'
--            + QUOTENAME(@TableName)
--            + N' FROM '''
--            + REPLACE(@FullPath, '''', '''''')
--            + N'''
--            WITH
--            (
--                FORMAT = ''CSV'',
--                FIRSTROW = 2,
--                FIELDQUOTE = ''"'',
--                FIELDTERMINATOR = '','',
--                ROWTERMINATOR = ''0x0a'',
--                CODEPAGE = ''65001'',
--                KEEPNULLS,
--                TABLOCK
--            );';
--        EXEC sys.sp_executesql @SQL;

--        -- Validate imported row count

--        SET @SQL =
--            N'SELECT @Rows = COUNT_BIG(*) FROM staging.'
--            + QUOTENAME(@TableName);
--        EXEC sys.sp_executesql
--            @SQL,
--            N'@Rows BIGINT OUTPUT',
--            @Rows = @ActualRows OUTPUT;
--        IF @ActualRows <> @ExpectedRows

--        BEGIN
--            SET @ErrorMessage = CONCAT(
--                'Row count mismatch in staging.',
--                @TableName,
--                '. Expected: ',
--                @ExpectedRows,
--                ', Actual: ',
--                @ActualRows
--            );
--            THROW 50021, @ErrorMessage, 1;
--        END;
--        COMMIT TRANSACTION;

--        PRINT CONCAT(
--            'PASS: staging.',
--            @TableName,
--            ' imported successfully. Rows: ',
--            @ActualRows
--        );
--    END TRY

--    BEGIN CATCH
--        IF @@TRANCOUNT > 0
--            ROLLBACK TRANSACTION;
--        THROW;
--    END CATCH;
--    SET @CurrentID = @CurrentID + 1;
--END;
--GO

------------------------------------------------------------
-- CSV IMPORT VALIDATION
------------------------------------------------------------

--;WITH ImportValidation AS
--(
--    SELECT
--        'Customers' AS Dataset,
--        42000 AS Expected_Rows,
--        COUNT_BIG(*) AS Imported_Rows
--    FROM staging.customers

--    UNION ALL
--    SELECT
--        'Riders',
--        240,
--        COUNT_BIG(*)
--    FROM staging.riders

--    UNION ALL
--    SELECT
--        'Stores',
--        28,
--        COUNT_BIG(*)
--    FROM staging.stores

--    UNION ALL
--    SELECT
--        'Experiment Assignment',
--        42000,
--        COUNT_BIG(*)
--    FROM staging.experiment_assignment

--    UNION ALL
--    SELECT
--        'Rider Cost',
--        24,
--        COUNT_BIG(*)
--    FROM staging.rider_cost

--    UNION ALL
--    SELECT
--        'Orders',
--        325642,
--        COUNT_BIG(*)
--    FROM staging.orders

--    UNION ALL
--    SELECT
--        'Refund Links',
--        10005,
--        COUNT_BIG(*)
--    FROM staging.refund_links
--)

--SELECT
--    Dataset,
--    Expected_Rows,
--    Imported_Rows,
--    Expected_Rows - Imported_Rows
--        AS Difference,
--    CASE
--        WHEN Expected_Rows = Imported_Rows
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status
--FROM ImportValidation
--ORDER BY Imported_Rows DESC;
--GO


--SELECT TOP (10)
--    order_id,
--    customer_id,
--    store_id,
--    rider_id,
--    order_city,
--    created_at_ist,
--    order_date,
--    [hour],
--    hour_band,
--    [status],
--    is_delivered,
--    gmv,
--    discount,
--    delivery_fee,
--    refund_amount,
--    experiment_group,
--    is_treatment,
--    is_gmv_outlier,
--    is_delivery_outlier
--FROM staging.orders
--ORDER BY order_id;
--GO

--SELECT
--    [status],
--    COUNT_BIG(*) AS Total_Orders,
--    COUNT(DISTINCT order_id)
--        AS Unique_Order_IDs
--FROM staging.orders
--GROUP BY [status]
--ORDER BY Total_Orders DESC;
--GO


;WITH FinancialData AS
(
    SELECT

        order_id,

        [status],

        TRY_CONVERT(
            DECIMAL(18,2),
            NULLIF(TRIM(delivered_gmv), '')
        ) AS delivered_gmv,

        TRY_CONVERT(
            DECIMAL(18,2),
            NULLIF(TRIM(delivered_discount), '')
        ) AS delivered_discount,

        TRY_CONVERT(
            DECIMAL(18,2),
            NULLIF(TRIM(delivered_delivery_fee), '')
        ) AS delivered_delivery_fee,

        TRY_CONVERT(
            DECIMAL(18,2),
            NULLIF(TRIM(refund_amount), '')
        ) AS refund_amount,

        TRY_CONVERT(
            DECIMAL(18,2),
            NULLIF(TRIM(gmv_after_refund), '')
        ) AS gmv_after_refund

    FROM staging.orders
)

SELECT

    COUNT_BIG(*) AS Total_Orders,

    COUNT(DISTINCT order_id)
        AS Unique_Orders,

    SUM(delivered_gmv)
        AS Total_Delivered_GMV,

    SUM(delivered_discount)
        AS Total_Discount,

    SUM(delivered_delivery_fee)
        AS Total_Delivery_Fee,

    SUM(refund_amount)
        AS Total_Refund,

    SUM(gmv_after_refund)
        AS Net_GMV,

    SUM(

        CASE

            WHEN delivered_gmv IS NULL
              OR delivered_discount IS NULL
              OR delivered_delivery_fee IS NULL
              OR refund_amount IS NULL
              OR gmv_after_refund IS NULL

            THEN 1

            ELSE 0

        END

    ) AS Invalid_Financial_Rows

FROM FinancialData;
GO