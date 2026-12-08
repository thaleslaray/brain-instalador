#!/bin/bash
# Testa o atualizar.sh em casas falsas, SEM IA. Rode com: /bin/bash testar.sh
# Cria as casas em ~/simulacoes-brain/poc-atualizacao-2026-12-08/casas (ou casas-2, casas-3... se já existir).
# Não apaga nada. Cada verificação imprime OK ou FALHOU; no fim, a contagem e o código de saída (0 só se nada falhou).
set -uo pipefail
export LC_ALL=C

AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJ="$(cd "$AQUI/../.." && pwd)"
SIM="${BRAIN_SIM:-/Users/thaleslaray/simulacoes-brain/poc-atualizacao-2026-12-08}"
MIGRADA_REAL="/Users/thaleslaray/simulacoes-brain/plugin-2026-12-08/migracao/casa/workspace/brain"
HOJE="$(date +%Y-%m-%d)"
KITV="0.3.0"

OKS=0; FALHAS=0
ok()     { OKS=$((OKS+1)); printf 'OK      %s\n' "$1"; }
falhou() { FALHAS=$((FALHAS+1)); printf 'FALHOU  %s: %s\n' "$1" "$2"; }
igual()  { if [ "$2" = "$3" ]; then ok "$1"; else falhou "$1" "obtido [$2], esperado [$3]"; fi; }
existe() { if [ -e "$2" ]; then ok "$1"; else falhou "$1" "não existe: $2"; fi; }
nao_existe() { if [ ! -e "$2" ]; then ok "$1"; else falhou "$1" "existe, mas não devia: $2"; fi; }
secao()  { printf '\n=== %s ===\n' "$1"; }

SAIDA=""; COD=0
rodar() { SAIDA="$("$@" 2>&1)"; COD=$?; }
tem()      { if printf '%s\n' "$SAIDA" | grep -Eq -- "$2"; then ok "$1"; else falhou "$1" "não achei /$2/ na saída"; fi; }
nao_tem()  { if printf '%s\n' "$SAIDA" | grep -Eq -- "$2"; then falhou "$1" "achei /$2/ na saída"; else ok "$1"; fi; }
contagem() { printf '%s\n' "$SAIDA" | sed -n "s/^  $1  *\([0-9][0-9]*\)$/\1/p" | head -1; }
mostrar_tabela() { printf '%s\n' "$SAIDA" | awk '/^ESTADO/{p=1} /^RESUMO/{p=0} p' | sed 's/^/    | /'; }

h()  { shasum -a 256 < "$1" | cut -d' ' -f1; }
contar() { find "$1" -type f | wc -l | tr -d ' '; }
hash_pasta() {
  ( cd "$1" && { find . | sort; find . -type f | sort | while IFS= read -r f; do shasum -a 256 < "$f" | cut -d' ' -f1; done; } | shasum -a 256 | cut -d' ' -f1 )
}
snap() { ( cd "$1" && find . -type f | sort | sed 's#^\./##' | while IFS= read -r f; do printf '%s  %s\n' "$(h "$f")" "$f"; done ); }
irmaos() { ls -1A "$(dirname "$1")" | tr '\n' '|'; }
# todos os arquivos do snapshot, menos as exceções, têm de estar idênticos
intocados() { # descrição pasta snapshot exceções(um caminho por linha)
  local bad="" l hh pp
  while IFS= read -r l; do
    hh="${l%%  *}"; pp="${l#*  }"
    if printf '%s\n' "$4" | grep -qxF -- "$pp"; then continue; fi
    if [ ! -f "$2/$pp" ]; then bad="$bad [sumiu: $pp]"; continue; fi
    if [ "$(h "$2/$pp")" != "$hh" ]; then bad="$bad [mudou: $pp]"; fi
  done < "$3"
  if [ -z "$bad" ]; then ok "$1"; else falhou "$1" "$bad"; fi
}
estado_de() { printf '%s\n' "$SAIDA" | awk -v p="$1" '$2==p && $1 ~ /^[A-Z-]+$/ && $1 != "PLUGIN" {print $1; exit}'; }

# ---------- preparo ----------
CASAS="$SIM/casas"; n=1
while [ -e "$CASAS" ]; do n=$((n+1)); CASAS="$SIM/casas-$n"; done
mkdir -p "$CASAS"
echo "Casas de teste em: $CASAS"
echo "bash: $BASH_VERSION  |  data: $HOJE"

if [ ! -f "$AQUI/saida/brain-kit-$KITV.zip" ]; then
  /bin/bash "$AQUI/criar-versao-0.3.0.sh" >/dev/null && /bin/bash "$AQUI/gerar-manifestos.sh" >/dev/null && /bin/bash "$AQUI/montar-kit.sh" "$KITV" >/dev/null
fi
mkdir -p "$CASAS/kit"
( cd "$CASAS/kit" && unzip -q "$AQUI/saida/brain-kit-$KITV.zip" )
KIT="$CASAS/kit/brain-kit-$KITV"
ATU="$KIT/ferramentas/atualizar.sh"

secao "Sintaxe (bash -n) de todos os scripts"
for s in "$AQUI"/*.sh "$AQUI/kit/ferramentas/atualizar.sh" "$ATU"; do
  if /bin/bash -n "$s" 2>/dev/null; then ok "bash -n $(basename "$s")"; else falhou "bash -n $(basename "$s")" "erro de sintaxe"; fi
done
igual "o kit do zip é igual ao script-fonte" "$(h "$ATU")" "$(h "$AQUI/kit/ferramentas/atualizar.sh")"
if [ -x "$ATU" ]; then ok "atualizar.sh do zip é executável"; else falhou "atualizar.sh do zip é executável" "sem bit x"; fi

# dados que a aluna preenche
dados_aluno() {
  local c="$1"
  cat >> "$c/_contexto/eu.md" <<'TXT'

Meu nome é Marina Alves. Sou instrutora de pilates e dou aula em estúdio e on-line.
TXT
  cat >> "$c/_contexto/empresa.md" <<'TXT'

Estúdio Respira: pilates para quem trabalha sentado. Dez alunos fixos e uma turma on-line.
TXT
  cat >> "$c/_memoria/decisoes.md" <<'TXT'

## 2026-12-07: a turma on-line passa a ser às terças
- O que ficou decidido: uma turma por semana, às terças, 19h.
## 2026-12-08: o preço do plano mensal não sobe em janeiro
- O que ficou decidido: manter o valor atual até março.
TXT
  cat >> "$c/_memoria/erros.md" <<'TXT'

## 2026-12-05: mandei o link da aula errada
- O que aconteceu: o link da turma de segunda foi para a turma de terça.
- Daqui pra frente: conferir o link antes de enviar.
TXT
  mkdir -p "$c/projetos/site-novo" "$c/_memoria/diario"
  printf '# Site novo\n\nPágina de agendamento com os horários das turmas.\n' > "$c/projetos/site-novo/overview.md"
  printf '## 10:15 · claude · origem: dono\nConversamos sobre o site novo.\n' > "$c/_memoria/diario/2026-12-08-dono.md"
}
nova_casa() { # nome  -> imprime o caminho do cérebro
  local d="$CASAS/$1/workspace/brain"
  mkdir -p "$CASAS/$1/workspace"
  cp -R "$PROJ/modelo/brain" "$d"
  dados_aluno "$d"
  echo "$d"
}

# =====================================================================
secao "A intacta: cérebro 0.2.0 sem nenhuma edição de sistema"
A="$(nova_casa intacta)"
SNAP_A="$CASAS/intacta/antes.txt"; snap "$A" > "$SNAP_A"
PRE_A="$(hash_pasta "$A")"; N_A="$(contar "$A")"
rodar /bin/bash "$ATU" ensaio "$A"
echo "  (saída do ensaio, trecho da tabela)"; mostrar_tabela
igual "A ensaio sai com código 0" "$COD" "0"
tem "A ensaio: TROCAR AGENTS.md"               '^TROCAR +AGENTS\.md$'
tem "A ensaio: TROCAR modelos/resumo.md"       '^TROCAR +modelos/resumo\.md$'
tem "A ensaio: TROCAR CLAUDE.md (o import de licoes.md)" '^TROCAR +CLAUDE\.md$'
tem "A ensaio: NOVO modelos/ata-de-reuniao.md" '^NOVO +modelos/ata-de-reuniao\.md$'
tem "A ensaio: ARQUIVAR modelos/constituicao.md" '^ARQUIVAR +modelos/constituicao\.md$'
tem "A ensaio: SEMENTE-NOVA _contexto/metas.md" '^SEMENTE-NOVA +_contexto/metas\.md$'
tem "A ensaio: ESPERA-NOTA _memoria/licoes.md"  '^ESPERA-NOTA +_memoria/licoes\.md$'
nao_tem "A ensaio: nenhum CONFLITO" '^CONFLITO '
igual "A ensaio: só 3 TROCAR" "$(contagem TROCAR)" "3"
igual "A ensaio não gravou nada (hash da pasta inteira)" "$(hash_pasta "$A")" "$PRE_A"
nao_existe "A ensaio não criou .brain" "$A/.brain"
nao_existe "A ensaio não criou cópia de segurança" "$A-antes-da-$KITV-$HOJE"

rodar /bin/bash "$ATU" aplicar "$A"
igual "A aplicar sai com código 0" "$COD" "0"
COPIA_A="$A-antes-da-$KITV-$HOJE"
existe "A cópia de segurança existe" "$COPIA_A"
igual "A cópia de segurança tem a mesma quantidade de arquivos de antes" "$(contar "$COPIA_A")" "$N_A"
igual "A cópia de segurança é idêntica ao cérebro de antes" "$(hash_pasta "$COPIA_A")" "$PRE_A"
ARQ_A="$A/_memoria/arquivo/atualizacao-$KITV-$HOJE"
existe "A pasta de arquivo existe" "$ARQ_A"
igual "A antigo AGENTS.md está na pasta de arquivo, idêntico ao de antes" "$(h "$ARQ_A/AGENTS.md")" "$(h "$PROJ/modelo/brain/AGENTS.md")"
igual "A antigo modelos/resumo.md está na pasta de arquivo" "$(h "$ARQ_A/modelos/resumo.md")" "$(h "$PROJ/modelo/brain/modelos/resumo.md")"
igual "A modelos/constituicao.md foi arquivada" "$(h "$ARQ_A/modelos/constituicao.md")" "$(h "$PROJ/modelo/brain/modelos/constituicao.md")"
nao_existe "A modelos/constituicao.md saiu de modelos/" "$A/modelos/constituicao.md"
igual "A AGENTS.md agora é o do kit" "$(h "$A/AGENTS.md")" "$(h "$KIT/cerebro/AGENTS.md")"
igual "A modelos/ata-de-reuniao.md veio do kit" "$(h "$A/modelos/ata-de-reuniao.md")" "$(h "$KIT/cerebro/modelos/ata-de-reuniao.md")"
igual "A _contexto/metas.md veio do kit" "$(h "$A/_contexto/metas.md")" "$(h "$KIT/cerebro/_contexto/metas.md")"
nao_existe "A licoes.md NÃO foi criada (espera a nota)" "$A/_memoria/licoes.md"
existe "A erros.md da aluna continua" "$A/_memoria/erros.md"
nao_existe "A .brain/versao ainda não existe" "$A/.brain/versao"
nao_existe "A .brain/instalado.txt ainda não existe" "$A/.brain/instalado.txt"
existe "A .brain/pendente.txt existe" "$A/.brain/pendente.txt"
if grep -q 'ESPERA-NOTA  _memoria/licoes.md' "$A/.brain/pendente.txt"; then ok "A pendente.txt lista o ESPERA-NOTA"; else falhou "A pendente.txt lista o ESPERA-NOTA" "linha ausente"; fi
EXC_A="AGENTS.md
CLAUDE.md
modelos/resumo.md
modelos/constituicao.md"
intocados "A todo arquivo da aluna e de fora do kit ficou idêntico" "$A" "$SNAP_A" "$EXC_A"
igual "A contagem de arquivos: +ata +metas +pendente +3 cópias no arquivo (constituicao só mudou de lugar)" "$(contar "$A")" "$((N_A + 6))"

# segundo aplicar, ANTES do fechar: não pode mudar nada
PRE2_A="$(hash_pasta "$A")"; IRM2_A="$(irmaos "$A")"
rodar /bin/bash "$ATU" aplicar "$A"
igual "A segundo aplicar sai com código 0" "$COD" "0"
tem "A segundo aplicar: nada para aplicar" 'NADA-PARA-APLICAR-AGORA'
igual "A segundo aplicar não mudou o cérebro" "$(hash_pasta "$A")" "$PRE2_A"
igual "A segundo aplicar não criou outra cópia de segurança" "$(irmaos "$A")" "$IRM2_A"

# a nota (simulada pelo teste): erros.md -> licoes.md, sem mudar o conteúdo
H_ERROS="$(h "$A/_memoria/erros.md")"; L_ERROS="$(wc -l < "$A/_memoria/erros.md" | tr -d ' ')"
rodar /bin/bash "$ATU" fechar "$A"
igual "A fechar ANTES da nota sai com código 4" "$COD" "4"
tem "A fechar antes da nota diz NOTA-PENDENTE" 'NOTA-PENDENTE'
nao_existe "A fechar recusado não gravou .brain/versao" "$A/.brain/versao"
mv "$A/_memoria/erros.md" "$A/_memoria/licoes.md"
igual "A licoes.md tem o conteúdo do antigo erros.md" "$(h "$A/_memoria/licoes.md")" "$H_ERROS"
igual "A licoes.md tem a mesma quantidade de linhas" "$(wc -l < "$A/_memoria/licoes.md" | tr -d ' ')" "$L_ERROS"
rodar /bin/bash "$ATU" fechar "$A"
igual "A fechar sai com código 0" "$COD" "0"
tem "A fechar diz FECHADO" '^FECHADO'
igual "A .brain/versao = $KITV" "$(cat "$A/.brain/versao" 2>/dev/null)" "$KITV"
igual "A .brain/instalado.txt tem uma linha por arquivo do kit" "$(wc -l < "$A/.brain/instalado.txt" | tr -d ' ')" "$(wc -l < "$KIT/manifesto.txt" | tr -d ' ')"
nao_existe "A pendente.txt saiu de .brain/" "$A/.brain/pendente.txt"
existe "A pendente.txt foi para a pasta de arquivo" "$ARQ_A/pendente.txt"
# aplicar depois do fechar: nada muda
PRE3_A="$(hash_pasta "$A")"; IRM3_A="$(irmaos "$A")"
rodar /bin/bash "$ATU" aplicar "$A"
igual "A aplicar depois do fechar sai com 0" "$COD" "0"
tem "A aplicar depois do fechar: NADA-A-FAZER" '^NADA-A-FAZER$'
igual "A aplicar depois do fechar não mudou nada" "$(hash_pasta "$A")" "$PRE3_A"
igual "A aplicar depois do fechar não criou cópia" "$(irmaos "$A")" "$IRM3_A"
rodar /bin/bash "$ATU" ensaio "$A"
tem "A ensaio depois do fechar: NADA-A-FAZER" '^NADA-A-FAZER$'
igual "A ensaio depois do fechar não gravou nada" "$(hash_pasta "$A")" "$PRE3_A"

# =====================================================================
secao "B editada: pasta com espaço no nome; a aluna editou sistema e apagou um molde"
B="$(nova_casa "casa editada")"
printf '\n- Regra minha: nunca marcar aula depois das 20h.\n' >> "$B/AGENTS.md"
printf '\nLinha minha no contrato.\n' >> "$B/contrato-robo.md"
printf '\nMeu acréscimo no molde de conceito.\n' >> "$B/modelos/conceito.md"
printf '\nMeu acréscimo na constituição.\n' >> "$B/modelos/constituicao.md"
mkdir -p "$CASAS/_apagados-pelo-teste"
mv "$B/modelos/passagem-de-bastao.md" "$CASAS/_apagados-pelo-teste/B-passagem-de-bastao.md"
SNAP_B="$CASAS/casa editada/antes.txt"; snap "$B" > "$SNAP_B"
PRE_B="$(hash_pasta "$B")"; N_B="$(contar "$B")"
H_AG_B="$(h "$B/AGENTS.md")"; H_CR_B="$(h "$B/contrato-robo.md")"; H_CO_B="$(h "$B/modelos/constituicao.md")"
rodar /bin/bash "$ATU" ensaio "$B"
echo "  (saída do ensaio, trecho da tabela)"; mostrar_tabela
igual "B ensaio sai com código 0" "$COD" "0"
tem "B ensaio: CONFLITO AGENTS.md"                     '^CONFLITO +AGENTS\.md$'
# O roteiro pedia MANTER em contrato-robo.md. O desenho dá CONFLITO: sem .brain/instalado.txt só se prova "o kit não mudou" quando o kit é igual a TODAS as versões anteriores, e o contrato de 07/12 (ainda com /atualizar) difere do da 0.2.0. Ver LEIAME.
tem "B ensaio: CONFLITO contrato-robo.md (histórico com duas versões diferentes)" '^CONFLITO +contrato-robo\.md$'
tem "B ensaio: MANTER modelos/conceito.md (editado, e o kit não mudou em nenhuma versão)" '^MANTER +modelos/conceito\.md$'
tem "B ensaio: DEIXAR modelos/constituicao.md"         '^DEIXAR +modelos/constituicao\.md$'
tem "B ensaio: APAGADO-PELO-DONO passagem-de-bastao"   '^APAGADO-PELO-DONO +modelos/passagem-de-bastao\.md$'
tem "B ensaio: mostra onde fica a versão nova"         'AGENTS\.md -> AGENTS\.novo\.md'
igual "B ensaio não gravou nada (pasta com espaço)" "$(hash_pasta "$B")" "$PRE_B"
rodar /bin/bash "$ATU" aplicar "$B"
igual "B aplicar sai com código 0" "$COD" "0"
igual "B AGENTS.md da aluna ficou idêntico" "$(h "$B/AGENTS.md")" "$H_AG_B"
existe "B AGENTS.novo.md apareceu" "$B/AGENTS.novo.md"
igual "B AGENTS.novo.md é igual ao do kit" "$(h "$B/AGENTS.novo.md")" "$(h "$KIT/cerebro/AGENTS.md")"
igual "B contrato-robo.md ficou idêntico" "$(h "$B/contrato-robo.md")" "$H_CR_B"
igual "B modelos/constituicao.md da aluna ficou idêntica" "$(h "$B/modelos/constituicao.md")" "$H_CO_B"
nao_existe "B passagem-de-bastao.md NÃO voltou" "$B/modelos/passagem-de-bastao.md"
existe "B cópia de segurança existe (ao lado, com espaço no caminho)" "$B-antes-da-$KITV-$HOJE"
igual "B cópia de segurança tem a mesma quantidade de arquivos" "$(contar "$B-antes-da-$KITV-$HOJE")" "$N_B"
EXC_B="CLAUDE.md
modelos/resumo.md"
intocados "B tudo da aluna ficou idêntico (menos o que o kit trocou)" "$B" "$SNAP_B" "$EXC_B"
PRE2_B="$(hash_pasta "$B")"
rodar /bin/bash "$ATU" aplicar "$B"
igual "B segundo aplicar não mudou nada" "$(hash_pasta "$B")" "$PRE2_B"
nao_existe "B segundo aplicar não duplicou o .novo" "$B/AGENTS.novo-2.md"
rodar /bin/bash "$ATU" fechar "$B"
igual "B fechar antes da nota sai com 4" "$COD" "4"
mv "$B/_memoria/erros.md" "$B/_memoria/licoes.md"
rodar /bin/bash "$ATU" fechar "$B"
igual "B fechar sai com 0 mesmo com conflito pendente" "$COD" "0"
tem "B fechar lista o conflito de novo" '^  CONFLITO +AGENTS\.md -> AGENTS\.novo\.md'
igual "B .brain/versao = $KITV" "$(cat "$B/.brain/versao" 2>/dev/null)" "$KITV"
igual "B AGENTS.md da aluna ainda idêntico depois do fechar" "$(h "$B/AGENTS.md")" "$H_AG_B"
rodar /bin/bash "$ATU" ensaio "$B"
tem "B ensaio depois do fechar: NADA-A-FAZER" '^NADA-A-FAZER$'
tem "B ensaio depois do fechar: AGENTS.md vira MANTER" '^MANTER +AGENTS\.md$'
tem "B ensaio depois do fechar: contrato-robo.md vira MANTER" '^MANTER +contrato-robo\.md$'
tem "B ensaio depois do fechar: o apagado continua APAGADO-PELO-DONO" '^APAGADO-PELO-DONO +modelos/passagem-de-bastao\.md$'

# =====================================================================
secao "C migrada: cópia da casa migrada de verdade (instalação de 07/12 migrada em 08/12)"
if [ -d "$MIGRADA_REAL" ]; then
  mkdir -p "$CASAS/migrada/workspace"
  cp -R "$MIGRADA_REAL" "$CASAS/migrada/workspace/brain"
  C="$CASAS/migrada/workspace/brain"
  SNAP_C="$CASAS/migrada/antes.txt"; snap "$C" > "$SNAP_C"
  PRE_C="$(hash_pasta "$C")"; N_C="$(contar "$C")"
  SKILLS_ARQ="$C/_memoria/arquivo/skills-internas-2026-12-08"
  PRE_SK="$(hash_pasta "$SKILLS_ARQ")"
  rodar /bin/bash "$ATU" ensaio "$C"
  echo "  (saída do ensaio, trecho da tabela)"; mostrar_tabela
  igual "C ensaio sai com código 0" "$COD" "0"
  nao_tem "C ensaio: nenhum CONFLITO" '^CONFLITO '
  tem "C ensaio: TROCAR AGENTS.md (migrado e não editado)" '^TROCAR +AGENTS\.md$'
  tem "C ensaio: TROCAR modelos/resumo.md"                  '^TROCAR +modelos/resumo\.md$'
  tem "C ensaio: ARQUIVAR modelos/constituicao.md"          '^ARQUIVAR +modelos/constituicao\.md$'
  tem "C ensaio: ESPERA-NOTA _memoria/licoes.md"            '^ESPERA-NOTA +_memoria/licoes\.md$'
  igual "C ensaio não gravou nada" "$(hash_pasta "$C")" "$PRE_C"
  EXC_C="$(printf '%s\n' "$SAIDA" | awk '$1=="TROCAR"||$1=="ARQUIVAR"{print $2}')"
  rodar /bin/bash "$ATU" aplicar "$C"
  igual "C aplicar sai com código 0" "$COD" "0"
  intocados "C nenhum arquivo da aluna mudou" "$C" "$SNAP_C" "$EXC_C"
  igual "C a pasta skills-internas-2026-12-08 ficou intocada" "$(hash_pasta "$SKILLS_ARQ")" "$PRE_SK"
  igual "C cópia de segurança com a mesma contagem" "$(contar "$C-antes-da-$KITV-$HOJE")" "$N_C"
  igual "C despedida.sh (já migrado) continua executável" "$([ -x "$C/.claude/hooks/despedida.sh" ] && echo sim || echo nao)" "sim"
else
  falhou "C a casa migrada de verdade existe" "não achei $MIGRADA_REAL"
fi

# =====================================================================
secao "D rebaixar: versão instalada maior que a do kit"
D="$(nova_casa rebaixar)"
/bin/bash "$ATU" aplicar "$D" >/dev/null 2>&1
mv "$D/_memoria/erros.md" "$D/_memoria/licoes.md"
/bin/bash "$ATU" fechar "$D" >/dev/null 2>&1
printf '0.10.0\n' > "$D/.brain/versao"
PRE_D="$(hash_pasta "$D")"; IRM_D="$(irmaos "$D")"
rodar /bin/bash "$ATU" ensaio "$D"
igual "D ensaio: código 3" "$COD" "3"
tem "D ensaio: REBAIXAR-RECUSADO" 'REBAIXAR-RECUSADO'
rodar /bin/bash "$ATU" aplicar "$D"
igual "D aplicar: código 3" "$COD" "3"
tem "D aplicar: REBAIXAR-RECUSADO" 'REBAIXAR-RECUSADO'
rodar /bin/bash "$ATU" fechar "$D"
igual "D fechar: código 3" "$COD" "3"
igual "D nada mudou na pasta inteira" "$(hash_pasta "$D")" "$PRE_D"
igual "D nenhuma cópia nova ao lado" "$(irmaos "$D")" "$IRM_D"
# 0.10.0 > 0.9.0 é numérico, não de texto
printf '0.9.0\n' > "$D/.brain/versao"
rodar /bin/bash "$ATU" ensaio "$D"
tem "D 0.9.0 contra kit 0.3.0 também é rebaixar" 'REBAIXAR-RECUSADO'
# versão instalada MENOR com 0.10.0 no kit não é testável aqui sem outro kit; a comparação é a mesma função

# =====================================================================
secao "E plugin"
E="$(nova_casa plugin)"
mkdir -p "$CASAS/plugin/plugin-instalado"
cp -R "$PROJ/lancado/brain" "$CASAS/plugin/plugin-instalado/brain"
PL="$CASAS/plugin/plugin-instalado/brain"
PRE_PL="$(hash_pasta "$PL")"; N_PL="$(contar "$PL")"
rodar /bin/bash "$ATU" ensaio "$E" --plugin "$PL"
tem "E ensaio: PLUGIN-ATUALIZAR 0.2.0 -> 0.3.0" '^PLUGIN-ATUALIZAR instalado=0\.2\.0 kit=0\.3\.0'
igual "E ensaio não mexeu no plugin" "$(hash_pasta "$PL")" "$PRE_PL"
rodar /bin/bash "$ATU" aplicar "$E" --plugin "$PL"
igual "E aplicar --plugin sai com 0" "$COD" "0"
tem "E aplicar: FEITO PLUGIN" 'FEITO PLUGIN +0\.2\.0 -> 0\.3\.0'
if grep -q '"version": "0.3.0"' "$PL/.claude-plugin/plugin.json"; then ok "E plugin instalado está na 0.3.0"; else falhou "E plugin instalado está na 0.3.0" "plugin.json: $(cat "$PL/.claude-plugin/plugin.json")"; fi
igual "E skills/guardar/SKILL.md do plugin é o do kit" "$(h "$PL/skills/guardar/SKILL.md")" "$(h "$KIT/plugin/brain/skills/guardar/SKILL.md")"
COPIA_E="$E-antes-da-$KITV-$HOJE"
existe "E cópia do plugin antigo na cópia de segurança" "$COPIA_E/_plugin-antes/.claude-plugin/plugin.json"
if grep -q '"version": "0.2.0"' "$COPIA_E/_plugin-antes/.claude-plugin/plugin.json"; then ok "E o plugin guardado é o antigo (0.2.0)"; else falhou "E o plugin guardado é o antigo" "versão errada"; fi
igual "E o plugin guardado tem todos os arquivos de antes" "$(contar "$COPIA_E/_plugin-antes")" "$N_PL"
PRE2_PL="$(hash_pasta "$PL")"; IRM_E="$(irmaos "$E")"
rodar /bin/bash "$ATU" aplicar "$E" --plugin "$PL"
tem "E segunda vez: PLUGIN-IGUAL" '^PLUGIN-IGUAL'
igual "E segunda vez: plugin não mudou" "$(hash_pasta "$PL")" "$PRE2_PL"
igual "E segunda vez: nenhuma cópia nova" "$(irmaos "$E")" "$IRM_E"
# plugin mais novo que o do kit
mkdir -p "$CASAS/plugin/plugin-novo"
cp -R "$PROJ/lancado/brain" "$CASAS/plugin/plugin-novo/brain"
PN="$CASAS/plugin/plugin-novo/brain"
sed 's/"version": "0.2.0"/"version": "0.9.0"/' "$PN/.claude-plugin/plugin.json" > "$PN/.claude-plugin/plugin.json.tmp" && mv "$PN/.claude-plugin/plugin.json.tmp" "$PN/.claude-plugin/plugin.json"
PRE_PN="$(hash_pasta "$PN")"
rodar /bin/bash "$ATU" ensaio "$E" --plugin "$PN"
tem "E plugin 0.9.0: PLUGIN-REBAIXAR-RECUSADO (ensaio)" '^PLUGIN-REBAIXAR-RECUSADO'
rodar /bin/bash "$ATU" aplicar "$E" --plugin "$PN"
tem "E plugin 0.9.0: PLUGIN-REBAIXAR-RECUSADO (aplicar)" '^PLUGIN-REBAIXAR-RECUSADO'
igual "E plugin 0.9.0 não foi tocado" "$(hash_pasta "$PN")" "$PRE_PN"

# =====================================================================
secao "F instalação antiga de 07/12 (comandos dentro de .claude/skills/)"
ZIPCASA="$SIM/trabalho/zip-2026-12-07/brain"
mkdir -p "$CASAS/antiga/workspace"
cp -R "$ZIPCASA" "$CASAS/antiga/workspace/brain"
F="$CASAS/antiga/workspace/brain"
PRE_F="$(hash_pasta "$F")"
rodar /bin/bash "$ATU" ensaio "$F"
igual "F ensaio recusa: código 2" "$COD" "2"
tem "F ensaio: RECUSADO-INSTALACAO-ANTIGA" 'RECUSADO-INSTALACAO-ANTIGA'
igual "F nada mudou" "$(hash_pasta "$F")" "$PRE_F"
mkdir -p "$CASAS/antiga/skills-que-o-instalar-brain-arquivaria"
mv "$F/.claude/skills" "$CASAS/antiga/skills-que-o-instalar-brain-arquivaria/skills"
SNAP_F="$CASAS/antiga/antes.txt"; snap "$F" > "$SNAP_F"
rodar /bin/bash "$ATU" ensaio "$F"
echo "  (saída do ensaio, trecho da tabela)"; mostrar_tabela
igual "F sem as skills, o ensaio sai com 0" "$COD" "0"
nao_tem "F nenhum CONFLITO (07/12 intacto conta como não editado)" '^CONFLITO '
tem "F despedida.sh de 07/12: TROCAR" '^TROCAR +\.claude/hooks/despedida\.sh$'
rodar /bin/bash "$ATU" aplicar "$F"
igual "F aplicar sai com 0" "$COD" "0"
igual "F despedida.sh agora é o do kit" "$(h "$F/.claude/hooks/despedida.sh")" "$(h "$KIT/cerebro/.claude/hooks/despedida.sh")"
if [ -x "$F/.claude/hooks/despedida.sh" ]; then ok "F despedida.sh trocado continua executável"; else falhou "F despedida.sh trocado continua executável" "perdeu o bit x"; fi
EXC_F="$(printf '%s\n' "$SAIDA" | awk '/^FEITO TROCADO|^FEITO ARQUIVADO/{print $3}')"
intocados "F nada fora do que foi trocado mudou" "$F" "$SNAP_F" "$EXC_F"

# =====================================================================
secao "G fim de linha do Windows (CRLF) não faz arquivo intacto parecer editado"
G="$(nova_casa crlf)"
for f in contrato-robo.md modelos/conceito.md AGENTS.md; do
  awk '{printf "%s\r\n", $0}' "$G/$f" > "$G/$f.tmp" && mv "$G/$f.tmp" "$G/$f"
done
rodar /bin/bash "$ATU" ensaio "$G"
nao_tem "G nenhum CONFLITO nem MANTER por causa do CRLF" '^(CONFLITO|MANTER) '
tem "G AGENTS.md antigo em CRLF: TROCAR" '^TROCAR +AGENTS\.md$'
nao_tem "G contrato-robo.md em CRLF não aparece como diferente" 'contrato-robo\.md'

# =====================================================================
secao "H fechar cedo demais e pasta que não é cérebro"
HH="$(nova_casa fechar-cedo)"
mv "$HH/_memoria/erros.md" "$HH/_memoria/licoes.md"
PRE_H="$(hash_pasta "$HH")"
rodar /bin/bash "$ATU" fechar "$HH"
igual "H fechar sem aplicar: código 5" "$COD" "5"
tem "H fechar sem aplicar: FALTA-APLICAR" 'FALTA-APLICAR'
igual "H fechar recusado não gravou nada" "$(hash_pasta "$HH")" "$PRE_H"
mkdir -p "$CASAS/vazia"
rodar /bin/bash "$ATU" ensaio "$CASAS/vazia"
igual "H pasta vazia: código 2" "$COD" "2"
tem "H pasta vazia: RECUSADO" '^RECUSADO'

# =====================================================================
secao "Resultado"
echo "OK: $OKS   FALHOU: $FALHAS"
if [ "$FALHAS" -eq 0 ]; then echo "TUDO CERTO"; exit 0; else echo "HOUVE FALHAS"; exit 1; fi
