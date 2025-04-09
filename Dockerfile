# Use the official Alpine image
FROM alpine:3.20.2

# Define an argument for architecture
ARG TARGETARCH

# Update the APK repositories to use the official Alpine repository
RUN echo 'http://dl-cdn.alpinelinux.org/alpine/edge/main' > /etc/apk/repositories \
    && apk add --no-cache openssl ca-certificates curl jq bash

# Download the MongoDB exporter based on the architecture (amd64 or arm64)
RUN if [ "${TARGETARCH}" = "amd64" ]; then \
        wget -qO- https://github.com/percona/mongodb_exporter/releases/download/v0.36.0/mongodb_exporter-0.36.0.linux-amd64.tar.gz | tar xvzf - -C /opt/ --strip-components=1; \
    elif [ "${TARGETARCH}" = "arm64" ]; then \
        wget -qO- https://github.com/percona/mongodb_exporter/releases/download/v0.36.0/mongodb_exporter-0.36.0.linux-arm64.tar.gz | tar xvzf - -C /opt/ --strip-components=1; \
    else \
        echo "Unsupported architecture: ${TARGETARCH}"; \
        exit 1; \
    fi

# Add the run.sh script
ADD ./run.sh /opt/

# Make the run.sh script executable
RUN chmod +x /opt/run.sh

# Set the user to 1001
USER 1001
