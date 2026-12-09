from glob import glob
from setuptools import find_packages, setup

package_name = "robot_safety"

setup(
    name=package_name,
    version="0.0.1",
    packages=find_packages(exclude=["test"]),
    data_files=[
        ("share/ament_index/resource_index/packages", ["resource/" + package_name]),
        ("share/" + package_name, ["package.xml"]),
        ("share/" + package_name + "/config", glob("config/*")),
        ("share/" + package_name + "/launch", glob("launch/*")),
        ("share/" + package_name + "/foxglove", glob("foxglove/*")),
    ],
    install_requires=["setuptools"],
    zip_safe=True,
    maintainer="Project Team",
    maintainer_email="maintainers@example.com",
    description="Safety supervision and fault experiment package.",
    license="Apache-2.0",
    tests_require=["pytest"],
)
