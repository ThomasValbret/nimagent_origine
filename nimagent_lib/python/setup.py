from setuptools import setup

setup(
    name="nimagent",
    version="0.1.0",
    description="Python client for the nimagent Nim SDK gateway",
    packages=["nimagent"],
    install_requires=["requests"],
    python_requires=">=3.8",
)
