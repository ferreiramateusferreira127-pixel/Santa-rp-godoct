# Santa RP — lobby urbano de Santa Aurora

## Escopo

Lobby 3D procedural para Godot 4, em escala de bairro, com direção visual semi-realista e materiais PBR; evita a estética low-poly. A lanchonete BurgerPiz e a boutique existente são preservadas. Armaria, mercado, farmácia e oficina agora têm portas automáticas, interiores temáticos e iluminação. O personagem humanoide rigado, câmera de terceira pessoa, joystick em todas as direções e botão CORRER permanecem. Veículos, multiplayer e sistemas de RP ficam para etapas futuras.

## Composição e coordenadas

A cena está em `scripts/lobby_world.gd`, carregada por `scenes/main.tscn`. O piso do mundo mede 180 × 120 m. A rua passa pelo eixo X, ao longo de 180 m, centralizada em Z = −5 m e com 9 m de largura. Calçadas, meio-fio, faixa de pedestres, pintura viária e bueiros acompanham a extensão. A praça ao sul ganhou pavimentação de 54 × 37 m, faixa tátil e uma fonte procedural em pedra com bacia escalonada, anéis metálicos, água animada e jatos; a fonte usa geometria circular de alta resolução, não o GLB stylized preexistente.

| Elemento | Posição/uso |
|---|---|
| Jogador | Avatar GLB em (0, 0,08, 10), câmera em terceira pessoa protegida por SpringArm, controles móveis mantidos. |
| BurgerPiz | Raiz em (−21, 0, −38,44); preservada com interior e porta acessível. |
| Modas Santa Aurora | Boutique procedural preservada em (21, 0, −20), com piso de 22 × 14 m, entrada ampla e salão de roupas. |
| Armaria | Centro em (−65, 0, −18,1), com expositores de equipamentos, balcão e letreiro. |
| Mercado | Centro em (−43, 0, −18,1), com gôndolas, produtos, geladeira e caixa. |
| Farmácia | Centro em (43, 0, −18,1), com prateleiras, caixas de medicamento, cruz e balcão. |
| Oficina | Centro em (65, 0, −18,1), com elevadores, braços de serviço, pneus, bancada e ferramentas. |
| Mobiliário urbano | Postes e lixeiras metálicas texturizados acompanham os dois lados da rua. Bancos da praça são preservados. |

As quatro lojas novas são cascas de alvenaria com vãos envidraçados, duas folhas automáticas de vidro e colisores independentes nas paredes. Ao aproximar o jogador, as portas abrem; cada salão tem mobiliário e ambientação coerentes com o comércio. Não há ainda sistemas de compra, inventário, serviços ou interações de RP.

## Direção visual e assets

Mapas PBR 1K de reboco, tijolo e ladrilho de concreto enriquecem superfícies e pisos. Os modelos glTF do poste urbano e da lixeira metálica usam materiais/texturas de Poly Haven (CC0). A água da fonte usa o shader `assets/shaders/fountain_water.gdshader`; troncos e vegetação existentes continuam texturizados e com movimento suave. A malha stylized de fonte que já estava no repositório não é instanciada. Fontes e licença constam em `docs/ASSET_CREDITS.md`.

O GLB original do BurgerPiz é mantido: objetos próximos e vegetação adequada ao lote continuam visíveis, enquanto cenários remotos ou conflitantes são filtrados. Colisões foram preservadas e o vão de entrada da lanchonete permanece recortado. Bancos/cadeiras e seus apoios no chão foram mantidos. Não foram adicionadas árvores de pacotes de alto custo para reduzir o peso e o risco de desempenho em celulares.

## Controles preservados

No desktop, WASD move e Shift corre. No toque, o joystick global captura e acompanha o dedo mesmo fora de sua área; suporta avanço, recuo, esquerda, direita e diagonais, ignora contatos secundários e limpa o estado ao perder foco. Arrastes iniciados do lado direito controlam o olhar. O botão CORRER mantém o ícone e o rótulo.

## Testes e limitações

Validado em Godot 4.7.2 headless. `tests/lobby_smoke_test.gd` verifica personagem, fonte, acessibilidade/colisão das lojas, mobiliário urbano, movimento, corrida, boutique, lanchonete e entrada automática do mercado. `tests/lobby_touch_test.gd` cobre toque, multitouch, direções do joystick, câmera e botão de corrida; `tests/lobby_character_test.gd` cobre rig, animação e câmera. A validação em aparelho Android e as medições de FPS/memória ainda não foram feitas.

## Próxima etapa

Com a revisão do lobby concluída e validada, a próxima etapa combinada é começar a colocar prédios. A entrada de novos edifícios deve manter a escala e o acabamento PBR e ser testada em celular antes de expandir a quadra. Créditos completos em `docs/ASSET_CREDITS.md`.
