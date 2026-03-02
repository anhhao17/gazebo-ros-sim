#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PX4_DIR="$ROOT_DIR/PX4-Autopilot"
IMAGE="${PX4_DOCKER_IMAGE:-px4-sim-harmonic:latest}"
HEADLESS=0
CPU_ONLY=0
SIM_TARGET="${PX4_SIM_TARGET:-gz_x500}"

if [[ "${1:-}" == "--cpu-only" ]]; then
  CPU_ONLY=1
  shift
fi

if [[ "${1:-}" == "--headless" ]]; then
  HEADLESS=1
fi

if [[ ! -d "$PX4_DIR" ]]; then
  echo "PX4 directory not found: $PX4_DIR" >&2
  echo "Run ./scripts/bootstrap_px4_docker.sh first." >&2
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is required but not found." >&2
  exit 1
fi

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "Docker image not found: $IMAGE" >&2
  echo "Run ./scripts/bootstrap_px4_docker.sh first." >&2
  exit 1
fi

GPU_ARGS=()
if [[ "$CPU_ONLY" -eq 0 ]] && command -v nvidia-smi >/dev/null 2>&1; then
  GPU_ARGS+=(--gpus all)
  GPU_ARGS+=(-e NVIDIA_VISIBLE_DEVICES=all)
  GPU_ARGS+=(-e NVIDIA_DRIVER_CAPABILITIES=all)
  echo "NVIDIA GPU detected: enabling Docker GPU passthrough."
elif [[ "$CPU_ONLY" -eq 1 ]]; then
  echo "CPU-only mode enabled."
else
  echo "No NVIDIA GPU detected: running CPU-only."
fi

if [[ "$HEADLESS" -eq 1 ]]; then
  echo "Running headless PX4 SITL + Gazebo ($SIM_TARGET)"
  exec docker run --rm -it \
    --name px4-sitl \
    --network host \
    "${GPU_ARGS[@]}" \
    -v "$PX4_DIR:/src/PX4-Autopilot" \
    -w /src/PX4-Autopilot \
    "$IMAGE" \
    bash -lc "git config --global --add safe.directory '*' \
      && git config --global --add safe.directory /src/PX4-Autopilot \
      && if [ -d build/px4_sitl_default ] && ! ninja -C build/px4_sitl_default -t targets all | grep -q '^${SIM_TARGET}:'; then rm -rf build/px4_sitl_default; fi \
      && make px4_sitl ${SIM_TARGET} HEADLESS=1"
fi

if [[ -z "${DISPLAY:-}" ]]; then
  echo "DISPLAY is not set. Use --headless or run from an X11 session." >&2
  exit 1
fi

XAUTH_FILE="/tmp/.docker.xauth"
if [[ ! -f "$XAUTH_FILE" ]]; then
  touch "$XAUTH_FILE"
  xauth nlist "$DISPLAY" | sed -e 's/^..../ffff/' | xauth -f "$XAUTH_FILE" nmerge - || true
fi

xhost +SI:localuser:root >/dev/null 2>&1 || true

echo "Running PX4 SITL + Gazebo GUI ($SIM_TARGET)"
exec docker run --rm -it \
  --name px4-sitl \
  --network host \
  "${GPU_ARGS[@]}" \
  -e DISPLAY="$DISPLAY" \
  -e XAUTHORITY=/tmp/.docker.xauth \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  -v "$XAUTH_FILE:/tmp/.docker.xauth:rw" \
  -v "$PX4_DIR:/src/PX4-Autopilot" \
  -w /src/PX4-Autopilot \
  "$IMAGE" \
  bash -lc "git config --global --add safe.directory '*' \
    && git config --global --add safe.directory /src/PX4-Autopilot \
    && if [ -d build/px4_sitl_default ] && ! ninja -C build/px4_sitl_default -t targets all | grep -q '^${SIM_TARGET}:'; then rm -rf build/px4_sitl_default; fi \
    && make px4_sitl ${SIM_TARGET}"
