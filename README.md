# Brain (produto)

O brain que o Thales usa e que vai para os alunos. Aqui se desenvolve; o uso do dia a dia é em `~/workspace/brain/`.

## O que tem em cada pasta
| Pasta | O que é | Quem lê |
|---|---|---|
| `plugin/` | O plugin `brain` em desenvolvimento: as seis skills (`brain:atualizar`, `brain:comecar`, `brain:faxina`, `brain:guardar`, `brain:importar`, `brain:mapear`). | ninguém além de quem desenvolve |
| `lancado/brain/` | A cópia lançada do plugin. Só muda pelo `./lancar.sh`. Nunca edite à mão. | o Claude do dono (plugin instalado) |
| `modelo/` | A pasta de cérebro vazia que o aluno recebe (`brain/`), sem os comandos, e o `brain.zip` dela. | a skill de instalação |
| `instalador/` | A skill `instalar-brain` (fonte em `instalar-brain/`, pacote em `instalar-brain.skill`). Leva dois zips em `assets/` (`brain.zip`, o cérebro, e `plugin-brain.zip`, os comandos) e instala o plugin em `~/.claude/skills/brain/` do aluno. | o aluno, pelo guia |
| `arquivo/` | O que saiu do produto, guardado em vez de apagado. | ninguém |

## Regras
1. Conversa sobre melhorar o brain acontece em sessão aberta NESTA pasta, não em `~/workspace/brain/`.
2. Teste roda em cópia (`~/simulacoes-brain/` ou pasta temporária), nunca no cérebro de verdade.
3. O cérebro do dono só recebe mudança no plugin pelo `./lancar.sh`, com o sim dele.
4. O guia das aulas fica em `~/Projetos/imersao/implementacaoguiada/guia/`. Ele serve cópias de `modelo/brain.zip`, de `instalador/instalar-brain.skill` e de `instalador/instalar-brain/assets/plugin-brain.zip` em `guia/public/assets/`.

## Como lançar o plugin
1. Mexa em `plugin/`, suba a versão em `plugin/.claude-plugin/plugin.json` e faça o commit.
2. Rode `./lancar.sh`.
3. Rode `./empacotar.sh`, para o aluno receber a versão nova.
4. Feche e abra o Claude.

## Como o plugin chega ao aluno
Quem só tem o app Claude Desktop não tem o comando `claude` no terminal. Por isso o plugin vai como pasta em `~/.claude/skills/brain/`, que o Claude Code carrega sozinho como `brain@skills-dir` (documentação: code.claude.com/docs/en/plugins/create, seção "Make a plugin load in every session"). O aluno que já tinha o cérebro roda `/instalar-brain` de novo e a skill migra: arquiva as skills internas em `_memoria/arquivo/` e troca os nomes no `AGENTS.md`, no `README.md` e no gancho. Na máquina do dono o plugin continua vindo do catálogo local (`brain@brain-local`); uma pasta `~/.claude/skills/brain/` ali ficaria desligada, porque o plugin de catálogo com o mesmo nome ganha.

## Como refazer o pacote da skill de instalação
```bash
./empacotar.sh
```
Ele refaz `modelo/brain.zip`, monta `instalador/instalar-brain/assets/plugin-brain.zip` a partir de `lancado/brain` (sem o catálogo), copia o `brain.zip` para os `assets/` e refaz `instalador/instalar-brain.skill`, conferindo o conteúdo no fim. Depois copie `instalar-brain.skill`, `brain.zip` e `plugin-brain.zip` para `guia/public/assets/` e publique o guia, com o sim do dono.

## Pendente
- Sem teste: instalação do plugin pelo app de um aluno e no Windows.
