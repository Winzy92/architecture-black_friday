# pymongo-api

## Как запустить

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
docker compose exec -T shard1 mongosh --port 27018 --eval "rs.initiate({_id:'shard1', members:[{_id:0,host:'shard1:27018'}]})"
```

Инициализация для shard2

```shell
docker compose exec -T shard2 mongosh --port 27020 --eval "rs.initiate({_id:'shard2', members:[{_id:0,host:'shard2:27020'}]})"
```
Добавляем шарды в БД заполняем данными

```shell
./scripts/init-sharding.sh
```

Общее количество документов

```shell
docker compose exec -T mongos_router mongosh --port 27017 --quiet --eval "db.getSiblingDB('somedb').helloDoc.count()"
```

Проверка документов на shard1

```shell
docker compose exec -T shard1 mongosh --port 27018 --quiet --eval "db.getSiblingDB('somedb').helloDoc.count()"
```

Проверка документов на shard2

```shell
docker compose exec -T shard2 mongosh --port 27020 --quiet --eval "db.getSiblingDB('somedb').helloDoc.count()"
```