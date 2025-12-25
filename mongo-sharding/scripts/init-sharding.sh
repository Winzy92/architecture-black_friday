#!/bin/bash

docker compose exec -T mongos_router mongosh --port 27017 --quiet <<EOF
var shards = sh.status().shards.map(s => s._id);
if (!shards.includes("shard1")) {
  print("Adding shard1...");
  sh.addShard("shard1/shard1:27018");
} else {
  print("shard1 already exists");
}

if (!shards.includes("shard2")) {
  print("Adding shard2...");
  sh.addShard("shard2/shard2:27020");
} else {
  print("shard2 already exists");
}

var dbs = sh.status().databases.map(d => d.name);
if (!dbs.includes("somedb")) {
  print("Enabling sharding for somedb...");
  sh.enableSharding("somedb");
} else {
  print("somedb already sharded");
}

var coll = sh.status().databases.find(d => d.name=="somedb");
var collSharded = coll ? coll.collections.some(c => c.name=="helloDoc") : false;
if (!collSharded) {
  print("Sharding collection helloDoc...");
  sh.shardCollection("somedb.helloDoc", { "name": "hashed" });
} else {
  print("helloDoc already sharded");
}

db = db.getSiblingDB("somedb")

if (db.helloDoc.countDocuments() === 0) {
  for (var i = 0; i < 1000; i++) {
    db.helloDoc.insert({ age: i, name: "ly" + i });
  }
}

print("Total documents inserted: " + db.helloDoc.countDocuments())

EOF

