# Santa RP — milestone 1: lobby urbano

## Escopo

A cena de entrada agora é um lobby 3D aberto de Santa Aurora, Brasil, montado no Godot 4. A milestone cobre somente a praça e o trecho de rua; não inclui mapa de mundo aberto, veículos, interiores acessíveis, personagem visual, contas ou multiplayer/servidor.

## Composição e coordenadas

A cena procedural principal está em `scripts/lobby_world.gd` e é carregada por `scenes/main.tscn`. O piso-base cobre 120 × 120 m. A rua corre no eixo X, centrada em Z = −5 m, com pista asfaltada, duas linhas amarelas, faixa de pedestres e bueiros; calçadas de concreto e guias acompanham ambos os lados. A praça fica ao sul da via, com pavimento PBR, faixa tátil em direção à travessia, dois bancos, seis floreiras com jacarandás, luminárias e sinalização urbana.

| Elemento | Posição/uso atual |
|---|---|
| Jogador | Spawn em (0, 0, 10), câmera em primeira pessoa |
| Lanchonete BurgerPiz | Raiz em (−18, 0, −32); somente o bloco próximo da lanchonete fica visível |
| Fachada comercial | Em (21, −0,2, −18), voltada para a praça/rua |
| Rua | Eixo X; centro Z = −5 m; largura de 9 m |
| Praça | Pavimento aberto ao sul da rua, com mobiliário e rota acessível |

O GLB BurgerPiz original mede cerca de 408 × 27 × 270 m e contém 770 MeshInstances distribuídas por uma cena muito maior. O lobby filtra objetos remotos, árvores de 48 triângulos e dois adornos periféricos que apareciam fora de contexto. Na execução validada, 364 MeshInstances do arquivo original permanecem visíveis. As colisões dos edifícios são simplificadas e impedem atravessar as fachadas; os interiores não são acessíveis nesta fase.

## Controles

No desktop, `WASD` move, `Shift` corre e as setas giram/ajustam a câmera; segurar o botão direito e arrastar controla o olhar. No toque, o joystick à esquerda move, arrastar a metade direita da tela controla o olhar e o botão `CORRER` ativa sprint. A câmera é em primeira pessoa e não há modelo visual do avatar.

## Direção visual e otimização

O projeto mantém o renderer **GL Compatibility**. Pista/calçadas usam mapas diffuse e normal 1K; os materiais são rugosos. Há céu procedural, iluminação direcional de tarde e sombras limitadas a 48 m. Sombras em folhas, luminárias, bancos e muitas peças pequenas importadas ficam desativadas; os assets repetidos reutilizam materiais/recursos. A folhagem de jacarandá é montada com cartões alpha e o tronco usa mapas PBR, em vez do GLTF completo de ~214,6 MB.

## Validação realizada

A cena foi importada e iniciada em Godot 4.7.2 (o projeto declara Godot 4.3). Um smoke test headless validou carregamento da cena e dos GLBs, nós de jogador/câmera/HUD/joystick, piso e colisão, recorte do GLB, movimento, corrida e controle por joystick; passou com 0 falhas. Eventos simulados também confirmaram toque/arraste do joystick, arraste da câmera e ação do botão `CORRER`. A captura sob Xvfb/Mesa está em [`lobby_preview.png`](lobby_preview.png). **Não houve teste em aparelho Android nem perfil de FPS/memória**; a contagem de centenas de peças do GLB, o renderer e as texturas precisam ser medidos em hardware-alvo antes de otimização final.

## Pendências para próximos marcos

Completar a quadra com mais edifícios comerciais/residenciais de procedência verificada; revisar escala e colisões com caminhada de jogo; substituir os bloqueadores simplificados por colisões adequadas; validar orientação e detalhe de todas as fachadas em aparelho; medir FPS/memória em Android; acrescentar avatar e animações; e só então iniciar a parte de RP em mundo aberto e rede. Créditos, fontes e licenças dos modelos/texturas usados estão em [`ASSET_CREDITS.md`](ASSET_CREDITS.md).
