#!/bin/bash

# ========================================================
#       Adobe Acrobat Blocker for macOS
# ========================================================
#
# Blocks Adobe Acrobat "phoning home" by rerouting known
# telemetry and update servers to 0.0.0.0 in /etc/hosts.
# Automatically flushes macOS DNS cache.
#
# ========================================================

# List of Adobe Domains to Block
DOMAINS=(
"lm.licenses.adobe.com"
"lmlicenses.wip4.adobe.com"
"hlrcv.stage.adobe.com"
"practivate.adobe.com"
"activate.adobe.com"
"activate.wip4.adobe.com"
"ereview.adobe.com"
"wip3.adobe.com"
"activate-sea.adobe.com"
"wwis-dubc1-vip60.adobe.com"
"activate-sjc0.adobe.com"
"adobe-dns.adobe.com"
"adobe-dns-2.adobe.com"
"adobe-dns-3.adobe.com"
"hl2rcv.adobe.com"
"api.adobe.com"
"geo2.adobe.com"
"armmf.adobe.com"
"acroipm.adobe.com"
"acroipm2.adobe.com"
"cloud.adobe.com"
"cc-api-data.adobe.io"
"p13n.adobe.io"
"invocations.adobe.io"
"assets.adobe.com"
)

HOSTS_FILE="/etc/hosts"
START_MARKER="### ADOBE MAC BLOCKER START ###"
END_MARKER="### ADOBE MAC BLOCKER END ###"

# Ensure script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "❌ Error: Please run as root."
  echo "Usage: sudo ./Adobe_Blocker_Mac.sh"
  exit 1
fi

flush_dns() {
    echo "   [DNS] Flushing macOS DNS Cache..."
    killall -HUP mDNSResponder
    dscacheutil -flushcache
}

show_menu() {
    clear
    echo "========================================================"
    echo "   🍎 Adobe Acrobat Blocker (macOS Tool)"
    echo "========================================================"
    echo "1. BLOCK Adobe Access (Edit Hosts + Flush DNS)"
    echo "2. UNBLOCK Adobe Access (Restore Hosts)"
    echo "3. Check Status"
    echo "4. Exit"
    echo "========================================================"
    read -p "Enter choice [1-4]: " choice
    case $choice in
        1) block_adobe ;;
        2) unblock_adobe ;;
        3) check_status ;;
        4) exit ;;
        *) show_menu ;;
    esac
}

block_adobe() {
    if grep -q "$START_MARKER" "$HOSTS_FILE"; then
        echo
        echo "⚠️  Adobe is already blocked."
        read -p "Press Enter to continue..."
        show_menu
        return
    fi

    echo
    echo "Creating backup at /etc/hosts.bak..."
    cp "$HOSTS_FILE" "$HOSTS_FILE.bak"

    echo "Adding blocking rules..."
    echo -e "\n$START_MARKER" >> "$HOSTS_FILE"
    
    for domain in "${DOMAINS[@]}"; do
        echo "0.0.0.0 $domain" >> "$HOSTS_FILE"
        echo "::1 $domain" >> "$HOSTS_FILE"
    done
    
    echo "$END_MARKER" >> "$HOSTS_FILE"
    
    flush_dns
    
    echo "✅ Adobe internet access BLOCKED."
    read -p "Press Enter to continue..."
    show_menu
}

unblock_adobe() {
    if ! grep -q "$START_MARKER" "$HOSTS_FILE"; then
        echo
        echo "⚠️  No blocking rules found."
        read -p "Press Enter to continue..."
        show_menu
        return
    fi

    echo
    echo "Removing blocking rules..."
    # Sed command for macOS (requires '' after -i)
    sed -i '' "/$START_MARKER/,/$END_MARKER/d" "$HOSTS_FILE"
    
    # Remove extra newlines
    sed -i '' '/^$/N;/^\n$/D' "$HOSTS_FILE"

    flush_dns

    echo "✅ Adobe internet access RESTORED."
    read -p "Press Enter to continue..."
    show_menu
}

check_status() {
    echo
    if grep -q "$START_MARKER" "$HOSTS_FILE"; then
        echo "STATUS: 🔒 BLOCKED"
        echo "Adobe domains are rerouted to 0.0.0.0"
    else
        echo "STATUS: 🌍 UNBLOCKED"
        echo "Adobe domains are accessible."
    fi
    read -p "Press Enter to continue..."
    show_menu
}

# Start
show_menu
