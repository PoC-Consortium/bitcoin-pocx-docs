# Arch Linux test environment for Bitcoin-PoCX documentation
FROM archlinux:latest

# Install base dependencies
RUN pacman -Syu --noconfirm && pacman -S --noconfirm \
    curl \
    tar \
    openssl \
    jq \
    && pacman -Scc --noconfirm

# Create test user (non-root)
RUN useradd -m -s /bin/bash testuser
USER testuser
WORKDIR /home/testuser

CMD ["bash"]
