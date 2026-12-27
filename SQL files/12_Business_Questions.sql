/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Official 12 Business Questions
 SCRIPT        : 12_Business_Questions.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 OBJECTIVE
 -------------------------------------------------------------------------------
 Answer all twelve official business questions using validated analytical
 views, original transaction evidence and the supplied cost assumptions.

 BUSINESS DEFINITIONS
 -------------------------------------------------------------------------------
 Observation Start : 2026-08-03
 Observation End   : 2026-11-22
 Launch Date       : 2026-09-28 00:00:00 IST

 Night Orders      : 00:00 inclusive to 04:00 exclusive
 Day Orders        : 04:00 inclusive to midnight

 Eligible Orders   : Cleaned delivered original orders
 Currency          : Indian Rupees (INR)

 FINANCIAL DEFINITIONS
 -------------------------------------------------------------------------------
 Net GMV            = GMV - Refund Amount
 AOV                = GMV / Delivered Orders
 Net Revenue        = 22% * (GMV - Discount) + Delivery Fee
 Contribution Margin = Net Revenue - Rider Cost - Packaging - Night Store Cost

 SPECIAL POPULATIONS
 -------------------------------------------------------------------------------
 Q10 and Q11 use original raw transaction evidence.
 Q12 includes every assigned experiment participant, including zero-order users.

 PRECISION POLICY
 -------------------------------------------------------------------------------
 Calculations retain precision until final presentation.
 Percentages are calculated using unrounded underlying values.

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--GO


-- ============================================================================
-- STEP 2: BUSINESS QUESTION PREREQUISITES
-- ============================================================================

--SELECT
--    Object_Name,

--    CASE
--        WHEN OBJECT_ID(Object_Name) IS NOT NULL

--            THEN 'AVAILABLE'

--        ELSE 'MISSING'

--    END AS Object_Status

--FROM
--(
--    VALUES
--        ('analytics.vw_delivered_orders'),

--        ('analytics.vw_post_launch_orders'),

--        ('analytics.vw_night_orders'),

--        ('analytics.vw_day_orders'),

--        ('analytics.vw_customer_activity'),

--        ('analytics.vw_experiment_population'),

--        ('analytics.vw_order_economics'),

--        ('analytics.vw_store_night_economics'),

--        ('analytics.vw_unit_economics_summary'),

--        ('analytics.vw_city_night_profitability'),

--        ('audit.raw_orders'),

--        ('audit.vw_quality_control')

--) AS Required_Objects(Object_Name)

--ORDER BY Object_Name;



-- ============================================================================
-- BUSINESS QUESTION 01
-- How many delivered orders are there after cleaning (all 16 weeks)?
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Delivered_Orders

--FROM analytics.vw_delivered_orders;


-- Independent validation
--SELECT
--    COUNT_BIG(*) AS Total_Records,

--    COUNT(DISTINCT order_id)
--        AS Unique_Delivered_Orders,

--    COUNT_BIG(*) - COUNT(DISTINCT order_id)
--        AS Duplicate_Orders,

--    MIN(order_date) AS Observation_Start,

--    MAX(order_date) AS Observation_End,

--    COUNT(DISTINCT order_date)
--        AS Observation_Days,

--    COUNT(DISTINCT observation_week)
--        AS Observation_Weeks

--FROM analytics.vw_delivered_orders;


-- ============================================================================
-- BUSINESS QUESTION 02
-- Net GMV (GMV minus refunds) by city since launch, ranked.
-- ============================================================================

--WITH City_GMV AS
--(
--    SELECT
--        order_city AS City,

--        COUNT_BIG(*) AS Delivered_Orders,

--        SUM(gmv) AS Gross_GMV,

--        SUM(refund_amount) AS Total_Refund,

--        SUM(gmv - refund_amount) AS Net_GMV

--    FROM analytics.vw_post_launch_orders

--    GROUP BY order_city
--)

--SELECT
--    DENSE_RANK() OVER
--    (
--        ORDER BY Net_GMV DESC

--    ) AS City_Rank,

--    City,

--    Delivered_Orders,

--    CAST(
--        Gross_GMV AS DECIMAL(20,2)
--    ) AS Gross_GMV_INR,

--    CAST(
--        Total_Refund AS DECIMAL(20,2)
--    ) AS Refund_INR,

--    CAST(
--        Net_GMV AS DECIMAL(20,2)
--    ) AS Net_GMV_INR,

--    CAST(
--        100.0 * Net_GMV
--        / NULLIF(SUM(Net_GMV) OVER (), 0)

--        AS DECIMAL(10,2)
--    ) AS Net_GMV_Share_Percentage

--FROM City_GMV

--ORDER BY City_Rank, City;


-- ============================================================================
-- BUSINESS QUESTION 03
-- Share of orders since launch that are night orders (%).
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Post_Launch_Orders,

--    SUM(
--        CASE
--            WHEN is_night = 1
--                THEN 1
--            ELSE 0
--        END
--    ) AS Night_Orders,

--    SUM(
--        CASE
--            WHEN is_night = 0
--                THEN 1
--            ELSE 0
--        END
--    ) AS Day_Orders,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN is_night = 1
--                    THEN 1
--                ELSE 0
--            END
--        )
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS Night_Order_Share_Percentage

--FROM analytics.vw_post_launch_orders;



-- ============================================================================
-- BUSINESS QUESTION 04
-- Average order value (GMV) of night and day orders since launch.
-- ============================================================================

--SELECT
--    time_segment AS Time_Segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    CAST(
--        SUM(gmv)
--        AS DECIMAL(20,2)
--    ) AS Total_GMV_INR,

--    CAST(
--        SUM(gmv)
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(18,2)
--    ) AS AOV_INR

--FROM analytics.vw_post_launch_orders

--GROUP BY
--    time_segment,
--    is_night

--ORDER BY is_night DESC;



-- ============================================================================
-- BUSINESS QUESTION 05
-- On-time percentage for night and day orders since launch.
-- ============================================================================

--SELECT
--    time_segment AS Time_Segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    SUM(
--        CASE
--            WHEN delivered_minutes <= promised_minutes
--                THEN 1
--            ELSE 0
--        END
--    ) AS On_Time_Orders,

--    SUM(
--        CASE
--            WHEN delivered_minutes > promised_minutes
--                THEN 1
--            ELSE 0
--        END
--    ) AS Late_Orders,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN delivered_minutes <= promised_minutes
--                    THEN 1
--                ELSE 0
--            END
--        )
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS On_Time_Percentage

--FROM analytics.vw_post_launch_orders

--GROUP BY
--    time_segment,
--    is_night

--ORDER BY is_night DESC;


-- Supporting analysis — Service performance context
--SELECT
--    time_segment,

--    promised_minutes,

--    COUNT_BIG(*) AS Delivered_Orders,

--    CAST(
--        AVG(delivered_minutes)
--        AS DECIMAL(10,2)
--    ) AS Average_Delivery_Minutes,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN delivered_minutes <= promised_minutes
--                    THEN 1 ELSE 0
--            END
--        )
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS Actual_Promise_On_Time_Percentage,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN delivered_minutes <= 10
--                    THEN 1 ELSE 0
--            END
--        )
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS Fixed_10_Minute_Percentage

--FROM analytics.vw_post_launch_orders

--GROUP BY
--    time_segment,
--    promised_minutes

--ORDER BY
--    time_segment DESC,
--    promised_minutes;



-- ============================================================================
-- BUSINESS QUESTION 06
-- Contribution margin per order for night and day orders since launch.
-- Include all eligible store-nights, including zero-order nights.
-- ============================================================================

--WITH Order_Economics AS
--(
--    SELECT
--        o.time_segment,

--        o.is_night,

--        COUNT_BIG(*) AS Delivered_Orders,

--        SUM(o.gmv) AS Total_GMV,

--        SUM(o.discount) AS Total_Discount,

--        SUM(o.delivery_fee) AS Total_Delivery_Fee,

--        SUM(
--            (o.gmv - o.discount)
--            * p.goods_margin_rate
--            + o.delivery_fee
--        ) AS Total_Net_Revenue,

--        SUM(o.rider_cost) AS Total_Rider_Cost,

--        SUM(p.packaging_cost_per_order)
--            AS Total_Packaging_Cost,

--        SUM(
--            (o.gmv - o.discount)
--            * p.goods_margin_rate
--            + o.delivery_fee
--            - o.rider_cost
--            - p.packaging_cost_per_order

--        ) AS Total_Variable_CM

--    FROM analytics.vw_post_launch_orders AS o

--    CROSS JOIN analytics.vw_cost_parameters AS p

--    GROUP BY
--        o.time_segment,
--        o.is_night
--),

--Fixed_Night_Cost AS
--(
--    SELECT
--        COUNT_BIG(*) AS Eligible_Store_Nights,

--        SUM(p.fixed_cost_per_store_night)
--            AS Total_Night_Store_Cost

--    FROM core.dim_stores AS s

--    CROSS JOIN core.dim_date AS d

--    CROSS JOIN analytics.vw_cost_parameters AS p

--    WHERE s.night_enabled = 1

--      AND d.is_post_launch = 1
--),

--Final_Economics AS
--(
--    SELECT
--        o.*,

--        CASE
--            WHEN o.is_night = 1

--                THEN f.Eligible_Store_Nights

--            ELSE 0
--        END AS Eligible_Store_Nights,

--        CAST(
--            CASE
--                WHEN o.is_night = 1

--                    THEN f.Total_Night_Store_Cost

--                ELSE 0

--            END AS DECIMAL(22,8)
--        ) AS Total_Store_Cost

--    FROM Order_Economics AS o

--    CROSS JOIN Fixed_Night_Cost AS f
--)

--SELECT
--    time_segment,

--    Delivered_Orders,

--    Eligible_Store_Nights,

--    CAST(
--        Total_GMV AS DECIMAL(20,2)
--    ) AS Total_GMV_INR,

--    CAST(
--        Total_Discount AS DECIMAL(20,2)
--    ) AS Total_Discount_INR,

--    CAST(
--        Total_Delivery_Fee AS DECIMAL(20,2)
--    ) AS Delivery_Fee_INR,

--    CAST(
--        Total_Net_Revenue AS DECIMAL(20,2)
--    ) AS Net_Revenue_INR,

--    CAST(
--        Total_Rider_Cost AS DECIMAL(20,2)
--    ) AS Rider_Cost_INR,

--    CAST(
--        Total_Packaging_Cost AS DECIMAL(20,2)
--    ) AS Packaging_Cost_INR,

--    CAST(
--        Total_Store_Cost AS DECIMAL(20,2)
--    ) AS Night_Store_Cost_INR,

--    CAST(
--        Total_Variable_CM - Total_Store_Cost

--        AS DECIMAL(20,2)
--    ) AS Total_Contribution_Margin_INR,

--    CAST(
--        (
--            Total_Variable_CM
--            - Total_Store_Cost
--        )
--        / NULLIF(Delivered_Orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Contribution_Margin_Per_Order_INR

--FROM Final_Economics

--ORDER BY is_night DESC;



-- ============================================================================
-- BUSINESS QUESTION 07
-- Which city has the most negative contribution margin per night order?
-- ============================================================================

--WITH City_Profitability AS
--(
--    SELECT
--        store_city AS City,

--        COUNT(DISTINCT store_id)
--            AS Night_Enabled_Stores,

--        COUNT_BIG(*) AS Eligible_Store_Nights,

--        SUM(night_orders)
--            AS Delivered_Night_Orders,

--        SUM(total_variable_cm)
--            AS Total_Variable_CM,

--        SUM(fixed_cost_per_store_night)
--            AS Total_Fixed_Cost,

--        SUM(total_contribution_margin)
--            AS Total_Contribution_Margin,

--        SUM(total_contribution_margin)
--        / NULLIF(SUM(night_orders), 0)
--            AS CM_Per_Order

--    FROM analytics.vw_store_night_economics

--    GROUP BY store_city
--),

--Ranked_Cities AS
--(
--    SELECT
--        *,

--        DENSE_RANK() OVER
--        (
--            ORDER BY CM_Per_Order ASC

--        ) AS Loss_Rank

--    FROM City_Profitability

--    WHERE Delivered_Night_Orders > 0
--)

--SELECT
--    Loss_Rank,

--    City,

--    Night_Enabled_Stores,

--    Eligible_Store_Nights,

--    Delivered_Night_Orders,

--    CAST(
--        Total_Fixed_Cost
--        AS DECIMAL(20,2)
--    ) AS Fixed_Cost_INR,

--    CAST(
--        Total_Contribution_Margin
--        AS DECIMAL(20,2)
--    ) AS Total_CM_INR,

--    CAST(
--        CM_Per_Order
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Night_Order_INR

--FROM Ranked_Cities

--WHERE Loss_Rank = 1;



-- ============================================================================
-- BUSINESS QUESTION 08
-- Night repeat rate among customers with a night order since launch.
-- ============================================================================

--WITH Customer_Night_Orders AS
--(
--    SELECT
--        customer_id,

--        COUNT_BIG(*) AS Night_Order_Count

--    FROM analytics.vw_night_orders

--    GROUP BY customer_id
--)

--SELECT
--    COUNT_BIG(*) AS Total_Night_Customers,

--    SUM(
--        CASE
--            WHEN Night_Order_Count = 1
--                THEN 1 ELSE 0
--        END
--    ) AS One_Time_Night_Customers,

--    SUM(
--        CASE
--            WHEN Night_Order_Count >= 2
--                THEN 1 ELSE 0
--        END
--    ) AS Repeat_Night_Customers,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN Night_Order_Count >= 2
--                    THEN 1 ELSE 0
--            END
--        )
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS Night_Repeat_Rate_Percentage

--FROM Customer_Night_Orders;



-- ============================================================================
-- BUSINESS QUESTION 09
-- Refunded GMV as a percentage of GMV for night and day.
-- ============================================================================

--SELECT
--    time_segment AS Time_Segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    SUM(
--        CAST(is_refunded AS INT)
--    ) AS Refunded_Orders,

--    CAST(
--        SUM(gmv)
--        AS DECIMAL(20,2)
--    ) AS Gross_GMV_INR,

--    CAST(
--        SUM(refund_amount)
--        AS DECIMAL(20,2)
--    ) AS Refunded_GMV_INR,

--    CAST(
--        100.0 * SUM(refund_amount)
--        / NULLIF(SUM(gmv), 0)

--        AS DECIMAL(10,2)
--    ) AS Refund_Rate_Percentage

--FROM analytics.vw_post_launch_orders

--GROUP BY
--    time_segment,
--    is_night

--ORDER BY is_night DESC;



-- ============================================================================
-- BUSINESS QUESTION 10
-- How many duplicate order rows did you remove?
-- ============================================================================

--WITH Transaction_Copies AS
--(
--    SELECT
--        order_id,

--        COUNT_BIG(*) AS Number_Of_Copies

--    FROM audit.raw_orders

--    GROUP BY order_id
--)

--SELECT
--    SUM(Number_Of_Copies)
--        AS Raw_Transaction_Rows,

--    COUNT_BIG(*)
--        AS Unique_Transaction_IDs,

--    SUM(Number_Of_Copies - 1)
--        AS Duplicate_Order_Rows_Removed

--FROM Transaction_Copies;



-- ============================================================================
-- BUSINESS QUESTION 11
-- How many raw rows have timestamps in UTC?
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Raw_Rows,

--    SUM(
--        CASE
--            WHEN RIGHT(
--                UPPER(TRIM(created_at)),
--                1
--            ) = 'Z'

--                THEN 1 ELSE 0
--        END
--    ) AS Raw_UTC_Timestamp_Rows,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN RIGHT(
--                    UPPER(TRIM(created_at)),
--                    1
--                ) = 'Z'

--                    THEN 1 ELSE 0
--            END
--        )
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS UTC_Row_Percentage

--FROM audit.raw_orders;



-- ============================================================================
-- BUSINESS QUESTION 12
-- Night orders per assigned user and relative lift.
-- Intention-to-treat population including zero-order users.
-- ============================================================================

--WITH User_Night_Orders AS
--(
--    SELECT
--        customer_id,

--        COUNT_BIG(*) AS Night_Orders

--    FROM analytics.vw_night_orders

--    GROUP BY customer_id
--),

--Assigned_Users AS
--(
--    SELECT
--        e.customer_id,

--        e.experiment_group,

--        COALESCE(n.Night_Orders, 0)
--            AS Night_Orders

--    FROM core.experiment_assignment AS e

--    LEFT JOIN User_Night_Orders AS n

--        ON e.customer_id = n.customer_id
--),

--Group_Metrics AS
--(
--    SELECT
--        experiment_group,

--        COUNT_BIG(*) AS Assigned_Users,

--        SUM(Night_Orders)
--            AS Total_Night_Orders,

--        AVG(
--            CAST(
--                Night_Orders AS DECIMAL(20,10)
--            )
--        ) AS Orders_Per_Assigned_User

--    FROM Assigned_Users

--    GROUP BY experiment_group
--),

--Experiment_Comparison AS
--(
--    SELECT

--        MAX(
--            CASE
--                WHEN experiment_group = 'free_delivery'

--                    THEN Assigned_Users
--            END
--        ) AS Treatment_Users,

--        MAX(
--            CASE
--                WHEN experiment_group = 'control'

--                    THEN Assigned_Users
--            END
--        ) AS Control_Users,

--        MAX(
--            CASE
--                WHEN experiment_group = 'free_delivery'

--                    THEN Total_Night_Orders
--            END
--        ) AS Treatment_Night_Orders,

--        MAX(
--            CASE
--                WHEN experiment_group = 'control'

--                    THEN Total_Night_Orders
--            END
--        ) AS Control_Night_Orders,

--        MAX(
--            CASE
--                WHEN experiment_group = 'free_delivery'

--                    THEN Orders_Per_Assigned_User
--            END
--        ) AS Treatment_Frequency,

--        MAX(
--            CASE
--                WHEN experiment_group = 'control'

--                    THEN Orders_Per_Assigned_User
--            END
--        ) AS Control_Frequency

--    FROM Group_Metrics
--)

--SELECT
--    Treatment_Users,

--    Control_Users,

--    Treatment_Night_Orders,

--    Control_Night_Orders,

--    CAST(
--        Treatment_Frequency
--        AS DECIMAL(18,6)
--    ) AS Free_Delivery_Orders_Per_User,

--    CAST(
--        Control_Frequency
--        AS DECIMAL(18,6)
--    ) AS Control_Orders_Per_User,

--    CAST(
--        Treatment_Frequency - Control_Frequency

--        AS DECIMAL(18,6)
--    ) AS Absolute_Lift,

--    CAST(
--        100.0 *
--        (
--            CAST(Treatment_Frequency AS DECIMAL(20,10))
--            /
--            NULLIF(
--                CAST(Control_Frequency AS DECIMAL(20,10)),
--                0
--            )
--            - 1
--        )

--        AS DECIMAL(18,4)
--    ) AS Relative_Lift_Percentage

--FROM Experiment_Comparison;



-- ============================================================================
-- STEP 15: CREATE OFFICIAL BUSINESS QUESTION REGISTRY
-- ============================================================================

--IF OBJECT_ID('reporting.business_questions', 'U') IS NULL
--BEGIN

--    CREATE TABLE reporting.business_questions
--    (
--        question_id TINYINT NOT NULL,

--        question_text NVARCHAR(1000) NOT NULL,

--        analytical_population NVARCHAR(500) NOT NULL,

--        sql_query NVARCHAR(MAX) NOT NULL,

--        CONSTRAINT PK_business_questions
--            PRIMARY KEY CLUSTERED (question_id),

--        CONSTRAINT CK_business_question_number
--            CHECK (question_id BETWEEN 1 AND 12)
--    );

--    PRINT 'Business question registry created successfully.';

--END;
--GO


-- ============================================================================
-- STEP 16: REGISTER OFFICIAL QUESTIONS AND EXECUTABLE SQL
-- ============================================================================

--BEGIN TRY

--    BEGIN TRANSACTION;

--    DECLARE @Questions TABLE
--    (
--        question_id TINYINT PRIMARY KEY,

--        question_text NVARCHAR(1000),

--        analytical_population NVARCHAR(500),

--        sql_query NVARCHAR(MAX)
--    );

--    INSERT INTO @Questions
--    (
--        question_id,
--        question_text,
--        analytical_population,
--        sql_query
--    )

--    VALUES

--    ---------------------------------------------------------------
--    -- QUESTION 01
--    ---------------------------------------------------------------

--    (
--        1,

--        N'How many delivered orders are there after cleaning (all 16 weeks)?',

--        N'All cleaned delivered orders',

--        N'SELECT CONVERT(NVARCHAR(100), COUNT_BIG(*)) AS Answer
--          FROM analytics.vw_delivered_orders;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 02
--    ---------------------------------------------------------------

--    (
--        2,

--        N'Net GMV (GMV minus refunds) by city since launch, ranked.',

--        N'Post-launch delivered orders',

--        N'WITH City_GMV AS
--          (
--              SELECT
--                  order_city,
--                  SUM(gmv - refund_amount) AS net_gmv
--              FROM analytics.vw_post_launch_orders
--              GROUP BY order_city
--          )
--          SELECT
--              STRING_AGG(
--                  CAST(
--                      CONCAT(
--                          order_city,
--                          N'' INR '',
--                          CAST(net_gmv AS DECIMAL(20,2))
--                      ) AS NVARCHAR(MAX)
--                  ),
--                  N'' | ''
--              ) WITHIN GROUP
--              (
--                  ORDER BY net_gmv DESC, order_city
--              ) AS Answer
--          FROM City_GMV;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 03
--    ---------------------------------------------------------------

--    (
--        3,

--        N'Share of orders since launch that are night orders (%).',

--        N'Post-launch delivered orders',

--        N'SELECT CONCAT(
--              CAST(
--                  100.0 * SUM(CAST(is_night AS INT))
--                  / NULLIF(COUNT_BIG(*), 0)
--                  AS DECIMAL(10,2)
--              ),
--              N''%''
--          ) AS Answer
--          FROM analytics.vw_post_launch_orders;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 04
--    ---------------------------------------------------------------

--    (
--        4,

--        N'Average order value (GMV) of night and of day orders since launch.',

--        N'Post-launch delivered orders',

--        N'SELECT CONCAT(
--              N''Night INR '',
--              CAST(
--                  AVG(CASE WHEN is_night = 1 THEN gmv END)
--                  AS DECIMAL(18,2)
--              ),
--              N'' | Day INR '',
--              CAST(
--                  AVG(CASE WHEN is_night = 0 THEN gmv END)
--                  AS DECIMAL(18,2)
--              )
--          ) AS Answer
--          FROM analytics.vw_post_launch_orders;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 05
--    ---------------------------------------------------------------

--    (
--        5,

--        N'On-time % (delivered within the promised minutes) for night and day orders since launch.',

--        N'Post-launch delivered orders',

--        N'SELECT CONCAT(
--              N''Night '',
--              CAST(
--                  100.0 * AVG(
--                      CASE WHEN is_night = 1 THEN
--                          CASE WHEN delivered_minutes <= promised_minutes
--                               THEN 1.0 ELSE 0.0 END
--                      END
--                  ) AS DECIMAL(10,2)
--              ),
--              N''% | Day '',
--              CAST(
--                  100.0 * AVG(
--                      CASE WHEN is_night = 0 THEN
--                          CASE WHEN delivered_minutes <= promised_minutes
--                               THEN 1.0 ELSE 0.0 END
--                      END
--                  ) AS DECIMAL(10,2)
--              ),
--              N''%''
--          ) AS Answer
--          FROM analytics.vw_post_launch_orders;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 06
--    ---------------------------------------------------------------

--    (
--        6,

--        N'Contribution margin per order for night and day orders since launch, including store-nights with no orders.',

--        N'Post-launch delivered orders and all eligible store-nights',

--        N'SELECT CONCAT(
--              N''Night INR '',
--              CAST(
--                  MAX(
--                      CASE WHEN is_night = 1
--                           THEN contribution_margin_per_order END
--                  ) AS DECIMAL(18,2)
--              ),
--              N'' | Day INR '',
--              CAST(
--                  MAX(
--                      CASE WHEN is_night = 0
--                           THEN contribution_margin_per_order END
--                  ) AS DECIMAL(18,2)
--              )
--          ) AS Answer
--          FROM analytics.vw_unit_economics_summary;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 07
--    ---------------------------------------------------------------

--    (
--        7,

--        N'Which city has the most negative contribution margin per night order?',

--        N'Post-launch night orders including eligible fixed store expenses',

--        N'SELECT TOP (1)
--              CONCAT(
--                  city,
--                  N'' INR '',
--                  CAST(cm_per_order AS DECIMAL(18,2))
--              ) AS Answer
--          FROM analytics.vw_city_night_profitability
--          WHERE night_orders > 0
--          ORDER BY cm_per_order ASC, city;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 08
--    ---------------------------------------------------------------

--    (
--        8,

--        N'Night repeat rate: of customers with a night order since launch, what % placed 2 or more?',

--        N'Customers with at least one delivered night order',

--        N'SELECT CONCAT(
--              CAST(
--                  100.0 *
--                  SUM(CAST(is_repeat_night_customer AS INT))
--                  / NULLIF(
--                      SUM(CAST(is_night_customer AS INT)),
--                      0
--                  )
--                  AS DECIMAL(10,2)
--              ),
--              N''%''
--          ) AS Answer
--          FROM analytics.vw_customer_activity;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 09
--    ---------------------------------------------------------------

--    (
--        9,

--        N'Refund rate (refunded GMV as % of GMV) for night and day orders since launch.',

--        N'Post-launch delivered orders',

--        N'SELECT CONCAT(
--              N''Night '',
--              CAST(
--                  100.0 *
--                  SUM(CASE WHEN is_night = 1 THEN refund_amount END)
--                  / NULLIF(
--                      SUM(CASE WHEN is_night = 1 THEN gmv END),
--                      0
--                  )
--                  AS DECIMAL(10,2)
--              ),
--              N''% | Day '',
--              CAST(
--                  100.0 *
--                  SUM(CASE WHEN is_night = 0 THEN refund_amount END)
--                  / NULLIF(
--                      SUM(CASE WHEN is_night = 0 THEN gmv END),
--                      0
--                  )
--                  AS DECIMAL(10,2)
--              ),
--              N''%''
--          ) AS Answer
--          FROM analytics.vw_post_launch_orders;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 10
--    ---------------------------------------------------------------

--    (
--        10,

--        N'How many duplicate order rows did you remove?',

--        N'Original raw transactions before deduplication',

--        N'SELECT CONVERT(
--              NVARCHAR(100),
--              COUNT_BIG(*) - COUNT_BIG(DISTINCT order_id)
--          ) AS Answer
--          FROM audit.raw_orders;'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 11
--    ---------------------------------------------------------------

--    (
--        11,

--        N'How many raw rows have timestamps in UTC?',

--        N'Original raw transactions before timezone conversion',

--        N'SELECT CONVERT(
--              NVARCHAR(100),
--              COUNT_BIG(*)
--          ) AS Answer
--          FROM audit.raw_orders
--          WHERE RIGHT(
--              UPPER(TRIM(created_at)),
--              1
--          ) = ''Z'';'
--    ),

--    ---------------------------------------------------------------
--    -- QUESTION 12
--    ---------------------------------------------------------------

--    (
--        12,

--        N'Experiment: night orders per assigned user in the free-delivery and control groups since launch, and the % lift.',

--        N'All randomized users including zero-order users',

--        N'WITH Frequencies AS
--          (
--              SELECT
--                  experiment_group,
--                  AVG(
--                      CAST(night_orders AS DECIMAL(20,10))
--                  ) AS frequency
--              FROM analytics.vw_experiment_population
--              GROUP BY experiment_group
--          ),
--          Comparison AS
--          (
--              SELECT
--                  CAST(
--                      MAX(
--                          CASE WHEN experiment_group = ''free_delivery''
--                          THEN frequency END
--                      ) AS DECIMAL(20,10)
--                  ) AS treatment,
--                  CAST(
--                      MAX(
--                          CASE WHEN experiment_group = ''control''
--                          THEN frequency END
--                      ) AS DECIMAL(20,10)
--                  ) AS control
--              FROM Frequencies
--          )
--          SELECT CONCAT(
--              N''Free delivery '',
--              CAST(treatment AS DECIMAL(18,6)),
--              N'' | Control '',
--              CAST(control AS DECIMAL(18,6)),
--              N'' | Lift '',
--              CAST(
--                  100.0 * (
--                      treatment / NULLIF(control, 0) - 1
--                  ) AS DECIMAL(18,4)
--              ),
--              N''%''
--          ) AS Answer
--          FROM Comparison;'
--    );

--    ---------------------------------------------------------------
--    -- Update existing question definitions
--    ---------------------------------------------------------------

--    UPDATE target

--    SET
--        target.question_text = source.question_text,

--        target.analytical_population =
--            source.analytical_population,

--        target.sql_query = source.sql_query

--    FROM reporting.business_questions AS target

--    INNER JOIN @Questions AS source

--        ON target.question_id = source.question_id;

--    ---------------------------------------------------------------
--    -- Insert missing question definitions
--    ---------------------------------------------------------------

--    INSERT INTO reporting.business_questions
--    (
--        question_id,
--        question_text,
--        analytical_population,
--        sql_query
--    )

--    SELECT
--        q.question_id,

--        q.question_text,

--        q.analytical_population,

--        q.sql_query

--    FROM @Questions AS q

--    WHERE NOT EXISTS
--    (
--        SELECT 1

--        FROM reporting.business_questions AS b

--        WHERE b.question_id = q.question_id
--    );

--    IF
--    (
--        SELECT COUNT_BIG(*)
--        FROM reporting.business_questions
--    ) <> 12

--    BEGIN
--        THROW 56001, 'Business question count mismatch.', 1;
--    END;

--    COMMIT TRANSACTION;

--    PRINT 'All 12 business questions registered successfully.';

--END TRY

--BEGIN CATCH

--    IF @@TRANCOUNT > 0
--        ROLLBACK TRANSACTION;

--    THROW;

--END CATCH;
--GO



-- ============================================================================
-- STEP 17: CREATE BUSINESS ANSWER TABLE
-- ============================================================================

--IF OBJECT_ID('reporting.business_answers', 'U') IS NULL
--BEGIN

--    CREATE TABLE reporting.business_answers
--    (
--        question_id TINYINT NOT NULL,

--        calculated_answer NVARCHAR(2000) NOT NULL,

--        executed_sql NVARCHAR(MAX) NOT NULL,

--        calculated_at DATETIME2(0) NOT NULL,

--        CONSTRAINT PK_business_answers
--            PRIMARY KEY CLUSTERED (question_id),

--        CONSTRAINT FK_business_answers_question

--            FOREIGN KEY (question_id)

--            REFERENCES reporting.business_questions(question_id)
--    );

--    PRINT 'Business answer table created successfully.';

--END;
--GO



-- ============================================================================
-- STEP 18: AUTOMATED BUSINESS ANSWER REFRESH PROCEDURE
-- ============================================================================

--CREATE OR ALTER PROCEDURE reporting.usp_refresh_business_answers

--AS

--BEGIN

--    SET NOCOUNT ON;

--    SET XACT_ABORT ON;

--    DECLARE @QuestionID TINYINT;

--    DECLARE @SQL NVARCHAR(MAX);

--    DECLARE @Answer NVARCHAR(2000);

--    DECLARE @ExecutedAt DATETIME2(0) = SYSUTCDATETIME();

--    CREATE TABLE #QueryResult
--    (
--        Answer NVARCHAR(2000)
--    );

--    CREATE TABLE #CalculatedAnswers
--    (
--        question_id TINYINT PRIMARY KEY,

--        calculated_answer NVARCHAR(2000) NOT NULL,

--        executed_sql NVARCHAR(MAX) NOT NULL
--    );

--    BEGIN TRY

--        IF
--        (
--            SELECT COUNT_BIG(*)
--            FROM reporting.business_questions
--        ) <> 12

--        BEGIN
--            THROW 56002, 'Expected 12 registered questions.', 1;
--        END;

--        SET @QuestionID = 1;

--        WHILE @QuestionID <= 12
--        BEGIN

--            SET @SQL = NULL;

--            SET @Answer = NULL;

--            DELETE FROM #QueryResult;

--            SELECT
--                @SQL = sql_query

--            FROM reporting.business_questions

--            WHERE question_id = @QuestionID;

--            IF @SQL IS NULL
--            BEGIN

--                THROW 56003, 'Missing registered SQL query.', 1;

--            END;

--            INSERT INTO #QueryResult
--            (
--                Answer
--            )

--            EXEC sys.sp_executesql @SQL;

--            IF
--            (
--                SELECT COUNT_BIG(*)
--                FROM #QueryResult
--            ) <> 1

--            BEGIN

--                THROW 56004, 'Question must return exactly one answer.', 1;

--            END;

--            SELECT
--                @Answer = Answer

--            FROM #QueryResult;

--            IF NULLIF(TRIM(@Answer), '') IS NULL
--            BEGIN

--                THROW 56005, 'Question returned an empty answer.', 1;

--            END;

--            INSERT INTO #CalculatedAnswers
--            (
--                question_id,
--                calculated_answer,
--                executed_sql
--            )

--            VALUES
--            (
--                @QuestionID,
--                @Answer,
--                @SQL
--            );

--            SET @QuestionID = @QuestionID + 1;

--        END;

--        BEGIN TRANSACTION;

--        UPDATE target

--        SET
--            target.calculated_answer =
--                source.calculated_answer,

--            target.executed_sql =
--                source.executed_sql,

--            target.calculated_at =
--                @ExecutedAt

--        FROM reporting.business_answers AS target

--        INNER JOIN #CalculatedAnswers AS source

--            ON target.question_id = source.question_id;

--        INSERT INTO reporting.business_answers
--        (
--            question_id,
--            calculated_answer,
--            executed_sql,
--            calculated_at
--        )

--        SELECT
--            s.question_id,

--            s.calculated_answer,

--            s.executed_sql,

--            @ExecutedAt

--        FROM #CalculatedAnswers AS s

--        WHERE NOT EXISTS
--        (
--            SELECT 1

--            FROM reporting.business_answers AS t

--            WHERE t.question_id = s.question_id
--        );

--        IF
--        (
--            SELECT COUNT_BIG(*)
--            FROM reporting.business_answers
--        ) <> 12

--        BEGIN

--            THROW 56006, 'Answer table reconciliation failed.', 1;

--        END;

--        COMMIT TRANSACTION;

--        PRINT 'All 12 business answers refreshed successfully.';

--    END TRY

--    BEGIN CATCH

--        IF @@TRANCOUNT > 0
--            ROLLBACK TRANSACTION;

--        SELECT
--            @QuestionID AS Failed_Question,

--            ERROR_NUMBER() AS Error_Number,

--            ERROR_LINE() AS Error_Line,

--            ERROR_MESSAGE() AS Error_Message;

--        THROW;

--    END CATCH;

--END;
--GO



-- ============================================================================
-- STEP 19: EXECUTE BUSINESS ANSWER REFRESH
-- ============================================================================

--EXEC reporting.usp_refresh_business_answers;
--GO


-- ============================================================================
-- STEP 20: OFFICIAL BUSINESS ANSWER TABLE
-- ============================================================================

--CREATE OR ALTER VIEW reporting.vw_business_answer_table

--AS

--SELECT
--    q.question_id AS Question_Number,

--    CONCAT(
--        'Q',
--        RIGHT(
--            '0' + CAST(q.question_id AS VARCHAR(2)),
--            2
--        )
--    ) AS Question_ID,

--    q.question_text AS Business_Question,

--    q.analytical_population AS Analytical_Population,

--    a.calculated_answer AS Answer,

--    a.executed_sql AS SQL_Query,

--    a.calculated_at AS Calculated_At_UTC,

--    CASE
--        WHEN a.question_id IS NULL
--            THEN 'NOT CALCULATED'

--        WHEN NULLIF(
--            TRIM(a.calculated_answer),
--            ''
--        ) IS NULL
--            THEN 'EMPTY ANSWER'

--        WHEN a.executed_sql <> q.sql_query
--            THEN 'REFRESH REQUIRED'

--        ELSE 'CALCULATED'

--    END AS Calculation_Status

--FROM reporting.business_questions AS q

--LEFT JOIN reporting.business_answers AS a

--    ON q.question_id = a.question_id;
--GO



-- Execute the official answer table
--SELECT
--    Question_ID,

--    Business_Question,

--    Analytical_Population,

--    Answer,

--    SQL_Query,

--    Calculation_Status

--FROM reporting.vw_business_answer_table

--ORDER BY Question_Number;


-- ============================================================================
-- STEP 21: COMPACT BUSINESS ANSWER SUMMARY
-- ============================================================================

--SELECT
--    Question_ID,

--    Business_Question,

--    Answer,

--    Calculation_Status

--FROM reporting.vw_business_answer_table

--ORDER BY Question_Number;



-- ============================================================================
-- STEP 22: OFFICIAL ANSWER REGRESSION VALIDATION
-- ============================================================================

--WITH Expected_Answers AS
--(
--    SELECT
--        question_id,

--        expected_answer

--    FROM
--    (
--        VALUES

--        (
--            1,
--            N'316981'
--        ),

--        (
--            2,
--            N'Bengaluru INR 32123771.74 | Mumbai INR 29164027.49 | Gurugram INR 17017372.66 | Hyderabad INR 16815852.52'
--        ),

--        (
--            3,
--            N'16.89%'
--        ),

--        (
--            4,
--            N'Night INR 475.08 | Day INR 575.30'
--        ),

--        (
--            5,
--            N'Night 80.31% | Day 66.58%'
--        ),

--        (
--            6,
--            N'Night INR -21.52 | Day INR 97.17'
--        ),

--        (
--            7,
--            N'Hyderabad INR -52.14'
--        ),

--        (
--            8,
--            N'85.72%'
--        ),

--        (
--            9,
--            N'Night 2.72% | Day 1.81%'
--        ),

--        (
--            10,
--            N'3702'
--        ),

--        (
--            11,
--            N'102224'
--        ),

--        (
--            12,
--            N'Free delivery 0.746706 | Control 0.650129 | Lift 14.8550%'
--        )

--    ) AS Benchmark(question_id, expected_answer)
--)

--SELECT
--    e.question_id AS Question_Number,

--    e.expected_answer AS Expected_Answer,

--    a.calculated_answer AS Calculated_Answer,

--    CASE
--        WHEN a.question_id IS NULL
--            THEN 'MISSING'

--        WHEN TRIM(e.expected_answer)
--             = TRIM(a.calculated_answer)

--            THEN 'PASS'

--        ELSE 'REVIEW'

--    END AS Validation_Status

--FROM Expected_Answers AS e

--LEFT JOIN reporting.business_answers AS a

--    ON e.question_id = a.question_id

--ORDER BY e.question_id;



-- ============================================================================
-- STEP 24: REPORTING SCHEMA INVENTORY
-- ============================================================================

--SELECT
--    s.name AS Schema_Name,

--    o.name AS Object_Name,

--    o.type_desc AS Object_Type,

--    o.create_date AS Created_At

--FROM sys.objects AS o

--INNER JOIN sys.schemas AS s

--    ON o.schema_id = s.schema_id

--WHERE s.name = 'reporting'

--  AND o.[type] IN ('U', 'V', 'P')

--ORDER BY
--    o.type_desc,
--    o.name;


