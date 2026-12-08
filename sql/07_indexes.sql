SET search_path TO service_center;

-- I01: Индекс для внешнего ключа, используемого при соединении или выборке заказов/позиций
CREATE INDEX idx_orders_device_id ON orders(device_id);

-- I02: Индекс для часто используемого условия поиска по дате или имени/селективному полю
CREATE INDEX idx_orders_created_at ON orders(created_at);

-- I03: Составной индекс минимум по двум полям, соответствующий конкретному запросу с фильтрацией или сортировкой
CREATE INDEX idx_orders_status_planned_date ON orders(status, planned_end_date);