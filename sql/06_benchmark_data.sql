BEGIN;
SET search_path TO service_center, public;

INSERT INTO clients (full_name, phone, email)
SELECT
    'Нагрузочный Клиент ' || i,
    '+7999001' || LPAD(i::text, 5, '0'),
    'load' || i || '@mail.ru'
FROM generate_series(21, 10020) AS i
ON CONFLICT (email) DO NOTHING;

INSERT INTO devices (client_id, model, serial_number)
SELECT
    c.client_id,
    'Load Model ' || i,
    'LOAD-SN-' || i
FROM generate_series(31, 10030) AS i
CROSS JOIN LATERAL (
    SELECT client_id
    FROM clients
    ORDER BY random()
    LIMIT 1
) AS c
ON CONFLICT (serial_number) DO NOTHING;

INSERT INTO orders (device_id, employee_id, status_id, created_at, planned_end_date, actual_end_date)
SELECT
    d.device_id,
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
) AS v
CROSS JOIN LATERAL (
    SELECT device_id
    FROM devices
    ORDER BY random()
    LIMIT 1
) AS d;

INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT
    o.order_id,
    s.service_id,
    1 + (random() * 2)::int,
    s.current_price
FROM generate_series(1, 20000) AS i
CROSS JOIN LATERAL (
    SELECT order_id
    FROM orders
    ORDER BY random()
    LIMIT 1
) AS o
CROSS JOIN LATERAL (
    SELECT service_id, current_price
    FROM services
    ORDER BY random()
    LIMIT 1
) AS s
ON CONFLICT (order_id, service_id) DO NOTHING;

COMMIT;