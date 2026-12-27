# Docker images

This repository contains small-purpose container images and runtime guidance.

## Images

| Image | Purpose | Important details |
| --- | --- | --- |
| Ubuntu base | Minimal Ubuntu base image | amd64 and arm64; supports `jammy`, `noble`, and `resolute`; includes APT, `bash`, `curl`, `wget`, Ubuntu keyring, and CA certificates. |
| Ubuntu DinD | Docker CLI and daemon in one container | Docker 29.10.2; requires elevated container privileges for the daemon. TLS is enabled by default. |
| `nsenter` | Run the util-linux `nsenter` utility | Statically linked; version 2.42.4. |
| Alpine | Minimal Alpine root filesystem | Official Alpine minirootfs for x86_64 and aarch64. |
| OpenSSH | Ubuntu OpenSSH server | Listens on port 22; supply authorized keys and rotate host keys appropriately. |
| OpenLDAP | Ubuntu OpenLDAP server | Requires `LDAP_ROOTPASS` at every startup; it is used during first-time initialization. TLS is not configured by this image. |
| Ansible | Ansible test/development container | Ubuntu Resolute with systemd, Ansible, and ansible-lint. This is intentionally larger than the minimal runtime images. |

## Usage and configuration

### DinD

DinD runs a Docker daemon and normally needs `--privileged`. Keep TLS enabled
and restrict access to the generated client certificates:

```sh
docker network create dind-net
docker run -d --privileged --name dind --network dind-net \
  -e DOCKER_TLS_CERTDIR=/certs \
  -v dind-certs:/certs/client \
  -v dind-data:/var/lib/docker \
  quay.io/sreejithp/ubuntu:noble-dind-latest
```

Mount the same client-certificate volume into a trusted client container and
connect to `tcp://dind:2376` with `DOCKER_TLS_VERIFY=1` and
`DOCKER_CERT_PATH=/certs/client`. Do not share that volume with untrusted
containers. Setting `DOCKER_TLS_CERTDIR` to an empty value explicitly disables
TLS and exposes an unauthenticated daemon on port 2375; use that only on an
isolated, trusted network. Access to a Docker daemon is effectively privileged
access to its host.

### OpenLDAP

There is no default administrator password. Supply a non-empty `LDAP_ROOTPASS`
through your orchestrator's secret mechanism. For a first run, mount persistent
volumes for both the LDAP configuration and database:

```sh
docker run --rm \
  --env LDAP_ROOTPASS \
  --env LDAP_DOMAIN=example.org \
  --env LDAP_ORGANISATION="Example Org" \
  -v ldap-config:/etc/ldap/slapd.d \
  -v ldap-data:/var/lib/ldap \
  -p 127.0.0.1:389:389 \
  quay.io/sreejithp/openldap:resolute-latest \
  /etc/service/slapd/run
```

The image initializes slapd only when `/var/lib/ldap/docker_bootstrapped` is
absent. Keep both volumes when replacing the container; deleting the data
volume causes a fresh initialization. The image starts slapd with
`ldap:///` (unencrypted LDAP on port 389). Although port 636 is declared in the
image metadata, LDAPS is not configured. Do not expose LDAP to untrusted
networks without adding a TLS configuration or placing it behind an
appropriately secured service.

### OpenSSH

The image listens on port 22 and does not configure a root password or create
another login user. Provide root's `/root/.ssh/authorized_keys` through a
read-only mount and publish the port only where needed. Instances currently
share the image's SSH host keys; replace them per instance before relying on
host-key identity.

### Ansible

The image runs systemd by default and includes the local Ansible inventory at
`/etc/ansible/hosts`. It is intended for test/development workflows that need
systemd, not for a small production runtime image. Running systemd in a
container may require host-specific cgroup and privilege configuration.

### `nsenter`

The image's entrypoint is the statically linked `nsenter` executable. Pass the
desired `nsenter` options and command after the image name. Joining host
namespaces requires appropriate host namespace access and privileges; grant
only the specific access needed by the task.

## Size and security notes

- DinD requires privileged access; only run it where that elevated access is
  acceptable.
- OpenLDAP does not configure TLS. Keep it on a trusted network or provide TLS
  through a suitable front end.
- OpenSSH host keys are currently created before deployment. Regenerate them
  per instance so separate containers do not share the same host identity.
- Image tags such as `latest` can change over time. Prefer versioned tags when
  repeatability matters, and keep deployed images current with security fixes.
- The Ansible image includes systemd and is intended for development/testing,
  not for a small production runtime.
