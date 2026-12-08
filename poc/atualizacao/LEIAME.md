# Prova de conceito: atualizar o cérebro sem perder o que o aluno escreveu

Mostra, com uma versão 0.3.0 de mentira, como levar um cérebro de 0.2.0 para a versão seguinte. Fundamento: `~/pesquisas/pesquisa-atualizacao-kit-sem-perder-dados-2026-12-08.md` (regra dos três estados: o que foi entregue, o que está no disco, o que vem no kit novo).

## O que tem aqui
| Arquivo | O que é |
|---|---|
| `sistema.txt` | Lista dos arquivos que o kit é dono. Todo o resto do modelo é semente (do aluno). |
| `gerar-manifesto.sh` | Imprime `<sha256>  <versão>  <classe>  <caminho>` de uma pasta. A impressão digital vem do `atualizar.sh`, a mesma função que confere. |
| `gerar-manifestos.sh` | Gera `manifestos/`: `2026-12-07` (zip antigo), `0.2.0-migrado`, `0.2.0` e `0.3.0`. |
| `criar-versao-0.3.0.sh` | Cria `versoes/0.3.0/` (cérebro e plugin) a partir de `modelo/brain` e `lancado/brain`. |
| `montar-kit.sh <versão>` | Monta `saida/brain-kit-<versão>/` e `.zip`. |
| `kit/` | Fontes que entram no kit: `ATUALIZAR.md` (roteiro da IA), `notas/0.3.0.md`, `renomeados.txt`, `ferramentas/atualizar.sh`. |
| `testar.sh` | Testa o `atualizar.sh` em casas falsas, sem IA. |
| `testar-ia.sh` | Testa o roteiro `ATUALIZAR.md` com a IA de verdade (`claude -p`, Sonnet), em duas casas, numa conversa de duas vezes: o pedido e o sim. Confere por fora. |

O kit montado tem: `ATUALIZAR.md`, `VERSAO`, `manifesto.txt`, `conhecidos.txt`, `renomeados.txt`, `notas/`, `ferramentas/atualizar.sh`, `cerebro/` e `plugin/brain/`.

## Como rodar
```bash
cd ~/Projetos/brain/poc/atualizacao
/bin/bash criar-versao-0.3.0.sh      # só se quiser refazer a versão de mentira
/bin/bash gerar-manifestos.sh        # refaz os manifestos
/bin/bash montar-kit.sh 0.3.0        # monta saida/brain-kit-0.3.0 e o zip
/bin/bash testar.sh                  # cria as casas em ~/simulacoes-brain/poc-atualizacao-2026-12-08/casas (ou casas-2...)
```
Com IA (gasta créditos, uns 5 minutos por casa):
```bash
/bin/bash testar-ia.sh montar                       # cria ~/simulacoes-brain/poc-atualizacao-2026-12-08/ia (ou ia-2...) e imprime a pasta
/bin/bash testar-ia.sh rodar <pasta> intacta
/bin/bash testar-ia.sh rodar <pasta> editada
```

O `testar.sh` usa o zip que está em `saida/`. Depois de mexer no `atualizar.sh`, rode o `montar-kit.sh` antes. Nenhum script apaga nada: o que sai vai para pastas `_descartado/`.

Uso direto do atualizador: `bash atualizar.sh ensaio|aplicar|fechar <pasta-do-cérebro> [--plugin <pasta-do-plugin>]`. Códigos de saída: 0 ok, 1 erro, 2 recusado, 3 rebaixar recusado, 4 `fechar` com nota pendente, 5 `fechar` antes de aplicar.

## Pontos de atenção que a prova de conceito mostrou
- Sem `.brain/instalado.txt` (instalações de hoje), "o kit não mudou este arquivo" só se prova quando o kit é igual a todas as versões anteriores. Por isso `contrato-robo.md` editado dá `CONFLITO` e não `MANTER`: o de 07/12 tem `/atualizar` e o da 0.2.0 tem `/brain:atualizar`. É a escolha conservadora. A partir do primeiro `fechar` a base passa a ser exata.
- A migração de 08/12 trocou os nomes dos comandos só em `AGENTS.md`, `README.md` e `despedida.sh`. Ficaram com os nomes antigos `contrato-robo.md`, `_contexto/marca/LEIAME.md` e `fontes/LEIAME.md`, e o `README.md` migrado não tem duas linhas que o modelo 0.2.0 tem. A 0.3.0 troca os quatro.
- O `CLAUDE.md` da 0.3.0 também mudou (importava `_memoria/erros.md`). Sem isso o import quebraria depois da nota de renomear.
- O `contrato-robo.md` da 0.3.0 ainda cita `erros.md` no texto, porque o roteiro pedia que ele não mudasse.
- Plugin: o atualizador copia os arquivos do kit por cima. Arquivo que saiu do plugin fica na pasta instalada (por exemplo `marketplace.json` de uma cópia feita de `lancado/brain`).

## O que o teste com a IA mostrou (08/12/2026)
Duas casas, cada uma com uma conversa de duas vezes. Resultado: intacta 17 conferências certas, editada 19, nenhuma falha.
- Na primeira vez a IA rodou só o ensaio, mostrou a tabela e parou em "Posso aplicar?". Nada foi gravado (conferido pela impressão digital da pasta inteira).
- Com o sim, aplicou, seguiu a nota de renomear e fechou. Os dados da aluna ficaram idênticos, a cópia de segurança é igual ao cérebro de antes e nenhum arquivo sumiu.
- Na tela não apareceu "hash", "diff", "merge", "manifesto" nem "commit".
- **Furo de desenho que apareceu na casa editada:** quando o `CLAUDE.md` e o `AGENTS.md` da dona viram conflito, eles continuam apontando para `_memoria/erros.md`, que a nota já renomeou. O `fechar` grava a versão 0.3.0 mesmo assim. A IA avisou e perguntou se podia trocar a linha, mas até a dona responder as lições não carregam sozinhas. Antes de virar produto: ou a troca dessa linha entra no mesmo sim do "Posso aplicar?", ou o `fechar` recusa enquanto um arquivo carregado aponta para um caminho que não existe.

## O que a prova de conceito NÃO cobre
- Windows sem `bash`: o roteiro manda parar e pedir o Git para Windows. Não foi testado em Windows.
- Juntar texto automaticamente: em conflito, o arquivo do aluno fica e a versão nova vai ao lado. Quem junta é a IA, com o sim do dono, e essa parte não tem teste automático.
- `.claude/settings.json` linha a linha: se o aluno editou, vira conflito do arquivo inteiro.
- Download do kit pela internet: o kit é um zip entregue à mão.
- A IA no aplicativo, com um aluno de verdade: o teste com IA foi sem tela (`claude -p`), só com Sonnet, sem o plugin instalado e sem a etapa de juntar textos em conflito.
- Atualizar por vários saltos (0.2.0 para 0.5.0) e notas em sequência: há uma nota só.
- Cérebro com vários perfis ou em pasta sincronizada (iCloud, OneDrive).
