from setuptools import find_packages, setup

package_name = "robot_metrics"

setup(
    name=package_name,
    version="0.0.1",
    packages=find_packages(exclude=["test"]),
    data_files=[
        ("share/ament_index/resource_index/packages", ["resource/" + package_name]),
        ("share/" + package_name, ["package.xml"]),
    ],
    install_requires=["setuptools"],
    zip_safe=True,
    maintainer="Project Team",
    maintainer_email="maintainers@example.com",
    description="Latency, resource, and tracing helper tools.",
    license="Apache-2.0",
    tests_require=["pytest"],
    entry_points={
        "console_scripts": [
            "latency_probe = robot_metrics.cli:main",
            "resource_metrics = robot_metrics.cli:main",
            "tracing_helper = robot_metrics.cli:main",
        ],
    },
)
