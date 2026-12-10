# ROS 2 Interfaces

T02 contract baseline. Message field definitions live in `robot_interfaces/msg/`;
topic names are shared across centralized and distributed launch profiles. The
producing modules may be remapped by launch configuration, but these names are
the project defaults.

## Required topics

| Topic | Purpose |
| --- | --- |
| `/scan` | 2D range sensor data |
| `/camera/image_raw/compressed` | Compressed camera stream |
| `/odom` | Odometry estimate |
| `/imu` | Inertial measurement data |
| `/perception/obstacles` | Perceived obstacle output |
| `/map` | SLAM or localization map |
| `/tf` | Dynamic coordinate transforms |
| `/tf_static` | Static coordinate transforms |
| `/localization/pose` | Localization pose estimate |
| `/plan` | Navigation plan |
| `/cmd_vel_nav` | Nav2 velocity command before arbitration |
| `/cmd_vel` | Final arbitrated velocity command |
| `/system/state` | `robot_interfaces/msg/SystemState` from `safety_supervisor` |
| `/heartbeat/` | Module heartbeat topic prefix; append the module name |
| `/diagnostics` | Aggregated ROS diagnostics |

## SystemState

`SystemState.msg` defines the shared safety state: `NOMINAL`, `DEGRADED`,
`SAFE_STOP`, and `RECOVERY`. It carries the current and previous states, allowed
speed scale, emergency-stop latch, active fault code, human-readable reason,
and names of unhealthy modules. `safety_supervisor` publishes it on
`/system/state`; other modules subscribe to it.
