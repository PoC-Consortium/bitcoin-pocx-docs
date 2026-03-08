# Installation

Download and install Bitcoin Core PoCX.

## Download

> **Network Selection**
>
> Bitcoin-PoCX is currently in **testnet phase**. Examples below use the current release.

Download the latest release for Linux:

```bash
# Create installation directory
mkdir -p ~/bitcoin-pocx && cd ~/bitcoin-pocx

# Download latest release
curl -LO https://github.com/PoC-Consortium/bitcoin/releases/download/v30.2-pocx-RC4/bitcoin-958131b59d11-x86_64-linux-gnu.tar.gz
```

## Verify Download

<!-- TODO: Add checksum verification instructions -->

## Extract

```bash
tar -xzf bitcoin-958131b59d11-x86_64-linux-gnu.tar.gz
```

## Install Binaries

Option 1: Add to PATH (recommended for testing):

```bash
export PATH="$HOME/bitcoin-pocx/bitcoin-958131b59d11/bin:$PATH"

# Add to your shell profile for persistence
echo 'export PATH="$HOME/bitcoin-pocx/bitcoin-958131b59d11/bin:$PATH"' >> ~/.bashrc
```

Option 2: Install system-wide:

```bash
sudo install -m 0755 bitcoin-958131b59d11/bin/* /usr/local/bin/
```

## Verify Installation

```bash
bitcoind --version
```

You should see version output including `PoCX`.

## Next Step

Continue to [Configuration](./configuration.md).
