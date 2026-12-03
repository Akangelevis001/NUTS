#!/usr/bin/env bash
# Lance IVORY NUTS en local (Linux / macOS)
set -e
cd "$(dirname "$0")"
if [ ! -x ".venv/bin/python" ]; then
  python3 -m venv .venv
  .venv/bin/pip install --upgrade pip
  .venv/bin/pip install -r requirements.txt
fi
[ -f .env ] || cp .env.example .env
echo
echo "Site    : http://127.0.0.1:5000"
echo "Portail : http://127.0.0.1:5000/portail"
echo "Admin   : http://127.0.0.1:5000/admin"
echo "Acces   : Admin / Admin123  (modifiable dans Mon compte)"
echo
.venv/bin/python app.py
