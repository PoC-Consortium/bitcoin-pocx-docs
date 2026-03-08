# Wallet Setup

You need a wallet to create a forging assignment that authorizes the pool to mine on your behalf.

## Download and Install

```bash
# Create installation directory
mkdir -p ~/bitcoin-pocx && cd ~/bitcoin-pocx

# Download latest release
curl -LO https://github.com/PoC-Consortium/bitcoin/releases/download/v30.2-pocx-RC4/bitcoin-958131b59d11-x86_64-linux-gnu.tar.gz

# Extract
tar -xzf bitcoin-958131b59d11-x86_64-linux-gnu.tar.gz

# Add to PATH
export PATH="$HOME/bitcoin-pocx/bitcoin-958131b59d11/bin:$PATH"
echo 'export PATH="$HOME/bitcoin-pocx/bitcoin-958131b59d11/bin:$PATH"' >> ~/.bashrc
```

## Configure Node

Create `~/.bitcoin/bitcoin.conf`:

> **Network Selection**
>
> Bitcoin-PoCX is currently in **testnet phase**.

### Testnet (Current)

```conf
# Network
testnet=1

# RPC Settings
server=1
rpcuser=bitcoinrpc
rpcpassword=CHANGE_THIS_TO_A_SECURE_PASSWORD

[test]
rpcport=18332
```

Generate a secure password:

```bash
openssl rand -hex 32
```

## Start Node and Sync

```bash
bitcoind -daemon
```

Wait for sync (this is needed for creating assignments):

```bash
# Check sync progress
bitcoin-cli -testnet getblockchaininfo
```

## Create Wallet

```bash
# Create a new wallet
bitcoin-cli -testnet createwallet "pool-mining"

# Generate your mining address
bitcoin-cli -testnet -rpcwallet=pool-mining getnewaddress "mining_rewards"
```

**Save this address!** You'll need it for:
- Plotting (plots are tied to this address)
- Receiving pool payouts

## Next Step

Continue to [Plotting](./plotting.md).
