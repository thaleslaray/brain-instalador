#!/usr/bin/env bash
# Lança o plugin: copia plugin/ (desenvolvimento) para lancado/brain/ (o que o Claude do dono lê).
# Uso: ./lancar.sh     Antes: suba a versão em plugin/.claude-plugin/plugin.json, anote a mudança no CHANGELOG.md e faça o commit.
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
claude plugin validate "$R/plugin" | tail -1
rsync -a --delete --exclude .DS_Store "$R/plugin/" "$R/lancado/brain/"
V=$(sed -n 's/.*"version" *: *"\([^"]*\)".*/\1/p' "$R/plugin/.claude-plugin/plugin.json")
claude plugin update brain@brain-local </dev/null | tail -1 || true
echo "Lançada a versão $V. Feche e abra o Claude para ela valer."
grep -q "plugin $V" "$R/CHANGELOG.md" 2>/dev/null || echo "Aviso: o CHANGELOG.md não tem entrada para o plugin $V. Anote o que mudou."
