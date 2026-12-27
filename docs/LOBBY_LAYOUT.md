# Santa RP — lobby urbano de Santa Aurora

## Escopo

Lobby 3D procedural para Godot 4, em escala de bairro, com direção visual semi-realista e materiais PBR. A BurgerPiz permanece sem alteração de escala; a boutique, as quatro lojas, árvores de praça e postes/lixeiras foram ampliados. A praça agora conta com parque infantil grande; ao fundo há a recepção do Hotel Santa Aurora, com NPC humano que reproduz uma saudação falada em português brasileiro ao jogador que se aproxima. O personagem humanoide rigado, câmera de terceira pessoa, joystick em todas as direções e botão CORRER permanecem.

## Composição e coordenadas

A cena está em `scripts/lobby_world.gd`, carregada por `scenes/main.tscn`. O piso do mundo mede 180 × 150 m. A rua passa pelo eixo X, ao longo de 180 m, centralizada em Z = −5 m e com 9 m de largura. Calçadas, meio-fio, faixa de pedestres, pintura viária e bueiros acompanham a extensão. A praça ocupa 60 × 50 m, com faixa tátil, fonte procedural em pedra e um parque infantil cercado de 28 × 18 m no lado esquerdo (balanços, escorregador, trepa-trepa e gangorra).

| Elemento | Posição/uso |
|---|---|
| Jogador | Avatar GLB em (0, 0,08, 10), câmera em terceira pessoa protegida por SpringArm, controles móveis mantidos. |
| BurgerPiz | Raiz em (−21, 0, −38,44); preservada com interior e porta acessível. |
| Modas Santa Aurora | Boutique procedural preservada em (21, 0, −20), com piso de 22 × 14 m, entrada ampla e salão de roupas. |
| Armaria | Centro em (−65, 0, −18,1), com expositores de equipamentos, balcão e letreiro. |
| Mercado | Centro em (−43, 0, −18,1), com gôndolas, produtos, geladeira e caixa. |
| Farmácia | Centro em (43, 0, −18,1), com prateleiras, caixas de medicamento, cruz e balcão. |
| Oficina | Centro em (65, 0, −18,1), com elevadores, braços de serviço, pneus, bancada e ferramentas. |
| Parque infantil | Área de segurança de 28 × 18 m no lado esquerdo da praça, com piso emborrachado, cercamento vazado, balanços duplos, escorregador, trepa-trepa e gangorra; quatro zonas contextuais mostram BRINCAR e ciclos repetitivos próprios, interrompidos pelo botão SAIR. |
| Hotel Santa Aurora | Recepção procedural em (−11,5, 0, 64), recuada para longe da entrada do parque, na faixa posterior da praça entre os dois edifícios preexistentes; fachada envidraçada, balcão e portas automáticas. NPC Ana usa o avatar humanoide existente e reinicia a saudação em áudio pt-BR a cada reentrada; a conversa apresenta informações e reserva local/visual de quarto. |
| Edifícios do fundo | `Building_01` e `Building_02` foram ampliados 14% e receberam colisores sólidos no runtime para impedir atravessamento. |
| Mobiliário urbano | Postes e lixeiras metálicas texturizados acompanham os dois lados da rua. Bancos da praça são preservados. |

As quatro lojas novas são cascas de alvenaria com vãos envidraçados, portas automáticas e colisores independentes; suas estruturas foram ampliadas em 15%, com interior e acesso preservados. A boutique original agora tem escala 1,18× (25,96 × 16,52 m no mundo). A BurgerPiz mantém escala, interior, colisão e acesso da revisão anterior. O hotel tem paredes/vidros com colisores próprios e entrada central que abre por proximidade. O NPC reinicia a saudação gravada por TTS sempre que o jogador sai e volta à área; o som é espacializado e não é apenas legenda. O aluguel é uma confirmação visual local, sem economia persistente no jogo.

## Direção visual e assets

Mapas PBR 1K de reboco, tijolo e ladrilho de concreto enriquecem superfícies e pisos. O parque usa pisos de segurança emborrachados e peças metálicas/madeira; poste e lixeira usam materiais/texturas Poly Haven (CC0). A água da fonte usa o shader `assets/shaders/fountain_water.gdshader`; árvores e vegetação continuam texturizadas e com movimento suave. A malha stylized de fonte que já estava no repositório não é instanciada. Fontes e licença constam em `docs/ASSET_CREDITS.md`.

O GLB original do BurgerPiz é mantido: os modelos de fundo `Building_01`/`Building_02` são os únicos redimensionados explicitamente e recebem colisão por envelope; vegetação que cruzava o parque/hotel é filtrada para deixar a área livre. As colisões e o vão da lanchonete continuam intactos. Bancos/cadeiras e os controles móveis foram preservados.

## Controles preservados

No desktop, WASD move e Shift corre. No toque, o joystick global captura e acompanha o dedo mesmo fora de sua área; suporta avanço, recuo, esquerda, direita e diagonais, ignora contatos secundários e limpa o estado ao perder foco. Arrastes iniciados do lado direito controlam o olhar. O botão CORRER mantém o ícone e o rótulo.

## Testes e limitações

`tests/lobby_smoke_test.gd` verifica parque, quatro ciclos de brinquedos, botão contextual SAIR, conversa e reserva visual, reentrada da voz, colisões, lanchonete, lojas e movimento. `tests/lobby_touch_test.gd` cobre toque, multitouch, direções do joystick, câmera e botão de corrida; `tests/lobby_character_test.gd` cobre rig, animação e câmera. O projeto é importado/testado em Godot 4.7.2 headless; Android real e medições de FPS/memória não foram testados nesta revisão.

## Próxima etapa

Com a revisão do lobby concluída e validada, a próxima etapa combinada é começar a colocar prédios. A entrada de novos edifícios deve manter a escala e o acabamento PBR e ser testada em celular antes de expandir a quadra. Créditos completos em `docs/ASSET_CREDITS.md`.
