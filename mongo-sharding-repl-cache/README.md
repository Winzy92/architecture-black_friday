# pymongo-api

## Как запустить

Очищаем данные если есть

```shell
docker compose down -v
```

Запускаем mongodb и приложение

```shell
docker compose up -d
```

Инициализация Config Server

```shell
docker compose exec -T configSrv mongosh --port 27019 --eval "rs.initiate({_id:'configSrv',configsvr:true,members:[{_id:0,host:'configSrv:27019'}]})"
```

Инициализация для shard1

```shell
docker compose exec -T shard1-1 mongosh --port 27018 --eval "rs.initiate({_id:'shard1', members:[{_id:0,host:'shard1-1:27018'}, {_id:1,host:'shard1-2:27018'}, {_id:2,host:'shard1-3:27018'}]})"
```

Инициализация для shard2

```shell
docker compose exec -T shard2-1 mongosh --port 27020 --eval "rs.initiate({_id:'shard2', members:[{_id:0,host:'shard2-1:27020'}, {_id:1,host:'shard2-2:27020'}, {_id:2,host:'shard2-3:27020'}]})"
```

Добавляем шарды и реплики в БД заполняем данными

```shell
./scripts/init-sharding-repl.sh
```

Общее количество документов

```shell
docker compose exec -T mongos_router mongosh --port 27017 --eval "db.getSiblingDB('somedb').helloDoc.estimatedDocumentCount()"
```

Проверка документов на shard1

```shell
docker compose exec -T shard1-1 mongosh --port 27018 --quiet --eval "db.getSiblingDB('somedb').helloDoc.estimatedDocumentCount()"
```

Проверка документов на shard2

```shell
docker compose exec -T shard2-1 mongosh --port 27020 --quiet --eval "db.getSiblingDB('somedb').helloDoc.estimatedDocumentCount()"
```

Создание кластера Redis

```shell
docker exec -it redis_1 redis-cli --cluster create redis_1:6379 redis_2:6379 redis_3:6379 redis_4:6379 redis_5:6379 redis_6:6379 --cluster-replicas 1
```

Проверка кластера Redis
```shell
docker exec -it redis_1 redis-cli cluster info
```

Настройка подключения к Redis

```text
REDIS_URL=redis://redis_1:6379
```