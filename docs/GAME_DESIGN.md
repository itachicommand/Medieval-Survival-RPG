# Medieval Survival RPG — Documento de Design

## Direção
RPG medieval gigante, 2D top-down animado, para Android em landscape. Mapa com pelo menos 100 casas; mundo dividido em regiões e bairros.

## Protagonista e economia
- Hyato Corvü, 18 anos para sempre.
- Começa com 50 moedas e 100 pontos de vida.
- Relógio 00–23; 00 inicia novo dia; dormir avança para 06:00.
- Maçã custa 5 moedas; revenda por 5, 10, 40 ou 99.
- Compradores aceitam, pedem desconto ou saem reclamando com xingamento censurado (@!?#!).
- Salvar automaticamente em mudanças importantes e ao sair; status acessível na interface.

## Mundo e NPCs
- Protótipo gera 120 marcadores de casas em bairros.
- NPCs têm ID único e skins reutilizáveis; NPCs comuns podem compartilhar aparência.
- Princesa Abbe é personagem única: ID princess_abbe, máximo 1 instância, nunca entra no sorteio de skins nem no spawn de NPCs comuns.
- Ações próximas: conversar, beijar, namorar, agredir e visitar.
- O evento de beijo envia o ID e a skin exata para a arte composta por Hyato + aparência da NPC.
- O protótipo usa formas temporárias; arte anime, spritesheets e animações ainda precisam ser integradas.

## Relacionamentos
- Apenas uma Girlfriend oficial por vez.
- Pedir namoro a outra NPC enquanto já namora causa descoberta, término e aparição da ex atrás de Hyato.
- Após traição, esperar 4 dias para novo namoro.
- Visitar a Girlfriend atual gera acolhimento.
- Se vida < 69, ela diz “vou cuidar de você, meu bem”, restaura 100 e o jogo informa a recuperação.
- Após condenação, há 20% de chance de término. Se continuar, bloqueia visita por 7 dias após a libertação.

## Justiça e prisão
- Primeiro golpe contra um NPC: aviso “Cuidado”.
- Segundo golpe contra a mesma pessoa: NPC grita, guardas levam Hyato ao tribunal.
- Audiência aleatória: 70% absolvição, 30% condenação.
- Condenação: cena atrás das grades, tela escurece e mostra “7 meses depois...”; Hyato retorna para casa livre e recuperado.

## Evento de bruxaria
- Evento raro: 2% de chance por dia, com intervalo mínimo de 18 dias.
- Um NPC conta o boato; vítima sorteada de lista fixa com exatamente 199 mulheres, nome e idade.
- A acusação é rumor narrativo, não confirmação de culpa.

## Implementações complementares\n- NPCs caminham em pequenas rotas e retornam à área de origem; colisões bloqueiam o jogador em casas e moradores.\n- Armadilhas/poços visíveis causam dano ao jogador ao contato, com intervalo para evitar dano contínuo.\n- Cutscene de beijo com animação de coração e skin_id exato da NPC; arte final dos personagens ainda será integrada.\n- HUD móvel recebeu barra de ações rolável, controles direcionais ancorados e borda vermelha de vida crítica.\n- Jornal da bruxaria abre em painel próprio; o retrato ainda é um marcador temporário.\n\n## Mecânicas sociais adicionais aprovadas\n- Fofoqueiro comenta ações recentes do protagonista.\n- Tribunal mantém 70/30, com juiz dramático, defensor improvisado e testemunha distraída antes do resultado.\n- Empréstimos de 10/20 moedas vencem no dia seguinte e viram calote permanente.\n- NPCs reconhecem Hyato como ex-presidiário somente após uma prisão real.\n- Pedido de namoro tem reação variável, preservando uma única Girlfriend oficial.\n- Ciúme aparece como ícone ao se aproximar de outra mulher; Girlfriend pode tirar folga e reclamar após três dias sem contato.\n- Aliança rara pode ser encontrada com 3% de chance por dia; ao usá-la com a Girlfriend, status muda para Casado.\n- Sistema de dano reduz vida; HUD mostra vida em estrelas e destaca nível crítico.\n- Juízo de bruxaria gera jornal com vítima, idade, acusação e desfecho narrativo, além de reação coletiva da vila.\n- Skins repetidas próximas podem gerar piada com 15% de chance; conquistas ficam salvas.\n\n## Arquitetura e produção
- Godot 4, orientação horizontal, renderizador mobile GL Compatibility.
- Sistemas separados: estado/salvamento, mundo, jogador, NPC, interações, comércio e rumores.
- Próximas etapas: spritesheets anime 2D, animações, arte de beijo para cada skin, colisões e interiores das casas, rotinas e pathfinding, diálogos ramificados, tribunal ilustrado, áudio, otimização e testes Android.
