load_secrets() {
    if [ -f ~/.env_secrets ]; then
        source ~/.env_secrets
        echo "✓ Environment secrets loaded"
    else
        echo "⚠️  No ~/.env_secrets file found"
        echo "Copy from template: cp ~/dotfiles/env_secrets.template ~/.env_secrets"
    fi
}

bw_unlock() {
    if ! bw status | grep -q '"status":"unlocked"'; then
        echo "Unlocking Bitwarden vault..."
        export BW_SESSION=$(bw unlock --raw)
    fi
}

bw_ssh() {
    local server="$1"
    local item_name="$2"
    
    if [[ -z "$server" ]] || [[ -z "$item_name" ]]; then
        echo "Usage: bw_ssh <server> <bitwarden-item-name>"
        return 1
    fi
    
    bw_unlock
    local password=$(bw get password "$item_name")
    
    if [[ -z "$password" ]]; then
        echo "Error: Could not retrieve password for '$item_name'"
        return 1
    fi
    
    sshpass -p "$password" ssh "$server"
}

check_ubc() {
    if ip route | grep -q tun; then
        return 0 # True/Success
    else
        return 1 # False/Failure
    fi
}

ubc() {
    if check_ubc; then
        echo "✅ Already connected to VPN"
        return 0 
    fi

    bw_unlock
    ubc_id="8c1a4b76-6b4f-4eb1-aac1-ae2f004dbee6"
    local password=$(bw get password "$ubc_id")
    if [[ -z "$password" ]]; then
        echo "Error: Could not retrieve password for UBC"
        return 1
    fi

    echo "$password" | sudo openconnect -b -u ianfc.sbme@app --passwd-on-stdin myvpn.ubc.ca
   
    sleep 1
    if check_ubc; then
        echo "✅ Successfully Connected!"
    else
        echo "❌ Failed to connect"
    fi
}

check_network() {
    echo "=== SSH Server Status ==="
    sudo systemctl status sshd | head -3 || echo "SSH server not running (or not installed)"
    
    echo -e "=== SSH Port Listening ==="
    sudo netstat -tlnp | grep :22 || echo "No SSH port listening"

    echo -e "\n=== Authorized Keys ==="
    if [[ -f ~/.ssh/authorized_keys ]]; then
        ls -la ~/.ssh/authorized_keys | awk '{print $NF}'
        echo "Key count: $(wc -l < ~/.ssh/authorized_keys)"
    else
        echo "No authorized_keys file found"
    fi
   
    echo -e "\n=== IP Address ==="
    echo -e "Loopback IP:"
    echo -e "\t$(hostname) (hostname): $(hostname -i) (ip)"

    echo -e "\nNetwork interfaces:"
    ip addr show | grep -E "inet [0-9]" | grep -v "127.0.0.1" | while read line; do
        interface=$(echo "$line" | awk '{print $NF}')
        ip=$(echo "$line" | awk '{print $2}' | cut -d'/' -f1)
        echo -e "\t$interface: $ip"
    done 
    
    echo -e "\nVPN status:"
    if ip addr show | grep -q tun; then
        echo -e "\t✓ VPN tunnel detected:"
        ip addr show | grep tun | grep inet | awk '{print "\t  " $2}'
    else
        echo -e "\t✗ No VPN tunnels detected"
    fi
    # echo -e "$(ip addr show | grep "192")"
}

stv() {
    if ! command -v samtools &> /dev/null; then
        echo "Samtools not available, install/active the right environment"
        return 1
    else
        samtools view $1 | less -S ; 
    fi
}

alias logoff='sudo killall openconnect; echo "✅ Logged off UBCs VPN"'
alias secrets='load_secrets'
alias l='ls -lah'
alias hrep='history -100 | grep'
alias newhistory='history -30'
alias emacs='emacsclient -nc -a "emacs"'
alias remacs='systemctl --user restart emacs'
alias ppath="echo $PATH | tr ':' '\n'"
alias ldir="ls -R | grep ":$" | sed -e 's/:$//' -e 's/[^-][^\/]*\//--/g' -e 's/^/   /' -e 's/-/|/'"
