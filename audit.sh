#!/usr/bin/env bash

RED="\033[0;31m"
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
NC="\033[0m"

pass() { echo -e "${GREEN}[PASS]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
fail() { echo -e "${RED}[FAIL]${NC} $1"; }

echo "Starting system security audit..."
echo

# Detect OS
OS="$(uname -s)"
case "$OS" in
    Linux*) OS_TYPE="Linux" ;;
    Darwin*) OS_TYPE="macOS" ;;
    *) OS_TYPE="Unknown" ;;
esac

echo "Detected OS: $OS_TYPE"
echo

# Check firewall
if [[ "$OS_TYPE" == "Linux" ]]; then
    if command -v ufw >/dev/null && ufw status | grep -q active; then
        pass "Firewall (ufw) is enabled"
    else
        warn "Firewall (ufw) is not enabled"
    fi
elif [[ "$OS_TYPE" == "macOS" ]]; then
    if /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate | grep -q enabled; then
        pass "macOS Firewall is enabled"
    else
        warn "macOS Firewall is disabled"
    fi
fi

# Check SSH root login
if [[ -f /etc/ssh/sshd_config ]]; then
    if grep -q "^PermitRootLogin no" /etc/ssh/sshd_config; then
        pass "Root login over SSH is disabled"
    else
        warn "Root login over SSH may be enabled"
    fi
else
    warn "SSH configuration file not found"
fi

# Check disk encryption (basic)
if [[ "$OS_TYPE" == "Linux" ]]; then
    warn "Disk encryption check requires manual verification (LUKS)"
elif [[ "$OS_TYPE" == "macOS" ]]; then
    if fdesetup status | grep -q "On"; then
        pass "FileVault is enabled"
    else
        fail "FileVault is disabled"
    fi
fi

echo
echo "Audit completed."
