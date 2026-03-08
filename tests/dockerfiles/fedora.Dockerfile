# Fedora test environment for Bitcoin-PoCX documentation
FROM fedora:39

# Install base dependencies
RUN dnf install -y \
    curl \
    tar \
    openssl \
    jq \
    && dnf clean all

# Create test user (non-root)
RUN useradd -m -s /bin/bash testuser
USER testuser
WORKDIR /home/testuser

CMD ["bash"]
