# Ubuntu test environment for Bitcoin-PoCX documentation
FROM ubuntu:22.04

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install base dependencies
RUN apt-get update && apt-get install -y \
    curl \
    tar \
    openssl \
    jq \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create test user (non-root)
RUN useradd -m -s /bin/bash testuser
USER testuser
WORKDIR /home/testuser

# Keep container running for interactive testing
CMD ["bash"]
