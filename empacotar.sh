#!/usr/bin/env bash
# Empacota o que o aluno recebe: brain.zip (cérebro vazio), plugin-brain.zip (os comandos) e a skill instalar-brain.skill.
# Não publica nada e não toca no guia. Uso: ./empacotar.sh     Depois de ./lancar.sh, rode este para o aluno receber a versão nova.
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
ASSETS="$R/instalador/instalar-brain/assets"
falha() { echo "ERRO: $1" >&2; exit 1; }

# 1. Cérebro vazio: modelo/brain.zip (raiz do zip: brain/)
(cd "$R/modelo" && rm -f brain-novo.zip && zip -rq brain-novo.zip brain -x '*.DS_Store' && mv brain-novo.zip brain.zip)

# 2. Plugin do aluno: cópia de lancado/brain sem catálogo (marketplace.json) e sem .DS_Store
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
cp -R "$R/lancado/brain" "$T/brain"
rm -f "$T/brain/.claude-plugin/marketplace.json"
find "$T/brain" -name .DS_Store -delete
mkdir -p "$ASSETS"
(cd "$T" && zip -rqX plugin-brain-novo.zip brain && mv plugin-brain-novo.zip "$ASSETS/plugin-brain.zip")

# 3. Cérebro dentro da skill de instalação
cp "$R/modelo/brain.zip" "$ASSETS/brain.zip"

# 4. Pacote da skill
(cd "$R/instalador" && rm -f instalar-brain-novo.skill && zip -rq instalar-brain-novo.skill instalar-brain -x '*.DS_Store' && mv instalar-brain-novo.skill instalar-brain.skill)

# 5. Conferências
P="$ASSETS/plugin-brain.zip"
LP="$(unzip -Z1 "$P")"
tem() { printf '%s\n' "$1" | grep -qxF "$2"; }
tem "$LP" "brain/.claude-plugin/plugin.json" || falha "plugin-brain.zip sem brain/.claude-plugin/plugin.json"
for s in atualizar comecar faxina guardar importar mapear; do
  tem "$LP" "brain/skills/$s/SKILL.md" || falha "plugin-brain.zip sem brain/skills/$s/SKILL.md"
done
tem "$LP" "brain/skills/mapear/coletar.sh" || falha "plugin-brain.zip sem brain/skills/mapear/coletar.sh"
if printf '%s\n' "$LP" | grep -q 'marketplace.json'; then falha "plugin-brain.zip tem marketplace.json"; fi
if unzip -Z1 "$R/modelo/brain.zip" | grep -q '^brain/\.claude/skills/.'; then falha "brain.zip tem coisa em brain/.claude/skills/"; fi
LS="$(unzip -Z1 "$R/instalador/instalar-brain.skill")"
for f in instalar-brain/SKILL.md instalar-brain/assets/brain.zip instalar-brain/assets/plugin-brain.zip; do
  tem "$LS" "$f" || falha "instalar-brain.skill sem $f"
done

# 6. Resumo
V=$(sed -n 's/.*"version" *: *"\([^"]*\)".*/\1/p' "$R/lancado/brain/.claude-plugin/plugin.json")
echo "Pacotes refeitos com o plugin na versão $V:"
echo "  $R/instalador/instalar-brain.skill"
echo "  $R/modelo/brain.zip"
echo "  $ASSETS/plugin-brain.zip"
echo "Falta copiar instalar-brain.skill, brain.zip e plugin-brain.zip para guia/public/assets/; publicar o guia exige o sim do dono."
