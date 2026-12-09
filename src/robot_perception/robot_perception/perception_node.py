"""Runnable ROS 2 node placeholder for perception work."""

import rclpy
from rclpy.node import Node


class PerceptionNode(Node):
    """Minimal node that marks the package as runnable."""

    def __init__(self):
        super().__init__("perception_node")
        self.get_logger().info("Perception node skeleton is ready.")


def main(args=None):
    """Start and spin the perception node."""
    rclpy.init(args=args)
    node = PerceptionNode()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()
