#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
versao="${1:?Indica a versão, por exemplo v2.1}"
etapa="atualizar o código"
trap 'echo "Falha ao $etapa" >&2' ERR
git pull --ff-only
etapa="validar o Compose"
docker compose config -q
etapa="construir e iniciar"
docker compose up -d --build --wait --wait-timeout 120
etapa="verificar a versão"
pagina=$(curl -fsS --max-time 15 https://proj.rodrigomelo.me/)
grep -Fq -- "Versão: $versao" <<< "$pagina"
etapa="testar o portal"
portal=$(curl -fsS --max-time 15 https://portal.rodrigomelo.me/)
grep -Fq -- "Portal de apoio" <<< "$portal"
echo "Publicação concluída: $versao"
