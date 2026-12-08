#!/usr/bin/env bash
# Coleta as mensagens do dono nas sessões do Claude Code desde uma data.
# Uso: [ULTIMA=<arquivo>] coletar.sh [AAAA-MM-DD]   (sem data: usa o arquivo de última leitura, ou 7 dias atrás)
# Saída: caminho de um arquivo .md agrupado por pasta. Segredos viram [SEGREDO].
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
# ULTIMA: arquivo com a data da última leitura (o plugin passa o da pasta de dados dele).
ULTIMA="${ULTIMA:-$DIR/ultima-leitura.txt}"
DESDE="${1:-$(cat "$ULTIMA" 2>/dev/null || date -v-7d +%F)}"
SAIDA="${TMPDIR:-/tmp}/mapear-$(date +%F).md"
TMP="$(mktemp)"
DIAS=$(( ( $(date +%s) - $(date -j -f %F "$DESDE" +%s) ) / 86400 + 2 ))
SLUG=$(printf '%s' "$HOME" | sed 's|[/.]|-|g')
cd "$HOME/.claude/projects"
find . -name '*.jsonl' -mtime -"$DIAS" ! -path '*scratchpad*' ! -path '*/subagents/*' \
  ! -path '*personal*' ! -path '*simulacoes*' ! -path '*iteration*' ! -path "./$SLUG/*" |
while read -r f; do
  p=$(echo "$f" | cut -d/ -f2 | sed "s/${SLUG}-//;s/Library-Application-Support-Claude-scratch.*/scratch/")
  jq -rs --arg p "$p" --arg d "$DESDE" '
    def txt: if (.message.content|type)=="string" then .message.content
             else ([.message.content[]?|select(.type=="text")|.text]|join(" ")) end;
    def limpa: gsub("<widget_context_hint>.*";"") | gsub("\\s+";" ");
    foreach (.[] | select((.type=="user" and (.isMeta|not)) or .type=="assistant")) as $e
      ({ctx:"", out:null};
       if $e.type=="assistant" then
         ($e|txt) as $t | (if ($t|length)>0 then .ctx=$t else . end) | .out=null
       else
         ($e|txt|limpa) as $m
         | if (($e.timestamp//"")>=$d) and ($m|length)>3 and ($m|test("^\\s*<")|not) then
             .out = (if ($m|length)<40 and (.ctx|length)>0
                     then "\($m|.[0:400])  ⟵ respondendo a: …\(.ctx|limpa|.[-300:])"
                     else ($m|.[0:400]) end)
           else .out=null end
       end;
       select(.out) | "\($p)\t\(.out)")' "$f" 2>/dev/null || true
done > "$TMP"
# esconde segredos (padrões do /mapear + do /tutorial) e conta onde apareceram
SEGRE='eyJ[A-Za-z0-9_.-]{20,}|EAA[A-Za-z0-9]{30,}|GOCSPX-[A-Za-z0-9_-]+|sk-[A-Za-z0-9_-]{16,}|ghp_[A-Za-z0-9]{20,}|AIza[A-Za-z0-9_-]{30,}|bearer\s+[A-Za-z0-9._~+\/-]{16,}|(?:access_token|refresh_token|api[_-]?key|secret|token|senha|password)\s*[:=]\s*["\x27]?[^\s,"\x27]{12,}'
SEG=$(SEGRE="$SEGRE" perl -ne '$n++ if /$ENV{SEGRE}/i; END{print $n+0}' "$TMP")
SEGPASTAS=$(SEGRE="$SEGRE" perl -ne 'print((split /\t/)[0],"\n") if /$ENV{SEGRE}/i' "$TMP" | sort -u | tr '\n' ' ')
SEGRE="$SEGRE" perl -pi -e 's/$ENV{SEGRE}/[SEGREDO]/gi' "$TMP"
# tira testes automáticos (mesmo pedido 4+ vezes) e duplicatas
REP="$(mktemp)"
cut -f2 "$TMP" | cut -c1-100 | sort | uniq -c | awk '$1>=4{$1="";print substr($0,2)}' > "$REP"
{
  echo "# Mensagens do dono desde $DESDE"
  echo "Segredos escondidos: $SEG (pastas: ${SEGPASTAS:-nenhuma})"
  awk -F'\t' 'FILENAME==ARGV[1]{e[$0];next} !(substr($2,1,100) in e) && !s[$1 substr($2,1,120)]++' "$REP" "$TMP" |
    sort -t$'\t' -k1,1 -s | awk -F'\t' '{if($1!=p){print "\n### "$1;p=$1} print "- "$2}'
} > "$SAIDA"
rm -f "$TMP" "$REP"
echo "$SAIDA"
