FROM python:3.12-slim

# Install the OS-level ping command used by network_health_checker.py.
RUN apt-get update \
    && apt-get install --no-install-recommends -y iputils-ping \
    && rm -rf /var/lib/apt/lists/*

# Keep the application files together in a predictable directory.
WORKDIR /app

# Copy dependencies first so Docker can reuse this layer when only code changes.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Add the application after its dependencies.
COPY network_health_checker.py hosts.yaml ./

# Default action when a container starts. Arguments can replace this at runtime.
CMD ["python", "network_health_checker.py"]
