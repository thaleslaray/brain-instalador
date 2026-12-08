---
name: instalar-brain
description: Monta a pasta do "cérebro" (brain) da pessoa no computador dela, a partir do modelo que vem dentro desta skill, e liga essa pasta às instruções globais do Claude Code. Use quando a pessoa digitar /instalar-brain ou pedir "instale o meu cérebro", "instalar o brain", "montar a pasta do cérebro". NÃO use para preencher o cérebro com os dados da pessoa: isso é o /comecar, que roda dentro da pasta brain.
---

# Instalar o brain

Você monta a pasta e liga ela às instruções globais do Claude. Nada além disso. A pessoa é leiga: fale simples, sem jargão.

## Regras, nesta ordem

1. **Destino padrão:** a pasta `workspace/brain` dentro da pasta de usuário (`~/workspace/brain`; no Windows, `C:\Users\<nome>\workspace\brain`). Só use outro destino se a pessoa disser outro caminho nesta conversa.

2. **Antes de tudo, olhe o destino.** Se a pasta já existe e tem qualquer coisa dentro: NÃO sobrescreva, não apague, não mova nada.
   - Se dentro dela existe `AGENTS.md`: diga que o cérebro já está instalado, não mexa na pasta e vá direto à regra 6 (ligar) e depois ao aviso final (regra 7).
   - Se não existe `AGENTS.md`: diga que já há uma pasta com esse nome que não é o cérebro e PARE, oferecendo duas saídas: a pessoa renomeia a pasta antiga, ou diz outro caminho (ex.: `~/workspace/brain-novo`).

3. **O zip** está em `assets/brain.zip`, dentro da pasta desta skill (o diretório-base que você recebe quando a skill carrega). Nunca procure o zip em Downloads nem baixe da internet. Se não achar o zip, diga isso e pare.

4. **Instalar.** Crie a pasta-mãe se faltar. Descompacte de modo que os arquivos fiquem direto no destino. O zip tem uma pasta `brain/` na raiz:
   - destino `~/workspace/brain`: descompacte em `~/workspace`;
   - destino com outro nome: descompacte numa pasta temporária, mova o conteúdo de `brain/` para o destino e remova a temporária. Nunca deixe `brain/brain`.
   
   Use `unzip -q`. Se `unzip` não existir, use `tar -xf`; por último, no Windows, `powershell -Command "Expand-Archive ..."`. No Mac e Linux, rode `chmod +x` nos `.sh` dentro de `.claude/`.

5. **Conferir, sem pular.** Devem existir no destino: `AGENTS.md`, `CLAUDE.md`, `INDICE.md`, `_contexto/eu.md`, `_memoria/decisoes.md`, `.claude/settings.json`, `.claude/skills/comecar/SKILL.md`. Se faltar algum, diga qual e não diga que deu certo.

6. **Ligar o cérebro ao Claude.** Abra as instruções globais do Claude Code: `~/.claude/CLAUDE.md` (no Windows, `C:\Users\<nome>\.claude\CLAUDE.md`). Se o arquivo não existir, crie. Se já existir, não apague nem mude nada do que está lá.
   - Se o arquivo já manda ler o `AGENTS.md` do destino: não mexa, e diga que já estava ligado.
   - Se não: antes de editar, avise em uma linha que o Claude vai pedir permissão para editar esse arquivo e que é para aprovar. Depois acrescente no fim esta seção, com o texto exatamente assim (troque o caminho só se o destino for outro):

   ```
   ## Brain
   O cérebro do meu negócio fica em `~/workspace/brain/`. Antes de escrever qualquer coisa em meu nome, e sempre que precisar saber algo sobre mim, a minha empresa ou o que eu decidi, leia `~/workspace/brain/AGENTS.md`. Quando eu pedir para guardar ou anotar algo, grave no cérebro.
   ```

   - Confira lendo o arquivo de novo. Se a edição foi negada ou falhou, NÃO diga que ligou: diga que esse passo ficou faltando e que o guia da aula tem um prompt para fazer isso depois (bloco 4, Passo 1).

7. **Aviso final**, curto, em linguagem simples:
   - o caminho completo onde ficou;
   - se o cérebro ficou ligado às instruções do Claude (ligou agora, já estava ligado, ou ficou faltando), e em uma frase o que isso muda: o Claude passa a consultar o cérebro em qualquer pasta;
   - em 3 ou 4 linhas, o que há dentro (contexto, memória, conhecimento, comandos), sem listar todos os arquivos;
   - o próximo passo, com estas palavras: "Agora abra uma sessão NOVA na aba Code, escolha Local e a pasta workspace/brain. Nela, digite /comecar."
   - em uma frase, o porquê: os comandos e as regras do cérebro só carregam numa sessão aberta dentro dessa pasta.

8. **Limites:** não comece a entrevista nesta conversa; no `CLAUDE.md` global, só acrescente a seção da regra 6, sem tocar no resto; fora isso, não crie nem altere nada fora do destino; não preencha nenhum arquivo do cérebro.
