--Отношение отменённых к выполненным
SELECT countIf(status = 'cancelled') AS cancelled, countIf(status = 'completed') AS done
FROM orders_current;

-- Среднее время доставки по дням
SELECT
    toStartOfDay(created_at) AS time,
    avg(dateDiff('minute', created_at, real_delivery_time)) AS avg_delivery_min
FROM orders_current
WHERE status = 'completed'
GROUP BY time
ORDER BY time ASC;

-- Доля отменённых заказов по дням
SELECT
    toStartOfDay(created_at) AS time,
    -- Считаем (кол-во отмен / всего заказов) * 100
    round(countIf(status = 'cancelled') / count() * 100, 2) AS cancel_rate_percent
FROM orders_current
GROUP BY time
ORDER BY time ASC;

-- Топ опозданий курьеров
SELECT
    concat('Courier #', toString(courier_id)) AS courier_name,
    round(avg(dateDiff('minute', expected_delivery_time, real_delivery_time)), 1) AS avg_delay_minutes,
    count() AS late_orders_count
FROM orders_current
WHERE status = 'completed'
  AND real_delivery_time > expected_delivery_time
  AND courier_id > 0
GROUP BY courier_id
ORDER BY avg_delay_minutes DESC
LIMIT 10;

-- Выручка и средний чек
SELECT
    sum(total_price) AS total_revenue,
    avg(total_price) AS avg_check,
    count() AS total_orders
FROM orders_current
WHERE status = 'completed';

-- Нагрузка по часам (хитмап)
SELECT
    toHour(created_at) AS hour_of_day,
    count() AS orders_count
FROM orders_current
WHERE $timeFilter(created_at)
GROUP BY hour_of_day
ORDER BY hour_of_day ASC;


----------------------------------------------------------------------------------------------------------------
UPDATE orders
SET status = 'completed'
WHERE created_at::DATE = '2025-12-04';


UPDATE orders
SET real_delivery_time = expected_delivery_time
WHERE courier_id = 20 AND rest_id = 9;
