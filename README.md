# Distributed ROS 2 Robotics with Timing and Fault Resilience

ROS 2 Jazzy monorepo for a six-person team. This initial T01 scaffold defines package ownership and build boundaries; application logic and interface fields are added in later tasks.

## Packages

| Package | Build type | Owner | Scope |
| --- | --- | --- | --- |
| robot_interfaces | ament_cmake | Shared | ROS message definitions; fields are added in T02 |
| robot_sim | ament_cmake | K2 | Gazebo Harmonic world, robot model, and bridge configuration |
| robot_perception | ament_python | K2 | Perception node |
| robot_localization | ament_cmake | K3 | SLAM, localization, and clock configuration |
| robot_nav | ament_python | K4 | Nav2 and waypoint experiments |
| robot_safety | ament_python | K6 | Safety supervisor, watchdog, and fault experiments |
| robot_bringup | ament_cmake | K1 | Centralized and distributed launch entry points |
| robot_metrics | ament_python | K1 | Latency, resource, and tracing helpers |

## Build

Use a ROS 2 Jazzy installation with colcon available:

    ./scripts/build.sh
    source install/setup.bash

To run the Python package smoke tests:

    colcon test
    colcon test-result --verbose

## Docker

.env.example holds the shared ROS defaults. The commands below pass it to Compose with --env-file; copy it to .env and change that argument to .env for per-machine overrides.

    docker compose --env-file .env.example -f docker/docker-compose.yml up --build

The checkout's src, scripts, docs, and experiments folders are mounted under /ros2_ws. Build, install, and log use Docker named volumes. The entrypoint sources ROS 2 Jazzy and the workspace install overlay when it exists. The base service defaults to Mesa software rendering.

For NVIDIA hardware, add the GPU override:

    docker compose --env-file .env.example -f docker/docker-compose.yml -f docker/docker-compose.gpu.yml up --build

On a WSLg distro with /mnt/wslg present, add the WSLg override:

    docker compose --env-file .env.example -f docker/docker-compose.yml -f docker/docker-compose.wslg.yml up --build

The NVIDIA override requests all NVIDIA devices and selects hardware rendering. Set RMW_IMPLEMENTATION=rmw_cyclonedds_cpp in .env.example to use Cyclone DDS; Fast DDS is the default.

docker/docker-compose.distributed.template.yml is a T12 planning template for Robot/Safety, Localization, and Nav2 roles. Its bridge subnet is local to one Docker host and needs a separate cross-host DDS/network design for physical machines.

Large experiment outputs, including bag and CSV files, are excluded from Git.

