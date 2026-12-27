# syntax=docker/dockerfile:1

FROM ghcr.io/linuxserver/baseimage-alpine:3.24

# set version label
ARG BUILD_DATE
ARG VERSION
ARG SEALSKIN_VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"
ENV HOME=/config

# install software
RUN \
  echo "**** install packages ****" && \
  apk add --no-cache \
    caddy \
    hwdata-pci \
    openssl \
    tailscale && \
  echo "**** install cloudflared ****" && \
  curl -fo \
    /usr/local/bin/cloudflared -L \
    "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64" && \
  chmod +x /usr/local/bin/cloudflared && \
  echo "**** install sealskin ****" && \
  if [ -z ${SEALSKIN_VERSION+x} ]; then \
    SEALSKIN_VERSION=$(curl -sX GET "https://api.github.com/repos/selkies-project/sealskin/releases/latest" \
    | jq -r '.tag_name'); \
  fi && \
  SEALSKIN_URL=$(curl -sX GET "https://api.github.com/repos/selkies-project/sealskin/releases/tags/${SEALSKIN_VERSION}" \
    | jq -r '.assets[].browser_download_url | select(test("/sealskin-server-v[^/]*-linux-x86_64\\.tar\\.gz$"))') && \
  curl -fo \
    /tmp/sealskin.tar.gz -L \
    "${SEALSKIN_URL}" && \
  mkdir -p /app/sealskin && \
  tar xf \
    /tmp/sealskin.tar.gz -C \
    /app/sealskin/ --strip-components=1 && \
  echo "**** cleanup ****" && \
  printf "Linuxserver.io version: ${VERSION}\nBuild-date: ${BUILD_DATE}" > /build_version && \
  rm -rf \
    /tmp/*

# add local files
COPY root/ /

# ports and volumes
EXPOSE 8000 8443
VOLUME /config /storage
