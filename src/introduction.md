# Introduction

Welcome to the Bitcoin-PoCX documentation. This guide covers Linux command-line setup for running nodes and mining on the Bitcoin-PoCX network.

## What is Bitcoin-PoCX?

Bitcoin-PoCX is a Bitcoin fork that replaces Proof of Work with Proof of Capacity (PoCX) consensus. Instead of continuously computing hashes, miners pre-compute hashes once during plotting and store them on disk. Mining then simply reads from these plots, resulting in significantly lower power consumption.

## Quick Start

Use the guided installer to get up and running quickly:

```bash
curl -sSL https://raw.githubusercontent.com/PoC-Consortium/bitcoin-pocx-docs/main/scripts/install.sh | bash
```

See [Quick Start](./quick-start.md) for details and options.

## Choose Your Path

| Role | Description | Time |
|------|-------------|------|
| [Node Operator](./node-operator.md) | Run a full node to support network decentralization | ~15-20 min |
| [Solo Miner](./solo-miner.md) | Mine directly to your own wallet | ~30-40 min |
| [Pool Miner](./pool-miner.md) | Mine with a pool for more consistent rewards | ~25-30 min |

## Network Status

> **Note**: Bitcoin-PoCX is currently in **testnet phase**. All examples default to testnet. Mainnet instructions are provided for future reference.

## Requirements

All guides assume:

- Linux operating system (Debian/Ubuntu, Fedora, Arch)
- Command-line familiarity
- Basic understanding of blockchain concepts

## Getting Help

- [Discord](https://discord.gg/enQ57bgJdq)
- [Telegram](https://t.me/+aqavnqlq2vg0Mzhk)
- [GitHub Issues](https://github.com/PoC-Consortium)
