# Wallet Setup

Install Bitcoin Core PoCX and create a wallet for receiving mining rewards.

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

## Configure for Mining

Create `~/.bitcoin/bitcoin.conf`:

> **Network Selection**
>
> Bitcoin-PoCX is currently in **testnet phase**. All examples default to testnet.

### Testnet (Current)

```conf
# Network
testnet=1

# RPC Settings
server=1
rpcuser=bitcoinrpc
rpcpassword=CHANGE_THIS_TO_A_SECURE_PASSWORD

# Mining Settings
[test]
rpcport=18332
```

### Mainnet (After Launch)

```conf
# RPC Settings
server=1
rpcuser=bitcoinrpc
rpcpassword=CHANGE_THIS_TO_A_SECURE_PASSWORD

# Mining Settings
rpcport=8332
```

Generate a secure password:

```bash
openssl rand -hex 32
```

## Start the Node

```bash
bitcoind -daemon
```

Wait for initial sync (check with `bitcoin-cli -testnet getblockchaininfo`).

## Create Wallet

```bash
# Create a new wallet
bitcoin-cli -testnet createwallet "mining"

# Generate a receiving address
bitcoin-cli -testnet -rpcwallet=mining getnewaddress "mining_rewards"
```

**Save this address!** You'll need it for plotting and miner configuration.

## Verify Wallet

```bash
bitcoin-cli -testnet -rpcwallet=mining getwalletinfo
```

## Next Step

Continue to [Plotting](./plotting.md).
