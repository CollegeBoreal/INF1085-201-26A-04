#!/usr/bin/env bash
# Installation d'Uptime Kuma (Docker) sur yacoub-vm - INF1085 6.Projects - 300153932
# Lancement (survit a une coupure SSH) :
#   sudo setsid nohup bash install.sh > /tmp/kuma-install.log 2>&1 < /dev/null &
# Le reseau du labo est lent (~83 ko/s) et coupe souvent : chaque telechargement est retente.

export DEBIAN_FRONTEND=noninteractive

# 1. Docker (paquet Ubuntu docker.io)
for t in 1 2 3 4 5 6 7 8 9 10; do
  echo "== apt try $t"
  apt-get install -y -o Acquire::Retries=10 -o Acquire::http::Timeout=60 docker.io && break
  sleep 15
done
command -v docker || { echo INSTALL_FAILED; exit 1; }
systemctl enable --now docker
usermod -aG docker ubuntu

# 2. Image Uptime Kuma
for t in 1 2 3 4 5 6 7 8 9 10; do
  echo "== pull try $t"
  docker pull louislam/uptime-kuma:1 && break
  sleep 15
done

# 3. Conteneur : port 3001, donnees dans le volume uptime-kuma, redemarrage automatique
docker run -d --name uptime-kuma --restart unless-stopped \
  -p 3001:3001 -v uptime-kuma:/app/data \
  louislam/uptime-kuma:1 && echo INSTALL_DONE || echo INSTALL_FAILED
