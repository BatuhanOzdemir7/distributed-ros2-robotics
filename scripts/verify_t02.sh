#!/usr/bin/env bash
# Build and validate the T02 shared ROS 2 interface contract.

set -euo pipefail

failures=0
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

pass() {
  printf '[PASS] %s\n' "$1"
}

fail() {
  printf '[FAIL] %s\n' "$1"
  failures=$((failures + 1))
}

if ! cd "$repo_root"; then
  printf '[FAIL] Cannot enter repository root: %s\n' "$repo_root"
  exit 1
fi

if [[ -r /opt/ros/jazzy/setup.bash ]] && source /opt/ros/jazzy/setup.bash; then
  pass 'Sourced /opt/ros/jazzy/setup.bash'
else
  fail 'ROS 2 Jazzy setup file is available and can be sourced'
fi

if [[ "${ROS_DISTRO:-}" == jazzy ]]; then
  pass 'ROS_DISTRO is jazzy'
else
  fail "ROS_DISTRO is jazzy (got ${ROS_DISTRO:-unset})"
fi

verify_dir=''
build_ok=0
install_ok=0
if verify_dir="$(mktemp -d "${TMPDIR:-/tmp}/verify_t02.XXXXXX")"; then
  trap 'rm -rf -- "$verify_dir"' EXIT
  if command -v colcon >/dev/null 2>&1; then
    if colcon --log-base "$verify_dir/log" build \
      --base-paths "$repo_root/src" \
      --packages-select robot_interfaces \
      --build-base "$verify_dir/build" \
      --install-base "$verify_dir/install" \
      --symlink-install --event-handlers console_direct+; then
      pass 'colcon build --packages-select robot_interfaces'
      build_ok=1
    else
      fail 'colcon build --packages-select robot_interfaces'
    fi
  else
    fail 'colcon is installed'
  fi
else
  fail 'Create temporary Colcon workspace'
fi

if [[ $build_ok -eq 1 && -r "$verify_dir/install/setup.bash" ]] \
  && source "$verify_dir/install/setup.bash"; then
  pass 'Sourced generated install/setup.bash'
  install_ok=1
else
  fail 'Generated install/setup.bash exists and can be sourced'
fi

interface_tokens=(
  NOMINAL
  DEGRADED
  SAFE_STOP
  RECOVERY
  header
  state
  previous_state
  speed_scale
  e_stop_active
  active_fault_code
  reason
  unhealthy_modules
)
if [[ $install_ok -eq 1 ]] \
  && interface_output="$(ros2 interface show robot_interfaces/msg/SystemState 2>&1)"; then
  pass 'ros2 interface show robot_interfaces/msg/SystemState'
  for token in "${interface_tokens[@]}"; do
    if grep -Fq -- "$token" <<<"$interface_output"; then
      pass "SystemState contains: $token"
    else
      fail "SystemState contains: $token"
    fi
  done
else
  fail 'ros2 interface show robot_interfaces/msg/SystemState'
  for token in "${interface_tokens[@]}"; do
    fail "SystemState contains: $token (build prerequisite failed)"
  done
fi

if [[ $install_ok -eq 1 ]] && python3 - <<'PY'
from robot_interfaces.msg import SystemState

expected = {
    "NOMINAL": 0,
    "DEGRADED": 1,
    "SAFE_STOP": 2,
    "RECOVERY": 3,
}
for name, value in expected.items():
    assert getattr(SystemState, name) == value, (name, getattr(SystemState, name))

message = SystemState()
assert isinstance(message, SystemState)
print("Generated Python message imports; constants and default instance are valid")
PY
then
  pass 'Python SystemState import, constants, and default instance'
else
  fail 'Python SystemState import, constants, and default instance'
fi

interfaces_doc="$repo_root/docs/interfaces.md"
if [[ -f "$interfaces_doc" ]]; then
  pass 'docs/interfaces.md exists'
else
  fail 'docs/interfaces.md exists'
fi

required_topics=(
  /scan
  /camera/image_raw/compressed
  /odom
  /imu
  /perception/obstacles
  /map
  /tf
  /tf_static
  /localization/pose
  /plan
  /cmd_vel_nav
  /cmd_vel
  /system/state
  /heartbeat/
  /diagnostics
)
for topic in "${required_topics[@]}"; do
  if [[ -f "$interfaces_doc" ]] && grep -Fq -- "$topic" "$interfaces_doc"; then
    pass "Interface contract contains: $topic"
  else
    fail "Interface contract contains: $topic"
  fi
done

if [[ $failures -eq 0 ]]; then
  pass 'T02 verification completed'
  exit 0
fi

printf '[FAIL] T02 verification completed with %d failed check(s)\n' "$failures"
exit 1
