FROM bitnami/mongodb-exporter:0.36.0


RUN apt-get update && apt-get install -y openssl ca-certificates curl jq bash
ADD ./run.sh /opt/
USER root
RUN chmod +x /opt/run.sh

USER 1001

