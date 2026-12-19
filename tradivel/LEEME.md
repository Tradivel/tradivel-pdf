# Tradivel PDF

BentoPDF (https://github.com/alam00000/bentopdf, AGPL-3.0) con la marca de Tradivel, para uso interno en
https://pdf.tradivel.com. Todo el procesamiento de los PDF ocurre en el navegador; el servidor solo sirve ficheros estáticos.

Este repositorio es público para cumplir la AGPL-3.0: los usuarios deben poder acceder al código de la versión que usan.

## Cambios respecto a BentoPDF (rama `tradivel`)
- `src/partials/navbar-simple.html` y `footer-simple.html`: logo horizontal de Tradivel en lugar del icono cuadrado, rótulo
  «Herramientas PDF», y en el pie un enlace al proyecto original y a este código fuente.
- `public/images/tradivel/`: logos de Tradivel (manual de marca). En cabecera y pie, sobre Petrol, el logo horizontal
  primario negativo. Favicons sustituidos por el icono de Tradivel.
- `simple-index.html`: la página de inicio usa las mismas plantillas de cabecera y pie que el resto.
- `src/css/styles.css` (bloque «TRADIVEL · tema de marca» al final): paleta Petrol/Aquamarine y tintas reasignando las variables
  de Tailwind (`--color-gray-*`, `--color-indigo-*`, `--color-blue-*`) y las de la página de inicio (`--lp-*`, `--tile-fg`),
  Calibri en el cuerpo y Century Gothic en títulos, botón principal Aquamarine 80 % con texto Petrol. Contrastes anotados en el CSS.
- `tradivel/build.sh`: compilación (modo simple, español, marca, módulos WASM y OCR servidos desde el propio servidor).
- `tradivel/desplegar.sh`: subida al servidor en una carpeta nueva y cambio del enlace activo (permite volver atrás).

## Actualizar a una versión nueva de BentoPDF
    git fetch https://github.com/alam00000/bentopdf.git --tags
    git rebase vX.Y.Z            # o merge, desde la rama tradivel
    PATH=/opt/node24/bin:$PATH npm ci && REFRESCAR_WASM=1 bash tradivel/build.sh && bash tradivel/desplegar.sh

Los logos de Tradivel son marcas de Tradivel y no forman parte de la licencia AGPL del código.
