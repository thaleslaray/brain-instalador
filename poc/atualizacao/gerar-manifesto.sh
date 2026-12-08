#!/bin/bash
# Uso: bash gerar-manifesto.sh <versão> <pasta-do-cérebro>
# Imprime, na saída padrão, uma linha por arquivo: <sha256>  <versão>  <classe>  <caminho>
# classe = sistema (casa com algum padrão de sistema.txt) ou semente (todo o resto).
# Ignora .claude/skills/** (não é mais do modelo), .brain/** e .DS_Store.
# A impressão digital vem do próprio atualizar.sh (comando "impressao"), para gerar e conferir com a mesma função.
set -euo pipefail
export LC_ALL=C
AQUI="$(cd "$(dirname "$0")" && pwd)"
[ $# -eq 2 ] || { echo "uso: gerar-manifesto.sh <versão> <pasta>" >&2; exit 2; }
VERSAO="$1"
PASTA="$(cd "$2" && pwd)"
ATUALIZAR="$AQUI/kit/ferramentas/atualizar.sh"

classe() {
  local p="$1" pat
  while IFS= read -r pat; do
    case "$pat" in ''|'#'*) continue;; esac
    # shellcheck disable=SC2254
    case "$p" in $pat) echo sistema; return;; esac
  done < "$AQUI/sistema.txt"
  echo semente
}

( cd "$PASTA" && find . -type f | sed 's#^\./##' | sort ) | while IFS= read -r p; do
  case "$p" in .claude/skills/*|.brain/*|.DS_Store|*/.DS_Store) continue;; esac
  h="$(bash "$ATUALIZAR" impressao "$PASTA/$p")"
  printf '%s  %s  %s  %s\n' "$h" "$VERSAO" "$(classe "$p")" "$p"
done
