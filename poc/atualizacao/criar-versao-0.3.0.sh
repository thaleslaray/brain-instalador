#!/bin/bash
# Cria a versão 0.3.0 DE MENTIRA em versoes/0.3.0/ (cérebro + plugin), a partir de modelo/brain e lancado/brain.
# Não apaga nada: se versoes/0.3.0 já existe, vai para versoes/_descartado/.
set -euo pipefail
export LC_ALL=C
AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJ="$(cd "$AQUI/../.." && pwd)"
V="$AQUI/versoes/0.3.0"
mkdir -p "$AQUI/versoes/_descartado"
if [ -e "$V" ]; then mv "$V" "$AQUI/versoes/_descartado/0.3.0.$(date +%Y%m%d-%H%M%S)"; fi
mkdir -p "$V/_removidos"
cp -R "$PROJ/modelo/brain" "$V/cerebro"
C="$V/cerebro"

troca() { # arquivo sed-expr
  sed "$2" "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}

# 1. AGENTS.md: erros.md vira licoes.md; seção nova
troca "$C/AGENTS.md" 's/erros\.md/licoes.md/g'
cat >> "$C/AGENTS.md" <<'TXT'

## 7. Reuniões
Ata de reunião usa o molde `modelos/ata-de-reuniao.md`: copie para `projetos/<nome>/` ou `areas/<nome>/`.
Decisão tomada na reunião vai para `_memoria/decisoes.md`, com o sim do dono.
A ata registra quem esteve, o que foi decidido e o que cada um vai fazer, com prazo.
TXT
# o CLAUDE.md importa o arquivo renomeado; sem isto o import quebraria
troca "$C/CLAUDE.md" 's/erros\.md/licoes.md/g'

# 2. resumo.md: um campo a mais
awk '{print} /^por_que_guardei:/ {print "Fonte: (link, página ou minuto exato de onde veio)"}' "$C/modelos/resumo.md" > "$C/modelos/resumo.md.tmp"
mv "$C/modelos/resumo.md.tmp" "$C/modelos/resumo.md"

# 3. molde novo de sistema
cat > "$C/modelos/ata-de-reuniao.md" <<'TXT'
---
tipo: ata
reuniao: <assunto>
data: AAAA-MM-DD
participantes: <nomes>
---
# Ata: <assunto>

## O que foi decidido
(uma linha por decisão)

## Quem faz o quê
| Quem | O que | Até quando |
|---|---|---|
TXT

# 4. constituicao.md sai do kit (vai para _removidos, fora do cerebro)
mv "$C/modelos/constituicao.md" "$V/_removidos/constituicao.md"

# 5. semente nova
cat > "$C/_contexto/metas.md" <<'TXT'
<!-- quem alimenta: o dono, com ajuda da IA em /brain:comecar. Metas do ano, do trimestre e do mês. -->
# Metas

## Do ano
(preencha)

## Do trimestre
(preencha)
TXT

# 6. erros.md vira licoes.md (mesmo conteúdo-modelo; a migração em arquivo do aluno é da nota de versão)
mv "$C/_memoria/erros.md" "$C/_memoria/licoes.md"

# plugin
mkdir -p "$V/plugin"
cp -R "$PROJ/lancado/brain" "$V/plugin/brain"
if [ -f "$V/plugin/brain/.claude-plugin/marketplace.json" ]; then
  mv "$V/plugin/brain/.claude-plugin/marketplace.json" "$V/_removidos/marketplace.json"
fi
troca "$V/plugin/brain/.claude-plugin/plugin.json" 's/"version": "0\.2\.0"/"version": "0.3.0"/'
printf '\nNa 0.3.0, quando a fonte for uma reunião gravada, use também o molde `modelos/ata-de-reuniao.md`.\n' >> "$V/plugin/brain/skills/guardar/SKILL.md"
echo "versão 0.3.0 criada em $V"
