# Stage 1: Build stage
FROM alpine:3.18 as build-stage

# Install necessary dependencies to build the application
RUN apk update && apk add --no-cache \
    bash \
    openssl \
    ca-certificates \
    curl \
    jq \
    && rm -rf /var/cache/apk/*

RUN which bash
RUN which curl
RUN which jq
RUN which ssl
RUN which certs

# Stage 2: Final image with Percona MongoDB exporter
FROM percona/mongodb_exporter:0.36.0

# Switch to root user for installing dependencies
USER root

# Copy the necessary binaries/libraries from the build stage
COPY --from=build-stage /bin/bash /usr/bin/bash
COPY --from=build-stage /bin/bash /bin/bash
COPY --from=build-stage /usr/bin/curl /usr/bin/curl
COPY --from=build-stage /usr/bin/jq /usr/bin/jq
COPY --from=build-stage /usr/lib/ssl /usr/lib/ssl
COPY --from=build-stage /etc/ssl/certs /etc/ssl/certs

# Add your custom run.sh script to the /opt directory
ADD ./run.sh /opt/

# Make the script executable
RUN chmod +x /opt/run.sh

# Switch to the non-root user (if needed)
USER 1001

# Optionally, set the entrypoint (if applicable)
# ENTRYPOINT ["/opt/run.sh"]
