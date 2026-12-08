BEGIN;
SET search_path TO service_center;

-- 1. Генерация 10 000 клиентов
INSERT INTO clients (full_name, phone, email)
SELECT 
    'Нагрузочный Клиент ' || i, 
    '+7999001' || LPAD(i::text, 5, '0'), 
    'load_client' || i || '@mail.ru'
FROM generate_series(21, 10020) AS i;

-- 2. Генерация 10 000 устройств
INSERT INTO devices (client_id, model, serial_number)
SELECT 
    (random() * 10020 + 1)::int, 
    'Load Model ' || i, 
    'LOAD-SN-' || i
FROM generate_series(31, 10030) AS i;

-- 3. Генерация 10 000 заказов
INSERT INTO orders (device_id, employee_id, created_at, planned_end_date, status, actual_end_date)
SELECT 
    (random() * 10030 + 1)::int, 
    (random() * 4 + 1)::int,    
    CURRENT_DATE - (random() * 1000)::int * INTERVAL '1 day',
    CURRENT_DATE - (random() * 1000)::int * INTERVAL '1 day' + INTERVAL '5 days',

    CASE 
        WHEN random() < 0.4 THEN 'completed'
        WHEN random() < 0.7 THEN 'in_progress'
        WHEN random() < 0.9 THEN 'accepted'
        ELSE 'cancelled'
    END,

    CASE 
        WHEN random() < 0.4 THEN CURRENT_DATE - (random() * 100)::int * INTERVAL '1 day'
        ELSE NULL
    END
FROM generate_series(51, 10050) AS i;

-- 4. Генерация 20 000 позиций заказов
INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT 
    (random() * 10050 + 1)::int, 
    (random() * 10 + 1)::int,   
    (random() * 3 + 1)::int,  
    (SELECT current_price FROM services WHERE service_id = (random() * 10 + 1)::int)
FROM generate_series(1, 20000) AS i
ON CONFLICT (order_id, service_id) DO NOTHING;

COMMIT;
