# docker-images
This repository contains various docker image build scripts and docker files for ubuntu based images that i use mostly.

Following are the images that can be build using this repo
1. base images
2. DIND
3. nsenter
4. alpine
5. openssh server

## Ubuntu base image

On an Ubuntu host with the Universe repository enabled, build and push an amd64
base image with:

```sh
sudo ./baseimage/create-baseimage <jammy|noble|resolute> <registry> <user> <password>
```

The script installs `mmdebstrap` and Podman, bootstraps the release with its
updates and security repositories, and pushes the image to the specified registry.
