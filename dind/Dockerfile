ARG FROM=quay.io/sreejithp/ubuntu:resolute
FROM ${FROM}

ARG UBUNTU_RELEASE=resolute

RUN set -eux; \
	. /etc/os-release; test "$VERSION_CODENAME" = "$UBUNTU_RELEASE"; \
	apt-get update && apt-get dist-upgrade -y && \
	apt-get install -y --no-install-recommends wget ca-certificates openssh-client e2fsprogs iptables openssl xfsprogs xz-utils pigz libseccomp2 && \
	apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/*

ENV DOCKER_CHANNEL=stable
ENV DOCKER_VERSION=29.10.2
ARG TARGETARCH
# https://github.com/docker/docker/tree/master/hack/dind
ENV DIND_COMMIT=8d9e3502aba39127e4d12196dae16d306f76993d

RUN set -eux; \
	case "$TARGETARCH" in amd64) dockerArch=x86_64 ;; arm64) dockerArch=aarch64 ;; *) echo >&2 "Unsupported architecture: $TARGETARCH"; exit 1 ;; esac; \
	if ! wget -O docker.tgz "https://download.docker.com/linux/static/${DOCKER_CHANNEL}/${dockerArch}/docker-${DOCKER_VERSION}.tgz"; then \
	echo >&2 "error: failed to download 'docker-${DOCKER_VERSION}' from '${DOCKER_CHANNEL}' for '${dockerArch}'"; \
	exit 1; \
	fi; \
	tar --extract \
	--file docker.tgz \
	--strip-components 1 \
	--directory /usr/local/bin/ \
	; \
	rm docker.tgz; \
	dockerd --version; \
	docker --version; \
	addgroup --system dockremap; \
	adduser --system --ingroup dockremap dockremap; \
	echo 'dockremap:165536:65536' >> /etc/subuid; \
	echo 'dockremap:165536:65536' >> /etc/subgid; \
	wget -O /usr/local/bin/dind "https://raw.githubusercontent.com/moby/moby/${DIND_COMMIT}/hack/dind"; \
	chmod +x /usr/local/bin/dind

COPY modprobe.sh /usr/local/bin/modprobe
COPY docker-entrypoint.sh /usr/local/bin/
COPY dockerd-entrypoint.sh /usr/local/bin/

ENV DOCKER_TLS_CERTDIR=/certs
RUN mkdir /certs /certs/client && chmod 1777 /certs /certs/client

VOLUME /var/lib/docker
EXPOSE 2375 2376

ENTRYPOINT ["dockerd-entrypoint.sh"]
CMD []
