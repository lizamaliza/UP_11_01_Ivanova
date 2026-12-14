SET search_path TO service_center, public;

-- I01: Индекс на внешний ключ device_id
CREATE INDEX IF NOT EXISTS idx_orders_device_id ON orders(device_id);

-- I02: Индекс на дату создания
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at);

-- I03: Составной индекс на статус и плановую дату
CREATE INDEX IF NOT EXISTS idx_orders_status_planned ON orders(status_id, planned_end_date);