BEGIN;
SET search_path TO service_center;

INSERT INTO clients (full_name, phone, email)
SELECT 
    'Клиент ' || i, 
    '+7999000' || LPAD(i::text, 4, '0'), 
    'client' || i || '@mail.ru'
FROM generate_series(1, 20) AS i;

INSERT INTO devices (client_id, model, serial_number)
SELECT 
    (i % 15) + 1, 
    'Модель устройства ' || i, 
    'SN-' || i
FROM generate_series(1, 30) AS i;

INSERT INTO employees (full_name, position) VALUES 
('Иванов Иван Иванович', 'Мастер'),
('Петров Петр Петрович', 'Мастер'),
('Сидоров Сидор Сидорович', 'Приемщик'),
('Смирнова Анна Сергеевна', 'Мастер'),
('Кузнецов Алексей Владимирович', 'Менеджер'); 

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

INSERT INTO orders (device_id, employee_id, created_at, planned_end_date, status, actual_end_date)
SELECT 
    (i % 30) + 1, 
    (i % 4) + 1, 
    CURRENT_DATE - (i || ' days')::interval, 
    CURRENT_DATE - (i || ' days')::interval + INTERVAL '3 days', 

    CASE 
        WHEN i <= 10 THEN 'completed'
        WHEN i <= 20 THEN 'cancelled'
        WHEN i <= 30 THEN 'in_progress'
        ELSE 'accepted'
    END,
    
    CASE 
        WHEN i <= 10 THEN CURRENT_DATE - (i || ' days')::interval + INTERVAL '2 days'
        ELSE NULL
    END
FROM generate_series(1, 50) AS i;

UPDATE orders 
SET planned_end_date = CURRENT_DATE - INTERVAL '2 days'
WHERE status = 'in_progress' AND order_id % 2 = 0;

INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT 
    (i % 50) + 1, 
    (i % 10) + 1, 
    (i % 3) + 1,  
    (SELECT current_price FROM services WHERE service_id = (i % 10) + 1)
FROM generate_series(1, 120) AS i
ON CONFLICT (order_id, service_id) DO NOTHING; 


COMMIT;