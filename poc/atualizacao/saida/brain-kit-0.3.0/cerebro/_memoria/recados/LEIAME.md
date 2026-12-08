# Recados

**Entra:** o que o robô ou uma rotina quer que o dono veja ou decida.
**Não entra:** o que o dono pediu na conversa (isso é resposta, não recado).

Um arquivo por assunto: `AAAA-MM-DD-<origem>-<assunto>.md`, começando com:
```
de: <origem>
quando: AAAA-MM-DD HH:MM
precisa de ação: sim | não
```
O dono lê, decide e leva o que vale para o lugar certo. Recado tratado: o que foi decidido vai para o diário, e o arquivo é MOVIDO para `_memoria/arquivo/recados/` (nunca apagado).
