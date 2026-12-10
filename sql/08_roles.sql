-- Пароли передаются через переменные терминала
CREATE ROLE operator_role WITH LOGIN PASSWORD :'operator_password';
CREATE ROLE viewer_role WITH LOGIN PASSWORD :'viewer_password';

GRANT CONNECT ON DATABASE service_center_db TO operator_role, viewer_role;
GRANT USAGE ON SCHEMA service_center TO operator_role, viewer_role;

-- Оператор: чтение всего + изменение заказов
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO operator_role;
GRANT INSERT, UPDATE ON orders, order_services TO operator_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO operator_role;

-- Наблюдатель: только чтение
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO viewer_role;

-- Запрет для PUBLIC
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;