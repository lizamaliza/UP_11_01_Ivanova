CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

CREATE TABLE order_statuses (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

INSERT INTO order_statuses (status_name, description) VALUES
('accepted', 'Принят'),
('in_progress', 'Выполняется'),
('completed', 'Завершен'),
('cancelled', 'Отменен');

CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    position VARCHAR(100) NOT NULL
);

CREATE TABLE devices (
    device_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL,
    model VARCHAR(255) NOT NULL,
    serial_number VARCHAR(100) UNIQUE,
    CONSTRAINT fk_device_client FOREIGN KEY (client_id)
        REFERENCES clients(client_id) ON DELETE CASCADE
);

CREATE TABLE services (
    service_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    current_price NUMERIC(10, 2) NOT NULL CHECK (current_price >= 0)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    device_id INT NOT NULL,
    employee_id INT NOT NULL,
    status_id INT NOT NULL,
    created_at DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_end_date DATE,
    actual_end_date DATE,
    CONSTRAINT fk_order_device FOREIGN KEY (device_id)
        REFERENCES devices(device_id) ON DELETE RESTRICT,
    CONSTRAINT fk_order_employee FOREIGN KEY (employee_id)
        REFERENCES employees(employee_id) ON DELETE RESTRICT,
    CONSTRAINT fk_order_status FOREIGN KEY (status_id)
        REFERENCES order_statuses(status_id)
);

CREATE TABLE order_services (
    order_id INT NOT NULL,
    service_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    price_at_moment NUMERIC(10, 2) NOT NULL CHECK (price_at_moment >= 0),
    PRIMARY KEY (order_id, service_id),
    CONSTRAINT fk_os_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_os_service FOREIGN KEY (service_id)
        REFERENCES services(service_id) ON DELETE RESTRICT
);

CREATE OR REPLACE FUNCTION service_center.check_completed_date()
RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT status_name FROM service_center.order_statuses WHERE status_id = NEW.status_id) = 'completed'
       AND NEW.actual_end_date IS NULL THEN
        RAISE EXCEPTION 'Для завершенного заказа (completed) необходимо указать actual_end_date';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql
SET search_path = service_center, public;

CREATE TRIGGER trg_check_completed_date
BEFORE INSERT OR UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION check_completed_date();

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
('Иванов Иван', 'Мастер'),
('Петров Петр', 'Мастер'),
('Сидоров Сидор', 'Приемщик'),
('Смирнова Анна', 'Мастер'),
('Кузнецов Алексей', 'Менеджер');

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

INSERT INTO order_services (order_id, service_id, quantity, price_at_moment)
SELECT
    o.order_id,
    s.service_id,
    1 + (random() * 2)::int,
    s.current_price
FROM generate_series(1, 60) AS i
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

SET search_path TO service_center, public;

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

BEGIN;
UPDATE orders
SET status_id = 3, actual_end_date = CURRENT_DATE
WHERE order_id = (SELECT order_id FROM orders ORDER BY order_id DESC LIMIT 1);
COMMIT;

BEGIN;
DELETE FROM orders
WHERE order_id = (SELECT order_id FROM orders ORDER BY order_id DESC LIMIT 1);
COMMIT;

BEGIN;
UPDATE orders
SET status_id = 4
WHERE order_id = (SELECT order_id FROM orders ORDER BY order_id ASC LIMIT 1);
ROLLBACK;