# Medieval Survival RPG

RPG medieval 2D top-down para Android, em orientação horizontal (landscape), desenvolvido em Godot 4.

## Protagonista
- Hyato Corvü, 18 anos (idade fixa).
- Começa com 50 moedas e 100 pontos de vida.
- Relógio de 00 a 23; dormir avança para 06:00 do dia seguinte.
- Salvamento local automático e manual.

## Sistemas incluídos no protótipo atual
- Mundo top-down gerado por código com 120 casas distribuídas em bairros.
- Hyato controlável por WASD/setas e botões direcionais touch.
- NPCs com identificadores próprios e catálogo de skins reutilizáveis.
- Princesa Abbe é personagem única, fora do sorteio comum; instância identificada por princess_abbe.
- Interações por proximidade: conversar, beijar, iniciar namoro, agredir e visitar a Girlfriend.
- O evento de beijo transmite o ID e a skin exata da NPC para o ponto de conexão da arte.
- Uma única Girlfriend oficial, término por traição, aparição visual da ex e espera de 4 dias.
- Visita carinhosa e cura completa se a vida estiver abaixo de 69; bloqueio de visita por 7 dias após a libertação.
- Primeiro golpe gera aviso; segundo golpe contra a mesma pessoa chama guardas e inicia julgamento.
- Tribunal com 70% de absolvição e 30% de condenação; prisão, tela escura e retorno após 7 meses.
- Chance de 20% de término durante a condenação.
- Compra de maçãs por 5 moedas e revenda por 5, 10, 40 ou 99, com reações dos compradores.
- Boato raro de bruxaria com chance diária de 2%, intervalo mínimo de 18 dias e lista de 199 mulheres.
- HUD compacto com botão de três pontos no canto; Status, Histórico, Inventário e Ações ficam dentro do menu.\n- Histórico registra as notificações recentes; inventário mostra maçãs, moedas e aliança.\n- Botões com bordas, paleta medieval, estados hover/pressionado e animação de clique.

## Novas mecânicas sociais e eventos (implementação inicial)\n- Fofoqueiro da praça comenta beijos, tribunal e venda de maçã a 99 moedas.\n- Tribunal com juiz dramático, defensor improvisado e testemunha distraída, sem alterar os 70% de absolvição / 30% de condenação.\n- Empréstimos de 10 ou 20 moedas com vencimento no dia seguinte e calote permanente.\n- Reconhecimento de Hyato como ex-presidiário após o retorno da prisão.\n- Pedido de namoro com reação variável: aceitar, fazer charme ou recusar; continua existindo apenas uma Girlfriend oficial.\n- Ícone de ciúme quando Hyato se aproxima de outra mulher; folga aleatória da Girlfriend e reclamação após vários dias sem visita.\n- Aliança que altera o status civil para Casado.\n- Dano por pancada/queda via sistema de dano, HUD de vida em estrelas e aviso visual textual em vida crítica.\n- Jornal do caso de bruxaria com nome, idade, acusação e desfecho narrativo aleatório; multidão reage ao boato.\n- Piada de skins duplicadas com 15% de chance e conquistas persistentes por marcos.\n\n- NPCs agora caminham de forma simples pela vila, retornam à sua área de origem e têm colisão física.\n- A interação de beijo abre uma cena ilustrada exclusiva conforme a skin da NPC, incluindo uma arte própria para a Princesa Abbe.\n- Árvores visíveis possuem colisões físicas, assim como as casas, impedindo Hyato de atravessá-las.\n- Moradores podem pedir empréstimos espontaneamente (12% ao conversar, se não houver outro empréstimo ativo); reconhecimento de ex-presidiário também é probabilístico.\n- Casas geradas possuem colisões físicas; armadilhas no mapa causam dano ao Hyato.\n- Vida crítica recebe alerta vermelho na tela e o caso de bruxaria abre um jornal em painel próprio.\n\n## Executar
Abra o projeto no Godot 4.3 ou superior e execute scenes/Main.tscn.

## Importante: estado do desenvolvimento
Esta é uma base jogável/protótipo de sistemas. O cenário, casas e personagens ainda usam formas e cores temporárias. Ainda faltam arte final anime 2D, spritesheets e animações reais, ilustrações de beijo por skin, colisões e interiores das casas, pathfinding/rotinas completas de NPCs, diálogos ramificados, economia com compradores posicionados no mundo, tribunal ilustrado com elenco, áudio, otimização e testes em aparelhos Android. O mapa atual contém 120 marcadores de casas, não 120 interiores construídos.


## Interação e conversas
- Os botões de interação Conversar e Beijar só aparecem quando Hyato está perto de um NPC.
- Conversar abre uma janela de diálogo com categorias Negativa, Neutra, Positiva e Acusa; cada categoria oferece quatro respostas selecionáveis.
- Acusações de bruxaria geram uma reação desesperada; acusar de roubo encerra a conversa com uma reação hostil.
- O sistema suporta até 2.000 trocas por conversa. As falas atuais são ramificações pré-escritas e selecionadas por categoria/humor, não geração por IA em tempo real.
- O controle direcional foi substituído por um analógico virtual desenhado com 50% de opacidade.


## Banco de diálogos roteirizados

O jogo possui **2.000 falas fixas**, armazenadas em `data/dialogue_bank.json`: 500 neutras, 500 positivas, 500 negativas e 500 respostas a acusações. O sistema escolhe as falas diretamente desse banco; **não usa inteligência artificial, API ou geração automática durante o jogo**. As acusações específicas de bruxaria e roubo têm respostas próprias. Cada conversa aceita até 2.000 interações.
