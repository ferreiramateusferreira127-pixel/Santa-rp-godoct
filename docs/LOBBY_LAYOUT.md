# Santa RP — milestone 1: lobby urbano

## Escopo

O lobby 3D aberto de Santa Aurora, Brasil, roda no Godot 4 e cobre a praça e o trecho de rua. A lanchonete e a boutique podem ser visitadas por dentro; loja de armas, mercado, farmácia e oficina são fachadas decorativas sem funcionamento ou interação. Inclui um personagem humanoide 3D realista, rigado e animado, com câmera em terceira pessoa. Fora do escopo: mapa de mundo aberto, veículos, contas e multiplayer/servidor.

## Composição e coordenadas

A cena procedural está em `scripts/lobby_world.gd`, carregada por `scenes/main.tscn`. O piso-base cobre 120 × 120 m. A rua corre no eixo X, centrada em Z = −5 m (9 m de largura), com asfalto, duas linhas amarelas, faixa de pedestres e bueiros. As calçadas norte (Z −12,5 a −9,5) e sul têm 2,5–3 m. A praça fica ao sul da via, com faixa tátil até a travessia, dois bancos, seis floreiras com jacarandás, luminárias e sinalização “CENTRO”. O cenário próximo do BurgerPiz agora mantém árvores, folhagem, postes e edifícios/objetos 3D dentro dos limites do lobby, sem usar os objetos remotos do GLB.

| Elemento | Posição/uso atual |
|---|---|
| Jogador | Modelo GLB humanoide realista em `assets/modelos/avatar_santa_rp_animated.glb`, com esqueleto bípede e caminhada; em (0, 0,08, 10), olhando para as lojas, com câmera em terceira pessoa e braço de proteção contra paredes |
| Lanchonete BurgerPiz | Raiz em (−21, 0, −38,44), sem rotação: placa e vitrine voltadas para a rua, frente rente à calçada (Z ≈ −13) |
| Porta da lanchonete | Vão aberto na vitrine em X −20,4 a −18,6; leva ao salão de mesas, balcão e área dos banheiros |
| Modas Santa Aurora | Boutique procedural própria, centrada em (21, 0, −20), com 22 × 14 m, fachada de vidro, toldo, letreiro e salão com araras, roupas 3D, expositores, caixa e provadores |
| Entrada da boutique | Vão central frontal de 5,5 m, voltado para +Z/rua; vitrines, laterais e fundo bloqueiam a passagem; corredor central interno fica livre |
| Loja de armas, mercado, farmácia e oficina | Fachadas cenográficas estáticas ao longo dos lados da rua; têm letreiros e vitrines, mas não têm interior acessível, estoque, menus ou interação |
| Estacionamento | Asfalto com vagas marcadas atrás da lanchonete (Z ≈ −44 a −55) |

## Filtragem do BurgerPiz e colisão

O GLB original tem 770 MeshInstances numa cena de ~408 × 27 × 270 m. O lobby agora mantém visíveis os meshes próximos a Santa Aurora, dentro de ±58 m, incluindo árvores, folhagem, luminárias e construções próximas, e oculta o cenário remoto. Os componentes em torno da lanchonete permanecem visíveis; um adorno periférico e os arbustos diante da entrada ficam ocultos. Malhas decorativas não geram colisão nem sombras dinâmicas caras; a colisão da BurgerPiz continua restrita à construção e ao mobiliário.

A lanchonete mantém colisão estática trimesh, com recorte de porta e colisão para seu interior. A boutique usa colisores estruturais simples, paredes laterais e do fundo e painéis da vitrine; sua entrada central permanece aberta e a colisão não recobre a loja inteira com triângulos. As quatro fachadas extras são bloqueadas por colisores simples e não oferecem entradas. Muros invisíveis nos limites do mundo impedem sair da área.

## Controles

No desktop, `WASD` move, `Shift` corre, setas giram/ajustam a câmera e o botão direito com arraste controla o olhar. No toque, o joystick captura o dedo que o iniciou globalmente até a soltura, inclusive fora do controle; o eixo suporta as quatro direções e diagonais, ignora dedos secundários sobrepostos e limpa ao perder foco. Arrastes iniciados do lado direito giram o personagem e a câmera; gestos que começam à esquerda não mudam de função ao cruzar a tela. O botão `CORRER` conserva o ícone de corrida e ativa o sprint. O GLB traz rig humanoide e animação `walk` em loop; a caminhada toca enquanto o jogador se move e pausa em uma pose relaxada quando para. O FOV é limitado em telas ultrawide (20:9 ou mais), evitando que postes e paredes pareçam inclinados.

## Direção visual, animação e otimização

Renderer **GL Compatibility** mantido. Texturas PBR 1K em asfalto, concreto e jacarandá; céu procedural; sol de tarde com sombras até 48 m. Fachadas da lanchonete projetam sombra; folhas, bancos, luminárias e peças pequenas não. Os interiores têm luz quente sem sombra dinâmica. As jacarandás balançam suavemente (rotação da copa em `scripts/tree_sway.gd`) e as folhas ondulam no shader `foliage_cutout.gdshader`. Os dois bancos da praça usam ripas de madeira e armações metálicas montadas explicitamente no lobby, com pés no chão e colisão de bloqueio; isso evita peças desconectadas da composição modular do GLTF original.

## Validação realizada

Testado em Godot 4.7.2 (projeto declara 4.3), headless e sob Xvfb/Mesa. Para repetir:

```sh
godot --headless --path . --script res://tests/lobby_smoke_test.gd
```

`tests/lobby_smoke_test.gd` verifica avatar, câmera, lojas e colisões; movimento, corrida, entradas acessíveis, cenário com vegetação, bancos e postes. `tests/lobby_touch_test.gd` envia eventos pelo Viewport e cobre captura e soltura fora, multitouch, quatro direções, diagonal, olhar da câmera e foco; `tests/lobby_character_test.gd` valida corpo, rig, caminhada, colisão e câmera. Captura em [`lobby_preview.png`](lobby_preview.png).

**Não houve teste em aparelho Android nem perfil de FPS/memória.** O desempenho do cenário mais completo ainda deve ser medido em hardware-alvo.

## Pendências para próximos marcos

Completar a quadra com mais edifícios verificados; polir interiores (portas com animação, luzes de vitrine); validar em aparelho; medir FPS/memória em Android; expandir a personalização do avatar e as animações; e só então iniciar RP em mundo aberto e rede. Créditos em [`ASSET_CREDITS.md`](ASSET_CREDITS.md).
