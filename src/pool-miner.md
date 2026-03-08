# Pool Miner Guide

Mine Bitcoin-PoCX through a mining pool for more consistent rewards.

> **Prefer automated setup?** Use the [Quick Start](./quick-start.md) installer.

## Overview

| | |
|---|---|
| **Purpose** | Mine through a pool |
| **Setup time** | ~25-30 minutes |
| **Plotting time** | Hours to days |
| **Disk (plots)** | 100GB+ recommended |
| **Node required** | Only temporarily (for assignments) |

### Pros and Cons

| Pros | Cons |
|------|------|
| Consistent rewards | Pool fees |
| Don't need full node running | Shared rewards |
| Lower technical requirements | Dependent on pool |

### How Pool Mining Works

1. Create plot files tied to your address
2. Create a **forging assignment** authorizing the pool
3. Connect miner to pool
4. Pool distributes rewards based on your capacity

## Prerequisites

### System Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| OS | Linux (64-bit) | Ubuntu 22.04+, Debian 12+, Fedora 38+ |
| Disk (plots) | 100 GB | As much as possible |
| RAM | 4 GB | 8+ GB (for plotting) |
| CPU | 2 cores | 4+ cores (for plotting) |

> **Note:** You don't need to store the full blockchain permanently. A wallet is only needed temporarily to create forging assignments.

### Install Dependencies

```bash
# Debian/Ubuntu
sudo apt update && sudo apt install -y curl tar openssl

# Fedora
sudo dnf install -y curl tar openssl

# Arch
sudo pacman -S --noconfirm curl tar openssl
```

### Choose a Pool

Before starting, identify your pool:

- Pool URL and port
- Pool's forging address (for assignments)
- Pool fees and payout threshold

<!-- TODO: List available pools -->

## Step 1: Install Bitcoin Core PoCX

Needed temporarily for creating forging assignments.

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

## Step 2: Configure and Sync Node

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

[test]
rpcport=18332
```

### Start and Sync

```bash
bitcoind -daemon

# Wait for sync
watch bitcoin-cli -testnet getblockchaininfo
```

## Step 3: Create Wallet

```bash
# Create wallet
bitcoin-cli -testnet createwallet "pool-mining"

# Generate your mining address
bitcoin-cli -testnet -rpcwallet=pool-mining getnewaddress "mining_rewards"
```

**Save this address!** You need it for:
- Plotting (plots are tied to this address)
- Receiving pool payouts

## Step 4: Install PoCX Framework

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

```bash
./pocx-plotter \
  --address YOUR_WALLET_ADDRESS \
  --output /path/to/plots \
  --size 100G \
  --compression X1
```

This takes hours to days. Continue to Step 6 while plotting.

## Step 6: Create Forging Assignment

A forging assignment authorizes the pool to submit blocks on your behalf.

### Get Pool's Forging Address

Contact your pool or check their documentation for their forging address.

### Create Assignment

```bash
bitcoin-cli -testnet -rpcwallet=pool-mining createforgingassignment \
  "POOL_FORGING_ADDRESS" \
  DURATION_IN_BLOCKS
```

Example (1 week ≈ 10080 blocks):

```bash
bitcoin-cli -testnet -rpcwallet=pool-mining createforgingassignment \
  "tb1qpooladdress..." \
  10080
```

### Verify Assignment

```bash
bitcoin-cli -testnet -rpcwallet=pool-mining getforgingassignments
```

### Assignment Notes

- Assignments expire after the specified duration
- Renew before expiration to avoid mining interruption
- Only one active assignment per address

## Step 7: Configure Miner for Pool

Create `~/bitcoin-pocx/miner.toml`:

```toml
[[targets]]
name = "pool"
url = "http://POOL_URL:POOL_PORT"
# Some pools require authentication
# username = "your_address"
# password = "x"

[[plots]]
path = "/path/to/plots"
```

## Step 8: Start Mining

```bash
./pocx-miner --config miner.toml
```

Expected output:

```
[INFO] Connected to pool at http://pool.example.com:8124
[INFO] Scanning plots: /path/to/plots
[INFO] Found 1 plot files (100 GB capacity)
[INFO] Waiting for new block...
```

## Step 9: Stop Local Node (Optional)

Once your assignment is confirmed, you can stop your local node to save resources:

```bash
bitcoin-cli -testnet stop
```

The miner connects directly to the pool.

## Systemd Service (Recommended)

### Miner Service

Create `/etc/systemd/system/pocx-miner.service`:

```ini
[Unit]
Description=PoCX Pool Miner
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=YOUR_USERNAME
ExecStart=/home/YOUR_USERNAME/bitcoin-pocx/pocx-miner --config /home/YOUR_USERNAME/bitcoin-pocx/miner.toml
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

### Check Pool Dashboard

Visit your pool's website to verify:
- Your address appears as a miner
- Capacity matches your plot size
- Submissions are being recorded

### Check Miner Logs

```bash
# Manual
# Watch terminal output

# Systemd
sudo journalctl -u pocx-miner -f
```

## Troubleshooting

### Can't connect to pool

- Verify pool URL and port
- Check internet connection
- Check pool status page

### Pool doesn't see my capacity

- Verify assignment was confirmed
- Check assignment hasn't expired
- Ensure plots match your address

### No rewards

- Pools have minimum payout thresholds
- Check pool dashboard for pending balance
- Verify payout address is correct

## Maintenance

### Renew Assignments

Before expiration, create a new assignment:

```bash
# Start node if stopped
bitcoind -daemon

# Wait for sync, then create new assignment
bitcoin-cli -testnet -rpcwallet=pool-mining createforgingassignment \
  "POOL_FORGING_ADDRESS" \
  10080
```

### Add More Capacity

Create additional plots to increase your pool share:

```bash
./pocx-plotter \
  --address YOUR_WALLET_ADDRESS \
  --output /path/to/more/plots \
  --size 500G
```

Update `miner.toml` to include the new plot path:

```toml
[[plots]]
path = "/path/to/plots"

[[plots]]
path = "/path/to/more/plots"
```

Restart the miner to pick up new plots.
