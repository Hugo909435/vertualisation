#!/bin/bash
set -euo pipefail

echo "==> Mise à jour du système"
apt-get update -y
apt-get upgrade -y

echo "==> Installation des paquets de base"
apt-get install -y curl git vim

echo "==> Configuration de la clé SSH officielle Vagrant"
mkdir -pm 700 /home/vagrant/.ssh
curl -fsSL https://raw.githubusercontent.com/hashicorp/vagrant/main/keys/vagrant.pub \
  -o /home/vagrant/.ssh/authorized_keys
chmod 600 /home/vagrant/.ssh/authorized_keys
chown -R vagrant:vagrant /home/vagrant/.ssh

echo "==> Configuration sudo sans mot de passe pour vagrant"
echo "vagrant ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/vagrant
chmod 440 /etc/sudoers.d/vagrant

echo "==> Nettoyage APT"
apt-get clean
apt-get autoremove -y
rm -rf /var/lib/apt/lists/*
rm -rf /tmp/*

echo "==> Setup terminé."