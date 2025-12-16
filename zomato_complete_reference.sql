-- =====================================================
-- ZOMATO SQL PROJECT - COMPLETE REFERENCE
-- =====================================================
-- Database: PostgreSQL/MySQL Compatible
-- Purpose: Interview Preparation & Portfolio Project
-- Last Updated: December 2025
-- =====================================================

-- =====================================================
-- SECTION 1: DATABASE SETUP
-- =====================================================

-- Create Database
CREATE DATABASE zomato_db;

-- Drop All Tables (Reset)
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS riders;
DROP TABLE IF EXISTS restaurants;
DROP TABLE IF EXISTS customers;

-- =====================================================
-- SECTION 2: TABLE CREATION
-- =====================================================

-- Create Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(25) NOT NULL,
    registration_date DATE
);

-- Create Restaurants Table
CREATE TABLE restaurants (
    restaurant_id INT PRIMARY KEY,
    restaurant_name VARCHAR(55) NOT NULL,
    city VARCHAR(25),
    opening_hours VARCHAR(55)
);

-- Create Orders Table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_item VARCHAR(55),
    order_date DATE,
    order_time TIME,
    order_status VARCHAR(25),
    total_amount FLOAT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

-- Create Riders Table
CREATE TABLE riders (
    rider_id INT PRIMARY KEY,
    rider_name VARCHAR(55) NOT NULL,
    signup_date DATE
);

-- Create Deliveries Table
CREATE TABLE deliveries (
    delivery_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    delivery_status VARCHAR(35),
    delivery_time TIME,
    rider_id INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (rider_id) REFERENCES riders(rider_id)
);

-- =====================================================
-- SECTION 3: ESSENTIAL SQL PATTERNS
-- =====================================================

-- Pattern 1: Multi-Table Join with Aggregation
SELECT 
    table1.column,
    COUNT(table2.id) as count,
    SUM(table2.amount) as total
FROM table1
INNER JOIN table2 ON table1.id = table2.table1_id
GROUP BY table1.column
ORDER BY total DESC;

-- Pattern 2: Window Function Ranking
SELECT 
    column1,
    column2,
    RANK() OVER (PARTITION BY partition_col ORDER BY order_col DESC) as rank
FROM table_name
WHERE rank <= 5;

-- Pattern 3: Time-Based Filtering
-- Recent X days
SELECT * FROM orders
WHERE order_date >= CURRENT_DATE - INTERVAL '30 days';

-- Last year
SELECT * FROM orders
WHERE order_date >= CURRENT_DATE - INTERVAL '1 year';

-- Current month
SELECT * FROM orders
WHERE EXTRACT(MONTH FROM order_date) = EXTRACT(MONTH FROM CURRENT_DATE);

-- Pattern 4: CTE for Complex Logic
WITH temp_table AS (
    SELECT column1, COUNT(*) as cnt
    FROM source_table
    GROUP BY column1
)
SELECT * FROM temp_table
WHERE cnt > 10;

-- Pattern 5: Date/Time Calculations
-- Time difference in minutes
SELECT 
    order_id,
    EXTRACT(EPOCH FROM (delivery_time - order_time)) / 60 as minutes
FROM orders o
JOIN deliveries d ON o.order_id = d.order_id;

-- Time difference in hours
SELECT 
    order_id,
    EXTRACT(EPOCH FROM (delivery_time - order_time)) / 3600 as hours
FROM orders o
JOIN deliveries d ON o.order_id = d.order_id;

-- Extract specific time components
SELECT 
    EXTRACT(HOUR FROM order_time) as hour,
    EXTRACT(MONTH FROM order_date) as month,
    EXTRACT(YEAR FROM order_date) as year
FROM orders;

-- Pattern 6: CASE for Categorization
SELECT 
    order_id,
    total_amount,
    CASE 
        WHEN total_amount < 100 THEN 'Low'
        WHEN total_amount BETWEEN 100 AND 500 THEN 'Medium'
        WHEN total_amount > 500 THEN 'High'
        ELSE 'Unknown'
    END as order_category
FROM orders;

-- Pattern 7: NULL Handling
-- Check for NULL
SELECT * FROM orders WHERE order_item IS NULL;
SELECT * FROM orders WHERE order_item IS NOT NULL;

-- Replace NULL with default value
SELECT 
    order_id,
    COALESCE(order_item, 'Unknown') as order_item
FROM orders;

-- Count non-NULL values
SELECT COUNT(order_item) as non_null_items
FROM orders;

-- =====================================================
-- SECTION 4: COMMON INTERVIEW PATTERNS
-- =====================================================

-- Pattern A: Top-N Analysis (Method 1 - Simple)
SELECT 
    order_item,
    COUNT(*) as order_count
FROM orders
GROUP BY order_item
ORDER BY order_count DESC
LIMIT 5;

-- Pattern A: Top-N Analysis (Method 2 - Window Function)
WITH ranked AS (
    SELECT 
        order_item,
        COUNT(*) as order_count,
        ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC) as rn
    FROM orders
    GROUP BY order_item
)
SELECT order_item, order_count
FROM ranked 
WHERE rn <= 5;

-- Pattern B: Comparison Between Groups
SELECT 
    city,
    delivered_revenue,
    cancelled_revenue,
    delivered_revenue - cancelled_revenue as revenue_difference
FROM (
    SELECT 
        r.city,
        SUM(CASE WHEN o.order_status = 'Delivered' THEN o.total_amount ELSE 0 END) as delivered_revenue,
        SUM(CASE WHEN o.order_status = 'Cancelled' THEN o.total_amount ELSE 0 END) as cancelled_revenue
    FROM orders o
    JOIN restaurants r ON o.restaurant_id = r.restaurant_id
    GROUP BY r.city
) subquery;

-- Pattern C: Month-over-Month Analysis
WITH monthly_data AS (
    SELECT 
        DATE_TRUNC('month', order_date) as month,
        SUM(total_amount) as total_revenue,
        LAG(SUM(total_amount)) OVER (ORDER BY DATE_TRUNC('month', order_date)) as prev_month_revenue
    FROM orders
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT 
    month,
    total_revenue,
    prev_month_revenue,
    ROUND(((total_revenue - prev_month_revenue) / prev_month_revenue * 100), 2) as growth_percent
FROM monthly_data
WHERE prev_month_revenue IS NOT NULL;

-- Pattern D: Finding Outliers (Statistical Approach)
SELECT * 
FROM orders
WHERE total_amount > (SELECT AVG(total_amount) + 2 * STDDEV(total_amount) FROM orders)
   OR total_amount < (SELECT AVG(total_amount) - 2 * STDDEV(total_amount) FROM orders);

-- Pattern E: Percentile Ranking
SELECT 
    restaurant_id,
    total_amount,
    NTILE(4) OVER (ORDER BY total_amount) as quartile,
    PERCENT_RANK() OVER (ORDER BY total_amount) as percentile
FROM orders;

-- =====================================================
-- SECTION 5: DATA VALIDATION QUERIES
-- =====================================================

-- Verify data loaded correctly
SELECT 'Customers' as table_name, COUNT(*) as record_count FROM customers
UNION ALL
SELECT 'Restaurants', COUNT(*) FROM restaurants
UNION ALL
SELECT 'Orders', COUNT(*) FROM orders
UNION ALL
SELECT 'Riders', COUNT(*) FROM riders
UNION ALL
SELECT 'Deliveries', COUNT(*) FROM deliveries;

-- Check for NULL values in critical columns
SELECT 
    'Orders - order_item' as check_name,
    COUNT(*) as null_count
FROM orders 
WHERE order_item IS NULL
UNION ALL
SELECT 
    'Deliveries - rider_id',
    COUNT(*)
FROM deliveries 
WHERE rider_id IS NULL
UNION ALL
SELECT 
    'Orders - total_amount',
    COUNT(*)
FROM orders 
WHERE total_amount IS NULL;

-- Check for data integrity
SELECT 
    'Orders without customers' as issue,
    COUNT(*) as count
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 
    'Orders without restaurants',
    COUNT(*)
FROM orders o
LEFT JOIN restaurants r ON o.restaurant_id = r.restaurant_id
WHERE r.restaurant_id IS NULL
UNION ALL
SELECT 
    'Deliveries without orders',
    COUNT(*)
FROM deliveries d
LEFT JOIN orders o ON d.order_id = o.order_id
WHERE o.order_id IS NULL;

-- =====================================================
-- SECTION 6: CUSTOMER ANALYSIS QUERIES
-- =====================================================

-- Query 1: Top 5 dishes ordered by a specific customer
SELECT 
    o.order_item,
    COUNT(*) as order_count
FROM orders o
WHERE o.customer_id = 1  -- Replace with specific customer_id
GROUP BY o.order_item
ORDER BY order_count DESC
LIMIT 5;

-- Query 2: Customer Lifetime Value Ranking
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) as total_orders,
    SUM(o.total_amount) as lifetime_value,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    RANK() OVER (ORDER BY SUM(o.total_amount) DESC) as value_rank
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY lifetime_value DESC;

-- Query 3: New vs Repeat Customers
WITH customer_orders AS (
    SELECT 
        customer_id,
        COUNT(*) as order_count
    FROM orders
    GROUP BY customer_id
)
SELECT 
    CASE 
        WHEN order_count = 1 THEN 'New Customer'
        ELSE 'Repeat Customer'
    END as customer_type,
    COUNT(*) as customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM customer_orders
GROUP BY 
    CASE 
        WHEN order_count = 1 THEN 'New Customer'
        ELSE 'Repeat Customer'
    END;

-- Query 4: Customer Churn Analysis (Customers with no orders in last 90 days)
SELECT 
    c.customer_id,
    c.customer_name,
    MAX(o.order_date) as last_order_date,
    CURRENT_DATE - MAX(o.order_date) as days_since_last_order
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING MAX(o.order_date) < CURRENT_DATE - INTERVAL '90 days'
   OR MAX(o.order_date) IS NULL
ORDER BY days_since_last_order DESC;

-- Query 5: Geographic Distribution of Customers
SELECT 
    r.city,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    COUNT(o.order_id) as total_orders,
    ROUND(AVG(o.total_amount), 2) as avg_order_value
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
GROUP BY r.city
ORDER BY unique_customers DESC;

-- =====================================================
-- SECTION 7: ORDER ANALYSIS QUERIES
-- =====================================================

-- Query 6: Peak Order Time Slots (by 2-hour intervals)
SELECT 
    CASE 
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 0 AND 1 THEN '00:00-02:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 2 AND 3 THEN '02:00-04:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 4 AND 5 THEN '04:00-06:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 6 AND 7 THEN '06:00-08:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 8 AND 9 THEN '08:00-10:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 10 AND 11 THEN '10:00-12:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 12 AND 13 THEN '12:00-14:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 14 AND 15 THEN '14:00-16:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 16 AND 17 THEN '16:00-18:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 18 AND 19 THEN '18:00-20:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 20 AND 21 THEN '20:00-22:00'
        ELSE '22:00-00:00'
    END as time_slot,
    COUNT(*) as order_count,
    ROUND(SUM(total_amount), 2) as total_revenue
FROM orders
GROUP BY time_slot
ORDER BY order_count DESC;

-- Query 7: Average Order Value by City
SELECT 
    r.city,
    COUNT(o.order_id) as total_orders,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(SUM(o.total_amount), 2) as total_revenue,
    MIN(o.total_amount) as min_order,
    MAX(o.total_amount) as max_order
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
GROUP BY r.city
ORDER BY avg_order_value DESC;

-- Query 8: Order Status Distribution
SELECT 
    order_status,
    COUNT(*) as order_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage,
    ROUND(SUM(total_amount), 2) as total_revenue
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- Query 9: Revenue Trends (Monthly)
SELECT 
    DATE_TRUNC('month', order_date) as month,
    COUNT(order_id) as total_orders,
    ROUND(SUM(total_amount), 2) as monthly_revenue,
    ROUND(AVG(total_amount), 2) as avg_order_value
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;

-- Query 10: Dish Popularity Ranking
SELECT 
    order_item,
    COUNT(*) as times_ordered,
    ROUND(SUM(total_amount), 2) as total_revenue,
    ROUND(AVG(total_amount), 2) as avg_price,
    RANK() OVER (ORDER BY COUNT(*) DESC) as popularity_rank
FROM orders
WHERE order_status = 'Delivered'
GROUP BY order_item
ORDER BY times_ordered DESC
LIMIT 20;

-- =====================================================
-- SECTION 8: RESTAURANT ANALYSIS QUERIES
-- =====================================================

-- Query 11: Restaurant Revenue Ranking by City
WITH restaurant_revenue AS (
    SELECT 
        r.restaurant_id,
        r.restaurant_name,
        r.city,
        COUNT(o.order_id) as total_orders,
        ROUND(SUM(o.total_amount), 2) as total_revenue,
        RANK() OVER (PARTITION BY r.city ORDER BY SUM(o.total_amount) DESC) as city_rank
    FROM restaurants r
    LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
    WHERE o.order_status = 'Delivered' OR o.order_status IS NULL
    GROUP BY r.restaurant_id, r.restaurant_name, r.city
)
SELECT *
FROM restaurant_revenue
WHERE city_rank <= 5
ORDER BY city, city_rank;

-- Query 12: Undelivered/Cancelled Orders by Restaurant
SELECT 
    r.restaurant_id,
    r.restaurant_name,
    r.city,
    COUNT(CASE WHEN o.order_status = 'Cancelled' THEN 1 END) as cancelled_orders,
    COUNT(CASE WHEN o.order_status = 'Pending' THEN 1 END) as pending_orders,
    COUNT(o.order_id) as total_orders,
    ROUND(COUNT(CASE WHEN o.order_status = 'Cancelled' THEN 1 END) * 100.0 / 
          NULLIF(COUNT(o.order_id), 0), 2) as cancellation_rate
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name, r.city
HAVING COUNT(CASE WHEN o.order_status = 'Cancelled' THEN 1 END) > 0
ORDER BY cancellation_rate DESC;

-- Query 13: Restaurant Performance Metrics
SELECT 
    r.restaurant_id,
    r.restaurant_name,
    r.city,
    COUNT(o.order_id) as total_orders,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    ROUND(SUM(o.total_amount), 2) as total_revenue,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(COUNT(CASE WHEN o.order_status = 'Delivered' THEN 1 END) * 100.0 / 
          NULLIF(COUNT(o.order_id), 0), 2) as delivery_success_rate
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name, r.city
ORDER BY total_revenue DESC;

-- Query 14: Restaurant Opening Hours Impact
SELECT 
    r.opening_hours,
    COUNT(DISTINCT r.restaurant_id) as restaurant_count,
    COUNT(o.order_id) as total_orders,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(SUM(o.total_amount), 2) as total_revenue
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
WHERE r.opening_hours IS NOT NULL
GROUP BY r.opening_hours
ORDER BY total_orders DESC;

-- Query 15: Top Restaurants by Customer Count
SELECT 
    r.restaurant_id,
    r.restaurant_name,
    r.city,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    COUNT(o.order_id) as total_orders,
    ROUND(COUNT(o.order_id) * 1.0 / NULLIF(COUNT(DISTINCT o.customer_id), 0), 2) as orders_per_customer
FROM restaurants r
JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name, r.city
ORDER BY unique_customers DESC
LIMIT 10;

-- =====================================================
-- SECTION 9: DELIVERY ANALYSIS QUERIES
-- =====================================================

-- Query 16: Average Delivery Time by Rider
SELECT 
    ri.rider_id,
    ri.rider_name,
    COUNT(d.delivery_id) as total_deliveries,
    ROUND(AVG(EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60), 2) as avg_delivery_minutes,
    MIN(EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60) as fastest_delivery_minutes,
    MAX(EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60) as slowest_delivery_minutes
FROM riders ri
JOIN deliveries d ON ri.rider_id = d.rider_id
JOIN orders o ON d.order_id = o.order_id
WHERE d.delivery_status = 'Delivered'
  AND d.delivery_time IS NOT NULL
  AND o.order_time IS NOT NULL
GROUP BY ri.rider_id, ri.rider_name
ORDER BY avg_delivery_minutes ASC;

-- Query 17: Delivery Success Rate
SELECT 
    delivery_status,
    COUNT(*) as delivery_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM deliveries
GROUP BY delivery_status
ORDER BY delivery_count DESC;

-- Query 18: On-Time Delivery Percentage (assuming 30 min threshold)
WITH delivery_times AS (
    SELECT 
        d.delivery_id,
        EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60 as delivery_minutes,
        CASE 
            WHEN EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60 <= 30 THEN 'On-Time'
            ELSE 'Delayed'
        END as delivery_performance
    FROM deliveries d
    JOIN orders o ON d.order_id = o.order_id
    WHERE d.delivery_status = 'Delivered'
      AND d.delivery_time IS NOT NULL
      AND o.order_time IS NOT NULL
)
SELECT 
    delivery_performance,
    COUNT(*) as delivery_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage,
    ROUND(AVG(delivery_minutes), 2) as avg_minutes
FROM delivery_times
GROUP BY delivery_performance;

-- Query 19: Delivery Time vs Order Amount Correlation
SELECT 
    CASE 
        WHEN o.total_amount < 100 THEN 'Low (<100)'
        WHEN o.total_amount BETWEEN 100 AND 300 THEN 'Medium (100-300)'
        WHEN o.total_amount BETWEEN 300 AND 500 THEN 'High (300-500)'
        ELSE 'Very High (>500)'
    END as order_value_category,
    COUNT(d.delivery_id) as delivery_count,
    ROUND(AVG(EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60), 2) as avg_delivery_minutes
FROM deliveries d
JOIN orders o ON d.order_id = o.order_id
WHERE d.delivery_status = 'Delivered'
  AND d.delivery_time IS NOT NULL
  AND o.order_time IS NOT NULL
GROUP BY order_value_category
ORDER BY 
    CASE order_value_category
        WHEN 'Low (<100)' THEN 1
        WHEN 'Medium (100-300)' THEN 2
        WHEN 'High (300-500)' THEN 3
        ELSE 4
    END;

-- Query 20: Rider Efficiency Scoring
WITH rider_metrics AS (
    SELECT 
        ri.rider_id,
        ri.rider_name,
        COUNT(d.delivery_id) as total_deliveries,
        COUNT(CASE WHEN d.delivery_status = 'Delivered' THEN 1 END) as successful_deliveries,
        ROUND(AVG(EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60), 2) as avg_delivery_time,
        COUNT(CASE WHEN EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60 <= 30 THEN 1 END) as ontime_deliveries
    FROM riders ri
    JOIN deliveries d ON ri.rider_id = d.rider_id
    JOIN orders o ON d.order_id = o.order_id
    WHERE d.delivery_time IS NOT NULL AND o.order_time IS NOT NULL
    GROUP BY ri.rider_id, ri.rider_name
)
SELECT 
    rider_id,
    rider_name,
    total_deliveries,
    successful_deliveries,
    avg_delivery_time,
    ontime_deliveries,
    ROUND(successful_deliveries * 100.0 / NULLIF(total_deliveries, 0), 2) as success_rate,
    ROUND(ontime_deliveries * 100.0 / NULLIF(successful_deliveries, 0), 2) as ontime_rate,
    ROUND((successful_deliveries * 100.0 / NULLIF(total_deliveries, 0) + 
           ontime_deliveries * 100.0 / NULLIF(successful_deliveries, 0)) / 2, 2) as efficiency_score
FROM rider_metrics
ORDER BY efficiency_score DESC;

-- =====================================================
-- SECTION 10: OPERATIONAL ANALYSIS QUERIES
-- =====================================================

-- Query 21: Year-over-Year Cancellation Trends
SELECT 
    EXTRACT(YEAR FROM order_date) as year,
    COUNT(CASE WHEN order_status = 'Cancelled' THEN 1 END) as cancelled_orders,
    COUNT(*) as total_orders,
    ROUND(COUNT(CASE WHEN order_status = 'Cancelled' THEN 1 END) * 100.0 / 
          NULLIF(COUNT(*), 0), 2) as cancellation_rate
FROM orders
GROUP BY EXTRACT(YEAR FROM order_date)
ORDER BY year;

-- Query 22: Peak Delivery Hours
SELECT 
    EXTRACT(HOUR FROM d.delivery_time) as delivery_hour,
    COUNT(d.delivery_id) as delivery_count,
    ROUND(AVG(EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60), 2) as avg_delivery_minutes
FROM deliveries d
JOIN orders o ON d.order_id = o.order_id
WHERE d.delivery_time IS NOT NULL
  AND d.delivery_status = 'Delivered'
GROUP BY EXTRACT(HOUR FROM d.delivery_time)
ORDER BY delivery_count DESC;

-- Query 23: Geographic Performance Comparison
SELECT 
    r.city,
    COUNT(o.order_id) as total_orders,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    COUNT(DISTINCT r.restaurant_id) as restaurant_count,
    ROUND(SUM(o.total_amount), 2) as total_revenue,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    COUNT(CASE WHEN o.order_status = 'Delivered' THEN 1 END) as delivered_orders,
    ROUND(COUNT(CASE WHEN o.order_status = 'Delivered' THEN 1 END) * 100.0 / 
          NULLIF(COUNT(o.order_id), 0), 2) as delivery_success_rate
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.city
ORDER BY total_revenue DESC;

-- Query 24: Month-over-Month Growth Rates
WITH monthly_metrics AS (
    SELECT 
        DATE_TRUNC('month', order_date) as month,
        COUNT(order_id) as total_orders,
        COUNT(DISTINCT customer_id) as unique_customers,
        ROUND(SUM(total_amount), 2) as total_revenue,
        LAG(COUNT(order_id)) OVER (ORDER BY DATE_TRUNC('month', order_date)) as prev_month_orders,
        LAG(ROUND(SUM(total_amount), 2)) OVER (ORDER BY DATE_TRUNC('month', order_date)) as prev_month_revenue
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT 
    month,
    total_orders,
    unique_customers,
    total_revenue,
    prev_month_orders,
    prev_month_revenue,
    ROUND((total_orders - prev_month_orders) * 100.0 / NULLIF(prev_month_orders, 0), 2) as order_growth_pct,
    ROUND((total_revenue - prev_month_revenue) * 100.0 / NULLIF(prev_month_revenue, 0), 2) as revenue_growth_pct
FROM monthly_metrics
WHERE prev_month_orders IS NOT NULL
ORDER BY month;

-- Query 25: Overall Platform Metrics Dashboard
SELECT 
    'Total Customers' as metric,
    COUNT(DISTINCT customer_id)::VARCHAR as value
FROM customers
UNION ALL
SELECT 'Total Restaurants', COUNT(DISTINCT restaurant_id)::VARCHAR FROM restaurants
UNION ALL
SELECT 'Total Orders', COUNT(*)::VARCHAR FROM orders
UNION ALL
SELECT 'Total Deliveries', COUNT(*)::VARCHAR FROM deliveries
UNION ALL
SELECT 'Total Riders', COUNT(DISTINCT rider_id)::VARCHAR FROM riders
UNION ALL
SELECT 'Total Revenue', CONCAT('$', ROUND(SUM(total_amount), 2)::VARCHAR) FROM orders WHERE order_status = 'Delivered'
UNION ALL
SELECT 'Average Order Value', CONCAT('$', ROUND(AVG(total_amount), 2)::VARCHAR) FROM orders WHERE order_status = 'Delivered'
UNION ALL
SELECT 'Delivery Success Rate', CONCAT(ROUND(COUNT(CASE WHEN order_status = 'Delivered' THEN 1 END) * 100.0 / COUNT(*), 2)::VARCHAR, '%') FROM orders
UNION ALL
SELECT 'Active Cities', COUNT(DISTINCT city)::VARCHAR FROM restaurants
UNION ALL
SELECT 'Average Delivery Time (min)', ROUND(AVG(EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60), 2)::VARCHAR
FROM deliveries d 
JOIN orders o ON d.order_id = o.order_id 
WHERE d.delivery_status = 'Delivered' AND d.delivery_time IS NOT NULL AND o.order_time IS NOT NULL;

-- =====================================================
-- SECTION 11: ADVANCED ANALYTICAL QUERIES
-- =====================================================

-- Query 26: Customer Segmentation by RFM (Recency, Frequency, Monetary)
WITH rfm_metrics AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        MAX(o.order_date) as last_order_date,
        CURRENT_DATE - MAX(o.order_date) as recency_days,
        COUNT(o.order_id) as frequency,
        SUM(o.total_amount) as monetary_value
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
),
rfm_scores AS (
    SELECT 
        customer_id,
        customer_name,
        recency_days,
        frequency,
        monetary_value,
        NTILE(5) OVER (ORDER BY recency_days ASC) as recency_score,
        NTILE(5) OVER (ORDER BY frequency DESC) as frequency_score,
        NTILE(5) OVER (ORDER BY monetary_value DESC) as monetary_score
    FROM rfm_metrics
)
SELECT 
    customer_id,
    customer_name,
    recency_days,
    frequency,
    ROUND(monetary_value, 2) as monetary_value,
    recency_score,
    frequency_score,
    monetary_score,
    CASE 
        WHEN recency_score >= 4 AND frequency_score >= 4 THEN 'Champions'
        WHEN recency_score >= 3 AND frequency_score >= 3 THEN 'Loyal Customers'
        WHEN recency_score >= 4 AND frequency_score <= 2 THEN 'Promising'
        WHEN recency_score <= 2 AND frequency_score >= 3 THEN 'At Risk'
        WHEN recency_score <= 2 AND frequency_score <= 2 THEN 'Lost'
        ELSE 'Regular'
    END as customer_segment
FROM rfm_scores
ORDER BY monetary_value DESC;

-- Query 27: Cohort Analysis (Customer Retention by Registration Month)
WITH customer_cohorts AS (
    SELECT 
        c.customer_id,
        DATE_TRUNC('month', c.registration_date) as cohort_month,
        DATE_TRUNC('month', o.order_date) as order_month
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Delivered'
),
cohort_data AS (
    SELECT 
        cohort_month,
        order_month,
        COUNT(DISTINCT customer_id) as customer_count
    FROM customer_cohorts
    GROUP BY cohort_month, order_month
)
SELECT 
    cohort_month,
    order_month,
    customer_count,
    EXTRACT(MONTH FROM AGE(order_month, cohort_month)) as months_since_registration
FROM cohort_data
WHERE cohort_month IS NOT NULL AND order_month IS NOT NULL
ORDER BY cohort_month, order_month;

-- Query 28: Restaurant Performance Clustering
WITH restaurant_stats AS (
    SELECT 
        r.restaurant_id,
        r.restaurant_name,
        r.city,
        COUNT(o.order_id) as order_count,
        ROUND(SUM(o.total_amount), 2) as revenue,
        ROUND(AVG(o.total_amount), 2) as avg_order_value,
        COUNT(DISTINCT o.customer_id) as customer_count
    FROM restaurants r
    LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
    WHERE o.order_status = 'Delivered'
    GROUP BY r.restaurant_id, r.restaurant_name, r.city
)
SELECT 
    restaurant_id,
    restaurant_name,
    city,
    order_count,
    revenue,
    avg_order_value,
    customer_count,
    CASE 
        WHEN revenue > (SELECT AVG(revenue) + STDDEV(revenue) FROM restaurant_stats) THEN 'High Performer'
        WHEN revenue < (SELECT AVG(revenue) - STDDEV(revenue) FROM restaurant_stats) THEN 'Low Performer'
        ELSE 'Average Performer'
    END as performance_cluster
FROM restaurant_stats
ORDER BY revenue DESC;

-- Query 29: Delivery Efficiency by Time of Day
WITH delivery_performance AS (
    SELECT 
        CASE 
            WHEN EXTRACT(HOUR FROM o.order_time) BETWEEN 6 AND 11 THEN 'Morning (6-11)'
            WHEN EXTRACT(HOUR FROM o.order_time) BETWEEN 12 AND 16 THEN 'Afternoon (12-16)'
            WHEN EXTRACT(HOUR FROM o.order_time) BETWEEN 17 AND 21 THEN 'Evening (17-21)'
            ELSE 'Night (22-5)'
        END as time_period,
        EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60 as delivery_minutes,
        d.delivery_status
    FROM orders o
    JOIN deliveries d ON o.order_id = d.order_id
    WHERE d.delivery_time IS NOT NULL 
      AND o.order_time IS NOT NULL
      AND d.delivery_status = 'Delivered'
)
SELECT 
    time_period,
    COUNT(*) as delivery_count,
    ROUND(AVG(delivery_minutes), 2) as avg_delivery_time,
    ROUND(MIN(delivery_minutes), 2) as min_delivery_time,
    ROUND(MAX(delivery_minutes), 2) as max_delivery_time,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delivery_minutes), 2) as median_delivery_time,
    COUNT(CASE WHEN delivery_minutes <= 30 THEN 1 END) as ontime_count,
    ROUND(COUNT(CASE WHEN delivery_minutes <= 30 THEN 1 END) * 100.0 / COUNT(*), 2) as ontime_percentage
FROM delivery_performance
GROUP BY time_period
ORDER BY 
    CASE time_period
        WHEN 'Morning (6-11)' THEN 1
        WHEN 'Afternoon (12-16)' THEN 2
        WHEN 'Evening (17-21)' THEN 3
        ELSE 4
    END;

-- Query 30: Revenue Contribution Analysis (Pareto Principle)
WITH customer_revenue AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        ROUND(SUM(o.total_amount), 2) as total_revenue,
        SUM(SUM(o.total_amount)) OVER () as overall_revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
),
cumulative_revenue AS (
    SELECT 
        customer_id,
        customer_name,
        total_revenue,
        overall_revenue,
        ROUND(total_revenue * 100.0 / overall_revenue, 2) as revenue_percentage,
        SUM(total_revenue) OVER (ORDER BY total_revenue DESC) as cumulative_revenue,
        ROUND(SUM(total_revenue) OVER (ORDER BY total_revenue DESC) * 100.0 / overall_revenue, 2) as cumulative_percentage,
        ROW_NUMBER() OVER (ORDER BY total_revenue DESC) as customer_rank
    FROM customer_revenue
)
SELECT 
    customer_id,
    customer_name,
    total_revenue,
    revenue_percentage,
    cumulative_revenue,
    cumulative_percentage,
    customer_rank,
    CASE 
        WHEN cumulative_percentage <= 80 THEN 'Top 80% Revenue'
        ELSE 'Bottom 20% Revenue'
    END as pareto_segment
FROM cumulative_revenue
ORDER BY customer_rank;

-- =====================================================
-- SECTION 12: PERFORMANCE OPTIMIZATION QUERIES
-- =====================================================

-- Create Indexes for Better Performance
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_restaurant_id ON orders(restaurant_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_orders_order_status ON orders(order_status);
CREATE INDEX idx_deliveries_order_id ON deliveries(order_id);
CREATE INDEX idx_deliveries_rider_id ON deliveries(rider_id);
CREATE INDEX idx_deliveries_delivery_status ON deliveries(delivery_status);

-- View: Create a materialized view for frequently accessed metrics
CREATE MATERIALIZED VIEW mv_restaurant_performance AS
SELECT 
    r.restaurant_id,
    r.restaurant_name,
    r.city,
    COUNT(o.order_id) as total_orders,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    ROUND(SUM(CASE WHEN o.order_status = 'Delivered' THEN o.total_amount ELSE 0 END), 2) as total_revenue,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(COUNT(CASE WHEN o.order_status = 'Delivered' THEN 1 END) * 100.0 / 
          NULLIF(COUNT(o.order_id), 0), 2) as delivery_success_rate
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name, r.city;

-- Refresh Materialized View
REFRESH MATERIALIZED VIEW mv_restaurant_performance;

-- Query the materialized view
SELECT * FROM mv_restaurant_performance
ORDER BY total_revenue DESC;

-- =====================================================
-- END OF SQL REFERENCE FILE
-- =====================================================
-- Total Queries: 30+ comprehensive business analytics queries
-- Coverage: Customer, Order, Restaurant, Delivery, Operational Analysis
-- Advanced: RFM Segmentation, Cohort Analysis, Pareto Analysis
-- Optimized: Includes indexing and materialized views
-- =====================================================
