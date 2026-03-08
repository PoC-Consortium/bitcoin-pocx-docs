# Solo Miner Guide

Mine Bitcoin-PoCX directly to your own wallet without relying on a pool.

> **Prefer automated setup?** Use the [Quick Start](./quick-start.md) installer.

## Overview

| | |
|---|---|
| **Purpose** | Mine directly to your wallet |
| **Setup time** | ~30-40 minutes |
| **Plotting time** | Hours to days |
| **Disk (blockchain)** | 50GB+ |
| **Disk (plots)** | 100GB+ recommended |

### Pros and Cons

| Pros | Cons |
|------|------|
| Keep 100% of block rewards | Inconsistent rewards |
| Full control | Must run your own node |
| No pool fees | Higher technical requirements |

## Prerequisites

### System Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| OS | Linux (64-bit) | Ubuntu 22.04+, Debian 12+, Fedora 38+ |
| Disk (blockchain) | 50 GB | 100+ GB (SSD) |
| Disk (plots) | 100 GB | As much as possible |
| RAM | 4 GB | 8+ GB (for plotting) |
| CPU | 2 cores | 4+ cores (for plotting) |

### Install Dependencies

```bash
# Debian/Ubuntu
sudo apt update && sudo apt install -y curl tar openssl

# Fedora
sudo dnf install -y curl tar openssl

# Arch
sudo pacman -S --noconfirm curl tar openssl
```

## Step 1: Install Bitcoin Core PoCX

### Download Latest Release

```bash
mkdir -p ~/bitcoin-pocx && cd ~/bitcoin-pocx

# Get latest release
LATEST=$(curl -s https://api.github.com/repos/PoC-Consortium/bitcoin/releases/latest \
  | grep "browser_download_url.*x86_64-linux-gnu.tar.gz" \
  | cut -d '"' -f 4)

curl -LO "$LATEST"
tar -xzf *.tar.gz

# Add to PATH
BINDIR=$(find . -type d -name "bin" | head -1)
export PATH="$PWD/$BINDIR:$PATH"
echo "export PATH=\"$PWD/$BINDIR:\$PATH\"" >> ~/.bashrc
```

## Step 2: Configure Node

### Generate RPC Password

```bash
RPCPASS=$(openssl rand -hex 32)
echo "Save this password: $RPCPASS"
```

### Create Configuration

Create `~/.bitcoin-pocx/bitcoin.conf`:

#### Testnet (Current)

```conf
# Network
testnet=1

# RPC Settings
server=1
rpcuser=bitcoinrpc
rpcpassword=YOUR_RPC_PASSWORD

# Node Settings
listen=1
maxconnections=40
dbcache=450

[test]
rpcport=18332
```

#### Mainnet (After Launch)

```conf
# RPC Settings
server=1
rpcuser=bitcoinrpc
rpcpassword=YOUR_RPC_PASSWORD

# Node Settings
listen=1
maxconnections=40
dbcache=450
rpcport=8332
```

## Step 3: Start Node and Create Wallet

### Start Node

```bash
bitcoind -daemon
```

Wait for sync (check with `bitcoin-cli -testnet getblockchaininfo`).

### Create Wallet

```bash
# Create wallet
bitcoin-cli -testnet createwallet "mining"

# Generate mining address
bitcoin-cli -testnet -rpcwallet=mining getnewaddress "mining_rewards"
```

**Save this address!** You need it for plotting.

## Step 4: Install PoCX Framework

### Download Latest Release

```bash
cd ~/bitcoin-pocx

# Get latest pocx release
LATEST=$(curl -s https://api.github.com/repos/PoC-Consortium/pocx/releases/latest \
  | grep "browser_download_url.*x86_64-unknown-linux-gnu.tar.gz" \
  | cut -d '"' -f 4)

curl -LO "$LATEST"
tar -xzf pocx-*.tar.gz
```

## Step 5: Create Plots

### Plan Your Plots

| Parameter | Description |
|-----------|-------------|
| Address | Your wallet address from Step 3 |
| Size | Total capacity (100GB, 1TB, etc.) |
| Location | Storage path for plots |
| Compression | X1 (none) to X4 (higher CPU use when mining) |

### Run Plotter

```bash
./pocx-plotter \
  --address YOUR_WALLET_ADDRESS \
  --output /path/to/plots \
  --size 100G \
  --compression X1
```

This takes hours to days depending on size. You can continue to Step 6 while plotting if you have existing plots.

## Step 6: Configure Miner

Create `~/bitcoin-pocx/miner.toml`:

#### Testnet (Current)

```toml
[[targets]]
name = "local"
url = "http://127.0.0.1:18332"
username = "bitcoinrpc"
password = "YOUR_RPC_PASSWORD"

[[plots]]
path = "/path/to/plots"
```

#### Mainnet (After Launch)

```toml
[[targets]]
name = "local"
url = "http://127.0.0.1:8332"
username = "bitcoinrpc"
password = "YOUR_RPC_PASSWORD"

[[plots]]
path = "/path/to/plots"
```

## Step 7: Start Mining

```bash
./pocx-miner --config miner.toml
```

Expected output:

```
[INFO] Connected to local at http://127.0.0.1:18332
[INFO] Scanning plots: /path/to/plots
[INFO] Found 1 plot files (100 GB capacity)
[INFO] Waiting for new block...
```

## Systemd Services (Recommended)

### Bitcoin Node Service

See [Node Operator Guide](./node-operator.md#systemd-service-recommended) for bitcoind service setup.

### Miner Service

Create `/etc/systemd/system/pocx-miner.service`:

```ini
[Unit]
Description=PoCX Miner
After=bitcoind.service
Requires=bitcoind.service

[Service]
Type=simple
User=bitcoin
Group=bitcoin
ExecStart=/usr/local/bin/pocx-miner --config /var/lib/bitcoin/miner.toml
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable pocx-miner
sudo systemctl start pocx-miner
```

## Verification

### Check Miner Status

```bash
# If running manually
# Watch the terminal output

# If running via systemd
sudo journalctl -u pocx-miner -f
```

### Check Wallet Balance

```bash
bitcoin-cli -testnet -rpcwallet=mining getbalance
```

### Block Explorer

Check your address on: [https://explorer.testnet.bitcoin-pocx.org/](https://explorer.testnet.bitcoin-pocx.org/)

## Troubleshooting

### Miner can't connect to node

- Verify bitcoind is running: `bitcoin-cli -testnet getblockchaininfo`
- Check RPC credentials match
- Ensure node is synced

### No plots found

- Verify plot path in `miner.toml`
- Check plots exist: `ls /path/to/plots/*.plot`
- Ensure plots match your wallet address

### No blocks found

- Normal - depends on your capacity vs network
- More plots = higher probability
- Check miner is submitting deadlines

## Next Steps

- Add more storage capacity to increase block probability
- Set up monitoring and alerts
- Consider [Pool Mining](./pool-miner.md) for more consistent rewards
