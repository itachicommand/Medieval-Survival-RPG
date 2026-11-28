# Estado de implementação — Medieval Survival RPG

Atualizado em 28/11/2026.

## Implementado no código nesta etapa
- Instanciação dos seis NPCs especiais aprovados, com horários básicos de presença.
- Princesa Abbe continua sendo instanciada pelo sistema original, sem duplicação.
- Marta: doação de 5 moedas e contador persistente de generosidade.
- Lina: compra de duas maçãs por 8 moedas.
- Helga: faca por 77 moedas, compra única e persistente.
- Morwen: encontro às 04:00, localização afastada aleatória, petrificação por 20 segundos reais ao se aproximar.
- Edric: patrulha noturna e abordagem com quatro respostas; respostas alteram suspeita.
- Lady Isolde: presença programada das 10:00 às 20:00.
- Ação contextual de assassinato noturno entre 20:00 e 04:59, com faca no inventário e alvo comum elegível.
- Persistência dos IDs mortos e exclusão de moradores mortos do spawn após carregar.
- Rumor de desaparecimento na mudança de dia, sem revelar automaticamente o responsável.
- Desmaio às 05:00 com perda de 10 HP quando não houve eliminação naquela noite; a eliminação evita esse evento.
- Áreas de entrada para 200 casas e primeira sala interna genérica com botão de saída.

## Sistemas existentes que foram preservados
- Estado global, save local, fome, sede, saúde, moedas e maçãs.
- Namoro exclusivo, beijo, traição, ciúmes, aliança e casamento.
- Agressão, tribunal, prisão, jornal de bruxaria e banco de diálogos de 2.000 entradas.
- Menu de três pontos e mapa geral.

## Pendências importantes
- As salas internas são um protótipo genérico, não 200 interiores diferentes.
- As aparências dos personagens continuam usando formas/skins provisórias; spritesheets finais não foram integrados.
- Rotinas são simples; não há pathfinding completo nem navegação inteligente em torno de obstáculos.
- A suspeita do guarda ainda não tem investigação completa com testemunhas, provas, prisão por evidência e ramificações longas.
- Os NPCs especiais têm falas iniciais simples; não têm ainda árvores de conversa exclusivas completas.
- O banco tem 2.000 entradas; faltam 3.000 falas manuais para alcançar a meta.
- Faltam missões, reputação completa, feira semanal, áudio, animações finais, otimização e testes Android.

## Plano de validação no Godot
1. Importar o projeto e corrigir erros de parser/recursos.
2. Iniciar jogo novo e confirmar 200 casas, portas, 80 moradores, NPCs especiais e Princesa Abbe única.
3. Entrar e sair de diferentes casas; confirmar que o jogador retorna à rua.
4. Comprar faca com 77 moedas; verificar saldo insuficiente e persistência após reiniciar.
5. À noite, assassinar um morador comum; confirmar remoção, save e ausência após carregar.
6. Confirmar que NPCs únicos/protegidos não podem ser assassinados.
7. Avançar sem assassinato até 05:00 e verificar desmaio; repetir após assassinato e verificar proteção.
8. Encontrar Morwen às 04:00 e medir 20 segundos reais de petrificação.
9. Falar com Edric e verificar as quatro respostas e alterações de suspeita.
10. Dormir, avançar dias, salvar, carregar e verificar rumores e persistência.
11. Testar orientação horizontal, controles touch, desempenho e interface em Android.
