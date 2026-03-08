# Prerequisites

Before installing Bitcoin Core PoCX, ensure your system meets these requirements.

## System Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| OS | Linux (64-bit) | Ubuntu 22.04+, Debian 12+, Fedora 38+ |
| Disk | 50 GB | 100+ GB (SSD preferred) |
| RAM | 2 GB | 4+ GB |
| Network | Broadband | Stable connection, low latency |

## Network Ports

| Network | Port | Protocol |
|---------|------|----------|
| Mainnet | 8333 | TCP |
| Testnet | 18333 | TCP |

Ensure your firewall allows incoming connections on the appropriate port if you want to accept inbound peers.

## Required Tools

Verify you have these tools installed:

```bash
# Check for required utilities
which curl tar gpg
```

If any are missing, install them:

```bash
# Debian/Ubuntu
sudo apt update && sudo apt install curl tar gnupg

# Fedora
sudo dnf install curl tar gnupg2

# Arch
sudo pacman -S curl tar gnupg
```

## Next Step

Continue to [Installation](./installation.md).
