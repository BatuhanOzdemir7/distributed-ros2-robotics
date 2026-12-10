FROM osrf/ros:jazzy-desktop-full

ARG DEBIAN_FRONTEND=noninteractive

# Keep package index refresh, install, and cleanup in one cache-friendly layer.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ros-jazzy-ros-gz \
        ros-jazzy-navigation2 \
        ros-jazzy-nav2-bringup \
        ros-jazzy-slam-toolbox \
        ros-jazzy-robot-localization \
        ros-jazzy-rmw-fastrtps-cpp \
        ros-jazzy-rmw-cyclonedds-cpp \
        ros-jazzy-twist-mux \
        ros-jazzy-diagnostic-updater \
        ros-jazzy-diagnostic-aggregator \
        ros-jazzy-image-transport \
        ros-jazzy-compressed-image-transport \
        ros-jazzy-teleop-twist-keyboard \
        ros-jazzy-foxglove-bridge \
        ros-jazzy-rosbag2-storage-mcap \
        ros-jazzy-ros2trace \
        lttng-tools \
        liblttng-ust-dev \
        python3-babeltrace \
        iproute2 \
        iputils-ping \
        iperf3 \
        stress-ng \
        chrony \
        net-tools \
        htop \
        python3-colcon-common-extensions \
        python3-rosdep \
        python3-pytest \
        python3-psutil \
        python3-yaml \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ros2_ws
RUN mkdir -p /ros2_ws/src /ros2_ws/docker/dds

COPY docker/entrypoint.sh /entrypoint.sh
COPY docker/dds/fastdds.xml /ros2_ws/docker/dds/fastdds.xml
COPY docker/dds/cyclonedds.xml /ros2_ws/docker/dds/cyclonedds.xml
RUN chmod +x /entrypoint.sh

# Override at runtime with -e RMW_IMPLEMENTATION=rmw_cyclonedds_cpp.
ENV RMW_IMPLEMENTATION=rmw_fastrtps_cpp
ENV FASTDDS_DEFAULT_PROFILES_FILE=/ros2_ws/docker/dds/fastdds.xml
ENV CYCLONEDDS_URI=file:///ros2_ws/docker/dds/cyclonedds.xml

ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]

RUN echo "source /opt/ros/jazzy/setup.bash" >> /root/.bashrc && \
    echo "[ -f /ros2_ws/install/setup.bash ] && source /ros2_ws/install/setup.bash" >> /root/.bashrc
