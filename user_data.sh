#!/bin/bash
set -euo pipefail

# The workflow supplies RUNNER_URL, RUNNER_TOKEN, RUNNER_NAME and RUNNER_ARCHIVE.
export DEBIAN_FRONTEND=noninteractive
apt-get -o Acquire::Retries=3 update
apt-get -o Acquire::Retries=3 install -y curl unzip openjdk-17-jdk ffmpeg

install -d -o ubuntu -g ubuntu /home/ubuntu/actions-runner
cd /home/ubuntu/actions-runner
curl -fsSL --retry 3 "$RUNNER_ARCHIVE" -o runner.tar.gz
sudo -u ubuntu tar xzf runner.tar.gz
sudo -Hu ubuntu ./config.sh --url "$RUNNER_URL" --token "$RUNNER_TOKEN" \
  --name "$RUNNER_NAME" --labels "$RUNNER_NAME" --unattended --ephemeral

echo 'JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64' >> .env
./svc.sh install ubuntu
./svc.sh start
