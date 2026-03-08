# Verification

Start your node and verify it's working correctly.

## Start the Node

```bash
# Start in background
bitcoind -daemon
```

You should see:

```
Bitcoin Core starting
```

## Check Status

Wait a few seconds, then check the node status:

```bash
bitcoin-cli -testnet getblockchaininfo
```

Expected output includes:

```json
{
  "chain": "test",
  "blocks": 1234,
  "headers": 5678,
  "bestblockhash": "...",
  "initialblockdownload": true,
  ...
}
```

## Monitor Sync Progress

```bash
# Watch sync progress
watch bitcoin-cli -testnet getblockchaininfo
```

When `blocks` equals `headers` and `initialblockdownload` is `false`, your node is fully synced.

## Check Peer Connections

```bash
bitcoin-cli -testnet getpeerinfo | grep -E '"addr"|"subver"'
```

You should see multiple connected peers.

## Check Network Info

```bash
bitcoin-cli -testnet getnetworkinfo
```

## Useful Commands

| Command | Description |
|---------|-------------|
| `bitcoin-cli -testnet stop` | Stop the node |
| `bitcoin-cli -testnet getblockcount` | Current block height |
| `bitcoin-cli -testnet getconnectioncount` | Number of peers |
| `bitcoin-cli -testnet getmempoolinfo` | Mempool status |

## Logs

View logs for troubleshooting:

```bash
tail -f ~/.bitcoin/testnet3/debug.log
```

## You're Done!

Your node is now supporting the Bitcoin-PoCX network by:

- Validating transactions and blocks
- Relaying data to other nodes
- Contributing to network decentralization

## Next Steps (Optional)

- Set up `bitcoind` as a systemd service for automatic startup
- Configure firewall rules for incoming connections
- Consider becoming a [Solo Miner](../solo-miner/README.md) or [Pool Miner](../pool-miner/README.md)
