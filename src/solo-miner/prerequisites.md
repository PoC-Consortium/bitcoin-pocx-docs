# Prerequisites

Before setting up solo mining, ensure your system meets these requirements.

## System Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| OS | Linux (64-bit) | Ubuntu 22.04+, Debian 12+, Fedora 38+ |
| Disk (blockchain) | 50 GB | 100+ GB (SSD preferred) |
| Disk (plots) | 100 GB | As much as you can dedicate |
| RAM | 4 GB | 8+ GB (for plotting) |
| CPU | 2 cores | 4+ cores (for plotting) |

## Storage Considerations

- **Plotting** is CPU and I/O intensive but only happens once
- **Mining** is lightweight and can run on minimal hardware
- Plot files can be stored on HDDs (SSDs not required for mining)
- More plot capacity = higher probability of finding blocks

## Network Ports

| Network | Port | Protocol |
|---------|------|----------|
| Mainnet | 8333 | TCP |
| Testnet | 18333 | TCP |

## Required Tools

```bash
# Check for required utilities
which curl tar openssl
```

If any are missing:

```bash
# Debian/Ubuntu
sudo apt update && sudo apt install curl tar openssl

# Fedora
sudo dnf install curl tar openssl

# Arch
sudo pacman -S curl tar openssl
```

## Next Step

Continue to [Wallet Setup](./wallet-setup.md).
