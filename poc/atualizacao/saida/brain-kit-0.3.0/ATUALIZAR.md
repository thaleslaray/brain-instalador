# Atualizar o seu cérebro

**Para você (humano):**
1. Baixe o kit novo no guia e descompacte numa pasta ao lado do seu cérebro. Nunca dentro dele.
2. Abra uma conversa NOVA, na aba Code, para a atualização não se misturar com outro assunto.
3. Diga: "leia `<pasta do kit>/ATUALIZAR.md` e faça o que está escrito".
4. Se o seu cérebro já te atende como está, não precisa atualizar.

---

<!-- Daqui para baixo são instruções para a IA. -->

## 1. Regras (valem o tempo todo)
- O cérebro do dono manda. O kit só sugere.
- Nunca apague nada. Nunca sobrescreva um arquivo que o dono editou.
- Nada acontece sem o sim do dono. Pare nos pontos marcados PARE e espere a resposta.
- Fale como gente. Na tela do dono, nunca use "hash", "diff", "merge", "manifesto" nem "commit". Diga "arquivo que você editou", "a versão nova ficou ao lado", "cópia de segurança".
- Mexa só dentro da pasta do cérebro e, se o passo 6 pedir, na pasta dos comandos. Não instale nada, não abra programa, não mude configuração da máquina.
- Chame a pasta deste kit de `KIT` (a pasta onde está este arquivo).

## 2. Achar o cérebro
1. A pasta atual, se tiver `AGENTS.md` e a pasta `_contexto/`.
2. Senão, o caminho que o `CLAUDE.md` global do dono indica para o cérebro.
3. Senão, `~/workspace/brain`.
Diga ao dono qual pasta achou. Se não achar nenhuma, pergunte e pare.

## 3. Ensaio e tabela única (PARE)
Rode: `bash "KIT/ferramentas/atualizar.sh" ensaio "<pasta do cérebro>"`. O ensaio não grava nada.
- Saída `REBAIXAR-RECUSADO`: diga em uma frase que o cérebro já está numa versão mais nova que este kit e termine.
- Saída `NADA-A-FAZER`: diga em uma frase que já está em dia e termine.
- Saída `RECUSADO` ou `RECUSADO-INSTALACAO-ANTIGA`: repita o motivo em linguagem simples (a segunda quer dizer: rode o `/instalar-brain` primeiro) e termine.
- Senão, mostre UMA tabela só, com cinco grupos: **vai ser trocado** (TROCAR), **é novo** (NOVO, SEMENTE-NOVA), **sai do kit e vai para o arquivo** (ARQUIVAR), **você editou e fica como está** (MANTER, DEIXAR, mais CONFLITO), **a versão nova fica ao lado** (CONFLITO, com o nome do arquivo ao lado). O que o dono apagou de propósito (APAGADO-PELO-DONO) não volta: cite em uma linha.
- Leia as notas em `KIT/notas/` das versões acima da instalada até a do kit, em ordem. Para cada mudança, rode o comando de "Te afeta se" e inclua na tabela só as que afetam, em palavras simples.
- Termine com a pergunta: "Posso aplicar?". PARE e espere o sim.

## 4. Aplicar
Com o sim:
1. Rode `bash "KIT/ferramentas/atualizar.sh" aplicar "<pasta do cérebro>"`. Diga onde ficou a cópia de segurança.
2. Para cada nota afetada, em ordem de versão, siga o "Como aplicar" e rode o "Como testar". Se um teste falhar, pare, explique e não rode o `fechar`.
3. Rode `bash "KIT/ferramentas/atualizar.sh" fechar "<pasta do cérebro>"`. Se ele disser `NOTA-PENDENTE` ou `FALTA-APLICAR`, resolva o que ele aponta e rode de novo.

## 5. Conflitos
Para cada arquivo com a versão nova ao lado (por exemplo `AGENTS.md` e `AGENTS.novo.md`):
1. Compare os dois e diga em uma frase o que a versão nova traz de diferente.
2. Ofereça juntar os dois textos. Mostre o antes e o depois e espere o sim.
3. Sem resposta ou com "não", deixe como está. O arquivo ao lado pode ficar.

## 6. Plugin (comandos)
Só se existir a pasta `~/.claude/skills/brain/` (no Windows, a mesma dentro da pasta do usuário). Se o dono instalou o plugin pelo catálogo (`brain@brain-local`), não mexa.
- No ensaio e no aplicar do passo 3 e 4, acrescente `--plugin ~/.claude/skills/brain`.
- Depois de atualizar o plugin, diga ao dono para fechar e abrir o Claude.

## 7. Fechar
1. Acrescente uma linha no diário do dia, em `_memoria/diario/AAAA-MM-DD-dono.md`, no formato `## HH:MM · claude · origem: dono`, dizendo de qual versão para qual. Data e hora vêm do relógio do computador. Se o arquivo do dia não existir, crie.
2. Faça o relato final em até 8 linhas: de qual versão para qual, o que mudou, o que ficou como estava, onde está a cópia de segurança, o que ficou pendente.

## 8. Sem bash
Se a máquina não tiver `bash` (alguns Windows), não improvise a atualização à mão. Diga ao dono que esta versão do atualizador precisa do Git para Windows e pare.
