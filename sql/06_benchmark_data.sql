BEGIN;
SET search_path TO service_center, public;

-- Клиенты (добавляем 10 000)
INSERT INTO clients (full_name, phone, email)
SELECT
    'Нагрузочный Клиент ' || i,
    '+7999001' || LPAD(i::text, 5, '0'),
    'load' || i || '@mail.ru'
FROM generate_series(21, 10020) AS i;

-- Устройства (добавляем 10 000)
INSERT INTO devices (client_id, model, serial_number)
SELECT
    1 + (random() * 10019)::int,
    'Load Model ' || i,
    'LOAD-SN-' || i
FROM generate_series(31, 10030) AS i;

-- Заказы (10 000) с согласованной генерацией статуса и даты
INSERT INTO orders (device_id, employee_id, status_id, created_at, planned_end_date, actual_end_date)
SELECT
    1 + (random() * 29)::int,
    1 + (random() * 3)::int,
    v.status_id,
    v.created_at,
    v.created_at + INTERVAL '5 days',
    CASE
        WHEN v.status_id = 3 THEN v.created_at + INTERVAL '3 days'
        ELSE NULL
    END
FROM generate_series(1, 10000) AS i
CROSS JOIN LATERAL (
    SELECT
        1 + (random() * 3)::int AS status_id,
        CURRENT_DATE - (random() * 1000)::int * INTERVAL '1 day' AS created_at
) AS v;

-- Позиции (20 000)
INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT
    1 + (random() * 10049)::int,
    1 + (random() * 9)::int,
    1 + (random() * 2)::int,
    (SELECT current_price FROM services WHERE service_id = 1 + (random() * 9)::int)
FROM generate_series(1, 20000) AS i
ON CONFLICT (order_id, service_id) DO NOTHING;

COMMIT;