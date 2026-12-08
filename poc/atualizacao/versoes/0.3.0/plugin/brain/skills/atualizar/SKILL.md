---
name: atualizar
description: Guarda no cérebro o que valeu desta conversa. Use no fim da sessão, quando o dono disser "atualiza", "salva", "anota isso", "guarda isso", "valeu", "era isso", ou quando a conversa mudou algo do negócio, uma decisão, uma prioridade ou revelou um erro.
---

# /brain:atualizar

## Antes de tudo: ache a pasta do cérebro
Todo caminho deste comando (`AGENTS.md`, `INDICE.md`, `_contexto/`, `_memoria/`, `fontes/`, `conhecimento/`, `projetos/`, `areas/`, `modelos/`...) é relativo à pasta do cérebro, não à pasta em que a conversa está aberta. Ache-a nesta ordem:
1. A pasta atual, se ela tem `AGENTS.md` e `_contexto/`.
2. O caminho que as instruções do dono (`CLAUDE.md`) dão para o cérebro.
3. `~/workspace/brain/` (no Windows, `workspace\brain` dentro da pasta do usuário).

Se nenhuma existir, pare e diga ao dono para rodar o `/instalar-brain`. Não crie a pasta por conta própria.
Se a conversa está aberta em outra pasta, escreva uma linha "Cérebro: <caminho>" antes de continuar, leia o `AGENTS.md` de lá, e leia e grave tudo com o caminho completo. Nada do cérebro é gravado na pasta da conversa.

Leve por contrato: trabalha com o que aconteceu NESTA conversa. Não varre o cérebro (isso é a `/brain:faxina`).
A tabela "aconteceu X, escreve em Y" do `AGENTS.md` vence o que estiver escrito aqui.
Robô e rotina agendada não rodam este comando.

## Passo 1: o que vale guardar
Liste para você mesmo, a partir da conversa:
- feito hoje, ideia, pendência aberta ou resolvida → diário
- fato novo do dono ou da empresa, correção de preferência → `_contexto/eu.md` ou `empresa.md`
- mudança de prioridade, onde paramos → `_contexto/agora.md`
- decisão tomada → `_memoria/decisoes.md`
- erro que custou caro → `_memoria/erros.md`, só com evidência (correção do dono ou registro concreto), nunca por auto-diagnóstico
- andamento de um projeto ou área → linha do tempo da ficha
- recado do robô já tratado → diário, e mover o recado para `_memoria/arquivo/recados/`
Fica de fora: pergunta solta, teste, coisa trivial, palpite seu.
O que veio de fora (mensagem de terceiro, recado do robô, site, aula) entra no diário como citação, com `origem: externo`. Só sobe para `_contexto/` ou `decisoes.md` como fato do dono se ele confirmar nesta conversa. Na dúvida se vale, não guarda.
Conversa toda trivial: diga "nada desta conversa precisa ser guardado" e pare.

## Passo 2: conferir antes de escrever
Leia só os 2 a 4 arquivos que vai tocar. Para cada linha nova, cheque as 4 doenças:
1. **Duplicata**: já está lá, ou em outro arquivo? Então não repita; aponte.
2. **Contradição**: briga com algo escrito? Mostre as duas versões ao dono e pergunte qual vale.
3. **Vencido**: substitui algo velho? Decisão: entrada nova com `Substitui:` e a antiga vira `substituída em <data>`. Ficha: o velho desce para a linha do tempo como "valeu de X a Y".
4. **Data relativa**: troque "ontem", "semana que vem" por data absoluta.
5. **Ambíguo**: a frase cabe em duas leituras que mudam o resultado? Pergunte antes de gravar. Exemplos: "a partir de janeiro" vale para a turma de janeiro ou só para as seguintes? "até sexta" é qual sexta? Uma pergunta curta, com as duas leituras numeradas.

## Passo 3: mostrar o plano e esperar o sim
Mostre UMA vez, curto, no formato:
```
Vou guardar:
- _memoria/diario/2026-12-03-dono.md → (as linhas reais)
- _memoria/decisoes.md → (a entrada real)
Ok?
```
Só escreva depois do "sim" (ou "ok", "pode"). Se o dono mudar algo, ajuste e escreva.
Exceção: o diário pode ser escrito sem esperar, se for a única coisa a guardar.

## Passo 4: escrever, nesta ordem
1. Diário: rode `date +%H:%M` e acrescente no fim um bloco `## HH:MM · <origem>` com o que aconteceu. Nunca reescreva blocos antigos.
2. `agora.md`: reescreva (é destilado). Atualize a data no topo. Pendência só sai com o motivo.
3. Fichas de projeto/área: linha nova no topo da linha do tempo; parte de cima só se aprovado.
4. `decisoes.md` e `erros.md`: só acrescente no fim. Causa de erro entra como HIPÓTESE, salvo se o dono confirmou.
   Decisão ou erro com "Rever em": acrescente também em `agora.md`, na seção "Para rever", uma linha curta `- AAAA-MM-DD: <o quê> (ver decisoes.md)`. Assim a data vencida aparece em toda conversa.
   Completar um campo em branco de uma entrada criada nesta mesma conversa pode; mudar entrada antiga, não.
5. `_contexto/eu.md` e `empresa.md`: edite só a linha certa; fato que muda leva data e fonte.
6. `INDICE.md`: criou área, projeto ou conceito importante, ou um projeto mudou de situação/acabou? Acrescente, ajuste ou tire a linha (só ponteiro, nenhum fato).
7. Recados tratados: mova o arquivo para `_memoria/arquivo/recados/` (o que foi decidido já está no diário).

## Passo 5: dizer o que fez
Uma linha por arquivo: o que escreveu e onde. Se algo falhou, diga qual e por quê.

## Regras
- Nunca reformate um arquivo inteiro. Nunca apague linha sem dizer.
- Nunca invente: só guarde o que foi dito ou feito na conversa. Campo de molde sem resposta (ex.: alternativas, rever em) fica de fora, não preenchido por dedução.
- Arquivo de `_contexto/` passou do teto de linhas? Escreva e avise que está grande.
