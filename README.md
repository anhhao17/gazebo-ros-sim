# PX4 + Gazebo Simulation Environment

This workspace provides a reproducible Docker-based setup to run PX4 SITL with Gazebo.

## Why Docker here?
- Host OS in this session is Debian 13 (PX4 SITL is primarily validated on Ubuntu).
- Scripts build a local image `px4-sim-harmonic:latest` (from PX4 jammy base) with Gazebo Harmonic deps for current PX4 `main`.

## Prerequisites
- Linux desktop with X11 (for Gazebo GUI)
- Docker installed and working
- Internet access to clone PX4 repo

## Quick start
1. Pull image (once):
   ```bash
   docker pull px4io/px4-dev-simulation-jammy:latest
   ```
2. Clone PX4 and init submodules:
   ```bash
   ./scripts/bootstrap_px4_docker.sh
   ```
   This also builds local Docker image `px4-sim-harmonic:latest`.
3. Launch Gazebo simulation (`x500`):
   ```bash
   ./scripts/run_px4_gazebo.sh
   ```
   On NVIDIA systems, the script auto-enables Docker GPU passthrough (`--gpus all`).

## What you should see
- PX4 SITL starts in terminal
- Gazebo opens with `x500` model

## Optional: headless run
```bash
./scripts/run_px4_gazebo.sh --headless
```

## Optional: force CPU-only
```bash
./scripts/run_px4_gazebo.sh --cpu-only
```

## Optional: choose another simulation target
```bash
PX4_SIM_TARGET=gz_x500_vision ./scripts/run_px4_gazebo.sh
```

## Optional: native Ubuntu setup
If you are on Ubuntu 22.04/24.04 and prefer native install, use:
```bash
./scripts/setup_native_ubuntu.sh
```
Then run from `PX4-Autopilot`:
```bash
make px4_sitl gz_x500
```

## Notes
- If GUI cannot open, check your X11 permissions (`xhost`) and Docker display mounts.
- If your network blocks GitHub, clone PX4 from a mirror and keep folder name `PX4-Autopilot`.
- If you previously saw `ninja: error: unknown target 'gz_x500'`, rerun `./scripts/bootstrap_px4_docker.sh` to rebuild the Harmonic image, then run `./scripts/run_px4_gazebo.sh` again.
