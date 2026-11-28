# Medieval Survival RPG — Documento de Design

## Visão geral
RPG de sobrevivência medieval 2D, animado, para Android em orientação horizontal (landscape), desenvolvido em Godot 4. O mundo será amplo, com NPCs recorrentes que compartilham modelos/skins, rotinas, economia, relações sociais, eventos e consequências.

## Protagonista
- Nome fixo: **Hyato Corvü**
- Idade fixa: **18 anos** (não envelhece)
- Começa com **50 moedas**, usadas como dinheiro do jogo.
- Vida máxima: 100 pontos (ícones de estrelas/corações na interface poderão representar a vida).

## Mundo, tempo e salvamento
- **Escala mínima obrigatória: 100 casas no mapa.** Esse é o piso, não o limite; o mundo deve parecer uma região medieval grande e povoada.
- As casas devem ter posições e identidades próprias. A arquitetura do projeto deve permitir interiores acessíveis e reutilizáveis, sem exigir uma cena exclusiva e pesada para cada casa.
- Planejar o mapa em regiões/bairros e dividir o mundo em cenas ou setores carregados conforme necessário, para manter desempenho no Android.
- Relógio de 0 a 23 horas; 0 inicia um novo dia.
- 1h representa uma hora da manhã; períodos manhã/tarde/noite são exibidos.
- Dormir avança para 06:00 do dia seguinte.
- O jogo salva progresso localmente, inclusive ao sair pelo botão de saída.
- Interface adaptada a celular deitado.

## NPCs e interação
- NPCs têm identificadores únicos, nomes e skins reutilizáveis.
- **Princesa Abbe (Princesa Real) é uma NPC única:** usar o identificador `princess_abbe` e a skin `princess_abbe`, com limite global de 1 instância. Ela nunca pode entrar no pool/sorteio de NPCs comuns nem ser clonada por spawns aleatórios. O sistema de spawn deve tratá-la como personagem especial, criada apenas pelo ponto/evento narrativo definido para ela.
- Ações sociais incluem conversar, beijar e iniciar namoro.
- Cenas de beijo devem selecionar a ilustração/arte correspondente à skin exata da NPC escolhida, evitando gerar uma imagem genérica.
- NPCs podem ser agredidos. Primeira agressão gera aviso; segunda agressão contra a mesma pessoa chama guardas e inicia julgamento.
- Diálogos e insultos permanecem não explícitos; palavrões são censurados (ex.: `@!?#!`).

## Relacionamentos
- Apenas uma NPC por vez ocupa o papel de namorada oficial (Girlfriend).
- Pedir outra NPC em namoro enquanto já existe uma namorada provoca descoberta, acusação de traição, término e aparição da namorada atrás do protagonista (evento visual a implementar).
- Após término por traição, aguardar 4 dias para iniciar novo namoro.
- Visitar a namorada quando o relacionamento está estável gera acolhimento.
- Se Hyato tiver menos de 69 pontos de vida, a namorada diz: “vou cuidar de você, meu bem.”, restaura a vida e o coloca do lado de fora da casa dela.
- Após prisão, há 20% de chance de término. Se o relacionamento continuar, a namorada fica brava por 7 dias e impede a visita.

## Justiça e prisão
- Segunda agressão à mesma vítima aciona guardas e tribunal.
- Audiência decide aleatoriamente: 70% de chance de absolvição e 30% de prisão.
- Na prisão, mostrar Hyato atrás das grades e escurecer a tela com a transição “7 meses depois...”.
- Após o período, Hyato reaparece em casa, livre.
- A interface/status deve refletir o relacionamento e demais consequências.

## Economia
- Maçã custa 5 moedas.
- Maçãs podem ser revendidas por 5, 10, 40 ou 99 moedas, conforme preço escolhido.
- Reações de compradores variam: alguns aceitam, outros pedem desconto ou vão embora reclamando.
- A negociação completa com NPCs será implementada junto do sistema de diálogo.

## Acusações de bruxaria
- Evento raro, nunca recorrente a toda hora.
- Um NPC pode contar que uma mulher foi acusada de bruxaria.
- A vítima é escolhida de uma lista fixa de 199 NPCs mulheres, cada uma com nome e idade.
- A acusação deve ser evento narrativo e não prova de culpa; sistemas de investigação e consequências serão desenvolvidos em etapa própria.

## Etapas de implementação
1. Fundação Godot 4, resolução landscape, estado global e salvamento.
2. Mundo top-down, personagem animado, colisões, câmera e controles touch.
3. NPCs, dados de skins e interações.
4. Diálogos, beijos com arte vinculada à skin correta e relacionamentos.
5. Economia, maçãs, compra e negociação.
6. Sistema de agressão, guardas, tribunal e prisão.
7. Eventos raros de bruxaria com 199 suspeitas.
8. Polimento mobile, áudio, otimização e testes em Android.

## Estado do protótipo
A primeira entrega configura o projeto, estado persistente e uma interface de teste. Arte, mapa navegável, animações, NPCs reais, cenas de beijo e os sistemas completos ainda precisam ser implementados.
