#!/bin/bash

# ==============================================================================
# Port Forwarding Uninstaller for Armbian / Orange Pi to DVR
# ==============================================================================
# Removes all iptables port forwarding, UFW configurations, and kernel settings.
# ==============================================================================

# Colors for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Print header
echo -e "${RED}${BOLD}===================================================${NC}"
echo -e "${RED}${BOLD}     ARMBIAN TO DVR PORT FORWARDING UNINSTALLER    ${NC}"
echo -e "${RED}${BOLD}===================================================${NC}"

# Check if script is run as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[✘] Please run this script as root (sudo bash uninstall.sh)${NC}"
    exit 1
fi

# Ports to clean up
DEFAULT_PORTS=("80" "443" "554" "7660" "8000" "8080")

# 1. Disable Kernel IP Forwarding
echo -e "\n${BLUE}[i] Disabling IP Forwarding in Linux kernel...${NC}"
sysctl -w net.ipv4.ip_forward=0 >/dev/null

# Comment out in sysctl.conf
if grep -q "^net.ipv4.ip_forward=1" /etc/sysctl.conf; then
    sed -i 's/^net.ipv4.ip_forward=1/#net.ipv4.ip_forward=1/g' /etc/sysctl.conf
fi
echo -e "${GREEN}[✔] Kernel IP forwarding disabled and reverted in sysctl.conf.${NC}"

# 2. Remove iptables NAT and FORWARD rules
echo -e "\n${BLUE}[i] Removing iptables NAT and FORWARD rules for ports: ${DEFAULT_PORTS[*]}...${NC}"

for port in "${DEFAULT_PORTS[@]}"; do
    # Remove DNAT rules
    while iptables -t nat -D PREROUTING -p tcp --dport "$port" -j DNAT 2>/dev/null; do :; done
    while iptables -t nat -D PREROUTING -p udp --dport "$port" -j DNAT 2>/dev/null; do :; done
    
    # Remove FORWARD rules
    while iptables -D FORWARD -p tcp --dport "$port" -j ACCEPT 2>/dev/null; do :; done
    while iptables -D FORWARD -p udp --dport "$port" -j ACCEPT 2>/dev/null; do :; done
done

# Clean up MASQUERADE
while iptables -t nat -D POSTROUTING -j MASQUERADE 2>/dev/null; do :; done

echo -e "${GREEN}[✔] iptables rules cleared.${NC}"

# 3. Clean up UFW configurations
if command -v ufw >/dev/null 2>&1; then
    echo -e "\n${BLUE}[i] Reverting UFW firewall rules...${NC}"
    
    # Restore DEFAULT_FORWARD_POLICY to DROP in UFW
    if [ -f /etc/default/ufw ]; then
        sed -i 's/DEFAULT_FORWARD_POLICY="ACCEPT"/DEFAULT_FORWARD_POLICY="DROP"/g' /etc/default/ufw
    fi
    
    for port in "${DEFAULT_PORTS[@]}"; do
        ufw delete allow "$port"/tcp >/dev/null 2>&1
        ufw delete allow "$port"/udp >/dev/null 2>&1
    done
    ufw reload >/dev/null
    echo -e "${GREEN}[✔] UFW firewall rules reverted.${NC}"
fi

# 4. Save rules to persist reboot
echo -e "\n${BLUE}[i] Saving persistent iptables state...${NC}"
if command -v netfilter-persistent >/dev/null 2>&1; then
    netfilter-persistent save >/dev/null
elif command -v iptables-save >/dev/null 2>&1; then
    iptables-save > /etc/iptables/rules.v4
fi
echo -e "${GREEN}[✔] Rules successfully saved (persistent settings cleared).${NC}"

echo -e "\n${GREEN}${BOLD}===================================================${NC}"
echo -e "${GREEN}${BOLD}          UNINSTALL COMPLETED SUCCESSFULLY         ${NC}"
echo -e "${GREEN}${BOLD}===================================================${NC}"
echo -e "All port forwarding rules from Armbian to DVR"
echo -e "have been removed and system configuration is restored."
echo -e "==================================================="
