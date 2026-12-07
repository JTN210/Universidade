# QoSI — Perguntas de treino para o teste

Estas perguntas baseiam-se nos slides das aulas (T01 a T06) e seguem o formato das questões exemplo: **3 grupos** de desenvolvimento, em que primeiro se **explicam conceitos** e depois se **aplicam a um cenário**. Cada teste simulado tem um grupo de mecanismos e modelos de QoS (T01, T03, T04), um de monitorização (T02, T05) e um de encaminhamento (T06).

Tenta responder sem olhar. Os **tópicos de resposta** estão no fim.

# Teste simulado 1

## Grupo 1 — Modelos de QoS
Os modelos de serviço IntServ e DiffServ, propostos pelo IETF, representam abordagens distintas ao suporte de QoS em redes IP.

(i) Compare os dois modelos quanto ao estado mantido nos routers, à sinalização, à escalabilidade e ao nível de garantias oferecido. Explique porque é que o IntServ não escala para o core da Internet.

(ii) Um ISP quer dar garantias fortes a clientes empresariais na rede de acesso, mas manter o core simples e escalável. Proponha uma arquitetura que combine os dois modelos e explique o papel do RSVP e do DSCP em cada parte da rede.

## Grupo 2 — Métricas de desempenho
A caracterização do desempenho de uma rede assenta num conjunto de métricas normalizadas pelo IETF (IPPM) e pela ITU-T (Y.1540/Y.1541).

(i) Defina OWD, IPDV e IPLR. Explique porque é que as métricas one-way são preferíveis às two-way, que problema introduzem e qual destas métricas não depende desse problema.

(ii) Numa sessão VoIP foram enviados 20 pacotes, com o seguinte padrão (r = recebido, x = perdido):
`r r r x r r r r x x r r r r r x r r r r`
Calcule o IPLR, as loss distances e o número de loss periods (RFC 3357). Discuta porque é que o padrão de perdas, e não só a taxa, importa para a voz, e como dimensionaria o playout buffer do recetor.

## Grupo 3 — Encaminhamento distance vector
Os protocolos distance vector, como o RIP, continuam presentes em muitas redes de pequena dimensão.

(i) Descreva o modo de operação de um protocolo distance vector. Usando uma topologia em linha A–B–C, explique como surge o problema de count-to-infinity quando falha a ligação B–C.

(ii) Explique como o split horizon, o poison reverse, os triggered updates e o temporizador holddown atenuam este problema, e quais os seus limites. Justifique porque é que o RIP só é adequado a redes pequenas.

# Teste simulado 2

## Grupo 1 — Mecanismos de controlo de tráfego
O condicionamento de tráfego é essencial para garantir que o tráfego que entra num domínio respeita o perfil contratado.

(i) Distinga policing de shaping. Explique o funcionamento do leaky bucket e do token bucket e diga qual deles permite rajadas.

(ii) Um cliente tem um contrato definido por um token bucket com r = 2 Mbps e b = 500 kB. Qual o volume máximo de tráfego que pode enviar em conformidade num intervalo de 2 s? Se no instante 0, com o bucket cheio, o cliente enviar de uma só vez uma rajada de 6 Mb, o que acontece se no ingress houver um policer? E se houver um shaper?

(iii) Compare o srTCM (RFC 2697) com o trTCM (RFC 2698) quanto aos parâmetros e à regra de marcação. Em que situação usaria cada um?

## Grupo 2 — Arquitetura de um sistema de monitorização
Desenhar um sistema de monitorização implica escolher onde e como observar o tráfego.

(i) Explique o conceito de vantage point. Compare SPAN (port mirroring) com Network TAP e monitorização centralizada com distribuída.

(ii) Uma universidade tem uma ligação de 10 Gbps à Internet e quer conhecer, em tempo quase real, quais as aplicações e os utilizadores que mais consomem largura de banda, sem perturbar a rede. Proponha uma solução: localização dos pontos de medição, equipamento de captura, medição ativa ou passiva, ao pacote ou ao fluxo, e técnicas de redução de dados. Justifique.

## Grupo 3 — OSPF
O OSPF é o protocolo link state mais usado em redes empresariais e de operadores.

(i) Explique a organização hierárquica do OSPF em áreas, os tipos de router (internal, backbone, ABR, ASBR) e os principais tipos de LSA. Qual o papel do DR/BDR numa rede multiacesso?

(ii) Uma filial tem um único router ligado ao ABR da área 0 por uma ligação de 56 kbps, e não precisa de conhecer rotas externas nem inter-área em detalhe. Que tipo de área configuraria e porquê? Calcule o custo OSPF dessa ligação e o custo de um caminho FastEthernet + T1 + Ethernet 10 Mbps. Interprete a entrada `O IA 10.2.0.0/16 [110/75]`.

# Teste simulado 3

## Grupo 1 — Escalonamento e gestão de filas
A diferenciação de serviço num router depende fortemente das disciplinas de escalonamento e de gestão de filas.

(i) Descreva FIFO, Priority Queuing, CBQ, WRR e WFQ. Qual delas pode causar starvation, e como se evita?

(ii) Um link de 10 Mbps usa WFQ com peso = precedência IP + 1. Estão ativos 2 fluxos de precedência 0, 3 fluxos de precedência 1 e 1 fluxo de precedência 5. Calcule a largura de banda atribuída a cada fluxo. O que acontece quando o fluxo de precedência 5 termina?

(iii) Compare RED, RIO/WRED e ECN. Porque é que o ECN é preferível para tráfego interativo, e o que significam os bits ECT e CE?

## Grupo 2 — Medição ao pacote e ao fluxo
Com o aumento dos débitos, medir tráfego tornou-se tão difícil como garantir QoS.

(i) Compare a monitorização ao pacote (ex.: tcpdump) com a medição de fluxos (ex.: NetFlow/IPFIX): granularidade, volume de dados, custos e informação perdida. Defina fluxo e explique em que situações se remove uma entrada da flow cache.

(ii) Discuta as técnicas de filtragem, agregação e amostragem quanto à precisão, memória e generalidade. Proponha como as combinaria num link de alto débito. Que desafios trazem a encriptação (TLS) e a identificação por porto, e que direções de investigação respondem a esses desafios?

## Grupo 3 — BGP
O BGP é o protocolo que interliga os sistemas autónomos da Internet e permite aplicar políticas de encaminhamento.

(i) Descreva o funcionamento do BGP: estabelecimento de sessão, tipos de mensagens, keepalive/hold time, eBGP vs iBGP e os atributos ORIGIN, AS_PATH e NEXT_HOP. Porque é que o iBGP precisa de full mesh, e como se reduz esse requisito?

(ii) Uma empresa com o AS 65010 está ligada ao ISP A e ao ISP B e tem dois prefixos, P1 e P2. Quer que o tráfego de entrada para P1 chegue pelo ISP A e o de P2 pelo ISP B, mantendo redundância, e não quer servir de trânsito entre os dois ISPs. Proponha a configuração de políticas BGP e justifique.

(iii) O router R1 só deve aceitar do vizinho rotas **originadas** no AS 4. Que atributo usaria e como escreveria o filtro?

# Teste simulado 4

## Grupo 1 — DiffServ em concreto
A diferenciação de serviços recorre a uma marca no cabeçalho IP que determina o tratamento em cada nó.

(i) Descreva a estrutura do DS-field e a relação entre DSCP e PHB. Compare os PHB EF e AF e explique o significado de *i* e *j* em AFij. Qual o código binário de EF e de AF31?

(ii) Uma universidade quer tratar de forma diferente: telefonia IP, videoconferência, aplicações de gestão (ERP), navegação web e backups noturnos. Defina as classes, a marcação DSCP e os mecanismos a aplicar nos nós de ingress e de core para cada uma. Que parte disto ficaria no SLA, na SLS e na TCS?

## Grupo 2 — QoS, QoE e disponibilidade
A qualidade percebida pelo utilizador nem sempre acompanha as métricas de rede.

(i) Distinga QoS, QoE e QoP. O que é o MOS e como é obtido hoje? Que parâmetros de QoS mais afetam a QoE de uma chamada VoIP?

(ii) Um serviço de streaming regista, num vídeo de 10 minutos, um startup delay de 3 s e 3 paragens de 4 s cada. Calcule o rebuffering ratio e indique que outras métricas de QoE recolheria. Explique como poderia inferir a QoE a partir de métricas de QoS medidas na rede.

(iii) Segundo a Y.1540, quando é que uma porção da rede se considera disponível? Qual é o parâmetro de decisão?

## Grupo 3 — Encaminhamento e QoS
As configurações dos protocolos de encaminhamento têm implicações diretas na qualidade de serviço.

(i) Compare link state e distance vector quanto a complexidade das mensagens, convergência, robustez e escalabilidade. Explique o algoritmo DUAL do EIGRP e a vantagem da topology table.

(ii) Entre dois routers existem dois caminhos:
- **Caminho A:** dois saltos, um link de 100 Mbps (delay 100 µs) e um de 10 Mbps (delay 1000 µs)
- **Caminho B:** um salto, um link T1 de 1544 kbps (delay 20 000 µs)

Indique o caminho escolhido pelo RIP, pelo OSPF e pelo IGRP/EIGRP (métrica por defeito), mostrando os cálculos. Discuta o que isto revela sobre a importância da escolha de métricas e pesos para a QoS (engenharia de tráfego).

# Teste simulado 5 (baseado nos exemplos dos slides)

## Grupo 1 — Controlo de tráfego num nó DiffServ
O controlo de tráfego numa rede IP tem de lidar com tráfego variável, incerto e nem sempre controlável.

(i) Indique os objetivos genéricos e específicos do controlo de tráfego e os 4 mecanismos autónomos principais. Explique porque é que a latência da rede (t_prop >> t_pkt) e o excesso de reatividade dificultam o controlo.

(ii) Num router DiffServ, uma configuração típica (Cisco) coloca o tráfego **EF numa Priority Queue** e serve as classes **AF e default com WFQ**. Justifique esta combinação. Que risco introduz a PQ, e onde e como deve ser mitigado? Explique como o RIO/WRED trata as 3 precedências de descarte dentro de uma classe AF.

## Grupo 2 — Vantage points
Considere a rede seguinte. Um **router** liga a Internet, um **switch** e o host **128.2.1.1**. O switch liga os hosts **128.1.1.1** e **128.1.1.2** (servidor web) e um **hub**, ao qual estão ligados os hosts **128.1.1.3 a 128.1.1.32**. Existem os sensores:
- **A**: interface router–Internet
- **B**: interface router–switch
- **C**: interface router–128.2.1.1
- **D**: no host 128.1.1.1
- **E**: porta SPAN do switch
- **F**: ligação switch–hub
- **G**: log HTTP do servidor 128.1.1.2
- **H**: sniffer de todo o tráfego **TCP** no hub

(i) Para cada um dos fluxos seguintes, indique que sensores o observam: (a) 128.1.1.1 ↔ 128.2.1.1; (b) 128.1.1.5 ↔ Internet; (c) cliente na Internet → HTTP em 128.1.1.2; (d) 128.1.1.3 ↔ 128.1.1.4.

(ii) Escolha um conjunto mínimo de sensores que cubra todo o tráfego e discuta a redundância resultante. Para o sensor E, que vantagem teria substituir o SPAN por um TAP?

## Grupo 3 — Configurações de encaminhamento (exemplos NewYork / Chicago / Ames / Paris)
O router NewYork tem: Ethernet0 (10 Mbps, 172.16.1.0/24), Serial0 para Chicago (T1) e Serial1 para Ames, configurada com `bandwidth 56`. O router NewYork2 (ABR) liga-se ao NewYork por Ethernet (área 0) e ao Paris por uma série de 56 kbps (área 1). O Paris tem uma Ethernet e redistribui rotas RIP com `redistribute rip metric 100 subnets`.

(i) Calcule os custos OSPF das 3 interfaces do NewYork. Explique os valores das entradas seguintes:
- `O 172.16.50.0 [110/74] via Serial0`
- `O IA 10.0.1.0 [110/1795]`
- `O IA 10.0.2.0 [110/1805]`
- `O E2 10.0.3.0 [110/100]`

Que tipo de router é o Paris?

(ii) Na mesma topologia a correr RIP, a rede de Ames (172.16.100.0) está a 1 salto pela ligação de 56 kbps e a 2 saltos via Chicago (T1). Que rota escolhe o RIP, porquê, e que problema de QoS isso causa? Como resolveria com `offset-list`? O que mostra `[120/2]` depois da alteração?

(iii) Aplique o algoritmo de Dijkstra a partir de **u** no grafo com os links:
- u–v = 2, u–x = 1, u–w = 5
- v–x = 2, v–w = 3
- x–w = 3, x–y = 1
- w–y = 1, w–z = 5
- y–z = 2

Indique a ordem pela qual os nós são fixados, o custo e o próximo salto para cada destino. Que caminho para z seria escolhido com pesos **Unit**? Comente.

# Tópicos de resposta

## Teste 1
**G1 (i)** IntServ tem estado **por fluxo** em todos os routers, sinalização **RSVP**, controlo de admissão e reserva em todo o caminho, e garantias **muito boas** (Guaranteed Service / Controlled Load). DiffServ tem estado **por classe** (agregado), **sem sinalização**, complexidade na periferia e core simples, e garantias **médias**. O IntServ não escala porque o core teria milhões de fluxos: memória, overhead de sinalização, e classificação e policing por fluxo em cada router.

**G1 (ii)** **RSVP + DiffServ**: IntServ/RSVP no acesso, onde há poucos fluxos, com reserva e admissão por fluxo. No edge do core, os fluxos são agregados e marcados com DSCP (ex.: EF), e o core só faz classificação BA + escalonamento. Alternativa: Aggregated RSVP (RFC 3175). As mensagens RSVP atravessam o core DiffServ de forma transparente.

**G2 (i)** **OWD** vai do 1.º bit enviado ao último bit recebido. **IPDV** é a diferença entre OWDs (no IETF, entre pacotes consecutivos). **IPLR** = perdidos / enviados. One-way é preferível porque os caminhos são **assimétricos** (filas e recursos diferentes em cada sentido). O problema é a **sincronização de relógios**. O IPDV não precisa dela porque o offset dos relógios cancela-se na diferença.

**G2 (ii)** As perdas estão nos pacotes 4, 9, 10 e 16, logo **IPLR = 4/20 = 20%**. Loss distances: **0, 5, 1, 6**. Loss periods: **3** (começam em 4, 9 e 16; o 10 continua o período do 9). Perdas em rajada degradam mais a voz, porque os codecs e o PLC escondem perdas isoladas mas não rajadas. O playout buffer dimensiona-se pelo **IPDV máximo** (percentil alto), equilibrando o atraso extra com a perda por chegada tardia.

**G3 (i)** Cada router envia periodicamente aos vizinhos a sua tabela (destino, distância), e atualiza-a com Bellman-Ford. Exemplo: falha o link B–C. B deixa de ter rota direta para C, mas A anuncia "C a 2", e B passa a acreditar em "C a 3 via A". A então atualiza para 4, e assim sucessivamente até ao infinito (16 no RIP). Isto cria ciclos e convergência lenta.

**G3 (ii)**
- **Split horizon**: não anuncia uma rota pela interface por onde a aprendeu.
- **Poison reverse**: anuncia essa rota de volta com métrica 16.
- **Triggered updates**: envia logo após uma mudança (mais tráfego).
- **Holddown**: durante um tempo, ignora "melhores" rotas para um destino que caiu.

Estas técnicas não resolvem topologias em anel. O RIP só serve redes pequenas: métrica em saltos (ignora largura de banda), diâmetro máximo de 15, tabela completa a cada 30 s e convergência lenta.

## Teste 2
**G1 (i)** **Policing** verifica a conformidade e **descarta ou marca**, sem atrasar. **Shaping** **atrasa** pacotes num buffer para impor o perfil. O **leaky bucket** envia a taxa constante e elimina rajadas. O **token bucket** só transmite com tokens e **permite rajadas até b**.

**G1 (ii)** b = 500 kB = 4 Mb. Em T = 2 s: r·T + b = 4 + 4 = **8 Mb**. Na rajada de 6 Mb no instante 0, só **4 Mb** são conformes (os tokens do bucket). Com **policer**, os 2 Mb restantes são descartados ou remarcados (out-of-profile). Com **shaper**, os 2 Mb ficam em fila e saem à taxa r, ou seja, ao fim de cerca de 1 s.

**G1 (iii)**
- **srTCM**: CIR, CBS, EBS; buckets Tc e Te enchidos à CIR. Verde se B ≤ Tc, amarelo se B ≤ Te, senão vermelho. Serve quando só a **dimensão da rajada** importa.
- **trTCM**: CIR + PIR, CBS + PBS. Vermelho se exceder Tp, amarelo se exceder Tc, senão verde. Serve quando é preciso **policiar também o pico** (ex.: AF com taxa de pico).

**G2 (i)** O vantage point é o local de observação, e determina o que se vê e com que granularidade. O objetivo é ter cobertura sem dados redundantes. **SPAN** é barato mas **perde pacotes com carga alta**. **TAP** é passivo e inline e faz uma cópia **completa e exata**. **Centralizado**: visão integrada mas problemas de escalabilidade. **Distribuído**: processamento local, mais coordenação.

**G2 (ii)** Colocar um **TAP** na ligação à Internet, porque o SPAN perderia pacotes a 10 Gbps. Medição **passiva**, porque não pode perturbar a rede. Usar **fluxos (IPFIX/NetFlow)** em vez de pacotes, por causa do volume, com **amostragem 1-em-n** e **agregação** por aplicação e por utilizador. Processamento distribuído com coletor central. Identificar aplicações pelo porto é pouco fiável, logo é preciso classificação comportamental/ML.

**G2 (diferenciação ativa/passiva, útil em várias perguntas)** **Ativa**: injeta probes (ping, OWAMP); é versátil, mas o overhead perturba a rede. **Passiva**: observa tráfego real (SNMP, NetFlow, tcpdump); não é intrusiva, mas gera grande volume de dados e a medição edge-to-edge é difícil.

**G3 (i)** Na área 0 (backbone), todas as áreas sumariam as suas rotas e o SPF corre por área, o que reduz o impacto das mudanças.
- **Internal**: todas as interfaces numa área. **Backbone**: tem interface na área 0. **ABR**: liga várias áreas e sumaria. **ASBR**: redistribui rotas externas.
- **LSAs**: 1 (router), 2 (network, gerado pelo DR), 3 (summary, gerado pelo ABR), 4 (rota para o ASBR), 5 (externas).
- **DR/BDR**: centralizam a troca de LSAs na rede multiacesso, o que reduz tráfego e mantém as bases sincronizadas.

**G3 (ii)** Área **totally stubby**: sem LSA 3/4/5, só uma default para o ABR, o que poupa memória, CPU e o link lento. Custo de 56 kbps: 10⁸ / 56 000 ≈ **1785**. Caminho: 1 + 64 + 10 = **75**. `O IA` significa rota **inter-área**, com AD 110 e custo 75.

## Teste 3
**G1 (i)**
- **FIFO**: sem diferenciação.
- **PQ**: prioridade estrita; causa **starvation**, que se evita com policing e controlo de admissão da classe prioritária.
- **CBQ**: x_i bytes por fila em round-robin; sem starvation, mas escala mal.
- **WRR**: pesos fixos; work-conserving e garante largura de banda mínima.
- **WFQ**: fração W_i/ΣW; pesos dinâmicos e justo.

**G1 (ii)** Pesos: 2×1 + 3×2 + 1×6 = **14**. Precedência 0: 10/14 ≈ **0,71 Mbps** cada. Precedência 1: 20/14 ≈ **1,43 Mbps** cada. Precedência 5: 60/14 ≈ **4,29 Mbps**. Quando o fluxo de precedência 5 termina, a soma passa a 8: a precedência 0 fica com 1,25 Mbps e a precedência 1 com 2,5 Mbps cada (WFQ é work-conserving e redistribui).

**G1 (iii)**
- **RED**: descarte aleatório entre min_th e max_th; notificação implícita e indiscriminada.
- **RIO/WRED**: limiares diferentes para in e out-of-profile (ou por precedência); descarta primeiro o out.
- **ECN**: **marca** em vez de descartar, logo não há retransmissão nem perda de dados, o que é bom para tráfego interativo.
- **ECT**: posto pela fonte, indica transporte ECN-capable. **CE**: posto pelo router, indica congestão.

**G2 (i)** **Pacote**: granularidade máxima e informação de aplicação, mas caro e com volume enorme; usa snaplen (40 B para IP+TCP). **Fluxo**: mesmo 5-tuplo + ToS + interfaces, próximos no tempo; muito menos volume, mas perde o timing fino e exige CPU e memória para a cache. Uma entrada sai da flow cache por **timeout de inatividade**, **cache cheia** ou **fluxo longo** (ex.: 30 min, para exportar estatísticas e evitar overflow).

**G2 (ii)**
- **Filtragem**: exata, restrita e sem memória.
- **Agregação**: exata, restrita e com um bin por valor.
- **Amostragem**: aproximada, geral e sem memória (PSAMP).

Combinação típica: filtrar o tráfego relevante, amostrar 1-em-n e agregar por fluxo. Desafios: o porto é pouco fiável e o TLS esconde o payload. As respostas da investigação (T05) são a classificação comportamental com **AI/ML**, a **In-band Network Telemetry**, e a monitorização baseada em SDN/P4 e na cloud.

**G3 (i)** Sessão **TCP/179** entre vizinhos configurados manualmente. Primeiro troca a tabela completa, depois updates incrementais.
- **Mensagens**: OPEN, UPDATE, NOTIFICATION (fecha a sessão) e KEEPALIVE (60 s; hold time 180 s).
- **eBGP**: entre ASs, altera o NEXT_HOP. **iBGP**: dentro do AS, **não** altera o NEXT_HOP.
- **ORIGIN**: como a rota foi injetada. **AS_PATH**: ASs atravessados; serve para escolher a rota e para **detetar loops**.
- O iBGP precisa de full mesh porque um router iBGP não reanuncia a outro iBGP rotas aprendidas por iBGP (prevenção de loops). Reduz-se com **route reflectors** ou **confederations**.

**G3 (ii)** Anunciar **P1 e P2 aos dois ISPs**, para haver redundância. Para o ISP B, anunciar P1 com **AS-path prepend** (ex.: `65010 65010 65010`); para o ISP A, fazer o mesmo com P2. Assim, a Internet prefere o AS_PATH mais curto: P1 entra por A e P2 entra por B. Para **não ser trânsito**, aplicar um filtro de saída que só anuncia rotas originadas no próprio AS (`ip as-path access-list` com `^$`), ou uma prefix-list só com P1 e P2.

## Teste 4
**G1 (i)** O DS-field é o byte ToS/Traffic Class: **6 bits DSCP + 2 bits ECN**. O DSCP escolhe o **PHB** em cada nó.
- **EF**: baixo atraso, jitter e perda, com largura de banda garantida ("linha virtual"). EF = **101110** (46).
- **AF**: 4 classes × 3 precedências de descarte. Em AFij, *i* = classe (recursos) e *j* = drop precedence. AF31 = **011010**.

**G1 (ii)**

| Serviço | Classe | Tratamento |
|---|---|---|
| VoIP | **EF** | policing estrito no ingress (descarta o excesso), **PQ** no core |
| Videoconferência | **AF41** | WFQ com peso alto, WRED |
| ERP | **AF2x/AF3x** | WFQ, WRED/RIO, remarcação out-of-profile para precedência alta |
| Web | **DF (CS0)** | best-effort |
| Backups | **CS1** (scavenger) | peso mínimo |

No ingress: classificação MF + meter/marker/policer/shaper. No core: só BA + escalonamento + AQM. O **SLA** é o contrato (administrativo e técnico). A **SLS** tem os parâmetros técnicos (ex.: atraso < 150 ms, perda < 1%). A **TCS** tem as regras de classificação e TC (ex.: token bucket da classe EF).

**G2 (i)** **QoS**: métricas de rede/operacionais. **QoE**: perceção do utilizador e expectativas. **QoP**: visão integrada de Performance, Perception e Protection. O **MOS** é uma escala de 1 a 5; hoje obtém-se por modelos objetivos (PESQ P.862, POLQA P.863, PEVQ para vídeo, ML). Na VoIP, a QoE depende sobretudo de largura de banda, perda, jitter e latência (ITU: até 150 ms é bom, 150–400 ms tolerável, acima de 400 ms mau).

**G2 (ii)** Rebuffering = 12 s / 600 s = **2%**. Outras métricas: startup delay, bitrate médio e mudanças de bitrate, falhas de reprodução. A QoE pode inferir-se de medições de QoS (débito disponível, perda, RTT) com modelos de **ML** treinados com MOS ou métricas do player.

**G2 (iii)** Uma porção da rede está disponível num intervalo (ex.: 5 min) se **IPLR < c1** (ex.: 0,75). O **IPLR é o único parâmetro** de decisão.

**G3 (i)** **LS**: mais mensagens, convergência rápida, mais robusto e estável, mas menos escalável (usa áreas). **DV**: menos mensagens, convergência lenta (loops, count-to-infinity). **DUAL**: a topology table guarda todas as rotas por destino; se a melhor falha, usa logo uma alternativa (feasible successor); se não houver, **pergunta aos vizinhos**. Resultado: convergência rápida, com updates só quando há mudanças.

**G3 (ii)**
- **RIP**: A = 2 saltos, B = 1 salto, logo escolhe **B**, o pior caminho.
- **OSPF**: A = 1 + 10 = 11, B = 10⁸ / 1 544 000 ≈ 64, logo escolhe **A**.
- **IGRP**: A = 10⁷ / 10 000 + (100 + 1000)/10 = 1000 + 110 = **1110**; B = 10⁷ / 1544 + 20 000/10 ≈ 6476 + 2000 = **8476**, logo escolhe **A**. No EIGRP, as métricas são × 256 e a escolha é a mesma.

Conclusão: a métrica e os pesos configurados (Unit, InvCap, L2-norm) decidem se o tráfego segue pelo link lento. Isto afeta atraso, perda e congestão, ou seja, a QoS (é engenharia de tráfego). Uma má configuração (redistribuição sem filtros, timers, AD) também pode causar loops, instabilidade e convergência lenta.

## Teste 3 (complemento)
**G3 (iii)** Usa-se o atributo **AS_PATH**, com uma AS-path access-list e uma expressão regular: `ip as-path access-list 1 permit ^4$`, aplicada à entrada do vizinho (`neighbor … filter-list 1 in`, ou num route-map com `match as-path 1`). A expressão `^4$` aceita só caminhos compostos apenas pelo AS 4, ou seja, prefixos originados no AS 4 e aprendidos diretamente dele.

## Teste 5
**G1 (i)** Objetivos genéricos: proteger a rede e o utilizador, otimizar o uso dos recursos e evitar a propagação de condições adversas. Objetivos específicos: suportar serviços diversos, dar feedback às camadas superiores, minimizar a complexidade, maximizar a utilização e satisfazer a QoS mesmo sob congestão. Os 4 mecanismos autónomos são **policing, shaping, queuing/scheduling e AQM**.

Com t_prop >> t_pkt, quando o sinal de congestão chega à fonte já há muitos pacotes em trânsito, logo a reação chega tarde. Um controlo demasiado reativo cria **oscilações**. Além disso, há tráfego que não é controlável.

**G1 (ii)** EF na PQ dá o **menor atraso e jitter** possíveis, como precisa a voz. WFQ nas classes AF e default garante largura de banda mínima e justiça entre classes. O risco da PQ é a **starvation** das outras filas. Mitiga-se com **policing estrito do EF no ingress** (o excesso é descartado) e controlo de admissão, para que o EF seja uma fração pequena do link.

Dentro de uma classe AF, o RIO/WRED usa limiares diferentes por precedência: descarta primeiro o **AFx3**, depois o **AFx2** e por último o **AFx1**.

**G2 (i)**
- (a) **B, C, D, E**
- (b) **A, B, E, F**, e também **H** se for TCP
- (c) **A, B, E, G** (o G só vê o HTTP/HTTPS de que 128.1.1.2 é servidor)
- (d) **só H**, e só se for TCP; tráfego UDP entre hosts do hub não é visto por nenhum sensor

**G2 (ii)** Um conjunto mínimo é **{C, E, H}**:
- **E** vê todo o tráfego que atravessa portas do switch;
- **H** vê o tráfego TCP interno ao hub (o tráfego não-TCP interno ao hub fica sem cobertura, o que mostra que nenhum conjunto destes sensores cobre tudo);
- **C** vê o tráfego de 128.2.1.1 para a Internet, que não passa pelo switch.

Há redundância: o tráfego hub ↔ fora é visto duas vezes, em E e em H. É o compromisso entre cobertura e dados repetidos. Um TAP em vez de SPAN daria uma cópia completa e exata, **sem perder pacotes com carga alta**.

**G3 (i)** Custos das interfaces do NewYork: Ethernet0 = 10⁸/10⁷ = **10**; Serial0 (T1) = **64**; Serial1 (56 kbps) = **1785**.
- **[110/74]** = 64 (T1 até Chicago) + 10 (Ethernet de Chicago).
- **10.0.1.0 [110/1795]** = 10 (Ethernet até ao NewYork2) + 1785 (série de 56 kbps). É `O IA` porque está noutra área (área 1).
- **10.0.2.0 [110/1805]** = 10 + 1785 + 10 (Ethernet do Paris).
- **O E2 [110/100]**: rota externa redistribuída. No tipo E2 o custo é só a métrica externa (100), sem somar o custo interno; no tipo E1 somar-se-ia.

O Paris é **ASBR** (redistribui RIP) e router interno da área 1. A AD do OSPF é 110.

**G3 (ii)** O RIP escolhe a rota de **1 salto pela ligação de 56 kbps**, porque só conta saltos. Isso dá muito atraso e congestão: má QoS. O `offset-list` aplicado na Serial1 soma, por exemplo, 2 à métrica aprendida por essa interface, e a rota via Chicago (2 saltos) passa a ser a melhor. `[120/2]` significa AD 120 (RIP) e métrica de 2 saltos, via Chicago. O OSPF já evitava o problema sozinho, porque o custo depende da largura de banda.

**G3 (iii)** Ordem pela qual os nós são fixados: **x(1)**, depois y(2) e v(2) (empate), **w(3)**, **z(4)**.

| Destino | Custo | Caminho | Próximo salto |
|---|---|---|---|
| x | 1 | u–x | x |
| v | 2 | u–v | v |
| y | 2 | u–x–y | x |
| w | 3 | u–x–y–w | x |
| z | 4 | u–x–y–z | x |

Com pesos **Unit**, o caminho para z é **u–w–z** (2 saltos), cujo custo real é 5 + 5 = 10, contra 4 no caminho ótimo. A heurística dos pesos (Unit, InvCap, L2-norm) muda os caminhos e, com eles, a carga e o atraso: é engenharia de tráfego.
