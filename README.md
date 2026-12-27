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

## Estado atual (27/12/2026)

**Em desenvolvimento.** O caminho do **Porto Maré Baixa até a Ilha Coralina** já funciona no Studio, do tutorial até a última missão de Coralina. Os outros mares estão só configurados.

| Sistema | Situação |
|---|---|
| Mapa do Mar da Vila, rota e Recife Solar | Feito |
| Pesca completa (lançar, fisgar, lutar, capturar) | Feito |
| 15 espécies em 3D, animadas | Feito |
| Cena de captura mítica | Feito |
| Bolsa, Fishdex e Mercado | Feito |
| Salvamento de progresso | Código pronto, falta testar com o DataStore real |
| Tutorial em 3 etapas, com a primeira pesca ensinada passo a passo | Feito |
| NPCs e lojas (varas, iscas, peixes, estaleiro) | Feito |
| Missões principais do Porto, secundárias e diárias | Feito |
| Lancha Coral, rota até Coralina e viagem rápida | Feito |
| 6 barcos e 6 varas com modelo, efeitos e vitrine 3D próprios | Feito |
| Marina Pessoal com a coleção de barcos | Feito |
| 4 missões principais da Ilha Coralina, com conversas e guia | Feito |
| Próximas ilhas (Vila do Breu em diante) | Só configurado |
| Minimapa | Não começado |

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

### Tutorial, NPCs e missões
- **Tutorial:** pegar a vara com o Capitão Dário, pescar o primeiro peixe e vender ao Nilo. Continua de onde parou.
- **Primeira pesca guiada:** ensina a lançar, fisgar, segurar e soltar, uma instrução por vez. O primeiro peixe é mais calmo e, se perder a fisgada, ele morde de novo.
- **Objetivo sempre visível:** cartão na tela, seta na borda e um marcador com distância. Tocar no cartão mostra uma linha curta até o destino por alguns segundos.
- **Personagens próprios:** todos os 9 NPCs têm modelo, textura e gestos feitos para o jogo.
- **NPCs do Porto:** Capitão Dário (varas), Nilo (compra peixes), Velha Mara (missões), Luma (estaleiro), Coral (iscas) e Tomé (museu e Fishdex).
- **NPCs da Ilha Coralina:** Kai (compra peixes), Jonas (barcos) e Nalu (iscas).
- **Missões:** 3 principais no Porto, 4 na Ilha Coralina, 4 secundárias e 3 pedidos por dia. O servidor paga cada prêmio uma única vez.

![NPCs do Porto Maré Baixa](docs/imagens/npcs.jpg)

![Kai, Nalu, Seu Jonas e Tomé](docs/imagens/npcs-coralina.jpg)

**Missões da Ilha Coralina**

| Missão | Com quem | O que fazer |
|---|---|---|
| Boas-vindas do Recife | Kai | Pescar 5 peixes do Recife Solar e vender a ele |
| Cores do Recife | Nalu | Registrar borboleta, papagaio e cavalo-marinho |
| Noite no Recife | Kai | Pescar uma enguia-neon à noite |
| O Gigante do Coral | Seu Jonas | Ir de barco à água funda e pescar o tubarão-de-coral |

Com a missão aberta, o peixe pedido aparece mais, e a chance sobe a cada peixe diferente que vier. Vender a outro NPC não conta para o Kai. O NPC já coloca a isca certa no anzol.

| Fisgada no tutorial | Luta no tutorial |
|---|---|
| ![Fisgada](docs/imagens/tutorial-fisgada.jpg) | ![Luta](docs/imagens/tutorial-luta.jpg) |

### Barcos e varas

![Marina Pessoal com os seis barcos](docs/imagens/marina.jpg)

Cada nível tem silhueta própria, não é troca de cor. Os barcos têm hélice, leme e velas que se mexem, espuma, lanternas à noite e colisor simples.

| Barco | Vara | Marca registrada do barco |
|---|---|---|
| Bote de Madeira | Vara de Bambu | Remo, caixa térmica e lanterninha |
| Lancha Coral | Vara de Fibra Coral | Pintura de peixe tropical e motor de popa |
| Cortador Nebuloso | Vara Nebulosa | Farol que atravessa a neblina |
| Quebra-Gelo Aurora | Vara Glacial | Proa de aço; balança pouco na tempestade |
| Galeão da Cinza | Vara Vulcânica | Navio grande com caldeira e magma |
| Submarino Abissal | Vara Abissal | Mergulha até 22 studs, com sonar |

Só o Bote, a Lancha e as duas primeiras varas podem ser obtidos hoje no Porto; a Vara Nebulosa libera ao descobrir a Ilha Coralina. O resto já funciona no Studio pelos testes, mas espera as próximas ilhas.

| Modelos | Galeão à noite | Submarino mergulhando |
|---|---|---|
| ![Barcos](docs/imagens/barcos.jpg) | ![Galeão](docs/imagens/galeao-noite.jpg) | ![Submarino](docs/imagens/submarino-mergulho.jpg) |

![Carretilhas das seis varas](docs/imagens/varas.jpg)

**Magia das varas.** Cada vara reage parada, mirando, lançando, quando o anzol cai na água e na fisgada, e o efeito cresce com o nível: o Bambu só solta gotinhas; a Fibra Coral deixa um rastro turquesa; a Nebulosa tem vagalumes rondando a lanterna; a Glacial solta neve e cristais; a Vulcânica cospe fogo pelos escapamentos; e a Abissal tem luzes em espiral, sonar e raios. Tudo fica em `Shared/Modules/RodFX`, só no cliente, respeita o modo leve do botão FX e desliga longe da câmera.

![Efeitos das varas no lançamento e na fisgada](docs/imagens/varas-efeitos.jpg)

- **Loja e estaleiro:** modelo 3D girando, comparação com o que está em uso e escolha de usar agora ou depois.
- **Marina Pessoal:** todo barco conquistado fica ancorado lá.
- **A bordo:** sentar é por botão, então dá para pescar de pé no convés.

### Ilhas e rotas
- O Bote de Madeira é grátis. A **Lancha Coral** custa 8.000 moedas e só libera depois das 3 missões principais.
- Rota sem parede invisível: a correnteza devolve quem vai com o barco errado.
- **Jornada das Ilhas:** mostra onde você está, o que falta e a viagem rápida para ilhas já descobertas.

| Missões | Estaleiro | Jornada das Ilhas |
|---|---|---|
| ![Missões](docs/imagens/missoes.jpg) | ![Estaleiro](docs/imagens/estaleiro.jpg) | ![Jornada](docs/imagens/jornada.jpg) |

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
- [ ] Abrir a Vila do Breu, a próxima ilha. Hoje a jornada termina ao concluir a Ilha Coralina.
- [ ] Fazer o tamanho do barco valer: hoje a capacidade não aumenta a Bolsa.
- [ ] Mostrar no aquário os peixes marcados com "Exibir no aquário". Hoje só fica marcado.
- [ ] Usar o XP de pescador. Ele já é salvo, mas não há níveis nem recompensas.
- [ ] Equilibrar os preços com testes reais. Pela simulação, juntar as 8.000 moedas da Lancha leva de 165 a 200 capturas, além dos prêmios das missões.
- [ ] Rugido próprio para a criatura mítica (hoje usa som da biblioteca do Roblox).
- [ ] Dar nome à experiência no Roblox e publicar.

## O que falta adicionar

Previsto no documento de design para a **primeira versão**:

- [ ] Oficina da Luma: melhorar barcos.
- [ ] Integridade e combustível do barco, com punição leve ao falhar no mar.
- [ ] Minimapa com névoa nas áreas não visitadas.
- [ ] Pódio e ranking de maiores capturas no porto.
- [ ] Mais espécies: 15 prontas, meta de 25 a 40.
- [ ] Evento lendário em três fases no Recife Solar.
- [ ] Modo fácil da pesca.

Previsto para **depois do lançamento**:

- [ ] Mangue Nebuloso, Mar Glacial, Mar Vulcânico e Oceano Abissal.
- [ ] Variantes de peixe (dourado, albino, elemental etc.).
- [ ] Contratos semanais e missões ocultas.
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
  npcs/          os 5 NPCs do Porto com .blend, .glb e textura
  naval/         os 6 barcos e as 6 varas com .blend, .glb e textura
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
| Varas e iscas à venda | `Shared/LojaConfig` |
| Barcos, ilhas e rotas | `Shared/BoatConfig` |
| Missões e prêmios | `Shared/QuestConfig` |
| NPCs e falas | `Shared/NPCConfig` |
| Tutorial | `Shared/TutorialConfig` |
| Bolsa, proteção e aquário | `Shared/InventoryConfig` |
| Clima, horário e zonas | `Shared/Config/WorldConfig` |

## Como remontar no Studio

O jogo oficial é o lugar salvo no Roblox. **Este repositório é uma cópia exportada da versão 80 e não sincroniza sozinho.** A remontagem abaixo ainda não foi testada do zero.

1. Abra um Baseplate vazio e apague a Baseplate.
2. Insira os `.rbxm` de `jogo/instancias` (botão direito > *Insert from File*):
   - `Mapa_World` e `Workspace_outros` em **Workspace**;
   - `Assets` e `Remotes` em **ReplicatedStorage**;
   - `NPCs_PortoMareBaixa` em **Workspace > World > Islands > PortoMareBaixa**, no lugar da pasta `NPCs` que vem no mapa (ela é antiga); `VaraDoDario` vai em `Objetos`;
   - `NPCs_IlhaCoralina_e_Tome`: a pasta `NPCs` vai em **IlhaCoralina** e `TomeColecionador` em **PortoMareBaixa > NPCs**, no lugar dos antigos;
   - `Barcos`: a pasta `Boats` vai em **ServerStorage > Assets** e `BoatPreview` em **ReplicatedStorage > Assets**;
   - `Varas` em **ReplicatedStorage > Assets > FishingGear**, no lugar da pasta `Rods` antiga;
   - `Mundo_Barcos_e_Vitrine`: `Boats` em **Workspace > World** e `MostruarioVaras` em **PortoMareBaixa**, no lugar das antigas;
   - `StarterGui` e `Lighting` nos serviços de mesmo nome.
3. Recrie os scripts de `jogo/scripts` nas mesmas pastas. No Windows ou Mac, o [Rojo](https://rojo.space) pode ajudar.
4. O relevo não vai no `.rbxm`. No modo de edição, rode na Command Bar:
   ```lua
   require(game.ServerStorage.WorldBuilder.TerrainGen:Clone()).run()
   ```

Os modelos e imagens usam IDs da conta que fez o upload. Em outra conta, pode ser preciso enviar os arquivos de `arte/` de novo e trocar os IDs.

## Testes no Studio

O painel **TESTE** só aparece no Studio. Ele força raridades, espécies e tamanhos, dá peixes e moedas, cumpre missões e zera o perfil.
