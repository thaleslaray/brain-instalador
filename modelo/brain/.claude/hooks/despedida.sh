#!/bin/sh
# Quando o dono se despede, lembra a IA de oferecer o /brain:atualizar (regra 5 do AGENTS.md).
entrada=$(cat)
if printf '%s' "$entrada" | grep -qiE '"prompt" *: *"[^"]{0,80}(valeu|vlw|era isso|obrigad|brigad|fechou|tchau|at[eé] mais|at[eé] amanh)'; then
  echo "O dono está se despedindo. Antes de responder, confira: esta conversa teve decisão, fato novo do negócio (número, resultado, pessoa, preço), mudança de prioridade ou pendência que ainda NÃO foi guardada no brain? Se teve, termine a resposta com uma linha: \"Guardo no brain? <o quê, em poucas palavras>\". Se não teve, ou se já foi guardado, só se despeça."
fi
exit 0
