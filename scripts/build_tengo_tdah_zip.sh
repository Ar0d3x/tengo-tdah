#!/usr/bin/env sh
# SPDX-License-Identifier: MIT
# Genera dist/tengo-tdah.zip para Claude web, escritorio y móvil a partir de
# skills/tengo-tdah/SKILL.md.
#
# En Claude Code la skill se activa con /tengo-tdah (disable-model-invocation: true).
# En la app de Claude no hay comandos slash, así que el zip quita esa línea y usa una
# descripción que solo activa la skill cuando la persona la pide por su nombre.
#
# Uso: sh scripts/build_tengo_tdah_zip.sh   (requiere el comando zip)
set -eu

root=$(cd -- "$(dirname -- "$0")/.." && pwd)
src="$root/skills/tengo-tdah/SKILL.md"
out="$root/dist/tengo-tdah.zip"

description="description: 'Adapta la respuesta para quien lee con TDAH (ADHD): primero la acción, pasos numerados, sin desvíos ni reproches, el avance repetido en cada turno, tiempos en rangos y los logros a la vista. Úsala solo cuando la persona la pida por su nombre: \"activa tengo-tdah\", \"modo TDAH\", \"respóndeme en modo TDAH\". No la actives por inferencia.'"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/tengo-tdah"

awk -v desc="$description" '
  NR == 1 && /^---[[:space:]]*$/            { in_fm = 1; print; next }
  in_fm && /^---[[:space:]]*$/              { in_fm = 0; print; next }
  in_fm && /^disable-model-invocation:/     { next }
  in_fm && /^description:/                  { print desc; next }
  { print }
' "$src" > "$tmp/tengo-tdah/SKILL.md"

mkdir -p "$root/dist"
rm -f "$out"
(cd "$tmp" && zip -q -r -X "$out" tengo-tdah)
echo "Listo: $out"
