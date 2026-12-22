#!/bin/bash
# Monta a imagem na VPS e recria os contêineres. A senha não passa por aqui (senha.py).
# --so-subir: só recria, sem montar nem enviar a imagem de novo.
set -euo pipefail
cd "$(dirname "$0")"; SSH="ssh -i $HOME/.ssh/nexodesk-vps -o BatchMode=yes root@77.216.203.35"
if [ "${1:-}" != "--so-subir" ]; then
  # só baixa pacotes prontos (nada é compilado): pode montar na VPS
  COPYFILE_DISABLE=1 tar cf - Dockerfile jupyter_server_config.py overrides.json | $SSH 'mkdir -p /opt/jupyter/imagem && tar xf - -C /opt/jupyter/imagem && cd /opt/jupyter/imagem && nice -n 15 docker build -q -t jupyter:1 .'
fi
$SSH 'mkdir -p /opt/jupyter/cadernos /opt/jupyter/config; chown 1000:1000 /opt/jupyter/cadernos; chmod 755 /opt/jupyter/config'
$SSH 'cat > /opt/jupyter/ponte.py' < ponte.py
$SSH 'cat > /etc/easypanel/traefik/config/zz-jupyter.yaml' < zz-jupyter.yaml
$SSH 'set -e
[ -s /opt/jupyter/config/senha ] || { echo "Imagem pronta, mas falta a senha: rode python3 senha.py"; exit 0; }
docker network inspect jupyter-net >/dev/null 2>&1 || docker network create jupyter-net >/dev/null
docker rm -f jupyter jupyter-ponte >/dev/null 2>&1 || true
L="--restart unless-stopped --cap-drop ALL --security-opt no-new-privileges --log-opt max-size=5m --log-opt max-file=2"
docker run -d --name jupyter $L --network jupyter-net --memory 700m --memory-swap 700m --cpus 1 --pids-limit 256 \
  -e ENDERECOS=jupyter.77-216-203-35.sslip.io,jupyter.estevamsouza.com.br -e PYTHONUSERBASE=/home/estevam/cadernos/.pacotes -e PIP_USER=1 \
  -v /opt/jupyter/cadernos:/home/estevam/cadernos -v /opt/jupyter/config:/config:ro jupyter:1 >/dev/null
docker create --name jupyter-ponte $L --network easypanel --memory 48m --cpus 0.3 --read-only -v /opt/jupyter/ponte.py:/ponte.py:ro jupyter:1 python /ponte.py >/dev/null
docker network connect jupyter-net jupyter-ponte; docker start jupyter-ponte >/dev/null
sleep 8; docker ps -a --filter name=jupyter --format "{{.Names}} {{.Status}}"'
