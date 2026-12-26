ARG FROM=quay.io/sreejithp/ubuntu:resolute
FROM ${FROM}

ARG UBUNTU_RELEASE=resolute

RUN echo "deb https://archive.ubuntu.com/ubuntu ${UBUNTU_RELEASE} main restricted universe multiverse" > /etc/apt/sources.list; \
echo "deb https://archive.ubuntu.com/ubuntu ${UBUNTU_RELEASE}-updates main restricted universe multiverse" >> /etc/apt/sources.list; \
echo "deb https://archive.ubuntu.com/ubuntu ${UBUNTU_RELEASE}-backports main restricted universe multiverse" >> /etc/apt/sources.list; \
echo "deb https://security.ubuntu.com/ubuntu ${UBUNTU_RELEASE}-security main restricted universe multiverse" >> /etc/apt/sources.list; \
apt-get update && apt-get dist-upgrade -y && \
apt-get install -y --no-install-recommends openssh-server openssh-client && \
apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN mkdir /var/run/sshd; \
    mkdir /root/.ssh; \
    ssh-keygen -A; \
    chmod 0700 /root/.ssh; \
    sed 's@session\s*required\s*pam_loginuid.so@session optional pam_loginuid.so@g' -i /etc/pam.d/sshd

EXPOSE 22

CMD ["/usr/sbin/sshd","-D", "-e"]
