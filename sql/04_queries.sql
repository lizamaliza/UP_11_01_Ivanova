SET search_path TO service_center;

-- Q01: Активные заказы за период
SELECT o.order_id, o.created_at, os.status_name, o.device_id
FROM orders o
JOIN order_statuses os ON o.status_id = os.status_id
WHERE os.status_name IN ('accepted', 'in_progress') 
  AND o.created_at BETWEEN '2023-10-01' AND '2023-12-31'
ORDER BY o.created_at DESC;

-- Q02: Поиск по имени/модели
SELECT client_id, full_name FROM clients WHERE full_name ILIKE '%Иван%';
SELECT device_id, model FROM devices WHERE model ILIKE '%iphone%';

-- Q03: JOIN 3+ таблиц
SELECT o.order_id, c.full_name, d.model, e.full_name
FROM orders o
JOIN devices d ON o.device_id = d.device_id
JOIN clients c ON d.client_id = c.client_id
JOIN employees e ON o.employee_id = e.employee_id
LIMIT 10;

-- Q04: Все клиенты с количеством заказов (LEFT JOIN)
SELECT c.client_id, c.full_name, COUNT(o.order_id) AS total_orders
FROM clients c
LEFT JOIN devices d ON c.client_id = d.client_id
LEFT JOIN orders o ON d.device_id = o.device_id
GROUP BY c.client_id, c.full_name
ORDER BY total_orders DESC;

-- Q05: Стоимость каждого заказа
SELECT o.order_id, SUM(os.quantity * os.price_at_moment) AS total_cost
FROM orders o
JOIN order_services os ON o.order_id = os.order_id
GROUP BY o.order_id;

-- Q06: Сотрудники с >= 2 завершенными заказами
SELECT e.employee_id, e.full_name, COUNT(o.order_id) AS completed_count
FROM employees e
JOIN orders o ON e.employee_id = o.employee_id
JOIN order_statuses os ON o.status_id = os.status_id
WHERE os.status_name = 'completed'
GROUP BY e.employee_id, e.full_name
HAVING COUNT(o.order_id) >= 2;

-- Q07: Заказы дороже среднего (CTE)
WITH OrderCosts AS (
    SELECT order_id, SUM(quantity * price_at_moment) AS total_cost
    FROM order_services
    GROUP BY order_id
)
SELECT order_id, total_cost FROM OrderCosts
WHERE total_cost > (SELECT AVG(total_cost) FROM OrderCosts);

-- Q08: Просроченные незавершенные
SELECT o.order_id, o.planned_end_date, os.status_name
FROM orders o
JOIN order_statuses os ON o.status_id = os.status_id
WHERE o.planned_end_date < CURRENT_DATE 
  AND os.status_name IN ('accepted', 'in_progress');

-- Q09: Топ-5 услуг
SELECT s.name, SUM(os.quantity) AS total_qty
FROM services s
JOIN order_services os ON s.service_id = os.service_id
GROUP BY s.service_id, s.name
ORDER BY total_qty DESC
LIMIT 5;

-- Q10: Сводка по месяцам (количество по статусам)
SELECT 
    DATE_TRUNC('month', o.created_at)::date AS month,
    COUNT(CASE WHEN os.status_name = 'accepted' THEN 1 END) AS accepted,
    COUNT(CASE WHEN os.status_name = 'in_progress' THEN 1 END) AS in_progress,
    COUNT(CASE WHEN os.status_name = 'completed' THEN 1 END) AS completed,
    COUNT(CASE WHEN os.status_name = 'cancelled' THEN 1 END) AS cancelled
FROM orders o
JOIN order_statuses os ON o.status_id = os.status_id
GROUP BY DATE_TRUNC('month', o.created_at)
ORDER BY month DESC;