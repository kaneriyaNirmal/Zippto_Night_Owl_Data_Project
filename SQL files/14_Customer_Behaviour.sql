/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Customer Behaviour, Retention and Growth Analysis
 SCRIPT        : 14_Customer_Behaviour.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 BUSINESS OBJECTIVE
 -------------------------------------------------------------------------------
 Investigate whether night delivery users also generate additional
 daytime demand and whether observed repeat behaviour supports
 the Growth team's customer habit hypothesis.

 OFFICIAL BONUS QUESTION
 -------------------------------------------------------------------------------
 Do night users order more during the day too?

 ANALYTICAL SCOPE
 -------------------------------------------------------------------------------
 01. Customer activity segmentation
 02. Night adoption and repeat behaviour
 03. Distinct ordering dates and active weeks
 04. Customer cohort retention
 05. Pre-launch and post-launch daytime demand
 06. Baseline-adjusted daytime ordering
 07. Potential demand substitution
 08. Randomized daytime treatment effects
 09. Customer financial contribution
 10. Management decision support

 OBSERVATION WINDOWS
 -------------------------------------------------------------------------------
 Pre-launch  : 03 August 2026 to 27 September 2026
 Post-launch : 28 September 2026 to 22 November 2026

 METHODOLOGICAL PRINCIPLES
 -------------------------------------------------------------------------------
 - Preserve all 42,000 assigned customers.
 - Use cleaned delivered orders.
 - Retain customers with zero activity.
 - Compare equal eight-week observation periods.
 - Distinguish observational associations from randomized effects.
 - Account for unequal cohort follow-up opportunities.

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--GO


-- ============================================================================
-- STEP 2: CUSTOMER ANALYSIS PREREQUISITES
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

--        ('core.dim_customers'),

--        ('core.dim_date'),

--        ('core.experiment_assignment'),

--        ('analytics.vw_delivered_orders'),

--        ('analytics.vw_post_launch_orders'),

--        ('analytics.vw_night_orders'),

--        ('analytics.vw_day_orders'),

--        ('analytics.vw_customer_activity'),

--        ('analytics.vw_experiment_user_metrics'),

--        ('analytics.vw_experiment_user_week'),

--        ('analytics.vw_order_economics')

--) AS Required_Objects(Object_Name)

--ORDER BY Object_Name;


-- ============================================================================
-- STEP 3: CONSOLIDATED CUSTOMER BEHAVIOUR VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_customer_behaviour

--AS

--SELECT

--    ---------------------------------------------------------------
--    -- Customer identifiers
--    ---------------------------------------------------------------

--    c.customer_id,

--    c.customer_city,

--    c.signup_date,

--    c.tenure_at_launch_days,

--    c.experiment_group,

--    c.is_treatment,

--    ---------------------------------------------------------------
--    -- Overall activity
--    ---------------------------------------------------------------

--    c.total_delivered_orders,

--    c.first_order_date,

--    c.last_order_date,

--    c.active_order_days,

--    c.lifetime_observed_gmv,

--    c.lifetime_observed_net_gmv,

--    ---------------------------------------------------------------
--    -- Baseline behaviour
--    ---------------------------------------------------------------

--    c.pre_launch_orders,

--    c.pre_launch_day_orders,

--    e.baseline_active,

--    e.baseline_gmv,

--    e.baseline_net_gmv,

--    e.baseline_active_days,

--    ---------------------------------------------------------------
--    -- Post-launch behaviour
--    ---------------------------------------------------------------

--    c.post_launch_orders,

--    c.post_launch_day_orders,

--    c.post_launch_night_orders,

--    c.post_launch_day_gmv,

--    c.post_launch_night_gmv,

--    c.daytime_order_change,

--    c.post_launch_orders - c.pre_launch_orders
--        AS overall_order_change,

--    ---------------------------------------------------------------
--    -- Night engagement
--    ---------------------------------------------------------------

--    c.is_night_customer,

--    c.is_repeat_night_customer,

--    c.first_night_order_date,

--    c.last_night_order_date,

--    c.active_night_dates,

--    c.active_night_weeks,

--    c.customer_activity_segment,

--    c.night_frequency_segment,

--    CASE
--        WHEN c.is_night_customer = 1

--            THEN 'Night User'

--        ELSE 'Non-Night User'

--    END AS night_adoption_group,

--    ---------------------------------------------------------------
--    -- Night customer engagement classification
--    ---------------------------------------------------------------

--    CASE
--        WHEN c.post_launch_night_orders = 0
--            THEN 'No Night Orders'

--        WHEN c.post_launch_night_orders = 1
--            THEN 'One-Time User'

--        WHEN c.active_night_weeks = 1
--            THEN 'Repeat Within One Week'

--        WHEN c.active_night_weeks BETWEEN 2 AND 3
--            THEN 'Active Across 2-3 Weeks'

--        WHEN c.active_night_weeks BETWEEN 4 AND 5
--            THEN 'Active Across 4-5 Weeks'

--        ELSE 'Active Across 6-8 Weeks'

--    END AS night_engagement_segment,

--    ---------------------------------------------------------------
--    -- Daytime behaviour change
--    ---------------------------------------------------------------

--    CASE
--        WHEN c.daytime_order_change > 0
--            THEN 'Increased'

--        WHEN c.daytime_order_change < 0
--            THEN 'Decreased'

--        ELSE 'Unchanged'

--    END AS daytime_change_segment,

--    ---------------------------------------------------------------
--    -- Financial attributes
--    ---------------------------------------------------------------

--    e.night_variable_cm,

--    e.night_allocated_cm,

--    e.day_variable_cm,

--    e.total_post_launch_variable_cm,

--    e.total_refund_adjusted_variable_cm,

--    e.night_refund,

--    e.night_delivery_fee,

--    e.night_discount,

--    ---------------------------------------------------------------
--    -- Customer activation flags
--    ---------------------------------------------------------------

--    CAST(
--        CASE
--            WHEN c.pre_launch_orders = 0
--             AND c.post_launch_orders > 0

--                THEN 1 ELSE 0

--        END AS BIT
--    ) AS activated_post_launch,

--    CAST(
--        CASE
--            WHEN c.pre_launch_orders > 0
--             AND c.post_launch_orders = 0

--                THEN 1 ELSE 0

--        END AS BIT
--    ) AS inactive_post_launch,

--    CAST(
--        CASE
--            WHEN c.pre_launch_orders > 0
--             AND c.post_launch_orders > 0

--                THEN 1 ELSE 0

--        END AS BIT
--    ) AS active_in_both_periods

--FROM analytics.vw_customer_activity AS c

--INNER JOIN analytics.vw_experiment_user_metrics AS e

--    ON c.customer_id = e.customer_id;
--GO


-- ============================================================================
-- STEP 4: CUSTOMER BEHAVIOUR DATA INTEGRITY
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Customer_Records,

--    COUNT(DISTINCT customer_id)
--        AS Unique_Customers,

--    COUNT_BIG(*) - COUNT(DISTINCT customer_id)
--        AS Duplicate_Customers,

--    SUM(CAST(is_night_customer AS INT))
--        AS Night_Customers,

--    SUM(
--        CASE WHEN is_night_customer = 0
--            THEN 1 ELSE 0 END
--    ) AS Non_Night_Customers,

--    SUM(CAST(is_repeat_night_customer AS INT))
--        AS Repeat_Night_Customers,

--    SUM(pre_launch_orders)
--        AS Pre_Launch_Orders,

--    SUM(post_launch_orders)
--        AS Post_Launch_Orders,

--    SUM(post_launch_day_orders)
--        AS Post_Launch_Day_Orders,

--    SUM(post_launch_night_orders)
--        AS Post_Launch_Night_Orders,

--    SUM(
--        CASE
--            WHEN post_launch_orders <>
--                 post_launch_day_orders
--                 + post_launch_night_orders

--                THEN 1 ELSE 0
--        END
--    ) AS Order_Classification_Mismatch

--FROM analytics.vw_customer_behaviour;


-- ============================================================================
-- STEP 5: CUSTOMER ACTIVITY SEGMENTATION
-- ============================================================================

--SELECT
--    customer_activity_segment,

--    COUNT_BIG(*) AS Total_Customers,

--    CAST(
--        100.0 * COUNT_BIG(*)
--        /
--        SUM(COUNT_BIG(*)) OVER ()

--        AS DECIMAL(10,2)
--    ) AS Customer_Percentage,

--    SUM(post_launch_day_orders)
--        AS Day_Orders,

--    SUM(post_launch_night_orders)
--        AS Night_Orders,

--    SUM(post_launch_orders)
--        AS Total_Orders,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_orders
--                AS DECIMAL(18,6)
--            )
--        )

--        AS DECIMAL(18,2)
--    ) AS Average_Orders_Per_User,

--    CAST(
--        SUM(
--            post_launch_day_gmv
--            + post_launch_night_gmv
--        )

--        AS DECIMAL(20,2)
--    ) AS Total_GMV

--FROM analytics.vw_customer_behaviour

--GROUP BY customer_activity_segment

--ORDER BY Total_Customers DESC;


-- ============================================================================
-- STEP 6: NIGHT ADOPTION AND CROSS-WINDOW ENGAGEMENT
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Assigned_Customers,

--    SUM(
--        CASE WHEN post_launch_orders > 0
--            THEN 1 ELSE 0 END
--    ) AS Active_Post_Launch_Customers,

--    SUM(
--        CASE WHEN post_launch_night_orders > 0
--            THEN 1 ELSE 0 END
--    ) AS Night_Adopters,

--    SUM(
--        CASE
--            WHEN post_launch_night_orders > 0
--             AND post_launch_day_orders > 0

--                THEN 1 ELSE 0
--        END
--    ) AS Day_And_Night_Customers,

--    SUM(
--        CASE
--            WHEN post_launch_night_orders > 0
--             AND post_launch_day_orders = 0

--                THEN 1 ELSE 0
--        END
--    ) AS Night_Only_Customers,

--    CAST(
--        100.0 *
--        SUM(CAST(is_night_customer AS INT))
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS Night_Adoption_Percentage,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN post_launch_night_orders > 0
--                 AND post_launch_day_orders > 0

--                    THEN 1 ELSE 0
--            END
--        )
--        /
--        NULLIF(
--            SUM(CAST(is_night_customer AS INT)),
--            0
--        )

--        AS DECIMAL(10,2)
--    ) AS Night_Users_Also_Ordering_Day_Percentage

--FROM analytics.vw_customer_behaviour;


-- ============================================================================
-- STEP 7: OFFICIAL BONUS QUESTION
-- DO NIGHT USERS ORDER MORE DURING THE DAY TOO?
-- ============================================================================

--SELECT
--    night_adoption_group,

--    COUNT_BIG(*) AS Customers,

--    SUM(pre_launch_day_orders)
--        AS Pre_Launch_Day_Orders,

--    SUM(post_launch_day_orders)
--        AS Post_Launch_Day_Orders,

--    CAST(
--        AVG(
--            CAST(
--                pre_launch_day_orders
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,6)
--    ) AS Pre_Launch_Day_Orders_Per_User,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_day_orders
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,6)
--    ) AS Post_Launch_Day_Orders_Per_User,

--    CAST(
--        AVG(
--            CAST(
--                daytime_order_change
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,6)
--    ) AS Average_Daytime_Order_Change,

--    CAST(
--        100.0 *
--        (
--            SUM(post_launch_day_orders)
--            - SUM(pre_launch_day_orders)
--        )
--        / NULLIF(SUM(pre_launch_day_orders), 0)

--        AS DECIMAL(12,4)
--    ) AS Daytime_Order_Growth_Percentage

--FROM analytics.vw_customer_behaviour

--GROUP BY night_adoption_group

--ORDER BY night_adoption_group;


-- ============================================================================
-- STEP 8: DAYTIME ORDERING DIFFERENCE
-- ============================================================================

--WITH Customer_Groups AS
--(
--    SELECT
--        is_night_customer,

--        COUNT_BIG(*) AS Customers,

--        AVG(
--            CAST(
--                pre_launch_day_orders
--                AS DECIMAL(20,10)
--            )
--        ) AS Pre_Day_Frequency,

--        AVG(
--            CAST(
--                post_launch_day_orders
--                AS DECIMAL(20,10)
--            )
--        ) AS Post_Day_Frequency,

--        AVG(
--            CAST(
--                daytime_order_change
--                AS DECIMAL(20,10)
--            )
--        ) AS Day_Frequency_Change

--    FROM analytics.vw_customer_behaviour

--    GROUP BY is_night_customer
--)

--SELECT
--    CAST(
--        n.Pre_Day_Frequency
--        AS DECIMAL(18,6)
--    ) AS Night_User_Pre_Frequency,

--    CAST(
--        d.Pre_Day_Frequency
--        AS DECIMAL(18,6)
--    ) AS Non_Night_User_Pre_Frequency,

--    CAST(
--        n.Post_Day_Frequency
--        AS DECIMAL(18,6)
--    ) AS Night_User_Post_Frequency,

--    CAST(
--        d.Post_Day_Frequency
--        AS DECIMAL(18,6)
--    ) AS Non_Night_User_Post_Frequency,

--    CAST(
--        n.Pre_Day_Frequency
--        - d.Pre_Day_Frequency

--        AS DECIMAL(18,6)
--    ) AS Baseline_Frequency_Gap,

--    CAST(
--        n.Post_Day_Frequency
--        - d.Post_Day_Frequency

--        AS DECIMAL(18,6)
--    ) AS Post_Launch_Frequency_Gap,

--    CAST(
--        100.0 *
--        (
--            n.Post_Day_Frequency
--            - d.Post_Day_Frequency
--        )
--        / NULLIF(d.Post_Day_Frequency, 0)

--        AS DECIMAL(12,6)
--    ) AS Relative_Daytime_Difference_Percentage,

--    CAST(
--        n.Day_Frequency_Change
--        - d.Day_Frequency_Change

--        AS DECIMAL(18,6)
--    ) AS Difference_In_Changes

--FROM Customer_Groups AS n

--CROSS JOIN Customer_Groups AS d

--WHERE n.is_night_customer = 1

--  AND d.is_night_customer = 0;


-- ============================================================================
-- STEP 9: DAYTIME FREQUENCY CONFIDENCE INTERVAL
-- ============================================================================

--WITH Group_Statistics AS
--(
--    SELECT
--        is_night_customer,

--        COUNT_BIG(*) AS Sample_Size,

--        AVG(
--            CAST(post_launch_day_orders AS FLOAT)
--        ) AS Mean_Day_Orders,

--        VAR(
--            CAST(post_launch_day_orders AS FLOAT)
--        ) AS Variance_Day_Orders,

--        AVG(
--            CAST(daytime_order_change AS FLOAT)
--        ) AS Mean_Change,

--        VAR(
--            CAST(daytime_order_change AS FLOAT)
--        ) AS Variance_Change

--    FROM analytics.vw_customer_behaviour

--    GROUP BY is_night_customer
--),

--Effect_Statistics AS
--(
--    SELECT

--        n.Mean_Day_Orders
--            - d.Mean_Day_Orders
--            AS Frequency_Difference,

--        SQRT(
--            n.Variance_Day_Orders
--            / n.Sample_Size

--            +

--            d.Variance_Day_Orders
--            / d.Sample_Size
--        ) AS Frequency_SE,

--        n.Mean_Change
--            - d.Mean_Change
--            AS Change_Difference,

--        SQRT(
--            n.Variance_Change
--            / n.Sample_Size

--            +

--            d.Variance_Change
--            / d.Sample_Size
--        ) AS Change_SE

--    FROM Group_Statistics AS n

--    CROSS JOIN Group_Statistics AS d

--    WHERE n.is_night_customer = 1

--      AND d.is_night_customer = 0
--)

--SELECT
--    CAST(
--        Frequency_Difference AS DECIMAL(18,6)
--    ) AS Post_Frequency_Difference,

--    CAST(
--        Frequency_Difference - 1.96 * Frequency_SE

--        AS DECIMAL(18,6)
--    ) AS Frequency_CI_Lower,

--    CAST(
--        Frequency_Difference + 1.96 * Frequency_SE

--        AS DECIMAL(18,6)
--    ) AS Frequency_CI_Upper,

--    CAST(
--        Change_Difference AS DECIMAL(18,6)
--    ) AS Difference_In_Changes,

--    CAST(
--        Change_Difference - 1.96 * Change_SE

--        AS DECIMAL(18,6)
--    ) AS Change_CI_Lower,

--    CAST(
--        Change_Difference + 1.96 * Change_SE

--        AS DECIMAL(18,6)
--    ) AS Change_CI_Upper,

--    CASE
--        WHEN Frequency_Difference
--                 - 1.96 * Frequency_SE > 0

--            THEN 'Higher Daytime Frequency'

--        WHEN Frequency_Difference
--                 + 1.96 * Frequency_SE < 0

--            THEN 'Lower Daytime Frequency'

--        ELSE 'No Clear Frequency Difference'

--    END AS Statistical_Assessment

--FROM Effect_Statistics;



-- ============================================================================
-- STEP 10: ACTIVE CUSTOMER SENSITIVITY ANALYSIS
-- ============================================================================

--SELECT
--    night_adoption_group,

--    COUNT_BIG(*) AS Active_Customers,

--    SUM(post_launch_day_orders)
--        AS Daytime_Orders,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_day_orders
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,4)
--    ) AS Average_Daytime_Orders,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_orders
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,4)
--    ) AS Average_Total_Orders,

--    CAST(
--        AVG(post_launch_day_gmv)

--        AS DECIMAL(18,2)
--    ) AS Daytime_GMV_Per_Customer

--FROM analytics.vw_customer_behaviour

--WHERE post_launch_orders > 0

--GROUP BY night_adoption_group

--ORDER BY night_adoption_group;


-- ============================================================================
-- STEP 11: BASELINE PURCHASE FREQUENCY STRATIFICATION
-- ============================================================================

--SELECT
--    pre_launch_day_orders,

--    COUNT_BIG(*) AS Total_Customers,

--    SUM(
--        CASE WHEN is_night_customer = 1
--            THEN 1 ELSE 0 END
--    ) AS Night_Users,

--    SUM(
--        CASE WHEN is_night_customer = 0
--            THEN 1 ELSE 0 END
--    ) AS Non_Night_Users,

--    CAST(
--        AVG(
--            CASE
--                WHEN is_night_customer = 1

--                    THEN CAST(
--                        post_launch_day_orders
--                        AS DECIMAL(18,8)
--                    )
--            END
--        )

--        AS DECIMAL(18,4)
--    ) AS Night_User_Day_Frequency,

--    CAST(
--        AVG(
--            CASE
--                WHEN is_night_customer = 0

--                    THEN CAST(
--                        post_launch_day_orders
--                        AS DECIMAL(18,8)
--                    )
--            END
--        )

--        AS DECIMAL(18,4)
--    ) AS Non_Night_User_Day_Frequency

--FROM analytics.vw_customer_behaviour

--GROUP BY pre_launch_day_orders

--ORDER BY pre_launch_day_orders;



-- ============================================================================
-- STEP 12: BASELINE ADJUSTED DAYTIME COMPARISON
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_baseline_daytime_comparison

--AS

--WITH Baseline_Groups AS
--(
--    SELECT
--        pre_launch_day_orders
--            AS baseline_frequency,

--        SUM(
--            CASE
--                WHEN is_night_customer = 1
--                    THEN 1 ELSE 0
--            END
--        ) AS night_users,

--        SUM(
--            CASE
--                WHEN is_night_customer = 0
--                    THEN 1 ELSE 0
--            END
--        ) AS non_night_users,

--        AVG(
--            CASE
--                WHEN is_night_customer = 1

--                    THEN CAST(
--                        post_launch_day_orders
--                        AS DECIMAL(18,10)
--                    )
--            END
--        ) AS night_user_frequency,

--        AVG(
--            CASE
--                WHEN is_night_customer = 0

--                    THEN CAST(
--                        post_launch_day_orders
--                        AS DECIMAL(18,10)
--                    )
--            END
--        ) AS non_night_user_frequency

--    FROM analytics.vw_customer_behaviour

--    GROUP BY pre_launch_day_orders
--)

--SELECT
--    baseline_frequency,

--    night_users,

--    non_night_users,

--    CAST(
--        night_user_frequency
--        AS DECIMAL(18,10)
--    ) AS night_user_frequency,

--    CAST(
--        non_night_user_frequency
--        AS DECIMAL(18,10)
--    ) AS non_night_user_frequency,

--    CAST(
--        night_user_frequency
--        - non_night_user_frequency

--        AS DECIMAL(18,10)
--    ) AS adjusted_difference,

--    CASE
--        WHEN night_users > 0
--         AND non_night_users > 0

--            THEN 1 ELSE 0
--    END AS has_common_support

--FROM Baseline_Groups;
--GO


-- Calculate the weighted difference
--SELECT
--    SUM(night_users)
--        AS Matched_Night_Customers,

--    SUM(non_night_users)
--        AS Matched_Non_Night_Customers,

--    CAST(
--        SUM(
--            night_users * night_user_frequency
--        )
--        / NULLIF(SUM(night_users), 0)

--        AS DECIMAL(18,6)
--    ) AS Adjusted_Night_User_Frequency,

--    CAST(
--        SUM(
--            night_users * non_night_user_frequency
--        )
--        / NULLIF(SUM(night_users), 0)

--        AS DECIMAL(18,6)
--    ) AS Adjusted_Comparison_Frequency,

--    CAST(
--        SUM(
--            night_users * adjusted_difference
--        )
--        / NULLIF(SUM(night_users), 0)

--        AS DECIMAL(18,6)
--    ) AS Baseline_Adjusted_Difference

--FROM analytics.vw_baseline_daytime_comparison

--WHERE has_common_support = 1;


-- ============================================================================
-- STEP 13: DAYTIME DEMAND SUBSTITUTION ANALYSIS
-- ============================================================================

--SELECT
--    night_adoption_group,

--    daytime_change_segment,

--    COUNT_BIG(*) AS Customers,

--    CAST(
--        100.0 * COUNT_BIG(*)
--        /
--        SUM(COUNT_BIG(*)) OVER
--        (
--            PARTITION BY night_adoption_group
--        )

--        AS DECIMAL(10,2)
--    ) AS Group_Percentage,

--    SUM(pre_launch_day_orders)
--        AS Pre_Launch_Day_Orders,

--    SUM(post_launch_day_orders)
--        AS Post_Launch_Day_Orders,

--    SUM(post_launch_night_orders)
--        AS Night_Orders,

--    SUM(daytime_order_change)
--        AS Total_Daytime_Order_Change,

--    SUM(overall_order_change)
--        AS Total_Overall_Order_Change

--FROM analytics.vw_customer_behaviour

--GROUP BY
--    night_adoption_group,
--    daytime_change_segment

--ORDER BY
--    night_adoption_group,
--    Customers DESC;



-- ============================================================================
-- STEP 14: MULTI-DATE AND MULTI-WEEK RETENTION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Night_Customers,

--    SUM(
--        CASE
--            WHEN post_launch_night_orders >= 2

--                THEN 1 ELSE 0
--        END
--    ) AS Repeat_Night_Customers,

--    SUM(
--        CASE
--            WHEN active_night_dates >= 2

--                THEN 1 ELSE 0
--        END
--    ) AS Multiple_Date_Customers,

--    SUM(
--        CASE
--            WHEN active_night_weeks >= 2

--                THEN 1 ELSE 0
--        END
--    ) AS Multiple_Week_Customers,

--    SUM(
--        CASE
--            WHEN active_night_weeks >= 4

--                THEN 1 ELSE 0
--        END
--    ) AS Four_Plus_Week_Customers,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN post_launch_night_orders >= 2

--                    THEN 1 ELSE 0
--            END
--        )
--        / COUNT_BIG(*)

--        AS DECIMAL(10,2)
--    ) AS Official_Repeat_Rate,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN active_night_dates >= 2

--                    THEN 1 ELSE 0
--            END
--        )
--        / COUNT_BIG(*)

--        AS DECIMAL(10,2)
--    ) AS Multiple_Date_Rate,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN active_night_weeks >= 2

--                    THEN 1 ELSE 0
--            END
--        )
--        / COUNT_BIG(*)

--        AS DECIMAL(10,2)
--    ) AS Multiple_Week_Rate,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN active_night_weeks >= 4

--                    THEN 1 ELSE 0
--            END
--        )
--        / COUNT_BIG(*)

--        AS DECIMAL(10,2)
--    ) AS Four_Plus_Week_Rate

--FROM analytics.vw_customer_behaviour

--WHERE is_night_customer = 1;



-- ============================================================================
-- STEP 15: NIGHT ENGAGEMENT SEGMENTATION
-- ============================================================================

--SELECT
--    night_engagement_segment,

--    COUNT_BIG(*) AS Customers,

--    CAST(
--        100.0 * COUNT_BIG(*)
--        /
--        SUM(COUNT_BIG(*)) OVER ()

--        AS DECIMAL(10,2)
--    ) AS Customer_Share_Percentage,

--    SUM(post_launch_night_orders)
--        AS Night_Orders,

--    CAST(
--        100.0 * SUM(post_launch_night_orders)
--        /
--        SUM(SUM(post_launch_night_orders)) OVER ()

--        AS DECIMAL(10,2)
--    ) AS Night_Order_Share_Percentage,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_night_orders
--                AS DECIMAL(18,6)
--            )
--        )

--        AS DECIMAL(18,2)
--    ) AS Average_Night_Orders,

--    CAST(
--        SUM(post_launch_night_gmv)

--        AS DECIMAL(20,2)
--    ) AS Night_GMV,

--    CAST(
--        SUM(night_variable_cm)

--        AS DECIMAL(20,2)
--    ) AS Night_Variable_CM,

--    CAST(
--        SUM(night_allocated_cm)

--        AS DECIMAL(20,2)
--    ) AS Night_Allocated_CM

--FROM analytics.vw_customer_behaviour

--WHERE is_night_customer = 1

--GROUP BY night_engagement_segment

--ORDER BY
--    MIN(active_night_weeks),
--    MIN(post_launch_night_orders);



-- ============================================================================
-- STEP 16: FIRST NIGHT CUSTOMER COHORT
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_night_customer_cohort

--AS

--WITH First_Night_Activity AS
--(
--    SELECT
--        customer_id,

--        MIN(order_date)
--            AS first_night_date,

--        MIN(experiment_week)
--            AS cohort_week,

--        MAX(experiment_week)
--            AS last_active_week,

--        COUNT_BIG(*)
--            AS total_night_orders,

--        COUNT(DISTINCT order_date)
--            AS active_night_dates,

--        COUNT(DISTINCT experiment_week)
--            AS active_night_weeks

--    FROM analytics.vw_night_orders

--    GROUP BY customer_id
--)

--SELECT
--    a.customer_id,

--    c.customer_city,

--    c.experiment_group,

--    c.is_treatment,

--    a.first_night_date,

--    a.cohort_week,

--    CONCAT(
--        'Week ',
--        RIGHT(
--            '0' + CAST(a.cohort_week AS VARCHAR(2)),
--            2
--        )
--    ) AS cohort_label,

--    a.last_active_week,

--    a.total_night_orders,

--    a.active_night_dates,

--    a.active_night_weeks,

--    9 - a.cohort_week
--        AS available_observation_weeks,

--    8 - a.cohort_week
--        AS available_followup_weeks,

--    c.pre_launch_day_orders,

--    c.post_launch_day_orders,

--    c.daytime_order_change,

--    c.night_variable_cm,

--    c.night_allocated_cm

--FROM First_Night_Activity AS a

--INNER JOIN analytics.vw_customer_behaviour AS c

--    ON a.customer_id = c.customer_id;
--GO


-- Validate cohort distribution
--SELECT
--    cohort_week,

--    cohort_label,

--    COUNT_BIG(*) AS New_Night_Customers,

--    MIN(first_night_date)
--        AS First_Adoption_Date,

--    MAX(first_night_date)
--        AS Last_Adoption_Date,

--    MAX(available_followup_weeks)
--        AS Available_Followup_Weeks,

--    SUM(total_night_orders)
--        AS Total_Night_Orders

--FROM analytics.vw_night_customer_cohort

--GROUP BY
--    cohort_week,
--    cohort_label

--ORDER BY cohort_week;



-- ============================================================================
-- STEP 17: NIGHT CUSTOMER COHORT RETENTION
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_night_cohort_retention

--AS

--WITH Cohort_Sizes AS
--(
--    SELECT
--        cohort_week,

--        COUNT_BIG(*) AS cohort_customers

--    FROM analytics.vw_night_customer_cohort

--    GROUP BY cohort_week
--),

--Experiment_Weeks AS
--(
--    SELECT DISTINCT
--        experiment_week

--    FROM core.dim_date

--    WHERE is_post_launch = 1
--),

--Eligible_Cohort_Weeks AS
--(
--    SELECT
--        c.cohort_week,

--        e.experiment_week,

--        e.experiment_week - c.cohort_week
--            AS weeks_since_adoption,

--        c.cohort_customers

--    FROM Cohort_Sizes AS c

--    CROSS JOIN Experiment_Weeks AS e

--    WHERE e.experiment_week >= c.cohort_week
--),

--Customer_Activity AS
--(
--    SELECT DISTINCT
--        c.customer_id,

--        c.cohort_week,

--        o.experiment_week

--    FROM analytics.vw_night_customer_cohort AS c

--    INNER JOIN analytics.vw_night_orders AS o

--        ON c.customer_id = o.customer_id
--),

--Retention_Counts AS
--(
--    SELECT
--        cohort_week,

--        experiment_week,

--        COUNT_BIG(*) AS retained_customers

--    FROM Customer_Activity

--    GROUP BY
--        cohort_week,
--        experiment_week
--)

--SELECT
--    e.cohort_week,

--    e.experiment_week,

--    e.weeks_since_adoption,

--    e.cohort_customers,

--    COALESCE(r.retained_customers, 0)
--        AS retained_customers,

--    CAST(
--        100.0 *
--        COALESCE(r.retained_customers, 0)
--        /
--        NULLIF(e.cohort_customers, 0)

--        AS DECIMAL(12,6)
--    ) AS retention_percentage

--FROM Eligible_Cohort_Weeks AS e

--LEFT JOIN Retention_Counts AS r

--    ON e.cohort_week = r.cohort_week

--   AND e.experiment_week = r.experiment_week;
--GO



-- ============================================================================
-- STEP 18: CUSTOMER RETENTION MATRIX
-- ============================================================================

--SELECT
--    cohort_week,

--    MAX(cohort_customers)
--        AS Cohort_Size,

--    CAST(
--        MAX(
--            CASE WHEN weeks_since_adoption = 0
--                THEN retention_percentage END
--        )
--        AS DECIMAL(10,2)
--    ) AS Week_0,

--    CAST(
--        MAX(
--            CASE WHEN weeks_since_adoption = 1
--                THEN retention_percentage END
--        )
--        AS DECIMAL(10,2)
--    ) AS Week_1,

--    CAST(
--        MAX(
--            CASE WHEN weeks_since_adoption = 2
--                THEN retention_percentage END
--        )
--        AS DECIMAL(10,2)
--    ) AS Week_2,

--    CAST(
--        MAX(
--            CASE WHEN weeks_since_adoption = 3
--                THEN retention_percentage END
--        )
--        AS DECIMAL(10,2)
--    ) AS Week_3,

--    CAST(
--        MAX(
--            CASE WHEN weeks_since_adoption = 4
--                THEN retention_percentage END
--        )
--        AS DECIMAL(10,2)
--    ) AS Week_4,

--    CAST(
--        MAX(
--            CASE WHEN weeks_since_adoption = 5
--                THEN retention_percentage END
--        )
--        AS DECIMAL(10,2)
--    ) AS Week_5,

--    CAST(
--        MAX(
--            CASE WHEN weeks_since_adoption = 6
--                THEN retention_percentage END
--        )
--        AS DECIMAL(10,2)
--    ) AS Week_6,

--    CAST(
--        MAX(
--            CASE WHEN weeks_since_adoption = 7
--                THEN retention_percentage END
--        )
--        AS DECIMAL(10,2)
--    ) AS Week_7

--FROM analytics.vw_night_cohort_retention

--GROUP BY cohort_week

--ORDER BY cohort_week;


-- ============================================================================
-- STEP 19: WEIGHTED COHORT RETENTION
-- ============================================================================

--SELECT
--    weeks_since_adoption,

--    COUNT(DISTINCT cohort_week)
--        AS Eligible_Cohorts,

--    SUM(cohort_customers)
--        AS Eligible_Customers,

--    SUM(retained_customers)
--        AS Returning_Customers,

--    CAST(
--        100.0 * SUM(retained_customers)
--        /
--        NULLIF(SUM(cohort_customers), 0)

--        AS DECIMAL(10,2)
--    ) AS Weighted_Retention_Percentage

--FROM analytics.vw_night_cohort_retention

--GROUP BY weeks_since_adoption

--ORDER BY weeks_since_adoption;



-- ============================================================================
-- STEP 20: FOUR WEEK FOLLOW-UP REPEAT ANALYSIS
-- ============================================================================

--WITH Eligible_Customers AS
--(
--    SELECT
--        customer_id,

--        cohort_week,

--        experiment_group

--    FROM analytics.vw_night_customer_cohort

--    WHERE cohort_week <= 4
--),

--Followup_Activity AS
--(
--    SELECT
--        e.customer_id,

--        e.cohort_week,

--        e.experiment_group,

--        COUNT_BIG(o.order_id)
--            AS Followup_Night_Orders,

--        COUNT(DISTINCT o.experiment_week)
--            AS Active_Followup_Weeks

--    FROM Eligible_Customers AS e

--    LEFT JOIN analytics.vw_night_orders AS o

--        ON e.customer_id = o.customer_id

--       AND o.experiment_week > e.cohort_week

--       AND o.experiment_week <= e.cohort_week + 4

--    GROUP BY
--        e.customer_id,
--        e.cohort_week,
--        e.experiment_group
--)

--SELECT
--    COALESCE(experiment_group, 'TOTAL')
--        AS Experiment_Group,

--    COUNT_BIG(*) AS Eligible_Customers,

--    SUM(
--        CASE
--            WHEN Followup_Night_Orders >= 1

--                THEN 1 ELSE 0
--        END
--    ) AS Returned_Within_Four_Weeks,

--    SUM(
--        CASE
--            WHEN Active_Followup_Weeks >= 2

--                THEN 1 ELSE 0
--        END
--    ) AS Active_In_Multiple_Followup_Weeks,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN Followup_Night_Orders >= 1

--                    THEN 1 ELSE 0
--            END
--        )
--        / COUNT_BIG(*)

--        AS DECIMAL(10,2)
--    ) AS Four_Week_Return_Percentage,

--    CAST(
--        AVG(
--            CAST(
--                Followup_Night_Orders
--                AS DECIMAL(18,6)
--            )
--        )

--        AS DECIMAL(18,4)
--    ) AS Average_Followup_Orders

--FROM Followup_Activity

--GROUP BY ROLLUP(experiment_group)

--ORDER BY
--    GROUPING(experiment_group),
--    experiment_group;


-- ============================================================================
-- STEP 21: RANDOMIZED DAYTIME SPILLOVER ANALYSIS
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Assigned_Customers,

--    SUM(pre_launch_day_orders)
--        AS Baseline_Day_Orders,

--    SUM(post_launch_day_orders)
--        AS Post_Launch_Day_Orders,

--    CAST(
--        AVG(
--            CAST(
--                pre_launch_day_orders
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,6)
--    ) AS Baseline_Day_Orders_Per_User,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_day_orders
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,6)
--    ) AS Post_Launch_Day_Orders_Per_User,

--    CAST(
--        AVG(
--            CAST(
--                daytime_order_change
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,6)
--    ) AS Average_Daytime_Change,

--    CAST(
--        AVG(day_variable_cm)

--        AS DECIMAL(18,4)
--    ) AS Day_Variable_CM_Per_User,

--    CAST(
--        AVG(total_post_launch_variable_cm)

--        AS DECIMAL(18,4)
--    ) AS Total_Variable_CM_Per_User

--FROM analytics.vw_customer_behaviour

--GROUP BY experiment_group

--ORDER BY experiment_group;



-- ============================================================================
-- STEP 22: DAYTIME SPILLOVER STATISTICAL UNCERTAINTY
-- ============================================================================

--WITH Group_Statistics AS
--(
--    SELECT
--        is_treatment,

--        COUNT_BIG(*) AS Sample_Size,

--        AVG(
--            CAST(
--                post_launch_day_orders AS FLOAT
--            )
--        ) AS Average_Day_Orders,

--        VAR(
--            CAST(
--                post_launch_day_orders AS FLOAT
--            )
--        ) AS Day_Order_Variance,

--        AVG(
--            CAST(day_variable_cm AS FLOAT)
--        ) AS Average_Day_CM,

--        VAR(
--            CAST(day_variable_cm AS FLOAT)
--        ) AS Day_CM_Variance

--    FROM analytics.vw_customer_behaviour

--    GROUP BY is_treatment
--),

--Spillover_Effects AS
--(
--    SELECT
--        t.Average_Day_Orders
--            - c.Average_Day_Orders
--            AS Day_Order_Effect,

--        SQRT(
--            t.Day_Order_Variance
--            / t.Sample_Size

--            +

--            c.Day_Order_Variance
--            / c.Sample_Size
--        ) AS Day_Order_SE,

--        t.Average_Day_CM
--            - c.Average_Day_CM
--            AS Day_CM_Effect,

--        SQRT(
--            t.Day_CM_Variance
--            / t.Sample_Size

--            +

--            c.Day_CM_Variance
--            / c.Sample_Size
--        ) AS Day_CM_SE

--    FROM Group_Statistics AS t

--    CROSS JOIN Group_Statistics AS c

--    WHERE t.is_treatment = 1

--      AND c.is_treatment = 0
--)

--SELECT
--    CAST(
--        Day_Order_Effect AS DECIMAL(18,6)
--    ) AS Additional_Day_Orders_Per_User,

--    CAST(
--        Day_Order_Effect - 1.96 * Day_Order_SE

--        AS DECIMAL(18,6)
--    ) AS Day_Order_CI_Lower,

--    CAST(
--        Day_Order_Effect + 1.96 * Day_Order_SE

--        AS DECIMAL(18,6)
--    ) AS Day_Order_CI_Upper,

--    CAST(
--        Day_CM_Effect AS DECIMAL(18,4)
--    ) AS Additional_Day_CM_Per_User,

--    CAST(
--        Day_CM_Effect - 1.96 * Day_CM_SE

--        AS DECIMAL(18,4)
--    ) AS Day_CM_CI_Lower,

--    CAST(
--        Day_CM_Effect + 1.96 * Day_CM_SE

--        AS DECIMAL(18,4)
--    ) AS Day_CM_CI_Upper,

--    CASE
--        WHEN Day_Order_Effect
--             - 1.96 * Day_Order_SE > 0

--            THEN 'Positive Daytime Spillover'

--        WHEN Day_Order_Effect
--             + 1.96 * Day_Order_SE < 0

--            THEN 'Negative Daytime Spillover'

--        ELSE 'Inconclusive Daytime Spillover'

--    END AS Spillover_Assessment

--FROM Spillover_Effects;


-- ============================================================================
-- STEP 23: CUSTOMER SEGMENT FINANCIAL CONTRIBUTION
-- ============================================================================

--SELECT
--    customer_activity_segment,

--    COUNT_BIG(*) AS Customers,

--    SUM(post_launch_day_orders)
--        AS Day_Orders,

--    SUM(post_launch_night_orders)
--        AS Night_Orders,

--    CAST(
--        SUM(post_launch_day_gmv)
--        AS DECIMAL(20,2)
--    ) AS Day_GMV,

--    CAST(
--        SUM(post_launch_night_gmv)
--        AS DECIMAL(20,2)
--    ) AS Night_GMV,

--    CAST(
--        SUM(day_variable_cm)
--        AS DECIMAL(20,2)
--    ) AS Day_Contribution,

--    CAST(
--        SUM(night_variable_cm)
--        AS DECIMAL(20,2)
--    ) AS Night_Variable_Contribution,

--    CAST(
--        SUM(night_allocated_cm)
--        AS DECIMAL(20,2)
--    ) AS Night_Allocated_Contribution,

--    CAST(
--        SUM(
--            CAST(day_variable_cm AS DECIMAL(24,8))

--            +

--            CAST(night_allocated_cm AS DECIMAL(24,8))
--        )

--        AS DECIMAL(20,2)
--    ) AS Total_Allocated_Contribution,

--    CAST(
--        AVG(
--            CAST(day_variable_cm AS DECIMAL(24,8))

--            +

--            CAST(night_allocated_cm AS DECIMAL(24,8))
--        )

--        AS DECIMAL(18,2)
--    ) AS Allocated_Contribution_Per_Customer

--FROM analytics.vw_customer_behaviour

--GROUP BY customer_activity_segment

--ORDER BY Total_Allocated_Contribution DESC;



-- ============================================================================
-- STEP 24: REQUIRED DAYTIME SPILLOVER TO OFFSET NIGHT LOSSES
-- ============================================================================

--WITH Economics AS
--(
--    SELECT
--        MAX(
--            CASE
--                WHEN is_night = 1

--                    THEN total_contribution_margin
--            END
--        ) AS Night_Total_CM,

--        MAX(
--            CASE
--                WHEN is_night = 0

--                    THEN contribution_margin_per_order
--            END
--        ) AS Day_CM_Per_Order

--    FROM analytics.vw_unit_economics_summary
--),

--Night_Customers AS
--(
--    SELECT
--        COUNT_BIG(*) AS Night_Adopters

--    FROM analytics.vw_customer_behaviour

--    WHERE is_night_customer = 1
--)

--SELECT
--    CAST(
--        e.Night_Total_CM
--        AS DECIMAL(20,2)
--    ) AS Night_Total_CM,

--    CAST(
--        e.Day_CM_Per_Order
--        AS DECIMAL(18,2)
--    ) AS Day_CM_Per_Order,

--    c.Night_Adopters,

--    CEILING(
--        -e.Night_Total_CM
--        / NULLIF(e.Day_CM_Per_Order, 0)
--    ) AS Additional_Day_Orders_Required,

--    CAST(
--        -e.Night_Total_CM
--        /
--        NULLIF(
--            e.Day_CM_Per_Order
--            * c.Night_Adopters,
--            0
--        )

--        AS DECIMAL(18,4)
--    ) AS Additional_Day_Orders_Per_Night_User,

--    CAST(
--        -e.Night_Total_CM
--        / NULLIF(c.Night_Adopters, 0)

--        AS DECIMAL(18,2)
--    ) AS Additional_CM_Required_Per_Night_User

--FROM Economics AS e

--CROSS JOIN Night_Customers AS c;



-- ============================================================================
-- STEP 25: CONSOLIDATED NIGHT RETENTION SUMMARY
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_night_retention_summary

--AS

--WITH Night_Engagement AS
--(
--    SELECT
--        COUNT_BIG(*) AS total_night_customers,

--        SUM(
--            CASE
--                WHEN post_launch_night_orders >= 2

--                    THEN 1 ELSE 0
--            END
--        ) AS repeat_customers,

--        SUM(
--            CASE
--                WHEN active_night_dates >= 2

--                    THEN 1 ELSE 0
--            END
--        ) AS multi_date_customers,

--        SUM(
--            CASE
--                WHEN active_night_weeks >= 2

--                    THEN 1 ELSE 0
--            END
--        ) AS multi_week_customers,

--        SUM(
--            CASE
--                WHEN active_night_weeks >= 4

--                    THEN 1 ELSE 0
--            END
--        ) AS four_week_customers

--    FROM analytics.vw_customer_behaviour

--    WHERE is_night_customer = 1
--)

--SELECT
--    v.metric_id,

--    v.retention_metric,

--    v.customers,

--    n.total_night_customers,

--    CAST(
--        100.0 * v.customers
--        / NULLIF(n.total_night_customers, 0)

--        AS DECIMAL(12,6)
--    ) AS customer_percentage

--FROM Night_Engagement AS n

--CROSS APPLY
--(
--    VALUES

--    (
--        1,
--        'At least one night order',
--        n.total_night_customers
--    ),

--    (
--        2,
--        'At least two night orders',
--        n.repeat_customers
--    ),

--    (
--        3,
--        'At least two distinct night dates',
--        n.multi_date_customers
--    ),

--    (
--        4,
--        'At least two active weeks',
--        n.multi_week_customers
--    ),

--    (
--        5,
--        'At least four active weeks',
--        n.four_week_customers
--    )

--) AS v
--(
--    metric_id,
--    retention_metric,
--    customers
--);
--GO


-- Execute the view
--SELECT
--    retention_metric,

--    customers,

--    total_night_customers,

--    CAST(
--        customer_percentage
--        AS DECIMAL(10,2)
--    ) AS Customer_Percentage

--FROM analytics.vw_night_retention_summary

--ORDER BY metric_id;



-- ============================================================================
-- STEP 26: BONUS QUESTION REPORTING SUMMARY
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_daytime_spillover_summary

--AS

--SELECT
--    night_adoption_group,

--    COUNT_BIG(*) AS customers,

--    SUM(pre_launch_day_orders)
--        AS baseline_day_orders,

--    SUM(post_launch_day_orders)
--        AS post_launch_day_orders,

--    SUM(post_launch_night_orders)
--        AS post_launch_night_orders,

--    CAST(
--        AVG(
--            CAST(
--                pre_launch_day_orders
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,8)
--    ) AS baseline_day_frequency,

--    CAST(
--        AVG(
--            CAST(
--                post_launch_day_orders
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,8)
--    ) AS post_launch_day_frequency,

--    CAST(
--        AVG(
--            CAST(
--                daytime_order_change
--                AS DECIMAL(18,8)
--            )
--        )

--        AS DECIMAL(18,8)
--    ) AS daytime_frequency_change,

--    CAST(
--        100.0 *
--        SUM(daytime_order_change)
--        / NULLIF(SUM(pre_launch_day_orders), 0)

--        AS DECIMAL(18,6)
--    ) AS daytime_growth_percentage,

--    CAST(
--        AVG(day_variable_cm)
--        AS DECIMAL(18,6)
--    ) AS daytime_cm_per_customer,

--    CAST(
--        AVG(total_post_launch_variable_cm)
--        AS DECIMAL(18,6)
--    ) AS total_variable_cm_per_customer

--FROM analytics.vw_customer_behaviour

--GROUP BY night_adoption_group;
--GO


-- Execute the view
--SELECT
--    *

--FROM analytics.vw_daytime_spillover_summary

--ORDER BY night_adoption_group;


-- ============================================================================
-- STEP 27: COHORT RETENTION QUALITY VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Cohort_Week_Records,

--    COUNT(DISTINCT cohort_week)
--        AS Unique_Cohorts,

--    MAX(weeks_since_adoption)
--        AS Maximum_Followup_Weeks,

--    SUM(
--        CASE
--            WHEN retained_customers > cohort_customers

--                THEN 1 ELSE 0
--        END
--    ) AS Retention_Above_Cohort_Size,

--    SUM(
--        CASE
--            WHEN retention_percentage < 0

--              OR retention_percentage > 100

--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Retention_Percentage,

--    SUM(
--        CASE
--            WHEN weeks_since_adoption < 0

--                THEN 1 ELSE 0
--        END
--    ) AS Negative_Followup_Weeks,

--    SUM(
--        CASE
--            WHEN weeks_since_adoption = 0
--             AND retention_percentage <> 100

--                THEN 1 ELSE 0
--        END
--    ) AS Invalid_Week_Zero_Retention,

--    SUM(
--        CASE
--            WHEN weeks_since_adoption = 0

--                THEN cohort_customers
--            ELSE 0
--        END
--    ) AS Total_Cohort_Customers

--FROM analytics.vw_night_cohort_retention;



-- ============================================================================
-- STEP 28: CUSTOMER FINANCIAL RECONCILIATION
-- ============================================================================

--WITH Customer_Level AS
--(
--    SELECT
--        SUM(post_launch_night_orders)
--            AS Night_Orders,

--        SUM(post_launch_day_orders)
--            AS Day_Orders,

--        SUM(night_variable_cm)
--            AS Night_Variable_CM,

--        SUM(night_allocated_cm)
--            AS Night_Allocated_CM,

--        SUM(day_variable_cm)
--            AS Day_Variable_CM

--    FROM analytics.vw_customer_behaviour
--),

--Order_Level AS
--(
--    SELECT
--        SUM(
--            CASE WHEN is_night = 1
--                THEN 1 ELSE 0 END
--        ) AS Night_Orders,

--        SUM(
--            CASE WHEN is_night = 0
--                THEN 1 ELSE 0 END
--        ) AS Day_Orders,

--        SUM(
--            CASE WHEN is_night = 1

--                THEN variable_contribution_margin
--                ELSE 0 END
--        ) AS Night_Variable_CM,

--        SUM(
--            CASE WHEN is_night = 1

--                THEN contribution_margin
--                ELSE 0 END
--        ) AS Night_Allocated_CM,

--        SUM(
--            CASE WHEN is_night = 0

--                THEN variable_contribution_margin
--                ELSE 0 END
--        ) AS Day_Variable_CM

--    FROM analytics.vw_order_economics
--)

--SELECT
--    c.Night_Orders - o.Night_Orders
--        AS Night_Order_Difference,

--    c.Day_Orders - o.Day_Orders
--        AS Day_Order_Difference,

--    CAST(
--        c.Night_Variable_CM
--        - o.Night_Variable_CM

--        AS DECIMAL(20,2)
--    ) AS Night_Variable_CM_Difference,

--    CAST(
--        c.Night_Allocated_CM
--        - o.Night_Allocated_CM

--        AS DECIMAL(20,2)
--    ) AS Night_Allocated_CM_Difference,

--    CAST(
--        c.Day_Variable_CM
--        - o.Day_Variable_CM

--        AS DECIMAL(20,2)
--    ) AS Day_CM_Difference,

--    CASE
--        WHEN c.Night_Orders = o.Night_Orders

--         AND c.Day_Orders = o.Day_Orders

--         AND ABS(
--                c.Night_Variable_CM
--                - o.Night_Variable_CM
--             ) < 0.01

--         AND ABS(
--                c.Night_Allocated_CM
--                - o.Night_Allocated_CM
--             ) < 0.01

--         AND ABS(
--                c.Day_Variable_CM
--                - o.Day_Variable_CM
--             ) < 0.01

--            THEN 'PASS'

--        ELSE 'FAIL'

--    END AS Validation_Status

--FROM Customer_Level AS c

--CROSS JOIN Order_Level AS o;



-- ============================================================================
-- STEP 29: CUSTOMER BEHAVIOUR VALIDATION SCORECARD
-- ============================================================================

--WITH Validation_Checks AS
--(
--    SELECT
--        'Customer Population' AS Quality_Check,

--        42000 AS Expected_Value,

--        COUNT_BIG(*) AS Actual_Value

--    FROM analytics.vw_customer_behaviour

--    UNION ALL

--    SELECT
--        'Night Customers',

--        8968,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE is_night_customer = 1

--    UNION ALL

--    SELECT
--        'Non-Night Customers',

--        33032,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE is_night_customer = 0

--    UNION ALL

--    SELECT
--        'Day and Night Customers',

--        7740,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE post_launch_night_orders > 0

--      AND post_launch_day_orders > 0

--    UNION ALL

--    SELECT
--        'Night Only Customers',

--        1228,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE post_launch_night_orders > 0

--      AND post_launch_day_orders = 0

--    UNION ALL

--    SELECT
--        'Day Only Customers',

--        28612,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE post_launch_night_orders = 0

--      AND post_launch_day_orders > 0

--    UNION ALL

--    SELECT
--        'Inactive Customers',

--        4420,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE post_launch_orders = 0

--    UNION ALL

--    SELECT
--        'Repeat Night Customers',

--        7687,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE is_repeat_night_customer = 1

--    UNION ALL

--    SELECT
--        'Multiple Night Dates',

--        7652,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE active_night_dates >= 2

--    UNION ALL

--    SELECT
--        'Multiple Active Weeks',

--        7386,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE active_night_weeks >= 2

--    UNION ALL

--    SELECT
--        'Four or More Active Weeks',

--        2278,

--        COUNT_BIG(*)

--    FROM analytics.vw_customer_behaviour

--    WHERE active_night_weeks >= 4

--    UNION ALL

--    SELECT
--        'Customer Cohort Population',

--        8968,

--        COUNT_BIG(*)

--    FROM analytics.vw_night_customer_cohort

--    UNION ALL

--    SELECT
--        'Cohort Retention Records',

--        36,

--        COUNT_BIG(*)

--    FROM analytics.vw_night_cohort_retention
--)

--SELECT
--    Quality_Check,

--    Expected_Value,

--    Actual_Value,

--    Actual_Value - Expected_Value
--        AS Difference,

--    CASE
--        WHEN Expected_Value = Actual_Value

--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS Validation_Status

--FROM Validation_Checks

--ORDER BY
--    CASE
--        WHEN Expected_Value <> Actual_Value
--            THEN 1 ELSE 2
--    END,

--    Quality_Check;




