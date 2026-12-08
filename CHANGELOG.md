# Histórico de mudanças

A mudança mais nova fica em cima. Cada entrada traz a data, a versão do plugin e, primeiro, o que muda para o aluno.

## 08/12/2026 · instalador

### O que muda para o aluno
- O `/instalar-brain` passa a comparar a versão do plugin por número (maior.menor.correção) e nunca rebaixa. Se os comandos instalados já são de uma versão mais nova que a do instalador, ele não mexe e avisa. Antes, qualquer versão diferente era copiada por cima.

### Por dentro
- Só o `SKILL.md` do instalador mudou (regras 6 e 9). O plugin continua 0.2.0.
- Guia publicado em 08/12/2026 com este instalador e com os textos do plugin 0.2.0.

## 08/12/2026 · plugin 0.2.0

### O que muda para o aluno
- Os seis comandos valem em qualquer pasta e começam com `brain:`. O `/atualizar` virou `/brain:atualizar`, e o mesmo vale para `comecar`, `faxina`, `guardar`, `importar` e `mapear`.
- O `/instalar-brain` agora instala também os comandos, como plugin, em `~/.claude/skills/brain/`.
- Quem instalou em 07/12 roda o `/instalar-brain` de novo. Ele guarda os comandos antigos em `_memoria/arquivo/skills-internas-AAAA-MM-DD/` e troca os nomes no `AGENTS.md`, no `README.md` e no gancho de despedida. Não mexe em nada do que a pessoa preencheu.
- O Plano B do guia (instalar sem a skill) passa a pedir dois arquivos: `brain.zip` e `plugin-brain.zip`.

### Por dentro
- Plugin 0.2.0: cada comando acha a pasta do cérebro antes de agir (a pasta atual, depois o caminho dado no `CLAUDE.md`, depois `~/workspace/brain/`) e grava só nela.
- `mapear`: a data da última leitura passou para a pasta de dados do plugin (`${CLAUDE_PLUGIN_DATA}`), e o `coletar.sh` recebeu uma correção no filtro de mensagens repetidas.
- Modelo do cérebro sem `.claude/skills/`. As seis skills internas foram para `arquivo/modelo-skills-internas-2026-12-08/`.
- `empacotar.sh` novo: refaz os três pacotes (`brain.zip`, `plugin-brain.zip` e `instalar-brain.skill`).
- O projeto ganhou git e o repositório privado `brain-instalador`.
- O que foi testado e o que falta testar está no `README.md`.

### Situação em 08/12
- Guia das aulas com os textos novos, compilado e ainda não publicado.
- Turma de 07/12 ainda não avisada para reinstalar.

## 08/12/2026 · plugin 0.1.0 (só na máquina do dono)
- Primeira versão do plugin `brain`, feita a partir das seis skills internas e instalada pelo catálogo local (`brain@brain-local`). Os textos ainda usavam os nomes antigos e caminhos relativos à pasta do cérebro. Não foi para o aluno.

## 07/12/2026 · primeira entrega aos alunos
- O aluno recebeu a pasta do cérebro com os seis comandos dentro dela (`.claude/skills/` do próprio cérebro): `/comecar`, `/atualizar`, `/guardar`, `/faxina`, `/mapear` e `/importar`. Eles só apareciam com a conversa aberta na pasta do cérebro.
- O `/instalar-brain` montava a pasta em `~/workspace/brain/` e ligava o cérebro ao `CLAUDE.md` global.
