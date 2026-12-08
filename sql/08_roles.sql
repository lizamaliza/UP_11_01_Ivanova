
CREATE ROLE operator_role WITH LOGIN PASSWORD :'operator_password';
CREATE ROLE viewer_role WITH LOGIN PASSWORD :'viewer_password';

GRANT CONNECT ON DATABASE service_center_db TO operator_role;
GRANT USAGE ON SCHEMA service_center TO operator_role;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO operator_role;
GRANT INSERT, UPDATE ON orders, order_services TO operator_role;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO operator_role;

GRANT CONNECT ON DATABASE service_center_db TO viewer_role;
GRANT USAGE ON SCHEMA service_center TO viewer_role;
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO viewer_role;

REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM PUBLIC;

ALTER DEFAULT PRIVILEGES IN SCHEMA service_center GRANT SELECT ON TABLES TO viewer_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA service_center GRANT SELECT ON TABLES TO operator_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA service_center GRANT INSERT, UPDATE ON TABLES TO operator_role;