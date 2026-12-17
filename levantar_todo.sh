#!/bin/bash

DEST="/var/www/html/"

copiarindex() {
   RUTA=$(find /home/ -type f -name "index.html" -print -quit 2>/dev/null)
   if [[ -d "$DEST" ]]; then
     echo "Copiando index.html"
     cp $RUTA $DEST
     echo "Otorgando permisos"
     chown -R www-data:www-data "$DEST"
     chmod -R 755 "$DEST"
     echo "Aplicando cambios en apache"
     systemctl restart --quiet apache2
   else
     echo "Problemas al copiar index.html"
   fi
}


if [[ $EUID -eq 0 ]]; then
  echo "Actualizando paqueteria"
  export DEBIAN_FRONTEND=noninteractive

  apt-get update -y && \
  apt-get upgrade -y \
    -o Dpkg::Options::="--force-confdef" \
    -o Dpkg::Options::="--force-confold" && \
  echo "Instalando apache"
  apt-get install -y \
    -o Dpkg::Options::="--force-confdef" \
    -o Dpkg::Options::="--force-confold" \
    apache2
  echo "Verificando que apache este activo y corriendo"
  systemctl enable --now apache2
  copiarindex
else
  echo "No tenés permisos de root. Probá con sudo." >&2
  exit 1
fi
