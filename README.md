# Medieval Survival RPG

RPG medieval 2D top-down para Android, em orientação horizontal (landscape), desenvolvido em Godot 4.

## Tela inicial
- Menu inicial com fundo pixel-art medieval próprio, título, Novo Jogo, Continuar (quando existe save), Configurações, Créditos e Sair.
- Configurações com volume geral, música, efeitos sonoros e tela cheia; preferências gravadas em `user://settings.cfg`.
- O jogo inicia pela cena `scenes/TitleScreen.tscn`.

## Protagonista e mundo
- Hyato Corvü, 18 anos (idade fixa), começa com 50 moedas e 100 pontos de vida.
- Relógio de 00 a 23; dormir avança para 06:00 do dia seguinte.
- Mundo top-down gerado por código com 200 marcadores de casas distribuídas em bairros.
- 80 moradores comuns com IDs próprios, além da Princesa Abbe como personagem única.
- Catálogo expandido em `data/expanded_npc_roster.json`: mendiga, camponesa, mercador fixo, ferreira, cavaleira, bruxa, guarda, nobre, lenhador, agricultor, escrivã e tratador de cavalos.
- A bruxa Morwen tem encontro planejado às 04:00 e petrificação de 20 segundos; o sistema noturno e sua integração ainda estão pendentes.

## Sistemas já presentes no protótipo
- Interações por proximidade: conversar, beijar, iniciar namoro, agredir e visitar a Girlfriend.
- Uma única Girlfriend oficial, término por traição, aparição visual da ex e espera de 4 dias.
- Primeiro golpe gera aviso; segundo golpe contra a mesma pessoa chama guardas e inicia julgamento.
- Tribunal com 70% de absolvição e 30% de condenação.
- Economia de maçãs, fome, sede, boatos, empréstimos, aliança, ciúmes, conquistas e dano.
- Conversas com quatro opções de resposta e banco de falas roteirizadas, sem geração por IA.
- Mapa acessível pelo menu de três pontos e ciclo visual de dia/noite.

## Novas mecânicas especificadas
- Ação contextual **Assassinar** à noite se Hyato tiver uma faca e o alvo estiver vagando.
- Uma ação elimina o NPC; mortes ficam salvas por ID e o NPC não reaparece.
- Mortes noturnas geram rumores e conversas no dia seguinte, sem suspeita automática contra Hyato.
- Guarda Edric pode abordar Hyato; respostas suspeitas aumentam um medidor oculto de investigação.
- Eliminar um alvo concede proteção contra o desmaio noturno apenas naquela noite.
- Quadro de avisos, feira semanal, patrulhas reativas, tarefas de coleta e reputação local foram adicionados ao planejamento.
- Regras completas em `docs/ELENCO_E_EVENTOS_NOTURNOS.md`.

## Salvamento
Save local em `user://medieval_survival_save.json`, com gravação automática e manual. O save atual já persiste moedas, vida, relacionamentos, dia/hora, inventário básico, posição do jogador, snapshots de NPCs e progresso de conversas. Persistência das mortes e investigação noturna ainda precisa ser integrada.

## Diálogos
Meta de 5.000 falas roteirizadas. O banco atual tem 2.000 falas; completar e revisar as 3.000 restantes continua pendente. Nenhuma fala é gerada por IA durante o jogo.

## Executar
Abra no Godot 4.3 ou superior e execute `scenes/TitleScreen.tscn`.

## Limitações e próximos passos
A arte de personagens/cenário ainda usa formas temporárias. Ainda faltam integração dos novos spawns e rotinas, sistema noturno funcional, spritesheets anime 2D, interiores, pathfinding, 5.000 falas completas, áudio e testes em Android.
