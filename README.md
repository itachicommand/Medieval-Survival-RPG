# Medieval Survival RPG

RPG medieval de sobrevivência 2D animado, para Android em orientação horizontal, desenvolvido em **Godot 4**.

## Protagonista
- Hyato Corvü, 18 anos (idade fixa).
- 50 moedas iniciais.
- Mundo medieval gigante com **no mínimo 100 casas** (meta mínima, não limite), NPCs reutilizando skins, relações, economia e consequências.

## Estrutura atual
- `project.godot`: configuração inicial Godot 4, landscape e renderer mobile.
- `scenes/Main.tscn` + `scripts/main.gd`: interface inicial de protótipo.
- `scripts/autoload/game_state.gd`: estado do jogador, relógio, economia, relacionamentos, prisão e salvamento local.
- `scripts/npc_interaction.gd`: conversas, beijo associado à skin da NPC, namoro e agressão.
- `scripts/apple_trade.gd`: negociação de maçãs e reações de compradores.
- `scripts/witch_rumor_system.gd`: evento raro de boato de bruxaria.
- `data/witch_suspects.json`: lista fixa de 199 NPCs mulheres.
- `data/npc_skins.json`: catálogo inicial de skins reutilizáveis.
- `docs/GAME_DESIGN.md`: documento de mecânicas e roteiro de desenvolvimento.

## Abrir o projeto
Abra esta pasta no Godot 4.x e execute o projeto. O protótipo atual contém a fundação de código e interface; mapa explorável, sprites, animações, controles touch, diálogos visuais e cenas ilustradas ainda serão construídos nas próximas etapas.

## Próximas etapas
1. Mapa top-down gigante com pelo menos 100 casas, dividido em regiões/setores para otimização mobile; Hyato animado, colisões e controles.
2. NPCs no mundo, skins e cenas de beijo vinculadas à aparência selecionada.
3. Relacionamentos e rotinas de NPCs.
4. Tribunal, guardas e transição visual da prisão.
5. Eventos narrativos, economia completa, áudio e otimização Android.
