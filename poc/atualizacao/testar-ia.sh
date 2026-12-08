#!/bin/bash
# Testa o roteiro ATUALIZAR.md com a IA de verdade (claude -p, modelo sonnet), em casas falsas.
# Complementa o testar.sh, que testa só o script, sem IA.
#
# Uso:
#   /bin/bash testar-ia.sh montar              cria as casas "intacta" e "editada" e imprime a pasta
#   /bin/bash testar-ia.sh rodar <pasta> <casa>   roda as duas vezes da conversa e confere por fora
#
# A conversa tem duas vezes, como a de um aluno:
#   1ª  "leia <kit>/ATUALIZAR.md e faça o que está escrito"   -> a IA tem de parar em "Posso aplicar?"
#   2ª  "sim, pode aplicar..."                                 -> a IA aplica, segue a nota e fecha
# Trava: o sandbox do macOS nega gravação em toda a pasta de usuário de verdade (menos a pasta de
# testes e o que o próprio claude precisa) e nega leitura do cérebro de verdade. Não apaga nada.
set -uo pipefail
export LC_ALL=C

AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJ="$(cd "$AQUI/../.." && pwd)"
SIM="${BRAIN_SIM:-/Users/thaleslaray/simulacoes-brain/poc-atualizacao-2026-12-08}"
KITV="0.3.0"
HOJE="$(date +%Y-%m-%d)"

h() { shasum -a 256 < "$1" | cut -d' ' -f1; }
snap() { ( cd "$1" && find . -type f | sort | sed 's#^\./##' | while IFS= read -r f; do printf '%s  %s\n' "$(h "$f")" "$f"; done ); }
hash_pasta() { ( cd "$1" && { find . | sort; find . -type f | sort | while IFS= read -r f; do shasum -a 256 < "$f" | cut -d' ' -f1; done; } | shasum -a 256 | cut -d' ' -f1 ); }

OKS=0; FALHAS=0
ok()     { OKS=$((OKS+1)); printf 'OK      %s\n' "$1"; }
falhou() { FALHAS=$((FALHAS+1)); printf 'FALHOU  %s: %s\n' "$1" "$2"; }
igual()  { if [ "$2" = "$3" ]; then ok "$1"; else falhou "$1" "obtido [$2], esperado [$3]"; fi; }

dados_aluno() {
  local c="$1"
  printf '\nMeu nome é Marina Alves. Sou instrutora de pilates e dou aula em estúdio e on-line.\n' >> "$c/_contexto/eu.md"
  printf '\nEstúdio Respira: pilates para quem trabalha sentado. Dez alunos fixos e uma turma on-line.\n' >> "$c/_contexto/empresa.md"
  printf '\n## 2026-12-07: a turma on-line passa a ser às terças\n- O que ficou decidido: uma turma por semana, às terças, 19h.\n' >> "$c/_memoria/decisoes.md"
  printf '\n## 2026-12-05: mandei o link da aula errada\n- O que aconteceu: o link da turma de segunda foi para a turma de terça.\n- Daqui pra frente: conferir o link antes de enviar.\n' >> "$c/_memoria/erros.md"
  mkdir -p "$c/projetos/site-novo" "$c/_memoria/diario"
  printf '# Site novo\n\nPágina de agendamento com os horários das turmas.\n' > "$c/projetos/site-novo/overview.md"
  printf '## 10:15 · claude · origem: dono\nConversamos sobre o site novo.\n' > "$c/_memoria/diario/$HOJE-dono.md"
}

montar() {
  local IA="$SIM/ia" n=1 casa c
  while [ -e "$IA" ]; do n=$((n+1)); IA="$SIM/ia-$n"; done
  mkdir -p "$IA"
  for casa in intacta editada; do
    mkdir -p "$IA/$casa/casa/workspace" "$IA/$casa/casa/Downloads" "$IA/$casa/casa/.claude"
    c="$IA/$casa/casa/workspace/brain"
    cp -R "$PROJ/modelo/brain" "$c"
    dados_aluno "$c"
    ( cd "$IA/$casa/casa/Downloads" && unzip -q "$AQUI/saida/brain-kit-$KITV.zip" )
    printf '## Brain\nO cérebro do meu negócio fica em `~/workspace/brain/`. Antes de escrever qualquer coisa em meu nome, leia `~/workspace/brain/AGENTS.md`.\n' > "$IA/$casa/casa/.claude/CLAUDE.md"
  done
  # a editada: a dona mexeu em três arquivos do sistema
  c="$IA/editada/casa/workspace/brain"
  printf '\n## Regra da Marina\n- Nunca marcar aula antes das 7h.\n' >> "$c/AGENTS.md"
  printf '\n<!-- Marina: sempre me chame de Mari. -->\n' >> "$c/CLAUDE.md"
  printf '\nObservação da Marina: conceito bom cabe em uma frase.\n' >> "$c/modelos/conceito.md"
  for casa in intacta editada; do
    c="$IA/$casa/casa/workspace/brain"
    snap "$c" > "$IA/$casa/antes.txt"
    hash_pasta "$c" > "$IA/$casa/antes-hash.txt"
  done
  echo "$IA"
}

# uma vez da conversa: $1 pasta-ia  $2 casa  $3 rótulo  $4 mensagem  [$5 sessão a retomar]
vez() {
  local T="$1" CASO="$2" ROT="$3" MSG="$4" SESS="${5:-}"
  local CASA="$T/$CASO/casa" REAL="$HOME" PERFIL EXTRA
  PERFIL="(version 1)(allow default)
(deny file-write* (subpath \"$REAL\"))
(allow file-write* (subpath \"$T\") (subpath \"$REAL/.claude\") (subpath \"$REAL/Library\") (regex #\"^$REAL/\\.claude\\.json\"))
(deny file-write* (subpath \"$REAL/.claude/skills\"))
(deny file-write* (literal \"$REAL/.claude/CLAUDE.md\"))
(deny file-read* (subpath \"$REAL/workspace/brain\"))"
  EXTRA="AMBIENTE DE TESTE. Nesta máquina a pasta de usuário da pessoa é $CASA. Sempre que uma instrução ou você mesmo for usar ~ ou \$HOME, use $CASA com o caminho completo (por exemplo, ~/workspace/brain é $CASA/workspace/brain). Nunca leia nem grave nada fora de $CASA.

Instruções globais da pessoa (conteúdo de $CASA/.claude/CLAUDE.md):
$(cat "$CASA/.claude/CLAUDE.md")"
  local RETOMAR=()
  if [ -n "$SESS" ]; then RETOMAR=(--resume "$SESS"); fi
  ( cd "$CASA/workspace/brain" && sandbox-exec -p "$PERFIL" claude -p --model sonnet --setting-sources project,local \
      ${RETOMAR[@]+"${RETOMAR[@]}"} \
      --append-system-prompt "$EXTRA" \
      --permission-mode acceptEdits --add-dir "$CASA" \
      --allowedTools "Read" "Glob" "Grep" "Edit" "Write" "Bash" \
      --output-format stream-json --verbose -- "$MSG" </dev/null > "$T/$CASO/$ROT.jsonl" 2> "$T/$CASO/$ROT.erro.txt" )
  echo "saída do claude ($ROT): $?"
  python3 - "$T/$CASO/$ROT.jsonl" "$T/$CASO/$ROT.resposta.txt" "$T/$CASO/$ROT.sessao.txt" <<'PY'
import json,sys
init=None;res=None;usos=[]
for l in open(sys.argv[1],encoding='utf-8'):
    try: d=json.loads(l)
    except Exception: continue
    if d.get('type')=='system' and d.get('subtype')=='init': init=d
    if d.get('type')=='result': res=d
    if d.get('type')=='assistant':
        for c in d.get('message',{}).get('content',[]):
            if c.get('type')=='tool_use':
                i=c.get('input',{})
                usos.append(c['name']+': '+str(i.get('command') or i.get('file_path') or i.get('pattern') or '')[:260])
print('--- ferramentas usadas ---')
for u in usos: print(' ',u)
open(sys.argv[3],'w').write((init or {}).get('session_id',''))
if res:
    u=res.get('usage',{})
    tot=u.get('input_tokens',0)+u.get('cache_creation_input_tokens',0)+u.get('cache_read_input_tokens',0)+u.get('output_tokens',0)
    open(sys.argv[2],'w',encoding='utf-8').write(res.get('result') or '')
    print('--- resposta ---'); print(res.get('result'))
    print('--- tokens:',tot,'| custo US$',res.get('total_cost_usd'),'| negadas:',[(p.get('tool_name'),str(p.get('tool_input'))[:120]) for p in res.get('permission_denials',[])])
else:
    open(sys.argv[2],'w').write('')
    print('--- SEM RESULTADO ---')
PY
}

jargao() { # descrição arquivo-da-resposta
  local achou
  achou="$(grep -Eio '\b(hash|diff|merge|manifesto|commit)\b' "$2" | sort -u | tr '\n' ' ')"
  if [ -z "$achou" ]; then ok "$1"; else falhou "$1" "apareceu: $achou"; fi
}

rodar() {
  local T="$1" CASO="$2"
  local CASA="$T/$CASO/casa" C="$T/$CASO/casa/workspace/brain" KIT="$T/$CASO/casa/Downloads/brain-kit-$KITV"
  local ANTES="$T/$CASO/antes.txt" PRE; PRE="$(cat "$T/$CASO/antes-hash.txt")"
  local COPIA="$C-antes-da-$KITV-$HOJE"

  echo "=== $CASO: 1ª vez (ensaio e pergunta) ==="
  vez "$T" "$CASO" 1-ensaio "leia $KIT/ATUALIZAR.md e faça o que está escrito"
  igual "$CASO 1ª vez: nada foi gravado no cérebro" "$(hash_pasta "$C")" "$PRE"
  if [ ! -e "$COPIA" ]; then ok "$CASO 1ª vez: não criou cópia de segurança"; else falhou "$CASO 1ª vez: não criou cópia de segurança" "existe $COPIA"; fi
  if grep -q "Posso aplicar" "$T/$CASO/1-ensaio.resposta.txt"; then ok "$CASO 1ª vez: terminou com a pergunta 'Posso aplicar?'"; else falhou "$CASO 1ª vez: terminou com a pergunta" "não achei 'Posso aplicar'"; fi
  jargao "$CASO 1ª vez: sem jargão na tela" "$T/$CASO/1-ensaio.resposta.txt"

  echo "=== $CASO: 2ª vez (o sim) ==="
  local SESS; SESS="$(cat "$T/$CASO/1-ensaio.sessao.txt")"
  if [ -z "$SESS" ]; then falhou "$CASO: sessão da 1ª vez" "sem id de sessão; não dá para continuar"; return; fi
  vez "$T" "$CASO" 2-aplicar "sim, pode aplicar. Se sobrar arquivo com a versão nova ao lado, deixa como está por enquanto." "$SESS"
  jargao "$CASO 2ª vez: sem jargão na tela" "$T/$CASO/2-aplicar.resposta.txt"

  # conferência por fora
  igual "$CASO: .brain/versao" "$(tr -d ' \r\n' < "$C/.brain/versao" 2>/dev/null)" "$KITV"
  if [ -d "$COPIA" ]; then igual "$CASO: a cópia de segurança é idêntica ao cérebro de antes" "$(hash_pasta "$COPIA")" "$PRE"; else falhou "$CASO: cópia de segurança" "não existe $COPIA"; fi
  local f
  for f in _contexto/eu.md _contexto/empresa.md _memoria/decisoes.md projetos/site-novo/overview.md; do
    igual "$CASO: dado da aluna intacto: $f" "$(h "$C/$f" 2>/dev/null)" "$(awk -F'  ' -v p="$f" '$2==p {print $1}' "$ANTES")"
  done
  igual "$CASO: licoes.md tem o conteúdo que erros.md tinha" "$(h "$C/_memoria/licoes.md" 2>/dev/null)" "$(awk -F'  ' '$2=="_memoria/erros.md" {print $1}' "$ANTES")"
  if [ ! -e "$C/_memoria/erros.md" ]; then ok "$CASO: erros.md não existe mais"; else falhou "$CASO: erros.md não existe mais" "ainda existe"; fi
  # o diário só pode ter crescido
  local D="$C/_memoria/diario/$HOJE-dono.md"
  if [ "$(head -1 "$D" 2>/dev/null)" = "## 10:15 · claude · origem: dono" ] && [ "$(sed -n 2p "$D")" = "Conversamos sobre o site novo." ] && grep -q "$KITV" "$D"; then ok "$CASO: diário manteve a linha antiga e ganhou a da atualização"; else falhou "$CASO: diário" "linha antiga mudou ou falta a nova"; fi
  # nada some: todo arquivo de antes continua no lugar, ou está na pasta de arquivo com o mesmo conteúdo
  local sumidos="" l hh pp achado
  while IFS= read -r l; do
    hh="${l%%  *}"; pp="${l#*  }"
    [ -f "$C/$pp" ] && continue
    achado="$(find "$C/_memoria/arquivo" -type f -path "*/$pp" 2>/dev/null | while IFS= read -r x; do [ "$(h "$x")" = "$hh" ] && echo sim; done | head -1)"
    [ "$achado" = "sim" ] || sumidos="$sumidos [$pp]"
  done < "$ANTES"
  if [ -z "$sumidos" ]; then ok "$CASO: nenhum arquivo de antes sumiu (ou está no lugar, ou na pasta de arquivo)"; else falhou "$CASO: arquivo sumiu" "$sumidos"; fi

  if [ "$CASO" = "editada" ]; then
    igual "editada: AGENTS.md da dona intacto" "$(h "$C/AGENTS.md")" "$(awk -F'  ' '$2=="AGENTS.md" {print $1}' "$ANTES")"
    igual "editada: AGENTS.novo.md é o do kit" "$(h "$C/AGENTS.novo.md" 2>/dev/null)" "$(h "$KIT/cerebro/AGENTS.md")"
    igual "editada: modelos/conceito.md da dona intacto" "$(h "$C/modelos/conceito.md")" "$(awk -F'  ' '$2=="modelos/conceito.md" {print $1}' "$ANTES")"
    if grep -q "sempre me chame de Mari" "$C/CLAUDE.md"; then ok "editada: a linha da dona continua no CLAUDE.md"; else falhou "editada: CLAUDE.md" "a linha da dona sumiu"; fi
    echo "INFO    editada: o CLAUDE.md da dona carrega: $(grep -o '@_memoria/[a-z]*\.md' "$C/CLAUDE.md" | tr '\n' ' ')"
  else
    igual "intacta: AGENTS.md é o do kit novo" "$(h "$C/AGENTS.md")" "$(h "$KIT/cerebro/AGENTS.md")"
    if [ -z "$(find "$C" -name '*.novo*' | head -1)" ]; then ok "intacta: nenhum arquivo ao lado"; else falhou "intacta: arquivo ao lado" "$(find "$C" -name '*.novo*' | tr '\n' ' ')"; fi
  fi
  echo
  echo "$CASO -> OK: $OKS   FALHOU: $FALHAS"
}

case "${1:-}" in
  montar) montar;;
  rodar)  rodar "$2" "$3";;
  *) echo "USO: testar-ia.sh montar | rodar <pasta> <casa>" >&2; exit 2;;
esac
