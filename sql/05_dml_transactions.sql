SET search_path TO service_center, public;

-- D01: Создание заказа + позиций (COMMIT)
BEGIN;

WITH new_order AS (
    INSERT INTO orders (device_id, employee_id, status_id, created_at)
    VALUES (1, 1, 1, CURRENT_DATE)
    RETURNING order_id
)
INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT order_id, 1, 1, 5000.00 FROM new_order
UNION ALL
SELECT order_id, 2, 2, 3000.00 FROM new_order;

COMMIT;

-- D02: Завершение заказа
BEGIN;
UPDATE orders
SET status_id = 3, actual_end_date = CURRENT_DATE
WHERE order_id = (SELECT order_id FROM orders ORDER BY order_id DESC LIMIT 1);
COMMIT;

-- D03: Удаление тестового заказа
BEGIN;
DELETE FROM orders
WHERE order_id = (SELECT order_id FROM orders ORDER BY order_id DESC LIMIT 1);
COMMIT;

-- D04: ROLLBACK
BEGIN;
UPDATE orders
SET status_id = 4
WHERE order_id = (SELECT order_id FROM orders ORDER BY order_id ASC LIMIT 1);
ROLLBACK;