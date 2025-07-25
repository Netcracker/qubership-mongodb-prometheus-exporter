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

# Auth for HTTP endpoint (optional)
export HTTP_AUTH="$PROM_EXPORTER_USER:$PROM_EXPORTER_PASSWORD"

# MongoDB connection defaults
MONGO_MONITORING_USER="${MONGO_MONITORING_USER:-monitoring}"
MONGO_MONITORING_PASSWORD="${MONGO_MONITORING_PASSWORD:-monitoring}"
MONGOS_URI="${MONGOS_URI:-mongodb://$MONGO_MONITORING_USER:$MONGO_MONITORING_PASSWORD@mongos:27017}"

# TLS config
TLS_ENABLED=${TLS_ENABLED:-false}
if [[ "$TLS_ENABLED" == "true" ]]; then
    MONGOS_URI="$MONGOS_URI/?tls=true&tlsCAFile=$TLS_ROOTCERT&tlsInsecure=true"
fi

# Start exporter only for mongos
echo "Starting Percona MongoDB Exporter for mongos at $MONGOS_URI"
exec /opt/mongodb_exporter \
  --mongodb.uri="$MONGOS_URI" \
  --compatible-mode \
  --collect-all \
  --mongodb.direct-connect=false \
  --web.listen-address=:9216