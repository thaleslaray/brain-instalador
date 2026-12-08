#!/bin/bash
# Uso: bash montar-kit.sh <versão>
# Monta saida/brain-kit-<versão>/ e saida/brain-kit-<versão>.zip a partir de versoes/<versão>/ e kit/.
# Nada é apagado: o que já existe vai para saida/_descartado/.
set -euo pipefail
export LC_ALL=C
AQUI="$(cd "$(dirname "$0")" && pwd)"
[ $# -eq 1 ] || { echo "uso: montar-kit.sh <versão>" >&2; exit 2; }
V="$1"
FONTE="$AQUI/versoes/$V"
[ -d "$FONTE/cerebro" ] && [ -f "$FONTE/plugin/brain/.claude-plugin/plugin.json" ] || { echo "falta $FONTE/cerebro ou $FONTE/plugin/brain" >&2; exit 2; }
[ -f "$AQUI/kit/notas/$V.md" ] || { echo "falta kit/notas/$V.md" >&2; exit 2; }
SAIDA="$AQUI/saida"
K="$SAIDA/brain-kit-$V"
CARIMBO="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$SAIDA/_descartado"
if [ -e "$K" ]; then mv "$K" "$SAIDA/_descartado/brain-kit-$V.$CARIMBO"; fi
if [ -e "$K.zip" ]; then mv "$K.zip" "$SAIDA/_descartado/brain-kit-$V.zip.$CARIMBO"; fi

vcmp() {
  local a b i x y
  IFS=. read -r -a a <<< "$1"; IFS=. read -r -a b <<< "$2"
  for i in 0 1 2 3; do
    x="${a[$i]:-0}"; x="${x//[!0-9]/}"; x=$((10#${x:-0}))
    y="${b[$i]:-0}"; y="${y//[!0-9]/}"; y=$((10#${y:-0}))
    if [ "$x" -gt "$y" ]; then echo 1; return 0; fi
    if [ "$x" -lt "$y" ]; then echo -1; return 0; fi
  done
  echo 0
}

mkdir -p "$K/ferramentas" "$K/notas" "$K/plugin"
cp -p "$AQUI/kit/ATUALIZAR.md" "$K/ATUALIZAR.md"
cp -p "$AQUI/kit/notas/"*.md "$K/notas/"
cp -p "$AQUI/kit/renomeados.txt" "$K/renomeados.txt"
cp -p "$AQUI/kit/ferramentas/atualizar.sh" "$K/ferramentas/atualizar.sh"
chmod +x "$K/ferramentas/atualizar.sh"
printf '%s\n' "$V" > "$K/VERSAO"
cp -R "$FONTE/cerebro" "$K/cerebro"
cp -R "$FONTE/plugin/brain" "$K/plugin/brain"

# manifesto da versão do kit, e o histórico (só versões até a do kit)
bash "$AQUI/gerar-manifesto.sh" "$V" "$K/cerebro" > "$K/manifesto.txt"
mkdir -p "$AQUI/manifestos"
cp "$K/manifesto.txt" "$AQUI/manifestos/$V.txt"
: > "$K/conhecidos.txt"
for m in "$AQUI/manifestos/"*.txt; do
  nome="$(basename "$m" .txt)"
  case "$nome" in
    2026-*) ;;  # as datas são as instalações antigas: sempre entram
    *) ver="${nome%-migrado}"; if [ "$(vcmp "$ver" "$V")" = "1" ]; then continue; fi;;
  esac
  cat "$m" >> "$K/conhecidos.txt"
done

( cd "$SAIDA" && zip -qr "brain-kit-$V.zip" "brain-kit-$V" )
echo "kit montado: $K"
echo "zip: $K.zip ($(find "$K" -type f | wc -l | tr -d ' ') arquivos no kit)"
