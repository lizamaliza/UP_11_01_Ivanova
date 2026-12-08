SET search_path TO service_center;

-- D01: Создать заказ и связанные позиции услуг в одной транзакции с COMMIT
BEGIN;

INSERT INTO orders (device_id, employee_id, created_at, planned_end_date, status)
VALUES (1, 1, CURRENT_DATE, CURRENT_DATE + INTERVAL '3 days', 'accepted')
RETURNING order_id; 

INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
VALUES 
(51, 1, 1, 5000.00), 
(51, 2, 2, 3000.00); 

COMMIT;

-- D02: Изменить статус заказа и связанные с завершением поля
BEGIN;

UPDATE orders 
SET 
    status = 'completed',
    actual_end_date = CURRENT_DATE
WHERE order_id = 51;

COMMIT;

-- D03: Удалить специально добавленную тестовую запись с соблюдением ссылочной целостности
BEGIN;

DELETE FROM orders WHERE order_id = 51;

COMMIT;


-- D04: Выполнить изменение в транзакции с ROLLBACK и подтвердить, что исходные данные сохранены
SELECT order_id, status FROM orders WHERE order_id = 1;

BEGIN;

UPDATE orders SET status = 'cancelled' WHERE order_id = 1;

ROLLBACK;

SELECT order_id, status FROM orders WHERE order_id = 1;