#import "@preview/chronos:0.2.1"
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge

#set page(paper: "a4")
#set text(font: "Libertinus Serif", lang: "pt", region: "PT", size: 11pt)

// -----------------------------------------------------------------------------
// HELPERS
// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// CAPA
// -----------------------------------------------------------------------------
#align(center)[
  #v(5em)

  #text(size: 18pt, weight: "bold")[Universidade do Minho]

  #v(1em)
  #text(size: 16pt)[Engenharia de Serviços em Rede]

  #text(size: 14pt)[Ano Letivo 2026/2027] \

  #v(8em)

  #text(size: 24pt, weight: "bold")[Trabalho Prático Nº.2]

  #v(1em)
  #text(size: 16pt)[Serviço Over the Top para entrega de multimédia] \

  #v(8em)

  #text(size: 14pt, weight: "bold")[PL1 - Grupo 14]

  #v(2em)

  #grid(
    gutter: 2em,
    align(center)[
      João Taveira - pg63983

      Dinis Peixoto - pg63939

      João Neiva - pg63978
    ],
  )
]

#pagebreak()

// -----------------------------------------------------------------------------
// CONFIGURAÇÕES DE PARÁGRAFOS (Pós-capa)
// -----------------------------------------------------------------------------
#set par(
  justify: true,
  leading: 0.65em,
  spacing: 1.2em,
  // first-line-indent: 1.5em,
)

#set page(
  numbering: "1",
  header: align(right)[
    #text(size: 9pt, fill: luma(100))[ESR 2026/2027 - Trabalho Prático 2]
  ],
)
#counter(page).update(1)
#set heading(numbering: "1.1")
#let sec(..l) = l.pos().map(x => ref(x, supplement: none)).join(", ")

// Tabelas e figuras
#set table(stroke: 0.5pt + luma(120), inset: 6pt)
#show figure.caption: set text(size: 9.5pt)
#show raw: set text(size: 9.5pt)

// -----------------------------------------------------------------------------
// ÍNDICE
// -----------------------------------------------------------------------------
#outline(
  title: text(size: 14pt, weight: "bold")[Índice],
  indent: auto,
)

#pagebreak()

// -----------------------------------------------------------------------------
// CORPO DO RELATÓRIO
// -----------------------------------------------------------------------------

#heading(numbering: none, outlined: false)[Resumo]
Este relatório descreve um serviço _Over the Top_ de vídeo em tempo real sobre um _overlay_ aplicacional, desenvolvido em Java e testado no emulador CORE. Um bootstrapper indica os vizinhos de cada nó, os servidores anunciam os fluxos por inundação controlada, e os clientes ativam as rotas pelo percurso inverso. O custo das rotas combina saltos, atraso e perda medidos, e uma rota ativa só muda de caminho depois de o novo provar, com dados reais, que entrega o vídeo. Nos testes, o tráfego do servidor não aumentou com o segundo cliente (795 e 793 kbit/s), a fuga a uma ligação com atraso não perdeu nenhum frame, e a falha de um nó no caminho foi recuperada em 5 s.

= Introdução

== Contexto e motivação
Nas últimas décadas, a Internet deixou de servir sobretudo a comunicação ponto-a-ponto e passou a servir o consumo contínuo de conteúdos, muitas vezes em tempo real. A infraestrutura IP não foi desenhada para este uso. A resposta passou por redes de entrega de conteúdos e por serviços construídos sobre a camada aplicacional, os chamados _Over the Top_ (OTT), como a Netflix. Estes serviços formam uma rede _overlay_ aplicacional sobre a rede IP, gerida para contornar a congestão e a limitação de recursos da rede de suporte.

== Problema e objetivos
Sem _overlay_, cada cliente abre uma ligação ao servidor, que gera N fluxos idênticos. Esta solução não escala. Com um _overlay_, os nós intermédios replicam o fluxo, e cada ligação transporta os dados uma única vez, mesmo com vários clientes. O objetivo deste trabalho é prototipar um serviço OTT de vídeo em tempo real no emulador CORE: construir e manter o _overlay_, calcular rotas por fluxo com base em métricas de rede e transmitir vídeo de vários servidores para vários clientes.

A @tab-req, no fim dos testes, liga cada requisito do enunciado à respetiva evidência.

= Arquitetura da solução

== Visão geral <sec-visao>
A solução é um único programa Java, `No`, executado manualmente em cada máquina do CORE que pertence ao _overlay_. Conforme as opções de arranque, o mesmo programa desempenha um ou mais papéis:
- *Bootstrapper* (`--bootstrap`): responde aos pedidos de entrada com a lista de vizinhos de cada nó.
- *Servidor* (`--stream f1`): anuncia os seus fluxos e envia os frames de vídeo pelos ramos ativos.
- *Nó intermédio*: reencaminha anúncios e replica os dados para os destinos da rota.
- *Cliente* (`--quero 10.0.0.20/f1`): pede o fluxo e reproduz o vídeo numa janela.

#figure(
  table(
    columns: (1.2fr, 3fr, 1.2fr, 2.4fr),
    align: left,
    [*Plano*], [*Função*], [*Transporte*], [*Mensagens*],
    [Bootstrap], [Entrada no overlay], [TCP 5000], [`JOIN`, `NEIGHBOURS`],
    [Controlo],
    [Vizinhos, atrasos, rotas, teste de caminhos],
    [UDP 6000],
    [`ALIVE`, `ECHO`, `ANNOUNCE`, `ACTIVATE`, `DEACTIVATE`, `PING`],

    [Dados], [Frames de vídeo], [UDP 6000], [`DATA`],
  ),
  caption: [Planos da solução.],
)

#figure(
  image("figuras/topologia2.png", width: 85%),
  caption: [Topologia do CORE. Os 13 routers e os 7 terminais são nós do _overlay_; os 5 switches não. O n1 e o n12 são os servidores.],
)

== Mapeamento overlay sobre underlay <sec-mapa>
O `Main` lê o XML do CORE e escolhe os nós do _overlay_. Por omissão, escolhe todos os sistemas terminais e os routers _essenciais_ (aqueles cuja remoção deixaria algum terminal inalcançável), que são pontos de passagem obrigatória e, por isso, bons locais para replicar fluxos. Se estes nós forem menos de 80~% dos terminais e routers do _underlay_, acrescentam-se os routers mais centrais (pelos quais passam mais caminhos mais curtos entre terminais) até atingir essa fração. Na nossa topologia são 11 de 20, pelo que entram também o n8, o n19, o n20, o n22 e o n25 (16 nós). Dois nós são vizinhos se existir um caminho no _underlay_ entre eles que não passe por outro nó do _overlay_. O resultado é gravado em `overlay.conf`, editável à mão.

Só com os terminais, o _overlay_ seria uma malha completa (7 nós, 21 ligações), e o servidor enviaria uma cópia por cliente, por não haver nós intermédios onde replicar. Com a escolha automática, só os pares n3–n5 e n3–n6 têm caminhos alternativos: n5–n7 e n6–n7 continuam vizinhos diretos, sem nó intermédio cuja falha deixe alternativa. Por sugestão do docente, foram acrescentados no CORE os routers n18, n19, n20 e n21 a meio das ligações n6–n7, n3–n6, n3–n5 e n5–n7, e todos os routers passaram a executar a aplicação (opção `--extra`). Caso contrário, os routers transparentes continuariam a criar ligações diretas no _overlay_. O resultado tem 20 nós e 29 ligações virtuais, sem switches. Os pares n3–n5, n5–n7, n6–n7 e n3–n6 têm três caminhos de dois saltos cada; os pares n3–n7 e n5–n6 só têm um, através do n8.

== Protocolo de transporte <sec-transp>
O bootstrap usa TCP: é uma troca curta pedido/resposta que tem de chegar. O controlo e os dados usam UDP, com um único socket por nó para todos os vizinhos. O vídeo tolera perdas e retransmitir só aumentaria o atraso. As mensagens de controlo são periódicas (estado _soft_), pelo que a perda de uma é corrigida pela seguinte. Como o UDP não deteta a saída de um vizinho, essa deteção é feita na aplicação.

== Construção do overlay <sec-overlay>
Seguiu-se a Estratégia 2 (controlador). Cada nó arranca só com o IP do bootstrapper, envia `JOIN` e recebe a sua identidade (IP principal) e os IPs dos vizinhos. O bootstrapper identifica quem pede pelo IP de origem da ligação, procurado em todas as interfaces do `overlay.conf`. O número de vizinhos X é definido pela topologia: os terminais n11, n12 e n17 têm um só vizinho, abaixo do exemplo N=3 do enunciado, porque ligam a um único router, e a falha deste isola-os. Todos os nós enviam `ALIVE` aos vizinhos a cada 2 s, e um vizinho sem notícias há 6 s é dado como caído, o que cobre saídas limpas e falhas.

== Construção de rotas <sec-rotas>
Seguiu-se a Estratégia 1 (iniciativa do servidor). A cada 2 s, o servidor envia `ANNOUNCE` com o fluxo, um número de sequência, custo 0 e o caminho percorrido, que começa no próprio servidor. Cada nó guarda o último anúncio de cada vizinho como _candidato_ e escolhe para Origem o candidato de menor custo: o custo anunciado mais o custo da ligação até esse vizinho (@sec-metr). Depois reenvia aos vizinhos só o anúncio da sua Origem, uma vez por número de sequência, com o seu custo e o seu IP acrescentado ao caminho. A rota começa _inativa_.

O caminho, como no vetor de caminhos do BGP, elimina os ciclos: um nó ignora um anúncio que já o contém, não o reenvia a vizinhos que lá estejam, não escolhe uma Origem cujo caminho passe por um dos seus Destinos e recusa `ACTIVATE` de um nó que esteja entre si e o servidor. Um candidato que não anuncie durante 6 s é esquecido.

Só se tenta mudar de Origem se outro candidato for pelo menos 20 % mais barato. Esta histerese evita as oscilações (_flapping_) entre caminhos de custo parecido. Numa rota inativa, a troca é imediata, porque não há tráfego a proteger. Numa rota ativa, o nó faz primeiro uma _prova_ (_make-before-break_): pede o fluxo ao candidato sem largar a Origem atual, ignora os primeiros 2 s e conta, durante 5 s, os frames que cada um entrega. Como o número do frame é o do servidor, a contagem mede o caminho inteiro e não só a ligação ao vizinho. Só troca se o candidato entregar pelo menos tantos frames como a Origem atual (com 1 de tolerância); caso contrário, envia-lhe `DEACTIVATE` e não o volta a provar durante 30 s. Se a Origem atual se calar, a troca é imediata. Esta estratégia não exige que nenhum nó conheça a topologia completa e adapta-se sozinha às mudanças.

== Múltiplos servidores e streams <sec-streams>
Um fluxo é identificado por `ipServidor/nome`, pelo que dois servidores podem usar o mesmo nome. Cada nó guarda uma rota por fluxo. `--stream` e `--quero` podem repetir-se, e a stream `fN` lê o ficheiro `fN.Mjpeg`. Para os testes foram gerados quatro vídeos distintos a partir de `movie.Mjpeg` (original, preto e branco, espelhado e negativo), com etiqueta visível.

= Especificação do protocolo

== Formato das mensagens
O cabeçalho é texto UTF-8, com campos separados por espaço: o tipo, seguido da identidade de quem envia. A identidade vai na mensagem porque um router envia por interfaces diferentes consoante o destino, e o nó deve ser reconhecido no _overlay_ independentemente do _underlay_.

#figure(
  table(
    columns: (1.3fr, 3fr, 2.6fr),
    align: left,
    [*Mensagem*], [*Formato*], [*Sentido*],
    [`JOIN`], [`JOIN`], [nó → bootstrapper],
    [`NEIGHBOURS`], [`NEIGHBOURS eu ip1,ip2,…`], [bootstrapper → nó],
    [`ERRO`], [`ERRO motivo`], [bootstrapper → nó],
    [`ALIVE`], [`ALIVE eu t`], [nó → vizinhos, a cada 2 s],
    [`ECHO`], [`ECHO eu t` (t devolvido)], [vizinho → nó],
    [`ANNOUNCE`], [`ANNOUNCE eu fluxo seq custo caminho`], [servidor → todos (inundação)],
    [`ACTIVATE`], [`ACTIVATE eu fluxo`], [→ Origem, a cada 2 s],
    [`DEACTIVATE`], [`DEACTIVATE eu fluxo`], [→ Origem que deixou de ser usada],
    [`PING`], [`PING eu fluxo n caminho`], [Origem → Destinos],
    [`DATA`], [`DATA eu fluxo n` + `\n` + frame JPEG], [Origem → Destinos, 10/s],
  ),
  caption: [Mensagens do protocolo.],
)

Há exceções no bootstrap: o `JOIN` não leva identidade, porque o nó ainda não a conhece; em `NEIGHBOURS`, `eu` é a identidade atribuída a quem recebe (a lista é `-` se não houver vizinhos); e `ERRO` leva só o motivo. O `DATA` usa um cabeçalho próprio em vez do RTP do código de apoio, que não tem campos para o nó remetente no _overlay_ nem para o nome do fluxo. Ao contrário do RTP, não leva marca temporal.

O custo do `ANNOUNCE` é um número decimal, sempre escrito com ponto, e o caminho é a lista de IPs desde o servidor, separados por `>` (por exemplo `10.0.0.20>10.0.0.1>10.0.5.2`). O recetor separa cabeçalho e _payload_ no primeiro `\n`. O número do frame `n`, dado pelo servidor, permite ao cliente detetar perdas e descartar frames atrasados. O `DEACTIVATE` acelera a poda, mas não é indispensável: se se perder, a ativação desaparece na mesma quando deixa de ser renovada.

== Interações

=== Entrada de um nó <sec-entrada>
#figure(
  chronos.diagram({
    import chronos: *
    _par("n4", display-name: [n4 \ #text(size: 8pt)[10.0.0.21]])
    _par("n1", display-name: [n1 \ #text(size: 8pt)[bootstrapper]])
    _par("viz", display-name: [vizinhos])
    _seq("n4", "n1", comment: [`JOIN` (TCP :5000)])
    _note("right", [origem 10.0.0.21 → n4], pos: "n1")
    _seq("n1", "n4", comment: [`NEIGHBOURS 10.0.0.21 10.0.0.20,10.0.0.1`], dashed: true)
    _seq("n4", "viz", comment: [`ALIVE` (UDP :6000), a cada 2 s])
  }),
  caption: [Entrada de um nó.],
)
Se o bootstrapper não responder, o nó tenta de novo até 10 vezes. Um `ERRO` (nó fora do ficheiro) não é repetido.

=== Ativação, dados e poda <sec-ativ>
#figure(
  chronos.diagram({
    import chronos: *
    _par("n9", display-name: [n9 \ #text(size: 8pt)[cliente]])
    _par("n5")
    _par("n20")
    _par("n3")
    _par("n1", display-name: [n1 \ #text(size: 8pt)[servidor]])
    _seq("n9", "n5", comment: [`ACTIVATE`])
    _seq("n5", "n20", comment: [`ACTIVATE`])
    _seq("n20", "n3", comment: [`ACTIVATE`])
    _seq("n3", "n1", comment: [`ACTIVATE`])
    _seq("n1", "n3", comment: [`DATA`], color: blue)
    _seq("n3", "n20", comment: [`DATA`], color: blue)
    _seq("n20", "n5", comment: [`DATA`], color: blue)
    _seq("n5", "n9", comment: [`DATA`], color: blue)
  }),
  caption: [Ativação pelo percurso inverso.],
)
Cada nó só propaga o pedido na primeira ativação. Clientes adicionais apenas se juntam aos Destinos, pelo que cada ligação recebe uma única cópia. Os dados (`DATA`, `PING`) só são aceites se vierem da Origem da rota e são replicados para todos os Destinos. Os pedidos são renovados a cada 2 s. Quando um nó deixa de precisar de um fluxo (troca de Origem, prova falhada ou ficou sem Destinos), envia `DEACTIVATE` à Origem antiga, que o retira logo dos Destinos e, se ficar sem nenhum, faz o mesmo para cima: o ramo é podado de baixo para cima sem esperar. Um destino que não renove em 6 s é removido na mesma, o que cobre as saídas sem aviso.

=== Saída, falha e atualização dinâmica <sec-saida>
Qualquer mensagem de um vizinho renova o seu contacto, e ao fim de 6 s sem nenhuma o vizinho é dado como caído. Essa deteção apenas regista o evento: quem muda as rotas é a falta de anúncios. Se o nó caído estava no caminho, a Origem deixa de anunciar, o candidato expira ao fim de 6 s e o nó passa logo para o melhor candidato que reste, sem prova. Pede-lhe o fluxo de imediato com `ACTIVATE`, anuncia logo o caminho novo aos seus vizinhos, para que estes não deem a rota como expirada, e o ramo antigo é podado. Se o atraso ou a perda de uma ligação aumentarem, o custo das rotas que a usam sobe; quando outro candidato for 20 % mais barato, o nó prova-o e troca se ele entregar os frames. Se o nó caído for um servidor, todos os candidatos do seu fluxo expiram, e a rota desaparece em toda a rede ao fim de cerca de 6 s. Para que um servidor possa reiniciar, o `seq` dos anúncios começa na hora atual, em segundos, e não em 0: os anúncios do servidor reiniciado têm sempre um `seq` maior do que os antigos e não são descartados como velhos.

=== Teste de caminhos e streaming
O servidor envia `PING` a cada 2 s pelas rotas ativas. Cada nó acrescenta o seu IP ao caminho e regista-o, e o cliente obtém, por exemplo, `10.0.0.20>10.0.0.1>10.0.1.2>10.0.9.1>10.0.9.21`. O vídeo é lido com a classe `VideoStream` do código de apoio e enviado a 10 frames por segundo, apenas se a rota estiver ativa. O cliente mostra cada frame numa janela e conta os frames perdidos. Se o número do frame recuar mais de 50 (5 s de vídeo), o cliente conclui que o servidor reiniciou e volta a aceitar a numeração desde o início.

== Estados de uma rota
#figure(
  diagram(
    spacing: (4.5em, 3em),
    node-stroke: 0.6pt,
    node-corner-radius: 3pt,
    node-inset: 7pt,
    edge-stroke: 0.6pt,
    node((0, 0), [(nada)], stroke: none),
    node((1, 0), [INATIVA]),
    node((3, 0), [ATIVA]),
    node((2, 1.8), [EXPIRADA]),
    edge((0, 0), (1, 0), "-|>", [`ANNOUNCE`]),
    edge((1, 0), (3, 0), "-|>", [`ACTIVATE` / sou cliente], bend: 25deg),
    edge((3, 0), (1, 0), "-|>", [sem destinos (poda, `DEACTIVATE`)], bend: 25deg),
    edge((1, 0), (2, 1.8), "-|>", [sem candidatos 6 s], label-side: right),
    edge((3, 0), (2, 1.8), "-|>", [sem candidatos 6 s], label-side: left),
  ),
  caption: [Estados de uma rota.],
)

= Implementação

== Tecnologias e organização
Java 17 (OpenJDK 17.0.21), apenas com a biblioteca padrão: `java.net`, `java.util.concurrent`, Swing e `javax.imageio`. Do código de apoio [2], adaptado do livro [1], reutilizou-se a classe `VideoStream`. O pacote `Topologia` lê o XML do CORE e gera o `overlay.conf` (`Overlay`, `LoadOverlay`). O pacote `Bootstrapper` contém o nó: `No` (arranque), `ServicoVizinhos` e `DescobertaVizinhos` (bootstrap), `LigacoesOverlay` (keepalive, RTT e perda, rotas, provas e reencaminhamento) e `Rota`. O pacote `Video` contém o leitor, a janela do cliente (`Ecra`) e o gerador dos vídeos de teste. O `Main` gera o overlay com `--regenerar`; aceita `--extra` para acrescentar nós e `--so` para escolher exatamente os nós (usado nos cenários 1 e 2).

== Estruturas de dados e concorrência <sec-dados>
Cada nó guarda os vizinhos (com o instante do último contacto, o RTT e a perda) e a tabela de rotas, indexada pelo fluxo. Cada `Rota` tem `seq`, `custo`, `origem`, `destinos` (com o instante do último `ACTIVATE`), `ativa` e `ultimoAnuncio`. Por fluxo, guarda também os candidatos (o último anúncio de cada vizinho: `seq`, custo, caminho e instante) e a prova em curso, se houver (candidato, início e frames contados de cada lado). Não é preciso guardar mensagens já vistas: basta o `seq`. Uma thread trata a receção; um temporizador executa as tarefas periódicas (2 s) e o envio de frames (100 ms). As estruturas partilhadas são `ConcurrentHashMap`, as operações que mudam rotas são `synchronized`, e a paragem é feita num _shutdown hook_ que fecha os sockets. Um erro ao tratar uma mensagem é registado e não interrompe a receção.

#figure(
  table(
    columns: (1.3fr, 1fr, 0.6fr, 1.8fr, 0.8fr),
    align: center,
    [*Fluxo*], [*Origem*], [*Custo*], [*Destinos*], [*Estado*],
    [`10.0.0.20/f1`], [10.0.0.20], [4.5], [10.0.12.20, 10.0.10.20], [ativa],
  ),
  caption: [Entrada da tabela de rotas do n3 no Cenário 1, com os clientes n17 e n11. O custo é o do instante da ativação.],
)

== Parâmetros
#figure(
  table(
    columns: (2.2fr, 1.2fr, 2.6fr),
    align: left,
    [*Parâmetro*], [*Valor*], [*Justificação*],
    [Período de controlo], [2 s], [Equilíbrio entre reação e tráfego.],
    [Timeout (vizinhos, candidatos, destinos)], [6 s], [Tolera 2 perdas UDP seguidas.],
    [Histerese], [20 %], [Evita oscilação de rotas.],
    [Prova], [2 s + 5 s], [Cerca de 50 frames contados.],
    [Tolerância da prova], [1 frame], [Frames na fronteira da janela.],
    [Bloqueio após prova falhada], [30 s], [Não repetir provas inúteis.],
    [Peso da perda], [100 por 100 %], [10 % de perda vale 10 ms de atraso.],
    [Suavização da perda], [1/5], [Uma ronda perdida vale 20 %.],
    [Suavização do RTT], [1/8], [Igual ao TCP [3].],
    [Frame rate], [10 fps], [Igual ao código de apoio.],
    [Buffer de receção], [65 535 B], [O maior frame tem 17 070 B.],
  ),
  caption: [Parâmetros da implementação.],
)

== Métricas da rede <sec-metr>
O atraso de cada ligação virtual é medido continuamente. Cada `ALIVE` leva `System.nanoTime()`, e o vizinho devolve-o num `ECHO`. Como as duas horas são lidas no mesmo relógio, não é necessária sincronização. As amostras são suavizadas como no TCP [3]: `rtt = 0.875·rtt + 0.125·amostra`. Um pico isolado tem pouco efeito, mas uma alteração persistente pesa no custo em poucos segundos e fica refletida quase por inteiro em cerca de 45 s (no teste com 50 ms de atraso, a prova começou 3,7 s depois, e o RTT medido chegou a 84 ms ao fim de 27 s e a 97 ms ao fim de 47 s). A perda é medida com as mesmas mensagens: no fim de cada período, cada vizinho que já estava ligado quando o `ALIVE` saiu conta como amostra 0 se devolveu o `ECHO` e 1 se não devolveu, e a taxa é suavizada com peso 1/5. Um vizinho que ainda não tinha arrancado não conta como perda. O custo de uma ligação é 1 + RTT/2 + 100·perda, e o de uma rota é a soma, salto a salto. O termo fixo desempata a favor de caminhos mais curtos quando atraso e perda são desprezáveis; RTT/2 é o atraso de ida estimado; e 10 % de perda pesa o mesmo que 10 ms de atraso. Como a perda é medida com uma mensagem a cada 2 s, a estimativa tem ruído. Por isso, numa rota ativa, a decisão final cabe à prova com os frames reais.

= Testes e resultados

== Ambiente e metodologia
CORE 9.2.1 numa máquina virtual Ubuntu 22.04 (ARM, 2 vCPU, 4 GB), com OpenJDK 17.0.21. Todos os cenários usam a topologia final: 13 routers, 5 switches e 7 terminais. As ligações não têm atrasos nem perdas, salvo indicação em contrário. Os vídeos `f1`–`f4` têm 500 frames cada, o maior com 17 070 bytes, e são repetidos em ciclo. Os cenários correram seguidos, por um _script_, com o código final. A validação foi feita pelos _logs_ de cada nó, com a hora de cada linha (eventos, tabelas de rotas, provas, caminhos do `PING`, RTT e perda), pelo contador de frames perdidos do cliente, registado de 10 em 10 s e visível na janela, e pelos bytes enviados pela interface do servidor, medidos durante 50 s (um ciclo do vídeo).

== Cenário 1: 4 nós <sec-c1>
O _overlay_ foi gerado só com quatro nós (`Main --regenerar --so n1,n3,n11,n17`): o servidor n1, o nó intermédio n3 e os clientes n11 e n17. Os restantes routers ficaram transparentes. O n1 ficou com um único vizinho (n3), e o n3 com os outros três. Com os dois clientes a pedir `f1`, a rota do n1 ficou com um único destino (n3), e o n3 replicou o fluxo para os dois. O n1 enviou 795 kbit/s com um cliente e 793 kbit/s com dois: o segundo cliente não aumentou o tráfego do servidor. Os dois clientes tinham 0 frames perdidos no frame 1358. O `PING` registou os caminhos `10.0.0.20>10.0.0.1>10.0.10.20` e `10.0.0.20>10.0.0.1>10.0.12.20`. Ao parar o n17, o n3 retirou-o dos destinos 7,8 s depois. O n17 parou sem aviso, por isso a remoção foi pelo estado _soft_ e não por `DEACTIVATE`.

#figure(
  stack(spacing: 6pt, image("figuras/cenario1.png", width: 72%), align(left, text(size: 8pt)[```
n1: ATIVA {Fluxo: 10.0.0.20/f1, Origem: eu, Destinos: [10.0.0.1], ...}
n3: 10.0.0.20/f1: novo destino 10.0.12.20
n3: 10.0.0.20/f1: novo destino 10.0.10.20
```])),
  caption: [Cenário 1: um servidor, um nó intermédio e dois clientes.],
)

== Cenário 2: 6 nós <sec-c2>
O _overlay_ foi gerado com `--so n1,n3,n5,n7,n9,n12`: o servidor n1, os intermédios n3, n5 e n7 ligados em triângulo, e os clientes n9 (atrás do n5) e n12 (atrás do n7). O fluxo `f1` seguiu `10.0.0.20>10.0.0.1>10.0.9.1>10.0.9.21` e `10.0.0.20>10.0.0.1>10.0.11.1>10.0.11.20`. O n3 replicou para n5 e n7, e o n1 enviou 794 kbit/s para os dois clientes. Nenhum caminho usou a ligação n5–n7. Não houve frames perdidos até ao frame 690 (n12) e 659 (n9). No _underlay_, os três pares de intermédios passam todos pelo router n8, pelo que este cenário não permite isolar o atraso de uma só ligação virtual. Esses testes foram feitos no _overlay_ completo (@sec-falha).

== Cenário 3: overlay completo <sec-c3>
Correram os 20 nós em simultâneo. O n1 serviu `f1` e `f2`, o n12 serviu `f3` e `f4`, e os clientes n17 (`f1`, `f3`) e n11 (`f2`, `f4`) receberam um fluxo de cada servidor. As quatro janelas mostraram os quatro vídeos distintos, com 0 frames perdidos (frames 758 e 759). O n3 transportou fluxos dos dois servidores: `f1` e `f3` para n17 e `f2` para n25. O n1 enviou 1553 kbit/s para os dois fluxos.

#figure(
  image("figuras/cenario3.png", width: 100%),
  caption: [Dois servidores com duas streams cada.],
)

== Rotas alternativas: atraso, perda e falha <sec-falha>
Testado no _overlay_ completo (20 nós), com o servidor n1 e o cliente n9. O atraso e a perda foram postos com `tc netem` na ligação que o fluxo estava a usar nesse momento.

=== Atraso numa ligação
O caminho inicial era n1 → n3 → n8 → n5 → n9. Com 50 ms de atraso em cada sentido da ligação n3–n8, o RTT medido pelo n3 subiu de 3,9 ms para 99 ms. 3,7 s depois do início do atraso, o custo da rota no n5 pelo n8 já era 12,1, contra 5,8 pelo n20, e o n5 começou a provar o n20. A prova passou com 58 frames contra 59, e o n5 trocou de Origem 11,6 s depois do início do atraso, sem nenhum frame perdido: o fluxo antigo, só atrasado, continuou a chegar durante a prova. Retirado o atraso, a rota não voltou ao n8 nos 100 s seguintes: os dois caminhos têm custo parecido e a histerese exige uma melhoria de 20 %.

=== Perda numa ligação
Com 10 % de perda em cada sentido da ligação n3–n20, agora no caminho, a perda medida pelo n3 para o n20 chegou a 20 %, e o n5 começou a provar o n8 11,3 s depois. O n8 entregou 50 frames e o n20 só 29, porque cada frame vai em 12 fragmentos e basta perder um. A troca aconteceu 18,4 s depois do início da perda, e o cliente perdeu 79 frames, todos antes da troca. Ao mesmo tempo, o n9 tentou provar o n10, mas o n10, com a rota inativa, tinha acabado de escolher o próprio n9 como Origem. Recusou o pedido (`ACTIVATE ... ignorado: está no meu caminho`), e o n9 cancelou a prova sem trocar: é a verificação de ciclos a funcionar.

=== Falha de um nó intermédio
Parar o programa no n22, fora do caminho, não teve efeito (nenhum frame perdido). Ao parar o n8, que transportava o fluxo, o n5 passou para o n20 5,0 s depois (6 s depois do último anúncio do n8, quando este candidato expirou) e anunciou de imediato o caminho novo. O `PING` passou a seguir n1 → n3 → n20 → n5 → n9. Perderam-se 50 frames, ou seja, 5 s de interrupção. O n9 manteve a rota durante a troca.

#figure(
  stack(spacing: 6pt, image("figuras/falha.png", width: 72%), align(left, text(size: 8pt)[```
antes:  10.0.0.20>10.0.0.1>10.0.5.2>10.0.9.1>10.0.9.21
n5:     atualizada (origem calou-se/invalida) {Fluxo: 10.0.0.20/f1, Origem: 10.0.1.2, Custo: 4.3, ...}
depois: 10.0.0.20>10.0.0.1>10.0.1.2>10.0.9.1>10.0.9.21
```])),
  caption: [Cliente n9 antes (79 perdidos, todos na fase de perda) e depois (129 perdidos) da falha do n8, e caminhos do `PING`.],
)

=== Saída de um servidor
Com 19 nós ativos, o n12 (servidor de `f3`) foi parado. Os 18 nós restantes removeram a rota do `f3` entre 5,0 e 7,0 s depois, e o `f1`, servido pelo n1, continuou a chegar ao n17 sem perdas.


== Testes funcionais
#figure(
  table(
    columns: (2.4fr, 3.2fr, 0.7fr),
    align: left,
    [*Teste*], [*Resultado*], [*OK*],
    [Entrada de um nó], [Vizinhos recebidos e `LIGADO` nos dois sentidos], [Sim],
    [Cenário 1 (4 nós)], [795 → 793 kbit/s no servidor; 0 perdidos], [Sim],
    [Cenário 2 (6 nós)], [1 cópia do servidor; 2 clientes com 0 perdidos], [Sim],
    [Saída de um cliente], [Destino retirado em 7,8 s], [Sim],
    [Saída de um servidor], [Rota expira em todos os nós em 5 a 7 s], [Sim],
    [2 servidores × 2 streams], [4 vídeos distintos em simultâneo, 20 nós], [Sim],
    [`PING`], [Só no caminho ativo, com o caminho registado], [Sim],
    [Atraso numa ligação], [Prova e troca em 11,6 s, 0 frames perdidos], [Sim],
    [Perda de 10 % numa ligação], [Prova e troca em 18,4 s], [Sim],
    [Falha de nó fora do caminho], [Sem efeito no fluxo], [Sim],
    [Falha de nó no caminho], [Recuperação por outro caminho em 5,0 s], [Sim],
  ),
  caption: [Resumo dos testes funcionais.],
)

== Rastreio dos requisitos
#figure(
  table(
    columns: (2.6fr, 3fr, 0.9fr),
    align: (left, left, center),
    [*Requisito do enunciado*], [*Evidência*], [*Secção*],
    [Nó overlay é uma aplicação executada manualmente], [Programa `No`, um por máquina], [#sec(<sec-visao>)],
    [Nós criados e destruídos dinamicamente], [Saída do n17 e do n12, falha do n8], [#sec(<sec-c1>, <sec-falha>)],
    [Ligações de transporte com X vizinhos], [`LIGADO` nos dois sentidos], [#sec(<sec-overlay>)],
    [Conhecer um nó ao arrancar], [`JOIN` e `NEIGHBOURS`], [#sec(<sec-entrada>)],
    [Tabela de rotas (Fluxo, Custo, Origem, Destinos, Estado)], [Entrada real do n3], [#sec(<sec-rotas>, <sec-dados>)],
    [Rotas alternativas e vários clientes], [Três caminhos n3–n5; dois clientes com 0 perdidos], [#sec(<sec-mapa>, <sec-c2>)],
    [Atualização dinâmica das rotas], [Rota nova em 11,6 s (atraso), 18,4 s (perda) e 5 s (falha)], [#sec(<sec-saida>, <sec-falha>)],
    [Reenvio segundo a tabela], [793 kbit/s no servidor com dois clientes], [#sec(<sec-ativ>, <sec-c1>)],
    [2 servidores com 2 streams cada], [Quatro vídeos em simultâneo, 20 nós], [#sec(<sec-streams>, <sec-c3>)],
    [Métricas da rede nas rotas], [RTT de 3,9 para 99 ms e 10 % de perda em cada sentido desviaram a rota], [#sec(<sec-metr>, <sec-falha>)],
  ),
  caption: [Requisitos mínimos do enunciado e evidência.],
) <tab-req>

== Análise crítica
O objetivo central foi atingido: cada ligação transporta um fluxo uma única vez, vários servidores e fluxos coexistem, e as rotas adaptam-se ao atraso e à perda das ligações e à saída de nós. A prova antes da troca fez com que a fuga ao atraso não perdesse nenhum frame, ao custo de reagir mais devagar (11,6 s, contra cerca de 4 s de uma troca direta) e de o fluxo chegar por dois caminhos durante 7 s. Com perda, a reação é ainda mais lenta (18,4 s), porque a perda é estimada com uma mensagem a cada 2 s e a média precisa de várias rondas. O estado _soft_ torna o sistema robusto a saídas sem aviso, à custa de cerca de 5 a 6 s de reação. A histerese evita oscilações entre caminhos de custo parecido, mas faz com que a rota não regresse ao caminho anterior quando este recupera, e não corrige um caminho com um salto a mais quando os atrasos são pequenos: um salto vale cerca de 1, menos do que os 20 % de uma rota com custo 5 ou mais. As primeiras amostras de RTT são inflacionadas pelo arranque da JVM, o que dá custos altos nos primeiros segundos. Como cada frame vai num único datagrama, fragmentado pelo IP, a perda de um fragmento perde o frame inteiro. A redundância no _overlay_ exigiu correr a aplicação em todos os routers, o que aumenta o tráfego de controlo.

= Conclusões e trabalho futuro
Foi construído um serviço OTT sobre um _overlay_ aplicacional, com bootstrapper, monitorização de vizinhos, medição de atraso e perda, rotas por fluxo com inundação controlada, vetor de caminhos, histerese e prova antes da troca, ativação pelo percurso inverso com poda explícita (`DEACTIVATE`) e automática e streaming de vídeo com replicação nos nós intermédios, para dois servidores com duas streams cada. As rotas adaptam-se ao atraso e à perda das ligações, trocando de caminho só depois de provar o novo, e à saída de nós, com recuperação em cerca de 5 s. Como limitações, destacam-se o bootstrapper como ponto único de falha à entrada, a configuração estática, o tempo de reação e a ausência de recuperação de perdas e de autenticação. Como trabalho futuro, propõe-se fragmentar os frames na aplicação, medir a perda com mais amostras (por exemplo, pelos próprios frames), replicar o bootstrapper e adaptar a qualidade do vídeo à rede. Numa rede real, os nós intermédios seriam máquinas dedicadas ligadas a cada router, e não os próprios routers.

#heading(numbering: none)[Referências]
+ Kurose, J. (2025). _Computer Networking: A Top-Down Approach_ (9th ed.). Pearson.
+ Exemplos do livro (adaptados): https://www.di.uminho.pt/~flavio/ESR/ProgEx.zip
+ Paxson, V., Allman, M., Chu, J., & Sargent, M. (2011). _Computing TCP's Retransmission Timer_ (RFC 6298). IETF.
