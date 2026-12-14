BEGIN;
SET search_path TO service_center, public;

-- Статусы
INSERT INTO order_statuses (status_name, description) VALUES
('accepted', 'Принят'),
('in_progress', 'Выполняется'),
('completed', 'Завершен'),
('cancelled', 'Отменен');

-- Клиенты (20)
INSERT INTO clients (full_name, phone, email)
SELECT
    'Клиент ' || i,
    '+7999000' || LPAD(i::text, 4, '0'),
    'client' || i || '@mail.ru'
FROM generate_series(1, 20) AS i;

-- Устройства (30)
INSERT INTO devices (client_id, model, serial_number)
SELECT
    (i % 15) + 1,
    'Модель устройства ' || i,
    'SN-' || i
FROM generate_series(1, 30) AS i;

-- Сотрудники (5)
INSERT INTO employees (full_name, position) VALUES
('Иванов Иван', 'Мастер'),
('Петров Петр', 'Мастер'),
('Сидоров Сидор', 'Приемщик'),
('Смирнова Анна', 'Мастер'),
('Кузнецов Алексей', 'Менеджер');

-- Услуги (10)
INSERT INTO services (name, current_price) VALUES
('Замена экрана', 5000.00),
('Замена аккумулятора', 3000.00),
('Чистка от пыли', 500.00),
('Перепрошивка ПО', 1500.00),
('Замена разъема питания', 2000.00),
('Восстановление данных', 4500.00),
('Замена динамика', 1200.00),
('Ремонт материнской платы', 8000.00),
('Замена камеры', 2500.00),
('Диагностика', 0.00);

-- Заказы (50)
INSERT INTO orders (device_id, employee_id, status_id, created_at, planned_end_date, actual_end_date)
SELECT
    (i % 30) + 1,
    (i % 4) + 1,
    CASE
        WHEN i <= 10 THEN 3
        WHEN i <= 20 THEN 4
        WHEN i <= 30 THEN 2
        ELSE 1
    END,
    CURRENT_DATE - (i || ' days')::interval,
    CURRENT_DATE - (i || ' days')::interval + INTERVAL '3 days',
    CASE
        WHEN i <= 10 THEN CURRENT_DATE - (i || ' days')::interval + INTERVAL '2 days'
        ELSE NULL
    END
FROM generate_series(1, 50) AS i;

-- Позиции: по 2 разные услуги на каждый заказ (50 * 2 = 100)
INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT
    o.order_id,
    s.service_id,
    1 + (random() * 2)::int,
    s.current_price
FROM orders o
CROSS JOIN LATERAL (
    SELECT service_id, current_price
    FROM services
    ORDER BY random()
    LIMIT 2
) s
ON CONFLICT (order_id, service_id) DO NOTHING;

-- Добираем ещё 60 позиций, чтобы точно было >100
INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT
    1 + (random() * 49)::int,
    1 + (random() * 9)::int,
    1 + (random() * 2)::int,
    (SELECT current_price FROM services WHERE service_id = 1 + (random() * 9)::int)
FROM generate_series(1, 60)
ON CONFLICT (order_id, service_id) DO NOTHING;

COMMIT;
