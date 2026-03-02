#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f /etc/os-release ]]; then
  echo "Cannot determine OS." >&2
  exit 1
fi

. /etc/os-release
if [[ "${ID:-}" != "ubuntu" ]]; then
  echo "Native script is only for Ubuntu. Current ID=$ID" >&2
  exit 1
fi

if [[ "${VERSION_ID:-}" != "22.04" && "${VERSION_ID:-}" != "24.04" ]]; then
  echo "Recommended Ubuntu versions: 22.04 or 24.04. Current: $VERSION_ID" >&2
fi

sudo apt update
sudo apt install -y git python3-pip python3-jinja2 python3-jsonschema python3-psutil \
  python3-numpy python3-empy python3-toml python3-setuptools python3-wheel \
  ninja-build exiftool unzip default-jre libxml2-utils

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PX4_DIR="$ROOT_DIR/PX4-Autopilot"

if [[ ! -d "$PX4_DIR/.git" ]]; then
  git clone https://github.com/PX4/PX4-Autopilot.git "$PX4_DIR"
fi

git -C "$PX4_DIR" submodule update --init --recursive

# Official PX4 dependency setup script (prompts and apt installs).
bash "$PX4_DIR/Tools/setup/ubuntu.sh" --no-nuttx

echo "Native setup complete. Run: cd $PX4_DIR && make px4_sitl gz_x500"
