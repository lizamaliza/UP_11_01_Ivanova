SET search_path TO service_center, public;

CREATE ROLE operator_role WITH LOGIN;
CREATE ROLE viewer_role WITH LOGIN;

GRANT CONNECT ON DATABASE postgres TO operator_role, viewer_role;
GRANT USAGE ON SCHEMA service_center TO operator_role, viewer_role;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO operator_role;
GRANT INSERT, UPDATE ON service_center.orders, service_center.order_services TO operator_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO operator_role;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO viewer_role;

REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;