# Medieval Survival RPG

RPG medieval 2D top-down para Android, em orientação horizontal (landscape), desenvolvido em Godot 4.

## Tela inicial
- Menu inicial com fundo pixel-art medieval próprio, título, Novo Jogo, Continuar (quando existe save), Configurações, Créditos e Sair.
- Configurações com volume geral, música, efeitos sonoros e tela cheia; preferências gravadas em `user://settings.cfg`.
- Filtro nearest na arte de fundo para preservar os pixels.
- O jogo inicia pela cena `scenes/TitleScreen.tscn`.

## Protagonista e mundo
- Hyato Corvü, 18 anos (idade fixa).
- Começa com 50 moedas e 100 pontos de vida.
- Relógio de 00 a 23; dormir avança para 06:00 do dia seguinte.
- Mundo top-down gerado por código com 200 marcadores de casas distribuídas em bairros (16 colunas por 13 fileiras, com 8 espaços reservados).
- Hyato controlável por WASD/setas e joystick virtual touch.
- 80 moradores comuns com nomes e identificadores próprios, distribuídos por toda a vila, além da Princesa Abbe como personagem única; catálogo de skins reutilizáveis. Cada morador segue uma rotina diária: trabalha pela manhã, circula pela vila à tarde e retorna ao seu ponto de origem a partir das 18h.
- Princesa Abbe é personagem única, fora do sorteio comum; instância identificada por `princess_abbe`.

## Sistemas implementados no protótipo
- Interações por proximidade: conversar, beijar, iniciar namoro, agredir e visitar a Girlfriend.
- Uma única Girlfriend oficial, término por traição, aparição visual da ex e espera de 4 dias.
- Visita carinhosa e cura completa se a vida estiver abaixo de 69; bloqueio de visita por 7 dias após a libertação.
- Primeiro golpe gera aviso; segundo golpe contra a mesma pessoa chama guardas e inicia julgamento.
- Tribunal com 70% de absolvição e 30% de condenação; prisão e retorno após 7 meses.
- Compra e venda de maçãs com reações dos compradores. Sistema de sobrevivência com fome e sede: os medidores diminuem a cada hora, a fome/sede zeradas causam dano, maçãs recuperam fome e água recupera sede.
- Boato raro de bruxaria com chance diária de 2%, intervalo mínimo de 18 dias e lista de 199 mulheres.
- Fofoqueiro, empréstimos, aliança, ciúmes, folgas da namorada, conquistas e dano.
- Conversas com quatro categorias de resposta e banco de falas previamente escritas, sem geração por IA.\n- Mapa acessível pelo menu de três pontos, com casas, pontos de interesse, posição de Hyato e marcador da Girlfriend atual.\n- Ciclo visual de dia/noite: o cenário escurece a partir das 18h e fica noturno às 20h.\n- Casa de Hyato: entrada para dormir disponível a partir das 20h; Hyato fica sem controle durante a sequência, a tela escurece e o texto animado “Zzz...” aparece até amanhecer.

## Salvamento e carregamento
- Arquivo principal: `user://medieval_survival_save.json` (armazenamento local privado do aplicativo).
- Salvamento automático durante o avanço do relógio, em alterações de estado e ao fechar/minimizar/suspender o aplicativo.
- Salvamento manual disponível no menu do jogo.
- São persistidos: moedas, vida, estado civil, namorada e identificador, dia/hora, prisão e prazo, espera de romance, bloqueio de visitas, maçãs, agressões por NPC, último rumor, julgamentos, conquistas, histórico recente, aliança, empréstimo, posição de Hyato, posição/nome/skin/gênero dos NPCs presentes e progresso de conversas por NPC.
- Configurações de áudio e tela são salvas separadamente em `user://settings.cfg`.
- A tela inicial oferece Continuar quando encontra um arquivo de save.
- O botão Novo Jogo reinicia os dados do jogador e substitui o save anterior.

## Diálogos: meta atual
A meta de projeto foi atualizada para **5.000 falas roteirizadas**. O banco atualmente existente no repositório ainda contém 2.000 falas; completar e revisar as 3.000 restantes é trabalho pendente. Nenhuma fala é gerada por IA durante o jogo.

## Executar
Abra o projeto no Godot 4.3 ou superior e execute `scenes/TitleScreen.tscn`.

## Limitações conhecidas do protótipo
- Arte dos personagens e do cenário de jogo ainda usa formas temporárias; o fundo pixel-art da tela inicial já foi adicionado.
- As 200 casas são marcadores no mapa, não 120 interiores completos.
- Ainda faltam arte final anime 2D, spritesheets e animações reais, interiores, pathfinding/rotinas completas, conteúdo completo dos 5.000 diálogos, áudio e testes em aparelhos Android.
- O salvamento persiste o estado listado acima; estados transitórios de animação, posição exata de efeitos/partículas e objetos temporários de cenas não são persistidos.
