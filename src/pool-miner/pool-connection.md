# Pool Connection

Connect your miner to the pool and start mining.

## Miner Binary

The miner was included in the PoCX framework download:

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
# Pool connection
[[targets]]
name = "pool"
url = "http://POOL_URL:POOL_PORT"
# Some pools require authentication
# username = "your_address"
# password = "x"

# Plot locations
[[plots]]
path = "/path/to/your/plots"
```

### Mainnet (After Launch)

```toml
# Pool connection
[[targets]]
name = "pool"
url = "http://POOL_URL:POOL_PORT"

# Plot locations
[[plots]]
path = "/path/to/your/plots"
```

Replace:
- `POOL_URL:POOL_PORT` with your pool's address
- `/path/to/your/plots` with your plot directory

## Start Mining

```bash
cd ~/bitcoin-pocx
./pocx-miner --config miner.toml
```

Expected output:

```
[INFO] Connected to pool at http://pool.example.com:8124
[INFO] Scanning plots: /path/to/your/plots
[INFO] Found 1 plot files (100 GB capacity)
[INFO] Waiting for new block...
```

## Run in Background

```bash
# Using screen
screen -S miner
./pocx-miner --config miner.toml
# Press Ctrl+A, then D to detach

# Reattach later
screen -r miner
```

## Verify Pool Registration

Check your pool's dashboard/website:
- Your address should appear as a miner
- Capacity should match your plot size
- Submissions should be recorded

## Stopping Your Local Node

Once your assignment is created and confirmed, you can stop your local node to save resources:

```bash
bitcoin-cli -testnet stop
```

The miner connects directly to the pool - it doesn't need your local node running.

## Troubleshooting

### Can't connect to pool

- Verify pool URL and port
- Check your internet connection
- Ensure pool is online (check their status page)

### Pool doesn't see my capacity

- Verify assignment was created and confirmed
- Check assignment hasn't expired
- Ensure plots were created for the correct address

### No rewards

- Pool payouts have minimum thresholds
- Check pool dashboard for pending balance
- Verify your payout address is correct

## You're Done!

Your pool mining setup is complete. You're now:

- Mining through a pool with your plots
- Earning consistent rewards based on your capacity
- Contributing to pool's total mining power

## Maintenance

- **Renew assignments** before they expire
- **Monitor pool dashboard** for earnings and issues
- **Add more capacity** to increase your share
