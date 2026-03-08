# Configuration Reference

Complete reference for Bitcoin-PoCX configuration options.

## Bitcoin Core PoCX (bitcoin.conf)

### Location

| Setup | Path |
|-------|------|
| Manual | `~/.bitcoin-pocx/bitcoin.conf` |
| Systemd | `/var/lib/bitcoin/.bitcoin/bitcoin.conf` |

### Authentication

#### Cookie Auth (Recommended for Node Operators)

No configuration needed. Bitcoin Core creates a `.cookie` file automatically:
- Mainnet: `~/.bitcoin-pocx/.cookie`
- Testnet: `~/.bitcoin-pocx/testnet/.cookie`

#### RPC Password (Required for Mining)

```conf
server=1
rpcuser=bitcoinrpc
rpcpassword=YOUR_SECURE_PASSWORD
```

### Network Options

| Option | Description | Default |
|--------|-------------|---------|
| `testnet=1` | Use testnet | 0 (mainnet) |
| `regtest=1` | Use regtest | 0 |

### RPC Options

| Option | Description | Default |
|--------|-------------|---------|
| `server=1` | Enable RPC server | 0 |
| `rpcuser=` | RPC username | - |
| `rpcpassword=` | RPC password | - |
| `rpcport=` | RPC port | 8332 (18332 testnet) |
| `rpcbind=` | RPC bind address | 127.0.0.1 |
| `rpcallowip=` | Allow RPC from IP | 127.0.0.1 |

### P2P Network Options

| Option | Description | Default |
|--------|-------------|---------|
| `listen=1` | Accept incoming connections | 1 |
| `port=` | P2P port | 8333 (18333 testnet) |
| `maxconnections=` | Max peer connections | 125 |
| `addnode=` | Add specific peer | - |
| `connect=` | Connect only to specific peers | - |

### Wallet Options

| Option | Description | Default |
|--------|-------------|---------|
| `disablewallet=1` | Disable wallet | 0 |
| `wallet=` | Load specific wallet | - |

### Performance Options

| Option | Description | Default |
|--------|-------------|---------|
| `dbcache=` | Database cache MB | 450 |
| `maxmempool=` | Mempool size MB | 300 |
| `prune=` | Prune blockchain MB | 0 (disabled) |

### Example Configurations

#### Node Operator (Testnet, Cookie Auth)

```conf
testnet=1
disablewallet=1
server=1
listen=1
maxconnections=40
dbcache=450

[test]
rpcport=18332
```

#### Solo Miner (Testnet, RPC Password)

```conf
testnet=1
server=1
rpcuser=bitcoinrpc
rpcpassword=YOUR_PASSWORD
listen=1
maxconnections=40
dbcache=450

[test]
rpcport=18332
```

## PoCX Miner (miner.toml)

### Location

Typically `~/bitcoin-pocx/miner.toml` or `/var/lib/bitcoin/miner.toml`

### Target Configuration

```toml
[[targets]]
name = "local"              # Friendly name
url = "http://127.0.0.1:18332"  # Node/pool URL
username = "bitcoinrpc"     # RPC username (optional for pools)
password = "YOUR_PASSWORD"  # RPC password (optional for pools)
priority = 1                # Lower = higher priority
```

### Plot Configuration

```toml
[[plots]]
path = "/path/to/plots"     # Directory containing plot files
```

Multiple plot directories:

```toml
[[plots]]
path = "/mnt/disk1/plots"

[[plots]]
path = "/mnt/disk2/plots"

[[plots]]
path = "/mnt/disk3/plots"
```

### Full Example (Solo Mining)

```toml
[[targets]]
name = "local"
url = "http://127.0.0.1:18332"
username = "bitcoinrpc"
password = "your_rpc_password"

[[plots]]
path = "/home/user/plots"

[[plots]]
path = "/mnt/external/plots"
```

### Full Example (Pool Mining)

```toml
[[targets]]
name = "pool"
url = "http://pool.example.com:8124"

[[plots]]
path = "/home/user/plots"
```

## PoCX Plotter

### Command Line Options

| Option | Description |
|--------|-------------|
| `--address` | Wallet address (required) |
| `--output` | Output directory (required) |
| `--size` | Plot size (e.g., 100G, 1T) |
| `--compression` | Compression level (X1, X2, X4) |
| `--threads` | CPU threads to use |
| `--gpu` | Enable GPU acceleration |

### Compression Levels

| Level | Space Savings | Mining CPU Use |
|-------|---------------|----------------|
| X1 | None | Lowest |
| X2 | ~50% | Medium |
| X4 | ~75% | Highest |

### Example

```bash
./pocx-plotter \
  --address tb1qyouraddress... \
  --output /mnt/plots \
  --size 500G \
  --compression X1 \
  --threads 4
```

## Network Ports Reference

| Service | Mainnet | Testnet |
|---------|---------|---------|
| Bitcoin P2P | 8333 | 18333 |
| Bitcoin RPC | 8332 | 18332 |

## File Locations Reference

| File | Purpose |
|------|---------|
| `~/.bitcoin-pocx/bitcoin.conf` | Node configuration |
| `~/.bitcoin-pocx/.cookie` | Cookie auth (mainnet) |
| `~/.bitcoin-pocx/testnet/.cookie` | Cookie auth (testnet) |
| `~/.bitcoin-pocx/testnet/` | Testnet blockchain data |
| `~/.bitcoin-pocx/wallets/` | Wallet files |
| `~/.bitcoin-pocx/debug.log` | Node logs (mainnet) |
| `~/.bitcoin-pocx/testnet/debug.log` | Node logs (testnet) |
