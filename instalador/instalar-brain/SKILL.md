---
name: instalar-brain
description: Monta a pasta do "cérebro" (brain) da pessoa no computador dela, instala os comandos do cérebro (o plugin brain, com /brain:comecar, /brain:atualizar e os outros) e liga o cérebro às instruções globais do Claude Code. Serve também para atualizar quem já tinha o cérebro instalado. Use quando a pessoa digitar /instalar-brain ou pedir "instale o meu cérebro", "instalar o brain", "montar a pasta do cérebro", "atualizar os comandos do cérebro". NÃO use para preencher o cérebro com os dados da pessoa: isso é o /brain:comecar.
---

# Instalar o brain

Você faz três coisas, nesta ordem: monta a pasta do cérebro, instala os comandos dele e liga o cérebro às instruções globais do Claude. Se a pessoa já tinha o cérebro, você não refaz a pasta: só instala os comandos e ajusta o que mudou. Nada além disso. A pessoa é leiga: fale simples, sem jargão.

Nomes usados abaixo:
- **destino**: a pasta do cérebro (regra 1).
- **pasta de skills do Claude**: `~/.claude/skills/` (no Windows, `C:\Users\<nome>\.claude\skills\`).
- **os seis comandos**: atualizar, comecar, faxina, guardar, importar, mapear.

## Regras, nesta ordem

1. **Destino padrão:** a pasta `workspace/brain` dentro da pasta de usuário (`~/workspace/brain`; no Windows, `C:\Users\<nome>\workspace\brain`). Só use outro destino se a pessoa disser outro caminho nesta conversa.

2. **Antes de tudo, olhe o destino.** São três casos:
   - **Não existe, ou está vazio:** instalação nova. Siga as regras 3, 4 e 5.
   - **Existe e tem `AGENTS.md`:** o cérebro já está instalado. Diga isso. NÃO sobrescreva, não apague e não mova nada dele; a única exceção é a regra 7. Pule as regras 4 e 5 e vá para a 6.
   - **Existe, tem coisa dentro e não tem `AGENTS.md`:** diga que já há uma pasta com esse nome que não é o cérebro e PARE, oferecendo duas saídas: a pessoa renomeia a pasta antiga, ou diz outro caminho (ex.: `~/workspace/brain-novo`).

3. **Os dois zips** estão em `assets/`, dentro da pasta desta skill (o diretório-base que você recebe quando a skill carrega): `brain.zip` é a pasta do cérebro e `plugin-brain.zip` são os comandos. Nunca procure os zips em Downloads nem baixe da internet. Se não achar um deles, diga qual e pare.

4. **Instalar a pasta do cérebro.** Crie a pasta-mãe se faltar. Descompacte o `brain.zip` de modo que os arquivos fiquem direto no destino. O zip tem uma pasta `brain/` na raiz:
   - destino `~/workspace/brain`: descompacte em `~/workspace`;
   - destino com outro nome: descompacte numa pasta temporária, mova o conteúdo de `brain/` para o destino e remova a temporária. Nunca deixe `brain/brain`.

   Use `unzip -q`. Se `unzip` não existir, use `tar -xf`; por último, no Windows, `powershell -Command "Expand-Archive ..."`. No Mac e Linux, rode `chmod +x` nos `.sh` dentro de `.claude/`.

5. **Conferir a pasta, sem pular.** Devem existir no destino: `AGENTS.md`, `CLAUDE.md`, `INDICE.md`, `_contexto/eu.md`, `_memoria/decisoes.md`, `.claude/settings.json`, `.claude/hooks/despedida.sh`. Se faltar algum, diga qual e não diga que deu certo.

6. **Instalar os comandos (o plugin `brain`).** Vale para instalação nova e para quem já tinha o cérebro. O lugar é fixo: a pasta `brain` dentro da pasta de skills do Claude (`~/.claude/skills/brain/`). O Claude carrega sozinho, em toda conversa nova, o que estiver ali: não existe comando de instalação para rodar.
   - Antes de gravar, avise em uma linha que o Claude vai pedir permissão para gravar na pasta de skills dele, e que é para aprovar.
   - O `plugin-brain.zip` tem uma pasta `brain/` na raiz, com `.claude-plugin/plugin.json` e `skills/` dentro. Descompacte numa pasta temporária e leia o campo `version` do `plugin.json` que veio no zip.
   - Se `~/.claude/skills/brain/` **não existe**: crie `~/.claude/skills/` se faltar e copie a pasta `brain` da temporária para lá.
   - Se **existe e tem** `.claude-plugin/plugin.json`: leia o `version` dele e compare com o do zip número por número, da esquerda para a direita (maior.menor.correção), nunca como texto. Exemplo: `0.10.0` é maior que `0.9.0` e que `0.2.0`. São três casos e um aviso:
     - **Igual:** não mexa e diga que os comandos já estavam instalados.
     - **A instalada é menor que a do zip:** é uma atualização. Copie os arquivos da temporária por cima dos antigos, nos mesmos caminhos. Não renomeie nem deixe cópia da pasta antiga dentro de `~/.claude/skills/`, porque o Claude carregaria as duas.
     - **A instalada é maior que a do zip:** não mexa em nenhum arquivo da pasta. Diga à pessoa, em uma frase simples, que os comandos dela já estão numa versão mais nova que a deste instalador e que ficaram como estavam. Não é falha.
     - Se não der para ler o `version` do plugin instalado (campo faltando ou ilegível): trate como instalação antiga danificada, copie por cima como na atualização e diga isso.
   - Se **existe e não tem** `.claude-plugin/plugin.json`: é outra coisa com o mesmo nome. Não mexa, diga isso e trate os comandos como "ficou faltando".
   - Remova a pasta temporária. No Mac e Linux, rode `chmod +x` nos `.sh` dentro de `~/.claude/skills/brain/`.
   - Confira, sem pular. Devem existir em `~/.claude/skills/brain/`: `.claude-plugin/plugin.json`, `skills/mapear/coletar.sh` e um `SKILL.md` em cada uma de `skills/atualizar/`, `skills/comecar/`, `skills/faxina/`, `skills/guardar/`, `skills/importar/`, `skills/mapear/`. Se faltar algum, diga qual e não diga que deu certo.
   - Nunca ponha os comandos dentro do destino (a pasta do cérebro) e nunca rode `claude plugin install`: não é preciso.
   - **Conferência extra, só se der.** Se a variável de ambiente `CLAUDE_CODE_EXECPATH` existir, rode `"$CLAUDE_CODE_EXECPATH" plugin list` (no PowerShell, `& $env:CLAUDE_CODE_EXECPATH plugin list`) e procure a linha `brain@skills-dir`:
     - aparece como carregado (`loaded`): está certo;
     - a variável não existe, ou o comando dá erro: pule esta conferência. Isso não é falha: não diga nada sobre ela à pessoa, nem no aviso final;
     - o comando roda e `brain@skills-dir` não aparece: o app pode estar desatualizado. Diga para atualizar o app (no Mac, menu Claude, "Check for Updates"; no Windows, menu Help, "Check for Updates") e abrir uma conversa nova;
     - aparece como não carregado porque já existe outro plugin chamado `brain` instalado: diga que os comandos já vêm desse outro e que está tudo certo.

7. **Migração: cérebro instalado antes de os comandos virarem plugin.** Só se aplica quando o destino já existia (segundo caso da regra 2) e dentro dele existe `.claude/skills/` com pelo menos uma das pastas dos seis comandos. Faça só depois de a regra 6 ter sido conferida com sucesso; se a 6 ficou faltando, não migre (a pessoa ficaria sem comandos) e diga isso.
   1. Crie `<destino>/_memoria/arquivo/skills-internas-AAAA-MM-DD/`, com a data de hoje tirada do relógio do computador.
   2. Copie para a subpasta `antes/` dela os arquivos que o passo 4 vai editar, os que existirem: `AGENTS.md`, `README.md` e `.claude/hooks/despedida.sh`.
   3. MOVA (não copie, não apague) para a pasta do passo 1 as pastas dos seis comandos que existirem em `<destino>/.claude/skills/`. Só essas seis: qualquer outra skill que a pessoa tenha criado ali fica onde está.
   4. Em `<destino>/AGENTS.md`, `<destino>/README.md` e `<destino>/.claude/hooks/despedida.sh` (os que existirem), troque o nome dos comandos: `/atualizar` vira `/brain:atualizar`, `/comecar` vira `/brain:comecar`, `/faxina` vira `/brain:faxina`, `/guardar` vira `/brain:guardar`, `/importar` vira `/brain:importar`, `/mapear` vira `/brain:mapear`. Troque só quando é o comando: não troque pedaço de caminho (como `skills/mapear/`) nem o que já está com `/brain:`. Não mude mais nada nesses arquivos. No Mac e Linux, use exatamente este comando em cada arquivo:

      ```
      perl -pi -e 's{(?<![\w/:.-])/(atualizar|comecar|faxina|guardar|importar|mapear)\b}{/brain:$1}g' ARQUIVO
      ```

      No Windows sem `perl`, faça as mesmas trocas com a ferramenta de edição.
   5. Não toque em nenhum outro arquivo do destino. Em especial: nada em `_contexto/`, `_memoria/` (fora a pasta nova dentro de `arquivo/`), `conhecimento/`, `fontes/`, `projetos/`, `areas/`, `pessoas/`, `equipe/`, `modelos/`, nem `INDICE.md`, `CLAUDE.md`, `contrato-robo.md` e `.claude/settings.json`. Os comentários no topo desses arquivos podem continuar dizendo `/atualizar`: não tem problema.
   6. Confira: as pastas movidas estão na pasta do passo 1; não sobrou nenhuma das seis em `<destino>/.claude/skills/`; nos três arquivos editados não sobrou comando com o nome antigo; `despedida.sh` continua executável. Se algo falhou, diga o quê.

8. **Ligar o cérebro ao Claude.** Abra as instruções globais do Claude Code: `~/.claude/CLAUDE.md` (no Windows, `C:\Users\<nome>\.claude\CLAUDE.md`). Se o arquivo não existir, crie. Se já existir, não apague nem mude nada do que está lá.
   - Se o arquivo já manda ler o `AGENTS.md` do destino: não mexa, e diga que já estava ligado.
   - Se não: antes de editar, avise em uma linha que o Claude vai pedir permissão para editar esse arquivo e que é para aprovar. Depois acrescente no fim esta seção, com o texto exatamente assim (troque o caminho só se o destino for outro):

   ```
   ## Brain
   O cérebro do meu negócio fica em `~/workspace/brain/`. Antes de escrever qualquer coisa em meu nome, e sempre que precisar saber algo sobre mim, a minha empresa ou o que eu decidi, leia `~/workspace/brain/AGENTS.md`. Quando eu pedir para guardar ou anotar algo, grave no cérebro.
   ```

   - Confira lendo o arquivo de novo. Se a edição foi negada ou falhou, NÃO diga que ligou: diga que esse passo ficou faltando e que o guia da aula tem um prompt para fazer isso depois (bloco 4, Passo 1).

9. **Aviso final**, curto, em linguagem simples:
   - o caminho completo onde o cérebro está;
   - os comandos: instalados agora, atualizados (de qual versão para qual), já estavam instalados, já estavam numa versão mais nova e ficaram como estavam (diga as duas versões), ou ficou faltando. Em uma frase: eles valem em qualquer pasta e começam com `/brain:`;
   - se o cérebro ficou ligado às instruções do Claude (ligou agora, já estava ligado, ou ficou faltando), e em uma frase o que isso muda: o Claude passa a consultar o cérebro em qualquer pasta;
   - **se foi instalação nova:** em 3 ou 4 linhas, o que há dentro (contexto, memória, conhecimento), sem listar todos os arquivos. Depois o próximo passo, com estas palavras: "Agora abra uma sessão NOVA na aba Code, escolha Local e a pasta workspace/brain. Nela, digite /brain:comecar." E em uma frase o porquê: os comandos só aparecem em conversa aberta depois da instalação, e é na pasta do cérebro que o Claude já abre com as regras dele carregadas;
   - **se a pessoa já tinha o cérebro:** diga que nada do que ela preencheu foi alterado. Se houve migração (regra 7), diga em duas linhas que os comandos antigos saíram de dentro do cérebro e foram guardados em `_memoria/arquivo/` (dê o nome da pasta) e que os nomes mudaram: `/atualizar` agora é `/brain:atualizar`, e o mesmo para os outros cinco. Depois o próximo passo, com estas palavras: "Agora abra uma conversa NOVA na aba Code e digite /brain para ver os seis comandos."

10. **Limites:** não comece a entrevista nesta conversa. Fora do destino, você só mexe em duas coisas: a seção da regra 8 no `CLAUDE.md` global, sem tocar no resto do arquivo, e a pasta `brain` dentro da pasta de skills do Claude. Dentro de um cérebro que já existia, só o que a regra 7 manda. Não preencha nenhum arquivo do cérebro.
