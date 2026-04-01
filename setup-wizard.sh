#!/bin/bash

# --- 1. NETWORK & DISCOVERY SETUP ---
# Ensure mDNS and Wizard port are open in the firewall
ufw allow 5353/udp > /dev/null
ufw allow 5454/tcp > /dev/null
ufw allow 22/tcp > /dev/null
ufw --force enable > /dev/null

# Set the hostname for mDNS (privacy-box.local)
hostnamectl set-hostname privacy-box
systemctl restart avahi-daemon

# --- 2. WELCOME SCREEN ---
whiptail --title "Privacy-Box Setup" --msgbox \
"Welcome to the Privacy-Box Initial Setup! 

This wizard will configure your password, network discovery, and media stack.
Access this interface at: http://privacy-box.local:5454" 12 70

# --- 3. CHANGE USER PASSWORD ---
# Target the default 'ubuntu' user
while true; do
    NEW_PASS=$(whiptail --passwordbox "Set a new password for the 'ubuntu' user:" 10 60 3>&1 1>&2 2>&3)
    CONFIRM_PASS=$(whiptail --passwordbox "Confirm the new password:" 10 60 3>&1 1>&2 2>&3)

    if [ "$NEW_PASS" = "$CONFIRM_PASS" ] && [ ! -z "$NEW_PASS" ]; then
        echo "ubuntu:$NEW_PASS" | chpasswd
        whiptail --msgbox "Password updated successfully!" 8 45
        break
    else
        whiptail --msgbox "Passwords do not match or are empty. Try again." 8 45
    fi
done

# --- 4. TAILSCALE SETUP ---
TS_CHOICE=$(whiptail --title "Tailscale VPN" --menu "Would you like to enable Tailscale for remote access?" 15 60 3 \
"1" "Enter Auth Key (Recommended)" \
"2" "Interactive Login (After Setup)" \
"3" "Skip Tailscale" 3>&1 1>&2 2>&3)

case $TS_CHOICE in
    1)
        TS_KEY=$(whiptail --inputbox "Paste your Tailscale Auth Key (tskey-auth-...):" 10 60 3>&1 1>&2 2>&3)
        echo "TS_AUTHKEY=$TS_KEY" > /opt/setup/.env
        ;;
    *)
        echo "TS_AUTHKEY=" > /opt/setup/.env
        ;;
esac

# --- 5. INITIALIZE FOLDER STRUCTURE ---
whiptail --infobox "Creating media and config directories..." 8 45
/opt/setup/create-folders.sh

# --- 6. LAUNCH DOCKER STACK ---
whiptail --title "Starting Services" --yesno \
"Folders are ready. Should we pull and start Immich, Plex, and the rest of the stack now?" 10 60

if [ $? -eq 0 ]; then
    cd /opt/setup
    # Standard PUID/PGID for the 'ubuntu' user
    echo "PUID=1000" >> /opt/setup/.env
    echo "PGID=1000" >> /opt/setup/.env
    
    # Run Docker Compose in the background
    docker-compose up -d
    whiptail --msgbox "Docker services are starting in the background. It may take a few minutes for Immich and Plex to become reachable." 10 70
fi

# --- 7. CLEANUP & EXIT ---
whiptail --title "Setup Complete" --msgbox \
"Configuration finished! 

Your server is now: privacy-box.local
The setup wizard will now close and disable itself for security." 12 60

# Secure the system: Close the wizard port and disable the service
ufw delete allow 5454/tcp
systemctl disable setup-wizard.service

# Exit the script
exit 0