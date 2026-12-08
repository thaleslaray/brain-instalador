#!/bin/bash
# Gera os manifestos históricos em manifestos/ :
#   2026-12-07      do zip antigo (primeira entrega aos alunos)
#   0.2.0-migrado   o mesmo de 07/12, com AGENTS.md, README.md e despedida.sh depois da migração de 08/12
#   0.2.0           de modelo/brain/
#   0.3.0           da versão nova de mentira (versoes/0.3.0/cerebro)
# Nada é apagado: arquivo velho vai para manifestos/_descartado/.
# Uso: bash gerar-manifestos.sh
set -euo pipefail
export LC_ALL=C
AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJ="$(cd "$AQUI/../.." && pwd)"
SIM="${BRAIN_SIM:-/Users/thaleslaray/simulacoes-brain/poc-atualizacao-2026-12-08}"
ZIP="${BRAIN_ZIP_ANTIGO:-/Users/thaleslaray/Projetos/imersao/implementacaoguiada/guia/_arquivo/2026-12-08-antes-do-plugin-brain/assets/brain.zip}"
GM="$AQUI/gerar-manifesto.sh"
SAIDA="$AQUI/manifestos"
mkdir -p "$SAIDA/_descartado" "$SIM/trabalho"
CARIMBO="$(date +%Y%m%d-%H%M%S)"

guardar_velho() { # se já existe, move para _descartado
  if [ -e "$1" ]; then mv "$1" "$(dirname "$1")/_descartado/$(basename "$1").$CARIMBO"; fi
}

# 1. zip de 07/12, descompactado numa pasta nova só dele
Z="$SIM/trabalho/zip-2026-12-07"
if [ ! -d "$Z/brain" ]; then mkdir -p "$Z"; ( cd "$Z" && unzip -q "$ZIP" ); fi
guardar_velho "$SAIDA/2026-12-07.txt"
bash "$GM" 2026-12-07 "$Z/brain" > "$SAIDA/2026-12-07.txt"

# 2. migrado: cópia nova de 07/12 com o comando da migração nos três arquivos
M="$SIM/trabalho/migrado-0.2.0"
if [ -e "$M" ]; then mkdir -p "$SIM/trabalho/_descartado"; mv "$M" "$SIM/trabalho/_descartado/migrado-0.2.0.$CARIMBO"; fi
mkdir -p "$M"
cp -R "$Z/brain" "$M/brain"
for f in AGENTS.md README.md .claude/hooks/despedida.sh; do
  perl -pi -e 's{(?<![\w/:.-])/(atualizar|comecar|faxina|guardar|importar|mapear)\b}{/brain:$1}g' "$M/brain/$f"
done
guardar_velho "$SAIDA/0.2.0-migrado.txt"
bash "$GM" 0.2.0-migrado "$M/brain" > "$SAIDA/0.2.0-migrado.txt"

# 3. 0.2.0 = o modelo atual
guardar_velho "$SAIDA/0.2.0.txt"
bash "$GM" 0.2.0 "$PROJ/modelo/brain" > "$SAIDA/0.2.0.txt"

# 4. 0.3.0 = a versão de mentira
if [ -d "$AQUI/versoes/0.3.0/cerebro" ]; then
  guardar_velho "$SAIDA/0.3.0.txt"
  bash "$GM" 0.3.0 "$AQUI/versoes/0.3.0/cerebro" > "$SAIDA/0.3.0.txt"
else
  echo "aviso: versoes/0.3.0/cerebro não existe ainda (rode criar-versao-0.3.0.sh)" >&2
fi
wc -l "$SAIDA"/*.txt
