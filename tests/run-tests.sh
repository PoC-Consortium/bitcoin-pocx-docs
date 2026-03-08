#!/bin/bash
#
# Test runner for Bitcoin-PoCX documentation
#
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCS_DIR="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

msg() { echo -e "${GREEN}==>${NC} $1"; }
error() { echo -e "${RED}==>${NC} $1"; }
warn() { echo -e "${YELLOW}==>${NC} $1"; }

# Default values
DISTRO="${1:-ubuntu}"
ROLE="${2:-node-operator}"
INTERACTIVE="${3:-false}"

usage() {
    echo "Usage: $0 [DISTRO] [ROLE] [--interactive]"
    echo ""
    echo "DISTRO: ubuntu (default), fedora, arch"
    echo "ROLE: node-operator (default), solo-miner, pool-miner"
    echo ""
    echo "Examples:"
    echo "  $0                          # Test node-operator on Ubuntu"
    echo "  $0 fedora solo-miner        # Test solo-miner on Fedora"
    echo "  $0 ubuntu node-operator --interactive  # Interactive mode"
}

# Build Docker image
build_image() {
    local dockerfile="$SCRIPT_DIR/dockerfiles/${DISTRO}.Dockerfile"

    if [ ! -f "$dockerfile" ]; then
        error "Dockerfile not found: $dockerfile"
        exit 1
    fi

    msg "Building Docker image for $DISTRO..."
    docker build -t "pocx-docs-test-$DISTRO" -f "$dockerfile" "$SCRIPT_DIR/dockerfiles"
}

# Run interactive container
run_interactive() {
    msg "Starting interactive container ($DISTRO)..."
    msg "Docs are mounted at /docs"
    echo ""
    docker run -it --rm \
        -v "$DOCS_DIR:/docs:ro" \
        "pocx-docs-test-$DISTRO" \
        bash
}

# Run BATS tests
run_bats() {
    local test_file="$SCRIPT_DIR/bats/${ROLE}.bats"

    if [ ! -f "$test_file" ]; then
        error "Test file not found: $test_file"
        exit 1
    fi

    msg "Running BATS tests for $ROLE on $DISTRO..."

    docker run --rm \
        -v "$DOCS_DIR:/docs:ro" \
        -v "$SCRIPT_DIR/bats:/tests:ro" \
        -e "NETWORK=testnet" \
        "pocx-docs-test-$DISTRO" \
        bash -c "
            # Install BATS
            cd /tmp
            curl -sL https://github.com/bats-core/bats-core/archive/refs/tags/v1.10.0.tar.gz | tar xz
            cd bats-core-1.10.0
            ./install.sh /usr/local 2>/dev/null || sudo ./install.sh /usr/local

            # Run tests
            bats /tests/${ROLE}.bats
        "
}

# Main
case "$3" in
    --interactive|-i)
        INTERACTIVE="true"
        ;;
    --help|-h)
        usage
        exit 0
        ;;
esac

build_image

if [ "$INTERACTIVE" = "true" ]; then
    run_interactive
else
    run_bats
fi
