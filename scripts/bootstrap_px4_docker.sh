#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PX4_DIR="$ROOT_DIR/PX4-Autopilot"
BASE_IMAGE="px4io/px4-dev-simulation-jammy:latest"
IMAGE="px4-sim-harmonic:latest"
DOCKERFILE="$ROOT_DIR/docker/px4-sim-harmonic.Dockerfile"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is required but not found." >&2
  exit 1
fi

if [[ ! -d "$PX4_DIR/.git" ]]; then
  echo "Cloning PX4-Autopilot into $PX4_DIR"
  git clone https://github.com/PX4/PX4-Autopilot.git "$PX4_DIR"
fi

echo "Initializing submodules"
git -C "$PX4_DIR" submodule update --init --recursive

echo "Pulling Docker base image: $BASE_IMAGE"
docker pull "$BASE_IMAGE"

echo "Building local simulation image: $IMAGE"
docker build -t "$IMAGE" -f "$DOCKERFILE" "$ROOT_DIR"

echo "Bootstrap complete. Next: ./scripts/run_px4_gazebo.sh"
