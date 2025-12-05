#!/bin/bash

# Bastion Host Startup Script for Existing Network
# This script runs when the bastion host starts up

LOG_FILE="/var/log/bastion-setup.log"
BASTION_SCRIPTS_DIR="/opt/bastion/scripts"

# Function to log messages
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> $LOG_FILE
    echo "$1"
}

# Create scripts directory
mkdir -p $BASTION_SCRIPTS_DIR
chmod 755 $BASTION_SCRIPTS_DIR

log_message "Starting bastion host configuration..."

# Update system packages
log_message "Updating system packages..."
apt-get update >> $LOG_FILE 2>&1
apt-get upgrade -y >> $LOG_FILE 2>&1

# Install common utilities
log_message "Installing common utilities..."
apt-get install -y \
    htop \
    net-tools \
    dnsutils \
    curl \
    wget \
    jq \
    unzip \
    tmux \
    screen \
    auditd \
    fail2ban >> $LOG_FILE 2>&1

# Configure system settings
log_message "Configuring system settings..."

# Set timezone
timedatectl set-timezone UTC

# Configure SSH security
log_message "Configuring SSH security..."
sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/#PermitRootLogin prohibit-ssh/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/#ClientAliveInterval 0/ClientAliveInterval 300/' /etc/ssh/sshd_config
sed -i 's/#ClientAliveCountMax 3/ClientAliveCountMax 2/' /etc/ssh/sshd_config

# Configure fail2ban for SSH protection
cat << 'EOF' > /etc/fail2ban/jail.local
[sshd]
enabled = true
port = ssh
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600
EOF

systemctl enable fail2ban >> $LOG_FILE 2>&1
systemctl start fail2ban >> $LOG_FILE 2>&1

# Configure auditd for monitoring
cat << 'EOF' > /etc/audit/rules.d/bastion.rules
-w /var/log/faillog -p wa -k logins
-w /var/log/lastlog -p wa -k logins
-w /etc/ssh/sshd_config -p wa -k sshd_config
-a always,exit -F arch=b64 -S connect -F a2=1024 -F success=0 -k network_connections
EOF

systemctl enable auditd >> $LOG_FILE 2>&1
systemctl start auditd >> $LOG_FILE 2>&1

# Create bastion utilities
log_message "Creating bastion utilities..."

# Network diagnostic script
cat << 'EOF' > $BASTION_SCRIPTS_DIR/network-check.sh
#!/bin/bash
echo "=== Network Interface Configuration ==="
ip addr show
echo -e "\n=== Routing Table ==="
ip route show
echo -e "\n=== DNS Configuration ==="
cat /etc/resolv.conf
echo -e "\n=== Connectivity Test ==="
ping -c 3 8.8.8.8
EOF
chmod +x $BASTION_SCRIPTS_DIR/network-check.sh

# Security check script
cat << 'EOF' > $BASTION_SCRIPTS_DIR/security-check.sh
#!/bin/bash
echo "=== Current SSH Sessions ==="
who
echo -e "\n=== Failed Login Attempts ==="
grep "Failed password" /var/log/auth.log | tail -10
echo -e "\n=== Recent Logins ==="
last -10
echo -e "\n=== Firewall Rules ==="
iptables -L -n
EOF
chmod +x $BASTION_SCRIPTS_DIR/security-check.sh

# Restart SSH service to apply changes
log_message "Restarting SSH service..."
systemctl restart ssh >> $LOG_FILE 2>&1

# Create login banner
cat << 'EOF' > /etc/motd
╔═══════════════════════════════════════════════════════════╗
║                    SECURE BASTION HOST                   ║
║                  AUTHORIZED ACCESS ONLY                  ║
║                                                           ║
║  All activities are monitored and logged.                ║
║  Unauthorized access is prohibited.                       ║
║  By accessing this system, you agree to compliance       ║
║  with company security policies.                          ║
╚═══════════════════════════════════════════════════════════╝

EOF

# Set proper permissions on log files
chmod 600 $LOG_FILE
chown root:root $LOG_FILE

log_message "Bastion host configuration completed successfully"

# Display completion message
echo "Bastion host setup complete. Check $LOG_FILE for details."