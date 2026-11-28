# Elenco expandido, encontros noturnos e investigação

## Elenco aprovado
O catálogo `data/expanded_npc_roster.json` define personagens nomeados com IDs persistentes, função, skin, bairro, agenda e comportamentos. Inclui Marta (mendiga), Lina (camponesa), Elias (mercador), Helga (ferreira), Serena (cavaleira), Morwen (bruxa), Edric (guarda), Lady Isolde (nobre), Rolf (lenhador), Tomás (agricultor), Amélia (escrivã) e Darian (tratador de cavalos). Princesa Abbe continua personagem única já existente.

**Não adicionar** curandeira, bêbado, vampira ou vendedor ambulante. O mercador Elias é comerciante fixo do mercado, não vendedor ambulante.

## Rotinas e vida na vila
- Cada personagem nomeado tem ID fixo, bairro de origem e agenda diária.
- Moradores comuns continuam existindo; personagens nomeados não devem ser substituídos por sorteio de skin.
- NPCs com rotina noturna podem circular em rotas seguras e retornar ao distrito de origem.
- A escrivã publica avisos e registra ocorrências; o lenhador e os agricultores podem gerar pequenas tarefas e comentários contextuais.
- Eventos e diálogos são roteirizados, com quatro opções de resposta por etapa; nenhuma fala é gerada por IA.

## Bruxa Morwen — encontro das 04:00
- Morwen tem um encontro especial às 04:00, em um ponto válido escolhido entre locais afastados do centro.
- No máximo um encontro por noite.
- Ao alcançar Hyato e concluir o feitiço, aplica o estado temporário `petrificado`: bloquear movimento, interação e ações por exatamente 20 segundos de tempo real.
- Ao terminar o prazo, remover o estado e devolver o controle. Não avançar o relógio do mundo durante a petrificação.
- O encontro não deve ocorrer enquanto Hyato estiver dormindo, preso ou em outra cutscene.
- A aparição deve ser anunciada por sinais discretos: corvos, névoa e uma mensagem curta, sem revelar imediatamente a posição exata.

## Sistema de assassinato noturno (ficcional)
- A ação contextual **Assassinar** só aparece se: horário noturno (20:00–04:59), Hyato possuir uma faca equipada/no inventário e o alvo for um NPC elegível vivo que esteja vagando.
- A resolução é uma ação abstrata de jogo, sem animação gráfica; um único uso consome a oportunidade e marca o NPC como morto.
- NPCs mortos não reaparecem, não são recriados por rotina nem voltam ao carregar o save.
- A morte é registrada por ID, dia e hora. Faca não é consumida.
- Ao eliminar um alvo, Hyato recebe uma janela de fuga e não sofre o desmaio noturno daquela noite. Isso não concede imunidade permanente nem impede outros perigos.
- Personagens especiais protegidos pela história (Hyato, Abbe e NPCs de missão ativa) não são alvos válidos.

## Investigação, suspeita e diálogos do dia seguinte
- A vila cria um rumor no início do dia seguinte se houve morte durante a noite.
- Moradores comentam apenas o que poderiam saber: corpo encontrado, pessoa desaparecida, local aproximado e medo na vila. Não sabem automaticamente que foi Hyato.
- O guarda Edric pode abordar Hyato. A abordagem apresenta quatro respostas roteirizadas.
- Respostas evasivas ou contraditórias aumentam um medidor oculto de suspeita; respostas plausíveis mantêm ou reduzem a suspeita. Não existe acusação automática apenas por ter faca.
- Testemunhas, NPCs que viram Hyato perto do local e evidências encontradas podem elevar a suspeita. Sem testemunha/evidência, o jogador não é identificado por conveniência narrativa.
- Em suspeita alta, Edric pode iniciar investigação, fazer novas perguntas e acompanhar Hyato. Prisão exige evidência ou contradição suficiente e usa o sistema de justiça já existente.

## Persistência e salvamento
Adicionar ao save: `dead_npc_ids`, `night_kill_records`, `night_event_day`, `petrified_until_unix` (ou timer transitório não persistido), `night_swoon_prevented_day` e `guard_suspicion`. Ao carregar, filtrar NPCs mortos antes de instanciá-los. Não persistir os 20 segundos de petrificação após fechar o aplicativo: ao reabrir, Hyato retorna controlável e o evento é encerrado com segurança.

## Conteúdo adicional aprovado
- Quadro de avisos na praça com desaparecimentos, trabalhos e eventos da vila.
- Feira semanal no mercado com preços e itens diferentes.
- Patrulhas de guardas que mudam de rota conforme os rumores.
- Pequenas tarefas de coleta para Lina, Tomás e Rolf.
- Reputação local separada em confiança, medo e suspeita; ações sociais podem afetar cada valor.
- Reações contextuais persistentes: NPCs lembram favores, insultos, namoro, agressões e acontecimentos públicos.
- A gazeta do dia seguinte publica uma manchete diferente conforme os eventos realmente registrados.

## Estado de implementação
Este documento e o catálogo de dados definem o conteúdo aprovado. A integração dos spawns, animações, UI contextual, timer de petrificação, mortes persistentes e investigação no código Godot ainda precisa ser implementada e testada. Não marcar essas mecânicas como implementadas antes da integração.
