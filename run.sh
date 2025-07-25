#!/bin/bash
# Copyright 2024-2025 NetCracker Technology Corporation
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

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

if [[ ${TLS_ENABLED} = true ]]; then
	TLS_SUFFIX="?tls=true&tlsCAFile=${TLS_ROOTCERT}&tlsInsecure=true"
	MONGOS_URI="${MONGOS_URI}${TLS_SUFFIX}"
fi

# Parse JSON input
shard_members=$(echo "$MONGO_URI" | jq -r .shardMembers)
number_of_shards=$(echo "$shard_members" | jq -r 'length')
cnfrs_member=$(echo "$MONGO_URI" | jq -r .cnfrsMembers)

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
	echo "Starting exporter for config replica set at $cnfrs_member on port 9217"
	cnfrs_uri="mongodb://${MONGO_MONITORING_USER}:${MONGO_MONITORING_PASSWORD}@${cnfrs_member}"
	if [[ ${TLS_ENABLED} = true ]]; then
		cnfrs_uri="${cnfrs_uri}?tls=true&tlsCAFile=${TLS_ROOTCERT}&tlsInsecure=true"
	fi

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

		echo "Starting exporter for shard $shard on port $((port + i))"
		shard_uri="mongodb://${MONGO_MONITORING_USER}:${MONGO_MONITORING_PASSWORD}@${shard}"
		if [[ ${TLS_ENABLED} = true ]]; then
			shard_uri="${shard_uri}?tls=true&tlsCAFile=${TLS_ROOTCERT}&tlsInsecure=true"
		fi

		# Only set --direct-connect=false for mongos, not for shards!
		/opt/mongodb_exporter \
			--mongodb.uri="$shard_uri" \
			--compatible-mode \
			--collect-all \
			--web.listen-address=:$((port + i)) &
	done
else
	echo "Shard members list is empty"
fi

# Wait for background processes to avoid script exit
wait
