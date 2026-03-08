#!/bin/bash
#
# Bitcoin-PoCX Guided Installer
# https://github.com/PoC-Consortium/bitcoin-pocx-docs
#
set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Defaults
ROLE=""
NETWORK="testnet"
CREATE_USER="n"
INSTALL_SYSTEMD="n"
INSTALL_DIR="$HOME/bitcoin-pocx"
DATA_DIR="$HOME/.bitcoin-pocx"
POOL_URL=""
YES_MODE="n"

# Print colored message
msg() { echo -e "${GREEN}==>${NC} $1"; }
warn() { echo -e "${YELLOW}==> WARNING:${NC} $1"; }
error() { echo -e "${RED}==> ERROR:${NC} $1"; exit 1; }
info() { echo -e "${BLUE}==>${NC} $1"; }

# Print banner
banner() {
    echo -e "${BLUE}"
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║           Bitcoin-PoCX Guided Installer                   ║"
    echo "║                                                           ║"
    echo "║  Proof of Capacity blockchain - energy efficient mining   ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Detect OS
detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
        OS_LIKE=$ID_LIKE
    else
        error "Cannot detect OS. /etc/os-release not found."
    fi

    case "$OS" in
        ubuntu|debian|pop|linuxmint)
            PKG_MANAGER="apt"
            PKG_INSTALL="sudo apt install -y"
            PKG_UPDATE="sudo apt update"
            ;;
        fedora|rhel|centos|rocky|alma)
            PKG_MANAGER="dnf"
            PKG_INSTALL="sudo dnf install -y"
            PKG_UPDATE="sudo dnf check-update || true"
            ;;
        arch|manjaro|endeavouros)
            PKG_MANAGER="pacman"
            PKG_INSTALL="sudo pacman -S --noconfirm"
            PKG_UPDATE="sudo pacman -Sy"
            ;;
        *)
            # Check ID_LIKE for derivatives
            case "$OS_LIKE" in
                *debian*|*ubuntu*)
                    PKG_MANAGER="apt"
                    PKG_INSTALL="sudo apt install -y"
                    PKG_UPDATE="sudo apt update"
                    ;;
                *fedora*|*rhel*)
                    PKG_MANAGER="dnf"
                    PKG_INSTALL="sudo dnf install -y"
                    PKG_UPDATE="sudo dnf check-update || true"
                    ;;
                *arch*)
                    PKG_MANAGER="pacman"
                    PKG_INSTALL="sudo pacman -S --noconfirm"
                    PKG_UPDATE="sudo pacman -Sy"
                    ;;
                *)
                    error "Unsupported OS: $OS ($OS_LIKE)"
                    ;;
            esac
            ;;
    esac

    msg "Detected OS: $OS (package manager: $PKG_MANAGER)"
}

# Install dependencies
install_deps() {
    msg "Installing dependencies..."
    $PKG_UPDATE

    case "$PKG_MANAGER" in
        apt)
            $PKG_INSTALL curl tar openssl jq
            ;;
        dnf)
            $PKG_INSTALL curl tar openssl jq
            ;;
        pacman)
            $PKG_INSTALL curl tar openssl jq
            ;;
    esac
}

# Ask question with default
ask() {
    local prompt="$1"
    local default="$2"
    local var="$3"

    if [ "$YES_MODE" = "y" ]; then
        eval "$var=\"$default\""
        return
    fi

    if [ -n "$default" ]; then
        read -p "$prompt [$default]: " input
        eval "$var=\"${input:-$default}\""
    else
        read -p "$prompt: " input
        eval "$var=\"$input\""
    fi
}

# Ask yes/no question
ask_yn() {
    local prompt="$1"
    local default="$2"
    local var="$3"

    if [ "$YES_MODE" = "y" ]; then
        eval "$var=\"$default\""
        return
    fi

    while true; do
        read -p "$prompt [y/n] ($default): " input
        input="${input:-$default}"
        case "$input" in
            [Yy]*) eval "$var=y"; return ;;
            [Nn]*) eval "$var=n"; return ;;
            *) echo "Please answer y or n." ;;
        esac
    done
}

# Select role
select_role() {
    if [ -n "$ROLE" ]; then
        return
    fi

    echo ""
    info "Select your role:"
    echo "  1) Node Operator - Run a full node to support the network"
    echo "  2) Solo Miner    - Mine directly to your own wallet"
    echo "  3) Pool Miner    - Mine through a pool for consistent rewards"
    echo ""

    while true; do
        read -p "Enter choice [1-3]: " choice
        case "$choice" in
            1) ROLE="node-operator"; break ;;
            2) ROLE="solo-miner"; break ;;
            3) ROLE="pool-miner"; break ;;
            *) echo "Please enter 1, 2, or 3." ;;
        esac
    done

    msg "Selected role: $ROLE"
}

# Select network
select_network() {
    echo ""
    info "Select network:"
    echo "  1) Testnet (current - recommended)"
    echo "  2) Mainnet (after launch)"
    echo ""

    while true; do
        read -p "Enter choice [1-2] (1): " choice
        choice="${choice:-1}"
        case "$choice" in
            1) NETWORK="testnet"; break ;;
            2) NETWORK="mainnet"; break ;;
            *) echo "Please enter 1 or 2." ;;
        esac
    done

    msg "Selected network: $NETWORK"
}

# Get latest release URL from GitHub
get_latest_release() {
    local repo="$1"
    local pattern="$2"

    curl -s "https://api.github.com/repos/$repo/releases/latest" \
        | jq -r ".assets[] | select(.name | test(\"$pattern\")) | .browser_download_url" \
        | head -1
}

# Download and extract Bitcoin Core PoCX
install_bitcoin() {
    msg "Fetching latest Bitcoin Core PoCX release..."

    local url
    url=$(get_latest_release "PoC-Consortium/bitcoin" "x86_64-linux-gnu.tar.gz")

    if [ -z "$url" ]; then
        error "Could not find latest release"
    fi

    info "Downloading from: $url"

    mkdir -p "$INSTALL_DIR"
    cd "$INSTALL_DIR"

    curl -LO "$url"
    tar -xzf *.tar.gz
    rm -f *.tar.gz

    # Find bin directory
    BITCOIN_BIN=$(find . -type d -name "bin" | head -1)
    BITCOIN_BIN="$INSTALL_DIR/$BITCOIN_BIN"

    msg "Bitcoin Core PoCX installed to: $BITCOIN_BIN"

    # Verify
    "$BITCOIN_BIN/bitcoind" --version | head -1
}

# Download and extract PoCX Framework (plotter/miner)
install_pocx() {
    msg "Fetching latest PoCX Framework release..."

    local url
    url=$(get_latest_release "PoC-Consortium/pocx" "x86_64-unknown-linux-musl.tar.gz")

    if [ -z "$url" ]; then
        error "Could not find latest release"
    fi

    info "Downloading from: $url"

    cd "$INSTALL_DIR"

    curl -LO "$url"
    tar -xzf pocx-*.tar.gz
    rm -f pocx-*.tar.gz

    msg "PoCX Framework installed to: $INSTALL_DIR"

    # Verify
    ls -la "$INSTALL_DIR"/pocx-*
}

# Generate RPC password
generate_rpc_password() {
    RPC_PASSWORD=$(openssl rand -hex 32)
    msg "Generated RPC password"
}

# Create bitcoin.conf
create_bitcoin_conf() {
    msg "Creating bitcoin.conf..."

    mkdir -p "$DATA_DIR"

    local conf="$DATA_DIR/bitcoin.conf"

    if [ "$NETWORK" = "testnet" ]; then
        echo "testnet=1" > "$conf"
    fi

    if [ "$ROLE" = "node-operator" ]; then
        # Node operator: cookie auth, no wallet
        cat >> "$conf" << EOF
disablewallet=1
server=1
listen=1
maxconnections=40
dbcache=450
EOF
        if [ "$NETWORK" = "testnet" ]; then
            echo -e "\n[test]\nrpcport=18332" >> "$conf"
        else
            echo "rpcport=8332" >> "$conf"
        fi
    else
        # Miners need RPC password
        generate_rpc_password
        cat >> "$conf" << EOF
server=1
rpcuser=bitcoinrpc
rpcpassword=$RPC_PASSWORD
listen=1
maxconnections=40
dbcache=450
EOF
        if [ "$NETWORK" = "testnet" ]; then
            cat >> "$conf" << EOF

[test]
rpcport=18332
wallet=mining
EOF
        else
            cat >> "$conf" << EOF
rpcport=8332
wallet=mining
EOF
        fi
    fi

    msg "Created: $conf"
}

# Create miner.yaml
create_miner_conf() {
    msg "Creating miner configuration..."

    local rpc_port="8332"
    [ "$NETWORK" = "testnet" ] && rpc_port="18332"

    local miner_conf="$INSTALL_DIR/miner.yaml"

    if [ "$ROLE" = "solo-miner" ]; then
        cat > "$miner_conf" << EOF
chains:
  - name: 'Bitcoin-PoCX'
    rpc_transport: http
    rpc_host: '127.0.0.1'
    rpc_port: $rpc_port
    rpc_auth:
      type: user_pass
      username: 'bitcoinrpc'
      password: '$RPC_PASSWORD'
    block_time_seconds: 120
    submission_mode: wallet

# Add your plot directories here:
plot_dirs:
  # - '/path/to/plots'
EOF
    else
        # Pool miner
        cat > "$miner_conf" << EOF
chains:
  - name: 'Testnet Pool'
    rpc_transport: https
    rpc_host: 'pool.testnet.bitcoin-pocx.org'
    rpc_port: 443
    block_time_seconds: 120
    submission_mode: pool

# Add your plot directories here:
plot_dirs:
  # - '/path/to/plots'
EOF
    fi

    msg "Created: $miner_conf"
}

# Create dedicated bitcoin user
create_bitcoin_user() {
    if id "bitcoin" &>/dev/null; then
        warn "User 'bitcoin' already exists"
        return
    fi

    msg "Creating 'bitcoin' system user..."
    sudo useradd -r -m -d /var/lib/bitcoin-pocx -s /sbin/nologin bitcoin
    sudo mkdir -p /var/lib/bitcoin-pocx/.bitcoin-pocx
    sudo chown -R bitcoin:bitcoin /var/lib/bitcoin-pocx

    msg "Created user 'bitcoin' with home /var/lib/bitcoin-pocx"
}

# Install systemd services
install_systemd_services() {
    msg "Installing systemd services..."

    # Install binaries system-wide
    sudo install -m 0755 "$BITCOIN_BIN"/* /usr/local/bin/

    local data_dir="/var/lib/bitcoin-pocx/.bitcoin-pocx"

    # Copy config
    sudo cp "$DATA_DIR/bitcoin.conf" "$data_dir/"
    sudo chown bitcoin:bitcoin "$data_dir/bitcoin.conf"

    # bitcoind service
    sudo tee /etc/systemd/system/bitcoind.service > /dev/null << EOF
[Unit]
Description=Bitcoin PoCX Node
After=network-online.target
Wants=network-online.target

[Service]
Type=forking
User=bitcoin
Group=bitcoin
ExecStart=/usr/local/bin/bitcoind -daemon -datadir=$data_dir
ExecStop=/usr/local/bin/bitcoin-cli -datadir=$data_dir stop
Restart=on-failure
RestartSec=30
TimeoutStartSec=60
TimeoutStopSec=120

[Install]
WantedBy=multi-user.target
EOF

    msg "Created bitcoind.service"

    # Miner service (if applicable)
    if [ "$ROLE" = "solo-miner" ] || [ "$ROLE" = "pool-miner" ]; then
        # Install miner binary
        sudo install -m 0755 "$INSTALL_DIR"/pocx_miner /usr/local/bin/

        # Copy miner config
        sudo cp "$INSTALL_DIR/miner.yaml" "$data_dir/"
        sudo chown bitcoin:bitcoin "$data_dir/miner.yaml"

        local miner_after="network-online.target"
        local miner_wants="network-online.target"

        if [ "$ROLE" = "solo-miner" ]; then
            miner_after="bitcoind.service"
            miner_wants=""
        fi

        sudo tee /etc/systemd/system/pocx_miner.service > /dev/null << EOF
[Unit]
Description=PoCX Miner
After=$miner_after
${miner_wants:+Wants=$miner_wants}

[Service]
Type=simple
User=bitcoin
Group=bitcoin
ExecStart=/usr/local/bin/pocx_miner --config $data_dir/miner.yaml
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

        msg "Created pocx_miner.service"
    fi

    sudo systemctl daemon-reload
    msg "Systemd services installed"
}

# Create wallet
create_wallet() {
    msg "Creating wallet..."

    local cli_args=""
    [ "$NETWORK" = "testnet" ] && cli_args="-testnet"

    # Start node temporarily if not running
    local started_node="n"
    if ! pgrep -x bitcoind > /dev/null; then
        msg "Starting node temporarily..."
        "$BITCOIN_BIN/bitcoind" -daemon
        started_node="y"
        sleep 5
    fi

    # Wait for node to be ready
    info "Waiting for node to be ready..."
    for i in {1..30}; do
        if "$BITCOIN_BIN/bitcoin-cli" $cli_args getblockchaininfo &>/dev/null; then
            break
        fi
        sleep 2
    done

    # Create wallet
    "$BITCOIN_BIN/bitcoin-cli" $cli_args createwallet "mining" || warn "Wallet may already exist"

    # Get address
    MINING_ADDRESS=$("$BITCOIN_BIN/bitcoin-cli" $cli_args getnewaddress "mining_rewards")

    echo ""
    msg "Your mining address: $MINING_ADDRESS"
    echo ""
    warn "SAVE THIS ADDRESS! You need it for plotting."
    echo ""

    if [ "$started_node" = "y" ]; then
        info "Note: Node is still running for initial sync. Stop with: bitcoin-cli $cli_args stop"
    fi
}

# Print summary
print_summary() {
    echo ""
    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                   Installation Complete                    ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Role:      $ROLE"
    echo "Network:   $NETWORK"
    echo "Install:   $INSTALL_DIR"
    echo "Data:      $DATA_DIR"
    echo ""

    if [ "$INSTALL_SYSTEMD" = "y" ]; then
        echo "Systemd services installed. Start with:"
        echo "  sudo systemctl start bitcoind"
        [ "$ROLE" != "node-operator" ] && echo "  sudo systemctl start pocx_miner"
    else
        echo "Start manually:"
        echo "  $BITCOIN_BIN/bitcoind -daemon"
    fi

    echo ""

    if [ "$ROLE" != "node-operator" ]; then
        echo "Mining address: $MINING_ADDRESS"
        echo ""
        echo "Next steps:"
        echo "  1. Wait for blockchain to sync"
        echo "  2. Create plots: $INSTALL_DIR/pocx_plotter -i $MINING_ADDRESS -p /path/to/plots -w 100 -x 1"
        echo "  3. Update miner.yaml with plot paths"
        echo "  4. Start mining"

        if [ "$ROLE" = "pool-miner" ]; then
            echo ""
            echo "For pool mining, also create a forging assignment:"
            local cli_args=""
            [ "$NETWORK" = "testnet" ] && cli_args="-testnet"
            echo "  bitcoin-cli $cli_args create_assignment $MINING_ADDRESS POOL_FORGING_ADDRESS"
        fi
    fi

    echo ""
    echo "Documentation: https://poc-consortium.github.io/bitcoin-pocx-docs/"
    echo ""
}

# Parse arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --role)
                ROLE="$2"
                shift 2
                ;;
            --testnet)
                NETWORK="testnet"
                shift
                ;;
            --mainnet)
                NETWORK="mainnet"
                shift
                ;;
            --pool-url)
                POOL_URL="$2"
                shift 2
                ;;
            --yes|-y)
                YES_MODE="y"
                shift
                ;;
            --help|-h)
                echo "Usage: $0 [OPTIONS]"
                echo ""
                echo "Options:"
                echo "  --role ROLE       Set role: node-operator, solo-miner, pool-miner"
                echo "  --testnet         Use testnet (default)"
                echo "  --mainnet         Use mainnet"
                echo "  --pool-url URL    Set pool URL (for pool-miner)"
                echo "  --yes, -y         Non-interactive mode with defaults"
                echo "  --help, -h        Show this help"
                exit 0
                ;;
            *)
                error "Unknown option: $1"
                ;;
        esac
    done
}

# Main
main() {
    parse_args "$@"
    banner
    detect_os
    install_deps

    select_role
    select_network

    # Role-specific questions
    if [ "$ROLE" = "pool-miner" ] && [ -z "$POOL_URL" ]; then
        ask "Enter pool URL" "" POOL_URL
        [ -z "$POOL_URL" ] && error "Pool URL is required for pool mining"
    fi

    ask_yn "Create dedicated 'bitcoin' system user?" "y" CREATE_USER
    ask_yn "Install systemd services?" "y" INSTALL_SYSTEMD

    echo ""
    info "Summary:"
    echo "  Role:           $ROLE"
    echo "  Network:        $NETWORK"
    echo "  Create user:    $CREATE_USER"
    echo "  Systemd:        $INSTALL_SYSTEMD"
    echo ""

    if [ "$YES_MODE" != "y" ]; then
        ask_yn "Proceed with installation?" "y" PROCEED
        [ "$PROCEED" != "y" ] && exit 0
    fi

    # Install
    install_bitcoin

    if [ "$ROLE" != "node-operator" ]; then
        install_pocx
    fi

    if [ "$CREATE_USER" = "y" ]; then
        create_bitcoin_user
        DATA_DIR="/var/lib/bitcoin-pocx/.bitcoin-pocx"
    fi

    create_bitcoin_conf

    if [ "$ROLE" != "node-operator" ]; then
        create_miner_conf
    fi

    if [ "$INSTALL_SYSTEMD" = "y" ]; then
        install_systemd_services
    fi

    if [ "$ROLE" != "node-operator" ]; then
        create_wallet
    fi

    print_summary
}

main "$@"
