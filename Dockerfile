FROM artifactorycn.netcracker.com:17064/alpine:3.20.2

RUN echo 'http://yumsrv03cn.netcracker.com/apk/alpine3.20/main/' > /etc/apk/repositories \
    && apk add --no-cache openssl ca-certificates curl jq bash

RUN wget -qO- https://artifactorycn.netcracker.com/nc.thirdparty.files/percona/mongodb_exporter/mongodb_exporter-0.36.0.linux-amd64.tar.gz | tar xvzf - -C /opt/  --strip-components=1

ADD ./run.sh /opt/
RUN chmod +x /opt/run.sh

USER 1001
