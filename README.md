# Medieval Survival RPG

RPG medieval 2D top-down para Android, orientação horizontal, desenvolvido em Godot 4.3+.

## Protagonista e mundo
- Hyato Corvü tem 18 anos, começa com 50 moedas e 100 pontos de vida.
- Mundo procedural estático de protótipo com 200 casas geradas, portas de entrada, 80 moradores comuns, árvores, obstáculos e áreas de perigo.
- As 200 portas abrem uma primeira sala interna genérica, com saída para a rua. Os interiores ainda não são individualizados.
- Princesa Abbe permanece como personagem única, separada do sorteio de skins comuns.
- O mapa geral é acessado pelo menu de três pontos.

## NPCs especiais
Elenco especial aprovado:
- Marta, a mendiga: aparece durante o dia e começo da noite; aceita doações de 5 moedas.
- Lina, a camponesa: trabalha durante o dia e vende duas maçãs por 8 moedas.
- Helga, a ferreira: vende uma faca por 77 moedas.
- Morwen, a bruxa: aparece às 04:00 em local afastado; petrifica Hyato por 20 segundos reais quando ele se aproxima.
- Edric, o guarda: patrulha à noite e aborda Hyato com quatro respostas possíveis.
- Lady Isolde, a nobre: frequenta a região do castelo durante o dia.
- Princesa Abbe: personagem única já existente, preservada.
Detalhes e IDs em `data/expanded_npc_roster.json`.

## Sistemas presentes no protótipo
- Movimento por teclado e joystick virtual.
- Relógio, fome, sede, vida, maçãs, água, moedas e salvamento local.
- Interação por proximidade: conversar, beijar, namoro, agressão e visita à namorada.
- Relacionamento exclusivo, traição, ciúmes, aliança e casamento.
- Tribunal e prisão.
- Banco de 2.000 falas fixas, dividido em quatro categorias, sem geração de texto por IA.
- Ciclo visual de dia/noite e jornal de rumores de bruxaria.
- Entrada e saída de interiores genéricos para as casas geradas.

## Sistemas noturnos integrados
- Faca comprada com Helga por 77 moedas e guardada no inventário.
- À noite (20:00–04:59), com faca no inventário, aparece a ação contextual **Assassinar** perto de moradores comuns elegíveis.
- Uma ação elimina o NPC; o ID morto é salvo e moradores eliminados não reaparecem ao carregar o jogo.
- A faca não é consumida.
- Ao amanhecer, Hyato desmaia e perde 10 pontos de vida se não tiver realizado uma eliminação naquela noite. Uma eliminação naquela noite evita esse desmaio.
- Desaparecimentos geram rumores no dia seguinte, sem revelar automaticamente quem foi o responsável.
- Edric tem abordagem com quatro respostas e um medidor simples de suspeita.
- Morwen pode petrificar Hyato por 20 segundos reais, uma vez por dia de jogo.

## Diálogos
- Meta de produção: 5.000 falas roteirizadas manualmente.
- Banco atual: 2.000 entradas fixas. As 3.000 restantes ainda precisam ser escritas e revisadas.
- O sistema de conversa ramificada e a personalização de diálogos por NPC ainda precisam de expansão.

## Abrir o projeto
1. Abra a pasta do repositório no Godot 4.3 ou superior.
2. Execute `scenes/TitleScreen.tscn`.

## O que ainda falta
- Spritesheets anime 2D finais para Hyato, NPCs, Princesa Abbe e personagens especiais.
- Animações de caminhada, trabalho, beijo, ações e eventos.
- Interiores únicos e mobiliados, com interação dentro das casas.
- Pathfinding e rotinas mais inteligentes para os moradores.
- Missões, tarefas, feira semanal, reputação e economia mais profunda.
- Investigação completa do guarda, testemunhas, evidências e consequências de suspeita.
- Completar as 5.000 falas roteirizadas.
- Áudio, música, efeitos visuais, otimização e testes em dispositivos Android.

**Estado honesto:** as alterações de código foram gravadas no GitHub, mas este ambiente não tem o executável Godot para abrir o projeto e executar testes de runtime. Antes de chamar a versão de jogável/estável, é necessário abrir no Godot, verificar erros de parser, testar as interações e corrigir os problemas encontrados.
