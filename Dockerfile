FROM bitnami/mongodb-exporter:0.36.0

ADD ./run.sh /opt/
USER root
RUN chmod +x /opt/run.sh

USER 1001

