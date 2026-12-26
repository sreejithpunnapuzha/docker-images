ARG FROM=quay.io/sreejithp/ubuntu:resolute
FROM ${FROM}

ARG UBUNTU_RELEASE=resolute

RUN echo "deb https://archive.ubuntu.com/ubuntu ${UBUNTU_RELEASE} main restricted universe multiverse" > /etc/apt/sources.list; \
echo "deb https://archive.ubuntu.com/ubuntu ${UBUNTU_RELEASE}-updates main restricted universe multiverse" >> /etc/apt/sources.list; \
echo "deb https://archive.ubuntu.com/ubuntu ${UBUNTU_RELEASE}-backports main restricted universe multiverse" >> /etc/apt/sources.list; \
echo "deb https://security.ubuntu.com/ubuntu ${UBUNTU_RELEASE}-security main restricted universe multiverse" >> /etc/apt/sources.list; \
apt-get update && apt-get dist-upgrade -y && \
LC_ALL=C DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends slapd ldap-utils && \
apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Default configuration: can be overridden at the docker command line
ENV LDAP_ORGANISATION="Aastha Inc."
ENV LDAP_DOMAIN=aastha.inc

EXPOSE 389 636

RUN mkdir -p /etc/service/slapd
ADD slapd.sh /etc/service/slapd/run

# To store config outside the container, mount /etc/ldap/slapd.d as a data volume.
# To store data outside the container, mount /var/lib/ldap as a data volume.
VOLUME /etc/ldap/slapd.d /var/lib/ldap
