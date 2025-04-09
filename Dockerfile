# Use the bitnami/mongodb-exporter:0.36.0 image as the base image
FROM percona/mongodb_exporter:0.36-arm64v8

# Install dependencies: openssl, ca-certificates, curl, jq, bash
USER root
RUN apt-get update && apt-get install -y \
    openssl \
    ca-certificates \
    curl \
    jq \
    bash \
    && rm -rf /var/lib/apt/lists/*

# Add your custom run.sh script to the /opt directory
ADD ./run.sh /opt/

# Make the script executable
RUN chmod +x /opt/run.sh

# Switch to the non-root user (if needed)
USER 1001
