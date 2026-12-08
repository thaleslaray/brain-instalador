# Brain: o cérebro do dono e da empresa

Uma pasta de textos que a IA (Claude Code e rotinas automáticas) lê antes de trabalhar,
para saber quem você é, o que a empresa faz, o que está acontecendo, o que já foi decidido e o que você já estudou.

Segundo cérebro ou company OS? Aqui são duas partes do mesmo cérebro:
- **Operação**: quem você é, a empresa, o agora, decisões, erros, o dia a dia. A IA propõe; você confirma.
- **Conhecimento**: o que você aprende (cursos, livros, pesquisas). A IA escreve e mantém sozinha, a partir das fontes.

## Como está organizado
| Pasta | O que guarda | Quem escreve |
|---|---|---|
| `AGENTS.md` | o mapa e as regras (a IA lê sempre) | você |
| `INDICE.md` | o que existe hoje: áreas, projetos, conceitos e o contexto fora do brain (a IA lê sempre) | o `/brain:atualizar` |
| `_contexto/` | o que vale hoje: eu, empresa, agora, nunca-sem-mim | a IA, com o seu sim |
| `_contexto/marca/` | a marca: voz, público, regras (o que nunca dizer) e design | o `/brain:comecar`; depois a IA, com o seu sim |
| `_memoria/` | o histórico: diário, recados, decisões, erros (só cresce) | a IA; decisões e erros com o seu sim |
| `areas/` | o que não tem fim (marketing, atendimento...) | a IA avisa; o "vale hoje" com o seu sim |
| `projetos/` | o que tem fim (lançamento, curso novo...) | idem |
| `conhecimento/` | o que você aprende: resumos, conceitos, respostas | a IA sozinha |
| `fontes/` | os originais, nunca editados | quem guarda |
| `modelos/` | fichas em branco para copiar | você |
| `pessoas/` | como você fala com cada pessoa frequente (só estilo, nada de telefone ou segredo) | a IA, com a seção "Correções do dono" sua |
| `equipe/` | a parte que um dia vai para o time | você |
| `contrato-robo.md` | o que quem roda sozinho pode fazer | você |

## Os 6 comandos
Eles vêm do plugin `brain` e valem em qualquer pasta, não só nesta.

- `/brain:comecar`: na primeira vez. Uma entrevista que preenche quem você é, a empresa, a marca e o agora.
- `/brain:atualizar`: no fim da conversa. Mostra o que vale guardar e onde, e espera o seu sim.
- `/brain:guardar`: quando chega uma aula, um PDF, um artigo. Guarda o original e atualiza o conhecimento.
- `/brain:faxina`: uma vez por mês. Só relata o que está velho, repetido, contraditório ou esquecido.
- `/brain:mapear`: uma vez por semana (só no Mac). Lê as suas sessões do Claude e mostra o que aconteceu e ainda não está no brain.
- `/brain:importar`: quando quiser trazer contexto de outro lugar. Lê uma pasta antiga, pergunta o que ainda vale e grava a síntese em etapas.

## Como ele cresce (um passo de cada vez)
1. Esqueleto vazio
2. Quem é você: `eu.md`
3. A empresa: `empresa.md`
4. O agora, as decisões e os erros
5. O dia a dia: diário e `/brain:atualizar`
6. Áreas e projetos
7. Conhecimento: `/brain:guardar` a primeira fonte
8. Rotinas automáticas escrevendo no diário
9. A faxina do mês
10. Abrir a parte da equipe
