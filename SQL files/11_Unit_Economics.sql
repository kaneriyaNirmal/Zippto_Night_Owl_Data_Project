/*
===============================================================================
 PROJECT       : Zippto Night Owl
 MODULE        : Unit Economics and Profitability Analysis
 SCRIPT        : 11_Unit_Economics.sql
 AUTHOR        : Nirmal Kaneriya
 PLATFORM      : Microsoft SQL Server 2022
===============================================================================

 BUSINESS OBJECTIVE
 -------------------------------------------------------------------------------
 Determine whether late-night delivery generates positive contribution
 margin after accounting for goods margin, promotional discounts,
 delivery fees, rider expenses, packaging and fixed night operating costs.

 OFFICIAL COST MODEL
 -------------------------------------------------------------------------------
 Goods Margin       = 22% of (GMV - Discount)
 Net Revenue        = Goods Margin + Delivery Fee
 Variable CM        = Net Revenue - Rider Cost - Packaging Cost
 Contribution Margin = Variable CM - Allocated Night Store Cost

 COST PARAMETERS
 -------------------------------------------------------------------------------
 Gross Margin on Goods       : 22%
 Packaging Cost per Order    : INR 7
 Night Store Cost per Night  : INR 2300
 Rider Cost                  : Hour-specific cost schedule

 ANALYTICAL SCOPE
 -------------------------------------------------------------------------------
 - Delivered original orders only
 - Post-launch observation period
 - IST-based order classification
 - All eligible night-enabled store dates
 - Explicit accounting for zero-order store-nights
 - Separate refund-adjusted sensitivity calculation
 - Full precision retained until final presentation

 BUSINESS QUESTIONS SUPPORTED
 -------------------------------------------------------------------------------
 Q6. Contribution margin per night and day order.
 Q7. City with the most negative contribution margin per night order.

===============================================================================
*/

--USE Zippto_Night_Owl;
--GO

--SET NOCOUNT ON;
--GO


-- ============================================================================
-- STEP 2: OFFICIAL COST PARAMETER VERIFICATION
-- ============================================================================

--SELECT
--    parameter_name,

--    parameter_value,

--    parameter_unit,

--    source_file,

--    [description]

--FROM core.cost_parameters

--ORDER BY parameter_name;


-- Validate all three automatically
--WITH Parameter_Validation AS
--(
--    SELECT
--        v.parameter_name,

--        v.expected_value,

--        p.parameter_value AS actual_value

--    FROM
--    (
--        VALUES
--        (
--            'gross_margin_on_goods',
--            CAST(0.22 AS DECIMAL(18,6))
--        ),
--        (
--            'packaging_cost_per_order',
--            CAST(7.00 AS DECIMAL(18,6))
--        ),
--        (
--            'night_store_cost_per_store_per_night_inr',
--            CAST(2300.00 AS DECIMAL(18,6))
--        )

--    ) AS v(parameter_name, expected_value)

--    LEFT JOIN core.cost_parameters AS p

--        ON v.parameter_name = p.parameter_name
--)

--SELECT
--    parameter_name,

--    expected_value,

--    actual_value,

--    CASE
--        WHEN expected_value = actual_value
--            THEN 'PASS'
--        ELSE 'FAIL'
--    END AS validation_status

--FROM Parameter_Validation;


-- ============================================================================
-- STEP 3: CENTRALIZED COST PARAMETER VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_cost_parameters

--AS

--SELECT

--    CAST(
--        MAX(
--            CASE
--                WHEN parameter_name =
--                    'gross_margin_on_goods'

--                    THEN parameter_value
--            END
--        )
--        AS DECIMAL(9,6)
--    ) AS goods_margin_rate,

--    CAST(
--        MAX(
--            CASE
--                WHEN parameter_name =
--                    'packaging_cost_per_order'

--                    THEN parameter_value
--            END
--        )
--        AS DECIMAL(12,2)
--    ) AS packaging_cost_per_order,

--    CAST(
--        MAX(
--            CASE
--                WHEN parameter_name =
--                    'night_store_cost_per_store_per_night_inr'

--                    THEN parameter_value
--            END
--        )
--        AS DECIMAL(12,2)
--    ) AS fixed_cost_per_store_night

--FROM core.cost_parameters;
--GO


-- Validate the view
--SELECT
--    *
--FROM analytics.vw_cost_parameters;


-- ============================================================================
-- STEP 4: HOURLY RIDER COST VALIDATION
-- ============================================================================

--SELECT
--    [hour],

--    hour_label,

--    hour_band,

--    time_segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    MIN(rider_cost)
--        AS Minimum_Rider_Cost,

--    MAX(rider_cost)
--        AS Maximum_Rider_Cost,

--    MIN(scheduled_rider_cost)
--        AS Scheduled_Rider_Cost,

--    SUM(rider_cost)
--        AS Total_Rider_Expense,

--    SUM(
--        CASE
--            WHEN rider_cost IS NULL
--              OR scheduled_rider_cost IS NULL
--              OR rider_cost <> scheduled_rider_cost

--                THEN 1 ELSE 0
--        END
--    ) AS Cost_Mismatch,

--    CASE
--        WHEN SUM(
--            CASE
--                WHEN rider_cost IS NULL
--                  OR scheduled_rider_cost IS NULL
--                  OR rider_cost <> scheduled_rider_cost

--                    THEN 1 ELSE 0
--            END
--        ) = 0

--            THEN 'PASS'

--        ELSE 'FAIL'

--    END AS Validation_Status

--FROM analytics.vw_post_launch_orders

--GROUP BY
--    [hour],
--    hour_label,
--    hour_band,
--    time_segment

--ORDER BY [hour];


-- ============================================================================
-- STEP 5: ORDER LEVEL VARIABLE ECONOMICS
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_order_variable_economics

--AS

--WITH Revenue_Components AS
--(
--    SELECT
--        o.order_id,

--        o.customer_id,

--        o.store_id,

--        o.rider_id,

--        o.order_city,

--        o.created_at_ist,

--        o.order_date,

--        o.[hour],

--        o.hour_label,

--        o.hour_band,

--        o.hour_band_sort,

--        o.time_segment,

--        o.is_night,

--        o.day_name,

--        o.day_type,

--        o.is_weekend,

--        o.observation_week,

--        o.experiment_week,

--        o.week_start_date,

--        o.week_end_date,

--        o.experiment_group,

--        o.is_treatment,

--        o.gmv,

--        o.discount,

--        o.delivery_fee,

--        o.promo_code,

--        o.is_refunded,

--        o.refund_amount,

--        o.net_gmv,

--        o.rider_cost,

--        o.promised_minutes,

--        o.delivered_minutes,

--        o.on_time,

--        p.goods_margin_rate,

--        p.packaging_cost_per_order AS packaging_cost,

--        CAST(
--            o.gmv - o.discount

--            AS DECIMAL(18,4)
--        ) AS discounted_basket,

--        CAST(
--            (o.gmv - o.discount)
--            * p.goods_margin_rate

--            AS DECIMAL(18,8)
--        ) AS goods_margin,

--        CAST(
--            (
--                o.gmv
--                - o.discount
--                - o.refund_amount
--            )
--            * p.goods_margin_rate

--            AS DECIMAL(18,8)
--        ) AS refund_adjusted_goods_margin

--    FROM analytics.vw_post_launch_orders AS o

--    CROSS JOIN analytics.vw_cost_parameters AS p
--),

--Revenue_Calculation AS
--(
--    SELECT
--        *,

--        CAST(
--            goods_margin + delivery_fee

--            AS DECIMAL(18,8)
--        ) AS net_revenue,

--        CAST(
--            refund_adjusted_goods_margin
--            + delivery_fee

--            AS DECIMAL(18,8)
--        ) AS refund_adjusted_net_revenue,

--        CAST(
--            rider_cost + packaging_cost

--            AS DECIMAL(18,8)
--        ) AS variable_fulfilment_cost

--    FROM Revenue_Components
--)

--SELECT
--    *,

--    CAST(
--        net_revenue - variable_fulfilment_cost

--        AS DECIMAL(18,8)
--    ) AS variable_contribution_margin,

--    CAST(
--        refund_adjusted_net_revenue
--        - variable_fulfilment_cost

--        AS DECIMAL(18,8)
--    ) AS refund_adjusted_variable_cm

--FROM Revenue_Calculation;
--GO


-- ============================================================================
-- STEP 6: ORDER LEVEL ECONOMICS INSPECTION
-- ============================================================================

--SELECT TOP (20)
--    order_id,

--    order_city,

--    order_date,

--    time_segment,

--    experiment_group,

--    gmv,

--    discount,

--    discounted_basket,

--    goods_margin,

--    delivery_fee,

--    net_revenue,

--    rider_cost,

--    packaging_cost,

--    variable_fulfilment_cost,

--    variable_contribution_margin,

--    refund_amount,

--    refund_adjusted_variable_cm

--FROM analytics.vw_order_variable_economics

--WHERE is_night = 1

--ORDER BY created_at_ist;


-- ============================================================================
-- STEP 7: VARIABLE ECONOMICS BY TIME SEGMENT
-- ============================================================================

--SELECT
--    time_segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    CAST(
--        AVG(gmv)
--        AS DECIMAL(18,2)
--    ) AS AOV,

--    CAST(
--        AVG(discount)
--        AS DECIMAL(18,2)
--    ) AS Discount_Per_Order,

--    CAST(
--        AVG(goods_margin)
--        AS DECIMAL(18,2)
--    ) AS Goods_Margin_Per_Order,

--    CAST(
--        AVG(delivery_fee)
--        AS DECIMAL(18,2)
--    ) AS Delivery_Fee_Per_Order,

--    CAST(
--        AVG(net_revenue)
--        AS DECIMAL(18,2)
--    ) AS Net_Revenue_Per_Order,

--    CAST(
--        AVG(rider_cost)
--        AS DECIMAL(18,2)
--    ) AS Rider_Cost_Per_Order,

--    CAST(
--        AVG(packaging_cost)
--        AS DECIMAL(18,2)
--    ) AS Packaging_Cost_Per_Order,

--    CAST(
--        AVG(variable_fulfilment_cost)
--        AS DECIMAL(18,2)
--    ) AS Variable_Cost_Per_Order,

--    CAST(
--        AVG(variable_contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        SUM(variable_contribution_margin)
--        AS DECIMAL(20,2)
--    ) AS Total_Variable_CM

--FROM analytics.vw_order_variable_economics

--GROUP BY time_segment

--ORDER BY time_segment DESC;



-- ============================================================================
-- STEP 8: STORE NIGHT FIXED COST ALLOCATION
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_store_night_cost

--AS

--SELECT
--    s.store_id,

--    s.store_city,

--    s.operating_date,

--    s.observation_week,

--    s.experiment_week,

--    s.experiment_week_label,

--    s.week_start_date,

--    s.week_end_date,

--    s.day_name,

--    s.day_type,

--    s.is_weekend,

--    s.night_orders,

--    s.unique_customers,

--    s.total_gmv,

--    s.total_discount,

--    s.total_delivery_fee,

--    s.total_refund,

--    s.net_gmv,

--    s.total_rider_cost,

--    s.is_zero_order_night,

--    p.fixed_cost_per_store_night,

--    CAST(
--        CASE
--            WHEN s.night_orders > 0

--                THEN
--                    p.fixed_cost_per_store_night
--                    /
--                    NULLIF(
--                        CAST(
--                            s.night_orders
--                            AS DECIMAL(18,6)
--                        ),
--                        0
--                    )

--            ELSE 0

--        END AS DECIMAL(18,10)
--    ) AS fixed_cost_per_order,

--    CAST(
--        CASE
--            WHEN s.night_orders = 0

--                THEN p.fixed_cost_per_store_night

--            ELSE 0

--        END AS DECIMAL(18,2)
--    ) AS unallocated_fixed_cost,

--    CAST(
--        CASE
--            WHEN s.night_orders > 0

--                THEN p.fixed_cost_per_store_night

--            ELSE 0

--        END AS DECIMAL(18,2)
--    ) AS allocated_fixed_cost

--FROM analytics.vw_store_night_activity AS s

--CROSS JOIN analytics.vw_cost_parameters AS p;
--GO



-- ============================================================================
-- STEP 9: STORE NIGHT COST VALIDATION
-- ============================================================================

--SELECT
--    COALESCE(store_city, 'TOTAL') AS City,

--    COUNT(DISTINCT store_id)
--        AS Night_Enabled_Stores,

--    COUNT_BIG(*) AS Eligible_Store_Nights,

--    SUM(night_orders)
--        AS Delivered_Night_Orders,

--    SUM(CAST(is_zero_order_night AS INT))
--        AS Zero_Order_Store_Nights,

--    SUM(fixed_cost_per_store_night)
--        AS Total_Fixed_Cost,

--    SUM(allocated_fixed_cost)
--        AS Allocated_Fixed_Cost,

--    SUM(unallocated_fixed_cost)
--        AS Unallocated_Fixed_Cost,

--    CAST(
--        SUM(fixed_cost_per_store_night)
--        / NULLIF(SUM(night_orders), 0)

--        AS DECIMAL(18,2)
--    ) AS Effective_Fixed_Cost_Per_Order,

--    CAST(
--        SUM(fixed_cost_per_store_night)
--        - SUM(allocated_fixed_cost)
--        - SUM(unallocated_fixed_cost)

--        AS DECIMAL(18,2)
--    ) AS Allocation_Difference

--FROM analytics.vw_store_night_cost

--GROUP BY ROLLUP(store_city)

--ORDER BY
--    GROUPING(store_city),
--    store_city;



-- ============================================================================
-- STEP 10: FINAL ORDER LEVEL CONTRIBUTION MARGIN
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_order_economics

--AS

--WITH Cost_Allocation AS
--(
--    SELECT
--        o.*,

--        s.night_orders AS store_night_orders,

--        CAST(
--            CASE
--                WHEN o.is_night = 1

--                    THEN s.fixed_cost_per_order

--                ELSE 0

--            END AS DECIMAL(18,10)
--        ) AS allocated_night_store_cost

--    FROM analytics.vw_order_variable_economics AS o

--    LEFT JOIN analytics.vw_store_night_cost AS s

--        ON o.store_id = s.store_id

--       AND o.order_date = s.operating_date

--       AND o.is_night = 1
--),

--Contribution_Calculation AS
--(
--    SELECT
--        *,

--        CAST(
--            variable_fulfilment_cost
--            + allocated_night_store_cost

--            AS DECIMAL(22,10)
--        ) AS total_operating_cost,

--        CAST(
--            variable_contribution_margin
--            - allocated_night_store_cost

--            AS DECIMAL(22,10)
--        ) AS contribution_margin,

--        CAST(
--            refund_adjusted_variable_cm
--            - allocated_night_store_cost

--            AS DECIMAL(22,10)
--        ) AS refund_adjusted_contribution_margin

--    FROM Cost_Allocation
--)

--SELECT
--    *,

--    CASE
--        WHEN contribution_margin IS NULL
--            THEN 'Missing Cost'

--        WHEN contribution_margin > 0
--            THEN 'Profitable'

--        WHEN contribution_margin < 0
--            THEN 'Loss Making'

--        ELSE 'Break Even'

--    END AS contribution_status,

--    CAST(
--        CASE
--            WHEN contribution_margin IS NULL
--                THEN NULL

--            WHEN contribution_margin > 0
--                THEN 1

--            ELSE 0

--        END AS BIT
--    ) AS is_margin_positive

--FROM Contribution_Calculation;
--GO



-- ============================================================================
-- STEP 11: ORDER ECONOMICS QUALITY VALIDATION
-- ============================================================================

--SELECT
--    COUNT_BIG(*) AS Total_Orders,

--    COUNT(DISTINCT order_id)
--        AS Unique_Orders,

--    COUNT_BIG(*) - COUNT(DISTINCT order_id)
--        AS Duplicate_Orders,

--    SUM(
--        CASE
--            WHEN goods_margin_rate IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Goods_Margin_Rate,

--    SUM(
--        CASE
--            WHEN packaging_cost IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Packaging_Cost,

--    SUM(
--        CASE
--            WHEN rider_cost IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Rider_Cost,

--    SUM(
--        CASE
--            WHEN is_night = 1
--             AND allocated_night_store_cost IS NULL

--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Night_Cost,

--    SUM(
--        CASE
--            WHEN is_night = 0
--             AND allocated_night_store_cost <> 0

--                THEN 1 ELSE 0
--        END
--    ) AS Incorrect_Day_Store_Cost,

--    SUM(
--        CASE
--            WHEN contribution_margin IS NULL
--                THEN 1 ELSE 0
--        END
--    ) AS Missing_Contribution_Margin,

--    CAST(
--        SUM(allocated_night_store_cost)
--        AS DECIMAL(20,2)
--    ) AS Total_Allocated_Fixed_Cost

--FROM analytics.vw_order_economics;



-- ============================================================================
-- STEP 12: STORE NIGHT PROFITABILITY VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_store_night_economics

--AS

--WITH Night_Financials AS
--(
--    SELECT
--        store_id,

--        order_date,

--        SUM(goods_margin) AS total_goods_margin,

--        SUM(net_revenue) AS total_net_revenue,

--        SUM(packaging_cost)
--            AS total_packaging_cost,

--        SUM(variable_contribution_margin)
--            AS total_variable_cm,

--        SUM(refund_adjusted_variable_cm)
--            AS total_refund_adjusted_variable_cm

--    FROM analytics.vw_order_variable_economics

--    WHERE is_night = 1

--    GROUP BY
--        store_id,
--        order_date
--)

--SELECT
--    s.store_id,

--    s.store_city,

--    s.operating_date,

--    s.observation_week,

--    s.experiment_week,

--    s.week_start_date,

--    s.week_end_date,

--    s.day_name,

--    s.day_type,

--    s.is_weekend,

--    s.night_orders,

--    s.unique_customers,

--    s.total_gmv,

--    s.total_discount,

--    s.total_delivery_fee,

--    s.total_refund,

--    s.net_gmv,

--    s.total_rider_cost,

--    s.is_zero_order_night,

--    s.fixed_cost_per_store_night,

--    s.unallocated_fixed_cost,

--    CAST(
--        COALESCE(n.total_goods_margin, 0)

--        AS DECIMAL(22,8)
--    ) AS total_goods_margin,

--    CAST(
--        COALESCE(n.total_net_revenue, 0)

--        AS DECIMAL(22,8)
--    ) AS total_net_revenue,

--    CAST(
--        COALESCE(n.total_packaging_cost, 0)

--        AS DECIMAL(22,8)
--    ) AS total_packaging_cost,

--    CAST(
--        COALESCE(n.total_variable_cm, 0)

--        AS DECIMAL(22,8)
--    ) AS total_variable_cm,

--    CAST(
--        COALESCE(n.total_variable_cm, 0)
--        - s.fixed_cost_per_store_night

--        AS DECIMAL(22,8)
--    ) AS total_contribution_margin,

--    CAST(
--        COALESCE(
--            n.total_refund_adjusted_variable_cm,
--            0
--        )
--        - s.fixed_cost_per_store_night

--        AS DECIMAL(22,8)
--    ) AS refund_adjusted_contribution_margin,

--    CASE
--        WHEN s.night_orders = 0
--            THEN 'Zero Demand'

--        WHEN COALESCE(n.total_variable_cm, 0)
--             > s.fixed_cost_per_store_night

--            THEN 'Profitable'

--        WHEN COALESCE(n.total_variable_cm, 0)
--             = s.fixed_cost_per_store_night

--            THEN 'Break Even'

--        ELSE 'Loss Making'

--    END AS store_night_status

--FROM analytics.vw_store_night_cost AS s

--LEFT JOIN Night_Financials AS n

--    ON s.store_id = n.store_id

--   AND s.operating_date = n.order_date;
--GO



-- ============================================================================
-- STEP 13: NIGHT AND DAY UNIT ECONOMICS SUMMARY
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_unit_economics_summary

--AS

--WITH Segment_Financials AS
--(
--    SELECT
--        time_segment,

--        is_night,

--        COUNT_BIG(*) AS delivered_orders,

--        SUM(gmv) AS total_gmv,

--        SUM(discount) AS total_discount,

--        SUM(delivery_fee) AS total_delivery_fee,

--        SUM(refund_amount) AS total_refund,

--        SUM(net_gmv) AS net_gmv,

--        SUM(goods_margin) AS total_goods_margin,

--        SUM(net_revenue) AS total_net_revenue,

--        SUM(rider_cost) AS total_rider_cost,

--        SUM(packaging_cost) AS total_packaging_cost,

--        SUM(variable_contribution_margin)
--            AS total_variable_cm,

--        SUM(refund_adjusted_variable_cm)
--            AS total_refund_adjusted_variable_cm

--    FROM analytics.vw_order_variable_economics

--    GROUP BY
--        time_segment,
--        is_night
--),

--Night_Fixed_Cost AS
--(
--    SELECT
--        SUM(fixed_cost_per_store_night)
--            AS total_night_store_cost

--    FROM analytics.vw_store_night_cost
--),

--Financial_Model AS
--(
--    SELECT
--        s.*,

--        CAST(
--            CASE
--                WHEN s.is_night = 1

--                    THEN n.total_night_store_cost

--                ELSE 0

--            END AS DECIMAL(22,8)
--        ) AS total_fixed_store_cost

--    FROM Segment_Financials AS s

--    CROSS JOIN Night_Fixed_Cost AS n
--)

--SELECT
--    *,

--    CAST(
--        total_variable_cm
--        - total_fixed_store_cost

--        AS DECIMAL(24,8)
--    ) AS total_contribution_margin,

--    CAST(
--        total_refund_adjusted_variable_cm
--        - total_fixed_store_cost

--        AS DECIMAL(24,8)
--    ) AS total_refund_adjusted_cm,

--    CAST(
--        (
--            total_variable_cm
--            - total_fixed_store_cost
--        )
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,6)
--    ) AS contribution_margin_per_order,

--    CAST(
--        (
--            total_refund_adjusted_variable_cm
--            - total_fixed_store_cost
--        )
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,6)
--    ) AS refund_adjusted_cm_per_order

--FROM Financial_Model;
--GO



-- ============================================================================
-- STEP 14: COMPLETE UNIT ECONOMICS WATERFALL
-- ============================================================================

--SELECT
--    time_segment,

--    delivered_orders,

--    CAST(
--        total_gmv / NULLIF(delivered_orders, 0)
--        AS DECIMAL(18,2)
--    ) AS GMV_Per_Order,

--    CAST(
--        total_discount / NULLIF(delivered_orders, 0)
--        AS DECIMAL(18,2)
--    ) AS Discount_Per_Order,

--    CAST(
--        (total_gmv - total_discount)
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Discounted_Basket_Per_Order,

--    CAST(
--        total_goods_margin
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Goods_Margin_Per_Order,

--    CAST(
--        total_delivery_fee
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Delivery_Fee_Per_Order,

--    CAST(
--        total_net_revenue
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Net_Revenue_Per_Order,

--    CAST(
--        total_rider_cost
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Rider_Cost_Per_Order,

--    CAST(
--        total_packaging_cost
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Packaging_Per_Order,

--    CAST(
--        total_variable_cm
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        total_fixed_store_cost
--        / NULLIF(delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Fixed_Store_Cost_Per_Order,

--    CAST(
--        contribution_margin_per_order
--        AS DECIMAL(18,2)
--    ) AS Final_CM_Per_Order,

--    CAST(
--        total_contribution_margin
--        AS DECIMAL(20,2)
--    ) AS Total_Contribution_Margin,

--    CASE
--        WHEN total_contribution_margin > 0
--            THEN 'PROFITABLE'

--        WHEN total_contribution_margin < 0
--            THEN 'LOSS MAKING'

--        ELSE 'BREAK EVEN'

--    END AS Profitability_Status

--FROM analytics.vw_unit_economics_summary

--ORDER BY is_night DESC;



-- ============================================================================
-- STEP 15: CITY LEVEL NIGHT PROFITABILITY
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_city_night_profitability

--AS

--WITH City_Economics AS
--(
--    SELECT
--        store_city AS city,

--        COUNT(DISTINCT store_id)
--            AS night_enabled_stores,

--        COUNT_BIG(*) AS eligible_store_nights,

--        SUM(night_orders) AS night_orders,

--        SUM(total_gmv) AS total_gmv,

--        SUM(total_discount) AS total_discount,

--        SUM(total_delivery_fee)
--            AS total_delivery_fee,

--        SUM(total_refund) AS total_refund,

--        SUM(net_gmv) AS net_gmv,

--        SUM(total_net_revenue)
--            AS total_net_revenue,

--        SUM(total_rider_cost)
--            AS total_rider_cost,

--        SUM(total_packaging_cost)
--            AS total_packaging_cost,

--        SUM(total_variable_cm)
--            AS total_variable_cm,

--        SUM(fixed_cost_per_store_night)
--            AS total_fixed_store_cost,

--        SUM(total_contribution_margin)
--            AS total_contribution_margin,

--        SUM(refund_adjusted_contribution_margin)
--            AS total_refund_adjusted_cm,

--        SUM(CAST(is_zero_order_night AS INT))
--            AS zero_order_store_nights

--    FROM analytics.vw_store_night_economics

--    GROUP BY store_city
--)

--SELECT
--    *,

--    CAST(
--        total_gmv / NULLIF(night_orders, 0)
--        AS DECIMAL(18,6)
--    ) AS aov,

--    CAST(
--        1.0 * night_orders
--        / NULLIF(eligible_store_nights, 0)

--        AS DECIMAL(18,6)
--    ) AS orders_per_store_night,

--    CAST(
--        total_variable_cm
--        / NULLIF(night_orders, 0)

--        AS DECIMAL(18,6)
--    ) AS variable_cm_per_order,

--    CAST(
--        total_fixed_store_cost
--        / NULLIF(night_orders, 0)

--        AS DECIMAL(18,6)
--    ) AS fixed_cost_per_order,

--    CAST(
--        total_contribution_margin
--        / NULLIF(night_orders, 0)

--        AS DECIMAL(18,6)
--    ) AS cm_per_order,

--    CAST(
--        total_refund_adjusted_cm
--        / NULLIF(night_orders, 0)

--        AS DECIMAL(18,6)
--    ) AS refund_adjusted_cm_per_order

--FROM City_Economics;
--GO



-- ============================================================================
-- STEP 16: CITY PROFITABILITY RANKING
-- ============================================================================

--SELECT
--    DENSE_RANK() OVER
--    (
--        ORDER BY cm_per_order ASC
--    ) AS Loss_Rank,

--    city,

--    night_enabled_stores,

--    eligible_store_nights,

--    night_orders,

--    CAST(
--        orders_per_store_night
--        AS DECIMAL(18,2)
--    ) AS Orders_Per_Store_Night,

--    CAST(
--        aov AS DECIMAL(18,2)
--    ) AS AOV,

--    CAST(
--        variable_cm_per_order
--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        fixed_cost_per_order
--        AS DECIMAL(18,2)
--    ) AS Fixed_Cost_Per_Order,

--    CAST(
--        cm_per_order
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        total_contribution_margin
--        AS DECIMAL(20,2)
--    ) AS Total_CM,

--    CASE
--        WHEN total_contribution_margin > 0
--            THEN 'Profitable'
--        ELSE 'Loss Making'
--    END AS Profitability_Status

--FROM analytics.vw_city_night_profitability

--ORDER BY cm_per_order ASC;



-- ============================================================================
-- STEP 17: CITY AND HOUR BAND UNIT ECONOMICS
-- ============================================================================

--SELECT
--    order_city,

--    hour_band,

--    hour_band_sort,

--    time_segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    CAST(
--        AVG(gmv)
--        AS DECIMAL(18,2)
--    ) AS GMV_Per_Order,

--    CAST(
--        AVG(discount)
--        AS DECIMAL(18,2)
--    ) AS Discount_Per_Order,

--    CAST(
--        AVG(goods_margin)
--        AS DECIMAL(18,2)
--    ) AS Goods_Margin_Per_Order,

--    CAST(
--        AVG(delivery_fee)
--        AS DECIMAL(18,2)
--    ) AS Fee_Per_Order,

--    CAST(
--        AVG(net_revenue)
--        AS DECIMAL(18,2)
--    ) AS Net_Revenue_Per_Order,

--    CAST(
--        AVG(rider_cost)
--        AS DECIMAL(18,2)
--    ) AS Rider_Cost_Per_Order,

--    CAST(
--        AVG(packaging_cost)
--        AS DECIMAL(18,2)
--    ) AS Packaging_Per_Order,

--    CAST(
--        AVG(allocated_night_store_cost)
--        AS DECIMAL(18,2)
--    ) AS Store_Cost_Per_Order,

--    CAST(
--        AVG(contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        SUM(contribution_margin)
--        AS DECIMAL(20,2)
--    ) AS Total_CM,

--    CASE
--        WHEN SUM(contribution_margin) > 0
--            THEN 'Profitable'

--        WHEN SUM(contribution_margin) < 0
--            THEN 'Loss Making'

--        ELSE 'Break Even'

--    END AS Profitability_Status

--FROM analytics.vw_order_economics

--GROUP BY
--    order_city,
--    hour_band,
--    hour_band_sort,
--    time_segment

--ORDER BY
--    order_city,
--    hour_band_sort;



-- ============================================================================
-- STEP 18: HOURLY PROFITABILITY ANALYSIS
-- ============================================================================

--SELECT
--    [hour],

--    hour_label,

--    hour_band,

--    time_segment,

--    COUNT_BIG(*) AS Delivered_Orders,

--    CAST(
--        AVG(gmv)
--        AS DECIMAL(18,2)
--    ) AS AOV,

--    CAST(
--        AVG(net_revenue)
--        AS DECIMAL(18,2)
--    ) AS Revenue_Per_Order,

--    CAST(
--        AVG(rider_cost)
--        AS DECIMAL(18,2)
--    ) AS Rider_Cost_Per_Order,

--    CAST(
--        AVG(variable_contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        AVG(allocated_night_store_cost)
--        AS DECIMAL(18,2)
--    ) AS Allocated_Store_Cost_Per_Order,

--    CAST(
--        AVG(contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        SUM(contribution_margin)
--        AS DECIMAL(20,2)
--    ) AS Total_CM,

--    CAST(
--        100.0 *
--        SUM(
--            CASE
--                WHEN contribution_margin > 0
--                    THEN 1 ELSE 0
--            END
--        )
--        / NULLIF(COUNT_BIG(*), 0)

--        AS DECIMAL(10,2)
--    ) AS Positive_CM_Order_Percentage

--FROM analytics.vw_order_economics

--GROUP BY
--    [hour],
--    hour_label,
--    hour_band,
--    time_segment

--ORDER BY [hour];



-- ============================================================================
-- STEP 19: STORE LEVEL PROFITABILITY VIEW
-- ============================================================================

--CREATE OR ALTER VIEW analytics.vw_store_night_profitability

--AS

--SELECT
--    store_id,

--    store_city,

--    COUNT_BIG(*) AS operating_nights,

--    SUM(night_orders) AS total_night_orders,

--    CAST(
--        AVG(
--            CAST(
--                night_orders AS DECIMAL(18,6)
--            )
--        )
--        AS DECIMAL(18,6)
--    ) AS average_orders_per_night,

--    SUM(total_gmv) AS total_gmv,

--    SUM(total_net_revenue) AS total_net_revenue,

--    SUM(total_rider_cost) AS total_rider_cost,

--    SUM(total_packaging_cost)
--        AS total_packaging_cost,

--    SUM(total_variable_cm)
--        AS total_variable_cm,

--    SUM(fixed_cost_per_store_night)
--        AS total_fixed_store_cost,

--    SUM(total_contribution_margin)
--        AS total_contribution_margin,

--    SUM(refund_adjusted_contribution_margin)
--        AS total_refund_adjusted_cm,

--    CAST(
--        SUM(total_contribution_margin)
--        / NULLIF(SUM(night_orders), 0)

--        AS DECIMAL(18,6)
--    ) AS cm_per_order,

--    SUM(
--        CASE
--            WHEN total_contribution_margin > 0
--                THEN 1 ELSE 0
--        END
--    ) AS profitable_nights,

--    SUM(
--        CASE
--            WHEN total_contribution_margin < 0
--                THEN 1 ELSE 0
--        END
--    ) AS loss_making_nights,

--    SUM(CAST(is_zero_order_night AS INT))
--        AS zero_order_nights

--FROM analytics.vw_store_night_economics

--GROUP BY
--    store_id,
--    store_city;
--GO



-- ============================================================================
-- STEP 20: STORE PROFITABILITY RANKING
-- ============================================================================

--SELECT
--    DENSE_RANK() OVER
--    (
--        ORDER BY total_contribution_margin DESC

--    ) AS Profitability_Rank,

--    store_id,

--    store_city,

--    operating_nights,

--    total_night_orders,

--    CAST(
--        average_orders_per_night
--        AS DECIMAL(18,2)
--    ) AS Average_Orders_Per_Night,

--    CAST(
--        total_variable_cm
--        AS DECIMAL(20,2)
--    ) AS Variable_CM,

--    CAST(
--        total_fixed_store_cost
--        AS DECIMAL(20,2)
--    ) AS Fixed_Cost,

--    CAST(
--        total_contribution_margin
--        AS DECIMAL(20,2)
--    ) AS Total_CM,

--    CAST(
--        cm_per_order
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    profitable_nights,

--    loss_making_nights,

--    CAST(
--        100.0 * profitable_nights
--        / NULLIF(operating_nights, 0)

--        AS DECIMAL(10,2)
--    ) AS Profitable_Night_Percentage,

--    CASE
--        WHEN total_contribution_margin > 0
--            THEN 'Profitable'

--        WHEN total_contribution_margin < 0
--            THEN 'Loss Making'

--        ELSE 'Break Even'
--    END AS Store_Status

--FROM analytics.vw_store_night_profitability

--ORDER BY total_contribution_margin DESC;



-- Summarize store profitability
--SELECT
--    COUNT_BIG(*) AS Total_Night_Stores,

--    SUM(
--        CASE
--            WHEN total_contribution_margin > 0
--                THEN 1 ELSE 0
--        END
--    ) AS Profitable_Stores,

--    SUM(
--        CASE
--            WHEN total_contribution_margin < 0
--                THEN 1 ELSE 0
--        END
--    ) AS Loss_Making_Stores,

--    SUM(
--        CASE
--            WHEN total_refund_adjusted_cm > 0
--                THEN 1 ELSE 0
--        END
--    ) AS Refund_Adjusted_Profitable_Stores

--FROM analytics.vw_store_night_profitability;


-- ============================================================================
-- STEP 21: CITY LEVEL BREAK EVEN DEMAND
-- ============================================================================

--WITH Break_Even AS
--(
--    SELECT
--        c.city,

--        c.eligible_store_nights,

--        c.night_orders,

--        c.orders_per_store_night,

--        c.variable_cm_per_order,

--        c.total_contribution_margin,

--        p.fixed_cost_per_store_night,

--        CASE
--            WHEN c.variable_cm_per_order > 0

--                THEN
--                    p.fixed_cost_per_store_night
--                    /
--                    NULLIF(c.variable_cm_per_order, 0)

--            ELSE NULL

--        END AS break_even_orders

--    FROM analytics.vw_city_night_profitability AS c

--    CROSS JOIN analytics.vw_cost_parameters AS p
--)

--SELECT
--    city,

--    CAST(
--        orders_per_store_night
--        AS DECIMAL(18,2)
--    ) AS Current_Orders_Per_Store_Night,

--    CAST(
--        variable_cm_per_order
--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        break_even_orders
--        AS DECIMAL(18,2)
--    ) AS Theoretical_Break_Even_Orders,

--    CEILING(break_even_orders)
--        AS Minimum_Whole_Orders,

--    CAST(
--        break_even_orders - orders_per_store_night

--        AS DECIMAL(18,2)
--    ) AS Additional_Orders_Required,

--    CAST(
--        100.0 *
--        (
--            break_even_orders
--            / NULLIF(orders_per_store_night, 0)
--            - 1
--        )

--        AS DECIMAL(12,2)
--    ) AS Required_Demand_Growth_Percentage,

--    CAST(
--        total_contribution_margin
--        AS DECIMAL(20,2)
--    ) AS Current_Total_CM

--FROM Break_Even

--ORDER BY Required_Demand_Growth_Percentage;



-- ============================================================================
-- STEP 22: NETWORK BREAK EVEN ANALYSIS
-- ============================================================================

--WITH Network_Economics AS
--(
--    SELECT
--        COUNT_BIG(*) AS store_nights,

--        SUM(night_orders) AS night_orders,

--        SUM(total_variable_cm)
--            AS variable_cm,

--        SUM(fixed_cost_per_store_night)
--            AS fixed_cost,

--        SUM(total_contribution_margin)
--            AS total_cm

--    FROM analytics.vw_store_night_economics
--),

--Break_Even AS
--(
--    SELECT
--        *,

--        CAST(
--            1.0 * night_orders
--            / NULLIF(store_nights, 0)

--            AS DECIMAL(18,8)
--        ) AS current_orders_per_night,

--        CAST(
--            variable_cm
--            / NULLIF(night_orders, 0)

--            AS DECIMAL(18,8)
--        ) AS variable_cm_per_order,

--        CAST(
--            fixed_cost
--            / NULLIF(store_nights, 0)

--            AS DECIMAL(18,8)
--        ) AS fixed_cost_per_night

--    FROM Network_Economics
--)

--SELECT
--    store_nights,

--    night_orders,

--    CAST(
--        current_orders_per_night
--        AS DECIMAL(18,2)
--    ) AS Current_Orders_Per_Store_Night,

--    CAST(
--        variable_cm_per_order
--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        fixed_cost_per_night
--        AS DECIMAL(18,2)
--    ) AS Fixed_Cost_Per_Night,

--    CAST(
--        fixed_cost_per_night
--        / NULLIF(variable_cm_per_order, 0)

--        AS DECIMAL(18,2)
--    ) AS Break_Even_Orders_Per_Night,

--    CEILING(
--        fixed_cost_per_night
--        / NULLIF(variable_cm_per_order, 0)
--    ) AS Minimum_Whole_Orders,

--    CAST(
--        100.0 *
--        (
--            fixed_cost
--            / NULLIF(variable_cm, 0)
--            - 1
--        )

--        AS DECIMAL(12,2)
--    ) AS Required_Demand_Growth_Percentage,

--    CAST(
--        total_cm AS DECIMAL(20,2)
--    ) AS Current_Total_CM

--FROM Break_Even;



-- ============================================================================
-- STEP 23: WEEKLY NIGHT PROFITABILITY TREND
-- ============================================================================

--WITH Weekly_Economics AS
--(
--    SELECT
--        experiment_week,

--        MIN(operating_date)
--            AS week_start_date,

--        MAX(operating_date)
--            AS week_end_date,

--        COUNT_BIG(*) AS store_nights,

--        SUM(night_orders)
--            AS night_orders,

--        SUM(total_gmv)
--            AS total_gmv,

--        SUM(total_net_revenue)
--            AS total_net_revenue,

--        SUM(total_variable_cm)
--            AS variable_cm,

--        SUM(fixed_cost_per_store_night)
--            AS fixed_cost,

--        SUM(total_contribution_margin)
--            AS total_cm,

--        SUM(refund_adjusted_contribution_margin)
--            AS refund_adjusted_cm

--    FROM analytics.vw_store_night_economics

--    GROUP BY experiment_week
--),

--Weekly_Trend AS
--(
--    SELECT
--        *,

--        LAG(total_cm) OVER
--        (
--            ORDER BY experiment_week
--        ) AS previous_week_cm,

--        LAG(night_orders) OVER
--        (
--            ORDER BY experiment_week
--        ) AS previous_week_orders

--    FROM Weekly_Economics
--)

--SELECT
--    experiment_week,

--    week_start_date,

--    week_end_date,

--    store_nights,

--    night_orders,

--    CAST(
--        1.0 * night_orders
--        / NULLIF(store_nights, 0)

--        AS DECIMAL(18,2)
--    ) AS Orders_Per_Store_Night,

--    CAST(
--        variable_cm
--        / NULLIF(night_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        fixed_cost AS DECIMAL(20,2)
--    ) AS Weekly_Fixed_Cost,

--    CAST(
--        total_cm AS DECIMAL(20,2)
--    ) AS Weekly_CM,

--    CAST(
--        total_cm / NULLIF(night_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        refund_adjusted_cm
--        / NULLIF(night_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Refund_Adjusted_CM_Per_Order,

--    CAST(
--        total_cm - previous_week_cm

--        AS DECIMAL(20,2)
--    ) AS Weekly_CM_Change,

--    CAST(
--        SUM(total_cm) OVER
--        (
--            ORDER BY experiment_week

--            ROWS BETWEEN UNBOUNDED PRECEDING
--                     AND CURRENT ROW
--        )

--        AS DECIMAL(20,2)
--    ) AS Cumulative_CM

--FROM Weekly_Trend

--ORDER BY experiment_week;



-- ============================================================================
-- STEP 24: FREE DELIVERY VS CONTROL ORDER ECONOMICS
-- ============================================================================

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Night_Orders,

--    COUNT(DISTINCT customer_id)
--        AS Ordering_Customers,

--    CAST(
--        AVG(gmv)
--        AS DECIMAL(18,2)
--    ) AS AOV,

--    CAST(
--        AVG(discount)
--        AS DECIMAL(18,2)
--    ) AS Discount_Per_Order,

--    CAST(
--        AVG(delivery_fee)
--        AS DECIMAL(18,2)
--    ) AS Delivery_Fee_Per_Order,

--    CAST(
--        AVG(net_revenue)
--        AS DECIMAL(18,2)
--    ) AS Revenue_Per_Order,

--    CAST(
--        AVG(variable_contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Variable_CM_Per_Order,

--    CAST(
--        AVG(allocated_night_store_cost)
--        AS DECIMAL(18,2)
--    ) AS Allocated_Fixed_Cost_Per_Order,

--    CAST(
--        AVG(contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        SUM(contribution_margin)
--        AS DECIMAL(20,2)
--    ) AS Total_Allocated_CM,

--    CAST(
--        AVG(refund_adjusted_contribution_margin)
--        AS DECIMAL(18,2)
--    ) AS Refund_Adjusted_CM_Per_Order

--FROM analytics.vw_order_economics

--WHERE is_night = 1

--GROUP BY experiment_group

--ORDER BY experiment_group;



-- ============================================================================
-- STEP 25: EXPERIMENT ECONOMICS PER ASSIGNED USER
-- ============================================================================

--WITH User_Contribution AS
--(
--    SELECT
--        customer_id,

--        COUNT_BIG(*) AS night_orders,

--        SUM(variable_contribution_margin)
--            AS variable_cm,

--        SUM(contribution_margin)
--            AS allocated_cm,

--        SUM(refund_adjusted_variable_cm)
--            AS refund_adjusted_variable_cm

--    FROM analytics.vw_order_economics

--    WHERE is_night = 1

--    GROUP BY customer_id
--),

--Assigned_Population AS
--(
--    SELECT
--        e.customer_id,

--        e.experiment_group,

--        e.is_treatment,

--        COALESCE(u.night_orders, 0)
--            AS night_orders,

--        COALESCE(u.variable_cm, 0)
--            AS variable_cm,

--        COALESCE(u.allocated_cm, 0)
--            AS allocated_cm,

--        COALESCE(u.refund_adjusted_variable_cm, 0)
--            AS refund_adjusted_variable_cm

--    FROM core.experiment_assignment AS e

--    LEFT JOIN User_Contribution AS u

--        ON e.customer_id = u.customer_id
--)

--SELECT
--    experiment_group,

--    COUNT_BIG(*) AS Assigned_Users,

--    SUM(night_orders) AS Night_Orders,

--    CAST(
--        AVG(
--            CAST(night_orders AS DECIMAL(18,8))
--        )
--        AS DECIMAL(18,6)
--    ) AS Orders_Per_Assigned_User,

--    CAST(
--        AVG(
--            CAST(variable_cm AS DECIMAL(24,8))
--        )
--        AS DECIMAL(18,4)
--    ) AS Variable_CM_Per_Assigned_User,

--    CAST(
--        AVG(
--            CAST(allocated_cm AS DECIMAL(24,8))
--        )
--        AS DECIMAL(18,4)
--    ) AS Allocated_CM_Per_Assigned_User,

--    CAST(
--        AVG(
--            CAST(
--                refund_adjusted_variable_cm
--                AS DECIMAL(24,8)
--            )
--        )
--        AS DECIMAL(18,4)
--    ) AS Refund_Adjusted_Variable_CM_Per_User

--FROM Assigned_Population

--GROUP BY experiment_group

--ORDER BY experiment_group;



-- ============================================================================
-- STEP 26: REFUND ACCOUNTING SENSITIVITY
-- ============================================================================

--SELECT
--    time_segment,

--    delivered_orders,

--    CAST(
--        total_refund AS DECIMAL(20,2)
--    ) AS Total_Refund,

--    CAST(
--        total_contribution_margin
--        AS DECIMAL(20,2)
--    ) AS Official_Total_CM,

--    CAST(
--        contribution_margin_per_order
--        AS DECIMAL(18,2)
--    ) AS Official_CM_Per_Order,

--    CAST(
--        total_refund_adjusted_cm
--        AS DECIMAL(20,2)
--    ) AS Refund_Adjusted_Total_CM,

--    CAST(
--        refund_adjusted_cm_per_order
--        AS DECIMAL(18,2)
--    ) AS Refund_Adjusted_CM_Per_Order,

--    CAST(
--        contribution_margin_per_order
--        - refund_adjusted_cm_per_order

--        AS DECIMAL(18,2)
--    ) AS Refund_Sensitivity_Per_Order,

--    CASE
--        WHEN total_contribution_margin < 0
--         AND total_refund_adjusted_cm < 0

--            THEN 'Loss Under Both Scenarios'

--        WHEN total_contribution_margin > 0
--         AND total_refund_adjusted_cm > 0

--            THEN 'Profit Under Both Scenarios'

--        ELSE 'Sensitive to Refund Treatment'

--    END AS Conclusion_Stability

--FROM analytics.vw_unit_economics_summary

--ORDER BY is_night DESC;



-- ============================================================================
-- STEP 27: DEMAND GROWTH SENSITIVITY ANALYSIS
-- ============================================================================

--WITH Current_Economics AS
--(
--    SELECT
--        delivered_orders,

--        total_variable_cm,

--        total_fixed_store_cost,

--        total_contribution_margin

--    FROM analytics.vw_unit_economics_summary

--    WHERE is_night = 1
--),

--Growth_Scenarios AS
--(
--    SELECT
--        growth_rate

--    FROM
--    (
--        VALUES
--            (-0.10),
--            (0.00),
--            (0.10),
--            (0.20),
--            (0.30),
--            (0.40),
--            (0.45),
--            (0.50),
--            (0.60),
--            (0.75),
--            (1.00)

--    ) AS Scenario(growth_rate)
--),

--Projected_Economics AS
--(
--    SELECT
--        g.growth_rate,

--        c.delivered_orders
--            AS current_orders,

--        ROUND(
--            c.delivered_orders * (1 + g.growth_rate),
--            0
--        ) AS projected_orders,

--        CAST(
--            c.total_variable_cm
--            / NULLIF(c.delivered_orders, 0)

--            AS DECIMAL(18,8)
--        ) AS variable_cm_per_order,

--        c.total_fixed_store_cost,

--        c.total_contribution_margin

--    FROM Current_Economics AS c

--    CROSS JOIN Growth_Scenarios AS g
--)

--SELECT
--    CAST(
--        growth_rate * 100
--        AS DECIMAL(10,2)
--    ) AS Demand_Growth_Percentage,

--    current_orders,

--    CAST(projected_orders AS INT)
--        AS Projected_Orders,

--    CAST(
--        projected_orders
--        * variable_cm_per_order

--        AS DECIMAL(20,2)
--    ) AS Projected_Variable_CM,

--    CAST(
--        total_fixed_store_cost
--        AS DECIMAL(20,2)
--    ) AS Fixed_Cost,

--    CAST(
--        projected_orders
--        * variable_cm_per_order
--        - total_fixed_store_cost

--        AS DECIMAL(20,2)
--    ) AS Projected_Total_CM,

--    CAST(
--        (
--            projected_orders
--            * variable_cm_per_order
--            - total_fixed_store_cost
--        )
--        / NULLIF(projected_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Projected_CM_Per_Order,

--    CASE
--        WHEN projected_orders
--             * variable_cm_per_order
--             > total_fixed_store_cost

--            THEN 'Profitable'

--        ELSE 'Loss Making'

--    END AS Projected_Status

--FROM Projected_Economics

--ORDER BY growth_rate;



-- ============================================================================
-- STEP 28: ALTERNATIVE BREAK EVEN LEVERS
-- ============================================================================

--SELECT
--    s.delivered_orders,

--    CAST(
--        s.contribution_margin_per_order
--        AS DECIMAL(18,2)
--    ) AS Current_CM_Per_Order,

--    CAST(
--        -s.total_contribution_margin
--        AS DECIMAL(20,2)
--    ) AS Current_Contribution_Shortfall,

--    CAST(
--        -s.total_contribution_margin
--        / NULLIF(s.delivered_orders, 0)

--        AS DECIMAL(18,2)
--    ) AS Additional_Revenue_Per_Order_Required,

--    CAST(
--        (
--            -s.total_contribution_margin
--            / NULLIF(s.delivered_orders, 0)
--        )
--        / NULLIF(p.goods_margin_rate, 0)

--        AS DECIMAL(18,2)
--    ) AS Additional_Discounted_Basket_Required,

--    CAST(
--        100.0 *
--        (
--            -s.total_contribution_margin
--            / NULLIF(s.total_fixed_store_cost, 0)
--        )

--        AS DECIMAL(12,2)
--    ) AS Required_Fixed_Cost_Reduction_Percentage,

--    CAST(
--        s.total_variable_cm
--        /
--        NULLIF(
--            (
--                SELECT COUNT_BIG(*)

--                FROM analytics.vw_store_night_cost
--            ),
--            0
--        )

--        AS DECIMAL(18,2)
--    ) AS Maximum_Affordable_Store_Night_Cost

--FROM analytics.vw_unit_economics_summary AS s

--CROSS JOIN analytics.vw_cost_parameters AS p

--WHERE s.is_night = 1;



-- ============================================================================
-- STEP 29: CROSS LEVEL CONTRIBUTION MARGIN RECONCILIATION
-- ============================================================================

--WITH Financial_Layers AS
--(
--    SELECT
--        'Order Level with Empty-Night Adjustment'
--            AS Financial_Layer,

--        COUNT_BIG(*) AS Night_Orders,

--        CAST(
--            SUM(contribution_margin)

--            AS DECIMAL(24,8)
--        )
--        -
--        CAST(
--            (
--                SELECT SUM(unallocated_fixed_cost)

--                FROM analytics.vw_store_night_cost
--            )

--            AS DECIMAL(24,8)
--        ) AS Total_CM

--    FROM analytics.vw_order_economics

--    WHERE is_night = 1

--    UNION ALL

--    SELECT
--        'Store Night Level',

--        SUM(night_orders),

--        SUM(total_contribution_margin)

--    FROM analytics.vw_store_night_economics

--    UNION ALL

--    SELECT
--        'Store Level',

--        SUM(total_night_orders),

--        SUM(total_contribution_margin)

--    FROM analytics.vw_store_night_profitability

--    UNION ALL

--    SELECT
--        'City Level',

--        SUM(night_orders),

--        SUM(total_contribution_margin)

--    FROM analytics.vw_city_night_profitability

--    UNION ALL

--    SELECT
--        'Network Level',

--        delivered_orders,

--        total_contribution_margin

--    FROM analytics.vw_unit_economics_summary

--    WHERE is_night = 1
--),

--Reference_Value AS
--(
--    SELECT
--        CAST(
--            total_contribution_margin
--            AS DECIMAL(24,8)
--        ) AS Reference_CM

--    FROM analytics.vw_unit_economics_summary

--    WHERE is_night = 1
--)

--SELECT
--    f.Financial_Layer,

--    f.Night_Orders,

--    CAST(
--        f.Total_CM AS DECIMAL(20,2)
--    ) AS Total_Contribution_Margin,

--    CAST(
--        f.Total_CM
--        / NULLIF(f.Night_Orders, 0)

--        AS DECIMAL(18,2)
--    ) AS CM_Per_Order,

--    CAST(
--        CAST(f.Total_CM AS DECIMAL(24,8))
--        - r.Reference_CM

--        AS DECIMAL(18,4)
--    ) AS Financial_Difference,

--    CASE
--        WHEN f.Night_Orders = 29343

--         AND ABS(
--                CAST(f.Total_CM AS DECIMAL(24,8))
--                - r.Reference_CM
--             ) < 0.01

--         AND ABS(
--                r.Reference_CM
--                + 631513.4296
--             ) < 0.01

--            THEN 'PASS'

--        ELSE 'FAIL'

--    END AS Validation_Status

--FROM Financial_Layers AS f

--CROSS JOIN Reference_Value AS r

--ORDER BY f.Financial_Layer;



-- ============================================================================
-- STEP 30: UNIT ECONOMICS FINAL CHECKPOINT
-- ============================================================================

--SELECT

--    DB_NAME() AS Database_Name,

--    (
--        SELECT COUNT(*)
--        FROM sys.views

--        WHERE schema_id = SCHEMA_ID('analytics')

--    ) AS Analytical_Views,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_order_economics

--    ) AS Post_Launch_Delivered_Orders,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_store_night_economics

--    ) AS Eligible_Store_Nights,

--    (
--        SELECT SUM(night_orders)
--        FROM analytics.vw_store_night_economics

--    ) AS Night_Orders,

--    (
--        SELECT SUM(fixed_cost_per_store_night)
--        FROM analytics.vw_store_night_economics

--    ) AS Total_Night_Store_Cost,

--    (
--        SELECT CAST(
--            total_contribution_margin AS DECIMAL(20,2)
--        )

--        FROM analytics.vw_unit_economics_summary

--        WHERE is_night = 1

--    ) AS Night_Total_CM,

--    (
--        SELECT CAST(
--            contribution_margin_per_order
--            AS DECIMAL(18,2)
--        )

--        FROM analytics.vw_unit_economics_summary

--        WHERE is_night = 1

--    ) AS Night_CM_Per_Order,

--    (
--        SELECT CAST(
--            contribution_margin_per_order
--            AS DECIMAL(18,2)
--        )

--        FROM analytics.vw_unit_economics_summary

--        WHERE is_night = 0

--    ) AS Day_CM_Per_Order,

--    (
--        SELECT TOP (1)
--            city

--        FROM analytics.vw_city_night_profitability

--        ORDER BY cm_per_order ASC

--    ) AS Worst_City_Per_Order,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_store_night_profitability

--        WHERE total_contribution_margin > 0

--    ) AS Profitable_Night_Stores,

--    (
--        SELECT COUNT_BIG(*)
--        FROM analytics.vw_store_night_profitability

--        WHERE total_contribution_margin < 0

--    ) AS Loss_Making_Night_Stores;



