ARG ALPINE_URL

FROM alpine:latest AS downloader
ARG ALPINE_URL
ARG ALPINE_VERSION
ARG TARGETARCH

RUN set -eux; \
    case "$TARGETARCH" in amd64) alpine_arch=x86_64 ;; arm64) alpine_arch=aarch64 ;; *) echo >&2 "Unsupported architecture: $TARGETARCH"; exit 1 ;; esac; \
    : "${ALPINE_VERSION:?ALPINE_VERSION is required}"; \
    wget -O /rootfs.tar.gz "https://dl-cdn.alpinelinux.org/alpine/latest-stable/releases/${alpine_arch}/alpine-minirootfs-${ALPINE_VERSION}-${alpine_arch}.tar.gz" \
    && mkdir /rootfs \
    && tar -xzf /rootfs.tar.gz -C /rootfs

FROM scratch

COPY --from=downloader /rootfs/ /

CMD ["/bin/sh"]