# Medieval Survival RPG

RPG medieval 2D top-down para Android, em orientação horizontal (landscape), desenvolvido em Godot 4.

## Tela inicial
- Menu inicial com Novo Jogo, Continuar, Configurações, Créditos e Sair.
- Preferências de áudio e tela salvas em `user://settings.cfg`.
- Cena inicial: `scenes/TitleScreen.tscn`.

## Protagonista e mundo
- Hyato Corvü, 18 anos, começa com 50 moedas e 100 pontos de vida.
- Relógio de 00 a 23; dormir avança para 06:00 do dia seguinte.
- Mundo top-down com 200 marcadores de casas e 80 moradores comuns.
- Princesa Abbe permanece como personagem única.
- Elenco especial em `data/expanded_npc_roster.json`: Marta (mendiga), Lina (camponesa), Helga (ferreira), Morwen (bruxa), Edric (guarda), Lady Isolde (nobre) e Princesa Abbe (personagem única já existente).
- Helga vende uma faca por 77 moedas.
- Morwen tem encontro planejado às 04:00 e pode petrificar Hyato por 20 segundos; integração ainda pendente.

## Sistemas já presentes no protótipo
- Interações por proximidade: conversar, beijar, iniciar namoro, agredir e visitar a Girlfriend.
- Uma única Girlfriend oficial, término por traição, aparição visual da ex e espera de 4 dias.
- Primeiro golpe gera aviso; segundo golpe contra a mesma pessoa chama guardas e inicia julgamento.
- Tribunal com 70% de absolvição e 30% de condenação.
- Economia de maçãs, fome, sede, boatos, empréstimos, aliança, ciúmes, conquistas e dano.
- Conversas com quatro opções de resposta e banco de falas roteirizadas, sem geração por IA.
- Mapa pelo menu de três pontos e ciclo visual de dia/noite.

## Mecânicas especificadas, ainda pendentes de integração
- Ação contextual **Assassinar** à noite se Hyato tiver uma faca e o alvo estiver vagando.
- Uma ação elimina o NPC; mortes ficam salvas por ID e o NPC não reaparece.
- Mortes geram rumores no dia seguinte; Edric pode abordar Hyato e investigar respostas suspeitas.
- Eliminar um alvo impede o desmaio noturno apenas naquela noite.
- Quadro de avisos, feira semanal, patrulhas reativas, tarefas de Lina e reputação local.
- Regras completas em `docs/ELENCO_E_EVENTOS_NOTURNOS.md`.

## Salvamento
Save local em `user://medieval_survival_save.json`, com gravação automática e manual. A persistência de mortes e investigação noturna ainda precisa ser integrada.

## Diálogos
Meta de 5.000 falas roteirizadas. O banco atual tem 2.000 falas; completar e revisar as 3.000 restantes continua pendente. Nenhuma fala é gerada por IA durante o jogo.

## Executar
Abra no Godot 4.3 ou superior e execute `scenes/TitleScreen.tscn`.

## Limitações e próximos passos
A arte de personagens/cenário ainda usa formas temporárias. Ainda faltam integração dos novos NPCs, sistema noturno funcional, spritesheets anime 2D, interiores, pathfinding, diálogos restantes, áudio e testes em Android.


## Integração de sistemas especiais (28/11/2026)
- Os seis NPCs especiais novos são instanciados no mundo, com horários de presença; a Princesa Abbe continua sendo instância única do sistema original.
- Helga oferece faca por 77 moedas; o item fica no inventário e não é consumido ao usar a ação noturna.
- Lina vende duas maçãs por 8 moedas; Marta aceita doações de 5 moedas e registra generosidade.
- A ação Assassinar aparece à noite quando Hyato tem faca e está próximo de um morador comum elegível. Mortes são persistidas por ID e moradores mortos não reaparecem após recarregar.
- Morwen aparece às 04:00 e petrifica Hyato por 20 segundos reais quando ele se aproxima. Edric abre uma abordagem com quatro respostas e suspeita variável.
- Rumores de desaparecimento são emitidos na virada do dia; o jogo não revela automaticamente a identidade do responsável.
- Estes sistemas foram gravados no repositório, mas ainda precisam ser executados no Godot para validação de runtime, colisões e balanceamento.
