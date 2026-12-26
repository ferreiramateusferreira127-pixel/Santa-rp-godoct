# Santa RP — planejamento do lobby

Este documento registra a primeira distribuição espacial dos elementos do lobby. **Não é uma cena final nem significa que os modelos GLB já foram importados.**

## Regras de montagem
- Lobby aberto, com praça e rua; não é terminal de ônibus.
- Cada construção ocupa seu próprio lote.
- Não colocar um modelo dentro de outro, nem deixar fachadas, árvores, bancos ou postes atravessarem construções.
- Manter calçadas livres para circulação.
- Conferir as dimensões reais de cada GLB no Godot antes de finalizar escala e colisões.
- Preferir versões leves para o Android.

## Modelos gratuitos pré-selecionados
Todos os links abaixo indicam modelos GLB com licença CC0 informada nas respectivas páginas. A importação dos arquivos ainda precisa ser concluída.

| Uso planejado | Modelo | Fonte |
|---|---|---|
| Lanchonete / padaria | Brick Bakery Shop | https://mint.gg/free-3d-models/brick-bakery-shop |
| Loja de roupas | Tailor Shop Storefront | https://mint.gg/free-3d-models/tailor-shop-storefront |
| Comércio decorativo | Small Retail Shop Building | https://mint.gg/free-3d-models/small-retail-shop-building |
| Banco da praça | Park Bench | https://mint.gg/free-3d-models/park-bench |
| Rua / base viária | Asphalt Road Segment | https://mint.gg/free-3d-models/asphalt-road-segment |

## Distribuição inicial (coordenadas de referência)
As posições abaixo são centros de lotes separados, não posições finais dos meshes. A escala e a orientação serão conferidas após importar cada GLB.

- Lanchonete: X = -24, Z = -12
- Loja de roupas: X = 0, Z = -12
- Loja decorativa: X = 24, Z = -12
- Eixo da rua: Z = 0
- Praça aberta: X = 0, Z = 22
- Banco da praça: X = 0, Z = 18

## Verificação antes de aprovar
1. Importar o GLB e conferir a caixa delimitadora.
2. Ajustar escala uniformemente, sem deformar o modelo.
3. Reservar espaço entre as caixas delimitadoras dos prédios.
4. Conferir se nenhum objeto invade a rua, a calçada ou outro lote.
5. Testar no renderer mobile do Godot e reduzir detalhes se necessário.

## Estado atual
A estrutura inicial do projeto e a cena principal estão no repositório. Os modelos desta lista foram pesquisados e selecionados, mas os arquivos binários ainda não foram adicionados ao projeto. Não marcar o lobby como concluído até que os GLBs sejam importados e testados.
