#!/bin/bash
set -e

USERNAME="${SSH_USER:-ubuntu}"
USER_HOME="/home/${USERNAME}"

# Pastikan SSH key diisi
if [ -z "${SSH_PUBLIC_KEY}" ]; then
    echo "ERROR: SSH_PUBLIC_KEY belum diatur!"
    exit 1
fi

# Membuat user
if ! id "$USERNAME" >/dev/null 2>&1; then
    useradd -m -s /bin/bash "$USERNAME"
fi

# Memberikan akses sudo
usermod -aG sudo "$USERNAME"

# Sudo tanpa password
echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" \
    > "/etc/sudoers.d/${USERNAME}"

chmod 440 "/etc/sudoers.d/${USERNAME}"

# Membuat folder SSH
mkdir -p "${USER_HOME}/.ssh"

# Memasang public key
printf '%s\n' "$SSH_PUBLIC_KEY" \
    > "${USER_HOME}/.ssh/authorized_keys"

chown -R "${USERNAME}:${USERNAME}" "${USER_HOME}/.ssh"

chmod 700 "${USER_HOME}/.ssh"
chmod 600 "${USER_HOME}/.ssh/authorized_keys"

# Mengunci password login
passwd -l "$USERNAME"

# Membuat SSH host keys
ssh-keygen -A

# Konfigurasi SSH
cat > /etc/ssh/sshd_config <<EOF
Port 2222
AddressFamily any
ListenAddress 0.0.0.0

HostKey /etc/ssh/ssh_host_ed25519_key
HostKey /etc/ssh/ssh_host_rsa_key

PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no
UsePAM yes

AllowUsers ${USERNAME}

AuthorizedKeysFile .ssh/authorized_keys

X11Forwarding no
AllowTcpForwarding yes
AllowAgentForwarding no
PermitTunnel no

ClientAliveInterval 60
ClientAliveCountMax 3

Subsystem sftp /usr/lib/openssh/sftp-server
EOF

# Validasi konfigurasi
/usr/sbin/sshd -t

echo "================================"
echo " UBUNTU SSH SERVER READY"
echo "================================"
echo "Username : ${USERNAME}"
echo "SSH Port : 2222"
echo "Auth     : SSH KEY ONLY"
echo "================================"

# Jalankan SSH di foreground
exec /usr/sbin/sshd -D -e
