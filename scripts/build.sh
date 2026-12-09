#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

ros_setup="/opt/ros/jazzy/setup.bash"
if [[ ! -f "$ros_setup" ]]; then
  printf 'ROS 2 Jazzy setup not found at %s\n' "$ros_setup" >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$ros_setup"
if ! command -v colcon >/dev/null 2>&1; then
  printf 'colcon is required; install it in the ROS 2 Jazzy environment.\n' >&2
  exit 1
fi

colcon build --symlink-install "$@"
