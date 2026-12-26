# Santa RP — organização dos modelos do lobby

## Estado confirmado no repositório

Os dois modelos GLB abaixo foram enviados para `assets/modelos/` e já estão referenciados na cena principal `scenes/main.tscn`:

| Arquivo | Uso inicial na cena | Posição atual |
|---|---|---|
| `lanchonete_burgerpiz.glb` | Lanchonete BurgerPiz | X = -14, Z = -12 |
| `fachada_comercial.glb` | Fachada de comércio | X = 14, Z = -12 |

Os dois arquivos são grandes (aproximadamente 11,4 MiB e 15,4 MiB). O desempenho no Android e a qualidade visual ainda precisam ser testados no Godot.

## Regras de montagem

- Lobby aberto, com praça e rua; não é terminal de ônibus.
- Cada construção deve ocupar seu próprio lote.
- Não colocar um modelo dentro de outro nem deixar fachadas, árvores, bancos ou postes atravessarem construções.
- Manter rua e calçadas livres para circulação.
- Conferir dimensões reais, escala, orientação e origem dos modelos no Godot antes de aprovar as posições.
- Não declarar o lobby concluído antes de testar a cena no Godot.

## O que ainda falta no lobby

- Um modelo separado para a loja de roupas.
- Um modelo separado para o comércio decorativo.
- Rua, calçadas, praça, iluminação, vegetação e mobiliário urbano.
- Revisão de colisões e desempenho mobile.

## Organização dos arquivos

Os modelos devem permanecer em `assets/modelos/`. Cópias duplicadas que estavam na raiz do repositório foram removidas; a cena usa os arquivos da pasta correta.

## Próxima verificação

Abrir `scenes/main.tscn` no Godot 4, confirmar que os dois GLBs importam sem erro, conferir as caixas delimitadoras e só então ajustar escala e posições finais. As posições atuais são provisórias e não comprovam, por si só, que os modelos não se sobrepõem.
