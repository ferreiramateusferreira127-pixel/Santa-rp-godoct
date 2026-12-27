# Santa RP — milestone 1: lobby urbano

## Escopo

O lobby 3D aberto de Santa Aurora, Brasil, roda no Godot 4 e cobre a praça e o trecho de rua, com dois comércios que agora podem ser visitados por dentro. Fora do escopo: mapa de mundo aberto, veículos, personagem visual, contas e multiplayer/servidor.

## Composição e coordenadas

A cena procedural está em `scripts/lobby_world.gd`, carregada por `scenes/main.tscn`. O piso-base cobre 120 × 120 m. A rua corre no eixo X, centrada em Z = −5 m (9 m de largura), com asfalto, duas linhas amarelas, faixa de pedestres e bueiros. As calçadas norte (Z −12,5 a −9,5) e sul têm 2,5–3 m. A praça fica ao sul da via, com faixa tátil até a travessia, dois bancos, seis floreiras com jacarandás, luminárias e sinalização “CENTRO”.

| Elemento | Posição/uso atual |
|---|---|
| Jogador | Spawn em (0, 0,08, 10), olhando para as lojas; câmera em primeira pessoa |
| Lanchonete BurgerPiz | Raiz em (−21, 0, −38,44), sem rotação: placa e vitrine voltadas para a rua, frente rente à calçada (Z ≈ −13) |
| Porta da lanchonete | Vão aberto na vitrine em X −20,4 a −18,6; leva ao salão de mesas, balcão e área dos banheiros |
| Loja Zelezares | Raiz em (21, 0, −11,225): vitrine de vidro e porta na calçada norte; teto e piso internos adicionados |
| Porta da loja | Vão aberto em X 22,0 a 23,95 (porta “zara”), com cerca de 1,5 m de área interna livre |
| Estacionamento | Asfalto com vagas marcadas atrás da lanchonete (Z ≈ −44 a −55) |

## Filtragem do BurgerPiz e colisão

O GLB original tem 770 MeshInstances numa cena de ~408 × 27 × 270 m. O lobby mantém visíveis 368 meshes do bloco central da lanchonete e esconde objetos remotos, árvores low-detail, um poste e um adorno periférico. Dois arbustos da frente (em frente à porta) também ficam ocultos para liberar a entrada.

Cada loja tem colisão estática gerada a partir dos próprios triângulos visíveis (ConcavePolygonShape3D): paredes, vitrines de vidro, piso, teto e móveis são sólidos; portas com “door” no nome ficam passáveis. Um “vão de porta” recorta a geometria no ponto de entrada (subdivisão de triângulos grandes até ficar menor que 0,5 m), criando uma abertura limpa mesmo em vidros de face única. Contagem de triângulos de colisão: lanchonete ≈ 35,5 mil; loja ≈ 138 mil. Muros invisíveis nos limites do mundo impedem sair da área.

## Controles

No desktop, `WASD` move, `Shift` corre, setas giram/ajustam a câmera e o botão direito com arraste controla o olhar. No toque, o joystick à esquerda move, arrastar a metade direita olha e o botão `CORRER` ativa o sprint. O FOV é limitado em telas ultrawide (20:9 ou mais), evitando que postes e paredes pareçam inclinados.

## Direção visual, animação e otimização

Renderer **GL Compatibility** mantido. Texturas PBR 1K em asfalto, concreto e jacarandá; céu procedural; sol de tarde com sombras até 48 m. As fachadas importadas projetam sombra; folhas, bancos, luminárias e peças pequenas não. Os interiores têm luz quente sem sombra dinâmica. As jacarandás balançam suavemente (rotação da copa em `scripts/tree_sway.gd`) e as folhas ondulam no shader `foliage_cutout.gdshader`. Os bancos são recentralizados pela caixa delimitadora real e sua colisão acompanha a rotação e as dimensões exatas do modelo.

## Validação realizada

Testado em Godot 4.7.2 (projeto declara 4.3), headless e sob Xvfb/Mesa. Para repetir:

```sh
godot --headless --path . --script res://tests/lobby_smoke_test.gd
```

`tests/lobby_smoke_test.gd` passou com 0 falhas: carregamento de jogador, câmera, joystick, botão CORRER, lojas, colisões e luzes; WASD, joystick e sprint; fachada da lanchonete bloqueando fora da porta e permitindo entrada pela porta; parede/mobiliário interno bloqueando; piso interno estável; vitrine da loja bloqueando e porta acessível; banco bloqueando o jogador; postes verticais. Eventos simulados de toque confirmaram joystick, arraste, liberação, olhar e botão CORRER. Captura em [`lobby_preview.png`](lobby_preview.png).

**Não houve teste em aparelho Android nem perfil de FPS/memória.** A colisão trimesh da loja (~138 mil triângulos) e a densidade do BurgerPiz devem ser medidas em hardware-alvo.

## Pendências para próximos marcos

Completar a quadra com mais edifícios verificados; polir interiores (portas com animação, luzes de vitrine); validar em aparelho; medir FPS/memória em Android; acrescentar avatar e animações; e só então iniciar RP em mundo aberto e rede. Créditos em [`ASSET_CREDITS.md`](ASSET_CREDITS.md).
