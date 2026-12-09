from glob import glob
from setuptools import find_packages, setup

package_name = "robot_nav"

setup(
    name=package_name,
    version="0.0.1",
    packages=find_packages(exclude=["test"]),
    data_files=[
        ("share/ament_index/resource_index/packages", ["resource/" + package_name]),
        ("share/" + package_name, ["package.xml"]),
        ("share/" + package_name + "/config", glob("config/*")),
        ("share/" + package_name + "/launch", glob("launch/*")),
    ],
    install_requires=["setuptools"],
    zip_safe=True,
    maintainer="Project Team",
    maintainer_email="maintainers@example.com",
    description="Navigation and waypoint experiment package.",
    license="Apache-2.0",
    tests_require=["pytest"],
)
