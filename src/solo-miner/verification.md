# Verification

Confirm your solo mining setup is working correctly.

## Check Miner Output

When running, the miner should show:

```
[INFO] Connected to local at http://127.0.0.1:18332
[INFO] Scanning plots: /path/to/your/plots
[INFO] Found 1 plot files (100 GB capacity)
[INFO] Waiting for new block...
[INFO] New block 12345, scanning...
[INFO] Best deadline: 12345678
[INFO] Submitted solution
```

## Verify Node Connection

```bash
bitcoin-cli -testnet getmininginfo
```

Should show mining-related information.

## Check Wallet Balance

After finding a block (may take time depending on your capacity):

```bash
bitcoin-cli -testnet -rpcwallet=mining getbalance
```

## Monitor Block Explorer

Check your address on the testnet block explorer:

[https://explorer.testnet.bitcoin-pocx.org/](https://explorer.testnet.bitcoin-pocx.org/)

## Troubleshooting

### Miner can't connect to node

- Verify `bitcoind` is running: `bitcoin-cli -testnet getblockchaininfo`
- Check RPC credentials match between `bitcoin.conf` and `miner.toml`
- Ensure node is fully synced

### No plots found

- Verify plot path in `miner.toml`
- Check plot files exist: `ls /path/to/your/plots/*.plot`
- Ensure plots were created for the correct address

### No blocks found

- This is normal! Block discovery depends on your capacity relative to network
- More plots = higher probability
- Check miner is submitting deadlines in logs

## You're Done!

Your solo mining setup is complete. You're now:

- Running a full Bitcoin-PoCX node
- Mining with your own plots
- Receiving rewards directly to your wallet

## Tips for Success

- **Add more capacity** to increase block probability
- **Keep your node synced** - stale blocks won't earn rewards
- **Monitor regularly** - ensure miner stays connected
