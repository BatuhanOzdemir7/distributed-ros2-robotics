#!/usr/bin/env bash
# One-command T01 validation for a sourced ROS 2 Jazzy host or the project container.

set -o pipefail

failures=0
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

pass() {
  printf '[PASS] %s\n' "$1"
}

fail() {
  printf '[FAIL] %s\n' "$1"
  failures=$((failures + 1))
}

run_check() {
  local label="$1"
  shift
  if "$@"; then
    pass "$label"
  else
    fail "$label"
  fi
}

if ! cd "$repo_root"; then
  printf '[FAIL] Cannot enter repository root: %s\n' "$repo_root"
  exit 1
fi

verify_dir="$(mktemp -d "${TMPDIR:-/tmp}/verify_t01.XXXXXX")"
if [[ -z "$verify_dir" || ! -d "$verify_dir" ]]; then
  printf '[FAIL] Create temporary colcon workspace\n'
  exit 1
fi
verify_build_base="$verify_dir/build"
verify_install_base="$verify_dir/install"
verify_log_base="$verify_dir/log"
trap 'rm -rf -- "$verify_dir"' EXIT

stale_localization_markers=(
  "$repo_root/install/robot_localization/share/ament_index/resource_index/packages/robot_localization"
  "$repo_root/install/share/ament_index/resource_index/packages/robot_localization"
)
stale_localization_overlay=0
for marker in "${stale_localization_markers[@]}"; do
  if [[ -e "$marker" ]]; then
    stale_localization_overlay=1
  fi
done
if [[ $stale_localization_overlay -eq 0 ]]; then
  pass "No stale robot_localization workspace overlay"
else
  fail "Stale install overlay shadows ROS robot_localization; clear old colcon outputs"
fi

# Load the requested ROS distro when available; this also makes direct host
# invocation work without requiring users to source setup.bash first.
if [[ -r /opt/ros/jazzy/setup.bash ]]; then
  unset AMENT_PREFIX_PATH CMAKE_PREFIX_PATH COLCON_PREFIX_PATH ROS_PACKAGE_PATH
  unset PYTHONPATH PYTHONHOME LD_LIBRARY_PATH PKG_CONFIG_PATH
  # shellcheck disable=SC1091
  source /opt/ros/jazzy/setup.bash
fi

if [[ "${ROS_DISTRO:-}" == "jazzy" ]]; then
  pass "ROS_DISTRO is jazzy"
else
  fail "ROS 2 Jazzy environment (ROS_DISTRO=${ROS_DISTRO:-unset})"
fi

workspace_packages=(
  robot_interfaces
  robot_sim
  robot_perception
  robot_localization_config
  robot_nav
  robot_safety
  robot_bringup
  robot_metrics
)

if ! command -v colcon >/dev/null 2>&1; then
  fail "colcon package discovery"
else
  discovered_packages="$(colcon --log-base "$verify_log_base" list --names-only --base-paths src 2>&1)"
  discovery_status=$?
  if [[ $discovery_status -ne 0 ]]; then
    printf '%s\n' "$discovered_packages"
    fail "colcon package discovery"
  else
    for package in "${workspace_packages[@]}"; do
      if grep -Fxq "$package" <<<"$discovered_packages"; then
        pass "colcon workspace package: $package"
      else
        fail "colcon workspace package missing: $package"
      fi
    done
  fi
fi

run_check "colcon build --symlink-install" \
  colcon --log-base "$verify_log_base" build --base-paths src \
    --build-base "$verify_build_base" \
    --install-base "$verify_install_base" \
    --symlink-install --event-handlers console_direct+

if [[ -r "$verify_install_base/setup.bash" ]]; then
  if source "$verify_install_base/setup.bash"; then
    pass "Workspace install overlay sourced"
  else
    fail "Workspace install overlay could not be sourced"
  fi
else
  fail "Workspace install/setup.bash exists"
fi

check_colcon_tests() {
  local test_status=0
  local result_status=0

  colcon --log-base "$verify_log_base" test --build-base "$verify_build_base" \
    --install-base "$verify_install_base" \
    --event-handlers console_direct+ --return-code-on-test-failure || test_status=$?
  colcon --log-base "$verify_log_base" test-result \
    --test-result-base "$verify_build_base" --verbose || result_status=$?

  [[ $test_status -eq 0 && $result_status -eq 0 ]]
}
run_check "colcon test and test-result" check_colcon_tests

check_ros_package_list() {
  local installed_packages
  local package

  if ! command -v ros2 >/dev/null 2>&1; then
    fail "ros2 pkg list command"
    return 1
  fi

  installed_packages="$(ros2 pkg list 2>&1)" || {
    printf '%s\n' "$installed_packages"
    fail "ros2 pkg list command"
    return 1
  }

  for package in "${workspace_packages[@]}" robot_localization; do
    if grep -Fxq "$package" <<<"$installed_packages"; then
      pass "ros2 pkg list contains: $package"
    else
      fail "ros2 pkg list missing: $package"
    fi
  done

  # robot_localization is the upstream ROS runtime dependency. Ensure the
  # project config package does not shadow it in the workspace overlay.
  local localization_prefix
  localization_prefix="$(ros2 pkg prefix robot_localization 2>&1)" || {
    printf '%s\n' "$localization_prefix"
    fail "ROS robot_localization runtime package"
    return 1
  }
  case "$localization_prefix" in
    "$verify_install_base/"*)
      fail "robot_localization resolves to the workspace overlay, not the ROS runtime"
      return 1
      ;;
    *)
      pass "ROS robot_localization runtime resolves to $localization_prefix"
      ;;
  esac
}
check_ros_package_list

check_gazebo_harmonic() {
  local version_output
  version_output="$(gz sim --version 2>&1)" || {
    printf '%s\n' "$version_output"
    return 1
  }
  printf '%s\n' "$version_output"
  grep -Eq 'version[[:space:]]+8([.]|[[:space:]]|$)' <<<"$version_output"
}
run_check "Gazebo Harmonic (Gazebo Sim 8)" check_gazebo_harmonic

check_nav2_packages() {
  local package
  for package in nav2_bringup nav2_controller nav2_planner; do
    if ! ros2 pkg prefix "$package" >/dev/null 2>&1; then
      printf 'Missing Nav2 package: %s\n' "$package" >&2
      return 1
    fi
  done
}
run_check "Nav2 packages (bringup, controller, planner)" check_nav2_packages

check_ros_package() {
  ros2 pkg prefix "$1" >/dev/null 2>&1
}
run_check "slam_toolbox package" check_ros_package slam_toolbox
run_check "ROS robot_localization runtime package" check_ros_package robot_localization
run_check "twist_mux package" check_ros_package twist_mux
run_check "foxglove_bridge package" check_ros_package foxglove_bridge
check_ros2_trace() {
  ros2 trace --help >/dev/null 2>&1
}
run_check "ros2 trace command" check_ros2_trace
run_check "tc network emulation tool" tc -V

check_rmw_topic_list() {
  local implementation="$1"
  local domain_id="${ROS_DOMAIN_ID:-0}"
  local output
  local status

  if ! command -v timeout >/dev/null 2>&1; then
    return 127
  fi

  timeout 5s env RMW_IMPLEMENTATION="$implementation" ROS_DOMAIN_ID="$domain_id" \
    ros2 daemon stop >/dev/null 2>&1 || true

  output="$(timeout 20s env \
    RMW_IMPLEMENTATION="$implementation" \
    ROS_DOMAIN_ID="$domain_id" \
    ros2 topic list 2>&1)"
  status=$?
  if [[ -n "$output" ]]; then
    printf '%s\n' "$output"
  fi

  timeout 5s env RMW_IMPLEMENTATION="$implementation" ROS_DOMAIN_ID="$domain_id" \
    ros2 daemon stop >/dev/null 2>&1 || true
  return "$status"
}

run_check "ros2 topic list with rmw_fastrtps_cpp" \
  check_rmw_topic_list rmw_fastrtps_cpp
run_check "ros2 topic list with rmw_cyclonedds_cpp" \
  check_rmw_topic_list rmw_cyclonedds_cpp

if [[ $failures -eq 0 ]]; then
  pass "T01 verification completed"
  exit 0
fi

printf '[FAIL] T01 verification completed with %d failed check(s)\n' "$failures"
exit 1
