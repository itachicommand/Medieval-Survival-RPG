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
- Status, relógio, moedas, vida, inventário, salvamento e saída.

## Executar
Abra o projeto no Godot 4.3 ou superior e execute scenes/Main.tscn.

## Importante: estado do desenvolvimento
Esta é uma base jogável/protótipo de sistemas. O cenário, casas e personagens ainda usam formas e cores temporárias. Ainda faltam arte final anime 2D, spritesheets e animações reais, ilustrações de beijo por skin, colisões e interiores das casas, pathfinding/rotinas completas de NPCs, diálogos ramificados, economia com compradores posicionados no mundo, tribunal ilustrado com elenco, áudio, otimização e testes em aparelhos Android. O mapa atual contém 120 marcadores de casas, não 120 interiores construídos.
