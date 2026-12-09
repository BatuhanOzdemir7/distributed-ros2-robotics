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

Build the team image from the repository root, then mount the checkout as the workspace:

    docker build -f docker/Dockerfile -t distributed-ros2-robotics:jazzy-base .
    docker run --rm -it -v "$PWD:/ros2_ws" distributed-ros2-robotics:jazzy-base

The entrypoint sources ROS 2 Jazzy and the workspace install overlay when it exists. Pass -e RMW_IMPLEMENTATION=rmw_cyclonedds_cpp to select Cyclone DDS; the default is Fast DDS.

Large experiment outputs, including bag and CSV files, are excluded from Git.

