ARG FROM=quay.io/sreejithp/ubuntu:resolute
FROM ${FROM} AS builder

ARG TIMEZONE=America/Chicago
ARG UTIL_LINUX_VER=2.40.3
ARG UBUNTU_RELEASE=resolute

RUN set -eux; \
    . /etc/os-release; test "$VERSION_CODENAME" = "$UBUNTU_RELEASE"; \
    ln -snf /usr/share/zoneinfo/$TIMEZONE /etc/localtime && echo $TIMEZONE > /etc/timezone; \
    apt-get update && apt-get dist-upgrade -y && \
    apt-get install -yq apt-utils git make gcc gettext autopoint bison libtool automake pkg-config flex libsqlite3-dev asciidoctor po4a \
    && apt-get autoremove -y --purge && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /code

# download util-linux sources
ADD https://git.kernel.org/pub/scm/utils/util-linux/util-linux.git/snapshot/util-linux-${UTIL_LINUX_VER}.tar.gz .
RUN tar -xf util-linux-${UTIL_LINUX_VER}.tar.gz && mv util-linux-${UTIL_LINUX_VER} util-linux

# make static version
WORKDIR /code/util-linux
RUN ./autogen.sh && ./configure
RUN make LDFLAGS="--static" nsenter

# Final image
FROM scratch

COPY --from=builder /code/util-linux/nsenter /

ENTRYPOINT ["/nsenter"]
