#!/bin/bash

# ==============================================================================
# Premium Port Forwarding Setup for Armbian / Orange Pi to DVR
# ==============================================================================
# Easily redirect traffic from your Armbian IP to your local DVR IP.
# Supports both TCP and UDP protocols (ideal for web, SDK, and RTSP video).
# ==============================================================================

# Colors for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Print header
echo -e "${BLUE}${BOLD}===================================================${NC}"
echo -e "${BLUE}${BOLD}        ARMBIAN TO DVR PORT FORWARDING SETUP       ${NC}"
echo -e "${BLUE}${BOLD}              Optimized for Orange Pi              ${NC}"
echo -e "${BLUE}${BOLD}===================================================${NC}"

# Check if script is run as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[✘] Please run this script as root (sudo bash install.sh)${NC}"
    exit 1
fi

# Ports to forward
DEFAULT_PORTS=("80" "443" "554" "7660" "8000" "8080")

# Get system IP addresses for suggestions
SYS_IPS=$(hostname -I)
PRIMARY_IP=$(echo "$SYS_IPS" | awk '{print $1}')

echo -e "\n${BLUE}[i] Network Configuration:${NC}"
echo -e "    Detected Armbian IP(s): ${GREEN}${SYS_IPS}${NC}"
echo -e "    Primary interface IP:   ${GREEN}${PRIMARY_IP}${NC}"

# 1. Input DVR IP Address
echo -e "\n${BOLD}1. Set DVR Destination IP:${NC}"
read -p "Enter the local IP address of your DVR (e.g., 192.168.1.100): " DVR_IP

# Validate IP address format
while [[ ! "$DVR_IP" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; do
    read -p "Invalid IP format. Please enter a valid DVR IP (e.g., 192.168.1.100): " DVR_IP
done

echo -e " -> Target DVR IP set to: ${GREEN}$DVR_IP${NC}"

# 2. Confirming ports
echo -e "\n${BOLD}2. Ports to be Forwarded (TCP & UDP):${NC}"
echo -e "The script will forward: ${GREEN}${DEFAULT_PORTS[*]}${NC}"

# 3. Tailscale Setup (Optional)
echo -e "\n${BOLD}3. Tailscale Setup (Optional):${NC}"
read -p "Do you want to install and log in to Tailscale? (y/N): " install_ts
if [[ "$install_ts" =~ ^[Yy]$ ]]; then
    if ! command -v tailscale >/dev/null 2>&1; then
        echo -e "${BLUE}[i] Installing Tailscale...${NC}"
        curl -fsSL https://tailscale.com/install.sh | sh
    else
        echo -e "${GREEN}[✔] Tailscale is already installed.${NC}"
    fi

    # Check if logged in
    if tailscale status >/dev/null 2>&1; then
        echo -e "${GREEN}[✔] Tailscale is already logged in and active.${NC}"
    else
        echo -e "${BLUE}[i] Logging in to Tailscale...${NC}"
        read -p "Enter your Tailscale Auth Key (Press Enter to log in manually via browser URL): " TS_KEY
        if [ -n "$TS_KEY" ]; then
            tailscale up --authkey="$TS_KEY"
        else
            echo -e "${YELLOW}[i] Please open the link below to authenticate your device:${NC}"
            tailscale up
        fi
    fi
fi

# 4. Enable Kernel IP Forwarding
echo -e "\n${BLUE}[i] Enabling IP Forwarding in Linux kernel...${NC}"
sysctl -w net.ipv4.ip_forward=1 >/dev/null

# Persist in sysctl.conf
if grep -q "net.ipv4.ip_forward" /etc/sysctl.conf; then
    sed -i 's/#\?net.ipv4.ip_forward\s*=\s*.*/net.ipv4.ip_forward=1/g' /etc/sysctl.conf
else
    echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
fi
echo -e "${GREEN}[✔] Kernel IP forwarding enabled and persisted.${NC}"

# 5. Configure iptables rules
echo -e "\n${BLUE}[i] Applying iptables NAT rules (TCP & UDP)...${NC}"

# Ensure MASQUERADE rule is set
if ! iptables -t nat -C POSTROUTING -j MASQUERADE 2>/dev/null; then
    iptables -t nat -A POSTROUTING -j MASQUERADE
fi

# Ensure ESTABLISHED,RELATED forwarding is allowed
if ! iptables -C FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT 2>/dev/null; then
    iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT
fi

# Apply rules per port
for port in "${DEFAULT_PORTS[@]}"; do
    # Clean up existing rules targeting this port to avoid duplicates
    while iptables -t nat -D PREROUTING -p tcp --dport "$port" -j DNAT 2>/dev/null; do :; done
    while iptables -t nat -D PREROUTING -p udp --dport "$port" -j DNAT 2>/dev/null; do :; done
    while iptables -D FORWARD -p tcp --dport "$port" -d "$DVR_IP" -j ACCEPT 2>/dev/null; do :; done
    while iptables -D FORWARD -p udp --dport "$port" -d "$DVR_IP" -j ACCEPT 2>/dev/null; do :; done
    
    # Add new DNAT rules
    iptables -t nat -A PREROUTING -p tcp --dport "$port" -j DNAT --to-destination "$DVR_IP:$port"
    iptables -t nat -A PREROUTING -p udp --dport "$port" -j DNAT --to-destination "$DVR_IP:$port"
    
    # Add FORWARD rules
    iptables -A FORWARD -p tcp --dport "$port" -d "$DVR_IP" -j ACCEPT
    iptables -A FORWARD -p udp --dport "$port" -d "$DVR_IP" -j ACCEPT
done

echo -e "${GREEN}[✔] iptables rules configured successfully.${NC}"

# 6. Open ports on UFW firewall if present
if command -v ufw >/dev/null 2>&1; then
    echo -e "${BLUE}[i] Configuring UFW firewall rules...${NC}"
    
    # Set default forward policy to ACCEPT in UFW so it doesn't block routed traffic
    if [ -f /etc/default/ufw ]; then
        sed -i 's/DEFAULT_FORWARD_POLICY="DROP"/DEFAULT_FORWARD_POLICY="ACCEPT"/g' /etc/default/ufw
    fi
    
    for port in "${DEFAULT_PORTS[@]}"; do
        ufw allow "$port"/tcp comment "DVR Forward TCP $port" >/dev/null
        ufw allow "$port"/udp comment "DVR Forward UDP $port" >/dev/null
    done
    ufw reload >/dev/null
    echo -e "${GREEN}[✔] UFW firewall ports opened and forwarding allowed.${NC}"
fi

# 7. Save rules to persist on reboot
echo -e "${BLUE}[i] Saving iptables rules for persistent boot...${NC}"

if ! dpkg -s iptables-persistent >/dev/null 2>&1; then
    echo -e "${BLUE}[i] Installing required package (iptables-persistent)...${NC}"
    export DEBIAN_FRONTEND=noninteractive
    
    # Pre-configure debconf to avoid prompts
    if ! command -v debconf-set-selections >/dev/null 2>&1; then
        echo -e "${BLUE}[i] Installing debconf-utils...${NC}"
        apt-get install -y debconf-utils >/dev/null 2>&1
    fi
    echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections 2>/dev/null
    echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections 2>/dev/null
    
    # Install package
    apt-get install -y iptables-persistent
fi

if command -v netfilter-persistent >/dev/null 2>&1; then
    netfilter-persistent save >/dev/null
elif command -v iptables-save >/dev/null 2>&1; then
    iptables-save > /etc/iptables/rules.v4
fi
echo -e "${GREEN}[✔] Rules successfully saved and will load on boot.${NC}"

# Get public IP and Tailscale IP (if active)
TAILSCALE_IP=$(ip addr show dev tailscale0 2>/dev/null | grep -Eo 'inet [0-9.]+' | cut -d' ' -f2)

# Print receipt
echo -e "\n${GREEN}${BOLD}===================================================${NC}"
echo -e "${GREEN}${BOLD}             FORWARDING CONFIGURATION COMPLETED!   ${NC}"
echo -e "${GREEN}${BOLD}===================================================${NC}"
echo -e "Armbian IP:     ${GREEN}$PRIMARY_IP${NC}"
if [ -n "$TAILSCALE_IP" ]; then
    echo -e "Tailscale IP:   ${GREEN}$TAILSCALE_IP${NC}"
fi
echo -e "DVR Target IP:  ${GREEN}$DVR_IP${NC}"
echo -e "Forwarded Ports: ${GREEN}${DEFAULT_PORTS[*]}${NC}"
echo -e "Protocols:      ${GREEN}TCP & UDP${NC}"
echo -e "---------------------------------------------------"
echo -e "You can now access your DVR directly using your"
if [ -n "$TAILSCALE_IP" ]; then
    echo -e "Tailscale IP:   ${BOLD}http://$TAILSCALE_IP${NC}"
else
    echo -e "Armbian IP:     ${BOLD}http://$PRIMARY_IP${NC}"
fi
echo -e "==================================================="
