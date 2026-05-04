#!/usr/bin/env bash
# sysinfo.sh - Display system information

set -euo pipefail

usage() {
    cat <<EOF
Usage: $0 [options]

Options:
  -h, --help    Show this help message
  -a, --all     Show all information (default)
  -s, --short   Show only essential information
  -f, --full    Show detailed information including hardware

Examples:
  $0          # Show all information
  $0 -s       # Show short version
EOF
    exit 0
}

# Parse arguments
SHOW_ALL=true
SHOW_SHORT=false
SHOW_FULL=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            usage
            ;;
        -a|--all)
            SHOW_ALL=true
            SHOW_SHORT=false
            SHOW_FULL=false
            shift
            ;;
        -s|--short)
            SHOW_ALL=false
            SHOW_SHORT=true
            SHOW_FULL=false
            shift
            ;;
        -f|--full)
            SHOW_ALL=false
            SHOW_SHORT=false
            SHOW_FULL=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Functions for different sections
get_os_info() {
    echo "=== System Information ==="
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        echo "OS: $PRETTY_NAME"
    else
        echo "OS: $(uname -s) $(uname -r)"
    fi
    echo "Hostname: $(hostname)"
    echo "Kernel: $(uname -r)"
    echo "Architecture: $(uname -m)"
    echo ""
}

get_uptime_info() {
    echo "=== Uptime ==="
    uptime -p
    echo ""
}

get_cpu_info() {
    echo "=== CPU Information ==="
    if [ "$SHOW_FULL" = true ] || [ "$SHOW_ALL" = true ]; then
        if command -v lscpu >/dev/null 2>&1; then
            lscpu | grep -E 'Model name|Socket\(s|Core\(s\) per socket|Thread\(s\) per core|CPU\(s\)|Architecture'
        else
            echo "Model name: $(grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | sed 's/^ *//')"
            echo "CPU cores: $(grep -c 'processor' /proc/cpuinfo)"
        fi
    else
        echo "CPU: $(grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | sed 's/^ *//')"
        echo "Cores: $(grep -c 'processor' /proc/cpuinfo)"
    fi
    echo ""
}

get_memory_info() {
    echo "=== Memory Information ==="
    if [ "$SHOW_FULL" = true ] || [ "$SHOW_ALL" = true ]; then
        free -h
    else
        mem_total=$(free -h | awk '/Mem:/ {print $2}')
        mem_used=$(free -h | awk '/Mem:/ {print $3}')
        echo "RAM: $mem_used used / $mem_total total"
    fi
    echo ""
}

get_disk_info() {
    echo "=== Disk Usage ==="
    if [ "$SHOW_FULL" = true ] || [ "$SHOW_ALL" = true ]; then
        df -hT | grep -E 'Filesystem|ext4|xfs|btrfs|tmpfs'
    else
        df -h | awk '$NF=="/"{printf "Disk: %d/%d GB (%s used)\n", $3,$2,$5}'
    fi
    echo ""
}

get_network_info() {
    echo "=== Network Information ==="
    if [ "$SHOW_FULL" = true ] || [ "$SHOW_ALL" = true ]; then
        ip -brief address show | grep -v 'LOOPBACK'
    else
        ip -brief address show | grep -v 'LOOPBACK' | head -3
    fi
    echo ""
}

# Main execution
if [ "$SHOW_SHORT" = true ]; then
    get_os_info
    get_uptime_info
    get_cpu_info
    get_memory_info
    get_disk_info
elif [ "$SHOW_FULL" = true ]; then
    get_os_info
    get_uptime_info
    get_cpu_info
    get_memory_info
    get_disk_info
    get_network_info
else
    # Default (all)
    get_os_info
    get_uptime_info
    get_cpu_info
    get_memory_info
    get_disk_info
    get_network_info
fi