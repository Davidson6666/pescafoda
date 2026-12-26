Documento de Design do Jogo — Versão 2

*Um jogo de pesca, exploração e coleção para Roblox, pensado primeiro
para celular*

# Histórico de alterações

Esta versão corrige inconsistências da versão 1 e completa a
especificação do minijogo de pesca.

| **Item**               | **Versão 1**                                           | **Versão 2**                                                       |
|------------------------|--------------------------------------------------------|--------------------------------------------------------------------|
| Plataforma principal   | Não definida                                           | Celular, com controles por toque e uso com uma mão                 |
| Faixas de exemplar     | A seção 13 citava quatro faixas; a seção 4 tinha cinco | Cinco faixas oficiais: Normal, Grande, Gigante, Troféu e Lendário  |
| Lendário               | Item raro de inventário                                | Evento visível no mar, com três fases                              |
| Minijogo de pesca      | Descrito em uma frase                                  | Especificação completa (seção 3), com valores iniciais para testar |
| Fórmula de valor       | Bônus de peso e de tamanho separados                   | Valor-base da espécie × multiplicador da faixa                     |
| Economia               | Sem metas de ganho                                     | Metas de ganho por hora e por mar (seção 12)                       |
| Trocas entre jogadores | Incluídas na economia                                  | Pós-lançamento                                                     |

# 1. Visão do jogo

Maré de Lendas é um jogo de pesca e aventura para Roblox em que o
jogador começa como um pescador novato numa vila costeira. Ao pescar,
vender, colecionar e bater recordes, ele melhora seu barco e equipamento
para atravessar mares mais perigosos, descobrir ilhas e encontrar
criaturas cada vez mais raras.

A experiência deve equilibrar dois climas: aconchegante e relaxante
durante o dia; misteriosa, tensa e recompensadora à noite. O jogador
pode pescar sem pressa perto do porto ou se arriscar em alto-mar atrás
de capturas épicas e lendárias.

## Pilares de experiência

- **Pesca que surpreende a cada captura:** espécie, tamanho, peso e
  faixa do exemplar importam.

- **Exploração com propósito:** cada ilha é uma base segura, com NPCs,
  missões e lojas próprias.

- **Progressão visível:** novas varas, iscas e barcos permitem alcançar
  áreas antes inacessíveis.

- **Competição acessível:** qualquer jogador pode tentar superar seu
  recorde e entrar nos rankings.

- **Descoberta social:** eventos, tempestades e criaturas lendárias
  criam histórias compartilhadas.

## Público e plataforma

**Plataforma principal: celular.** Toda a interação deve funcionar com
toque, arrastar e segurar, em uma mão, com botões grandes. PC e console
são bem-vindos, mas o desenho parte do celular.

Público principal: jogadores de Roblox que gostam de coleção, progressão
contínua, exploração leve e competição amigável. A sessão curta deve ser
útil (pescar alguns peixes e vender já gera avanço), enquanto as sessões
longas abrem espaço para expedições de alto risco.

# 2. Loop principal

Explorar → pescar → vender ou guardar → melhorar → alcançar um mar novo
→ buscar capturas mais raras.

O jogador sempre tem três motivos claros para continuar pescando: ganhar
moedas para progredir, descobrir espécies para o Fishdex e tentar obter
um exemplar maior, mais pesado ou mais raro que os anteriores.

| **Ação**          | **Recompensa imediata**                       | **Recompensa de longo prazo**           |
|-------------------|-----------------------------------------------|-----------------------------------------|
| Pescar            | Peixe, moedas potenciais, animação de captura | Registro no Fishdex e chance de recorde |
| Vender            | Moedas                                        | Recursos para barcos e equipamento      |
| Guardar           | Exposição no aquário                          | Coleção, troféus e progresso de museu   |
| Fazer missões     | Moedas, iscas e itens                         | Lojas, upgrades e próxima região        |
| Explorar alto-mar | Peixes melhores e eventos                     | Acesso a lendários e ranking            |

# 3. Minijogo de pesca

A pesca deve ser simples de aprender e difícil de dominar. Este capítulo
define o minijogo com regras e valores iniciais. Os números são **pontos
de partida para testar no protótipo**: devem ser ajustados com dados de
teste, não por suposição.

## 3.1 Fluxo de uma pescaria

1\. **Escolher o ponto:** recife, cardume, sombra, redemoinho ou águas
profundas. Cada ponto muda as espécies que podem morder.

2\. **Lançar e esperar:** a espera dura de 5 a 20 segundos e fica mais
curta com isca ativa.

3\. **Mordida:** a tela vibra e aparece o sinal de toque.

4\. **Fisgar:** toque dentro da janela de fisgada.

5\. **Disputa:** o minijogo de tensão (3.3 a 3.4).

6\. **Resultado:** captura seguida de revelação (3.6), ou falha (3.5).

## 3.2 Controles no celular

- Um toque para fisgar. Não há gesto de toque duplo nem botões pequenos.

- Segurar a tela recolhe a linha e aumenta a tensão. Soltar deixa a
  linha afrouxar.

- Todas as ações ficam na metade inferior da tela, ao alcance do polegar
  em uma mão.

- Área de toque de no mínimo 48 pt, com espaço entre botões.

- Vibração para fisgada e tensão alta, desligável nas configurações.

## 3.3 Barra de tensão

Enquanto a disputa dura, a tensão fica entre 0 e 100. Quando o jogador
segura a tela, a tensão sobe. Quando solta, ela desce. O progresso da
captura só avança com a tensão dentro da zona segura. Se a tensão chegar
a 100, a linha arrebenta.

| **Parâmetro**          | **Valor inicial**          | **Observação**                                    |
|------------------------|----------------------------|---------------------------------------------------|
| Janela de fisgada      | 0,35 s                     | Modo fácil: 0,5 s                                 |
| Zona segura            | 40 a 60                    | +2 por nível de vara; modo fácil: +5              |
| Tensão ao segurar      | +22 por segundo            | Subida constante enquanto a tela está pressionada |
| Tensão ao soltar       | −18 por segundo            | Descida constante                                 |
| Progresso na zona      | +22 por segundo            | Só avança com a tensão dentro da zona             |
| Progresso fora da zona | −8 por segundo             | Nunca fica abaixo de zero                         |
| Puxão                  | +25 de tensão, instantâneo | Frequência depende da raridade (3.4)              |
| Falha por tensão       | 100                        | Linha arrebenta                                   |

## 3.4 Comportamento por raridade

A deriva é o quanto a zona segura se desloca ao longo do tempo. Quanto
mais rápida, mais o jogador precisa reagir.

| **Raridade** | **Duração alvo** | **Progresso necessário** | **Deriva**              | **Puxões** | **Tempo limite** |
|--------------|------------------|--------------------------|-------------------------|------------|------------------|
| Comum        | 3 a 5 s          | 60                       | Lenta                   | 1          | 15 s             |
| Incomum      | 4 a 7 s          | 70                       | Lenta                   | 2          | 15 s             |
| Raro         | 8 a 12 s         | 100                      | Média                   | 3          | 20 s             |
| Épico        | 12 a 15 s        | 120                      | Rápida; muda de direção | 4          | 25 s             |
| Lendário     | 15 a 25 s        | Três fases (3.7)         | Variável                | 5 ou mais  | 40 s por fase    |

## 3.5 Falha

- A falha acontece quando a tensão chega a 100 (a linha arrebenta) ou
  quando o tempo limite acaba. O peixe escapa e nenhuma moeda é ganha.

- A falha ainda dá 10% do XP da captura, para que a tentativa não pareça
  tempo perdido.

- O jogador pode lançar de novo depois de 3 segundos.

- Um lendário que escapa volta à mesma área depois de 10 minutos.

- Não há perda de item na falha de pesca. A punição de verdade fica no
  mar aberto (seção 5).

## 3.6 Captura e revelação

Ao chegar a 100% de progresso, o peixe é recolhido. Toda captura usa uma
pequena animação: a câmera se aproxima, o personagem ergue o peixe e a
interface revela seus atributos. Capturas épicas e lendárias, troféus e
novos recordes recebem animação e som próprios.

Exemplo: PEIXE CAPTURADO! Raia Dourada \| 1,86 m \| 42,7 kg \| Raro \|
Novo recorde pessoal

## 3.7 Lendário em três fases

- **Fase 1, Rastro:** o barco segue a sombra no mapa. Arraste o barco
  para manter a sombra dentro do cone de visão por 10 segundos. Não há
  tensão nesta fase.

- **Fase 2, Combate:** a zona segura fica entre 45 e 55, a tensão começa
  em 30 e há um puxão a cada 2 segundos.

- **Fase 3, Captura final:** segure até chegar a 200 de progresso. Se a
  tensão chegar a 100, a criatura foge.

## 3.8 Nível de pescador

- XP por captura = XP-base da espécie × multiplicador da faixa (seção
  4).

- Para subir de nível, o jogador precisa de 100 × nível atual em XP.

- A cada 5 níveis, a zona segura cresce 1 ponto (até +4) e o jogador
  recebe uma recompensa: isca, título ou cosmético.

## 3.9 Acessibilidade

- Modo fácil: janela de fisgada de 0,5 s, zona segura +5 e puxões 30%
  mais fracos.

- Todo estado importante aparece também em texto e ícone, não só em cor
  ou vibração.

- Tela de tutorial com um peixe comum, sem tempo limite nas primeiras
  três capturas.

## 3.10 Critérios para aprovar o protótipo

| **Métrica**                                           | **Meta**                  |
|-------------------------------------------------------|---------------------------|
| Captura de peixe comum por iniciantes                 | Pelo menos 70% dos testes |
| Captura de peixe raro                                 | 40% a 50% dos testes      |
| Captura de lendário                                   | 10% a 20% dos testes      |
| Ciclo completo de um comum (da mordida à revelação)   | Até 30 segundos           |
| Falhas de lendário percebidas como injustas           | No máximo 1 em cada 3     |
| Ações possíveis com uma mão em celular de 6 polegadas | 100%                      |

# 4. Peixes, tamanho, peso e valor

Cada espécie tem uma raridade-base (Comum, Incomum, Raro, Épico ou
Lendário). A raridade define a dificuldade do minijogo e o valor-base.
Cada exemplar nasce com tamanho e peso próprios e recebe uma faixa.
Quanto maior e mais pesado for o peixe em relação à média da espécie,
mais raro e valioso ele se torna.

| **Faixa** | **Peso relativo à média da espécie**  | **Multiplicador de valor** | **Efeito**                                 |
|-----------|---------------------------------------|----------------------------|--------------------------------------------|
| Normal    | Até 1,2×                              | 1                          | Valor-base                                 |
| Grande    | 1,2× a 1,6×                           | 1,5                        | Bônus de venda e prestígio                 |
| Gigante   | 1,6× a 2,2×                           | 2,5                        | Raro, bônus forte e destaque visual        |
| Troféu    | 2,2× a 2,6×                           | 5                          | Muito raro; elegível para pódios           |
| Lendário  | Acima de 2,6×, ou capturado em evento | 12                         | Evento, animação especial e alta pontuação |

**Peso relativo** = peso do exemplar ÷ peso médio da espécie.

A interface separa a raridade da espécie da faixa do exemplar. Exemplo:
Sardinha-prateada (espécie Comum) na faixa Troféu, com 3,0 kg. Assim,
uma espécie inicial ainda pode render uma grande conquista.

**Valor do peixe = valor-base da espécie × multiplicador da faixa**

# 5. Mares, ilhas e risco por distância

Cada mar possui uma ilha-base. A ilha é um porto seguro: nela o jogador
encontra NPCs, missões, lojas, aquário e ponto de viagem rápida já
desbloqueado. As compras importantes de varas, iscas e barcos acontecem
apenas nessas ilhas, tornando cada chegada uma conquista.

| **Mar**         | **Ilha-base**    | **Bloqueio de viagem** | **Recompensa e identidade**               |
|-----------------|------------------|------------------------|-------------------------------------------|
| Mar da Vila     | Porto Maré Baixa | Nenhum                 | Tutorial, pesca segura e vida de vila     |
| Recife Solar    | Ilha Coralina    | Distância e recifes    | Peixes tropicais, corais e cavernas rasas |
| Mangue Nebuloso | Vila do Breu     | Neblina e águas rasas  | Pesca noturna, mistério e luzes estranhas |
| Mar Glacial     | Porto Congelado  | Frio e blocos de gelo  | Peixes grandes, gelo e tempestades        |
| Mar Vulcânico   | Ilha da Cinza    | Calor e rochas         | Criaturas elementais e água fervente      |
| Oceano Abissal  | Estação Abissal  | Profundidade e pressão | Bioluminescência, monstros e fim de jogo  |

## Zonas em cada mar

| **Zona**        | **Risco**                               | **Tipos de recompensa**                  |
|-----------------|-----------------------------------------|------------------------------------------|
| Próximo da ilha | Baixo                                   | Peixes comuns e incomuns; prática segura |
| Águas rasas     | Pedras, recifes e correnteza leve       | Incomuns e raros                         |
| Mar aberto      | Ondas, chuva, combustível e predadores  | Raros e épicos                           |
| Zona perigosa   | Tempestade, neblina, dano ao barco      | Épicos, variantes e missões especiais    |
| Ponto lendário  | Evento de alto risco e chance de falhar | Lendários, mutações e recordes           |

A punição de falha no mar deve ser leve: se o barco for destruído, o
jogador retorna à última ilha e perde uma pequena parte do combustível
ou dos peixes ainda não protegidos. O objetivo é criar tensão sem
desmotivar a exploração.

# 6. Barcos e progressão de viagem

O barco não é apenas cosmético. Ele define até onde o jogador consegue
navegar, quanto peixe pode transportar e quais perigos suporta. A
evolução deve ser sentida no visual e no desempenho.

| **Barco**           | **Papel**       | **Requisito ou capacidade**                    |
|---------------------|-----------------|------------------------------------------------|
| Bote de Madeira     | Início          | Mar da Vila; 20 espaços; velocidade baixa      |
| Lancha Coral        | Recife e Mangue | Mais velocidade; casco reforçado; espaço médio |
| Quebra-Gelo         | Mar Glacial     | Casco térmico e capacidade de romper gelo      |
| Nave Vulcânica      | Mar Vulcânico   | Proteção térmica contra calor e rochas         |
| Submarino Pesqueiro | Oceano Abissal  | Motor profundo, sonar e resistência à pressão  |

## Bote de Madeira e primeiras melhorias

| **Atributo inicial** | **Valor**   | **Melhoria**          | **Custo sugerido** | **Efeito**                           |
|----------------------|-------------|-----------------------|--------------------|--------------------------------------|
| Velocidade           | 10          | Motor usado           | 1.500 moedas       | +25% de velocidade                   |
| Integridade          | 100         | Casco reforçado I     | 3.500 moedas       | +50 de integridade; acesso ao Recife |
| Inventário           | 20          | Caixa térmica         | 1.000 moedas       | +15 espaços                          |
| Visibilidade         | Básica      | Lanterna marítima     | 2.000 moedas       | Navegação e pesca noturna            |
| Navegação            | Mar da Vila | Isolamento de neblina | 7.500 moedas       | Acesso ao Mangue                     |

Meta inicial: juntar 5.000 moedas para comprar Caixa térmica e Casco
reforçado I.

# 7. Varas, linhas e iscas

A vara define a força necessária para segurar peixes maiores. A linha e
a carretilha sustentam a disputa. A isca direciona a busca. Nenhum item
garante uma captura: eles aumentam as chances e permitem enfrentar
desafios específicos.

| **Vara**       | **Força** | **Uso principal**          | **Preço** | **Habilidade possível**              |
|----------------|-----------|----------------------------|-----------|--------------------------------------|
| Vara de Bambu  | 10        | Peixes comuns do porto     | Inicial   | Sem bônus                            |
| Vara de Fibra  | 25        | Recife Solar e incomuns    | 2.500     | Zona segura +2                       |
| Vara Nebulosa  | 45        | Mangue e pesca noturna     | 8.000     | Melhora a chance em noites e neblina |
| Vara Glacial   | 70        | Peixes grandes e frios     | 18.000    | Deriva 15% mais lenta                |
| Vara Vulcânica | 100       | Peixes agressivos          | 35.000    | Resiste a puxões fortes              |
| Vara Abissal   | 150       | Épicos, lendários e abismo | 75.000    | Revela a faixa antes da fisgada      |

| **Isca**       | **Atrai**                          | **Fonte**                      |
|----------------|------------------------------------|--------------------------------|
| Minhoca comum  | Peixes pequenos e comuns           | Loja inicial                   |
| Camarão fresco | Peixes médios e carnívoros         | Lojas e mercado                |
| Fruta tropical | Espécies coloridas do recife       | Ilha Coralina                  |
| Larva luminosa | Peixes noturnos e bioluminescentes | Mangue e caverna               |
| Isca congelada | Criaturas do Mar Glacial           | Porto Congelado                |
| Isca ígnea     | Peixes vulcânicos                  | Ilha da Cinza                  |
| Isca abissal   | Épicos e lendários                 | Fabricação e recompensas raras |

# 8. NPCs, missões e desbloqueios

Os NPCs orientam o jogador sem transformar o jogo em um tutorial rígido.
Missões principais abrem lojas e regiões; missões secundárias
recompensam exploração, coleção e personalização.

| **NPC**              | **Papel**          | **Exemplo de missão**                                  |
|----------------------|--------------------|--------------------------------------------------------|
| Capitão Dário        | Guia inicial       | Pesque 3 Sardinhas-prateadas e venda no mercado.       |
| Luma, a mecânica     | Barcos e motores   | Encontre 5 peças enferrujadas para restaurar um motor. |
| Nilo, o colecionador | Fishdex e aquário  | Registre 10 espécies para abrir uma nova ala do museu. |
| Velha Mara           | Mistérios e lendas | Pesque perto do farol numa noite de neblina.           |

- **Missões principais:** preparam a próxima travessia e desbloqueiam
  lojas ou upgrades.

- **Missões secundárias:** entregam moedas, iscas, cosméticos e
  receitas.

- **Pedidos diários:** pedem espécies, pesos ou horários específicos.

- **Contratos semanais:** desafiam o jogador a atingir grandes metas de
  coleção ou pesca.

- **Missões ocultas:** começam com pistas do mundo, falas de NPCs ou
  fenômenos no mar.

# 9. Fishdex, aquário e coleção

O Fishdex registra as espécies descobertas e é o principal motivador de
coleção. Espécies ainda não encontradas aparecem como silhuetas com
dicas vagas de habitat, horário, clima ou isca. Já no primeiro dia o
jogador vê essas silhuetas, o que mostra o que ainda falta descobrir. O
aquário pessoal exibe os melhores peixes e torna o progresso visível.

- Silhueta, nome, descrição curta e lore de cada espécie.

- Maior peso e maior tamanho pessoal por espécie.

- Variantes descobertas: dourado, albino, brilhante, elemental,
  ancestral e outras.

- Peixes favoritos expostos no aquário ou na marina pessoal.

- Metas de coleção que liberam títulos, cosméticos e áreas do museu.

# 10. Minimapa, pódios e rankings

## Minimapa

O minimapa ajuda a navegação e reforça a descoberta. Ele mostra a
posição do jogador, a ilha mais próxima, a direção do barco e as zonas
já exploradas. Áreas não visitadas ficam sob névoa. Com melhorias como o
sonar, o jogador também vê sinais de cardumes, profundidade, perigos e
eventos.

## Pódios e competição

Um pódio físico na vila inicial, e versões menores em outras ilhas,
exibem os melhores jogadores. A competição deve recompensar capturas
impressionantes, não apenas tempo de jogo. Os peixes do pódio aparecem
como réplicas em tamanho proporcional.

| **Ranking**         | **Critério**                                      | **Exibição**                                       |
|---------------------|---------------------------------------------------|----------------------------------------------------|
| Maiores Capturas    | Maior peso por espécie ou entre todas as espécies | Jogador, espécie, peso, tamanho e réplica do peixe |
| Caçadores de Lendas | Faixa, peso relativo e tamanho relativo           | Pontuação total, espécie e posição                 |

**Pontuação de troféu = multiplicador da faixa × peso relativo × tamanho
relativo**

Os rankings podem ser mensais. Ao final de cada temporada, os Top 10
entram em um Hall da Fama permanente e recebem cosméticos exclusivos
(títulos, cores de barco ou decorações), sem bônus de poder que
prejudiquem a competição futura.

# 11. Eventos e criaturas lendárias

Lendários são eventos visíveis no mundo, não apenas itens raros de
inventário. Clima, horário e região criam a sensação de que algo
extraordinário está acontecendo. A captura de um lendário percorre as
três fases descritas na seção 3.7.

| **Evento**          | **Sinal para os jogadores**             | **Exemplo de recompensa**              |
|---------------------|-----------------------------------------|----------------------------------------|
| Tempestade          | Céu escuro, mar agitado e aviso no mapa | Espécies de chuva e criaturas grandes  |
| Neblina noturna     | Farol toca; visibilidade reduzida       | Tubarão-fantasma e enguias-neon        |
| Redemoinho abissal  | Sinal no sonar e correnteza             | Peixe ancestral ou item de isca rara   |
| Migração de cardume | Cardume marcado em alto-mar             | Muitos peixes raros por tempo limitado |

Exemplo: numa tempestade noturna no Oceano Abissal, surge a mensagem de
que algo enorme foi visto perto de uma fenda. Os jogadores podem
procurar a criatura, competir pela captura ou colaborar para manter a
área segura durante o evento.

# 12. Economia e decisões do jogador

Cada peixe pode ter mais de um destino. A escolha deve ter valor: vender
acelera upgrades; guardar aumenta a coleção; entregar atende missões;
usar em receita pode conceder buffs temporários.

| **Decisão**        | **Benefício**                                 |
|--------------------|-----------------------------------------------|
| Vender             | Moedas para equipamentos e barcos             |
| Guardar no aquário | Coleção, decoração e prestígio                |
| Entregar em missão | Desbloqueios, iscas e recompensas específicas |
| Usar em receita    | Buff temporário ou isca especial              |

## Metas de ganho (ponto de partida)

| **Estágio**                 | **Ganho médio por hora** | **Referência**                                    |
|-----------------------------|--------------------------|---------------------------------------------------|
| Primeira hora (Mar da Vila) | 800 a 1.200 moedas       | Motor usado (1.500) em cerca de 1h30              |
| Mar da Vila avançado        | 1.200 a 1.800 moedas     | Casco reforçado I (3.500) em cerca de 2 a 3 horas |
| Recife Solar                | 2.000 a 3.500 moedas     | Vara Nebulosa (8.000) em cerca de 3 horas         |
| Mar Glacial em diante       | 3.000 a 6.000 moedas     | Vara Abissal (75.000) como meta de longo prazo    |

Venda por captura no Mar da Vila: comum de 5 a 12 moedas; incomum de 12
a 30. Os valores são ponto de partida para simulação e devem ser
ajustados depois dos testes do minijogo.

**Trocas entre jogadores ficam para depois do lançamento.** Elas podem
gerar golpes e inflação de itens, e precisam de regras próprias de
proteção antes de entrar.

# 13. Escopo recomendado para a primeira versão

O lançamento inicial deve priorizar uma pesca divertida e uma progressão
clara. É melhor ter poucas regiões bem acabadas do que muitos mares sem
variedade ou objetivos.

- 1 vila inicial e 2 mares jogáveis: Mar da Vila e Recife Solar.

- 25 a 40 espécies, distribuídas por horário, local e raridade.

- 5 faixas de exemplar: Normal, Grande, Gigante, Troféu e Lendário.

- 1 evento lendário com três fases, na área de tempestade do Recife
  Solar.

- Bote de Madeira, Lancha Coral, varas iniciais e iscas básicas e
  tropicais.

- Minijogo de pesca completo, com modo fácil, venda, Fishdex, aquário
  simples e missões principais.

- Minimapa inicial, ranking por maior captura e primeiro pódio.

- Fora da versão 1: trocas entre jogadores e segundo mar.

# 14. Próximos passos de produção

1\. Prototipar o minijogo seguindo a seção 3 e medir pelos critérios da
seção 3.10.

2\. Definir tabelas de espécies por região, horário, isca, tamanho e
peso.

3\. Criar o Porto Maré Baixa, o píer, as primeiras lojas e os NPCs de
tutorial.

4\. Implementar o bote, integridade, combustível, inventário e a viagem
ao Recife Solar.

5\. Construir o Fishdex, a animação de captura e a persistência dos
recordes pessoais.

6\. Adicionar o minimapa e o primeiro ranking e pódio antes de expandir
para novos mares.

# Resumo

Maré de Lendas transforma cada pescaria em uma possível história: o
jogador pode encontrar uma espécie nova, pescar um exemplar gigante,
guardar no aquário, desbloquear uma ilha ou aparecer no pódio. O mundo
cresce junto com o barco e o equipamento, mas qualquer jogador ainda
pode ter uma captura memorável perto do primeiro píer.
