SET search_path TO service_center;

SELECT order_id, created_at, status, device_id
FROM orders
WHERE status IN ('accepted', 'in_progress') 
  AND created_at BETWEEN '2023-10-01' AND '2023-12-31' 
ORDER BY created_at DESC; 

SELECT client_id, full_name, phone
FROM clients
WHERE full_name ILIKE '%Иван%';

SELECT device_id, model, serial_number
FROM devices
WHERE model ILIKE '%iphone%';

SELECT 
    o.order_id, 
    o.created_at, 
    c.full_name AS client_name, 
    d.model AS device_model, 
    e.full_name AS employee_name
FROM orders o
JOIN devices d ON o.device_id = d.device_id
JOIN clients c ON d.client_id = c.client_id
JOIN employees e ON o.employee_id = e.employee_id
ORDER BY o.order_id
LIMIT 10; 

SELECT 
    c.client_id, 
    c.full_name, 
    COUNT(o.order_id) AS total_orders
FROM clients c
LEFT JOIN devices d ON c.client_id = d.client_id
LEFT JOIN orders o ON d.device_id = o.device_id
GROUP BY c.client_id, c.full_name
ORDER BY total_orders DESC;

SELECT 
    o.order_id,
    SUM(os.quantity * os.price_at_moment) AS total_cost
FROM orders o
JOIN order_services os ON o.order_id = os.order_id
GROUP BY o.order_id
ORDER BY total_cost DESC;


SELECT 
    e.employee_id,
    e.full_name,
    COUNT(o.order_id) AS completed_orders_count
FROM employees e
JOIN orders o ON e.employee_id = o.employee_id
WHERE o.status = 'completed' 
GROUP BY e.employee_id, e.full_name
HAVING COUNT(o.order_id) >= 2; 


WITH OrderCosts AS (

    SELECT order_id, SUM(quantity * price_at_moment) AS total_cost
    FROM order_services
    GROUP BY order_id
)

SELECT order_id, total_cost
FROM OrderCosts
WHERE total_cost > (SELECT AVG(total_cost) FROM OrderCosts)
ORDER BY total_cost DESC;

SELECT order_id, created_at, planned_end_date, status
FROM orders
WHERE planned_end_date < CURRENT_DATE 
  AND status IN ('accepted', 'in_progress'); 

SELECT 
    s.name AS service_name,
    SUM(os.quantity) AS total_quantity_sold
FROM services s
JOIN order_services os ON s.service_id = os.service_id
GROUP BY s.service_id, s.name
ORDER BY total_quantity_sold DESC
LIMIT 5;

SELECT 
    DATE_TRUNC('month', created_at)::date AS report_month,
    
    COUNT(CASE WHEN status = 'accepted' THEN 1 END) AS count_accepted,
    COUNT(CASE WHEN status = 'in_progress' THEN 1 END) AS count_in_progress,
    COUNT(CASE WHEN status = 'completed' THEN 1 END) AS count_completed,
    COUNT(CASE WHEN status = 'cancelled' THEN 1 END) AS count_cancelled,
    
    COALESCE(SUM(
        CASE 
            WHEN orders.status = 'completed' THEN 
                (SELECT SUM(quantity * price_at_moment) 
                 FROM order_services 
                 WHERE order_services.order_id = orders.order_id)
            ELSE 0 
        END
    ), 0) AS completed_orders_revenue

FROM orders
GROUP BY DATE_TRUNC('month', created_at)
ORDER BY report_month DESC;