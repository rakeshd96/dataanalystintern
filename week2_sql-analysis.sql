USE week2_sales;

-- 0. Quick check: Verify all 200 rows imported
SELECT COUNT(*) AS total_rows FROM sales_data;

-- 1. Top 10 Customers by Total Spending (SUM, COUNT, GROUP BY, ORDER BY)
SELECT 
    customer_name,
    COUNT(order_id) AS total_orders,
    SUM(quantity) AS total_items_bought,
    SUM(total_price) AS total_spent
FROM sales_data
GROUP BY customer_name
ORDER BY total_spent DESC
LIMIT 10;

-- 2. Overall Average Order Value (AVG)
SELECT 
    COUNT(order_id) AS total_orders,
    SUM(total_price) AS total_revenue,
    ROUND(AVG(total_price), 2) AS overall_avg_order_value
FROM sales_data;

-- 3. Top 10 Customers by Average Order Value (AVG, GROUP BY, ORDER BY)
SELECT 
    customer_name,
    COUNT(order_id) AS order_count,
    ROUND(AVG(total_price), 2) AS avg_order_value
FROM sales_data
GROUP BY customer_name
ORDER BY avg_order_value DESC
LIMIT 10;

-- 4. Revenue & Average Order Value by Category and Region (WHERE, GROUP BY)
SELECT 
    category,
    region,
    COUNT(order_id) AS total_orders,
    SUM(total_price) AS total_revenue,
    ROUND(AVG(total_price), 2) AS avg_order_value
FROM sales_data
WHERE quantity > 0
GROUP BY category, region
ORDER BY total_revenue DESC;

-- 5. Customer Spending Tiers (Subquery + CASE Statement)
SELECT 
    customer_name,
    total_orders,
    total_spent,
    CASE 
        WHEN total_spent >= 25000 THEN 'High Value'
        WHEN total_spent >= 10000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM (
    SELECT 
        customer_name,
        COUNT(order_id) AS total_orders,
        SUM(total_price) AS total_spent
    FROM sales_data
    GROUP BY customer_name
) AS customer_summary
ORDER BY total_spent DESC;

-- 6. High-Value Orders Above Average Order Value (Subquery + WHERE)
SELECT 
    order_id,
    customer_name,
    category,
    product_name,
    total_price
FROM sales_data
WHERE total_price > (SELECT AVG(total_price) FROM sales_data)
ORDER BY total_price DESC;

-- 7. Comparing Orders in the Same Sub-Category Across Different Regions (SELF JOIN)
SELECT 
    a.sub_category,
    a.customer_name AS lower_spender,
    a.region AS region_1,
    a.total_price AS spend_1,
    b.customer_name AS higher_spender,
    b.region AS region_2,
    b.total_price AS spend_2
FROM sales_data a
JOIN sales_data b 
    ON a.sub_category = b.sub_category 
    AND a.region <> b.region
    AND a.total_price < b.total_price
ORDER BY a.sub_category, b.total_price DESC
LIMIT 15;
