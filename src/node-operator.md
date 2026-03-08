# Node Operator Guide

Run a Bitcoin-PoCX full node to support network decentralization, validate transactions, and relay blocks.

> **Prefer automated setup?** Use the [Quick Start](./quick-start.md) installer.

## Overview

| | |
|---|---|
| **Purpose** | Support network decentralization |
| **Setup time** | ~15-20 minutes |
| **Sync time** | Several hours |
| **Disk space** | 50GB+ (SSD recommended) |
| **Wallet** | Not required (disabled) |

## Prerequisites

### System Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| OS | Linux (64-bit) | Ubuntu 22.04+, Debian 12+, Fedora 38+ |
| Disk | 50 GB | 100+ GB (SSD) |
| RAM | 2 GB | 4+ GB |
| Network | Broadband | Stable, low latency |

### Network Ports

| Network | Port |
|---------|------|
| Mainnet | 8333 |
| Testnet | 18333 |

### Install Dependencies

```bash
# Debian/Ubuntu
sudo apt update && sudo apt install -y curl tar

# Fedora
sudo dnf install -y curl tar

# Arch
sudo pacman -S --noconfirm curl tar
```

## Installation

### Download Latest Release

> **Network Selection**
>
> Bitcoin-PoCX is currently in **testnet phase**. All examples default to testnet.

```bash
# Create directory
mkdir -p ~/bitcoin-pocx && cd ~/bitcoin-pocx

# Get latest release URL from GitHub API
LATEST=$(curl -s https://api.github.com/repos/PoC-Consortium/bitcoin/releases/latest \
  | grep "browser_download_url.*x86_64-linux-gnu.tar.gz" \
  | cut -d '"' -f 4)

# Download
curl -LO "$LATEST"

# Extract
tar -xzf *.tar.gz

# Find and add to PATH
BINDIR=$(find . -type d -name "bin" | head -1)
export PATH="$PWD/$BINDIR:$PATH"
echo "export PATH=\"$PWD/$BINDIR:\$PATH\"" >> ~/.bashrc
```

### Verify Installation

```bash
bitcoind --version
```

## Configuration

### Create Data Directory

```bash
mkdir -p ~/.bitcoin
```

### Create Configuration File

Create `~/.bitcoin/bitcoin.conf`:

#### Testnet (Current)

```conf
# Network
testnet=1

# Disable wallet (node operator only)
disablewallet=1

# RPC Settings (cookie auth - no password needed)
server=1

# Node Settings
listen=1
maxconnections=40
dbcache=450

[test]
rpcport=18332
```

#### Mainnet (After Launch)

```conf
# Disable wallet (node operator only)
disablewallet=1

# RPC Settings (cookie auth - no password needed)
server=1

# Node Settings
listen=1
maxconnections=40
dbcache=450
rpcport=8332
```

> **Cookie Authentication:** With `disablewallet=1`, cookie auth is simpler and more secure. Bitcoin Core automatically creates a `.cookie` file for local RPC access. No password configuration needed.

## Running the Node

### Start Manually

```bash
bitcoind -daemon
```

### Check Status

```bash
# Testnet
bitcoin-cli -testnet getblockchaininfo

# Mainnet
bitcoin-cli getblockchaininfo
```

### Monitor Sync Progress

```bash
watch bitcoin-cli -testnet getblockchaininfo
```

When `blocks` equals `headers` and `initialblockdownload` is `false`, sync is complete.

## Systemd Service (Recommended)

### Create Service User

```bash
sudo useradd -r -m -d /var/lib/bitcoin -s /sbin/nologin bitcoin
sudo mkdir -p /var/lib/bitcoin/.bitcoin
sudo chown -R bitcoin:bitcoin /var/lib/bitcoin
```

### Copy Configuration

```bash
sudo cp ~/.bitcoin/bitcoin.conf /var/lib/bitcoin/.bitcoin/
sudo chown bitcoin:bitcoin /var/lib/bitcoin/.bitcoin/bitcoin.conf
```

### Install Binaries System-Wide

```bash
sudo install -m 0755 ~/bitcoin-pocx/*/bin/* /usr/local/bin/
```

### Create Service File

Create `/etc/systemd/system/bitcoind.service`:

```ini
[Unit]
Description=Bitcoin PoCX Node
After=network-online.target
Wants=network-online.target

[Service]
Type=forking
User=bitcoin
Group=bitcoin
ExecStart=/usr/local/bin/bitcoind -daemon -datadir=/var/lib/bitcoin/.bitcoin
ExecStop=/usr/local/bin/bitcoin-cli -datadir=/var/lib/bitcoin/.bitcoin stop
Restart=on-failure
RestartSec=30
TimeoutStartSec=60
TimeoutStopSec=120

[Install]
WantedBy=multi-user.target
```

> **Note:** With cookie auth, use `-datadir=` to point to the data directory. The cookie file is read automatically.

### Enable and Start

```bash
sudo systemctl daemon-reload
sudo systemctl enable bitcoind
sudo systemctl start bitcoind
```

### Check Status

```bash
sudo systemctl status bitcoind
sudo journalctl -u bitcoind -f
```

## Verification

### Check Peer Connections

```bash
# Manual run (as your user)
bitcoin-cli -testnet getpeerinfo | grep -E '"addr"|"subver"'

# Systemd (as bitcoin user)
sudo -u bitcoin bitcoin-cli -datadir=/var/lib/bitcoin/.bitcoin getpeerinfo | grep -E '"addr"|"subver"'
```

### Check Block Height

```bash
# Manual run
bitcoin-cli -testnet getblockcount

# Systemd
sudo -u bitcoin bitcoin-cli -datadir=/var/lib/bitcoin/.bitcoin getblockcount
```

### View Logs

```bash
# Manual run
tail -f ~/.bitcoin/testnet3/debug.log

# Systemd
sudo journalctl -u bitcoind -f
# or
sudo tail -f /var/lib/bitcoin/.bitcoin/testnet3/debug.log
```

## Useful Commands

For manual runs (as your user):

| Command | Description |
|---------|-------------|
| `bitcoin-cli -testnet stop` | Stop the node |
| `bitcoin-cli -testnet getblockcount` | Current block height |
| `bitcoin-cli -testnet getconnectioncount` | Number of peers |
| `bitcoin-cli -testnet getnetworkinfo` | Network information |
| `bitcoin-cli -testnet getmempoolinfo` | Mempool status |

For systemd service:

```bash
# Prefix with: sudo -u bitcoin bitcoin-cli -datadir=/var/lib/bitcoin/.bitcoin
# Example:
sudo -u bitcoin bitcoin-cli -datadir=/var/lib/bitcoin/.bitcoin getblockcount
```

## You're Done!

Your node is now supporting the Bitcoin-PoCX network by:

- Validating transactions and blocks
- Relaying data to other nodes
- Contributing to network decentralization

## Next Steps

Want to start mining? See:

- [Solo Miner Guide](./solo-miner.md) - Mine directly to your wallet
- [Pool Miner Guide](./pool-miner.md) - Mine through a pool
