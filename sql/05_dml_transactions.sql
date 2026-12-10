SET search_path TO service_center;

-- D01: Создание заказа + позиций (COMMIT)
BEGIN;
INSERT INTO orders (device_id, employee_id, status_id, created_at)
VALUES (1, 1, 1, CURRENT_DATE)
RETURNING order_id;
-- Предположим, вернулся ID = 51
INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
VALUES (51, 1, 1, 5000.00), (51, 2, 2, 3000.00);
COMMIT;

-- D02: Завершение заказа
BEGIN;
UPDATE orders SET status_id = 3, actual_end_date = CURRENT_DATE WHERE order_id = 51;
COMMIT;

-- D03: Удаление тестового заказа
BEGIN;
DELETE FROM orders WHERE order_id = 51;
COMMIT;

-- D04: ROLLBACK
BEGIN;
UPDATE orders SET status_id = 4 WHERE order_id = 1;
ROLLBACK;

-- Проверка, что откат сработал
SELECT order_id, status_id FROM orders WHERE order_id = 1;