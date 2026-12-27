/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Randomized Experiment Analysis
 SCRIPT        : 13_Experiment_Analysis.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 BUSINESS OBJECTIVE
 -------------------------------------------------------------------------------
 Evaluate whether waiving night delivery fees increases customer conversion,
 order frequency, basket value and contribution margin.

 EXPERIMENT DESIGN
 -------------------------------------------------------------------------------
 Randomization Unit : Customer
 Treatment          : Free Night Delivery
 Control            : Standard Night Delivery Fee
 Expected Split     : 50:50
 Assigned Customers : 42,000

 BASELINE PERIOD
 -------------------------------------------------------------------------------
 03 August 2026 to 27 September 2026

 EXPERIMENT PERIOD
 -------------------------------------------------------------------------------
 28 September 2026 to 22 November 2026

 ANALYTICAL METHODOLOGY
 -------------------------------------------------------------------------------
 - Intention-to-treat analysis
 - Preserve zero-order assigned customers
 - Validate treatment implementation
 - Assess pre-experiment balance
 - Calculate conversion and frequency
 - Calculate aggregate AOV
 - Calculate financial contribution per assigned user
 - Evaluate weekly treatment effect persistence
 - Prepare customer-level statistical analysis datasets

 STATISTICAL VALIDATION
 -------------------------------------------------------------------------------
 Statistical tests, confidence intervals, bootstrap validation and novelty
 effect inference will be independently performed in Google Colab.

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--GO


-- ============================================================================
-- STEP 2: EXPERIMENT ASSIGNMENT INTEGRITY
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Assignments,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Assigned_Customers,

--    COUNT_BIG(*) - COUNT(DISTINCT customer_id)
--        AS Duplicate_Assignments,

--    COUNT(DISTINCT experiment_group)
--        AS Experiment_Groups,

--    COUNT(DISTINCT assigned_at)
--        AS Unique_Assignment_Dates,

--    MIN(assigned_at)
--        AS Earliest_Assignment,

--    MAX(assigned_at)
--        AS Latest_Assignment,

--    SUM(
--        CASE
--            WHEN experiment_group IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Group_Assignments,

--    SUM(
--        CASE
--            WHEN experiment_group = 'free_delivery'
--             AND is_treatment <> 1

--                THEN 1

--            WHEN experiment_group = 'control'
--             AND is_treatment <> 0

--                THEN 1

--            ELSE 0

--        END
--    ) AS Treatment_Flag_Mismatch

--FROM core.experiment_assignment;



-- ============================================================================
-- STEP 3: RANDOMIZATION DISTRIBUTION
-- ============================================================================

--WITH Group_Allocation AS
--(
--    SELECT
--        experiment_group,

--        is_treatment,

--        COUNT_BIG(*) AS Assigned_Users

--    FROM core.experiment_assignment

--    GROUP BY
--        experiment_group,
--        is_treatment
--)

--SELECT
--    experiment_group,

--    Assigned_Users,

--    CAST(
--        SUM(Assigned_Users) OVER () * 0.50

--        AS DECIMAL(18,2)
--    ) AS Expected_Users,

--    CAST(
--        Assigned_Users
--        - SUM(Assigned_Users) OVER () * 0.50

--        AS DECIMAL(18,2)
--    ) AS Allocation_Difference,

--    CAST(
--        100.0 * Assigned_Users
--        /
--        SUM(Assigned_Users) OVER ()

--        AS DECIMAL(10,4)
--    ) AS Actual_Allocation_Percentage,

--    CAST(
--        100.0 * Assigned_Users
--        /
--        SUM(Assigned_Users) OVER ()
--        - 50.0

--        AS DECIMAL(10,4)
--    ) AS Percentage_Point_Deviation

--FROM Group_Allocation

--ORDER BY is_treatment DESC;


-- ============================================================================
-- STEP 4: SAMPLE RATIO MISMATCH CHI-SQUARE STATISTIC
-- ============================================================================

--WITH Observed_Counts AS
--(
--    SELECT
--        experiment_group,

--        COUNT_BIG(*) AS Observed_Users

--    FROM core.experiment_assignment

--    GROUP BY experiment_group
--),

--Expected_Counts AS
--(
--    SELECT
--        experiment_group,

--        Observed_Users,

--        SUM(Observed_Users) OVER () * 0.50
--            AS Expected_Users

--    FROM Observed_Counts
--),

--Chi_Square_Components AS
--(
--    SELECT
--        experiment_group,

--        Observed_Users,

--        Expected_Users,

--        POWER(
--            CAST(
--                Observed_Users - Expected_Users
--                AS FLOAT
--            ),
--            2
--        )
--        / NULLIF(Expected_Users, 0)
--            AS Chi_Square_Component

--    FROM Expected_Counts
--)

--SELECT
--    SUM(Observed_Users) AS Total_Users,

--    COUNT_BIG(*) AS Groups,

--    COUNT_BIG(*) - 1 AS Degrees_Of_Freedom,

--    CAST(
--        SUM(Chi_Square_Component)

--        AS DECIMAL(18,8)
--    ) AS Chi_Square_Statistic

--FROM Chi_Square_Components;


-- ============================================================================
-- STEP 5: CITY LEVEL RANDOMIZATION BALANCE
-- ============================================================================

--WITH City_Allocation AS
--(
--    SELECT
--        c.customer_city,

--        COUNT_BIG(*) AS Total_Users,

--        SUM(
--            CASE WHEN e.is_treatment = 1
--                THEN 1 ELSE 0 END
--        ) AS Treatment_Users,

--        SUM(
--            CASE WHEN e.is_treatment = 0
--                THEN 1 ELSE 0 END
--        ) AS Control_Users

--    FROM core.experiment_assignment AS e

--    INNER JOIN core.dim_customers AS c

--        ON e.customer_id = c.customer_id

--    GROUP BY c.customer_city
--)

--SELECT
--    customer_city,

--    Total_Users,

--    Treatment_Users,

--    Control_Users,

--    CAST(
--        100.0 * Treatment_Users
--        / NULLIF(Total_Users, 0)

--        AS DECIMAL(10,2)
--    ) AS Treatment_Percentage,

--    CAST(
--        100.0 * Control_Users
--        / NULLIF(Total_Users, 0)

--        AS DECIMAL(10,2)
--    ) AS Control_Percentage,

--    CAST(
--        100.0 * Treatment_Users
--        / NULLIF(Total_Users, 0)
--        - 50.0

--        AS DECIMAL(10,2)
--    ) AS Deviation_From_Expected_PP

--FROM City_Allocation

--ORDER BY customer_city;



-- ============================================================================
-- STEP 6: TREATMENT IMPLEMENTATION AND COMPLIANCE
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Night_Orders,

--    SUM(
--        CASE
--            WHEN delivery_fee = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Free_Delivery_Orders,

--    SUM(
--        CASE
--            WHEN delivery_fee > 0
--                THEN 1 ELSE 0
--        END
--    ) AS Paid_Delivery_Orders,

--    MIN(delivery_fee) AS Minimum_Fee,

--    MAX(delivery_fee) AS Maximum_Fee,

--    CAST(
--        AVG(delivery_fee)
--        AS DECIMAL(18,2)
--    ) AS Average_Fee,

--    SUM(delivery_fee) AS Total_Fee_Collected,

--    SUM(
--        CASE
--            WHEN experiment_group = 'free_delivery'
--             AND delivery_fee <> 0

--                THEN 1

--            WHEN experiment_group = 'control'
--             AND delivery_fee <> 25

--                THEN 1

--            ELSE 0
--        END
--    ) AS Unexpected_Fee_Orders,

--    SUM(
--        CASE
--            WHEN order_date < assigned_at
--                THEN 1 ELSE 0
--        END
--    ) AS Orders_Before_Assignment

--FROM analytics.vw_night_orders

--GROUP BY experiment_group

--ORDER BY experiment_group;



-- ============================================================================
-- STEP 7: EXPERIMENT CONTAMINATION VALIDATION
-- ============================================================================

--SELECT
--    launch_period,

--    time_segment,

--    experiment_group,

--    COUNT_BIG(*) AS Delivered_Orders,

--    SUM(
--        CASE
--            WHEN delivery_fee = 0
--                THEN 1 ELSE 0
--        END
--    ) AS Zero_Fee_Orders,

--    SUM(
--        CASE
--            WHEN is_post_launch = 0
--             AND delivery_fee = 0

--                THEN 1 ELSE 0
--        END
--    ) AS Pre_Launch_Free_Delivery,

--    SUM(
--        CASE
--            WHEN is_post_launch = 1
--             AND is_night = 0
--             AND delivery_fee = 0

--                THEN 1 ELSE 0
--        END
--    ) AS Daytime_Free_Delivery,

--    SUM(
--        CASE
--            WHEN is_post_launch = 1
--             AND is_night = 1
--             AND is_treatment = 0
--             AND delivery_fee = 0

--                THEN 1 ELSE 0
--        END
--    ) AS Control_Night_Free_Delivery,

--    SUM(
--        CASE
--            WHEN is_post_launch = 1
--             AND is_night = 1
--             AND is_treatment = 1
--             AND delivery_fee > 0

--                THEN 1 ELSE 0
--        END
--    ) AS Treatment_Night_Charged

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
-- STEP 8: MASTER USER LEVEL EXPERIMENT DATASET
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_experiment_user_metrics

--AS

--WITH Night_Economics AS
--(
--    SELECT
--        customer_id,

--        SUM(goods_margin)
--            AS night_goods_margin,

--        SUM(net_revenue)
--            AS night_net_revenue,

--        SUM(packaging_cost)
--            AS night_packaging_cost,

--        SUM(variable_contribution_margin)
--            AS night_variable_cm,

--        SUM(allocated_night_store_cost)
--            AS night_allocated_store_cost,

--        SUM(contribution_margin)
--            AS night_allocated_cm,

--        SUM(refund_adjusted_variable_cm)
--            AS night_refund_adjusted_variable_cm,

--        SUM(refund_adjusted_contribution_margin)
--            AS night_refund_adjusted_allocated_cm,

--        SUM(CAST(on_time AS INT))
--            AS night_on_time_orders,

--        SUM(CAST(is_refunded AS INT))
--            AS night_refunded_orders,

--        COUNT(DISTINCT order_date)
--            AS active_night_dates,

--        COUNT(DISTINCT experiment_week)
--            AS active_night_weeks,

--        MIN(order_date)
--            AS first_night_order_date,

--        MAX(order_date)
--            AS last_night_order_date

--    FROM analytics.vw_order_economics

--    WHERE is_night = 1

--    GROUP BY customer_id
--),

--Day_Economics AS
--(
--    SELECT
--        customer_id,

--        SUM(variable_contribution_margin)
--            AS day_variable_cm,

--        SUM(refund_adjusted_variable_cm)
--            AS day_refund_adjusted_variable_cm

--    FROM analytics.vw_order_economics

--    WHERE is_night = 0

--    GROUP BY customer_id
--),

--Baseline_Activity AS
--(
--    SELECT
--        customer_id,

--        COUNT(DISTINCT order_date)
--            AS baseline_active_days,

--        SUM(discount)
--            AS baseline_discount,

--        SUM(refund_amount)
--            AS baseline_refund,

--        SUM(delivery_fee)
--            AS baseline_delivery_fee,

--        SUM(
--            CASE WHEN is_night = 0
--                THEN 1 ELSE 0 END
--        ) AS baseline_day_orders

--    FROM analytics.vw_delivered_orders

--    WHERE is_post_launch = 0

--    GROUP BY customer_id
--)

--SELECT

--    ---------------------------------------------------------------
--    -- 01. Assignment attributes
--    ---------------------------------------------------------------

--    e.customer_id,

--    e.experiment_group,

--    CAST(e.is_treatment AS INT)
--        AS is_treatment,

--    e.assigned_at,

--    e.customer_city,

--    e.signup_date,

--    e.tenure_at_launch_days,

--    ---------------------------------------------------------------
--    -- 02. Pre-experiment characteristics
--    ---------------------------------------------------------------

--    CAST(e.baseline_active AS INT)
--        AS baseline_active,

--    e.baseline_orders,

--    e.baseline_gmv,

--    e.baseline_net_gmv,

--    COALESCE(b.baseline_active_days, 0)
--        AS baseline_active_days,

--    COALESCE(b.baseline_discount, 0)
--        AS baseline_discount,

--    COALESCE(b.baseline_refund, 0)
--        AS baseline_refund,

--    COALESCE(b.baseline_delivery_fee, 0)
--        AS baseline_delivery_fee,

--    COALESCE(b.baseline_day_orders, 0)
--        AS baseline_day_orders,

--    ---------------------------------------------------------------
--    -- 03. Post-launch overall activity
--    ---------------------------------------------------------------

--    CAST(e.post_launch_converted AS INT)
--        AS post_launch_converted,

--    e.post_launch_orders,

--    e.post_launch_gmv,

--    ---------------------------------------------------------------
--    -- 04. Experiment conversion and frequency
--    ---------------------------------------------------------------

--    CAST(e.night_converted AS INT)
--        AS night_converted,

--    CAST(e.night_repeat_customer AS INT)
--        AS night_repeat_customer,

--    e.night_orders,

--    e.day_orders,

--    e.day_gmv,

--    ---------------------------------------------------------------
--    -- 05. Night financial metrics
--    ---------------------------------------------------------------

--    e.night_gmv,

--    e.night_discount,

--    e.night_delivery_fee,

--    e.night_refund,

--    e.night_net_gmv,

--    e.night_rider_cost,

--    COALESCE(n.night_goods_margin, 0)
--        AS night_goods_margin,

--    COALESCE(n.night_net_revenue, 0)
--        AS night_net_revenue,

--    COALESCE(n.night_packaging_cost, 0)
--        AS night_packaging_cost,

--    COALESCE(n.night_variable_cm, 0)
--        AS night_variable_cm,

--    COALESCE(n.night_allocated_store_cost, 0)
--        AS night_allocated_store_cost,

--    COALESCE(n.night_allocated_cm, 0)
--        AS night_allocated_cm,

--    COALESCE(n.night_refund_adjusted_variable_cm, 0)
--        AS night_refund_adjusted_variable_cm,

--    COALESCE(n.night_refund_adjusted_allocated_cm, 0)
--        AS night_refund_adjusted_allocated_cm,

--    ---------------------------------------------------------------
--    -- 06. Daytime and total contribution
--    ---------------------------------------------------------------

--    COALESCE(d.day_variable_cm, 0)
--        AS day_variable_cm,

--    CAST(
--        COALESCE(n.night_variable_cm, 0)

--        AS DECIMAL(24,8)
--    )
--    +
--    CAST(
--        COALESCE(d.day_variable_cm, 0)

--        AS DECIMAL(24,8)
--    ) AS total_post_launch_variable_cm,

--    CAST(
--        COALESCE(n.night_refund_adjusted_variable_cm, 0)

--        AS DECIMAL(24,8)
--    )
--    +
--    CAST(
--        COALESCE(d.day_refund_adjusted_variable_cm, 0)

--        AS DECIMAL(24,8)
--    ) AS total_refund_adjusted_variable_cm,

--    ---------------------------------------------------------------
--    -- 07. Operational and retention attributes
--    ---------------------------------------------------------------

--    COALESCE(n.night_on_time_orders, 0)
--        AS night_on_time_orders,

--    COALESCE(n.night_refunded_orders, 0)
--        AS night_refunded_orders,

--    COALESCE(n.active_night_dates, 0)
--        AS active_night_dates,

--    COALESCE(n.active_night_weeks, 0)
--        AS active_night_weeks,

--    n.first_night_order_date,

--    n.last_night_order_date,

--    ---------------------------------------------------------------
--    -- 08. Customer behaviour changes
--    ---------------------------------------------------------------

--    e.day_orders
--        - COALESCE(b.baseline_day_orders, 0)
--        AS daytime_order_change,

--    e.post_launch_orders
--        - e.baseline_orders
--        AS total_order_change

--FROM analytics.vw_experiment_population AS e

--LEFT JOIN Night_Economics AS n

--    ON e.customer_id = n.customer_id

--LEFT JOIN Day_Economics AS d

--    ON e.customer_id = d.customer_id

--LEFT JOIN Baseline_Activity AS b

--    ON e.customer_id = b.customer_id;
--GO


-- ============================================================================
-- STEP 9: USER LEVEL EXPERIMENT DATASET VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Records,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Customers,

--    COUNT_BIG(*) - COUNT(DISTINCT customer_id)
--        AS Duplicate_Customers,

--    SUM(is_treatment)
--        AS Treatment_Users,

--    SUM(
--        CASE WHEN is_treatment = 0
--            THEN 1 ELSE 0 END
--    ) AS Control_Users,

--    SUM(night_converted)
--        AS Converted_Night_Users,

--    SUM(
--        CASE WHEN night_orders = 0
--            THEN 1 ELSE 0 END
--    ) AS Zero_Night_Order_Users,

--    SUM(night_repeat_customer)
--        AS Repeat_Night_Users,

--    SUM(night_orders)
--        AS Total_Night_Orders,

--    SUM(day_orders)
--        AS Total_Day_Orders,

--    SUM(post_launch_orders)
--        AS Total_Post_Launch_Orders,

--    SUM(
--        CASE
--            WHEN night_orders = 0
--             AND night_variable_cm <> 0

--                THEN 1 ELSE 0
--        END
--    ) AS Zero_Order_Financial_Mismatch,

--    SUM(
--        CASE
--            WHEN night_orders + day_orders
--                 <> post_launch_orders

--                THEN 1 ELSE 0
--        END
--    ) AS Order_Count_Mismatch,

--    SUM(
--        CASE
--            WHEN night_converted <>
--                CASE
--                    WHEN night_orders > 0
--                        THEN 1 ELSE 0
--                END

--                THEN 1 ELSE 0
--        END
--    ) AS Conversion_Mismatch

--FROM analytics.vw_experiment_user_metrics;


-- ============================================================================
-- STEP 10: PRE-EXPERIMENT BASELINE CHARACTERISTICS
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Assigned_Users,

--    CAST(
--        AVG(
--            CAST(
--                tenure_at_launch_days AS DECIMAL(18,4)
--            )
--        )
--        AS DECIMAL(18,4)
--    ) AS Average_Customer_Tenure,

--    CAST(
--        STDEV(
--            CAST(tenure_at_launch_days AS FLOAT)
--        )
--        AS DECIMAL(18,4)
--    ) AS Tenure_Standard_Deviation,

--    CAST(
--        100.0 * AVG(
--            CAST(baseline_active AS DECIMAL(18,8))
--        )
--        AS DECIMAL(10,4)
--    ) AS Baseline_Active_Percentage,

--    CAST(
--        AVG(
--            CAST(baseline_orders AS DECIMAL(18,8))
--        )
--        AS DECIMAL(18,4)
--    ) AS Baseline_Orders_Per_User,

--    CAST(
--        AVG(baseline_gmv)
--        AS DECIMAL(18,2)
--    ) AS Baseline_GMV_Per_User,

--    CAST(
--        AVG(baseline_net_gmv)
--        AS DECIMAL(18,2)
--    ) AS Baseline_Net_GMV_Per_User,

--    CAST(
--        AVG(
--            CAST(baseline_active_days AS DECIMAL(18,8))
--        )
--        AS DECIMAL(18,4)
--    ) AS Baseline_Active_Days,

--    CAST(
--        AVG(baseline_discount)
--        AS DECIMAL(18,2)
--    ) AS Baseline_Discount_Per_User,

--    CAST(
--        SUM(baseline_gmv)
--        / NULLIF(SUM(baseline_orders), 0)

--        AS DECIMAL(18,2)
--    ) AS Baseline_AOV

--FROM analytics.vw_experiment_user_metrics

--GROUP BY experiment_group

--ORDER BY experiment_group;


-- ============================================================================
-- STEP 11: STANDARDIZED MEAN DIFFERENCE
-- ============================================================================

--WITH Baseline_Metrics AS
--(
--    SELECT
--        e.is_treatment,

--        v.Metric_Name,

--        v.Metric_Value

--    FROM analytics.vw_experiment_user_metrics AS e

--    CROSS APPLY
--    (
--        VALUES

--        (
--            'Customer Tenure',
--            CAST(e.tenure_at_launch_days AS FLOAT)
--        ),

--        (
--            'Baseline Active',
--            CAST(e.baseline_active AS FLOAT)
--        ),

--        (
--            'Baseline Orders',
--            CAST(e.baseline_orders AS FLOAT)
--        ),

--        (
--            'Baseline GMV',
--            CAST(e.baseline_gmv AS FLOAT)
--        ),

--        (
--            'Baseline Net GMV',
--            CAST(e.baseline_net_gmv AS FLOAT)
--        ),

--        (
--            'Baseline Active Days',
--            CAST(e.baseline_active_days AS FLOAT)
--        ),

--        (
--            'Baseline Discount',
--            CAST(e.baseline_discount AS FLOAT)
--        ),

--        (
--            'Baseline Refund',
--            CAST(e.baseline_refund AS FLOAT)
--        )

--    ) AS v(Metric_Name, Metric_Value)
--),

--Group_Statistics AS
--(
--    SELECT
--        Metric_Name,

--        is_treatment,

--        AVG(Metric_Value) AS Group_Mean,

--        VAR(Metric_Value) AS Group_Variance,

--        COUNT_BIG(Metric_Value) AS Sample_Size

--    FROM Baseline_Metrics

--    GROUP BY
--        Metric_Name,
--        is_treatment
--),

--Comparison AS
--(
--    SELECT
--        t.Metric_Name,

--        t.Group_Mean AS Treatment_Mean,

--        c.Group_Mean AS Control_Mean,

--        t.Sample_Size AS Treatment_N,

--        c.Sample_Size AS Control_N,

--        (
--            t.Group_Mean - c.Group_Mean
--        )
--        /
--        NULLIF(
--            SQRT(
--                (
--                    t.Group_Variance
--                    + c.Group_Variance
--                ) / 2.0
--            ),
--            0
--        ) AS SMD

--    FROM Group_Statistics AS t

--    INNER JOIN Group_Statistics AS c

--        ON t.Metric_Name = c.Metric_Name

--    WHERE t.is_treatment = 1

--      AND c.is_treatment = 0
--)

--SELECT
--    Metric_Name,

--    CAST(
--        Treatment_Mean AS DECIMAL(18,4)
--    ) AS Treatment_Mean,

--    CAST(
--        Control_Mean AS DECIMAL(18,4)
--    ) AS Control_Mean,

--    CAST(
--        Treatment_Mean - Control_Mean
--        AS DECIMAL(18,4)
--    ) AS Mean_Difference,

--    CAST(
--        SMD AS DECIMAL(18,6)
--    ) AS Standardized_Mean_Difference,

--    CAST(
--        ABS(SMD) AS DECIMAL(18,6)
--    ) AS Absolute_SMD,

--    CASE
--        WHEN SMD IS NULL
--            THEN 'CHECK VARIANCE'

--        WHEN ABS(SMD) < 0.05
--            THEN 'VERY SMALL'

--        WHEN ABS(SMD) < 0.10
--            THEN 'SMALL'

--        WHEN ABS(SMD) < 0.20
--            THEN 'REVIEW'

--        ELSE 'MATERIAL IMBALANCE'

--    END AS Balance_Assessment

--FROM Comparison

--ORDER BY ABS(SMD) DESC;



-- ============================================================================
-- STEP 12: NIGHT CONVERSION ANALYSIS
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Assigned_Users,

--    SUM(night_converted)
--        AS Converted_Users,

--    COUNT_BIG(*) - SUM(night_converted)
--        AS Non_Converted_Users,

--    CAST(
--        100.0 * SUM(night_converted)
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,4)
--    ) AS Conversion_Percentage

--FROM analytics.vw_experiment_user_metrics

--GROUP BY experiment_group

--ORDER BY experiment_group;



-- ============================================================================
-- STEP 13: NIGHT ORDER FREQUENCY ANALYSIS
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Assigned_Users,

--    SUM(night_converted)
--        AS Night_Customers,

--    SUM(night_orders)
--        AS Total_Night_Orders,

--    CAST(
--        AVG(
--            CAST(night_orders AS DECIMAL(18,10))
--        )
--        AS DECIMAL(18,6)
--    ) AS Orders_Per_Assigned_User,

--    CAST(
--        1.0 * SUM(night_orders)
--        / NULLIF(SUM(night_converted), 0)

--        AS DECIMAL(18,6)
--    ) AS Orders_Per_Converted_User,

--    CAST(
--        STDEV(CAST(night_orders AS FLOAT))

--        AS DECIMAL(18,6)
--    ) AS Frequency_Standard_Deviation,

--    CAST(
--        VAR(CAST(night_orders AS FLOAT))

--        AS DECIMAL(18,6)
--    ) AS Frequency_Variance

--FROM analytics.vw_experiment_user_metrics

--GROUP BY experiment_group

--ORDER BY experiment_group;



-- ============================================================================
-- STEP 14: CUSTOMER ORDER FREQUENCY DISTRIBUTION
-- ============================================================================

--WITH Frequency_Segments AS
--(
--    SELECT
--        experiment_group,

--        night_orders,

--        CASE
--            WHEN night_orders = 0
--                THEN '0 Orders'

--            WHEN night_orders = 1
--                THEN '1 Order'

--            WHEN night_orders BETWEEN 2 AND 3
--                THEN '2-3 Orders'

--            WHEN night_orders BETWEEN 4 AND 5
--                THEN '4-5 Orders'

--            WHEN night_orders BETWEEN 6 AND 10
--                THEN '6-10 Orders'

--            ELSE '11+ Orders'

--        END AS Frequency_Segment,

--        CASE
--            WHEN night_orders = 0 THEN 1
--            WHEN night_orders = 1 THEN 2
--            WHEN night_orders BETWEEN 2 AND 3 THEN 3
--            WHEN night_orders BETWEEN 4 AND 5 THEN 4
--            WHEN night_orders BETWEEN 6 AND 10 THEN 5
--            ELSE 6

--        END AS Segment_Sort

--    FROM analytics.vw_experiment_user_metrics
--)

--SELECT
--    experiment_group,

--    Frequency_Segment,

--    COUNT_BIG(*) AS Assigned_Users,

--    SUM(night_orders)
--        AS Total_Night_Orders,

--    CAST(
--        100.0 * COUNT_BIG(*)
--        /
--        SUM(COUNT_BIG(*)) OVER
--        (
--            PARTITION BY experiment_group
--        )

--        AS DECIMAL(10,2)
--    ) AS User_Percentage,

--    CAST(
--        100.0 * SUM(night_orders)
--        /
--        NULLIF(
--            SUM(SUM(night_orders)) OVER
--            (
--                PARTITION BY experiment_group
--            ),
--            0
--        )

--        AS DECIMAL(10,2)
--    ) AS Order_Percentage

--FROM Frequency_Segments

--GROUP BY
--    experiment_group,
--    Frequency_Segment,
--    Segment_Sort

--ORDER BY
--    Segment_Sort,
--    experiment_group;



-- ============================================================================
-- STEP 15: EXPERIMENT AVERAGE ORDER VALUE
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Assigned_Users,

--    SUM(night_orders)
--        AS Night_Orders,

--    SUM(night_gmv)
--        AS Total_Night_GMV,

--    CAST(
--        SUM(night_gmv)
--        / NULLIF(SUM(night_orders), 0)

--        AS DECIMAL(18,4)
--    ) AS Night_AOV,

--    CAST(
--        AVG(night_gmv)
--        AS DECIMAL(18,4)
--    ) AS GMV_Per_Assigned_User,

--    CAST(
--        SUM(night_discount)
--        / NULLIF(SUM(night_orders), 0)

--        AS DECIMAL(18,4)
--    ) AS Discount_Per_Order,

--    CAST(
--        SUM(night_refund)
--        / NULLIF(SUM(night_orders), 0)

--        AS DECIMAL(18,4)
--    ) AS Refund_Per_Order,

--    CAST(
--        100.0 * SUM(night_refund)
--        / NULLIF(SUM(night_gmv), 0)

--        AS DECIMAL(10,4)
--    ) AS Refund_Rate_Percentage

--FROM analytics.vw_experiment_user_metrics

--GROUP BY experiment_group

--ORDER BY experiment_group;



-- ============================================================================
-- STEP 16: EXPERIMENT FINANCIAL EFFECTIVENESS
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Assigned_Users,

--    SUM(night_orders)
--        AS Night_Orders,

--    CAST(
--        SUM(night_gmv)
--        AS DECIMAL(20,2)
--    ) AS Night_GMV,

--    CAST(
--        SUM(night_delivery_fee)
--        AS DECIMAL(20,2)
--    ) AS Delivery_Fee_Collected,

--    CAST(
--        SUM(night_net_revenue)
--        AS DECIMAL(20,2)
--    ) AS Net_Revenue,

--    CAST(
--        SUM(night_variable_cm)
--        AS DECIMAL(20,2)
--    ) AS Total_Variable_CM,

--    CAST(
--        SUM(night_variable_cm)
--        / NULLIF(SUM(night_orders), 0)

--        AS DECIMAL(18,4)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        AVG(night_variable_cm)

--        AS DECIMAL(18,4)
--    ) AS Variable_CM_Per_Assigned_User,

--    CAST(
--        SUM(night_allocated_cm)
--        / NULLIF(SUM(night_orders), 0)

--        AS DECIMAL(18,4)
--    ) AS Allocated_CM_Per_Order,

--    CAST(
--        AVG(night_allocated_cm)

--        AS DECIMAL(18,4)
--    ) AS Allocated_CM_Per_Assigned_User,

--    CAST(
--        AVG(night_refund_adjusted_variable_cm)

--        AS DECIMAL(18,4)
--    ) AS Refund_Adjusted_Variable_CM_Per_User,

--    CAST(
--        AVG(day_variable_cm)

--        AS DECIMAL(18,4)
--    ) AS Day_Variable_CM_Per_User,

--    CAST(
--        AVG(total_post_launch_variable_cm)

--        AS DECIMAL(18,4)
--    ) AS Total_Variable_CM_Per_User

--FROM analytics.vw_experiment_user_metrics

--GROUP BY experiment_group

--ORDER BY experiment_group;



-- ============================================================================
-- STEP 17: CONSOLIDATED EXPERIMENT EFFECT SUMMARY
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_experiment_effect_summary

--AS

--WITH Group_Metrics AS
--(
--    SELECT
--        is_treatment,

--        COUNT_BIG(*) AS assigned_users,

--        AVG(
--            CAST(night_converted AS DECIMAL(18,10))
--        ) AS conversion_rate,

--        AVG(
--            CAST(night_orders AS DECIMAL(18,10))
--        ) AS order_frequency,

--        SUM(night_gmv)
--        / NULLIF(SUM(night_orders), 0)
--            AS aov,

--        AVG(night_gmv)
--            AS gmv_per_user,

--        AVG(night_variable_cm)
--            AS variable_cm_per_user,

--        AVG(night_allocated_cm)
--            AS allocated_cm_per_user,

--        AVG(night_refund_adjusted_variable_cm)
--            AS adjusted_variable_cm_per_user,

--        AVG(day_variable_cm)
--            AS day_cm_per_user,

--        AVG(total_post_launch_variable_cm)
--            AS total_cm_per_user,

--        AVG(
--            CAST(day_orders AS DECIMAL(18,10))
--        ) AS day_orders_per_user,

--        AVG(
--            CAST(night_repeat_customer AS DECIMAL(18,10))
--        ) AS repeat_night_rate_all_users

--    FROM analytics.vw_experiment_user_metrics

--    GROUP BY is_treatment
--),

--Metric_Comparison AS
--(
--    SELECT
--        v.metric_id,

--        v.metric_name,

--        v.metric_unit,

--        v.treatment_value,

--        v.control_value

--    FROM Group_Metrics AS t

--    CROSS JOIN Group_Metrics AS c

--    CROSS APPLY
--    (
--        VALUES

--        (
--            1,
--            'Night Conversion',
--            'Percentage Points',
--            CAST(100 * t.conversion_rate AS DECIMAL(24,10)),
--            CAST(100 * c.conversion_rate AS DECIMAL(24,10))
--        ),

--        (
--            2,
--            'Night Orders Per User',
--            'Orders',
--            CAST(t.order_frequency AS DECIMAL(24,10)),
--            CAST(c.order_frequency AS DECIMAL(24,10))
--        ),

--        (
--            3,
--            'Night AOV',
--            'INR',
--            CAST(t.aov AS DECIMAL(24,10)),
--            CAST(c.aov AS DECIMAL(24,10))
--        ),

--        (
--            4,
--            'Night GMV Per User',
--            'INR',
--            CAST(t.gmv_per_user AS DECIMAL(24,10)),
--            CAST(c.gmv_per_user AS DECIMAL(24,10))
--        ),

--        (
--            5,
--            'Night Variable CM Per User',
--            'INR',
--            CAST(t.variable_cm_per_user AS DECIMAL(24,10)),
--            CAST(c.variable_cm_per_user AS DECIMAL(24,10))
--        ),

--        (
--            6,
--            'Night Allocated CM Per User',
--            'INR',
--            CAST(t.allocated_cm_per_user AS DECIMAL(24,10)),
--            CAST(c.allocated_cm_per_user AS DECIMAL(24,10))
--        ),

--        (
--            7,
--            'Refund Adjusted Night Variable CM Per User',
--            'INR',
--            CAST(t.adjusted_variable_cm_per_user AS DECIMAL(24,10)),
--            CAST(c.adjusted_variable_cm_per_user AS DECIMAL(24,10))
--        ),

--        (
--            8,
--            'Day Variable CM Per User',
--            'INR',
--            CAST(t.day_cm_per_user AS DECIMAL(24,10)),
--            CAST(c.day_cm_per_user AS DECIMAL(24,10))
--        ),

--        (
--            9,
--            'Total Post Launch Variable CM Per User',
--            'INR',
--            CAST(t.total_cm_per_user AS DECIMAL(24,10)),
--            CAST(c.total_cm_per_user AS DECIMAL(24,10))
--        ),

--        (
--            10,
--            'Day Orders Per User',
--            'Orders',
--            CAST(t.day_orders_per_user AS DECIMAL(24,10)),
--            CAST(c.day_orders_per_user AS DECIMAL(24,10))
--        ),

--        (
--            11,
--            'Repeat Night Customers Among Assigned Users',
--            'Percentage Points',
--            CAST(100 * t.repeat_night_rate_all_users AS DECIMAL(24,10)),
--            CAST(100 * c.repeat_night_rate_all_users AS DECIMAL(24,10))
--        )

--    ) AS v
--    (
--        metric_id,
--        metric_name,
--        metric_unit,
--        treatment_value,
--        control_value
--    )

--    WHERE t.is_treatment = 1

--      AND c.is_treatment = 0
--)

--SELECT
--    metric_id,

--    metric_name,

--    metric_unit,

--    treatment_value,

--    control_value,

--    treatment_value - control_value
--        AS absolute_effect,

--    CASE
--        WHEN control_value > 0

--            THEN CAST(
--                100.0 *
--                (
--                    treatment_value
--                    / NULLIF(control_value, 0)
--                    - 1
--                )

--                AS DECIMAL(18,6)
--            )

--        ELSE NULL

--    END AS relative_lift_percentage

--FROM Metric_Comparison;
--GO


-- Execute the view
--SELECT
--    metric_name,

--    metric_unit,

--    CAST(
--        treatment_value AS DECIMAL(18,6)
--    ) AS Free_Delivery,

--    CAST(
--        control_value AS DECIMAL(18,6)
--    ) AS Control,

--    CAST(
--        absolute_effect AS DECIMAL(18,6)
--    ) AS Absolute_Effect,

--    CAST(
--        relative_lift_percentage AS DECIMAL(18,4)
--    ) AS Relative_Lift_Percentage

--FROM analytics.vw_experiment_effect_summary

--ORDER BY metric_id;



-- ============================================================================
-- STEP 18: INCREMENTAL FINANCIAL IMPACT
-- ============================================================================

--WITH Group_Economics AS
--(
--    SELECT
--        is_treatment,

--        COUNT_BIG(*) AS assigned_users,

--        SUM(night_orders) AS night_orders,

--        AVG(
--            CAST(night_orders AS DECIMAL(20,10))
--        ) AS frequency_per_user,

--        AVG(
--            CAST(night_variable_cm AS DECIMAL(24,8))
--        ) AS variable_cm_per_user,

--        AVG(
--            CAST(
--                total_post_launch_variable_cm
--                AS DECIMAL(24,8)
--            )
--        ) AS total_cm_per_user

--    FROM analytics.vw_experiment_user_metrics

--    GROUP BY is_treatment
--)

--SELECT
--    t.assigned_users AS Treatment_Users,

--    t.night_orders AS Observed_Treatment_Orders,

--    CAST(
--        c.frequency_per_user * t.assigned_users

--        AS DECIMAL(20,2)
--    ) AS Estimated_Orders_Without_Offer,

--    CAST(
--        (
--            t.frequency_per_user
--            - c.frequency_per_user
--        ) * t.assigned_users

--        AS DECIMAL(20,2)
--    ) AS Estimated_Incremental_Night_Orders,

--    CAST(
--        t.variable_cm_per_user
--        - c.variable_cm_per_user

--        AS DECIMAL(18,4)
--    ) AS Incremental_Night_CM_Per_User,

--    CAST(
--        (
--            t.variable_cm_per_user
--            - c.variable_cm_per_user
--        ) * t.assigned_users

--        AS DECIMAL(20,2)
--    ) AS Estimated_Treatment_Night_CM_Impact,

--    CAST(
--        t.total_cm_per_user
--        - c.total_cm_per_user

--        AS DECIMAL(18,4)
--    ) AS Incremental_Total_CM_Per_User,

--    CAST(
--        (
--            t.total_cm_per_user
--            - c.total_cm_per_user
--        ) * t.assigned_users

--        AS DECIMAL(20,2)
--    ) AS Estimated_Total_Treatment_CM_Impact,

--    CAST(
--        -(
--            t.variable_cm_per_user
--            - c.variable_cm_per_user
--        )
--        /
--        NULLIF(
--            t.frequency_per_user
--            - c.frequency_per_user,
--            0
--        )

--        AS DECIMAL(18,2)
--    ) AS Night_CM_Sacrificed_Per_Incremental_Order

--FROM Group_Economics AS t

--CROSS JOIN Group_Economics AS c

--WHERE t.is_treatment = 1

--  AND c.is_treatment = 0;



-- ============================================================================
-- STEP 19: FREE DELIVERY BREAK EVEN FREQUENCY
-- ============================================================================

--WITH Group_Economics AS
--(
--    SELECT
--        is_treatment,

--        AVG(
--            CAST(night_orders AS DECIMAL(20,10))
--        ) AS frequency_per_user,

--        CAST(
--            SUM(night_variable_cm)
--            / NULLIF(SUM(night_orders), 0)

--            AS DECIMAL(20,10)
--        ) AS variable_cm_per_order,

--        CAST(
--            AVG(night_variable_cm)

--            AS DECIMAL(20,10)
--        ) AS variable_cm_per_user

--    FROM analytics.vw_experiment_user_metrics

--    GROUP BY is_treatment
--)

--SELECT
--    CAST(
--        c.variable_cm_per_order AS DECIMAL(18,2)
--    ) AS Control_CM_Per_Order,

--    CAST(
--        t.variable_cm_per_order AS DECIMAL(18,2)
--    ) AS Treatment_CM_Per_Order,

--    CAST(
--        c.frequency_per_user AS DECIMAL(18,6)
--    ) AS Control_Frequency,

--    CAST(
--        t.frequency_per_user AS DECIMAL(18,6)
--    ) AS Observed_Treatment_Frequency,

--    CAST(
--        c.variable_cm_per_user
--        / NULLIF(t.variable_cm_per_order, 0)

--        AS DECIMAL(18,6)
--    ) AS Required_Treatment_Frequency,

--    CAST(
--        100.0 *
--        (
--            t.frequency_per_user
--            / NULLIF(c.frequency_per_user, 0)
--            - 1
--        )

--        AS DECIMAL(18,2)
--    ) AS Observed_Frequency_Lift_Percentage,

--    CAST(
--        100.0 *
--        (
--            c.variable_cm_per_order
--            / NULLIF(t.variable_cm_per_order, 0)
--            - 1
--        )

--        AS DECIMAL(18,2)
--    ) AS Required_Frequency_Lift_Percentage

--FROM Group_Economics AS t

--CROSS JOIN Group_Economics AS c

--WHERE t.is_treatment = 1

--  AND c.is_treatment = 0;



-- ============================================================================
-- STEP 20: BALANCED USER WEEK EXPERIMENT PANEL
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_experiment_user_week

--AS

--WITH Experiment_Weeks AS
--(
--    SELECT
--        experiment_week,

--        experiment_week_label,

--        MIN(calendar_date) AS week_start_date,

--        MAX(calendar_date) AS week_end_date

--    FROM core.dim_date

--    WHERE is_post_launch = 1

--    GROUP BY
--        experiment_week,
--        experiment_week_label
--),

--Assigned_User_Weeks AS
--(
--    SELECT
--        e.customer_id,

--        e.experiment_group,

--        CAST(e.is_treatment AS INT)
--            AS is_treatment,

--        w.experiment_week,

--        w.experiment_week_label,

--        w.week_start_date,

--        w.week_end_date

--    FROM core.experiment_assignment AS e

--    CROSS JOIN Experiment_Weeks AS w
--),

--Weekly_Activity AS
--(
--    SELECT
--        customer_id,

--        experiment_week,

--        COUNT_BIG(*) AS total_orders,

--        SUM(
--            CASE
--                WHEN is_night = 1
--                    THEN 1 ELSE 0
--            END
--        ) AS night_orders,

--        SUM(
--            CASE
--                WHEN is_night = 0
--                    THEN 1 ELSE 0
--            END
--        ) AS day_orders,

--        SUM(
--            CASE
--                WHEN is_night = 1
--                    THEN gmv ELSE 0
--            END
--        ) AS night_gmv,

--        SUM(
--            CASE
--                WHEN is_night = 1
--                    THEN discount ELSE 0
--            END
--        ) AS night_discount,

--        SUM(
--            CASE
--                WHEN is_night = 1
--                    THEN delivery_fee ELSE 0
--            END
--        ) AS night_delivery_fee,

--        SUM(
--            CASE
--                WHEN is_night = 1
--                    THEN refund_amount ELSE 0
--            END
--        ) AS night_refund,

--        SUM(
--            CASE
--                WHEN is_night = 1
--                    THEN variable_contribution_margin
--                ELSE 0
--            END
--        ) AS night_variable_cm,

--        SUM(
--            CASE
--                WHEN is_night = 1
--                    THEN contribution_margin
--                ELSE 0
--            END
--        ) AS night_allocated_cm,

--        SUM(variable_contribution_margin)
--            AS total_variable_cm

--    FROM analytics.vw_order_economics

--    GROUP BY
--        customer_id,
--        experiment_week
--)

--SELECT
--    u.customer_id,

--    u.experiment_group,

--    u.is_treatment,

--    u.experiment_week,

--    u.experiment_week_label,

--    u.week_start_date,

--    u.week_end_date,

--    CASE
--        WHEN u.experiment_week BETWEEN 1 AND 4
--            THEN 'Early Experiment'
--        ELSE 'Late Experiment'
--    END AS experiment_period,

--    COALESCE(a.total_orders, 0)
--        AS total_orders,

--    COALESCE(a.night_orders, 0)
--        AS night_orders,

--    COALESCE(a.day_orders, 0)
--        AS day_orders,

--    COALESCE(a.night_gmv, 0)
--        AS night_gmv,

--    COALESCE(a.night_discount, 0)
--        AS night_discount,

--    COALESCE(a.night_delivery_fee, 0)
--        AS night_delivery_fee,

--    COALESCE(a.night_refund, 0)
--        AS night_refund,

--    COALESCE(a.night_variable_cm, 0)
--        AS night_variable_cm,

--    COALESCE(a.night_allocated_cm, 0)
--        AS night_allocated_cm,

--    COALESCE(a.total_variable_cm, 0)
--        AS total_variable_cm,

--    CASE
--        WHEN COALESCE(a.night_orders, 0) > 0

--            THEN 1 ELSE 0

--    END AS weekly_night_active

--FROM Assigned_User_Weeks AS u

--LEFT JOIN Weekly_Activity AS a

--    ON u.customer_id = a.customer_id

--   AND u.experiment_week = a.experiment_week;
--GO



-- ============================================================================
-- STEP 21: WEEKLY EXPERIMENT PANEL VALIDATION
-- ============================================================================

--SELECT
--    experiment_week,

--    MIN(week_start_date) AS Week_Start,

--    MAX(week_end_date) AS Week_End,

--    COUNT_BIG(*) AS Total_User_Week_Records,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Assigned_Users,

--    SUM(
--        CASE WHEN is_treatment = 1
--            THEN 1 ELSE 0 END
--    ) AS Treatment_Users,

--    SUM(
--        CASE WHEN is_treatment = 0
--            THEN 1 ELSE 0 END
--    ) AS Control_Users,

--    SUM(night_orders)
--        AS Total_Night_Orders,

--    SUM(weekly_night_active)
--        AS Active_Night_Users,

--    SUM(
--        CASE WHEN night_orders = 0
--            THEN 1 ELSE 0 END
--    ) AS Zero_Night_Order_Users,

--    CASE
--        WHEN COUNT_BIG(*) = 42000

--         AND COUNT(DISTINCT customer_id) = 42000

--         AND SUM(is_treatment) = 21098

--            THEN 'PASS'

--        ELSE 'FAIL'

--    END AS Validation_Status

--FROM analytics.vw_experiment_user_week

--GROUP BY experiment_week

--ORDER BY experiment_week;



-- Verify overall coverage
--SELECT
--    COUNT_BIG(*) AS Total_User_Week_Records,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Customers,

--    COUNT(DISTINCT experiment_week)
--        AS Experiment_Weeks,

--    SUM(night_orders)
--        AS Total_Night_Orders,

--    SUM(day_orders)
--        AS Total_Day_Orders,

--    SUM(total_orders)
--        AS Total_Post_Launch_Orders

--FROM analytics.vw_experiment_user_week;



-- ============================================================================
-- STEP 22: WEEKLY TREATMENT EFFECT VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_experiment_weekly_effect

--AS

--WITH Weekly_Group_Metrics AS
--(
--    SELECT
--        experiment_week,

--        is_treatment,

--        COUNT_BIG(*) AS assigned_users,

--        SUM(night_orders) AS night_orders,

--        CAST(
--            AVG(
--                CAST(night_orders AS DECIMAL(20,10))
--            )
--            AS DECIMAL(20,10)
--        ) AS frequency,

--        CAST(
--            AVG(
--                CAST(weekly_night_active AS DECIMAL(20,10))
--            )
--            AS DECIMAL(20,10)
--        ) AS weekly_active_rate,

--        CAST(
--            SUM(night_gmv)
--            / NULLIF(SUM(night_orders), 0)

--            AS DECIMAL(20,10)
--        ) AS aov,

--        CAST(
--            AVG(night_variable_cm)

--            AS DECIMAL(20,10)
--        ) AS variable_cm_per_user,

--        CAST(
--            AVG(total_variable_cm)

--            AS DECIMAL(20,10)
--        ) AS total_variable_cm_per_user

--    FROM analytics.vw_experiment_user_week

--    GROUP BY
--        experiment_week,
--        is_treatment
--)

--SELECT
--    t.experiment_week,

--    t.assigned_users AS treatment_users,

--    c.assigned_users AS control_users,

--    t.night_orders AS treatment_orders,

--    c.night_orders AS control_orders,

--    t.frequency AS treatment_frequency,

--    c.frequency AS control_frequency,

--    t.frequency - c.frequency
--        AS absolute_frequency_effect,

--    CAST(
--        100.0 *
--        (
--            t.frequency
--            / NULLIF(c.frequency, 0)
--            - 1
--        )

--        AS DECIMAL(18,6)
--    ) AS frequency_lift_percentage,

--    100.0 * t.weekly_active_rate
--        AS treatment_weekly_active_percentage,

--    100.0 * c.weekly_active_rate
--        AS control_weekly_active_percentage,

--    100.0 *
--    (
--        t.weekly_active_rate
--        - c.weekly_active_rate
--    ) AS weekly_active_effect_pp,

--    t.aov AS treatment_aov,

--    c.aov AS control_aov,

--    t.aov - c.aov AS aov_effect,

--    t.variable_cm_per_user
--        AS treatment_variable_cm_per_user,

--    c.variable_cm_per_user
--        AS control_variable_cm_per_user,

--    t.variable_cm_per_user
--    - c.variable_cm_per_user
--        AS variable_cm_effect,

--    t.total_variable_cm_per_user
--    - c.total_variable_cm_per_user
--        AS total_variable_cm_effect

--FROM Weekly_Group_Metrics AS t

--INNER JOIN Weekly_Group_Metrics AS c

--    ON t.experiment_week = c.experiment_week

--WHERE t.is_treatment = 1

--  AND c.is_treatment = 0;



-- ============================================================================
-- STEP 23: WEEKLY NOVELTY EFFECT ANALYSIS
-- ============================================================================

--SELECT
--    experiment_week,

--    treatment_orders,

--    control_orders,

--    CAST(
--        treatment_frequency AS DECIMAL(18,6)
--    ) AS Treatment_Frequency,

--    CAST(
--        control_frequency AS DECIMAL(18,6)
--    ) AS Control_Frequency,

--    CAST(
--        absolute_frequency_effect AS DECIMAL(18,6)
--    ) AS Frequency_Effect,

--    CAST(
--        frequency_lift_percentage AS DECIMAL(10,2)
--    ) AS Frequency_Lift_Percentage,

--    CAST(
--        weekly_active_effect_pp AS DECIMAL(10,4)
--    ) AS Weekly_Active_Effect_PP,

--    CAST(
--        aov_effect AS DECIMAL(18,2)
--    ) AS AOV_Effect,

--    CAST(
--        variable_cm_effect AS DECIMAL(18,4)
--    ) AS Night_CM_Effect_Per_User,

--    CAST(
--        total_variable_cm_effect AS DECIMAL(18,4)
--    ) AS Total_CM_Effect_Per_User

--FROM analytics.vw_experiment_weekly_effect

--ORDER BY experiment_week;



-- ============================================================================
-- STEP 24: EARLY VS LATE EXPERIMENT PERFORMANCE
-- ============================================================================

--WITH Period_Metrics AS
--(
--    SELECT
--        CASE
--            WHEN experiment_week BETWEEN 1 AND 4

--                THEN 'Early Experiment'

--            ELSE 'Late Experiment'

--        END AS Experiment_Period,

--        AVG(treatment_frequency)
--            AS Treatment_Frequency,

--        AVG(control_frequency)
--            AS Control_Frequency,

--        AVG(absolute_frequency_effect)
--            AS Average_Frequency_Effect,

--        AVG(variable_cm_effect)
--            AS Average_Variable_CM_Effect,

--        AVG(total_variable_cm_effect)
--            AS Average_Total_CM_Effect

--    FROM analytics.vw_experiment_weekly_effect

--    GROUP BY
--        CASE
--            WHEN experiment_week BETWEEN 1 AND 4

--                THEN 'Early Experiment'

--            ELSE 'Late Experiment'
--        END
--)

--SELECT
--    Experiment_Period,

--    CAST(
--        Treatment_Frequency AS DECIMAL(18,6)
--    ) AS Treatment_Frequency,

--    CAST(
--        Control_Frequency AS DECIMAL(18,6)
--    ) AS Control_Frequency,

--    CAST(
--        Average_Frequency_Effect AS DECIMAL(18,6)
--    ) AS Absolute_Frequency_Effect,

--    CAST(
--        100.0 *
--        (
--            Treatment_Frequency
--            / NULLIF(Control_Frequency, 0)
--            - 1
--        )

--        AS DECIMAL(10,2)
--    ) AS Relative_Frequency_Lift,

--    CAST(
--        Average_Variable_CM_Effect AS DECIMAL(18,4)
--    ) AS Average_Night_CM_Effect,

--    CAST(
--        Average_Total_CM_Effect AS DECIMAL(18,4)
--    ) AS Average_Total_CM_Effect

--FROM Period_Metrics

--ORDER BY Experiment_Period;



-- ============================================================================
-- STEP 25: CUSTOMER LEVEL NOVELTY EFFECT PANEL
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_experiment_novelty

--AS

--WITH Customer_Periods AS
--(
--    SELECT
--        customer_id,

--        experiment_group,

--        is_treatment,

--        SUM(
--            CASE
--                WHEN experiment_week BETWEEN 1 AND 4

--                    THEN night_orders
--                ELSE 0
--            END
--        ) AS early_night_orders,

--        SUM(
--            CASE
--                WHEN experiment_week BETWEEN 5 AND 8

--                    THEN night_orders
--                ELSE 0
--            END
--        ) AS late_night_orders,

--        SUM(
--            CASE
--                WHEN experiment_week BETWEEN 1 AND 4

--                    THEN night_variable_cm
--                ELSE 0
--            END
--        ) AS early_variable_cm,

--        SUM(
--            CASE
--                WHEN experiment_week BETWEEN 5 AND 8

--                    THEN night_variable_cm
--                ELSE 0
--            END
--        ) AS late_variable_cm,

--        SUM(
--            CASE
--                WHEN experiment_week BETWEEN 1 AND 4

--                    THEN weekly_night_active
--                ELSE 0
--            END
--        ) AS early_active_weeks,

--        SUM(
--            CASE
--                WHEN experiment_week BETWEEN 5 AND 8

--                    THEN weekly_night_active
--                ELSE 0
--            END
--        ) AS late_active_weeks

--    FROM analytics.vw_experiment_user_week

--    GROUP BY
--        customer_id,
--        experiment_group,
--        is_treatment
--)

--SELECT
--    *,

--    CAST(
--        early_night_orders / 4.0

--        AS DECIMAL(18,6)
--    ) AS early_weekly_frequency,

--    CAST(
--        late_night_orders / 4.0

--        AS DECIMAL(18,6)
--    ) AS late_weekly_frequency,

--    CAST(
--        (
--            late_night_orders
--            - early_night_orders
--        ) / 4.0

--        AS DECIMAL(18,6)
--    ) AS weekly_frequency_change,

--    CAST(
--        (
--            CAST(late_variable_cm AS DECIMAL(24,8))
--            - CAST(early_variable_cm AS DECIMAL(24,8))
--        ) / 4.0

--        AS DECIMAL(20,8)
--    ) AS weekly_variable_cm_change,

--    CAST(
--        (
--            late_active_weeks
--            - early_active_weeks
--        ) / 4.0

--        AS DECIMAL(18,6)
--    ) AS weekly_activity_rate_change

--FROM Customer_Periods;
--GO



-- ============================================================================
-- STEP 26: EARLY TO LATE TREATMENT EFFECT CHANGE
-- ============================================================================

--WITH Group_Changes AS
--(
--    SELECT
--        is_treatment,

--        COUNT_BIG(*) AS assigned_users,

--        AVG(early_weekly_frequency)
--            AS early_frequency,

--        AVG(late_weekly_frequency)
--            AS late_frequency,

--        AVG(weekly_frequency_change)
--            AS frequency_change,

--        AVG(weekly_variable_cm_change)
--            AS variable_cm_change,

--        STDEV(
--            CAST(weekly_frequency_change AS FLOAT)
--        ) AS change_standard_deviation

--    FROM analytics.vw_experiment_novelty

--    GROUP BY is_treatment
--)

--SELECT
--    CAST(
--        t.early_frequency - c.early_frequency

--        AS DECIMAL(18,6)
--    ) AS Early_Treatment_Effect,

--    CAST(
--        t.late_frequency - c.late_frequency

--        AS DECIMAL(18,6)
--    ) AS Late_Treatment_Effect,

--    CAST(
--        t.frequency_change - c.frequency_change

--        AS DECIMAL(18,6)
--    ) AS Change_In_Treatment_Effect,

--    CAST(
--        100.0 *
--        (
--            1 -
--            (
--                t.late_frequency - c.late_frequency
--            )
--            /
--            NULLIF(
--                t.early_frequency - c.early_frequency,
--                0
--            )
--        )

--        AS DECIMAL(12,2)
--    ) AS Treatment_Effect_Decline_Percentage,

--    CAST(
--        t.variable_cm_change - c.variable_cm_change

--        AS DECIMAL(18,6)
--    ) AS Change_In_Variable_CM_Effect

--FROM Group_Changes AS t

--CROSS JOIN Group_Changes AS c

--WHERE t.is_treatment = 1

--  AND c.is_treatment = 0;



-- ============================================================================
-- STEP 27: EXPERIMENT DATASET FINANCIAL RECONCILIATION
-- ============================================================================

--WITH User_Level AS
--(
--    SELECT
--        SUM(night_orders)
--            AS Night_Orders,

--        SUM(night_gmv)
--            AS Night_GMV,

--        SUM(night_refund)
--            AS Night_Refund,

--        SUM(night_variable_cm)
--            AS Night_Variable_CM,

--        SUM(night_allocated_cm)
--            AS Night_Allocated_CM

--    FROM analytics.vw_experiment_user_metrics
--),

--Weekly_Level AS
--(
--    SELECT
--        SUM(night_orders)
--            AS Night_Orders,

--        SUM(night_gmv)
--            AS Night_GMV,

--        SUM(night_refund)
--            AS Night_Refund,

--        SUM(night_variable_cm)
--            AS Night_Variable_CM,

--        SUM(night_allocated_cm)
--            AS Night_Allocated_CM

--    FROM analytics.vw_experiment_user_week
--)

--SELECT
--    u.Night_Orders - w.Night_Orders
--        AS Order_Difference,

--    u.Night_GMV - w.Night_GMV
--        AS GMV_Difference,

--    u.Night_Refund - w.Night_Refund
--        AS Refund_Difference,

--    CAST(
--        u.Night_Variable_CM - w.Night_Variable_CM

--        AS DECIMAL(20,2)
--    ) AS Variable_CM_Difference,

--    CAST(
--        u.Night_Allocated_CM - w.Night_Allocated_CM

--        AS DECIMAL(20,2)
--    ) AS Allocated_CM_Difference,

--    CASE
--        WHEN u.Night_Orders = w.Night_Orders

--         AND u.Night_GMV = w.Night_GMV

--         AND u.Night_Refund = w.Night_Refund

--         AND ABS(
--                u.Night_Variable_CM
--                - w.Night_Variable_CM
--             ) < 0.01

--         AND ABS(
--                u.Night_Allocated_CM
--                - w.Night_Allocated_CM
--             ) < 0.01

--            THEN 'PASS'

--        ELSE 'FAIL'

--    END AS Validation_Status

--FROM User_Level AS u

--CROSS JOIN Weekly_Level AS w;


-- ============================================================================
-- STEP 28.1: EXPORT USER LEVEL EXPERIMENT DATASET
-- ============================================================================

--SELECT
--    *

--FROM analytics.vw_experiment_user_metrics

--ORDER BY customer_id;


-- ============================================================================
-- STEP 28.2: EXPORT BALANCED USER WEEK PANEL
-- ============================================================================

--SELECT
--    *

--FROM analytics.vw_experiment_user_week

--ORDER BY
--    customer_id,
--    experiment_week;
--GO