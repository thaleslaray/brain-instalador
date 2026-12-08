# Brain (produto)

O brain que o Thales usa e que vai para os alunos. Aqui se desenvolve; o uso do dia a dia é em `~/workspace/brain/`.

## O que tem em cada pasta
| Pasta | O que é | Quem lê |
|---|---|---|
| `plugin/` | O plugin `brain` em desenvolvimento: as seis skills (`brain:atualizar`, `brain:comecar`, `brain:faxina`, `brain:guardar`, `brain:importar`, `brain:mapear`). | ninguém além de quem desenvolve |
| `lancado/brain/` | A cópia lançada do plugin. Só muda pelo `./lancar.sh`. Nunca edite à mão. | o Claude do dono (plugin instalado) |
| `modelo/` | A pasta de cérebro vazia que o aluno recebe (`brain/`) e o `brain.zip` dela. | a skill de instalação |
| `instalador/` | A skill `instalar-brain` (fonte em `instalar-brain/`, pacote em `instalar-brain.skill`). | o aluno, pelo guia |

## Regras
1. Conversa sobre melhorar o brain acontece em sessão aberta NESTA pasta, não em `~/workspace/brain/`.
2. Teste roda em cópia (`~/simulacoes-brain/` ou pasta temporária), nunca no cérebro de verdade.
3. O cérebro do dono só recebe mudança no plugin pelo `./lancar.sh`, com o sim dele.
4. O guia das aulas fica em `~/Projetos/imersao/implementacaoguiada/guia/`. Ele serve cópias de `modelo/brain.zip` e de `instalador/instalar-brain.skill` em `guia/public/assets/`.

## Como lançar o plugin
1. Mexa em `plugin/`, suba a versão em `plugin/.claude-plugin/plugin.json` e faça o commit.
2. Rode `./lancar.sh`.
3. Feche e abra o Claude.

## Como refazer o pacote da skill de instalação
```bash
cd instalador && zip -rq instalar-brain-novo.skill instalar-brain -x '*.DS_Store' && mv instalar-brain-novo.skill instalar-brain.skill
```
Depois copie o pacote para `guia/public/assets/instalar-brain.skill` e publique o guia.

## Pendente
- O modelo (`modelo/brain/`) ainda traz as seis skills dentro de `.claude/skills/` e o `mapear` com o defeito que devolve zero mensagens. O plugin já tem a correção.
- A skill de instalação ainda não instala o plugin.
- Sem teste: instalação do plugin pelo app de um aluno e no Windows.
