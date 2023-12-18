
#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -eo pipefail

# Parameters (can be modified as needed)
DISK_NAME=${disk_name_tf_var}
DOCKER_VERSION="5:24.0.7-1~debian.12~bookworm"
DOCKER_COMPOSE_VERSION="2.21.0-1~debian.12~bookworm"
GCR_CREDENTIAL_HELPER_VERSION="2.1.6"

MOUNT_DIR="/mnt/disks/persistent_storage"

# Functions for logging
log_info() { echo "[INFO] $1"; }
log_error() { echo "[ERROR] $1"; }

# Ensure script is running on Debian 12
if [[ $(lsb_release -is) != "Debian" ]] || [[ $(lsb_release -rs) != "12" ]]; then
    log_error "This script is intended for Debian 12."
    exit 1
fi

# Update package lists
log_info "Updating package lists..."
sudo apt-get update

# Disk setup
log_info "Setting up disk: $DISK_NAME"
DEVICE_NAME="/dev/$(basename $(readlink /dev/disk/by-id/google-$DISK_NAME))"

# Check if entry exists in fstab
if grep -q "$MOUNT_DIR" /etc/fstab; then
    log_info "Mount entry for $MOUNT_DIR already exists, skipping disk setup."
else
    sudo mkfs.ext4 -m 0 -F -E lazy_itable_init=0,lazy_journal_init=0,discard $DEVICE_NAME
    sudo mkdir -p $MOUNT_DIR
    sudo mount -o discard,defaults $DEVICE_NAME $MOUNT_DIR

    # Add fstab entry
    UUID=$(sudo blkid -s UUID -o value $DEVICE_NAME)
    echo "UUID=$UUID $MOUNT_DIR ext4 discard,defaults,nofail 0 2" | sudo tee -a /etc/fstab
    log_info "Disk setup complete."
fi

# Uninstalling conflicting packages:
log_info "Uninstalling conflicting packages for docker..."
for pkg in docker.io docker-doc docker-compose podman-docker containerd runc; do sudo apt-get -y remove $pkg || true; done
sudo apt-get autoremove -y

# Docker installation
log_info "Installing Docker..."
sudo apt-get -y install ca-certificates curl gnupg lsb-release build-essential

# Add Docker's official GPG key:
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Add the repository to Apt sources:
echo \
  "deb [arch="$(dpkg --print-architecture)" signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
  "$(. /etc/os-release && echo "$VERSION_CODENAME")" stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update

# Install Docker and Docker Compose
sudo apt-get -y install docker-ce=$DOCKER_VERSION docker-ce-cli=$DOCKER_VERSION containerd.io
sudo apt-get -y install docker-compose-plugin=$DOCKER_COMPOSE_VERSION

# Configure Docker to use a specific directory for storage
DOCKER_DIR="$MOUNT_DIR/docker"
if [ ! -d "$DOCKER_DIR" ]; then
  sudo mkdir -p "$DOCKER_DIR"
  echo "$DOCKER_DIR /var/lib/docker none bind 0 0" | sudo tee -a /etc/fstab
  sudo mount --rbind "$DOCKER_DIR" /var/lib/docker
fi
log_info "Docker installation complete."

# Setup Docker Credential Helper for GCR
log_info "Setting up Docker Credential Helper for GCR..."
curl -fsSL "https://github.com/GoogleCloudPlatform/docker-credential-gcr/releases/download/v$GCR_CREDENTIAL_HELPER_VERSION/docker-credential-gcr_linux_386-$GCR_CREDENTIAL_HELPER_VERSION.tar.gz" \
| tar xz docker-credential-gcr \
&& chmod +x docker-credential-gcr && sudo mv docker-credential-gcr /usr/bin/

docker-credential-gcr configure-docker
log_info "Docker Credential Helper for GCR setup complete."

log_info "Script execution complete."
