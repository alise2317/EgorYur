docker compose up -d

docker exec -it cdc-kafka-1 bash
kafka-topics --bootstrap-server kafka:9092 --list
docker exec -it cdc-connect-1 bash

docker cp register-postgres.json cdc-connect-1:/tmp/register-postgres.json

curl -X DELETE http://localhost:8083/connectors/del1ver-postgres-cdc
curl -X POST   -H "Content-Type: application/json"   --data @/tmp/register-postgres.json   http://localhost:8083/connectors
curl -i -X POST -H "Accept:application/json" -H "Content-Type:application/json" --data @/tmp/register-postgres.json http://localhost:8083/connectors
curl http://localhost:8083/connectors
curl http://localhost:8083/connectors/del1ver-postgres-cdc/status


docker compose up -d clickhouse
docker exec -it cdc-clickhouse-1 clickhouse-client
