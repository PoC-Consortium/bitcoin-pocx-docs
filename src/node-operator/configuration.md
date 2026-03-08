# Configuration

Configure Bitcoin Core PoCX for node operation.

## Create Data Directory

```bash
mkdir -p ~/.bitcoin
```

## Configuration File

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

# Node Settings
listen=1
maxconnections=40

# Performance
dbcache=450

[test]
# Testnet-specific RPC port
rpcport=18332
```

### Mainnet (After Launch)

```conf
# RPC Settings
server=1
rpcuser=bitcoinrpc
rpcpassword=CHANGE_THIS_TO_A_SECURE_PASSWORD

# Node Settings
listen=1
maxconnections=40

# Performance
dbcache=450

# RPC port (default: 8332)
rpcport=8332
```

## Generate Secure RPC Password

```bash
# Generate a random password
openssl rand -hex 32
```

Replace `CHANGE_THIS_TO_A_SECURE_PASSWORD` with the generated value.

## Next Step

Continue to [Verification](./verification.md).
