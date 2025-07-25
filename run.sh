#!/bin/bash
set -e

if [[ ! -z $DEBUG ]] && [[ ! -z ${DEBUG+x} ]]; then
    set -x
fi

export HTTP_AUTH="$PROM_EXPORTER_USER:$PROM_EXPORTER_PASSWORD"

EXPORT_MONGOS="${EXPORT_MONGOS:-true}"
MONGO_MONITORING_USER="${MONGO_MONITORING_USER:-monitoring}"
MONGO_MONITORING_PASSWORD="${MONGO_MONITORING_PASSWORD:-monitoring}"

MONGOS_URI="mongodb://${MONGO_MONITORING_USER}:${MONGO_MONITORING_PASSWORD}@mongos:27017"
TLS_ENABLED=${TLS_ENABLED:-false}
TLS_SUFFIX=""

if [[ ${TLS_ENABLED} == true ]]; then
    TLS_SUFFIX="&tls=true&tlsCAFile=${TLS_ROOTCERT}&tlsInsecure=true"
    MONGOS_URI="${MONGOS_URI}/?tls=true&tlsCAFile=${TLS_ROOTCERT}&tlsInsecure=true"
fi

# Parse MONGO_URI
shard_members=$(echo "$MONGO_URI" | jq -r .shardMembers)
number_of_shards=$(echo "$shard_members" | jq -r 'length')
cnfrs_member=$(echo "$MONGO_URI" | jq -r .cnfrsMembers)

# === Function to Detect Replica Set Name ===
detect_repl_set_name() {
    local uri=$1
    local tls=$2
    local tls_opts=""

    if [[ "$tls" == "true" ]]; then
        tls_opts="--tls --tlsCAFile=$TLS_ROOTCERT --tlsAllowInvalidCertificates"
    fi

    mongo_output=$(mongo "mongodb://${MONGO_MONITORING_USER}:${MONGO_MONITORING_PASSWORD}@$uri/admin" $tls_opts --quiet --eval 'db.runCommand({hello: 1}).setName')
    echo "$mongo_output"
}

# === Exporter for Mongos ===
if [[ $EXPORT_MONGOS == true ]]; then
    echo "Starting exporter for mongos"
    /opt/mongodb_exporter \
        --mongodb.uri="$MONGOS_URI" \
        --compatible-mode \
        --collect-all \
        --web.listen-address=:9216 \
        --mongodb.direct-connect=false &
fi

# === Exporter for Config Replica Set ===
if [[ $cnfrs_member != "" && $cnfrs_member != "null" ]]; then 
    echo "Detecting replica set name for config RS..."
    first_cnfrs_host=$(echo "$cnfrs_member" | cut -d',' -f1)
    repl_set_name=$(detect_repl_set_name "$first_cnfrs_host" "$TLS_ENABLED")

    echo "Replica set name for config RS: $repl_set_name"
    cnfrs_uri="mongodb://${MONGO_MONITORING_USER}:${MONGO_MONITORING_PASSWORD}@${cnfrs_member}/?replicaSet=${repl_set_name}${TLS_SUFFIX}"

    echo "Starting exporter for config replica set on port 9217"
    /opt/mongodb_exporter \
        --mongodb.uri="$cnfrs_uri" \
        --compatible-mode \
        --collect-all \
        --web.listen-address=:9217 &
else
    echo "Config RS members list is empty"
fi

# === Exporters for Each Shard Replica Set ===
if [[ $shard_members != "" && $shard_members != "null" ]]; then
    port=9218
    for ((i=0; i<number_of_shards; i++)); do
        shard=$(echo "$shard_members" | jq -r .[$i])
        if [[ -z "$shard" ]]; then
            echo "!! Couldn't get shard member from shard_members"
            exit 1
        fi

        echo "Detecting replica set name for shard $shard..."
        first_shard_host=$(echo "$shard" | cut -d',' -f1)
        shard_rs_name=$(detect_repl_set_name "$first_shard_host" "$TLS_ENABLED")

        echo "Replica set name for shard $i: $shard_rs_name"

        shard_uri="mongodb://${MONGO_MONITORING_USER}:${MONGO_MONITORING_PASSWORD}@${shard}/?replicaSet=${shard_rs_name}${TLS_SUFFIX}"

        echo "Starting exporter for shard $shard on port $((port + i))"
        /opt/mongodb_exporter \
            --mongodb.uri="$shard_uri" \
            --compatible-mode \
            --collect-all \
            --web.listen-address=:$((port + i)) &
    done
else
    echo "Shard members list is empty"
fi

wait
