#!/bin/bash
# atualizar.sh: a parte mecânica da atualização do cérebro (determinística, sem IA).
#
# Uso:
#   bash atualizar.sh ensaio  <pasta-do-cérebro> [--plugin <pasta-do-plugin-instalado>]
#   bash atualizar.sh aplicar <pasta-do-cérebro> [--plugin <pasta-do-plugin-instalado>]
#   bash atualizar.sh fechar  <pasta-do-cérebro>
#   bash atualizar.sh impressao <arquivo>        (imprime a impressão digital; uso interno)
#
# O kit é a pasta acima de ferramentas/. Este script nunca apaga nada.
# Códigos de saída: 0 ok | 1 erro | 2 recusado (pasta, kit ou uso) | 3 rebaixar recusado
#                   4 fechar com nota pendente | 5 fechar antes de aplicar
set -euo pipefail
export LC_ALL=C

AQUI="$(cd "$(dirname "$0")" && pwd)"
KIT="$(cd "$AQUI/.." && pwd)"
TAB=$'\t'
HOJE="${BRAIN_HOJE:-$(date +%Y-%m-%d)}"

# ---------- impressão digital: SHA-256 do conteúdo sem os \r ----------
impressao() { tr -d '\r' < "$1" | shasum -a 256 | cut -d' ' -f1; }

usar() {
  echo "USO: bash atualizar.sh <ensaio|aplicar|fechar> <pasta-do-cérebro> [--plugin <pasta-do-plugin>]" >&2
  exit 2
}

# ---------- argumentos ----------
MODO=""; PASTA=""; PLUGIN=""
while [ $# -gt 0 ]; do
  case "$1" in
    --plugin) [ $# -ge 2 ] || usar; PLUGIN="$2"; shift 2;;
    *) if [ -z "$MODO" ]; then MODO="$1"; elif [ -z "$PASTA" ]; then PASTA="$1"; else usar; fi; shift;;
  esac
done
if [ "$MODO" = "impressao" ]; then
  [ -f "$PASTA" ] || usar
  impressao "$PASTA"; exit 0
fi
case "$MODO" in ensaio|aplicar|fechar) ;; *) usar;; esac
[ -n "$PASTA" ] || usar
if [ ! -d "$PASTA" ]; then echo "RECUSADO: a pasta não existe: $PASTA" >&2; exit 2; fi
PASTA="$(cd "$PASTA" && pwd)"

# ---------- o kit ----------
for f in VERSAO manifesto.txt conhecidos.txt; do
  [ -f "$KIT/$f" ] || { echo "RECUSADO: o kit está incompleto (falta $f)" >&2; exit 2; }
done
[ -d "$KIT/cerebro" ] || { echo "RECUSADO: o kit está incompleto (falta a pasta cerebro)" >&2; exit 2; }
KITV="$(tr -d ' \r\n' < "$KIT/VERSAO")"
K_LINES="$(tr -d '\r' < "$KIT/manifesto.txt")"
C_LINES="$(tr -d '\r' < "$KIT/conhecidos.txt")"
REN_LINES=""
if [ -f "$KIT/renomeados.txt" ]; then REN_LINES="$(tr -d '\r' < "$KIT/renomeados.txt")"; fi

# o kit tem de estar inteiro: cada arquivo confere com o que o manifesto diz
while IFS= read -r linha; do
  [ -n "$linha" ] || continue
  h="$(printf '%s\n' "$linha" | awk -F'  ' '{print $1}')"
  p="$(printf '%s\n' "$linha" | awk -F'  ' '{print $4}')"
  if [ ! -f "$KIT/cerebro/$p" ] || [ "$(impressao "$KIT/cerebro/$p")" != "$h" ]; then
    echo "RECUSADO: o kit está danificado ou foi alterado (arquivo $p). Baixe o kit de novo." >&2
    exit 2
  fi
done <<EOF
$K_LINES
EOF

# ---------- (a) a pasta é mesmo um cérebro? ----------
if [ ! -f "$PASTA/AGENTS.md" ] || [ ! -d "$PASTA/_contexto" ]; then
  echo "RECUSADO: esta pasta não parece um cérebro (falta AGENTS.md ou _contexto/): $PASTA" >&2
  exit 2
fi
if [ -d "$PASTA/.claude/skills" ] && [ -n "$(find "$PASTA/.claude/skills" -type f 2>/dev/null | head -1)" ]; then
  echo "RECUSADO-INSTALACAO-ANTIGA: este cérebro ainda tem comandos dentro de .claude/skills/ (instalação de 07/12 sem migrar). Rode o /instalar-brain primeiro e depois tente de novo." >&2
  exit 2
fi

# ---------- plugin informado? ----------
plugin_versao() { sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$1/.claude-plugin/plugin.json" | head -1; }
if [ -n "$PLUGIN" ]; then
  if [ ! -f "$PLUGIN/.claude-plugin/plugin.json" ]; then
    echo "RECUSADO: a pasta do plugin não tem .claude-plugin/plugin.json: $PLUGIN" >&2; exit 2
  fi
  PLUGIN="$(cd "$PLUGIN" && pwd)"
  [ -f "$KIT/plugin/brain/.claude-plugin/plugin.json" ] || { echo "RECUSADO: o kit não traz o plugin" >&2; exit 2; }
fi

# ---------- (b) versões ----------
vcmp() {
  local a b i x y
  IFS=. read -r -a a <<< "$1"
  IFS=. read -r -a b <<< "$2"
  for i in 0 1 2 3; do
    x="${a[$i]:-0}"; x="${x//[!0-9]/}"; x=$((10#${x:-0}))
    y="${b[$i]:-0}"; y="${y//[!0-9]/}"; y=$((10#${y:-0}))
    if [ "$x" -gt "$y" ]; then echo 1; return 0; fi
    if [ "$x" -lt "$y" ]; then echo -1; return 0; fi
  done
  echo 0
}
INSTV=""
if [ -f "$PASTA/.brain/versao" ]; then INSTV="$(tr -d ' \r\n' < "$PASTA/.brain/versao")"; fi
CMPV=-1
if [ -n "$INSTV" ]; then CMPV="$(vcmp "$INSTV" "$KITV")"; fi
INSTV_TXT="${INSTV:-desconhecida (instalação sem registro de versão)}"

cabecalho() {
  echo "BRAIN-ATUALIZAR $1"
  echo "pasta: $PASTA"
  echo "versao-instalada: $INSTV_TXT"
  echo "versao-do-kit: $KITV"
}

if [ "$CMPV" = "1" ]; then
  cabecalho "$MODO"
  echo "REBAIXAR-RECUSADO: a versão instalada ($INSTV) é maior que a do kit ($KITV). Nada foi tocado."
  exit 3
fi

# ---------- base: o que a última atualização entregou ----------
TEM_INST=0; I_LINES=""
if [ -f "$PASTA/.brain/instalado.txt" ]; then TEM_INST=1; I_LINES="$(tr -d '\r' < "$PASTA/.brain/instalado.txt")"; fi

kit_sha()    { printf '%s\n' "$K_LINES" | awk -F'  ' -v p="$1" '$4==p {print $1; exit}'; }
classe_de() {
  local c
  c="$(printf '%s\n' "$K_LINES" | awk -F'  ' -v p="$1" '$4==p {print $3; exit}')"
  if [ -z "$c" ]; then c="$(printf '%s\n' "$C_LINES" | awk -F'  ' -v p="$1" '$4==p {print $3; exit}')"; fi
  echo "${c:-semente}"
}
# hashes da base para um caminho (um por linha)
base_hashes() {
  if [ "$TEM_INST" = 1 ]; then
    printf '%s\n' "$I_LINES" | awk -F'  ' -v p="$1" '$2==p {print $1}'
  else
    printf '%s\n' "$C_LINES" | awk -F'  ' -v p="$1" '$4==p {print $1}'
  fi
}
# hashes de versões anteriores à do kit (só do conhecidos.txt)
hashes_antes() { printf '%s\n' "$C_LINES" | awk -F'  ' -v p="$1" -v v="$KITV" '$4==p && $2!=v {print $1}'; }

existiu_antes() {
  local p="$1"
  if [ "$TEM_INST" = 1 ] && [ -n "$(printf '%s\n' "$I_LINES" | awk -F'  ' -v p="$p" '$2==p {print 1; exit}')" ]; then return 0; fi
  [ -n "$(hashes_antes "$p")" ]
}
base_tem() { printf '%s\n' "$(base_hashes "$1")" | grep -qxF -- "$2"; }
kit_nao_mudou() {
  local p="$1" kh bh dif prev
  kh="$(kit_sha "$p")"
  if [ "$TEM_INST" = 1 ]; then
    bh="$(base_hashes "$p")"
    [ -n "$bh" ] && printf '%s\n' "$bh" | grep -qxF -- "$kh"
    return
  fi
  prev="$(hashes_antes "$p")"
  [ -n "$prev" ] || return 1
  dif="$(printf '%s\n' "$prev" | awk -v k="$kh" 'NF && $1!=k' | wc -l | tr -d ' ')"
  [ "$dif" = "0" ]
}
# caminho antigo cujo novo nome é $1 (de renomeados.txt)
renomeado_de() { printf '%s\n' "$REN_LINES" | awk -F'  ' -v p="$1" 'NF>=2 && $1 !~ /^#/ && $2==p {print $1; exit}'; }

# ---------- onde fica a versão nova de um arquivo em conflito ----------
nome_novo() {
  local p="$1" n="$2" base dir suf stripped
  base="${p##*/}"; dir="${p%"$base"}"
  if [ "$n" -eq 1 ]; then suf="novo"; else suf="novo-$n"; fi
  stripped="${base#.}"
  if [[ "$stripped" == *.* ]]; then echo "${dir}${base%.*}.${suf}.${base##*.}"; else echo "${dir}${base}.${suf}"; fi
}
NOVO_ALVO=""; NOVO_ESTADO=""
novo_resolver() {
  local p="$1" kh n=1 cand
  kh="$(kit_sha "$p")"
  while :; do
    cand="$(nome_novo "$p" "$n")"
    if [ ! -e "$PASTA/$cand" ]; then NOVO_ALVO="$cand"; NOVO_ESTADO="livre"; return 0; fi
    if [ "$(impressao "$PASTA/$cand")" = "$kh" ]; then NOVO_ALVO="$cand"; NOVO_ESTADO="igual"; return 0; fi
    n=$((n+1))
  done
}

# ---------- decide UM estado por arquivo ----------
RES=""
registrar() { RES="${RES}$1${TAB}$2"$'\n'; }
calcular() {
  RES=""
  local sis p kh dh intacto est old
  sis="$( {
      printf '%s\n' "$K_LINES" | awk -F'  ' '$3=="sistema" {print $4}'
      if [ "$TEM_INST" = 1 ]; then
        printf '%s\n' "$I_LINES" | awk -F'  ' 'NF>=2 {print $2}' | while IFS= read -r q; do
          [ -n "$q" ] || continue
          [ "$(classe_de "$q")" = "sistema" ] && echo "$q"
        done
      else
        printf '%s\n' "$C_LINES" | awk -F'  ' '$3=="sistema" {print $4}'
      fi
    } | sort -u | awk 'NF' )" || true
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    kh="$(kit_sha "$p")"
    est=""
    if [ -f "$PASTA/$p" ]; then
      dh="$(impressao "$PASTA/$p")"
      if [ -n "$kh" ] && [ "$dh" = "$kh" ]; then
        est="IGUAL"
      else
        intacto=0
        if base_tem "$p" "$dh"; then intacto=1; fi
        if [ -n "$kh" ]; then
          if [ "$intacto" = 1 ]; then est="TROCAR"
          elif kit_nao_mudou "$p"; then est="MANTER"
          else est="CONFLITO"; fi
        else
          if [ "$intacto" = 1 ]; then est="ARQUIVAR"; else est="DEIXAR"; fi
        fi
      fi
    else
      if [ -n "$kh" ]; then
        if existiu_antes "$p"; then est="APAGADO-PELO-DONO"; else est="NOVO"; fi
      fi
    fi
    if [ -n "$est" ]; then registrar "$est" "$p"; fi
  done <<EOF
$sis
EOF
  # sementes: só as do kit; nunca toca em semente que existe
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    if [ ! -f "$PASTA/$p" ]; then
      old="$(renomeado_de "$p")"
      if [ -n "$old" ] && [ -f "$PASTA/$old" ]; then registrar "ESPERA-NOTA" "$p"
      elif ! existiu_antes "$p"; then registrar "SEMENTE-NOVA" "$p"; fi
    fi
  done <<EOF
$(printf '%s\n' "$K_LINES" | awk -F'  ' '$3=="semente" {print $4}')
EOF
}
cont() { printf '%s' "$RES" | awk -F'\t' -v s="$1" '$1==s' | wc -l | tr -d ' '; }
lista() { printf '%s' "$RES" | awk -F'\t' -v s="$1" '$1==s {print $2}' | sort; }

ORDEM="CONFLITO TROCAR NOVO SEMENTE-NOVA ESPERA-NOTA ARQUIVAR MANTER DEIXAR APAGADO-PELO-DONO"

mostrar_tabela() {
  local s p
  echo
  printf '%-20s %s\n' "ESTADO" "CAMINHO"
  for s in $ORDEM; do
    while IFS= read -r p; do
      [ -n "$p" ] || continue
      printf '%-20s %s\n' "$s" "$p"
    done <<EOF
$(lista "$s")
EOF
  done
  if [ -n "$(lista CONFLITO)" ]; then
    echo
    echo "VERSAO-NOVA-AO-LADO (o arquivo do dono não é tocado):"
    while IFS= read -r p; do
      [ -n "$p" ] || continue
      novo_resolver "$p"
      printf '  %s -> %s\n' "$p" "$NOVO_ALVO"
    done <<EOF
$(lista CONFLITO)
EOF
  fi
  echo
  echo "RESUMO"
  for s in $ORDEM IGUAL; do printf '  %-20s %s\n' "$s" "$(cont "$s")"; done
}

# ---------- plugin ----------
PLG_ESTADO=""; PLG_INST=""; PLG_KIT=""
plugin_avaliar() {
  PLG_ESTADO=""
  [ -n "$PLUGIN" ] || return 0
  PLG_INST="$(plugin_versao "$PLUGIN")"
  PLG_KIT="$(plugin_versao "$KIT/plugin/brain")"
  case "$(vcmp "${PLG_INST:-0}" "${PLG_KIT:-0}")" in
    0)  PLG_ESTADO="PLUGIN-IGUAL";;
    -1) PLG_ESTADO="PLUGIN-ATUALIZAR";;
    1)  PLG_ESTADO="PLUGIN-REBAIXAR-RECUSADO";;
  esac
}
plugin_linha() {
  [ -n "$PLG_ESTADO" ] || return 0
  echo
  echo "$PLG_ESTADO instalado=$PLG_INST kit=$PLG_KIT pasta=$PLUGIN"
  if [ "$PLG_ESTADO" = "PLUGIN-REBAIXAR-RECUSADO" ]; then echo "O plugin instalado é mais novo que o do kit. Nada foi tocado no plugin."; fi
}

# estados que exigem ação do aplicar
trabalho_de_arquivos() {
  local n p
  n=$(( $(cont TROCAR) + $(cont NOVO) + $(cont SEMENTE-NOVA) + $(cont ARQUIVAR) ))
  if [ "$n" -gt 0 ]; then return 0; fi
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    novo_resolver "$p"
    if [ "$NOVO_ESTADO" = "livre" ]; then return 0; fi
  done <<EOF
$(lista CONFLITO)
EOF
  return 1
}
pendencias() { echo $(( $(cont CONFLITO) + $(cont ESPERA-NOTA) )); }

# =====================================================================
calcular
plugin_avaliar

case "$MODO" in
# ---------------------------------------------------------------------
ensaio)
  cabecalho "ensaio (nada é gravado)"
  nada=0
  if [ "$CMPV" = "0" ] && [ "$(( $(cont TROCAR) + $(cont NOVO) + $(cont SEMENTE-NOVA) + $(cont ARQUIVAR) + $(cont CONFLITO) + $(cont ESPERA-NOTA) ))" = "0" ] && [ "$PLG_ESTADO" != "PLUGIN-ATUALIZAR" ]; then nada=1; fi
  if [ "$nada" = 1 ]; then
    mostrar_tabela
    plugin_linha
    echo
    echo "NADA-A-FAZER"
    exit 0
  fi
  mostrar_tabela
  plugin_linha
  if [ -f "$PASTA/.brain/pendente.txt" ]; then
    echo
    echo "ATENCAO: existe uma atualização começada e não fechada (.brain/pendente.txt)."
  fi
  echo
  echo "ENSAIO-CONCLUIDO: de $INSTV_TXT para $KITV. Nada foi gravado."
  exit 0
  ;;
# ---------------------------------------------------------------------
aplicar)
  cabecalho "aplicar"
  faz_arquivos=0; faz_plugin=0
  if trabalho_de_arquivos; then faz_arquivos=1; fi
  if [ "$PLG_ESTADO" = "PLUGIN-ATUALIZAR" ]; then faz_plugin=1; fi
  if [ "$faz_arquivos" = 0 ] && [ "$faz_plugin" = 0 ]; then
    mostrar_tabela
    plugin_linha
    echo
    if [ "$CMPV" = "0" ] && [ "$(pendencias)" = "0" ]; then echo "NADA-A-FAZER"
    else echo "NADA-PARA-APLICAR-AGORA: nenhum arquivo precisa mudar. Pendências (notas e conflitos) estão listadas acima."; fi
    exit 0
  fi

  # 1. cópia de segurança da pasta inteira, ao lado
  base_copia="${PASTA}-antes-da-${KITV}-${HOJE}"
  COPIA="$base_copia"; n=1
  while [ -e "$COPIA" ]; do n=$((n+1)); COPIA="${base_copia}-${n}"; done
  cp -R "$PASTA" "$COPIA"
  a="$(find "$PASTA" -type f | wc -l | tr -d ' ')"
  b="$(find "$COPIA" -type f | wc -l | tr -d ' ')"
  if [ "$a" != "$b" ]; then
    echo "ERRO: a cópia de segurança tem $b arquivos e o cérebro tem $a. Parei antes de mexer em qualquer coisa. A cópia incompleta ficou em: $COPIA" >&2
    exit 1
  fi
  echo
  echo "COPIA-DE-SEGURANCA: $COPIA ($a arquivos conferidos)"

  # 2. pasta de arquivo dentro do cérebro
  ARQ_REL="_memoria/arquivo/atualizacao-${KITV}-${HOJE}"; n=1
  while [ -e "$PASTA/$ARQ_REL" ]; do n=$((n+1)); ARQ_REL="_memoria/arquivo/atualizacao-${KITV}-${HOJE}-${n}"; done
  mkdir -p "$PASTA/$ARQ_REL"
  echo "PASTA-DE-ARQUIVO: $ARQ_REL"
  echo

  gravar() { # origem destino: grava num temporário ao lado e renomeia por cima
    mkdir -p "$(dirname "$2")"
    cp -p "$1" "$2.brain-tmp"
    mv -f "$2.brain-tmp" "$2"
  }

  # 3. TROCAR
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    mkdir -p "$(dirname "$PASTA/$ARQ_REL/$p")"
    cp -p "$PASTA/$p" "$PASTA/$ARQ_REL/$p"
    gravar "$KIT/cerebro/$p" "$PASTA/$p"
    echo "FEITO TROCADO       $p (o antigo foi para a pasta de arquivo)"
  done <<EOF
$(lista TROCAR)
EOF
  # 4. NOVO e SEMENTE-NOVA
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    gravar "$KIT/cerebro/$p" "$PASTA/$p"
    echo "FEITO CRIADO        $p"
  done <<EOF
$(lista NOVO)
$(lista SEMENTE-NOVA)
EOF
  # 5. ARQUIVAR
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    mkdir -p "$(dirname "$PASTA/$ARQ_REL/$p")"
    mv "$PASTA/$p" "$PASTA/$ARQ_REL/$p"
    echo "FEITO ARQUIVADO     $p (saiu do kit; está na pasta de arquivo)"
  done <<EOF
$(lista ARQUIVAR)
EOF
  # 6. CONFLITO: o arquivo do dono não é tocado; a versão do kit vai ao lado
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    novo_resolver "$p"
    if [ "$NOVO_ESTADO" = "livre" ]; then
      gravar "$KIT/cerebro/$p" "$PASTA/$NOVO_ALVO"
      echo "FEITO AO-LADO       $p -> $NOVO_ALVO (o arquivo do dono ficou como estava)"
    else
      echo "JA-ESTAVA AO-LADO   $p -> $NOVO_ALVO"
    fi
  done <<EOF
$(lista CONFLITO)
EOF

  # 8. pendente.txt (nunca grava versao nem instalado.txt aqui)
  mkdir -p "$PASTA/.brain"
  {
    echo "versao-destino=$KITV"
    echo "copia-de-seguranca=$COPIA"
    echo "pasta-de-arquivo=$ARQ_REL"
    while IFS= read -r p; do [ -n "$p" ] && printf 'CONFLITO  %s\n' "$p"; done <<EOF
$(lista CONFLITO)
EOF
    while IFS= read -r p; do
      [ -n "$p" ] || continue
      printf 'ESPERA-NOTA  %s  (de %s)\n' "$p" "$(renomeado_de "$p")"
    done <<EOF
$(lista ESPERA-NOTA)
EOF
  } > "$PASTA/.brain/pendente.txt.brain-tmp"
  mv -f "$PASTA/.brain/pendente.txt.brain-tmp" "$PASTA/.brain/pendente.txt"
  echo "PENDENTE-GRAVADO    .brain/pendente.txt"

  # f. plugin
  if [ "$faz_plugin" = 1 ]; then
    mkdir -p "$COPIA/_plugin-antes"
    cp -R "$PLUGIN/." "$COPIA/_plugin-antes/"
    cp -R "$KIT/plugin/brain/." "$PLUGIN/"
    echo "FEITO PLUGIN        $PLG_INST -> $PLG_KIT (o antigo está em $COPIA/_plugin-antes)"
  fi

  echo
  echo "APLICADO. Faltam: as notas de versão (ESPERA-NOTA) e depois o comando fechar."
  echo "A versão ainda NÃO foi gravada em .brain/versao."
  if [ "$(pendencias)" != "0" ]; then
    echo "PENDENCIAS:"
    while IFS= read -r p; do [ -n "$p" ] && echo "  CONFLITO     $p"; done <<EOF
$(lista CONFLITO)
EOF
    while IFS= read -r p; do [ -n "$p" ] && echo "  ESPERA-NOTA  $p"; done <<EOF
$(lista ESPERA-NOTA)
EOF
  fi
  exit 0
  ;;
# ---------------------------------------------------------------------
fechar)
  cabecalho "fechar"
  # nenhum caminho antigo pode sobrar: a nota de renomear tem de ter sido aplicada
  falta=""
  while IFS= read -r linha; do
    case "$linha" in ''|'#'*) continue;; esac
    old="$(printf '%s\n' "$linha" | awk -F'  ' '{print $1}')"
    new="$(printf '%s\n' "$linha" | awk -F'  ' '{print $2}')"
    [ -n "$(kit_sha "$new")" ] || continue
    if [ -e "$PASTA/$old" ]; then falta="${falta}  $old (deveria ter virado $new)"$'\n'; fi
  done <<EOF
$REN_LINES
EOF
  if [ -n "$falta" ]; then
    echo "NOTA-PENDENTE: ainda sobrou arquivo que a nota de versão manda renomear. Nada foi fechado."
    printf '%s' "$falta"
    exit 4
  fi
  if [ "$(( $(cont TROCAR) + $(cont NOVO) + $(cont SEMENTE-NOVA) + $(cont ARQUIVAR) ))" != "0" ] || trabalho_de_arquivos; then
    echo "FALTA-APLICAR: ainda há arquivos para trocar, criar ou arquivar. Rode o aplicar antes do fechar. Nada foi fechado."
    exit 5
  fi
  conflitos="$(lista CONFLITO)"
  mkdir -p "$PASTA/.brain"
  printf '%s\n' "$K_LINES" | awk -F'  ' 'NF>=4 {print $1 "  " $4}' | sort -k2 > "$PASTA/.brain/instalado.txt.brain-tmp"
  mv -f "$PASTA/.brain/instalado.txt.brain-tmp" "$PASTA/.brain/instalado.txt"
  printf '%s\n' "$KITV" > "$PASTA/.brain/versao.brain-tmp"
  mv -f "$PASTA/.brain/versao.brain-tmp" "$PASTA/.brain/versao"
  if [ -f "$PASTA/.brain/pendente.txt" ]; then
    destino="$(sed -n 's/^pasta-de-arquivo=//p' "$PASTA/.brain/pendente.txt" | head -1)"
    if [ -n "$destino" ] && [ -d "$PASTA/$destino" ]; then
      alvo="$PASTA/$destino/pendente.txt"; n=1
      while [ -e "$alvo" ]; do n=$((n+1)); alvo="$PASTA/$destino/pendente-$n.txt"; done
      mv "$PASTA/.brain/pendente.txt" "$alvo"
    fi
  fi
  echo "FECHADO: o cérebro está na versão $KITV. Gravados .brain/versao e .brain/instalado.txt."
  if [ -n "$conflitos" ]; then
    echo "CONFLITOS-QUE-CONTINUAM (o arquivo do dono ficou, a versão nova está ao lado):"
    while IFS= read -r p; do
      [ -n "$p" ] || continue
      novo_resolver "$p"
      echo "  CONFLITO  $p -> $NOVO_ALVO"
    done <<EOF
$conflitos
EOF
  fi
  exit 0
  ;;
esac
