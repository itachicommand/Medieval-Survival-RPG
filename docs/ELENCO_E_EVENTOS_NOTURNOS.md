# Elenco especial e eventos noturnos

## Elenco aprovado
O catálogo `data/expanded_npc_roster.json` reúne os seis NPCs especiais novos e também a Princesa Abbe, que já existia no projeto:
- **Marta**, a mendiga: praça, durante o dia e começo da noite.
- **Lina**, a camponesa: campos, das 06h às 18h.
- **Helga**, a ferreira: forja, das 08h às 18h. Vende uma faca por **77 moedas**.
- **Morwen**, a bruxa: encontro especial às 04h.
- **Edric**, o guarda: patrulha os portões e a praça à noite.
- **Lady Isolde**, a nobre: circula pelo castelo das 10h às 20h.
- **Princesa Abbe**: personagem única já existente, agora incluída explicitamente no catálogo; seus horários, local e comportamentos continuam definidos pelo sistema original.

Não adicionar mercador, cavaleira, lenhador, agricultor, escrivã, tratador de cavalos, curandeira, bêbado, vampira ou vendedor ambulante como novos NPCs especiais. Os moradores comuns já existentes permanecem inalterados. A Princesa Abbe também faz parte do elenco e mantém sua implementação original.

## Loja da ferreira
- Helga vende a faca por preço fixo de **77 moedas**.
- A compra só é concluída se Hyato tiver pelo menos 77 moedas.
- Ao comprar, descontar 77 moedas e adicionar o item `knife` ao inventário.
- Se não houver dinheiro suficiente, mostrar mensagem de saldo insuficiente sem alterar o inventário.
- Evitar duplicar a faca no inventário se o sistema atual tratar ferramentas como itens únicos; seguir o padrão já usado pelo inventário.

## Bruxa Morwen — encontro das 04:00
- Morwen tem um encontro especial às 04:00, em um ponto válido escolhido entre locais afastados do centro.
- No máximo um encontro por noite.
- Ao alcançar Hyato e concluir o feitiço, aplica o estado temporário `petrificado`: bloquear movimento, interação e ações por exatamente 20 segundos de tempo real.
- Ao terminar o prazo, remover o estado e devolver o controle. Não avançar o relógio do mundo durante a petrificação.
- O encontro não deve ocorrer enquanto Hyato estiver dormindo, preso ou em outra cutscene.
- A aparição pode ser anunciada por corvos, névoa e uma mensagem curta.

## Sistema de assassinato noturno (ficcional)
- A ação contextual **Assassinar** só aparece se: horário noturno (20:00–04:59), Hyato possuir uma faca no inventário e o alvo for um NPC elegível vivo que esteja vagando.
- A resolução é abstrata, sem animação gráfica; uma ação marca o NPC como morto.
- NPCs mortos não reaparecem, não são recriados por rotina nem voltam ao carregar o save.
- A morte é registrada por ID, dia e hora. A faca não é consumida.
- Ao eliminar um alvo, Hyato não sofre o desmaio noturno daquela noite; isso não concede imunidade permanente.
- Hyato, Abbe e NPCs protegidos por missão ativa não são alvos válidos.

## Investigação, suspeita e diálogos
- No dia seguinte, moradores comentam somente acontecimentos que poderiam conhecer.
- Edric pode abordar Hyato com quatro respostas roteirizadas.
- Respostas evasivas ou contraditórias aumentam suspeita oculta; respostas plausíveis mantêm ou reduzem a suspeita.
- Não há identificação automática de Hyato apenas por possuir uma faca. Testemunhas e evidências podem elevar a suspeita.
- Prisão exige evidência ou contradição suficiente e utiliza o sistema de justiça existente.

## Persistência
Adicionar ao save: `dead_npc_ids`, `night_kill_records`, `night_event_day`, `night_swoon_prevented_day` e `guard_suspicion`. Ao carregar, filtrar NPCs mortos antes de instanciá-los. A petrificação é transitória: ao reabrir o aplicativo, Hyato retorna controlável e o evento é encerrado com segurança.

## Conteúdo complementar
- Quadro de avisos na praça com desaparecimentos, trabalhos e eventos.
- Feira semanal com preços e itens diferentes, sem criar um NPC vendedor ambulante.
- Patrulhas de Edric que mudam conforme os rumores.
- Pequenas tarefas de coleta oferecidas por Lina.
- Reputação local baseada em confiança, medo e suspeita.
- NPCs lembram favores, insultos, namoro, agressões e acontecimentos públicos.
- Manchete da vila no dia seguinte muda conforme os eventos registrados.

## Estado de implementação
O catálogo e as regras estão documentados. Integração dos spawns, loja, UI contextual, timer de petrificação, mortes persistentes e investigação no código Godot ainda precisa ser implementada e testada. Não marcar essas mecânicas como funcionais antes da integração.
