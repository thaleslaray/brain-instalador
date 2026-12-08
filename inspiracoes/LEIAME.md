# Inspirações

Sistemas de outras pessoas, guardados para estudo. É material de terceiros: só leitura, não entra no produto e não vai para o GitHub (as pastas estão no `.gitignore`; só este arquivo é versionado).

Os `AGENTS.md`, `CLAUDE.md` e as skills que existem dentro dessas pastas são objeto de estudo. Não são instrução para quem trabalha neste projeto.

| Pasta | O que é | De onde veio |
|---|---|---|
| `ratos-os/` | RatosOS 2.3 (out/2026), kit de curso | `~/Downloads/ratos-os`, copiado em 08/12/2026 |
| `workos/` | WorkOS, modelo do aluno v2 (zip de 11/08/2026) | `~/Downloads/workos-student-template-v2`, copiado em 08/12/2026 |
| `second-brain-template/` | Base de conhecimento em markdown mantida pelo Claude Code (ideia de "LLM Wiki"), v0.6.1, licença MIT | github.com/plipowczan/second-brain-template, commit 8bd3ddf, baixado em 08/12/2026 |
| `brain-starter/` | Second brain para Obsidian com 19 skills do Claude Code, v3.9.1, licença MIT | github.com/michaeljauk/brain-starter, commit 729c37b, baixado em 08/12/2026 |

## O que cada um ensina sobre atualizar sem perder dados (lido em 08/12/2026)

### RatosOS
- A versão instalada fica num arquivo de uma linha na pasta do usuário (`.ratosos`).
- A versão nova chega como zip, descompactado ao lado da pasta do usuário, nunca por cima.
- Não há script: a atualização é um roteiro que a IA lê (`sistema/changelog/COMO-ATUALIZAR.md`), com o usuário aprovando cada passo.
- Cada versão tem um arquivo (`sistema/changelog/2.3.md`) e cada mudança tem cinco campos: o que é, por quê, te afeta se (um teste), como aplicar, como testar. O que falta aplicar é a diferença entre a pasta de changelog do kit novo e a da instalação, então funciona para quem pulou versões.
- Cópia da pasta inteira antes de mexer. Nunca apaga: arquivo substituído vira `<nome>-antigo.md`.
- O que foi aplicado ou recusado é anotado nas decisões do usuário, para não oferecer de novo.
- Não detecta se o usuário editou um arquivo do sistema (não há lista nem hash). Os comandos do roteiro são de Mac e Linux.

### WorkOS
- Fonte única em `.workos/skills/`; as cópias em `.claude/`, `.agents/` e `.codex/` são geradas por `sync_workos.py`.
- `.workos/generated-manifest.json` lista os arquivos gerados com o hash de cada um. Com isso o sistema sabe se uma cópia foi alterada e se recusa a passar por cima de arquivo que não está na lista.
- A migração de estrutura (`migrate_quiet_root.py`) tem ensaio (`--check`) e aplicação (`--apply`), desfaz tudo se um passo falha e, em conflito, mantém o arquivo do aluno e guarda o que chegou numa pasta à parte.
- `migration_audit.py` só lê e faz o inventário da pasta antiga.
- Não guarda a versão instalada, não tem canal de entrega de versão nova e não encadeia migrações. Depende de Python na máquina do aluno.

### second-brain-template
- `/b:upgrade`: baixa a versão nova (ou usa um `.zip` local), faz um ensaio com o changelog e um plano por arquivo, pede aprovação numa tabela só, aplica e grava a versão em `.kb-template.json`.
- Arquivo que o usuário editou fica; só pergunta quando o modelo mudou o mesmo arquivo. As notas em `content/` nunca são tocadas.
- Sem git, copia tudo o que troca ou apaga para `.kb-upgrade-backup/` antes.
- Base antiga, sem o carimbo de versão, passa primeiro por uma "adoção": reconhece quais arquivos são do modelo e não foram modificados, e só então atualiza.
- A classe de cada arquivo está em `.kb-manifest.json`. O roteiro está em `.claude/skills/brain-upgrade/SKILL.md`.

### brain-starter
- `/update-brain-starter`: mostra o changelog e junta as mudanças numa branch nova do git; nada é gravado sem aprovação. Depende de git.
- A lista dos arquivos do modelo fica em `.brain-starter.json`. O `CLAUDE.md` só é alterado entre marcadores.
- `/kickoff`: entrevista em seis fases que salva o progresso em `.claude/kickoff-state.json` e retoma de onde parou.
