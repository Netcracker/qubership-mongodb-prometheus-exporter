FROM bitnami/mongodb-exporter:0.36.0


RUN apk add --no-cache openssl ca-certificates curl jq bash
ADD ./run.sh /opt/
USER root
RUN chmod +x /opt/run.sh

USER 1001

