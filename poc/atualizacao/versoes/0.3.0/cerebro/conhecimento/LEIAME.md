# Conhecimento

**Entra:** o que o dono aprende: cursos, livros, artigos, pesquisas, concorrentes, ferramentas.
**Não entra:** decisão, regra, fato da empresa ou o que fazer agora (isso é operação: `_contexto/` e `_memoria/`).

Aqui a IA escreve e mantém sozinha, a partir das fontes em `fontes/`. O dono lê.
- `indice.md`: a porta de entrada. Toda página nova entra nele com uma linha.
- `log.md`: o que entrou e quando, uma linha por ação: `## [AAAA-MM-DD] guardar | <título>`.
- `resumos/`: uma página por fonte (o que AQUELA fonte diz). Molde: `modelos/resumo.md`.
- `conceitos/`: uma página por assunto, juntando várias fontes. Molde: `modelos/conceito.md`.
- `respostas/`: boas respostas pedidas pelo dono, guardadas com as fontes que usaram.

Regras daqui:
- O resumo sai sempre da fonte original, nunca de outro resumo.
- Toda afirmação de um conceito aponta para o resumo e a fonte de onde veio. Sem apontador = "(não verificada)".
- Fonte nova que discorda vai para "Em disputa" do conceito, com as duas versões. Nunca apague a antiga em silêncio.
- Na dúvida se um assunto merece página própria, não crie: espere ele aparecer em 3 fontes.
