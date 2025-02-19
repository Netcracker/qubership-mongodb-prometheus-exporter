# Use the bitnami/mongodb-exporter:0.36.0 image as the base image
FROM bitnami/mongodb-exporter:0.36.0

# Install dependencies: openssl, ca-certificates, curl, jq, bash
USER root
RUN apt-get update && apt-get install -y \
    openssl \
    ca-certificates \
    curl \
    jq \
    bash \
    && rm -rf /var/lib/apt/lists/*
ADD ./run.sh /opt/
RUN chmod +x /opt/run.sh

USER 1001

