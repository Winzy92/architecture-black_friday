#!/bin/bash
set -e

DB_NAME="somedb"
COLLECTION_NAME="helloDoc"

echo "=== Initialization sharding and replicas MongoDB ==="

docker compose exec -T mongos_router mongosh --port 27017 --quiet <<EOF
var shards = sh.status().shards;
if (!shards || shards.length === 0) {
    print('Adding shards...');
    try {
        sh.addShard('shard1/shard1-1:27018,shard1-2:27018,shard1-3:27018');
    } catch(e) { print('shard1 already added or error: ' + e); }
    try {
        sh.addShard('shard2/shard2-1:27020,shard2-2:27020,shard2-3:27020');
    } catch(e) { print('shard2 already added or error: ' + e); }
} else {
    print('Shards already added');
}
EOF

docker compose exec -T mongos_router mongosh --port 27017 --quiet <<EOF
try {
    sh.enableSharding("$DB_NAME");
} catch(e) {
    print('Database already sharded or error: ' + e);
}

try {
    sh.shardCollection("$DB_NAME.$COLLECTION_NAME", { name: "hashed" });
} catch(e) {
    print('Collection already sharded or error: ' + e);
}
EOF

docker compose exec -T mongos_router mongosh --port 27017 --quiet <<EOF
var db = db.getSiblingDB("$DB_NAME");
if (db.$COLLECTION_NAME.estimatedDocumentCount() === 0) {
    print("Inserting 1000 documents...");
    for (var i = 0; i < 1000; i++) {
        db.$COLLECTION_NAME.insert({ age: i, name: "ly" + i });
    }
} else {
    print("Documents already exist, skipping insert");
}
print("Total documents: " + db.$COLLECTION_NAME.estimatedDocumentCount());
EOF

echo "=== Initialization completed ==="
