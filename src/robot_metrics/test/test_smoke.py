"""Smoke test for the metrics Python package."""

from robot_metrics.cli import main


def test_command_entrypoint_is_callable():
    assert callable(main)
