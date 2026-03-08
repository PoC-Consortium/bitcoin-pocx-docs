# Miner Guide

Mine Bitcoin-PoCX using Proof of Capacity. Choose between solo mining (direct rewards) or pool mining (consistent rewards).

> **Prefer automated setup?** Use the [Quick Start](./quick-start.md) installer.

## Solo vs Pool Mining

| | Solo Mining | Pool Mining |
|---|---|---|
| **Rewards** | 100% of block (when found) | Proportional share |
| **Consistency** | Variable (depends on capacity) | More consistent |
| **Requirements** | Run full node | Wallet for assignment only |
| **Fees** | None | Pool fee (varies) |
| **Best for** | Large capacity, technical users | Smaller capacity, beginners |

## Prerequisites

### System Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| OS | Linux (64-bit) | Ubuntu 22.04+, Debian 12+, Fedora 38+ |
| Disk (blockchain) | 50 GB | 100+ GB (SSD) - Solo only |
| Disk (plots) | 100 GB | As much as possible |
| RAM | 4 GB | 8+ GB (for plotting) |
| CPU | 2 cores | 4+ cores (for plotting) |

> **Pool miners** don't need to store the full blockchain permanently - only temporarily for creating assignments.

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

```bash
mkdir -p ~/.bitcoin-pocx
cat > ~/.bitcoin-pocx/bitcoin.conf << EOF
testnet=1
server=1
rpcuser=bitcoinrpc
rpcpassword=$RPCPASS
listen=1
maxconnections=40
dbcache=450

[test]
rpcport=18332
EOF
```

> **Note:** Miners need RPC password authentication (not cookie auth) for the miner to connect.

## Step 3: Start Node and Create Wallet

```bash
# Start node
bitcoind -testnet -daemon

# Wait for startup (~30 seconds)
sleep 30

# Create wallet
bitcoin-cli -testnet createwallet "mining"

# Generate mining address
bitcoin-cli -testnet -rpcwallet=mining getnewaddress "mining_rewards"
```

**Save your mining address!** You need it for plotting.

For solo mining, wait for the blockchain to sync before mining:

```bash
# Check sync progress
bitcoin-cli -testnet getblockchaininfo
```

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

Plots are pre-computed hashes stored on disk. More capacity = higher rewards.

```bash
./pocx-plotter \
  --address YOUR_MINING_ADDRESS \
  --output /path/to/plots \
  --size 100G \
  --compression X1
```

Replace:
- `YOUR_MINING_ADDRESS` with your address from Step 3
- `/path/to/plots` with your plot storage location
- `100G` with your desired size

Plotting takes hours to days depending on size. You can proceed to Step 6 while plotting if you have existing plots.

## Step 6: Configure Mining

Choose your mining approach:

---

### 6a. Solo Mining

Solo mining submits directly to your local node. You keep 100% of block rewards.

Create `~/bitcoin-pocx/miner.toml`:

```toml
[[targets]]
name = "local"
url = "http://127.0.0.1:18332"
username = "bitcoinrpc"
password = "YOUR_RPC_PASSWORD"

[[plots]]
path = "/path/to/plots"
```

Replace `YOUR_RPC_PASSWORD` with your password from Step 2.

**Start mining:**

```bash
./pocx-miner --config miner.toml
```

---

### 6b. Pool Mining

Pool mining requires a forging assignment that authorizes the pool to mine on your behalf.

#### Create Forging Assignment

Get your pool's forging address from their documentation, then:

```bash
bitcoin-cli -testnet -rpcwallet=mining createforgingassignment \
  "POOL_FORGING_ADDRESS" \
  10080
```

- `POOL_FORGING_ADDRESS` - the pool's address
- `10080` - duration in blocks (~1 week)

Verify:

```bash
bitcoin-cli -testnet -rpcwallet=mining getforgingassignments
```

#### Configure Miner for Pool

Create `~/bitcoin-pocx/miner.toml`:

```toml
[[targets]]
name = "pool"
url = "http://POOL_URL:POOL_PORT"

[[plots]]
path = "/path/to/plots"
```

**Start mining:**

```bash
./pocx-miner --config miner.toml
```

#### Stop Local Node (Optional)

Once your assignment is confirmed, pool miners can stop the local node:

```bash
bitcoin-cli -testnet stop
```

---

## Verification

### Check Miner Output

Working miner shows:

```
[INFO] Connected to local/pool at http://...
[INFO] Scanning plots: /path/to/plots
[INFO] Found X plot files (Y GB capacity)
[INFO] Waiting for new block...
```

### Solo Mining

```bash
# Check wallet balance (after finding blocks)
bitcoin-cli -testnet -rpcwallet=mining getbalance
```

### Pool Mining

Check your pool's dashboard for:
- Your address appears as active miner
- Capacity matches your plots
- Submissions being recorded

### Block Explorer

Check your address: [https://explorer.testnet.bitcoin-pocx.org/](https://explorer.testnet.bitcoin-pocx.org/)

## Systemd Services

### Miner Service

Create `/etc/systemd/system/pocx-miner.service`:

```ini
[Unit]
Description=PoCX Miner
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

For solo mining, also add `After=bitcoind.service` and see [Node Operator Guide](./node-operator.md#systemd-service-recommended) for the bitcoind service.

```bash
sudo systemctl daemon-reload
sudo systemctl enable pocx-miner
sudo systemctl start pocx-miner
```

## Troubleshooting

### Miner can't connect

- **Solo:** Verify bitcoind is running and synced
- **Pool:** Check pool URL and status
- Verify RPC credentials match

### No plots found

- Check plot path in `miner.toml`
- Verify plots exist: `ls /path/to/plots/*.plot`
- Ensure plots match your wallet address

### Pool doesn't see capacity

- Verify assignment is confirmed
- Check assignment hasn't expired
- Ensure plots are for correct address

### No rewards

- **Solo:** Normal - depends on capacity vs network
- **Pool:** Check minimum payout threshold

## Maintenance

### Renew Pool Assignments

Before expiration, create a new assignment:

```bash
bitcoind -testnet -daemon  # if stopped
sleep 30
bitcoin-cli -testnet -rpcwallet=mining createforgingassignment "POOL_ADDRESS" 10080
```

### Add More Capacity

Create additional plots and add to `miner.toml`:

```toml
[[plots]]
path = "/path/to/plots"

[[plots]]
path = "/path/to/more/plots"
```

Restart miner to pick up new plots.
