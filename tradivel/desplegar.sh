#!/usr/bin/env bash
# Sube dist/ al servidor (SERVIDOR=root@host) en una carpeta nueva y cambia el enlace /var/www/bentopdf.
# La versión anterior se queda en su carpeta: para volver atrás, apuntar el enlace a ella.
set -euo pipefail
cd "$(dirname "$0")/.."
SERVIDOR=${SERVIDOR:?Indica el servidor: SERVIDOR=root@host bash tradivel/desplegar.sh}
DESTINO=/var/www/tradivel-pdf-$(node -p "require('./package.json').version")-$(git rev-parse --short HEAD)
rsync -a --delete dist/ "$SERVIDOR:$DESTINO/"
# Las cabeceras de nginx (CSP, COOP/COEP) salen del _headers de cada compilación: se regeneran del nuevo
ssh "$SERVIDOR" bash -s "$DESTINO" <<'REMOTO'
set -euo pipefail
DESTINO=$1
H=/etc/nginx/snippets/bentopdf-headers.conf
cp -p "$H" "$H.anterior"
awk '/^\/\*/{f=1;next} /^$/{f=0} f{sub(/^  /,""); i=index($0,": "); printf "add_header %s \"%s\" always;\n", substr($0,1,i-1), substr($0,i+2)}' "$DESTINO/_headers" > "$H"
echo 'add_header Strict-Transport-Security "max-age=300" always;' >> "$H"
ANTERIOR=$(readlink /var/www/bentopdf)
ln -sfn "$DESTINO" /var/www/bentopdf
if nginx -t 2>/dev/null; then systemctl reload nginx; echo "Activo: $DESTINO (anterior: $ANTERIOR)"
else cp -p "$H.anterior" "$H"; ln -sfn "$ANTERIOR" /var/www/bentopdf; echo "nginx -t falló: vuelto a $ANTERIOR"; exit 1; fi
REMOTO
