"""Smoke test for the safety Python package."""


def test_package_import():
    import robot_safety

    assert robot_safety.__doc__
