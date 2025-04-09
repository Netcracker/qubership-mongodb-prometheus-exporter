# Use the percona/mongodb_exporter:0.36 as the base image
FROM percona/mongodb_exporter:0.36 as base

# Switch to root user to install dependencies
USER root

# Install necessary dependencies
RUN apt-get update && apt-get install -y \
    openssl \
    ca-certificates \
    curl \
    jq \
    bash \
    coreutils \
    && rm -rf /var/lib/apt/lists/*

# Add your custom run.sh script to the /opt directory and make it executable
ADD ./run.sh /opt/
RUN chmod +x /opt/run.sh

# Switch back to the non-root user (if needed)
USER 1001

# Define the default command
CMD ["/opt/run.sh"]
