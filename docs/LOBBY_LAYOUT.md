# Santa RP — milestone 1: lobby urbano

## Escopo

O lobby 3D aberto de Santa Aurora, Brasil, roda no Godot 4 e cobre a praça e o trecho de rua, com dois comércios que agora podem ser visitados por dentro. Inclui um personagem humanoide 3D realista, rigado e animado, com câmera em terceira pessoa. Fora do escopo: mapa de mundo aberto, veículos, contas e multiplayer/servidor.

## Composição e coordenadas

A cena procedural está em `scripts/lobby_world.gd`, carregada por `scenes/main.tscn`. O piso-base cobre 120 × 120 m. A rua corre no eixo X, centrada em Z = −5 m (9 m de largura), com asfalto, duas linhas amarelas, faixa de pedestres e bueiros. As calçadas norte (Z −12,5 a −9,5) e sul têm 2,5–3 m. A praça fica ao sul da via, com faixa tátil até a travessia, dois bancos, seis floreiras com jacarandás, luminárias e sinalização “CENTRO”.

| Elemento | Posição/uso atual |
|---|---|
| Jogador | Modelo GLB humanoide realista em `assets/modelos/avatar_santa_rp_animated.glb`, com esqueleto bípede e caminhada; em (0, 0,08, 10), olhando para as lojas, com câmera em terceira pessoa e braço de proteção contra paredes |
| Lanchonete BurgerPiz | Raiz em (−21, 0, −38,44), sem rotação: placa e vitrine voltadas para a rua, frente rente à calçada (Z ≈ −13) |
| Porta da lanchonete | Vão aberto na vitrine em X −20,4 a −18,6; leva ao salão de mesas, balcão e área dos banheiros |
| Loja Zelezares | Raiz em (21, 0, −11,225), escala X 1,75/Z 1,7: salão maior, com piso de 13 × 6 m e teto/luz ajustados |
| Porta da loja | Entrada frontal mantida aberta e corredor de colisão livre até o interior; a fachada e as vitrines continuam sólidas fora da porta |
| Estacionamento | Asfalto com vagas marcadas atrás da lanchonete (Z ≈ −44 a −55) |

## Filtragem do BurgerPiz e colisão

O GLB original tem 770 MeshInstances numa cena de ~408 × 27 × 270 m. O lobby mantém visíveis 368 meshes do bloco central da lanchonete e esconde objetos remotos, árvores low-detail, um poste e um adorno periférico. Dois arbustos da frente (em frente à porta) também ficam ocultos para liberar a entrada.

Cada loja tem colisão estática gerada a partir dos próprios triângulos visíveis (ConcavePolygonShape3D): paredes, vitrines de vidro e mobiliário continuam sólidos. O recorte da porta da loja maior segue como corredor de entrada até o salão, evitando que a colisão interna bloqueie o jogador logo após atravessar a fachada. Triângulos grandes são subdivididos até ficar menores que 0,5 m para manter as aberturas controladas. Contagem de triângulos de colisão: lanchonete ≈ 35,5 mil; loja ≈ 134 mil. Muros invisíveis nos limites do mundo impedem sair da área.

## Controles

No desktop, `WASD` move, `Shift` corre, setas giram/ajustam a câmera e o botão direito com arraste controla o olhar. No toque, o joystick à esquerda permite avanço, recuo e movimento lateral com indicadores nas quatro direções; arrastar a metade direita gira o personagem e a câmera, enquanto o botão `CORRER` com ícone ativa o sprint. O GLB traz rig humanoide e animação `walk` em loop; a caminhada toca enquanto o jogador se move e pausa em uma pose relaxada quando para. O FOV é limitado em telas ultrawide (20:9 ou mais), evitando que postes e paredes pareçam inclinados.

## Direção visual, animação e otimização

Renderer **GL Compatibility** mantido. Texturas PBR 1K em asfalto, concreto e jacarandá; céu procedural; sol de tarde com sombras até 48 m. As fachadas importadas projetam sombra; folhas, bancos, luminárias e peças pequenas não. Os interiores têm luz quente sem sombra dinâmica. As jacarandás balançam suavemente (rotação da copa em `scripts/tree_sway.gd`) e as folhas ondulam no shader `foliage_cutout.gdshader`. Os dois bancos da praça usam ripas de madeira e armações metálicas montadas explicitamente no lobby, com pés no chão e colisão de bloqueio; isso evita peças desconectadas da composição modular do GLTF original.

## Validação realizada

Testado em Godot 4.7.2 (projeto declara 4.3), headless e sob Xvfb/Mesa. Para repetir:

```sh
godot --headless --path . --script res://tests/lobby_smoke_test.gd
```

`tests/lobby_smoke_test.gd` verifica carregamento do avatar, câmera de terceira pessoa, joystick, botão CORRER, escala/piso da loja, lojas e colisões; WASD, joystick e sprint; fachadas bloqueando fora das portas; entrada e movimentação para dentro de ambos os comércios; piso interno estável; composição, apoio dos pés e colisão dos bancos; postes verticais. `tests/lobby_touch_test.gd` cobre joystick e controles de toque; `tests/lobby_character_test.gd` valida cabeça, corpo, membros, colisão e câmera do avatar. Captura em [`lobby_preview.png`](lobby_preview.png).

**Não houve teste em aparelho Android nem perfil de FPS/memória.** A colisão trimesh da loja (~138 mil triângulos) e a densidade do BurgerPiz devem ser medidas em hardware-alvo.

## Pendências para próximos marcos

Completar a quadra com mais edifícios verificados; polir interiores (portas com animação, luzes de vitrine); validar em aparelho; medir FPS/memória em Android; expandir a personalização do avatar e as animações; e só então iniciar RP em mundo aberto e rede. Créditos em [`ASSET_CREDITS.md`](ASSET_CREDITS.md).
