#!/usr/bin/env bats
#
# Tests for Node Operator documentation
# These tests verify that documented commands work correctly
#

# Setup - runs before each test
setup() {
    export HOME=/home/testuser
    export PATH="$HOME/bitcoin-pocx/bin:$PATH"
    cd "$HOME"
}

# Teardown - runs after each test
teardown() {
    # Stop bitcoind if running
    pkill bitcoind 2>/dev/null || true
}

# =============================================================================
# Prerequisites Tests
# =============================================================================

@test "Prerequisites: curl is installed" {
    which curl
}

@test "Prerequisites: tar is installed" {
    which tar
}

@test "Prerequisites: openssl is available" {
    which openssl
}

# =============================================================================
# Installation Tests
# =============================================================================

@test "Installation: Create bitcoin-pocx directory" {
    mkdir -p ~/bitcoin-pocx
    [ -d ~/bitcoin-pocx ]
}

@test "Installation: Fetch latest release URL from GitHub API" {
    LATEST=$(curl -s https://api.github.com/repos/PoC-Consortium/bitcoin/releases/latest \
        | grep "browser_download_url.*x86_64-linux-gnu.tar.gz" \
        | cut -d '"' -f 4)

    [ -n "$LATEST" ]
    echo "# Latest release URL: $LATEST" >&3
}

@test "Installation: Download Bitcoin Core PoCX" {
    cd ~/bitcoin-pocx

    LATEST=$(curl -s https://api.github.com/repos/PoC-Consortium/bitcoin/releases/latest \
        | grep "browser_download_url.*x86_64-linux-gnu.tar.gz" \
        | cut -d '"' -f 4)

    curl -LO "$LATEST"

    # Verify download
    ls *.tar.gz
}

@test "Installation: Extract archive" {
    cd ~/bitcoin-pocx
    tar -xzf *.tar.gz

    # Verify extraction - find bin directory
    BINDIR=$(find . -type d -name "bin" | head -1)
    [ -n "$BINDIR" ]
    [ -f "$BINDIR/bitcoind" ]
    [ -f "$BINDIR/bitcoin-cli" ]
}

@test "Installation: bitcoind --version works" {
    cd ~/bitcoin-pocx
    BINDIR=$(find . -type d -name "bin" | head -1)

    "$BINDIR/bitcoind" --version
}

@test "Installation: Version contains PoCX" {
    cd ~/bitcoin-pocx
    BINDIR=$(find . -type d -name "bin" | head -1)

    "$BINDIR/bitcoind" --version | grep -i "pocx\|poc"
}

# =============================================================================
# Configuration Tests
# =============================================================================

@test "Configuration: Create .bitcoin directory" {
    mkdir -p ~/.bitcoin-pocx
    [ -d ~/.bitcoin-pocx ]
}

@test "Configuration: Create bitcoin.conf for node operator (testnet)" {
    cat > ~/.bitcoin-pocx/bitcoin.conf << 'EOF'
testnet=1
disablewallet=1
server=1
listen=1
maxconnections=40
dbcache=450

[test]
rpcport=18332
EOF

    [ -f ~/.bitcoin-pocx/bitcoin.conf ]
}

@test "Configuration: bitcoin.conf contains disablewallet=1" {
    grep -q "disablewallet=1" ~/.bitcoin-pocx/bitcoin.conf
}

@test "Configuration: bitcoin.conf contains testnet=1" {
    grep -q "testnet=1" ~/.bitcoin-pocx/bitcoin.conf
}

@test "Configuration: bitcoin.conf contains server=1" {
    grep -q "server=1" ~/.bitcoin-pocx/bitcoin.conf
}

# =============================================================================
# Running Tests
# =============================================================================

@test "Running: Start bitcoind in daemon mode" {
    cd ~/bitcoin-pocx
    BINDIR=$(find . -type d -name "bin" | head -1)

    # Start daemon
    "$BINDIR/bitcoind" -daemon

    # Wait for startup
    sleep 3

    # Verify running
    pgrep bitcoind
}

@test "Running: bitcoin-cli can connect (with cookie auth)" {
    cd ~/bitcoin-pocx
    BINDIR=$(find . -type d -name "bin" | head -1)

    # Wait a bit more for RPC to be ready
    sleep 5

    # This should work with cookie auth
    "$BINDIR/bitcoin-cli" -testnet getblockchaininfo
}

@test "Running: getblockchaininfo returns testnet chain" {
    cd ~/bitcoin-pocx
    BINDIR=$(find . -type d -name "bin" | head -1)

    CHAIN=$("$BINDIR/bitcoin-cli" -testnet getblockchaininfo | grep '"chain"' | cut -d'"' -f4)
    [ "$CHAIN" = "test" ]
}

@test "Running: Stop bitcoind cleanly" {
    cd ~/bitcoin-pocx
    BINDIR=$(find . -type d -name "bin" | head -1)

    "$BINDIR/bitcoin-cli" -testnet stop

    # Wait for shutdown
    sleep 3

    # Verify stopped
    ! pgrep bitcoind
}

# =============================================================================
# Verification Tests
# =============================================================================

@test "Verification: Cookie file created" {
    [ -f ~/.bitcoin-pocx/testnet/.cookie ]
}

@test "Verification: Debug log exists" {
    [ -f ~/.bitcoin-pocx/testnet/debug.log ]
}

@test "Verification: Debug log has content" {
    [ -s ~/.bitcoin-pocx/testnet/debug.log ]
}
