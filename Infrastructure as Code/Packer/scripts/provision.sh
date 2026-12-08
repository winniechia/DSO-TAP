#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends nginx

nginx -t

apt-get clean
rm -rf /var/lib/apt/lists/*

echo "DSO-TAP Packer provisioning completed."
