# Assignment

Create a forging assignment to authorize the pool to mine on your behalf.

## What is a Forging Assignment?

A forging assignment is a signed transaction that:
- Authorizes another address (the pool) to submit blocks for your plots
- Specifies a time period for the authorization
- Ensures you still receive rewards to your address

## Get Pool's Forging Address

Contact your pool or check their documentation for:
- Pool's forging address (where assignments should point)
- Assignment duration requirements

<!-- TODO: Add example pool addresses -->

## Create Assignment

Ensure your node is running and synced:

```bash
bitcoin-cli -testnet getblockchaininfo
```

Create the forging assignment:

```bash
bitcoin-cli -testnet -rpcwallet=pool-mining createforgingassignment \
  "POOL_FORGING_ADDRESS" \
  DURATION_IN_BLOCKS
```

Replace:
- `POOL_FORGING_ADDRESS` with the pool's address
- `DURATION_IN_BLOCKS` with assignment duration (e.g., 10080 for ~1 week)

Example:

```bash
bitcoin-cli -testnet -rpcwallet=pool-mining createforgingassignment \
  "tb1qpooladdress..." \
  10080
```

## Verify Assignment

```bash
bitcoin-cli -testnet -rpcwallet=pool-mining getforgingassignments
```

You should see your active assignment listed.

## Assignment Notes

- Assignments expire after the specified block duration
- You can create new assignments before expiration
- Only one assignment can be active per address at a time
- Assignment transactions require a small fee

## Next Step

Continue to [Pool Connection](./pool-connection.md).
