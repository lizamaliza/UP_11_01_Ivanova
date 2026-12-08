BEGIN;

CREATE SCHEMA IF NOT EXISTS service_center;

SET search_path TO service_center;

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
    CONSTRAINT fk_device_client FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE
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
    created_at DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_end_date DATE,
    actual_end_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'accepted',
    
    CONSTRAINT chk_order_status CHECK (status IN ('accepted', 'in_progress', 'completed', 'cancelled')),
    
    CONSTRAINT chk_completed_date CHECK (
        (status = 'completed' AND actual_end_date IS NOT NULL) OR 
        (status != 'completed')
    ),
    
    CONSTRAINT fk_order_device FOREIGN KEY (device_id) REFERENCES devices(device_id) ON DELETE RESTRICT,
    CONSTRAINT fk_order_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id) ON DELETE RESTRICT
);

CREATE TABLE order_services (
    order_id INT NOT NULL,
    service_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0), 
    price_at_moment NUMERIC(10, 2) NOT NULL CHECK (price_at_moment >= 0),
    
    PRIMARY KEY (order_id, service_id),
    
    CONSTRAINT fk_os_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_os_service FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE RESTRICT
);

COMMIT;