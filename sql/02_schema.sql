BEGIN;

-- 1. Создаём пользовательскую схему
CREATE SCHEMA IF NOT EXISTS service_center;

-- 2. Переключаем search_path, чтобы все объекты создавались в ней
SET search_path TO service_center, public;

-- 3. Справочник статусов
CREATE TABLE order_statuses (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

-- Заполняем статусы сразу
INSERT INTO order_statuses (status_name, description) VALUES
('accepted', 'Принят'),
('in_progress', 'Выполняется'),
('completed', 'Завершен'),
('cancelled', 'Отменен');

-- 4. Клиенты
CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE
);

-- 5. Сотрудники
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    position VARCHAR(100) NOT NULL
);

-- 6. Устройства
CREATE TABLE devices (
    device_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL,
    model VARCHAR(255) NOT NULL,
    serial_number VARCHAR(100) UNIQUE,
    CONSTRAINT fk_device_client FOREIGN KEY (client_id)
        REFERENCES clients(client_id) ON DELETE CASCADE
);

-- 7. Услуги
CREATE TABLE services (
    service_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    current_price NUMERIC(10, 2) NOT NULL CHECK (current_price >= 0)
);

-- 8. Заказы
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

-- 9. Позиции заказов (М:М)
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

-- 10. Триггер: completed => actual_end_date NOT NULL
CREATE OR REPLACE FUNCTION check_completed_date()
RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT status_name FROM order_statuses WHERE status_id = NEW.status_id) = 'completed'
       AND NEW.actual_end_date IS NULL THEN
        RAISE EXCEPTION 'Для завершенного заказа (completed) необходимо указать actual_end_date';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_completed_date
BEFORE INSERT OR UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION check_completed_date();

COMMIT;

