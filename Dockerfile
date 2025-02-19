# Use the bitnami/mongodb-exporter:0.36.0 image as the base image
FROM bitnami/mongodb-exporter:0.36.0

# Install dependencies: openssl, ca-certificates, curl, jq, bash
ADD ./run.sh /opt/

USER root
RUN chmod +x /opt/run.sh
RUN apt-get update && apt-get install -y \
    openssl \
    ca-certificates \
    curl \
    jq \
    bash \
    && rm -rf /var/lib/apt/lists/*

USER 1001

