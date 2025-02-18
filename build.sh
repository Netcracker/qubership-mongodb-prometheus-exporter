#!/usr/bin/env bash
set -e

docker build -t mongodb-exporter .
for id in $DOCKER_NAMES
do
    docker tag mongodb-exporter $id
done
