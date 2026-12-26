# Maré de Lendas

Jogo de pesca, exploração e coleção para **Roblox**, pensado primeiro para **celular** (também roda em PC e controle).

![Peixes do jogo](docs/imagens/peixes.png)

## Objetivo

O jogador começa como pescador novato no **Porto Maré Baixa**. Ele pesca, descobre espécies, guarda as melhores, vende o resto e usa as moedas para melhorar vara, isca e barco, até alcançar mares mais perigosos e criaturas lendárias.

> Explorar → pescar → vender ou guardar → melhorar → alcançar um mar novo → buscar capturas mais raras.

O que o jogo precisa entregar:

- **Entender na hora** que dá para pescar, guardar para a coleção e vender o que sobra para evoluir.
- **Cada captura surpreende:** espécie, tamanho, peso e categoria importam.
- **Momentos épicos:** a captura mítica é um evento raro e cinematográfico.
- **Sensação dupla:** aconchegante de dia, misterioso à noite e na tempestade.

O design completo está em [docs/DESIGN.md](docs/DESIGN.md). Onde ele diverge do jogo (fórmula de preço, números do minijogo, categoria Mítico), vale o que está no código.

## Estado atual (26/12/2026)

**Em desenvolvimento.** O ciclo pescar → guardar → vender já funciona no Studio. Falta onde gastar as moedas.

| Sistema | Situação |
|---|---|
| Mapa do Mar da Vila, rota e Recife Solar | Feito |
| Pesca completa (lançar, fisgar, lutar, capturar) | Feito |
| 15 espécies em 3D, animadas | Feito |
| Cena de captura mítica | Feito |
| Bolsa, Fishdex e Mercado | Feito |
| Salvamento de progresso | Código pronto, falta testar com o DataStore real |
| Barcos | Navegação básica |
| Varas e iscas | Modelos prontos, falta a loja |
| NPCs | Parados; só o Nilo tem função |
| Missões, minimapa, compra de barcos | Não começado |

## O que já foi feito

### Mundo

![Ilha Coralina](docs/imagens/mapa.jpg)

- Porto Maré Baixa, Ilha Coralina, ilhotas, recifes, naufrágio, cavernas e farol.
- Destinos futuros visíveis no horizonte.
- Dia e noite, clima (limpo, nublado, chuva, neblina, tempestade) e luz por região.
- Zonas de pesca, de perigo e de evento já marcadas no mapa.
- Bandeirinhas que balançam com o vento, mais fortes na tempestade.

### Pesca
- Lançamento com mira e força, boia, beliscada, fisgada e luta de tensão.
- Toque, teclado e controle.
- Sorteio no servidor por mar, hora, clima, profundidade, isca e vara.
- Categorias do exemplar: Normal, Grande, Gigante, Troféu, Lendário e Mítico.
- Apresentação diferente por raridade. Mítico com chance-base de 1 em 1.000.000, condições próprias e proteção contra azar.
- Opção de reduzir efeitos e de pular a cena mítica.

### Coleção e economia
- **Bolsa de Pesca:** peixe individual, filtros, ordenação, favorito, proteção e 300 vagas.
- **Fishdex:** silhuetas, modelo girando, recordes pessoais e globais. O registro fica mesmo depois da venda.
- **Mercado do Nilo:** venda por seleção ou em lote, com confirmação extra para peixes especiais.
- Preço = base × raridade × categoria × peso × tamanho, tudo em `EconomyConfig`.
- Venda só no servidor, com proteção contra venda dupla, peixe falso e venda a distância.

| Bolsa | Fishdex | Mercado |
|---|---|---|
| ![Bolsa](docs/imagens/bolsa.jpg) | ![Fishdex](docs/imagens/fishdex.jpg) | ![Mercado](docs/imagens/mercado.jpg) |

## O que falta concluir

Partes que já existem, mas estão incompletas:

- [ ] Testar o salvamento com o DataStore real (ligar *Game Settings > Security > Enable Studio Access to API Services*).
- [ ] Testar em celular de verdade: toque, leitura e desempenho.
- [ ] Testar com vários jogadores ao mesmo tempo.
- [ ] Dar vida aos NPCs. **É o próximo passo.**
- [ ] Abrir a loja de varas e iscas da Bia. Hoje elas aparecem como "em breve".
- [ ] Fazer vara e isca trocarem de verdade no jogo depois da compra.
- [ ] Mostrar no aquário os peixes marcados com "Exibir no aquário". Hoje só fica marcado.
- [ ] Usar o XP de pescador. Ele já é salvo, mas não há níveis nem recompensas.
- [ ] Equilibrar os preços e o ganho por hora com testes reais.
- [ ] Rugido próprio para a criatura mítica (hoje usa som da biblioteca do Roblox).
- [ ] Dar nome à experiência no Roblox e publicar.

## O que falta adicionar

Previsto no documento de design para a **primeira versão**:

- [ ] Missões principais, começando pelo tutorial do Capitão Dário.
- [ ] Oficina da Luma: comprar e melhorar barcos.
- [ ] Integridade e combustível do barco, com punição leve ao falhar no mar.
- [ ] Minimapa com névoa nas áreas não visitadas.
- [ ] Pódio e ranking de maiores capturas no porto.
- [ ] Mais espécies: 15 prontas, meta de 25 a 40.
- [ ] Evento lendário em três fases no Recife Solar.
- [ ] Modo fácil da pesca e tutorial.

Previsto para **depois do lançamento**:

- [ ] Mangue Nebuloso, Mar Glacial, Mar Vulcânico e Oceano Abissal.
- [ ] Variantes de peixe (dourado, albino, elemental etc.).
- [ ] Pedidos diários, contratos semanais e missões ocultas.
- [ ] Temporadas com Hall da Fama.
- [ ] Trocas entre jogadores.

## Monetização

O jogo vai ter Robux, com **gamepasses baratas**: a ideia é muita gente comprar, não poucos pagando caro. Para o lançamento:

| Gamepass | O que faz | Preço inicial |
|---|---|---|
| Vender de qualquer lugar | Abre o mercado sem voltar ao porto | 79 Robux |
| Bolsa Gigante | De 300 para 600 peixes | 49 Robux |
| Pacote de Visuais | Skins de vara, boia e rastro da linha | 59 Robux |

Chance de Mítico e vantagem no ranking não serão vendidas. Os passes ainda não foram criados.

## Decisões em aberto

- [ ] Data e escopo do lançamento.
- [ ] Quem mais participa do projeto e com qual função.
- [ ] Licença do código e da arte. Sem uma licença definida, os direitos continuam reservados.

## Estrutura do repositório

```text
jogo/
  scripts/       código Luau, na mesma árvore do Studio
  instancias/    mapa, modelos, telas e remotes em .rbxm
arte/
  modelos/       kits 3D, texturas e ícones
  peixes/        cada espécie com .blend, .glb, textura e ícone
  blender-scripts/  scripts Python que geram os modelos
docs/            documento de design e imagens
```

Nos scripts, `.server.lua` é Script, `.client.lua` é LocalScript e `.lua` é ModuleScript.

| Quero mudar... | Arquivo |
|---|---|
| Preços | `Shared/EconomyConfig` |
| Espécies e chances | `Shared/FishDatabase` |
| Dificuldade da pesca | `Shared/FishingConfig` |
| Bolsa, proteção e aquário | `Shared/InventoryConfig` |
| Clima, horário e zonas | `Shared/Config/WorldConfig` |

## Como remontar no Studio

O jogo oficial é o lugar salvo no Roblox. **Este repositório é uma cópia exportada da versão 50 e não sincroniza sozinho.** A remontagem abaixo ainda não foi testada do zero.

1. Abra um Baseplate vazio e apague a Baseplate.
2. Insira os `.rbxm` de `jogo/instancias` (botão direito > *Insert from File*):
   - `Mapa_World` e `Workspace_outros` em **Workspace**;
   - `Assets` e `Remotes` em **ReplicatedStorage**;
   - `StarterGui`, `StarterPack` e `Lighting` nos serviços de mesmo nome.
3. Recrie os scripts de `jogo/scripts` nas mesmas pastas. No Windows ou Mac, o [Rojo](https://rojo.space) pode ajudar.
4. O relevo não vai no `.rbxm`. No modo de edição, rode na Command Bar:
   ```lua
   require(game.ServerStorage.WorldBuilder.TerrainGen:Clone()).run()
   ```

Os modelos e imagens usam IDs da conta que fez o upload. Em outra conta, pode ser preciso enviar os arquivos de `arte/` de novo e trocar os IDs.

## Testes no Studio

O painel **TESTE** só aparece no Studio. Ele força raridades, espécies e tamanhos, dá peixes e zera o perfil.
