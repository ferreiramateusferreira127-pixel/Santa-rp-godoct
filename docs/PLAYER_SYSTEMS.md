# Santa RP — base de dados do jogador

## Estado desta etapa

Foi introduzido `systems/player_profile.gd` como agregado local único para os dados já usados pela economia e para os próximos atributos do personagem. `scripts/lobby_world.gd` conserva temporariamente os nomes de propriedades que seus sistemas existentes já chamam, mas esses acessores encaminham leitura e escrita para o mesmo `PlayerProfile`; isso evita manter um segundo saldo ou inventário paralelo durante a migração gradual.

O perfil reúne identidade e gênero, carteira, banco, nível/experiência, inventário, roupas equipadas, fome, sede, vida, emprego, cooldowns, histórico e IDs de transações. Fome, sede, vida e roupas equipadas são, neste incremento, campos de dados persistentes com valores padrão e validação de faixa. Ainda não há UI de inventário, uso de itens, troca visual de roupa, consumo, decaimento de necessidades ou penalidades; essas funcionalidades devem ser adicionadas em etapas próprias e testadas.

## Salvamento e compatibilidade

O jogo continua usando `user://santa_rp_profile.cfg`. `PlayerProfile.load_from_config()` e `save_to_config()` preservam as chaves anteriores (`money`, `bank_balance`, `items`, emprego e extrato) para que os perfis já existentes continuem legíveis. A leitura também aceita a estrutura antiga com inventário em `[inventory]` e saldo em `[economy]`; a migração de primeira conta permanece controlada por `[profiles] legacy_migrated` no controlador atual.

Os dados são locais ao dispositivo. O perfil e o `ConfigFile` não são uma identidade autenticada nem uma autoridade multiplayer; as operações ainda não são sincronizadas nem validadas por servidor.

## Arquivos e validação

- `systems/player_profile.gd`: estado agregado, limites seguros e serialização para `ConfigFile`.
- `scripts/lobby_world.gd`: compatibilidade com os sistemas existentes do lobby, carregamento, migração e salvamento do perfil.
- `tests/player_profile_test.gd`: round-trip, valores de identidade/necessidades, estado de emprego/inventário e leitura do formato legado.
- Teste headless: `godot --headless --path . -s tests/player_profile_test.gd`.

A estrutura de cidades, cenas e modelos existente foi preservada. Os scripts de movimento/personagem e a cena principal não foram reorganizados nesta etapa.
