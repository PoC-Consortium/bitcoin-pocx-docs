# Miner Setup

Configure and run the PoCX miner to submit solutions to your local node.

## Miner Binary

The miner was included in the PoCX framework download from the previous step:

```bash
ls ~/bitcoin-pocx/pocx-*
# Should show: pocx-miner, pocx-plotter, pocx-aggregator
```

## Configuration

Create a miner configuration file `~/bitcoin-pocx/miner.toml`:

> **Network Selection**
>
> Bitcoin-PoCX is currently in **testnet phase**.

### Testnet (Current)

```toml
# Wallet connection (your local node)
[[targets]]
name = "local"
url = "http://127.0.0.1:18332"
username = "bitcoinrpc"
password = "YOUR_RPC_PASSWORD"

# Plot locations
[[plots]]
path = "/path/to/your/plots"
```

### Mainnet (After Launch)

```toml
# Wallet connection (your local node)
[[targets]]
name = "local"
url = "http://127.0.0.1:8332"
username = "bitcoinrpc"
password = "YOUR_RPC_PASSWORD"

# Plot locations
[[plots]]
path = "/path/to/your/plots"
```

Replace:
- `YOUR_RPC_PASSWORD` with your `bitcoin.conf` RPC password
- `/path/to/your/plots` with your actual plot directory

## Start Mining

```bash
cd ~/bitcoin-pocx
./pocx-miner --config miner.toml
```

## Run in Background

For persistent mining, use a terminal multiplexer or systemd:

```bash
# Using screen
screen -S miner
./pocx-miner --config miner.toml
# Press Ctrl+A, then D to detach

# Reattach later
screen -r miner
```

## Next Step

Continue to [Verification](./verification.md).
