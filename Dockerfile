#
# Dockerfile for naiveproxy-client
#

FROM alpine as source

ARG URL=https://api.github.com/repos/klzgrad/naiveproxy/releases/latest

WORKDIR /root

RUN set -ex \
    && if [ "$(uname -m)" == aarch64 ]; then \
           export PLATFORM='linux-arm64'; \
       elif [ "$(uname -m)" == x86_64 ]; then \
           export PLATFORM='linux-x64'; \
       fi \
    && apk add --update --no-cache curl \
    && wget -O naiveproxy.tar.xz $(curl -s $URL | grep browser_download_url | egrep -o 'http.+\.tar.xz' | grep -i "$PLATFORM") \
    && tar xvf naiveproxy.tar.xz --strip-components 1

FROM cgr.dev/chainguard/wolfi-base:latest
COPY --from=source /root/naive /usr/local/bin/naive
COPY config.json /etc/naive/config.json

RUN set -ex \
    && apk --update add --no-cache \
       ca-certificates tini \
    && rm -rf /tmp/* /var/cache/apk/*

WORKDIR /etc/naive/

EXPOSE 1080

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["naive"]
