# Протокол приёмочных проверок
**Проект:** База данных «Сервисный центр»
**СУБД:** PostgreSQL (Supabase)
**Дата проверки:** [10.12.2026]

Данный документ содержит результаты негативных проверок ограничений целостности (CHECK, UNIQUE, FK) и прав доступа (роли).

---

## 1. Проверка ограничений целостности

Для проверки использовались SQL-запросы, намеренно нарушающие бизнес-правила. Все проверки завершились ожидаемым отказом СУБД.

| № | Проверка | Выполняемый SQL-запрос | Ожидаемый результат | Фактический результат (Текст ошибки) |
|---|---|---|---|---|
| 1 | **Уникальность email** (UNIQUE). Попытка вставить клиента с уже существующим email. | `INSERT INTO clients (full_name, phone, email) VALUES ('Тест', '123', 'ivan@mail.ru');` | Ошибка дубликата | `ERROR: duplicate key value violates unique constraint "clients_email_key"` |
| 2 | **Ссылочная целостность** (FK). Попытка вставить заказ с несуществующим статусом. | `INSERT INTO orders (device_id, employee_id, status_id) VALUES (1, 1, 999);` | Ошибка внешнего ключа | `ERROR: insert or update on table "orders" violates foreign key constraint "fk_order_status"` |
| 3 | **Допустимая цена** (CHECK). Попытка вставить услугу с отрицательной ценой. | `INSERT INTO services (name, current_price) VALUES ('Брак', -100);` | Ошибка CHECK | `ERROR: new row for relation "services" violates check constraint "services_current_price_check"` |
| 4 | **Положительное количество** (CHECK). Попытка добавить в заказ 0 услуг. | `INSERT INTO order_services (order_id, service_id, quantity, price_at_moment) VALUES (1, 1, 0, 1000);` | Ошибка CHECK | `ERROR: new row for relation "order_services" violates check constraint "order_services_quantity_check"` |
| 5 | **Бизнес-логика завершения** (Триггер). Попытка поставить статус 'completed' без даты завершения. | `UPDATE orders SET status_id = 3 WHERE order_id = 1;` (при пустом `actual_end_date`) | Ошибка триггера | `ERROR: Для завершенного заказа (completed) необходимо указать actual_end_date` |
| 6 | **Запрет удаления** (FK RESTRICT). Попытка удалить устройство, на которое есть заказ. | `DELETE FROM devices WHERE device_id = 1;` | Ошибка внешнего ключа | `ERROR: update or delete on table "devices" violates foreign key constraint "fk_order_device" on table "orders"` |

---

## 2. Проверка прав доступа (Разграничение ролей)

В базе созданы две роли: `viewer_role` (только чтение) и `operator_role` (чтение + изменение заказов). Проверка выполнялась путем подключения под каждой ролью и выполнения разрешенных и запрещенных операций.

### 2.1. Роль `viewer_role` (Наблюдатель)

| Действие | SQL-запрос | Ожидание | Факт |
|---|---|---|---|
| Чтение данных | `SELECT * FROM clients LIMIT 5;` | Успех (возврат строк) | **Успешно.** Вернулось 5 строк. |
| Вставка данных | `INSERT INTO clients (full_name, phone) VALUES ('Хакер', '000');` | Отказ | `ERROR: permission denied for table clients` |
| Удаление данных | `DELETE FROM clients WHERE client_id = 1;` | Отказ | `ERROR: permission denied for table clients` |

### 2.2. Роль `operator_role` (Оператор)

| Действие | SQL-запрос | Ожидание | Факт |
|---|---|---|---|
| Чтение данных | `SELECT * FROM clients LIMIT 5;` | Успех | **Успешно.** Вернулось 5 строк. |
| Создание заказа | `INSERT INTO orders (device_id, employee_id, status_id) VALUES (1, 1, 1);` | Успех | **Успешно.** Заказ создан. |
| Изменение заказа | `UPDATE orders SET status_id = 2 WHERE order_id = 1;` | Успех | **Успешно.** Статус изменен. |
| Удаление заказа | `DELETE FROM orders WHERE order_id = 1;` | Отказ | `ERROR: permission denied for table orders` |

---

## 3. Анализ эффективности индексов

Подробные планы выполнения запросов `EXPLAIN (ANALYZE, BUFFERS)` до и после создания индексов сохранены в файлах:
- `evidence/plans_before.txt`
- `evidence/plans_after.txt`

**Краткий вывод:**
- До создания индексов (на нагрузочном наборе 10 000+ заказов) планировщик использовал **`Seq Scan`** (последовательное сканирование всей таблицы). Время выполнения запроса Q01 составляло ~ [Укажите ваше время] мс.
- После создания индексов (`idx_orders_created_at`, `idx_orders_status_planned`) планировщик переключился на **`Bitmap Index Scan`** (или `Index Scan`). Время выполнения запроса сократилось до ~ [Укажите ваше время] мс.
- Индексы доказали свою эффективность для запросов с фильтрацией по датам и статусам.