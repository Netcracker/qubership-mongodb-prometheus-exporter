# Use the percona/mongodb_exporter:0.36 as the base image
FROM percona/mongodb_exporter:0.36 as base

# Switch to root user to install dependencies
#USER root

# Install dependencies: openssl, ca-certificates, curl, jq, bash
RUN apt-get update && apt-get install -y \
    openssl \
    ca-certificates \
    curl \
    jq \
    bash \
    && rm -rf /var/lib/apt/lists/*

# Ensure that /bin/sh exists and is linked correctly (if not already)
RUN ln -s /bin/bash /bin/sh || true  # In case /bin/sh is already missing or broken

# Add your custom run.sh script to the /opt directory
ADD ./run.sh /opt/

# Make the script executable
RUN chmod +x /opt/run.sh

# Switch back to the non-root user (if needed)
USER 1001

# Define the default command
CMD ["/opt/run.sh"]
