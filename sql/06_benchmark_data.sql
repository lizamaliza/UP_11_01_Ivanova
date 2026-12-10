BEGIN;
SET search_path TO service_center;

INSERT INTO clients (full_name, phone, email)
SELECT 'Нагрузочный Клиент ' || i, '+7999001' || LPAD(i::text, 5, '0'), 'load' || i || '@mail.ru'
FROM generate_series(21, 10020) AS i;

INSERT INTO devices (client_id, model, serial_number)
SELECT (random() * 10020 + 1)::int, 'Load Model ' || i, 'LOAD-SN-' || i
FROM generate_series(31, 10030) AS i;

INSERT INTO orders (device_id, employee_id, status_id, created_at, planned_end_date, actual_end_date)
SELECT 
    (random() * 10030 + 1)::int, 
    (random() * 4 + 1)::int, 
    (random() * 3 + 1)::int, 
    CURRENT_DATE - (random() * 1000)::int * INTERVAL '1 day',
    CURRENT_DATE - (random() * 1000)::int * INTERVAL '1 day' + INTERVAL '5 days',
    CASE WHEN random() < 0.4 THEN CURRENT_DATE - (random() * 100)::int * INTERVAL '1 day' ELSE NULL END
FROM generate_series(51, 10050) AS i;

INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT 
    (random() * 10050 + 1)::int, 
    (random() * 10 + 1)::int, 
    (random() * 3 + 1)::int, 
    (SELECT current_price FROM services WHERE service_id = (random() * 10 + 1)::int)
FROM generate_series(1, 20000) AS i
ON CONFLICT (order_id, service_id) DO NOTHING;

COMMIT;