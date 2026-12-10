# System-wide safety state published by safety_supervisor.
uint8 NOMINAL=0
uint8 DEGRADED=1
uint8 SAFE_STOP=2
uint8 RECOVERY=3

std_msgs/Header header
uint8 state
uint8 previous_state
float32 speed_scale
bool e_stop_active
string active_fault_code
string reason
string[] unhealthy_modules
