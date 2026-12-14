
-- 1. Создаём роли без паролей
CREATE ROLE operator_role WITH LOGIN;
CREATE ROLE viewer_role WITH LOGIN;

-- 2. Подключение к базе и использование схемы
GRANT CONNECT ON DATABASE postgres TO operator_role, viewer_role;
GRANT USAGE ON SCHEMA service_center TO operator_role, viewer_role;

-- 3. Оператор: чтение всего + изменение заказов
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO operator_role;
GRANT INSERT, UPDATE ON orders, order_services TO operator_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO operator_role;

-- 4. Наблюдатель: только чтение
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO viewer_role;

-- 5. Запрет для PUBLIC
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;