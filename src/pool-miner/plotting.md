# Plotting

Generate plot files that contain pre-computed hashes for mining.

## Understanding Plots

- Plots are generated **once** and reused for mining
- Larger plots = larger share of pool rewards
- Plotting is CPU-intensive but mining is not
- Plot files are tied to your wallet address

## Download PoCX Plotter

```bash
cd ~/bitcoin-pocx

# Download latest release
curl -LO https://github.com/PoC-Consortium/pocx/releases/download/v1.0.0-rc.8/pocx-v1.0.0-rc.8-x86_64-unknown-linux-gnu.tar.gz

# Extract
tar -xzf pocx-v1.0.0-rc.8-x86_64-unknown-linux-gnu.tar.gz
```

## Plan Your Plots

| Parameter | Description | Example |
|-----------|-------------|---------|
| Address | Your wallet address from previous step | `tb1q...` |
| Size | Total plot capacity | 100GB, 1TB, etc. |
| Location | Where to store plots | `/mnt/plots/` |
| Compression | CPU vs space trade-off | X1 (none) to X4 |

## Create Plot Directory

```bash
mkdir -p /path/to/your/plots
```

## Run Plotter

```bash
./pocx-plotter \
  --address YOUR_WALLET_ADDRESS \
  --output /path/to/your/plots \
  --size 100G \
  --compression X1
```

Replace:
- `YOUR_WALLET_ADDRESS` with your mining address
- `/path/to/your/plots` with your plot storage location
- `100G` with your desired plot size

## Monitor Progress

```
Plotting: 45% [=================>                      ] ETA: 2h 15m
```

## Verify Plots

```bash
ls -lh /path/to/your/plots/
```

## Next Step

Continue to [Assignment](./assignment.md).
