#!/usr/bin/env bash
# Instala o servidor do sinosDesk numa VM Ubuntu da Oracle Cloud (Always Free).
# Uso, dentro da VM:  bash instalar.sh
set -euo pipefail

PORTAS_TCP="21114 21115 21116 21117 21118 21119"
PORTA_UDP="21116"

echo "==> Instalando Docker"
if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker "$USER"
fi

echo "==> Liberando portas no firewall da VM (as imagens Ubuntu da Oracle bloqueiam por padrao)"
for p in $PORTAS_TCP; do
  sudo iptables -C INPUT -p tcp --dport "$p" -j ACCEPT 2>/dev/null || \
    sudo iptables -I INPUT 6 -p tcp --dport "$p" -j ACCEPT
done
sudo iptables -C INPUT -p udp --dport "$PORTA_UDP" -j ACCEPT 2>/dev/null || \
  sudo iptables -I INPUT 6 -p udp --dport "$PORTA_UDP" -j ACCEPT
sudo apt-get install -y iptables-persistent >/dev/null 2>&1 || true
sudo netfilter-persistent save || true

echo "==> Subindo hbbs e hbbr"
mkdir -p ~/sinosdesk-server
cp "$(dirname "$0")/docker-compose.yml" ~/sinosdesk-server/
cd ~/sinosdesk-server
sudo docker compose up -d

echo "==> Aguardando a chave ser gerada"
for _ in $(seq 1 30); do
  [ -f data/id_ed25519.pub ] && break
  sleep 1
done

IP=$(curl -fsS https://ifconfig.me || echo "SEU_IP_PUBLICO")
echo
echo "========================================"
echo " Servidor pronto!"
echo " IP/host : $IP"
echo " Chave   : $(cat data/id_ed25519.pub)"
echo "========================================"
echo "Guarde esses dois valores: eles vao para libs/hbb_common/src/config.rs"
echo "(RENDEZVOUS_SERVERS e RS_PUB_KEY). NAO compartilhe o arquivo data/id_ed25519 (sem .pub)."
