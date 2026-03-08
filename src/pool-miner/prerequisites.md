# Prerequisites

Before setting up pool mining, ensure your system meets these requirements.

## System Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| OS | Linux (64-bit) | Ubuntu 22.04+, Debian 12+, Fedora 38+ |
| Disk (plots) | 100 GB | As much as you can dedicate |
| RAM | 4 GB | 8+ GB (for plotting) |
| CPU | 2 cores | 4+ cores (for plotting) |

> **Note:** Pool miners don't need to store the full blockchain. You only need a wallet temporarily for creating assignments.

## Storage Considerations

- **Plotting** is CPU and I/O intensive but only happens once
- **Mining** is lightweight
- Plot files can be stored on HDDs
- More plot capacity = larger share of pool rewards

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

## Choose a Pool

Before continuing, identify which pool you'll use. Check:

- Pool URL and port
- Pool fees
- Minimum payout threshold
- Registration requirements

<!-- TODO: List available pools -->

## Next Step

Continue to [Wallet Setup](./wallet-setup.md).
