# Use the official Alpine image
FROM alpine:3.20.2

# Update the APK repositories to use the official Alpine repository
RUN echo 'http://dl-cdn.alpinelinux.org/alpine/edge/main' > /etc/apk/repositories \
    && apk add --no-cache openssl ca-certificates curl jq bash

# Download the MongoDB exporter from the official Percona GitHub releases
RUN wget -qO- https://github.com/percona/mongodb_exporter/releases/download/v0.36.0/mongodb_exporter-0.36.0.linux-amd64.tar.gz | tar xvzf - -C /opt/ --strip-components=1

# Add the run.sh script
ADD ./run.sh /opt/

# Make the run.sh script executable
RUN chmod +x /opt/run.sh

# Set the user to 1001
USER 1001
