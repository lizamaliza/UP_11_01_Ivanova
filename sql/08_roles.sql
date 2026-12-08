-- ==========================================================
-- Файл: 08_roles.sql
-- Назначение: Создание ролей и разграничение прав доступа.
-- ВНИМАНИЕ: Выполнять под суперпользователем (например, postgres).
-- ПАРОЛИ НЕ ПИШУТСЯ В ФАЙЛЕ! Они передаются через переменные окружения.
-- ==========================================================

-- 1. Создание ролей
-- Используем psql переменные :'operator_password' и :'viewer_password', 
-- которые задаются в терминале перед запуском (или через \set).
CREATE ROLE operator_role WITH LOGIN PASSWORD :'operator_password';
CREATE ROLE viewer_role WITH LOGIN PASSWORD :'viewer_password';

-- 2. Роль "Владелец БД" (Администратор)
-- Владелец базы создается на уровне сервера. Для учебной задачи мы используем
-- суперпользователя (postgres), но можно создать отдельного владельца.
-- В методичке сказано: "Владелец БД / объектов - для администрирования, не для обычной работы".
-- Предполагаем, что владелец схемы - это суперпользователь или пользователь, 
-- под которым мы создавали схему. Отдельную роль "owner_role" создавать не обязательно, 
-- если владелец - это текущий пользователь (postgres).
-- Если же нужно создать отдельного владельца:
-- CREATE ROLE db_owner_role WITH LOGIN PASSWORD :'owner_password';
-- ALTER DATABASE service_center_db OWNER TO db_owner_role;
-- ALTER SCHEMA service_cen

-- 3. Настройка прав для Оператора (operator_role)
-- Оператор может подключаться к базе и использовать схему
GRANT CONNECT ON DATABASE service_center_db TO operator_role;
GRANT USAGE ON SCHEMA service_center TO operator_role;

-- Оператор может читать справочники и заказы, а также изменять заказы
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO operator_role;
GRANT INSERT, UPDATE ON orders, order_services TO operator_role;

-- Оператору нужен доступ к последовательностям (SERIAL), чтобы вставлять новые записи
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO operator_role;

-- 4. Настройка прав для Наблюдателя (viewer_role)
-- Наблюдатель только смотрит
GRANT CONNECT ON DATABASE service_center_db TO viewer_role;
GRANT USAGE ON SCHEMA service_center TO viewer_role;
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO viewer_role;

-- 5. Явный сброс прав (REVOKE) у PUBLIC (безопасность)
-- По умолчанию PUBLIC (все пользователи) могут читать некоторые системные таблицы.
-- Но в нашей схеме PUBLIC не должен иметь никаких прав.
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM PUBLIC;

-- 6. Назначаем права по умолчанию для будущих объектов (опционально, но полезно)
-- Если мы создадим новые таблицы, оператор и наблюдатель сразу получат к ним доступ.
ALTER DEFAULT PRIVILEGES IN SCHEMA service_center GRANT SELECT ON TABLES TO viewer_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA service_center GRANT SELECT ON TABLES TO operator_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA service_center GRANT INSERT, UPDATE ON TABLES TO operator_role;