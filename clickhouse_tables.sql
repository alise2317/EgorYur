DROP TABLE IF EXISTS orders_kafka;
CREATE TABLE orders_kafka
(
    data String
) ENGINE = Kafka
SETTINGS kafka_broker_list = 'kafka:9092',
         kafka_topic_list = 'del1ver.public.orders',
         kafka_group_name = 'ch_orders_group',
         kafka_format = 'JSONAsString';



DROP TABLE IF EXISTS orders_olap;
CREATE TABLE orders_olap
(
    order_id Int64,
    user_id Int64,
    rest_id Int64,
    courier_id Int64, -- Nullable в PG
    created_at DateTime64(3),
    expected_delivery_time DateTime64(3),
    real_delivery_time DateTime64(3),
    total_price Float64,
    status String,
    op String,      -- тип операции (c, u, d)
    version UInt64  -- debezium timestamp
) ENGINE = MergeTree()
ORDER BY (order_id, created_at);



DROP TABLE IF EXISTS orders_mv;
CREATE MATERIALIZED VIEW orders_mv TO orders_olap AS
SELECT
    JSONExtractInt(data, 'after', 'id') AS order_id,
    JSONExtractInt(data, 'after', 'user_id') AS user_id,
    JSONExtractInt(data, 'after', 'rest_id') AS rest_id,
    JSONExtractInt(data, 'after', 'courier_id') AS courier_id,

    fromUnixTimestamp64Micro(JSONExtractInt(data, 'after', 'created_at')) AS created_at,
    fromUnixTimestamp64Micro(JSONExtractInt(data, 'after', 'expected_delivery_time')) AS expected_delivery_time,
    fromUnixTimestamp64Micro(JSONExtractInt(data, 'after', 'real_delivery_time')) AS real_delivery_time,

    JSONExtractFloat(data, 'after', 'total_price') AS total_price,

    JSONExtractString(data, 'after', 'status') AS status,

    JSONExtractString(data, 'op') AS op,
    JSONExtractUInt(data, 'ts_ms') AS version
FROM orders_kafka
WHERE JSONExtractString(data, 'op') IN ('c', 'r', 'u');



CREATE VIEW orders_current AS
SELECT *
FROM orders_olap
ORDER BY version DESC
LIMIT 1 BY order_id;
-------------------------------------------------------------------------------------------------------------------------------
