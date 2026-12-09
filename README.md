# Distributed ROS 2 Robotics with Timing and Fault Resilience

A six-person ROS 2 Jazzy project for measuring timing behavior and testing fault resilience in distributed mobile robotics. The shared development image provides Gazebo Harmonic, Nav2, SLAM/localization, Fast DDS and Cyclone DDS, tracing, and network emulation tools.

## System overview

Simulation and perception feed localization and navigation. Safety supervision monitors the system and supports fault injection. Bringup combines nodes into centralized or distributed launches; metrics tools measure latency, resource use, and tracing events. robot_interfaces is the shared message contract. The project config package lives under src/robot_localization and is named robot_localization_config so it does not shadow the ROS localization runtime package.

## Host setup

The host needs Git, Docker, and Docker Compose. ROS 2 is installed in the project image; a host ROS installation is not required. Install Git with your OS package manager if it is missing.

### Windows: WSL 2 and NVIDIA GPU

1. Install WSL 2 with an Ubuntu 24.04 distribution and update it from PowerShell:

       wsl --install -d Ubuntu-24.04
       wsl --update

2. In Ubuntu, install Git if needed: sudo apt update && sudo apt install -y git.
3. Install [Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/), enable its WSL 2 backend, and turn on [WSL integration](https://docs.docker.com/desktop/features/wsl/) for that Ubuntu distribution.
4. For NVIDIA acceleration, use a current Windows NVIDIA driver that supports WSL GPU passthrough. Verify nvidia-smi in the WSL shell. Docker Desktop GPU support requires the WSL 2 backend and a supported host driver; see the official [GPU setup guide](https://docs.docker.com/desktop/features/gpu).
5. Clone the repository inside the WSL Linux filesystem, for example under ~/projects. Avoid /mnt/c for source checkouts to keep bind mounts responsive; see Docker's [WSL filesystem guidance](https://docs.docker.com/desktop/features/wsl/best-practices).

For WSL 2 machines with an integrated GPU or no NVIDIA GPU, use the base Compose command without the GPU override; it uses software rendering.

### Native Linux

1. Install Docker Engine and the Compose plugin using the instructions for your distribution: [Docker Engine](https://docs.docker.com/engine/install/) and [Docker Compose](https://docs.docker.com/compose/install/linux/).
2. For NVIDIA acceleration, install the host driver and configure Docker with the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html). The base compose service works without NVIDIA and uses software rendering.
3. Install Git if needed using the distribution package manager, then clone the repository and open a terminal in its root directory.

## Build and enter the workspace

Clone the team repository, enter its root, then create a local environment file:

    git clone <repository-url>
    cd distributed-ros2-robotics
    cp .env.example .env

Start the development shell:

    docker compose --env-file .env -f docker/docker-compose.yml run --build --rm ros2_dev

The shell opens at /ros2_ws. The compose service bind-mounts src, scripts, docs, and experiments. Colcon build, install, and log output is stored in Docker named volumes.

The project configuration package under src/robot_localization is named robot_localization_config so it cannot shadow the ROS robot_localization runtime. When upgrading an older checkout that used the previous package name, clear its generated colcon output once:

    rm -rf build install log
    docker compose --env-file .env -f docker/docker-compose.yml down -v

On an NVIDIA machine, add the GPU override:

    docker compose --env-file .env -f docker/docker-compose.yml -f docker/docker-compose.gpu.yml run --build --rm ros2_dev

On WSLg, add docker/docker-compose.wslg.yml only if /mnt/wslg exists. The main compose mounts the X11 socket and sets DISPLAY and QT_X11_NO_MITSHM.

Run the complete T01 host/container validation with one command:

    docker compose --env-file .env -f docker/docker-compose.yml run --build --rm ros2_dev scripts/verify_t01.sh

Inside the container, build and test:

    colcon build --symlink-install --event-handlers console_direct+
    source install/setup.bash
    colcon test --event-handlers console_direct+ --return-code-on-test-failure
    colcon test-result --verbose

## Fast DDS and Cyclone DDS

Start the development shell with the desired RMW implementation. The inline value overrides RMW_IMPLEMENTATION from .env for that Compose run:

    RMW_IMPLEMENTATION=rmw_fastrtps_cpp docker compose --env-file .env -f docker/docker-compose.yml run --build --rm ros2_dev
    RMW_IMPLEMENTATION=rmw_cyclonedds_cpp docker compose --env-file .env -f docker/docker-compose.yml run --build --rm ros2_dev

ROS_DOMAIN_ID and ROS_AUTOMATIC_DISCOVERY_RANGE are also read from .env. Defaults are 0 and SUBNET.

## Team roles and package map

| Owner | Package or area | Responsibility |
| --- | --- | --- |
| K1 | robot_bringup, robot_metrics | Launch integration, latency/resource metrics, tracing helpers |
| K2 | robot_sim, robot_perception | Gazebo simulation, bridge, perception |
| K3 | robot_localization_config (src/robot_localization) | SLAM, localization, chrony configuration |
| K4 | robot_nav | Nav2, waypoint missions, executor experiments |
| K5 | docker/dds/ and middleware integration | Fast DDS/Cyclone DDS profiles and distributed discovery |
| K6 | robot_safety | Safety supervisor, watchdog, fault injection, Foxglove layout |
| Shared | robot_interfaces | Message contract agreed by the full team |

See [CONTRIBUTING.md](CONTRIBUTING.md) for branch, review, meeting, and rosbag rules. The T12 distributed Compose template is for planning: a Docker bridge is local to one host and does not connect physical machines.

