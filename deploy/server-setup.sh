#!/usr/bin/env bash
# One-time setup on the EC2 instance (Ubuntu):
#   scp -i lab1-key.pem deploy/server-setup.sh ubuntu@<IP>:~
#   ssh -i lab1-key.pem ubuntu@<IP> "bash server-setup.sh <dockerhub-username>"
# The image must already exist on Docker Hub (run the pipeline once first).
# containrrr/watchtower is archived and fails on Docker 29+, so the maintained fork is used.
set -euo pipefail

DOCKERHUB_USER="${1:?usage: server-setup.sh <dockerhub-username>}"
IMAGE="${DOCKERHUB_USER}/tri-lab1:latest"

if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker "$USER"
fi

sudo docker rm -f site watchtower >/dev/null 2>&1 || true

sudo docker run -d --name site -p 80:80 --restart unless-stopped "$IMAGE"

sudo docker run -d --name watchtower --restart unless-stopped \
  -v /var/run/docker.sock:/var/run/docker.sock \
  nickfedor/watchtower --interval 30 --cleanup

sudo docker ps
