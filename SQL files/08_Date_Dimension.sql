/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Date Dimension and Calendar Intelligence
 SCRIPT        : 08_Date_Dimension.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 OBJECTIVE
 -------------------------------------------------------------------------------
 Create a continuous calendar dimension supporting business analysis,
 experiment evaluation, operational cost allocation, demand forecasting
 and Power BI reporting.

 OBSERVATION PARAMETERS
 -------------------------------------------------------------------------------
 Observation Start : 2026-08-03
 Observation End   : 2026-11-22
 Launch Date       : 2026-09-28
 Observation Days  : 112
 Observation Weeks : 16
 Experiment Weeks  : 8

 CALENDAR CONVENTIONS
 -------------------------------------------------------------------------------
 - Monday is the first day of the week.
 - Sunday is the final day of the week.
 - Saturday and Sunday are classified as weekends.
 - Launch date is included in the post-launch period.
 - Experiment week numbering begins at one.
 - Calendar dates are generated independently of order activity.
 - All order dates represent IST.

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--SET XACT_ABORT ON;
--GO

-- ============================================================================
-- STEP 1: OBSERVATION BOUNDARY VALIDATION
-- ============================================================================

--SELECT
--    MIN(order_date) AS Observation_Start,

--    MAX(order_date) AS Observation_End,

--    COUNT(DISTINCT order_date) AS Active_Days,

--    DATEDIFF(
--        DAY,
--        MIN(order_date),
--        MAX(order_date)
--    ) + 1 AS Calendar_Days,

--    (
--        DATEDIFF(
--            DAY,
--            MIN(order_date),
--            MAX(order_date)
--        ) + 1
--    ) / 7 AS Observation_Weeks,

--    COUNT(
--        DISTINCT CASE
--            WHEN order_date < '20260928'
--                THEN order_date
--        END
--    ) AS Pre_Launch_Days,

--    COUNT(
--        DISTINCT CASE
--            WHEN order_date >= '20260928'
--                THEN order_date
--        END
--    ) AS Post_Launch_Days,

--    SUM(
--        CASE
--            WHEN order_date < '20260803'
--              OR order_date > '20261122'
--                THEN 1 ELSE 0
--        END
--    ) AS Orders_Outside_Observation

--FROM core.fact_orders;


-- ============================================================================
-- STEP 2: CREATE DATE DIMENSION
-- ============================================================================

--IF OBJECT_ID('core.dim_date', 'U') IS NULL
--BEGIN

--    CREATE TABLE core.dim_date
--    (
--        -----------------------------------------------------------
--        -- 01. Date identifiers
--        -----------------------------------------------------------

--        date_key INT NOT NULL,

--        calendar_date DATE NOT NULL,

--        -----------------------------------------------------------
--        -- 02. Year and quarter attributes
--        -----------------------------------------------------------

--        calendar_year SMALLINT NOT NULL,

--        calendar_quarter TINYINT NOT NULL,

--        quarter_label VARCHAR(10) NOT NULL,

--        -----------------------------------------------------------
--        -- 03. Month attributes
--        -----------------------------------------------------------

--        month_number TINYINT NOT NULL,

--        month_name VARCHAR(15) NOT NULL,

--        month_short_name CHAR(3) NOT NULL,

--        year_month CHAR(7) NOT NULL,

--        year_month_sort INT NOT NULL,

--        -----------------------------------------------------------
--        -- 04. Day attributes
--        -----------------------------------------------------------

--        day_of_month TINYINT NOT NULL,

--        day_of_week TINYINT NOT NULL,

--        day_name VARCHAR(10) NOT NULL,

--        day_short_name CHAR(3) NOT NULL,

--        is_weekend BIT NOT NULL,

--        day_type VARCHAR(10) NOT NULL,

--        -----------------------------------------------------------
--        -- 05. Weekly attributes
--        -----------------------------------------------------------

--        week_start_date DATE NOT NULL,

--        week_end_date DATE NOT NULL,

--        observation_week TINYINT NOT NULL,

--        observation_week_label VARCHAR(10) NOT NULL,

--        -----------------------------------------------------------
--        -- 06. Experiment attributes
--        -----------------------------------------------------------

--        experiment_week TINYINT NULL,

--        experiment_week_label VARCHAR(15) NULL,

--        launch_period VARCHAR(15) NOT NULL,

--        is_post_launch BIT NOT NULL,

--        days_since_launch INT NOT NULL,

--        -----------------------------------------------------------
--        -- 07. Primary and unique keys
--        -----------------------------------------------------------

--        CONSTRAINT PK_dim_date
--            PRIMARY KEY CLUSTERED (calendar_date),

--        CONSTRAINT UQ_dim_date_key
--            UNIQUE (date_key),

--        -----------------------------------------------------------
--        -- 08. Calendar validation
--        -----------------------------------------------------------

--        CONSTRAINT CK_dim_date_key
--            CHECK
--            (
--                date_key =
--                    CONVERT(
--                        INT,
--                        CONVERT(CHAR(8), calendar_date, 112)
--                    )
--            ),

--        CONSTRAINT CK_dim_date_month
--            CHECK (month_number BETWEEN 1 AND 12),

--        CONSTRAINT CK_dim_date_quarter
--            CHECK (calendar_quarter BETWEEN 1 AND 4),

--        CONSTRAINT CK_dim_date_weekday
--            CHECK (day_of_week BETWEEN 1 AND 7),

--        CONSTRAINT CK_dim_date_day
--            CHECK (day_of_month BETWEEN 1 AND 31),

--        -----------------------------------------------------------
--        -- 09. Weekend consistency
--        -----------------------------------------------------------

--        CONSTRAINT CK_dim_date_weekend
--            CHECK
--            (
--                (
--                    day_of_week IN (6, 7)
--                    AND is_weekend = 1
--                    AND day_type = 'Weekend'
--                )
--                OR
--                (
--                    day_of_week BETWEEN 1 AND 5
--                    AND is_weekend = 0
--                    AND day_type = 'Weekday'
--                )
--            ),

--        -----------------------------------------------------------
--        -- 10. Week consistency
--        -----------------------------------------------------------

--        CONSTRAINT CK_dim_date_week_range
--            CHECK
--            (
--                calendar_date BETWEEN
--                    week_start_date AND week_end_date

--                AND DATEDIFF(
--                    DAY,
--                    week_start_date,
--                    week_end_date
--                ) = 6
--            ),

--        CONSTRAINT CK_dim_date_observation_week
--            CHECK (observation_week BETWEEN 1 AND 16),

--        -----------------------------------------------------------
--        -- 11. Experiment consistency
--        -----------------------------------------------------------

--        CONSTRAINT CK_dim_date_experiment
--            CHECK
--            (
--                (
--                    calendar_date < '20260928'
--                    AND is_post_launch = 0
--                    AND launch_period = 'Pre-Launch'
--                    AND experiment_week IS NULL
--                    AND experiment_week_label IS NULL
--                )
--                OR
--                (
--                    calendar_date >= '20260928'
--                    AND is_post_launch = 1
--                    AND launch_period = 'Post-Launch'
--                    AND experiment_week IS NOT NULL
--                    AND experiment_week BETWEEN 1 AND 8
--                    AND experiment_week_label IS NOT NULL
--                )
--            ),

--        CONSTRAINT CK_dim_date_launch_days
--            CHECK
--            (
--                days_since_launch =
--                    DATEDIFF(
--                        DAY,
--                        '20260928',
--                        calendar_date
--                    )
--            )
--    );

--    PRINT 'core.dim_date created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'core.dim_date already exists.';

--END;
--GO


-- ============================================================================
-- STEP 3: GENERATE CONTINUOUS CALENDAR
-- ============================================================================

--DECLARE @ObservationStart DATE = '20260803';

--DECLARE @ObservationEnd DATE = '20261122';

--DECLARE @LaunchDate DATE = '20260928';

--;WITH Calendar_CTE AS
--(
--    SELECT
--        @ObservationStart AS Calendar_Date

--    UNION ALL

--    SELECT
--        DATEADD(DAY, 1, Calendar_Date)

--    FROM Calendar_CTE

--    WHERE Calendar_Date < @ObservationEnd
--)

--SELECT
--    Calendar_Date,

--    DATEDIFF(
--        DAY,
--        @ObservationStart,
--        Calendar_Date
--    ) + 1 AS Observation_Day,

--    DATEDIFF(
--        DAY,
--        @ObservationStart,
--        Calendar_Date
--    ) / 7 + 1 AS Observation_Week,

--    CASE
--        WHEN Calendar_Date >= @LaunchDate
--            THEN DATEDIFF(
--                DAY,
--                @LaunchDate,
--                Calendar_Date
--            ) / 7 + 1
--        ELSE NULL
--    END AS Experiment_Week,

--    CASE
--        WHEN Calendar_Date >= @LaunchDate
--            THEN 'Post-Launch'
--        ELSE 'Pre-Launch'
--    END AS Launch_Period

--FROM Calendar_CTE

--ORDER BY Calendar_Date

--OPTION (MAXRECURSION 200);
--GO


-- ============================================================================
-- STEP 4: POPULATE DATE DIMENSION
-- ============================================================================

--DECLARE @ObservationStart DATE = '20260803';

--DECLARE @ObservationEnd DATE = '20261122';

--DECLARE @LaunchDate DATE = '20260928';

--DECLARE @MondayReference DATE = '19000101';

--BEGIN TRY

--    BEGIN TRANSACTION;

--    IF NOT EXISTS
--    (
--        SELECT 1
--        FROM core.dim_date
--    )
--    BEGIN

--        ;WITH Calendar_CTE AS
--        (
--            SELECT
--                @ObservationStart AS Calendar_Date

--            UNION ALL

--            SELECT
--                DATEADD(DAY, 1, Calendar_Date)

--            FROM Calendar_CTE

--            WHERE Calendar_Date < @ObservationEnd
--        ),

--        Calendar_Base AS
--        (
--            SELECT
--                Calendar_Date,

--                DATEDIFF(
--                    DAY,
--                    @MondayReference,
--                    Calendar_Date
--                ) % 7 + 1 AS Weekday_Number,

--                DATEDIFF(
--                    DAY,
--                    @ObservationStart,
--                    Calendar_Date
--                ) / 7 + 1 AS Observation_Week_Number,

--                CASE
--                    WHEN Calendar_Date >= @LaunchDate
--                        THEN DATEDIFF(
--                            DAY,
--                            @LaunchDate,
--                            Calendar_Date
--                        ) / 7 + 1
--                    ELSE NULL
--                END AS Experiment_Week_Number

--            FROM Calendar_CTE
--        ),

--        Calendar_Attributes AS
--        (
--            SELECT
--                *,

--                CHOOSE(
--                    MONTH(Calendar_Date),
--                    'January',
--                    'February',
--                    'March',
--                    'April',
--                    'May',
--                    'June',
--                    'July',
--                    'August',
--                    'September',
--                    'October',
--                    'November',
--                    'December'
--                ) AS Month_Name_Value,

--                CHOOSE(
--                    Weekday_Number,
--                    'Monday',
--                    'Tuesday',
--                    'Wednesday',
--                    'Thursday',
--                    'Friday',
--                    'Saturday',
--                    'Sunday'
--                ) AS Day_Name_Value

--            FROM Calendar_Base
--        )

--        INSERT INTO core.dim_date
--        (
--            date_key,
--            calendar_date,
--            calendar_year,
--            calendar_quarter,
--            quarter_label,
--            month_number,
--            month_name,
--            month_short_name,
--            year_month,
--            year_month_sort,
--            day_of_month,
--            day_of_week,
--            day_name,
--            day_short_name,
--            is_weekend,
--            day_type,
--            week_start_date,
--            week_end_date,
--            observation_week,
--            observation_week_label,
--            experiment_week,
--            experiment_week_label,
--            launch_period,
--            is_post_launch,
--            days_since_launch
--        )

--        SELECT

--            -------------------------------------------------------
--            -- Date identifiers
--            -------------------------------------------------------

--            CONVERT(
--                INT,
--                CONVERT(CHAR(8), Calendar_Date, 112)
--            ),

--            Calendar_Date,

--            -------------------------------------------------------
--            -- Year and quarter
--            -------------------------------------------------------

--            YEAR(Calendar_Date),

--            DATEPART(QUARTER, Calendar_Date),

--            CONCAT(
--                'Q',
--                DATEPART(QUARTER, Calendar_Date)
--            ),

--            -------------------------------------------------------
--            -- Month attributes
--            -------------------------------------------------------

--            MONTH(Calendar_Date),

--            Month_Name_Value,

--            LEFT(Month_Name_Value, 3),

--            CONVERT(CHAR(7), Calendar_Date, 120),

--            YEAR(Calendar_Date) * 100
--                + MONTH(Calendar_Date),

--            -------------------------------------------------------
--            -- Day attributes
--            -------------------------------------------------------

--            DAY(Calendar_Date),

--            Weekday_Number,

--            Day_Name_Value,

--            LEFT(Day_Name_Value, 3),

--            CASE
--                WHEN Weekday_Number IN (6, 7)
--                    THEN 1
--                ELSE 0
--            END,

--            CASE
--                WHEN Weekday_Number IN (6, 7)
--                    THEN 'Weekend'
--                ELSE 'Weekday'
--            END,

--            -------------------------------------------------------
--            -- Week attributes
--            -------------------------------------------------------

--            DATEADD(
--                DAY,
--                1 - Weekday_Number,
--                Calendar_Date
--            ),

--            DATEADD(
--                DAY,
--                7 - Weekday_Number,
--                Calendar_Date
--            ),

--            Observation_Week_Number,

--            CONCAT(
--                'Week ',
--                RIGHT(
--                    '0' + CAST(
--                        Observation_Week_Number AS VARCHAR(2)
--                    ),
--                    2
--                )
--            ),

--            -------------------------------------------------------
--            -- Experiment attributes
--            -------------------------------------------------------

--            Experiment_Week_Number,

--            CASE
--                WHEN Experiment_Week_Number IS NOT NULL
--                    THEN CONCAT(
--                        'Week ',
--                        RIGHT(
--                            '0' + CAST(
--                                Experiment_Week_Number
--                                AS VARCHAR(2)
--                            ),
--                            2
--                        )
--                    )
--                ELSE NULL
--            END,

--            CASE
--                WHEN Calendar_Date >= @LaunchDate
--                    THEN 'Post-Launch'
--                ELSE 'Pre-Launch'
--            END,

--            CASE
--                WHEN Calendar_Date >= @LaunchDate
--                    THEN 1
--                ELSE 0
--            END,

--            DATEDIFF(
--                DAY,
--                @LaunchDate,
--                Calendar_Date
--            )

--        FROM Calendar_Attributes

--        OPTION (MAXRECURSION 200);

--        PRINT 'Calendar records inserted successfully.';

--    END;

--    ---------------------------------------------------------------
--    -- Validate calendar record count
--    ---------------------------------------------------------------

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.dim_date
--    ) <> 112
--    BEGIN
--        THROW 53001, 'Calendar record count mismatch.', 1;
--    END;

--    ---------------------------------------------------------------
--    -- Validate calendar boundaries
--    ---------------------------------------------------------------

--    IF
--    (
--        SELECT MIN(calendar_date)
--        FROM core.dim_date
--    ) <> @ObservationStart
--    BEGIN
--        THROW 53002, 'Calendar start date mismatch.', 1;
--    END;

--    IF
--    (
--        SELECT MAX(calendar_date)
--        FROM core.dim_date
--    ) <> @ObservationEnd
--    BEGIN
--        THROW 53003, 'Calendar end date mismatch.', 1;
--    END;

--    ---------------------------------------------------------------
--    -- Validate pre-launch records
--    ---------------------------------------------------------------

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.dim_date
--        WHERE is_post_launch = 0
--    ) <> 56
--    BEGIN
--        THROW 53004, 'Pre-launch calendar mismatch.', 1;
--    END;

--    ---------------------------------------------------------------
--    -- Validate post-launch records
--    ---------------------------------------------------------------

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM core.dim_date
--        WHERE is_post_launch = 1
--    ) <> 56
--    BEGIN
--        THROW 53005, 'Post-launch calendar mismatch.', 1;
--    END;

--    ---------------------------------------------------------------
--    -- Validate observation weeks
--    ---------------------------------------------------------------

--    IF
--    (
--        SELECT COUNT(DISTINCT observation_week)
--        FROM core.dim_date
--    ) <> 16
--    BEGIN
--        THROW 53006, 'Observation week mismatch.', 1;
--    END;

--    ---------------------------------------------------------------
--    -- Validate experiment weeks
--    ---------------------------------------------------------------

--    IF
--    (
--        SELECT COUNT(DISTINCT experiment_week)
--        FROM core.dim_date
--    ) <> 8
--    BEGIN
--        THROW 53007, 'Experiment week mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT '================================================';
--    PRINT 'DATE DIMENSION LOADED AND VALIDATED SUCCESSFULLY';
--    PRINT '================================================';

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
-- STEP 5: DATE DIMENSION INSPECTION
-- ============================================================================

--SELECT TOP (14)
--    *

--FROM core.dim_date

--ORDER BY calendar_date;


-- Inspect the final observation week
--SELECT *
--FROM core.dim_date
--WHERE observation_week = 16
--ORDER BY calendar_date;

--Inspect the launch transition
--SELECT
--    calendar_date,
--    day_name,
--    day_type,
--    week_start_date,
--    week_end_date,
--    observation_week,
--    experiment_week,
--    launch_period,
--    is_post_launch,
--    days_since_launch
--FROM core.dim_date
--WHERE calendar_date BETWEEN '20260924' AND '20261004'
--ORDER BY calendar_date;


-- ============================================================================
-- STEP 6: CALENDAR COMPLETENESS VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Calendar_Rows,

--    COUNT(DISTINCT calendar_date) AS Unique_Dates,

--    COUNT(DISTINCT date_key) AS Unique_Date_Keys,

--    MIN(calendar_date) AS Calendar_Start,

--    MAX(calendar_date) AS Calendar_End,

--    DATEDIFF(
--        DAY,
--        MIN(calendar_date),
--        MAX(calendar_date)
--    ) + 1 AS Expected_Calendar_Days,

--    (
--        DATEDIFF(
--            DAY,
--            MIN(calendar_date),
--            MAX(calendar_date)
--        ) + 1
--    ) - COUNT(DISTINCT calendar_date)
--        AS Missing_Dates,

--    COUNT_BIG(*) - COUNT(DISTINCT calendar_date)
--        AS Duplicate_Dates,

--    CASE
--        WHEN COUNT_BIG(*) = 112

--         AND COUNT(DISTINCT calendar_date) = 112

--         AND COUNT(DISTINCT date_key) = 112

--         AND MIN(calendar_date) = '20260803'

--         AND MAX(calendar_date) = '20261122'

--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM core.dim_date;


-- ============================================================================
-- STEP 7: CONSECUTIVE DATE GAP DETECTION
-- ============================================================================

--WITH Calendar_Sequence AS
--(
--    SELECT
--        calendar_date,

--        LAG(calendar_date) OVER
--        (
--            ORDER BY calendar_date
--        ) AS Previous_Date

--    FROM core.dim_date
--)

--SELECT
--    Previous_Date,

--    calendar_date AS Current_Calender_Date,

--    DATEDIFF(
--        DAY,
--        Previous_Date,
--        calendar_date
--    ) AS Day_Difference

--FROM Calendar_Sequence

--WHERE Previous_Date IS NOT NULL

--  AND DATEDIFF(
--        DAY,
--        Previous_Date,
--        calendar_date
--      ) <> 1

--ORDER BY calendar_date;


-- ============================================================================
-- STEP 8: OBSERVATION WEEK VALIDATION
-- ============================================================================

--SELECT
--    observation_week,

--    observation_week_label,

--    MIN(calendar_date) AS Week_Start,

--    MAX(calendar_date) AS Week_End,

--    COUNT_BIG(*) AS Total_Days,

--    COUNT(DISTINCT week_start_date)
--        AS Unique_Week_Starts,

--    COUNT(DISTINCT week_end_date)
--        AS Unique_Week_Ends,

--    MIN(launch_period) AS Launch_Period,

--    MIN(experiment_week) AS Experiment_Week,

--    SUM(
--        CASE WHEN is_weekend = 1
--            THEN 1 ELSE 0 END
--    ) AS Weekend_Days,

--    SUM(
--        CASE WHEN is_weekend = 0
--            THEN 1 ELSE 0 END
--    ) AS Weekdays,

--    CASE
--        WHEN COUNT_BIG(*) = 7

--         AND COUNT(DISTINCT week_start_date) = 1

--         AND COUNT(DISTINCT week_end_date) = 1

--         AND MIN(calendar_date) = MIN(week_start_date)

--         AND MAX(calendar_date) = MAX(week_end_date)

--         AND MIN(day_of_week) = 1

--         AND MAX(day_of_week) = 7

--         AND SUM(CAST(is_weekend AS INT)) = 2

--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM core.dim_date

--GROUP BY
--    observation_week,
--    observation_week_label

--ORDER BY observation_week;


-- ============================================================================
-- STEP 9: PRE AND POST LAUNCH PERIOD VALIDATION
-- ============================================================================

--SELECT
--    launch_period,

--    is_post_launch,

--    MIN(calendar_date) AS Period_Start,

--    MAX(calendar_date) AS Period_End,

--    COUNT_BIG(*) AS Total_Days,

--    COUNT(DISTINCT observation_week)
--        AS Total_Observation_Weeks,

--    COUNT(DISTINCT experiment_week)
--        AS Experiment_Weeks,

--    SUM(
--        CASE WHEN is_weekend = 0
--            THEN 1 ELSE 0 END
--    ) AS Total_Weekdays,

--    SUM(
--        CASE WHEN is_weekend = 1
--            THEN 1 ELSE 0 END
--    ) AS Total_Weekend_Days,

--    MIN(days_since_launch)
--        AS Minimum_Relative_Day,

--    MAX(days_since_launch)
--        AS Maximum_Relative_Day

--FROM core.dim_date

--GROUP BY
--    launch_period,
--    is_post_launch

--ORDER BY is_post_launch;


-- ============================================================================
-- STEP 10: WEEKDAY DISTRIBUTION VALIDATION
-- ============================================================================

--SELECT
--    day_of_week,

--    day_name,

--    day_short_name,

--    day_type,

--    COUNT_BIG(*) AS Total_Occurrences,

--    SUM(
--        CASE WHEN is_post_launch = 0
--            THEN 1 ELSE 0 END
--    ) AS Pre_Launch_Occurrences,

--    SUM(
--        CASE WHEN is_post_launch = 1
--            THEN 1 ELSE 0 END
--    ) AS Post_Launch_Occurrences,

--    CASE
--        WHEN COUNT_BIG(*) = 16

--         AND SUM(
--                CASE WHEN is_post_launch = 0
--                    THEN 1 ELSE 0 END
--             ) = 8

--         AND SUM(
--                CASE WHEN is_post_launch = 1
--                    THEN 1 ELSE 0 END
--             ) = 8

--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM core.dim_date

--GROUP BY
--    day_of_week,
--    day_name,
--    day_short_name,
--    day_type

--ORDER BY day_of_week;


-- ============================================================================
-- STEP 11: MONTHLY CALENDAR COVERAGE
-- ============================================================================

--SELECT
--    calendar_year,

--    month_number,

--    month_name,

--    year_month,

--    year_month_sort,

--    MIN(calendar_date) AS First_Observed_Date,

--    MAX(calendar_date) AS Last_Observed_Date,

--    COUNT_BIG(*) AS Observed_Days,

--    DAY(EOMONTH(MIN(calendar_date)))
--        AS Calendar_Month_Days,

--    CAST(
--        100.0 * COUNT_BIG(*) /
--        DAY(EOMONTH(MIN(calendar_date)))
--        AS DECIMAL(10,2)
--    ) AS Month_Coverage_Percentage,

--    CASE
--        WHEN COUNT_BIG(*) =
--             DAY(EOMONTH(MIN(calendar_date)))
--            THEN 'Complete Month'
--        ELSE 'Partial Month'
--    END AS Coverage_Status

--FROM core.dim_date

--GROUP BY
--    calendar_year,
--    month_number,
--    month_name,
--    year_month,
--    year_month_sort

--ORDER BY year_month_sort;

-- ============================================================================
-- STEP 12: EXPERIMENT WEEK VALIDATION
-- ============================================================================

--SELECT
--    experiment_week,

--    experiment_week_label,

--    MIN(observation_week)
--        AS Corresponding_Observation_Week,

--    MIN(calendar_date) AS Experiment_Week_Start,

--    MAX(calendar_date) AS Experiment_Week_End,

--    COUNT_BIG(*) AS Total_Days,

--    MIN(days_since_launch)
--        AS Starting_Relative_Day,

--    MAX(days_since_launch)
--        AS Ending_Relative_Day,

--    CASE
--        WHEN COUNT_BIG(*) = 7

--         AND MIN(observation_week)
--             = experiment_week + 8

--         AND MAX(observation_week)
--             = experiment_week + 8

--         AND MIN(days_since_launch)
--             = (experiment_week - 1) * 7

--         AND MAX(days_since_launch)
--             = experiment_week * 7 - 1

--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM core.dim_date

--WHERE is_post_launch = 1

--GROUP BY
--    experiment_week,
--    experiment_week_label

--ORDER BY experiment_week;


-- ============================================================================
-- STEP 13: ORDER TO CALENDAR COMPATIBILITY
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    COUNT_BIG(d.calendar_date)
--        AS Matched_Orders,

--    COUNT_BIG(*) - COUNT_BIG(d.calendar_date)
--        AS Unmatched_Orders,

--    COUNT(DISTINCT o.order_date)
--        AS Unique_Order_Dates,

--    COUNT(DISTINCT d.calendar_date)
--        AS Matched_Calendar_Dates,

--    SUM(
--        CASE
--            WHEN o.is_post_launch <> d.is_post_launch
--                THEN 1 ELSE 0
--        END
--    ) AS Launch_Flag_Mismatch,

--    SUM(
--        CASE
--            WHEN CAST(o.created_at_ist AS DATE)
--                 <> d.calendar_date
--                THEN 1 ELSE 0
--        END
--    ) AS Timestamp_Date_Mismatch

--FROM core.fact_orders AS o

--LEFT JOIN core.dim_date AS d
--    ON o.order_date = d.calendar_date;


-- ============================================================================
-- STEP 14: CREATE ORDER DATE FOREIGN KEY
-- ============================================================================

--IF NOT EXISTS
--(
--    SELECT 1
--    FROM sys.foreign_keys

--    WHERE name = 'FK_fact_orders_date'

--      AND parent_object_id =
--            OBJECT_ID('core.fact_orders')
--)
--BEGIN

--    ALTER TABLE core.fact_orders

--    WITH CHECK

--    ADD CONSTRAINT FK_fact_orders_date

--    FOREIGN KEY (order_date)

--    REFERENCES core.dim_date(calendar_date);

--    PRINT 'Order date foreign key created successfully.';

--END
--ELSE
--BEGIN

--    PRINT 'Order date foreign key already exists.';

--END;
--GO

--ALTER TABLE core.fact_orders

--WITH CHECK CHECK CONSTRAINT FK_fact_orders_date;
--GO


-- Verify the relationship
--SELECT
--    fk.name AS Foreign_Key_Name,

--    OBJECT_NAME(fk.parent_object_id)
--        AS Fact_Table,

--    COL_NAME(
--        fkc.parent_object_id,
--        fkc.parent_column_id
--    ) AS Fact_Column,

--    OBJECT_NAME(fk.referenced_object_id)
--        AS Dimension_Table,

--    COL_NAME(
--        fkc.referenced_object_id,
--        fkc.referenced_column_id
--    ) AS Dimension_Column,

--    fk.is_disabled AS Is_Disabled,

--    fk.is_not_trusted AS Is_Not_Trusted

--FROM sys.foreign_keys AS fk

--INNER JOIN sys.foreign_key_columns AS fkc
--    ON fk.object_id = fkc.constraint_object_id

--WHERE fk.name = 'FK_fact_orders_date';


-- ============================================================================
-- STEP 15: PYTHON AND SQL CALENDAR RECONCILIATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Compared_Orders,

--    SUM(
--        CASE
--            WHEN TRIM(s.year_month) <> d.year_month
--              OR NULLIF(TRIM(s.year_month), '') IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Year_Month_Mismatch,

--    SUM(
--        CASE
--            WHEN TRIM(s.day_of_week) <> d.day_name
--              OR NULLIF(TRIM(s.day_of_week), '') IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Day_Name_Mismatch,

--    SUM(
--        CASE
--            WHEN ISNULL(
--                TRY_CONVERT(
--                    INT,
--                    NULLIF(TRIM(s.day_of_week_sort), '')
--                ),
--                -1
--            ) <> d.day_of_week
--                THEN 1 ELSE 0
--        END
--    ) AS Day_Sort_Mismatch,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                BIT,
--                NULLIF(TRIM(s.is_weekend), '')
--            ) IS NULL

--              OR TRY_CONVERT(BIT, s.is_weekend)
--                 <> d.is_weekend

--                THEN 1 ELSE 0
--        END
--    ) AS Weekend_Mismatch,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                DATETIME2(0),
--                NULLIF(TRIM(s.week_start_date), ''),
--                120
--            ) IS NULL

--              OR CAST(
--                    TRY_CONVERT(
--                        DATETIME2(0),
--                        s.week_start_date,
--                        120
--                    ) AS DATE
--                 ) <> d.week_start_date

--                THEN 1 ELSE 0
--        END
--    ) AS Week_Start_Mismatch,

--    SUM(
--        CASE
--            WHEN ISNULL(
--                TRY_CONVERT(
--                    INT,
--                    NULLIF(TRIM(s.observation_week), '')
--                ),
--                -1
--            ) <> d.observation_week

--                THEN 1 ELSE 0
--        END
--    ) AS Observation_Week_Mismatch,

--    SUM(
--        CASE
--            WHEN ISNULL(
--                TRY_CONVERT(
--                    DECIMAL(10,2),
--                    NULLIF(TRIM(s.experiment_week), '')
--                ),
--                -1
--            ) <>
--            ISNULL(
--                CAST(d.experiment_week AS DECIMAL(10,2)),
--                -1
--            )

--                THEN 1 ELSE 0
--        END
--    ) AS Experiment_Week_Mismatch,

--    SUM(
--        CASE
--            WHEN TRIM(s.launch_period) <> d.launch_period
--              OR NULLIF(TRIM(s.launch_period), '') IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Launch_Period_Mismatch,

--    SUM(
--        CASE
--            WHEN TRY_CONVERT(
--                BIT,
--                NULLIF(TRIM(s.is_post_launch), '')
--            ) IS NULL

--              OR TRY_CONVERT(BIT, s.is_post_launch)
--                 <> d.is_post_launch

--                THEN 1 ELSE 0
--        END
--    ) AS Post_Launch_Mismatch

--FROM staging.orders AS s

--INNER JOIN core.fact_orders AS o
--    ON TRIM(s.order_id) = o.order_id

--INNER JOIN core.dim_date AS d
--    ON o.order_date = d.calendar_date;



-- ============================================================================
-- STEP 16: DAILY ORDER COVERAGE VALIDATION
-- ============================================================================

--WITH Daily_Activity AS
--(
--    SELECT
--        d.calendar_date,

--        d.observation_week,

--        d.experiment_week,

--        d.launch_period,

--        COUNT_BIG(o.order_id)
--            AS Total_Orders,

--        SUM(
--            CASE
--                WHEN o.[status] = 'DELIVERED'
--                    THEN 1 ELSE 0
--            END
--        ) AS Delivered_Orders,

--        SUM(
--            CASE
--                WHEN o.[status] = 'CANCELLED'
--                    THEN 1 ELSE 0
--            END
--        ) AS Cancelled_Orders,

--        SUM(
--            CASE
--                WHEN o.[status] = 'DELIVERED'
--                 AND o.is_night = 1
--                    THEN 1 ELSE 0
--            END
--        ) AS Night_Orders

--    FROM core.dim_date AS d

--    LEFT JOIN core.fact_orders AS o
--        ON d.calendar_date = o.order_date

--    GROUP BY
--        d.calendar_date,
--        d.observation_week,
--        d.experiment_week,
--        d.launch_period
--)

--SELECT
--    COUNT_BIG(*) AS Total_Calendar_Days,

--    SUM(Total_Orders) AS Total_Orders,

--    SUM(Delivered_Orders) AS Delivered_Orders,

--    SUM(Cancelled_Orders) AS Cancelled_Orders,

--    SUM(
--        CASE WHEN Total_Orders = 0
--            THEN 1 ELSE 0 END
--    ) AS Zero_Order_Days,

--    SUM(
--        CASE WHEN Delivered_Orders = 0
--            THEN 1 ELSE 0 END
--    ) AS Zero_Delivery_Days,

--    SUM(
--        CASE
--            WHEN launch_period = 'Post-Launch'
--             AND Night_Orders = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Post_Launch_Zero_Night_Order_Days,

--    SUM(
--        CASE
--            WHEN launch_period = 'Pre-Launch'
--                THEN Night_Orders
--            ELSE 0
--        END
--    ) AS Pre_Launch_Night_Orders,

--    SUM(
--        CASE
--            WHEN launch_period = 'Post-Launch'
--                THEN Night_Orders
--            ELSE 0
--        END
--    ) AS Post_Launch_Night_Orders

--FROM Daily_Activity;


-- ============================================================================
-- STEP 17: GENERATE COMPLETE STORE NIGHT CALENDAR
-- ============================================================================

--WITH Store_Night_Calendar AS
--(
--    SELECT
--        s.store_id,

--        s.store_city,

--        d.calendar_date,

--        d.observation_week,

--        d.experiment_week,

--        d.day_name,

--        d.is_weekend

--    FROM core.dim_stores AS s

--    CROSS JOIN core.dim_date AS d

--    WHERE s.night_enabled = 1

--      AND d.is_post_launch = 1
--)

--SELECT
--    COUNT_BIG(*) AS Total_Store_Nights,

--    COUNT(DISTINCT store_id)
--        AS Night_Enabled_Stores,

--    COUNT(DISTINCT calendar_date)
--        AS Post_Launch_Nights,

--    COUNT(DISTINCT store_city)
--        AS Operating_Cities,

--    COUNT(DISTINCT experiment_week)
--        AS Experiment_Weeks,

--    SUM(
--        CASE WHEN is_weekend = 1
--            THEN 1 ELSE 0 END
--    ) AS Weekend_Store_Nights,

--    SUM(
--        CASE WHEN is_weekend = 0
--            THEN 1 ELSE 0 END
--    ) AS Weekday_Store_Nights

--FROM Store_Night_Calendar;


-- ============================================================================
-- STEP 18: ZERO ORDER STORE NIGHT DETECTION
-- ============================================================================

--WITH Store_Night_Calendar AS
--(
--    SELECT
--        s.store_id,

--        s.store_city,

--        d.calendar_date,

--        d.experiment_week

--    FROM core.dim_stores AS s

--    CROSS JOIN core.dim_date AS d

--    WHERE s.night_enabled = 1

--      AND d.is_post_launch = 1
--),

--Night_Orders AS
--(
--    SELECT
--        store_id,

--        order_date,

--        COUNT_BIG(*) AS Delivered_Night_Orders

--    FROM core.fact_orders

--    WHERE [status] = 'DELIVERED'

--      AND is_night = 1

--      AND is_post_launch = 1

--    GROUP BY
--        store_id,
--        order_date
--),

--Store_Night_Activity AS
--(
--    SELECT
--        c.store_id,

--        c.store_city,

--        c.calendar_date,

--        c.experiment_week,

--        COALESCE(n.Delivered_Night_Orders, 0)
--            AS Delivered_Night_Orders

--    FROM Store_Night_Calendar AS c

--    LEFT JOIN Night_Orders AS n
--        ON c.store_id = n.store_id

--       AND c.calendar_date = n.order_date
--)

--SELECT
--    COALESCE(store_city, 'TOTAL') AS City,

--    COUNT(DISTINCT store_id)
--        AS Night_Enabled_Stores,

--    COUNT_BIG(*) AS Eligible_Store_Nights,

--    SUM(
--        CASE
--            WHEN Delivered_Night_Orders > 0
--                THEN 1 ELSE 0
--        END
--    ) AS Active_Store_Nights,

--    SUM(
--        CASE
--            WHEN Delivered_Night_Orders = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Zero_Order_Store_Nights,

--    SUM(Delivered_Night_Orders)
--        AS Total_Delivered_Night_Orders,

--    MIN(Delivered_Night_Orders)
--        AS Minimum_Orders_Per_Store_Night,

--    MAX(Delivered_Night_Orders)
--        AS Maximum_Orders_Per_Store_Night,

--    CAST(
--        AVG(
--            CAST(
--                Delivered_Night_Orders AS DECIMAL(18,2)
--            )
--        )
--        AS DECIMAL(18,2)
--    ) AS Average_Orders_Per_Store_Night

--FROM Store_Night_Activity

--GROUP BY ROLLUP(store_city)

--ORDER BY
--    GROUPING(store_city),
--    store_city;


-- ============================================================================
-- STEP 19: FIXED NIGHT OPERATING COST VALIDATION
-- ============================================================================

--WITH Store_Night_Calendar AS
--(
--    SELECT
--        s.store_id,

--        s.store_city,

--        d.calendar_date,

--        d.experiment_week

--    FROM core.dim_stores AS s

--    CROSS JOIN core.dim_date AS d

--    WHERE s.night_enabled = 1

--      AND d.is_post_launch = 1
--),

--Night_Cost_Parameter AS
--(
--    SELECT
--        parameter_value AS Cost_Per_Store_Night

--    FROM core.cost_parameters

--    WHERE parameter_name =
--        'night_store_cost_per_store_per_night_inr'
--)

--SELECT
--    COALESCE(c.store_city, 'TOTAL') AS City,

--    COUNT(DISTINCT c.store_id)
--        AS Night_Enabled_Stores,

--    COUNT(DISTINCT c.calendar_date)
--        AS Operating_Nights,

--    COUNT_BIG(*) AS Eligible_Store_Nights,

--    CAST(
--        MAX(p.Cost_Per_Store_Night)
--        AS DECIMAL(18,2)
--    ) AS Cost_Per_Store_Night_INR,

--    CAST(
--        SUM(p.Cost_Per_Store_Night)
--        AS DECIMAL(18,2)
--    ) AS Total_Fixed_Night_Cost_INR

--FROM Store_Night_Calendar AS c

--CROSS JOIN Night_Cost_Parameter AS p

--GROUP BY ROLLUP(c.store_city)

--ORDER BY
--    GROUPING(c.store_city),
--    c.store_city;


-- ============================================================================
-- STEP 20: WEEKLY FIXED NIGHT COST VALIDATION
-- ============================================================================

--WITH Weekly_Store_Nights AS
--(
--    SELECT
--        d.experiment_week,

--        d.experiment_week_label,

--        s.store_id,

--        d.calendar_date,

--        p.parameter_value AS Night_Store_Cost

--    FROM core.dim_date AS d

--    CROSS JOIN core.dim_stores AS s

--    CROSS JOIN core.cost_parameters AS p

--    WHERE d.is_post_launch = 1

--      AND s.night_enabled = 1

--      AND p.parameter_name =
--            'night_store_cost_per_store_per_night_inr'
--)

--SELECT
--    experiment_week,

--    experiment_week_label,

--    COUNT(DISTINCT store_id)
--        AS Operating_Stores,

--    COUNT(DISTINCT calendar_date)
--        AS Operating_Days,

--    COUNT_BIG(*) AS Store_Nights,

--    CAST(
--        SUM(Night_Store_Cost)
--        AS DECIMAL(18,2)
--    ) AS Weekly_Fixed_Cost_INR,

--    CASE
--        WHEN COUNT_BIG(*) = 112

--         AND COUNT(DISTINCT calendar_date) = 7

--         AND COUNT(DISTINCT store_id) = 16

--         AND SUM(Night_Store_Cost) = 257600.00

--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Weekly_Store_Nights

--GROUP BY
--    experiment_week,
--    experiment_week_label

--ORDER BY experiment_week;


-- ============================================================================
-- STEP 21: POWER BI SORTING COMPATIBILITY
-- ============================================================================

--WITH Sorting_Validation AS
--(
--    SELECT
--        'Month Name' AS Display_Field,

--        month_name AS Display_Value,

--        COUNT(DISTINCT month_number)
--            AS Unique_Sort_Values

--    FROM core.dim_date

--    GROUP BY month_name

--    UNION ALL

--    SELECT
--        'Day Name',

--        day_name,

--        COUNT(DISTINCT day_of_week)

--    FROM core.dim_date

--    GROUP BY day_name

--    UNION ALL

--    SELECT
--        'Year Month',

--        year_month,

--        COUNT(DISTINCT year_month_sort)

--    FROM core.dim_date

--    GROUP BY year_month

--    UNION ALL

--    SELECT
--        'Observation Week',

--        observation_week_label,

--        COUNT(DISTINCT observation_week)

--    FROM core.dim_date

--    GROUP BY observation_week_label

--    UNION ALL

--    SELECT
--        'Experiment Week',

--        experiment_week_label,

--        COUNT(DISTINCT experiment_week)

--    FROM core.dim_date

--    WHERE experiment_week IS NOT NULL

--    GROUP BY experiment_week_label
--)

--SELECT
--    Display_Field,

--    COUNT_BIG(*) AS Unique_Display_Values,

--    SUM(
--        CASE
--            WHEN Unique_Sort_Values <> 1
--                THEN 1 ELSE 0
--        END
--    ) AS Sorting_Conflicts,

--    CASE
--        WHEN MAX(Unique_Sort_Values) = 1
--         AND MIN(Unique_Sort_Values) = 1
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Sorting_Validation

--GROUP BY Display_Field

--ORDER BY Display_Field;


-- ============================================================================
-- STEP 22: DATE DIMENSION CONSTRAINT VALIDATION
-- ============================================================================

--DBCC CHECKCONSTRAINTS ('core.dim_date')
--WITH ALL_CONSTRAINTS, NO_INFOMSGS;
--GO

--DBCC CHECKCONSTRAINTS ('core.fact_orders')
--WITH ALL_CONSTRAINTS, NO_INFOMSGS;
--GO


-- inspect the constraints associated with the date dimension
--SELECT
--    name AS Constraint_Name,

--    definition AS Constraint_Definition,

--    is_disabled AS Is_Disabled,

--    is_not_trusted AS Is_Not_Trusted,

--    CASE
--        WHEN is_disabled = 0
--         AND is_not_trusted = 0
--            THEN 'PASS'
--        ELSE 'REVIEW'
--    END AS Validation_Status

--FROM sys.check_constraints

--WHERE parent_object_id =
--    OBJECT_ID('core.dim_date')

--ORDER BY name;


-- ============================================================================
-- STEP 23: FINAL DATE DIMENSION CHECKPOINT
-- ============================================================================

--SELECT
--    DB_NAME() AS Database_Name,

--    (
--        SELECT COUNT(*)
--        FROM sys.tables
--        WHERE schema_id = SCHEMA_ID('core')
--    ) AS Core_Tables,

--    COUNT_BIG(*) AS Calendar_Rows,

--    COUNT(DISTINCT calendar_date)
--        AS Unique_Dates,

--    MIN(calendar_date)
--        AS Observation_Start,

--    MAX(calendar_date)
--        AS Observation_End,

--    COUNT(DISTINCT observation_week)
--        AS Observation_Weeks,

--    COUNT(DISTINCT experiment_week)
--        AS Experiment_Weeks,

--    SUM(
--        CASE WHEN is_post_launch = 0
--            THEN 1 ELSE 0 END
--    ) AS Pre_Launch_Days,

--    SUM(
--        CASE WHEN is_post_launch = 1
--            THEN 1 ELSE 0 END
--    ) AS Post_Launch_Days,

--    SUM(
--        CASE WHEN is_weekend = 0
--            THEN 1 ELSE 0 END
--    ) AS Weekdays,

--    SUM(
--        CASE WHEN is_weekend = 1
--            THEN 1 ELSE 0 END
--    ) AS Weekend_Days,

--    (
--        SELECT COUNT_BIG(*)
--        FROM core.fact_orders AS o

--        LEFT JOIN core.dim_date AS dd
--            ON o.order_date = dd.calendar_date

--        WHERE dd.calendar_date IS NULL
--    ) AS Unmatched_Orders,

--    (
--        SELECT COUNT_BIG(*)

--        FROM core.dim_stores AS s

--        CROSS JOIN core.dim_date AS dd

--        WHERE s.night_enabled = 1

--          AND dd.is_post_launch = 1
--    ) AS Eligible_Store_Nights,

--    (
--        SELECT COUNT(*)
--        FROM sys.foreign_keys

--        WHERE OBJECT_SCHEMA_NAME(parent_object_id) = 'core'
--    ) AS Core_Foreign_Keys

--FROM core.dim_date;


