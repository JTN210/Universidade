# Como usar este resumo

- Está organizado pelos temas das aulas (T01 a T06). Em cada tema há primeiro **a ideia geral** (o "porquê"), depois **os mecanismos explicados passo a passo**, **exemplos resolvidos** e, no fim, **perguntas prováveis**.
- Tudo foi verificado contra os slides (T01–T06), incluindo as tabelas e figuras. O que aparece marcado com **(complemento)** não vem nos slides: é contexto das RFCs/normas ou de livros (Kurose, Cisco) que ajuda a perceber e a escrever respostas mais completas. Usa-o para justificar, não como "matéria a decorar".
- No T06, os slides avisam que as partes mais práticas (exemplos de configuração) são apresentadas depressa nas aulas e ficam para **estudo autónomo** — mas podem sair.
- O teste tem perguntas de desenvolvimento em 3 grupos (mecanismos/modelos de QoS, monitorização, encaminhamento), quase sempre com a estrutura **(i) explique o conceito** + **(ii) aplique/conceba uma solução e justifique**. No fim há uma secção com **respostas-modelo às questões exemplo**, seguida das **respostas às perguntas prováveis** de cada tema.

# T01 — QoS em redes IP: motivação, requisitos, QoS / QoE / QoP

## 1. O que é QoS e porque é preciso

**Qualidade de Serviço (QoS)** é o nível de desempenho e de garantia que a rede tem de oferecer para satisfazer os requisitos de um tráfego ou serviço. Mede-se por parâmetros objetivos: **atraso, variação do atraso (jitter), perda, largura de banda, disponibilidade**, tempo médio entre falhas, etc.

O contexto atual é o do "**everything over IP**" (voz, vídeo, dados, controlo industrial, tudo convergiu para IP) e do "**IP everywhere**" (redes fixas, móveis, IoT). Com isto surge a necessidade de **diferenciar serviços** (tratar de forma diferente tráfegos com necessidades diferentes, *context awareness*). Os desafios são *keep it simple* (não complicar o IP) e *make it consistent* (o serviço tem de ser previsível de ponta a ponta).

**Porque é que o IP, por si só, não chega:**

- O IP é **datagrama, sem conexão e best-effort**: cada pacote é encaminhado de forma independente, sem reserva de recursos e sem garantias. Isto torna-o simples, robusto e escalável (foi por isso que ganhou).
- O problema: a qualidade é **boa com pouca carga e má com congestão**, e quando há congestão **todo o tráfego sofre por igual** (degradação indiferenciada). Um router FIFO não distingue uma chamada de voz de um download.
- A congestão é tolerável para tráfego elástico (e-mail, FTP: o TCP abranda e o utilizador quase não nota), mas **intolerável para voz, tempo real e serviços interativos** (uma chamada com 500 ms de atraso ou com 10% de perdas fica inutilizável).

**De onde vem o atraso de um pacote (complemento, útil para justificar respostas):**

| Componente | Origem | Depende de |
|---|---|---|
| Processamento | analisar o cabeçalho, consultar a tabela | CPU/hardware do router (µs) |
| **Fila (queuing)** | esperar que os pacotes à frente saiam | **carga / congestão** — é a componente variável, a que a QoS controla |
| Transmissão | colocar os bits no link = L/R | tamanho do pacote L e débito do link R |
| Propagação | o sinal viajar = d/v | distância (≈ 5 µs/km em fibra) |

A QoS atua sobretudo na **componente de fila**: decide *quem espera*, *quanto espera* e *quem é descartado* quando a fila enche. É também a componente que gera o **jitter** (filas que crescem e esvaziam).

## 2. Classificação das aplicações

| Tipo | Exemplos | Requisitos | Adapta-se? |
|---|---|---|---|
| **Tempo-real rígido (hard RT)** | VoIP clássico, emulação de circuitos | atraso e jitter apertados, perda baixa | **não** — ou tem os recursos ou falha |
| **Tempo-real adaptativo (soft RT)** | streaming A/V, videoconferência adaptativa | largura de banda mínima + limites de atraso/jitter | sim, dentro de limites (baixa o bitrate, aumenta o buffer) |
| **Elásticas** | FTP, SSH, e-mail, web (TCP) | querem muita largura de banda, toleram atraso; **não toleram perda de dados** (o TCP retransmite) | sim — usam o que houver |

- As aplicações adaptativas têm **limites**: com a infraestrutura saturada nem elas funcionam, e as hard-RT nunca se adaptam. Logo, **a rede tem de ganhar novas funcionalidades** (não basta deixar a adaptação às aplicações).
- O Kurose (nos slides) diz que uma aplicação precisa do transporte em 4 dimensões: **integridade dos dados** (sem perdas ou tolerante a perdas), **timing** (baixo atraso), **throughput** (mínimo garantido ou elástico) e **segurança** (cifra, integridade).

| Aplicação | Perdas | Throughput | Sensível ao tempo |
|---|---|---|---|
| Transferência de ficheiros, e-mail, web | sem perdas | elástico | não |
| Áudio/vídeo em tempo real | tolera perdas | áudio 5 kbps–1 Mbps; vídeo 10 kbps–5 Mbps | sim, **dezenas de ms** |
| Áudio/vídeo armazenado | tolera perdas | idem | sim, **poucos segundos** (há buffer) |
| Jogos interativos | tolera perdas | alguns kbps ou mais | sim, **dezenas de ms** |
| Mensagens de texto | sem perdas | elástico | sim e não |

**Intuição:** a voz *tolera* um pouco de perda (o codec disfarça um pacote perdido) mas *não tolera* atraso; um ficheiro *tolera* atraso mas *não tolera* perda. É por isso que o tratamento ideal é diferente: para a voz, prioridade e filas curtas; para dados, débito e retransmissão.

## 3. Normas e limiares

- **ITU-T Y.1540** define os **parâmetros** de desempenho de transferência de pacotes IP: **IPTD** (atraso), **IPDV** (variação do atraso), **IPLR** (taxa de perda), **IPER** (taxa de pacotes com erro). Também define a **disponibilidade**.
- **ITU-T Y.1541** define **classes de QoS de rede** com **objetivos numéricos** para esses parâmetros (valores entre interfaces de rede, NI-NI).

Classes Y.1541 (tabela dos slides; U = não especificado). Os valores são ajustados consoante as aplicações colocadas em cada classe, com inputs do IETF.

| | Classe 0 | Classe 1 | Classe 2 | Classe 3 | Classe 4 | Classe 5 |
|---|---|---|---|---|---|---|
| Tipo | tempo real / interativo | tempo real / interativo | transacional / interativo | transacional / interativo | não interativo | não especificado |
| IPTD | 100 ms | 400 ms | 100 ms | 400 ms | 1 s | U |
| IPDV | 50 ms | 50 ms | U | U | U | U |
| IPLR | 10⁻³ | 10⁻³ | 10⁻³ | 10⁻³ | 10⁻³ | U |
| IPER | 10⁻⁴ | 10⁻⁴ | 10⁻⁴ | 10⁻⁴ | 10⁻⁴ | U |

Como ler: as classes 0 e 1 são as únicas com limite de **jitter** (voz, videoconferência); 0 e 2 são as de **atraso mais curto** (muito interativas); a classe 4 só exige baixa perda (transferências, streaming); a classe 5 é best-effort.

- **Atraso num sentido (OWD/IPTD) e interatividade (ITU, G.114):**
  - **0–150 ms → boa interatividade** (a maioria dos utilizadores não nota)
  - **150–400 ms → tolerável** (aceitável se houver justificação, ex.: ligações intercontinentais/satélite)
  - **> 400 ms → má interatividade** (as pessoas começam a falar por cima umas das outras)
- **RFC 4594** (F. Baker, 2006): guia de configuração das **classes de serviço DiffServ** por tipo de aplicação. Nos slides do T01 aparece com a **tolerância de cada classe a perda, atraso e jitter**; nos do T03, com os **mecanismos** de cada classe (tabela completa no T04 §6).

## 4. "Basta sobredimensionar?" — Perspetivas sobre QoS

A pergunta clássica é: se a largura de banda é barata, porque não pôr links tão grandes que nunca haja congestão? Não chega, porque:

1. **A largura de banda continua a ser limitada** para muitos utilizadores e ISPs (acesso, redes móveis, ligações internacionais), e os recursos têm de ser usados de forma **racional e eficiente** (sobredimensionar é caro e o tráfego cresce sempre).
2. Há **outros problemas de desempenho** além da capacidade (rajadas instantâneas, falhas, caminhos assimétricos), e é preciso **diferenciar** — mesmo num link folgado, uma rajada momentânea atrasa a voz.
3. Continuam a aparecer **aplicações exigentes e heterogéneas** (GRID, Big Data, multimédia UHD) e o número de utilizadores cresce (Cisco AIR 2018–23: 66% da população online, dispositivos ≈ 3× a população, M2M ≈ metade das ligações, 5G > 10%).

**Perspetiva consensual:** são precisos **mecanismos de controlo adicionais** que acomodem a heterogeneidade, satisfaçam requisitos diferentes e **garantam compromissos de QoS**.

**Motivação dos ISPs:** utilizadores mais exigentes, competitividade e **oportunidades de negócio** (vender serviços diferenciados) → contratos **SLA/SLS** e **taxação de acordo com a QoS**.

**Como se faz?** Com novos **modelos de serviço, protocolos e mecanismos em toda a pilha TCP/IP** (o problema é ortogonal à pilha: há QoS na camada de ligação, na rede, no transporte e na aplicação). Fim a fim **não há uma solução única** (cada domínio tem a sua tecnologia e a sua política), por isso é **difícil dar garantias fim a fim**.

## 5. QoE — Quality of Experience

A **QoE** é a **perspetiva do utilizador**: a qualidade *percebida*, que depende das expectativas, do contexto e do conteúdo, não só da rede.

- **CTA**: grau de "*delight or annoyance*" do utilizador com uma aplicação ou serviço.
- **QUALINET**: resulta do **cumprimento das expectativas** do utilizador em relação à utilidade e/ou prazer, tendo em conta a sua personalidade e estado.

**Relação QoS → QoE:** boa QoS é **necessária mas não suficiente**. Exemplo: o mesmo vídeo com 1% de perda pode ser aceitável num telemóvel e mau numa TV 4K; uma chamada com 200 ms incomoda numa conversa rápida mas não num anúncio unidirecional. A relação também é **não linear** (complemento: a QoE cai depressa quando a QoS passa certos limiares e satura quando a QoS já é boa — a "IQX hypothesis" modela-a como exponencial).

**MOS (Mean Opinion Score)**: a métrica mais usada há décadas para a qualidade global de chamadas de voz. Normalizado pela ITU-T, é uma **medida numérica da qualidade global, tal como julgada por humanos**, de sessões de voz e vídeo, numa escala de **1 (mau) a 5 (excelente)** (complemento: 4 bom, 3 razoável, 2 pobre). Originalmente obtido por **inquéritos a observadores peritos** (a média das notas é o MOS). Como isso é caro e lento, hoje é **produzido por métodos objetivos** que aproximam a avaliação humana. Foi criado para a voz tradicional e adaptado à VoIP no **ITU-T PESQ P.862**, que define como calcular o MOS a partir de vários fatores, como o **codec** da chamada (G.711, G.722, G.723.1, G.729), que difere na taxa de compressão e na largura de banda.

| Modelo | Norma | Para quê |
|---|---|---|
| **PESQ** | ITU-T P.862 | voz; compara o sinal original com o degradado |
| **NPESQ** | — | melhoria do PESQ; melhor consistência e linearidade face aos testes subjetivos |
| **POLQA** | ITU-T P.863 | sucessor do PESQ (banda larga/super-larga, HD voice); melhor desempenho |
| **PEVQ** | — | vídeo |
| **Modelos ML** | — | **tendência atual**: inferem QoE a partir de métricas de QoS medidas na rede |

(complemento) Também existe o **E-model (ITU-T G.107)**, que calcula um fator R (0–100) a partir de atraso, perda, codec, etc. e converte-o em MOS — é um modelo *paramétrico* (não precisa do sinal), útil para planeamento.

- **Parâmetros de QoS que afetam a QoE em VoIP:** largura de banda, **perda**, **jitter**, **latência**.
- **Métricas de QoE dos fornecedores de vídeo:**
  - **Startup delay**: tempo desde o "play" até o vídeo começar.
  - **Rebuffering ratio** = tempo parado em rebuffering / duração do vídeo. Ex.: 2 s parado num vídeo de 60 s → 2/60 = **3,3%**. (Normalmente o startup delay **não** entra no rácio.)
  - **Bitrate** médio (mais alto = melhor qualidade) e número de mudanças de bitrate (muitas mudanças incomodam).
  - **Video playback failure**: falha ao arrancar (token expirado, DRM, erro de CDN).

## 6. QoP — e as três perspetivas

| | Natureza | Quem mede / como |
|---|---|---|
| **QoS** | métricas **operacionais/transacionais** da rede; usadas em **decisões em tempo real** (routing, escalonamento) | equipamentos de rede, sondas |
| **QoE** | métricas de **negócio**, centradas no utilizador; medidas **no dispositivo cliente** | ferramentas RUM (Real User Monitoring) e sintéticas: Conviva, Mux, Bitmovin, Akamai |
| **QoP** | visão **unificada** da qualidade de cada componente da cadeia de entrega, relacionada com a QoE | — |

Na Akamai, **QoP = Quality of Performance**: um conjunto de métricas que dá a QoS de **cada componente da cadeia de entrega de vídeo** e se relaciona de perto com as métricas de QoE, para que as equipas de negócio e de operações tenham uma **visão unificada**.

Os slides alargam a ideia: a QoP **vai além do desempenho técnico** e **combina a eficiência da rede com a perceção humana e as garantias de segurança** (o que faltava era uma visão integrada). Tem 3 eixos:

1. **Quality of Performance (desempenho)** — latência, largura de banda (throughput), jitter, perda de pacotes (≈ QoS).
2. **Quality of Perception (perceção)** — QoE (avaliação subjetiva do utilizador final), MOS (1 a 5), fatores de contexto (dispositivo, ambiente, expectativas).
3. **Quality of Protection (proteção)** — segurança dos dados (cifra, integridade, autenticação), disponibilidade (resiliência a falhas, ataques e perda de serviço), privacidade (proteção contra acessos não autorizados e fugas de informação).

Exemplos de métricas de cada eixo (slides "QoP – Exemplos"):

| Eixo | Métricas |
|---|---|
| **Performance** (comportamento técnico) | latência (ms), jitter (ms), throughput (Mbps/Gbps), perda (%), disponibilidade (% uptime), tempo de resposta (ms), erro de bit — BER (ex.: 10⁻⁶) |
| **Perception** (satisfação do utilizador; métricas subjetivas ou híbridas) | MOS (1–5), índice de QoE, TTR — Time To Respond (s, ex.: até a página aparecer), buffering ratio (%), frame rate percebido (FPS) |
| **Protection** (segurança e resiliência) | taxa de deteção de intrusões (IDR), taxa de falsos positivos, tempo de resposta a incidentes, taxa de encriptação ativa (% de tráfego cifrado), logs de integridade, MTBF (tempo médio entre falhas) |

**Ideia-chave:** um serviço pode ter ótima QoS e QoE e mesmo assim ser "de má qualidade" se não for seguro, disponível ou respeitar a privacidade. A QoP junta as três dimensões.

## Perguntas prováveis (T01)

- Porque é que o best-effort não chega? Porque não basta sobredimensionar?
- Distinga aplicações hard-RT, soft-RT e elásticas e os seus requisitos.
- Diferença entre QoS, QoE e QoP. O que é o MOS e como se obtém hoje?
- Calcule um rebuffering ratio. Que outras métricas de QoE recolheria?
- Que limiares de atraso define a ITU para a interatividade?

# T02 — Monitorização de QoS na rede

## 1. Para que serve monitorizar

- **Acompanhar os níveis de QoS** e de desempenho (saber se a rede está a cumprir).
- **Verificar o cumprimento de SLAs** (o ISP tem de provar o que vende; o cliente tem de poder reclamar).
- Dar **feedback aos mecanismos de controlo de tráfego** (ex.: ajustar pesos, rotas, policers).
- **Desencadear recuperação** da rede (detetar falhas e degradação).
- Em geral, suportar a **Traffic Engineering (TE)**: aplicação de tecnologia e princípios científicos à **medição, caracterização, modelação e controlo** do tráfego Internet. A TE está ligada à avaliação de desempenho e à otimização de redes IP operacionais.

**Ideia-chave:** sem medição não há QoS — não se pode controlar o que não se mede, nem garantir um SLA que não se consegue verificar.

## 2. Normalização das métricas

- **IETF IPPM** (IP Performance Metrics WG): RFCs que definem as métricas com rigor (complemento: OWD — RFC 2679/7679, perda — RFC 2680/7680, IPDV — RFC 3393, padrões de perda — RFC 3357) e o **OWAMP** (RFC 4656), protocolo de **medição ativa one-way** que garante **interoperabilidade** entre fabricantes e implementações. (complemento: o **TWAMP**, RFC 5357, é a versão two-way.)
- **ITU-T SG13**: **Y.1540** (parâmetros) e **Y.1541** (objetivos numéricos NI-NI organizados em **classes de QoS IP**; os slides referem 6 classes, 0 a 5).

**Porque normalizar?** Para que "atraso" ou "perda" signifiquem o mesmo para o ISP, para o cliente e para ferramentas diferentes — sem isso, um SLA não é verificável.

## 3. One-way vs two-way

- **Two-way** (ex.: RTT do `ping`): fácil, porque o mesmo relógio marca envio e receção; mas mistura os dois sentidos.
- **One-way** é **mais precisa e útil** porque:
  - os **caminhos são assimétricos** (ida e volta podem seguir rotas diferentes);
  - mesmo no mesmo caminho, a **alocação de recursos difere** entre sentidos (ex.: ADSL, upload ≠ download);
  - as **filas comportam-se de forma diferente** em cada direção (um sentido pode estar congestionado e o outro não);
  - aplicações como streaming dependem sobretudo de um sentido.
- **Problema do one-way: precisa de sincronização de relógios** entre emissor e recetor. Um desvio de 5 ms entre relógios dá um erro de 5 ms no OWD medido. (complemento: soluções — **NTP** (precisão ~ms, insuficiente para LANs), **GPS** (µs), **PTP / IEEE 1588** (sub-µs, com hardware).)

## 4. Tipos de métricas (IPPM)

- **Singleton**: uma instância atómica (ex.: o OWD de *um* pacote).
- **Sample**: conjunto de singletons (ex.: OWD de 1000 pacotes enviados durante 1 min).
- **Statistical**: estatística sobre uma sample — média, mediana, máximo, mínimo, **percentil**, percentil inverso.
- Repetindo samples ao longo do tempo obtêm-se **séries temporais**.

(Nota: para QoS os **percentis** são muitas vezes mais úteis do que a média — um SLA de VoIP interessa-se pelo "99% dos pacotes com atraso < 150 ms", não pela média.)

## 5. Métricas principais

As métricas com mais impacto na QoS são **available bandwidth, OWD/IPTD, ipdv e OWPL/IPLR**. Os nomes mudam consoante o organismo (tabela dos slides):

| Tipo | IETF (IPPM) | ITU | Outras |
|---|---|---|---|
| Atraso | One-way delay (OWD); IP packet delay variation (ipdv); round-trip delay (two-way) | IP packet transfer delay (IPTD); IP packet delay variation (IPDV) | — |
| Largura de banda | Empirical Bulk Transfer Capacity | IP packet throughput (IPPT); IP packet octet throughput (IPOT) | available bandwidth, available capacity, throughput |
| Perda | One-way packet loss (OWPL); one-way loss pattern (OWLP) | IP packet loss ratio (IPLR) | — |
| Outras | — | IP packet error ratio (IPER); spurious IP packet ratio (SPR) | marcas ECN, tamanho da MTU |
| Disponibilidade e fiabilidade | connectivity (one- ou two-way) | % de indisponibilidade (PIU) e de disponibilidade (PIA) do serviço IP | mean downtime, mean time to repair, mean time between failures |

Fórmulas (tabela dos slides; Δt_i = intervalo de medição, C = capacidade do link):

| Métrica | Fórmula |
|---|---|
| Taxa r (bps) | r = Σ bits recebidos / Δt |
| Utilização U | U = r / C |
| IPTD de um pacote | IPTD = t_saída(E) − t_entrada(I) (instante em que sai no ponto de saída menos instante em que entrou) |
| IPTD médio, máximo, mínimo | Σ IPTD / n.º pacotes recebidos; max(IPTD); min(IPTD) |
| ipdv instantâneo | ipdv_pkt = IPTD_pkt − IPTD_(pkt−1) |
| ipdv médio | Σ \|ipdv\| / n.º recebidos (em módulo) |
| ipdv médio com sinal | Σ ipdv / n.º recebidos (positivos e negativos anulam-se) |
| ipdv máximo / mínimo | max(ipdv) / min(ipdv) |
| IPLR total | pacotes perdidos / pacotes enviados (no total) |
| IPLR em Δt | Σ perdidos em Δt / Σ enviados em Δt |

### Largura de banda

- **Capacity**: débito máximo do link/hop/caminho (o caminho está limitado pelo link mais lento, o *narrow link*).
- **Available bandwidth**: capacidade **não usada** tendo em conta a carga atual; varia no tempo (o caminho fica limitado pelo link com menos capacidade livre, o *tight link*).
- **Bulk Transfer Capacity (BTC)**: taxa média de longo prazo que uma conexão **TCP** consegue (≈ goodput); depende também do comportamento do TCP.
- Afetada por: link mais lento do caminho, congestão nos nós, débito dos equipamentos, prioridade no escalonamento.

### Atraso — OWD / IPTD

- Tempo desde que o **1.º bit sai da fonte** até o **último bit chegar ao destino**.
- Afetado por propagação (distância, n.º e tipo de equipamentos), **carga (filas)**, débito dos links e tamanho do pacote.
- Valor positivo, ou **indefinido** se o pacote não chegar num tempo razoável (é perdido).
- **Problema principal: sincronização de relógios.**

### Variação do atraso — IPDV (jitter)

- Diferença entre OWDs de pacotes (consecutivos ou não). **O IETF e a ITU divergem** (figura dos slides, com D_n = atraso do pacote n):
  - **IPPM (IETF)** — entre **pacotes consecutivos**: V_n = D_n − D_(n−1);
  - **ITU** — em relação a um **valor de referência**, o 1.º pacote: V'_n = D_n − D_0.
- Pode ser **positivo, zero, negativo** (o pacote chegou "mais depressa" que o anterior) ou **indefinido** (um dos pacotes perdeu-se).
- **Não precisa de sincronização**: se o relógio do recetor tem offset Δ, ambos os OWD medidos vêm com +Δ e na diferença **o offset cancela-se**: (OWD_i + Δ) − (OWD_(i−1) + Δ) = OWD_i − OWD_(i−1).
- Usos: **dimensionar playout buffers** (o recetor de voz/vídeo retém os pacotes um tempo ≥ ao ipdv máximo, para os reproduzir a ritmo constante) e perceber a **dinâmica das filas**.

Exemplo: OWDs = 50, 53, 49, 60 ms → IPDV (IETF, consecutivos) = +3, −4, +11 ms. Um playout buffer de ~11 ms (ou um percentil alto do IPDV) absorve estas variações; mais buffer = menos pacotes "tardios" mas mais atraso total.

(complemento: o RTP (RFC 3550) usa um jitter suavizado J ← J + (|D| − J)/16, que é o que aparece nas estatísticas do Wireshark.)

### Perda — OWPL / IPLR

- **IPLR = pacotes perdidos / pacotes enviados.**
- Causas: **filas saturadas por congestão** (tail drop) e **descarte intencional** pelos mecanismos de AQM.
- Conta como perdido um pacote que: (i) chegou **depois do limite temporal**, (ii) chegou **corrompido**, (iii) **falhou o reassembly** (fragmentos).
- Também existem **IP Error Ratio (IPER)** e **IP Spurious Ratio** (pacotes que chegam sem ter sido enviados para ali).

**One-way Loss Pattern (RFC 3357)** — a *taxa* de perda não chega; interessa *como* as perdas se distribuem:

- **Loss distance**: diferença entre os números de sequência de **duas perdas sucessivas** (a primeira perda tem distância 0). Ex.: perdas nos pacotes 20 e 50 → distância 30.
- **Loss period**: um período (rajada) começa quando um pacote se perde e o anterior não se perdeu: f(P_i) = 1 e f(P_(i−1)) = 0. Perdas consecutivas pertencem ao mesmo período.

Exemplo dos slides: `r r r x r r x x x r x r r x x x` (16 pacotes), f(P_i) = 0 0 0 1 0 0 1 1 1 0 1 0 0 1 1 1
- Os slides **numeram a partir de P0**, por isso dizem que há **4 loss periods, a começar em P3, P6, P10, P13** (contando a partir de 1 seriam o 4.º, 7.º, 11.º e 14.º pacotes). Comprimentos: 1, 3, 1, 3.
- IPLR = 8/16 = 50%.
- Loss distances (pela ordem das perdas): 0, 3, 1, 1, 2, 3, 1, 1.
- No teste, diz explicitamente se contas a partir de 0 ou de 1.

Exemplo da RFC (nos slides): perdas em T2, T5, T7, T9, T10 → distâncias 0, 3, 2, 2, 1; contador de períodos 1, 2, 3, 4, 4 (o 10 é consecutivo ao 9, logo continua o período 4). Os slides escrevem o resultado como pares <valor, perdido?> para os 10 pacotes:
- Loss-Distance-Stream: {<0,0>, <0,1>, <0,0>, <0,0>, <3,1>, <0,0>, <2,1>, <0,0>, <2,1>, <1,1>}
- Loss-Period-Stream: {<0,0>, <1,1>, <0,0>, <0,0>, <2,1>, <0,0>, <3,1>, <0,0>, <4,1>, <4,1>}

**Porque importa o padrão?** Para a **voz/vídeo**, perdas isoladas são escondidas pelo codec (*packet loss concealment*), mas **rajadas** produzem cortes audíveis/artefactos visíveis. Para o **TCP**, várias perdas na mesma janela podem provocar timeouts (muito piores do que uma perda isolada recuperada por fast retransmit). Duas redes com o mesmo IPLR podem ter QoE muito diferente.

### Disponibilidade (Y.1540)

- Uma porção da rede está **disponível** num intervalo de observação se **IPLR < c1** (ex.: intervalos de 5 min, c1 = 0,75). Caso contrário, está indisponível nesse intervalo.
- O **IPLR é o único parâmetro de decisão**.
- Daqui calcula-se a **percentagem de disponibilidade/indisponibilidade** (ex.: 99,9% = ~8,8 h de indisponibilidade por ano).

## 6. Características de um sistema de monitorização

### Centralizado vs distribuído

- **Centralizado**: os pontos de medição enviam os dados para um **servidor central**. ✅ Visão integrada e consistente, correlação fácil. ❌ **Escalabilidade** (volume de dados a enviar e processar), ponto único de falha, o próprio envio gera tráfego.
- **Distribuído**: processamento **local** em cada ponto de medição (MP) ou no recetor de cada par de MPs; só se enviam resultados/agregados. ✅ Escala. ❌ Exige mais **coordenação** (sincronização, configuração consistente, juntar resultados).

### Vantage points

Onde se observa o tráfego **determina o que se vê** e com que **granularidade**. Um sensor no link de saída para a Internet não vê o tráfego interno; um sensor num host só vê o tráfego desse host.

- Escolher vantage points tem 3 passos: **(1) obter o mapa da rede**, **(2) identificar os vantage points possíveis** (que tráfego passa por cada um), **(3) escolher a cobertura ótima**.
- Objetivo: equilibrar **cobertura completa** com **não afogar em dados redundantes**. Nenhum sensor cobre tudo, e sensores sobrepostos veem o mesmo tráfego duas vezes (mais dados, contagens duplicadas). Vantage points diferentes dão **visibilidade complementar**, por isso a monitorização com vários pontos é essencial (também para segurança).

**Exemplo dos slides** (rede com um router ligado à Internet, a um switch e ao host 128.2.1.1; o switch liga 128.1.1.1, o servidor web 128.1.1.2 e um hub com 128.1.1.3–128.1.1.32):

| Sensor | Onde | O que vê |
|---|---|---|
| A | interface router–Internet | só tráfego entre a rede e a Internet (não vê 128.1.1.1 ↔ 128.2.1.1) |
| B | interface router–switch | tráfego dos hosts "abaixo" do switch, se a outra ponta for 128.2.1.1 ou a Internet |
| C | interface router–128.2.1.1 | só tráfego de/para 128.2.1.1 |
| D | no host 128.1.1.1 | só tráfego de/para 128.1.1.1 |
| E | porta SPAN do switch | tudo o que passa entre portas do switch: de 128.1.1.1 e 128.1.1.2 para qualquer lado, e dos hosts do hub que comunicam para fora do hub |
| F | ligação switch–hub | subconjunto de E: só o tráfego dos hosts do hub que sai do hub |
| G | log HTTP de 128.1.1.2 | só HTTP/S (80/443) em que 128.1.1.2 é o servidor |
| H | sniffer TCP no hub | tráfego (TCP) com origem ou destino num host do hub, incluindo entre eles |

Com H e E, o tráfego de 128.1.1.3 para 128.1.1.1 é visto **duas vezes** — é a redundância de que os slides falam.
- **SPAN / port mirroring**: o switch copia o tráfego de portas/VLANs para uma porta de análise. ✅ Barato, configurável por software. ❌ Com **carga alta pode descartar pacotes** (a porta espelho satura; o mirroring tem baixa prioridade no switch), pode alterar o timing, não copia pacotes com erros.
- **Network TAP**: dispositivo de **hardware inline e passivo** que faz uma **cópia completa e exata** do tráfego (inclui erros, timing fiel). ❌ Custa dinheiro, obriga a interromper o link para instalar.

### Offline vs online

- **Offline**: guarda-se o tráfego/registos e analisa-se depois. Para **decisões de longo prazo**, visão geral, planeamento de capacidade, **accounting**/faturação, diagnóstico forense. Dificuldades: **grandes volumes de dados** a guardar, **privacidade** (anonimização), representatividade dos traces.
- **Online** (tempo real ou quase): **feedback de curto/médio prazo** ao routing e ao policing, deteção de ataques/anomalias. Tem de ser **pouco intrusivo** e **rápido**: o processamento tem de acompanhar o débito do link.

(complemento — números para justificar a dificuldade online: a 10 Gbps com pacotes mínimos (64 B + overhead) chegam ~14,9 milhões de pacotes/s, ou seja **~67 ns por pacote**; capturar 10 Gbps a cheio dá **~1,25 GB/s ≈ 4,5 TB por hora**.)

**Soluções** para estes problemas: **amostragem, filtragem e agregação** (ver 8), medir **fluxos em vez de pacotes**, guardar só cabeçalhos (snaplen), **hardware dedicado** (placas DAG, FPGA, captura com DPDK), **processamento distribuído/paralelo**, e na análise offline, anonimização e compressão.

### Ativa vs passiva

| | **Ativa** | **Passiva** |
|---|---|---|
| Como | **injeta probes** na rede (com n.º de sequência, timestamp, IDs dos nós) e mede o que lhes acontece | **observa o tráfego real** que já existe |
| Vantagens | **versátil** (mede o que se quiser, quando se quiser, mesmo sem tráfego); estimação de QoS fácil, nó a nó ou edge-to-edge; controla-se o padrão das provas | **não intrusiva** (não altera a rede); mede o que os utilizadores realmente experienciam |
| Desvantagens | o **overhead das provas pode perturbar a rede** (e o que se mede); é preciso escolher padrões de prova eficientes; as provas podem ser tratadas de forma diferente do tráfego real | **aplicabilidade limitada** (só mede onde e quando há tráfego); **grande volume de dados**; medir edge-to-edge exige **combinar medidas hop-by-hop** de vários pontos (processamento e **sincronização** difíceis); questões de privacidade |
| Exemplos | `ping`, `traceroute`, OWAMP/TWAMP, iperf | SNMP (contadores), NetFlow/IPFIX, tcpdump, Wireshark, NeTraMet, placas DAG |
| Notas dos slides | as probes devem levar **n.º de sequência, timestamp, IDs dos nós** (facilitam estimar atraso e perda); é preciso identificar **padrões de prova eficientes**, que meçam com precisão sem afetar o tráfego real — preocupação ainda maior em redes **multisserviço** | particularmente adequada para **troubleshooting**; usa dispositivos específicos ou mecanismos embebidos nos equipamentos; num **nó individual** é simples, **edge-to-edge** é difícil |

Também se distingue monitorização **hop-by-hop** (por nó) de **edge-to-edge** (entre extremos de um domínio).

**Quando usar cada uma (para respostas de "conceba uma solução"):** ativa para **verificar SLAs** (atraso/perda entre dois pontos, mesmo de madrugada) e para testar caminhos; passiva para **saber o que os utilizadores fazem** (quem consome, que aplicações), planeamento e segurança. Muitas vezes combinam-se.

## 7. Desafios atuais

"A QoS melhora, mas a **nossa capacidade de medir piora**":

- Identificar o protocolo/aplicação pelo **número de porta é pouco fiável** (portas dinâmicas, tudo sobre 443, túneis).
- A **encriptação (TLS, QUIC)** esconde o payload → o DPI deixa de funcionar → **classificação de tráfego com AI/ML** a partir de características estatísticas (tamanhos, tempos entre pacotes, padrões de fluxo).
- **Links de alto débito** produzem **volumes enormes** de dados para analisar e guardar.
- Necessidade de **tempo real** com **carga de processamento elevada**.

## 8. Reduzir o overhead da medição: filtragem, agregação, amostragem

| | **Filtragem** | **Agregação** | **Amostragem** |
|---|---|---|---|
| O que faz | seleciona um subconjunto que cumpre um critério (ex.: bloco IP, porta 80) | agrupa tráfego relacionado e guarda só contadores (ex.: bytes por serviço) | escolhe só alguns pacotes (aleatória, determinística 1-em-n, adaptativa) |
| Precisão | **exata** (para o que fica) | **exata** (para o agregado) | **aproximada** (estimativa) |
| Generalidade | restrita — o critério é definido *a priori* | restrita — definida *a priori* | **geral** — serve para perguntas que não se previram |
| Processamento | aplicar o filtro a cada objeto | atualizar uma tabela por objeto | só a decisão de amostrar |
| Memória | nenhuma | **um bin por valor de interesse** | nenhuma |

- Combinam-se (ex.: filtrar o tráfego relevante → amostrar 1-em-n → agregar por fluxo).
- A **agregação** é a passagem da monitorização **ao pacote** para a monitorização **por fluxo**.
- **IETF PSAMP**: normaliza a amostragem de pacotes.
- **Taxonomia da amostragem** (slides, da tese de J. M. Silva) — uma técnica de amostragem resulta de escolher uma opção em cada uma de 3 camadas:
  - **esquema de seleção**: sistemática, aleatória ou adaptativa;
  - **gatilho de seleção**: por contagem (count-based, ex.: 1 em cada n pacotes), por tempo (time-based, ex.: o que chega a cada 100 ms) ou por evento (event-based);
  - **granularidade**: ao pacote ou ao fluxo.
  - Ex.: sistemática + por contagem + ao pacote = o clássico "1-em-n".
- (complemento) Na amostragem 1-em-n, estima-se o total multiplicando por n (ex.: 1-em-100 e contaram-se 3 GB → estimam-se ~300 GB). Os **fluxos grandes são bem estimados**; os **pequenos podem nem aparecer** — aceitável para planeamento/top talkers, mau para segurança (um scan de poucos pacotes escapa).

## 9. Monitorização ao pacote vs ao fluxo

### Ao pacote (tcpdump, Tstat, Wireshark)

- Recolhe pacotes passivamente; pode **filtrar** por IP, protocolo ou porta e guardar só os **primeiros n bytes** (snaplen): IP = **20 B**, IP+UDP = **28 B**, IP+TCP = **40 B**.
- ✅ **Granularidade máxima**, timing exato de cada pacote, principal fonte de informação da aplicação.
- ❌ **Caro**, volume enorme, difícil em redes grandes e links rápidos, difícil reconstruir a informação da aplicação, privacidade.

### Ao fluxo (NetFlow, IPFIX, sFlow)

- **Fluxo**: conjunto de pacotes com os mesmos **IP origem/destino, portas origem/destino, protocolo, ToS e interface**, **próximos no tempo** (espaçamento máximo, ex.: 15 ou 30 s).
- **Flow cache**: para cada pacote calcula-se uma **chave** (concatenação dos campos acima); se a chave já existe, atualizam-se os contadores da entrada; se não, cria-se uma nova. Cada entrada guarda **bytes, pacotes, timestamp de início e de fim** (e flags TCP, etc.).
- **Remoção de entradas** (e exportação do registo para o coletor):
  - **timeout de inatividade** (ex.: 15–60 s sem pacotes: o fluxo acabou);
  - **cache cheia** (é preciso espaço para fluxos novos);
  - **fluxos longos** (timeout ativo, ex.: 30 min) — senão as estatísticas de um fluxo muito longo só apareciam no fim e os **contadores podiam fazer overflow**;
  - (complemento) fim explícito de uma conexão TCP (FIN/RST).
- **IETF IPFIX** normaliza: distinção de fluxos, **metering** (amostragem, timestamps, timeouts) e **exportação** (modelo de informação, fiabilidade, confidencialidade, anonimização). (complemento: o IPFIX deriva do NetFlow v9 — ambos usam *templates*, o que permite exportar campos variáveis.)
- ✅ **Muito menos volume** que traces de pacotes; overhead controlável com agregação e amostragem; suportado pelos próprios routers.
- ❌ CPU e memória para a cache no router; **perde o timing fino** e a informação por pacote (cada registo só guarda totais e os instantes de início e fim do fluxo, não o instante de cada pacote, logo não dá para calcular o jitter — é consequência da agregação, não da amostragem); suporte desigual entre fabricantes.

**Regra prática:** pacote quando se precisa de detalhe (debug, medir jitter, forense) num ponto limitado; fluxo quando se quer visão geral de quem fala com quem e quanto, em links grandes.

## Perguntas prováveis (T02)

- Porque são preferíveis métricas one-way? Que problema trazem e como se resolve?
- Defina OWD, IPDV e IPLR. Qual não precisa de sincronização e porquê?
- Calcule loss distances e loss periods para uma sequência `r`/`x`.
- Medição ativa vs passiva; centralizada vs distribuída; online vs offline (âmbito, dificuldades, soluções).
- SPAN vs TAP. O que é um vantage point e como se escolhem?
- Filtragem vs agregação vs amostragem. Pacote vs fluxo; porque se removem entradas da flow cache?

# T03 — Mecanismos de QoS / controlo de tráfego

## 1. Objetivos e dificuldades do controlo de tráfego

- **Objetivos genéricos:** proteger a rede e o utilizador; otimizar o uso dos recursos; evitar a propagação de condições adversas (uma congestão local não deve alastrar).
- **Objetivos específicos:** suportar serviços diversos; dar feedback às camadas superiores; minimizar a complexidade; maximizar a utilização; satisfazer a QoS **mesmo com congestão**.
- **Tarefas:** controlo de parâmetros utilizador/rede (**policing**), controlo de prioridades, alocação e gestão de recursos, **shaping**.
- **Dificuldades:**
  - há tráfego que **não é controlável** (ex.: UDP que não reage a perdas);
  - as redes **reagem devagar** porque **t_prop >> t_pkt**: o tempo de propagação é muito maior que o tempo de transmissão de um pacote, logo quando o sinal de congestão chega à fonte já há **muitos pacotes em trânsito** (a reação chega tarde);
  - os padrões de tráfego são **variáveis e incertos**;
  - **demasiada reatividade** nos mecanismos causa **flutuações/oscilações** na rede (todos reagem ao mesmo tempo, sobrecorrigem, e o problema inverte-se).

**Os 4 mecanismos autónomos principais:** **Policing, Shaping, Queuing/Scheduling e AQM.**

Onde atuam, num router (visão de conjunto):

```
entrada → [classificar] → [policing/marking] → [AQM: descartar/marcar?] → [fila por classe] → [scheduler] → [shaper] → saída
```

## 2. Policing (policiamento)

- Faz **condicionamento de tráfego (TC)**: verifica se o tráfego está **in-profile** (dentro do contratado) ou **out-of-profile** e age segundo a política: **deixar passar, marcar (remarcar o DSCP / baixar a prioridade) ou descartar**.
- **Não atrasa pacotes** (não tem buffer) — por isso não acrescenta atraso, mas corta rajadas de forma brusca (perdas).
- Pode basear-se em **créditos (tokens)** ou na **medição contínua da taxa**.

### srTCM — Single-Rate Three-Color Marker (RFC 2697)

- Parâmetros: **CIR** (Committed Information Rate), **CBS** (Committed Burst Size), **EBS** (Excess Burst Size).
- Dois baldes: **Tc** (capacidade CBS) e **Te** (capacidade EBS), começam cheios. Os tokens chegam à **taxa CIR**: enchem primeiro o Tc; quando o Tc está cheio, o excedente vai para o Te.
- Para um pacote de B bytes (fluxograma dos slides, da Cisco):
  - se **B < Tc** → **conform / verde** (Tc −= B)
  - senão, se **B < Te** → **exceed / amarelo** (Te −= B)
  - senão → **violate / vermelho** (nada é decrementado)
  - Cada cor leva a uma **ação** configurável (ex.: transmitir, remarcar o DSCP, descartar).
- **Uso:** quando há **uma só taxa** e só interessa limitar o **tamanho das rajadas** (o Te "guarda" créditos não usados para tolerar rajadas excecionais).

### trTCM — Two-Rate Three-Color Marker (RFC 2698)

- Parâmetros: **CIR + CBS** e **PIR** (Peak Information Rate) **+ PBS** (Peak Burst Size).
- Baldes: **Tc** (enche à CIR até CBS) e **Tp** (enche à PIR até PBS), independentes.
- Para um pacote de B bytes (fluxograma dos slides — repara que a ordem é a **inversa** do srTCM: testa-se primeiro o pico):
  - se **B > Tp** → **violate / vermelho** (excede o pico)
  - senão, se **B > Tc** → **exceed / amarelo** (Tp −= B) (acima do comprometido mas abaixo do pico)
  - senão → **conform / verde** (Tp −= B, Tc −= B)
- **Uso:** quando é preciso **policiar também a taxa de pico** (ex.: classe AF com CIR garantida e PIR máxima).

**Diferença essencial:** o srTCM tem uma taxa e controla rajadas; o trTCM tem **duas taxas** e controla **quanto acima** da taxa comprometida se pode ir. As cores mapeiam naturalmente para as **3 precedências de descarte do AF** (verde = AFx1, amarelo = AFx2, vermelho = AFx3 ou descarte).

### TSW3CM — Time Sliding Window Three Colour Marker (RFC 2859)

- Mede o **débito médio numa janela deslizante** e compara-o com **CTR** (Committed Target Rate) e **PTR** (Peak Target Rate): abaixo de CTR → verde; entre CTR e PTR → amarelo/vermelho com probabilidade crescente; acima de PTR → mais vermelho. Baseado em **medição de taxa**, não em tokens.

## 3. Traffic shaping

- **Controla o volume e a taxa de saída, impondo um perfil ao tráfego**. Ao contrário do policer, **atrasa** pacotes num buffer até poderem sair em conformidade (só descarta se o buffer encher).
- Num domínio aplica-se normalmente ao **tráfego agregado nos routers de saída** (egress), para que o tráfego entregue ao domínio seguinte respeite o contrato (e não seja descartado pelo policer do vizinho).

### Leaky bucket (balde furado)

- Os pacotes entram num balde (fila) e saem a **taxa constante**, independentemente da forma como chegaram; se o balde transborda, descartam-se.
- ✅ **Elimina rajadas**, saída perfeitamente suave. ❌ **Usa mal os recursos**: mesmo com a rede livre, uma rajada tem de esperar.

### Token bucket (balde de fichas)

- Os **tokens** chegam a uma **taxa r** e acumulam-se até à **capacidade b**; um pacote só sai se houver tokens suficientes (gasta-os).
- **Permite rajadas até b**: se a fonte esteve calada, acumulou tokens e pode enviar de uma vez.
- **Tráfego admitido num intervalo T ≤ r·T + b.** Na média de longo prazo, a taxa é r.
- (complemento) Se também houver uma taxa de pico p, o tráfego é ≤ min(p·T + M, r·T + b), com M o tamanho máximo de pacote; uma rajada à taxa p pode durar no máximo b/(p − r).

**Exemplo:** r = 2 Mbps, b = 500 kB = 4 Mb.
- Em T = 2 s, o máximo conforme é 2·2 + 4 = **8 Mb**.
- Rajada de 6 Mb no instante 0 com o balde cheio: **4 Mb são conformes** (os tokens existentes); os outros 2 Mb não.
  - Com **policer**: os 2 Mb são **descartados ou remarcados** (out-of-profile).
  - Com **shaper**: os 2 Mb ficam **em fila** e saem à medida que chegam tokens, à taxa r → demoram 2/2 = **1 s** (mais atraso, sem perda).

| | **Policing** | **Shaping** |
|---|---|---|
| Excesso | descarta ou marca | atrasa (fila) |
| Atraso | não acrescenta | acrescenta |
| Perdas | mais (com TCP causa retransmissões) | menos (só se o buffer encher) |
| Onde | tipicamente no **ingress** (proteger a rede) | tipicamente no **egress** (cumprir o contrato com o próximo) |
| Direção | entrada ou saída | saída |

Também há mecanismos **híbridos** (token bucket seguido de leaky bucket: permite rajadas mas limita a taxa de pico).

## 4. Queuing / Scheduling

O queuing inclui **buffering** (onde guardar), **descarte** (quem perde quando enche) e **escalonamento** (quem sai a seguir). **Diferenciar tráfego implica usar filas distintas** (uma por classe) e um escalonador que decida entre elas.

| Disciplina | Funcionamento | Prós / contras |
|---|---|---|
| **FIFO** | uma fila, ordem de chegada | simples; **não diferencia**; um fluxo agressivo prejudica todos |
| **Priority Queuing (PQ)** | n filas com prioridades; serve a fila k **só se as mais prioritárias (k+1…n) estiverem vazias** | menor atraso possível para a classe alta; mas **starvation**: a classe alta pode **monopolizar** o link e as baixas nunca são servidas → exige **policing e controlo de admissão** da classe alta; pesado se for implementado numa fila única |
| **CBQ (Class-Based Queuing)** | variante do PQ; i filas; serve **x_i bytes de cada fila em round-robin** | **resolve a starvation** (todas as classes recebem a sua parte); escala mal com muitas classes e débitos altos |
| **WRR (Weighted Round Robin)** | filas com **pesos fixos**; na versão simples serve 1 pacote por fila em cada volta (com pesos, w_i pacotes) | **work-conserving** (se uma fila está vazia, as outras aproveitam); **protege contra fontes mal comportadas**; **garante largura de banda mínima**; injusto se os pacotes tiverem tamanhos diferentes (conta pacotes, não bytes) |
| **WFQ (Weighted Fair Queuing)** | a fila i recebe a fração **W_i / ΣW_j** do link (com link R: **R·W_i / ΣW_j**); os pesos/frações são **recalculados dinamicamente** à medida que fluxos ativos entram e saem | **evita starvation** de buffer e de largura de banda; justo em bytes; mais complexo |

- **Work-conserving** = o link nunca fica parado se houver pacotes à espera (a largura de banda não usada por uma classe é redistribuída).
- (complemento — como o WFQ funciona por dentro) Emula o **GPS** (Generalized Processor Sharing, serviço "fluido" perfeitamente proporcional). A cada pacote calcula-se um **tempo virtual de fim** F = max(F_anterior do fluxo, V(t)) + L/W_i e transmite-se sempre o pacote com menor F. Assim, pacotes pequenos e fluxos com mais peso saem mais cedo, e conta-se em **bytes**, não em pacotes.

### Exemplo WFQ (peso = precedência IP + 1; precedências 0–7)

- Um fluxo de cada precedência: soma dos pesos = 1+2+…+8 = **36** → a precedência 0 recebe **1/36**, a 7 recebe **8/36**.
- Passam a existir **18 fluxos de precedência 1** (e continua um de cada das outras): soma = 1 + 2·18 + 3+4+5+6+7+8 = **70** → a precedência 0 recebe **1/70**, cada fluxo de precedência 1 recebe **2/70**, a precedência 7 recebe **8/70**. (Cuidado a contar: é o valor dos slides, com 18 fluxos de precedência 1 *no total*.)
- Moral: a largura de banda é **realocada** à medida que fluxos entram e saem; muitos fluxos de uma classe "diluem" as outras (o peso é por fluxo).

**Exemplo com números:** link de 10 Mbps; 2 fluxos de precedência 0 (peso 1), 3 de precedência 1 (peso 2), 1 de precedência 5 (peso 6). Soma = 2·1 + 3·2 + 6 = 14.
- Cada fluxo de prec. 0: 10·1/14 ≈ **0,71 Mbps**; cada de prec. 1: 10·2/14 ≈ **1,43 Mbps**; o de prec. 5: 10·6/14 ≈ **4,29 Mbps** (verificação: 2·0,71 + 3·1,43 + 4,29 ≈ 10).
- Se o fluxo de prec. 5 terminar: soma = 8 → prec. 0 = **1,25 Mbps** cada, prec. 1 = **2,5 Mbps** cada (work-conserving: redistribui).

## 5. Gestão ativa de filas (AQM)

**Problema do tail drop** (descartar só quando a fila está cheia): (1) as filas ficam **cheias muito tempo** → muito atraso para todos; (2) **sincronização global do TCP** — quando a fila enche, muitos fluxos perdem pacotes ao mesmo tempo, todos reduzem a janela ao mesmo tempo, o link fica subutilizado, depois todos voltam a crescer juntos (oscilação); (3) penaliza o tráfego em **rajada**.

O **AQM** atua **antes** de a fila encher: controla o tamanho das filas, evita a congestão e o tail drop. Também se chamam **congestion avoidance mechanisms**. São **droppers**: as fontes **TCP detetam as perdas e abrandam** (funciona para TCP; UDP não reage).

### RED (Random Early Detection)

- Calcula o **tamanho médio** da fila (média móvel exponencial, para não reagir a rajadas curtas) e compara com dois limiares:
  - média < **min_th** → não descarta;
  - **min_th ≤ média < max_th** → descarta **aleatoriamente** com probabilidade que **cresce linearmente** de 0 até **max_p**;
  - média ≥ **max_th** → descarta tudo (probabilidade 1).

```
P(descarte)
   1 |                     ┌──────
     |                     │
max_p|              ╱──────┘
     |           ╱
   0 |─────────╱
     └─────────┬──────────┬────── tamanho médio da fila
            min_th      max_th
```

- **Porque aleatório?** Cada fluxo perde pacotes em momentos diferentes → os TCP abrandam **desfasados** → evita a sincronização global; fluxos que enviam mais perdem proporcionalmente mais.
- A notificação de congestão é **implícita** (a fonte "adivinha" pela perda) e **indiscriminada** (não distingue classes).

### RIO (RED with In and Out) e WRED

- Usa **dois REDs** na mesma fila: um para pacotes **in-profile**, outro para **out-of-profile** (marcados pelo policer).
- Os out têm limiares **mais baixos** (começam a ser descartados primeiro): entre os limiares A e B descarta **só pacotes out**; a partir de B descarta também os **in**.
- Com **vários limiares** (A, B, C…), um por precedência, chama-se **WRED (Weighted RED)** — é como se implementam as **3 precedências de descarte do AF**: descarta-se primeiro o AFx3, depois o AFx2 e por último o AFx1.

### ECN (Explicit Congestion Notification)

- Em vez de **descartar**, o router **marca** o pacote → a fonte é avisada **sem perder dados** (sem retransmissão, sem esperar timeout). Bom para tráfego **interativo** e fluxos curtos.
- Usa os **2 bits ECN** do byte ToS/Traffic Class (os 2 bits que sobram ao lado do DSCP) e flags do TCP.
  - **ECT (ECN-Capable Transport)**: posto **pela fonte**; indica que os end-points sabem reagir a marcas.
  - **CE (Congestion Experienced)**: posto **pelo router** quando o AQM **teria descartado** o pacote. O recetor ecoa a indicação ao emissor (flag **ECE** no TCP), e a **fonte reage como se houvesse perda** (reduz a janela) e confirma com a flag **CWR**.
- (complemento) Codificação: 00 = não-ECT, 01/10 = ECT(1)/ECT(0), 11 = CE. Se o pacote não for ECT, o router descarta como no RED normal.

## 6. Mecanismos por classe

O último slide do T03 mostra a tabela da **RFC 4594** com **que mecanismo aplicar a cada classe de serviço** DiffServ (condicionamento no edge, PHB, fila, AQM). Está reproduzida no **T04 §6**. A lógica geral:

- **Voz (EF)**: policing com token bucket (sr+bs) no edge, **fila prioritária**, **sem AQM** (descartar voz ao acaso não ajuda — o UDP não abranda, só se perderia voz).
- **Classes AF** (videoconferência, streaming, dados): policer de **3 cores** no edge (trTCM, ou srTCM para os dados de baixa latência), fila com **taxa garantida** e **AQM por DSCP** (WRED: descarta primeiro a precedência mais alta).
- **Classes CS de tempo real** (sinalização, jogos, vídeo broadcast): policing sr+bs, taxa garantida, **sem AQM**.
- **Best-effort (DF)** e **baixa prioridade (CS1)**: sem condicionamento, taxa (o que sobra) + AQM.

## Perguntas prováveis (T03)

- Diferença entre policing e shaping (descarta/marca vs atrasa). Onde se aplica cada um?
- Leaky bucket vs token bucket. Quanto tráfego admite um token bucket em T? (r·T + b) — e exercícios numéricos.
- srTCM vs trTCM: parâmetros e regra das cores; quando usar cada um.
- PQ vs CBQ vs WRR vs WFQ. Qual sofre de starvation e como se evita? Calcule frações WFQ.
- RED vs RIO/WRED vs ECN. Papel dos bits ECT e CE. Porque é que o ECN é melhor para tráfego interativo?

# T04 — Modelos de QoS: IntServ e DiffServ

## 1. Modelo de serviço

- Um **modelo de serviço** regula o **comportamento de QoS observado externamente** (o que o cliente recebe), **independentemente da implementação** (que mecanismos se usam dentro).
- Modelos do IETF: **Integrated Services (IntServ)** e **Differentiated Services (DiffServ)**.
- **Critérios para avaliar uma solução:** custos de integração/migração, **nível de garantias**, **escalabilidade**, eficiência, flexibilidade.
- **Objetivos:** reduzir o overhead, manter o plano de controlo simples, encontrar o **compromisso entre garantias e complexidade**, criar contexto e diferenciação.

## 2. Conceito de fluxo

- **Fluxo individual (microfluxo):** pacotes com o mesmo **5-tuplo** (IP origem/destino, porta origem/destino, protocolo); resulta de **uma atividade de um utilizador** (ex.: uma chamada) e precisa da **mesma QoS**.
- **Fluxo agregado:** junção de fluxos individuais com os **mesmos objetivos de QoS** (ex.: todas as chamadas de voz).
- Identificadores: **FlowID** (IPv6 Flow Label — 20 bits) e **DSCP** (identifica o agregado).

**O compromisso central:** tratar cada microfluxo individualmente dá **garantias fortes** mas obriga a ter **estado por fluxo** (não escala); tratar agregados **escala** mas dá **garantias mais fracas** (os fluxos dentro de um agregado partilham o tratamento).

## 3. IntServ (Integrated Services)

**Ideia:** reproduzir em IP as garantias de uma rede de circuitos, **reservando recursos por fluxo** ao longo do caminho, antes de enviar dados.

- **A aplicação dispara a sinalização de QoS (RSVP)**: indica o **tipo de serviço**, o **perfil de tráfego** (TSpec — tipicamente um token bucket) e os **requisitos** (RSpec), e **reserva recursos** em cada router.
- **2 tipos de serviço:**
  - **Guaranteed Service** (RFC 2212): **limite máximo de atraso** garantido matematicamente e **sem perdas por fila** para tráfego conforme. Para aplicações hard-RT.
  - **Controlled Load** (RFC 2211): o fluxo recebe um serviço **equivalente a best-effort numa rede pouco carregada**, mesmo que a rede esteja congestionada. Sem números garantidos. Para aplicações adaptativas.
- **Garantias implicam reserva de recursos** → é preciso **controlo de admissão** (aceitar ou recusar um novo fluxo consoante haja recursos) e reserva.
- Os **routers mantêm estado por fluxo** — grande mudança face ao IP clássico, em que o estado só existia nos end-systems.

(complemento — como funciona o RSVP, útil para descrever o IntServ)
1. O emissor envia uma mensagem **PATH** para o recetor, com o TSpec; cada router regista o "salto anterior" (path state).
2. O recetor responde com uma mensagem **RESV**, que percorre o **caminho inverso** salto a salto; em cada router corre o **controlo de admissão** e, se aceite, faz-se a **reserva** (configura classificador e escalonador).
3. O estado é **soft state**: tem de ser **refrescado periodicamente** (mensagens PATH/RESV repetidas, ~30 s), senão expira — adapta-se a mudanças de rota mas gera overhead contínuo.
4. A reserva é **orientada ao recetor** (é o recetor que pede) e **unidirecional**.

Componentes de um router IntServ: **classificador** (identificar o fluxo), **escalonador** (dar-lhe o serviço reservado), **controlo de admissão** e o processo **RSVP**.

**Limitações (porque não escala):**
- **estado e reservas por fluxo** para milhões de fluxos no core (memória, CPU);
- **overhead de sinalização** (refrescos de soft state para cada fluxo);
- **todos os routers do caminho** precisam de controlo de admissão, classificação multi-campo, policing e escalonamento por fluxo;
- **controlo do caminho** (a reserva está presa à rota; se a rota muda, a reserva tem de se refazer);
- **migração difícil** (basta um router sem suporte para quebrar a garantia);
- não escala para o core da Internet.

- O **Aggregated RSVP (RFC 3175)** em domínios de trânsito **agrega** reservas (uma reserva para muitos fluxos) — reduz o problema mas não o resolve.
- **Espectro:** Best Effort (**sem estado**) → DiffServ (**estado por agregado/classe**) → IntServ (**estado por fluxo**).
- Combinação **RSVP + DiffServ**: **IntServ no acesso** (poucos fluxos, garantias fortes, controlo de admissão por fluxo) e **DiffServ no core** (os fluxos são agregados e marcados com DSCP no edge; as mensagens RSVP atravessam o core de forma transparente).

## 4. DiffServ — princípios

- **Diferenciação escalável**; o serviço é **dissociado da aplicação** (as apps não precisam de saber nada), **sem sinalização**.
- **Core simples, complexidade na periferia (edge)**: a classificação complexa e o policing fazem-se uma vez, à entrada; o core só lê uma marca.
- Funciona **com redes não-DiffServ** e permite **implantação incremental**.
- Define-se um **número limitado de classes de serviço**; tráfego com requisitos semelhantes forma um **agregado**. A definição de serviço é **unidirecional**.
- **Classe de serviço = regras + mecanismos de controlo → QoS.** Em cada nó o pacote é tratado segundo a sua classe.
- A diferenciação baseia-se numa **marca no cabeçalho IP**; **perde-se a granularidade por fluxo** (dois fluxos na mesma classe são indistinguíveis no core).
- (complemento) **Domínio DS**: conjunto de nós contíguos com a mesma política e os mesmos PHBs; **região DS**: domínios contíguos. Entre domínios, o tráfego é condicionado segundo o SLA.

## 5. DS-field e DSCP (RFC 2474, RFC 3168)

- Reaproveita o byte **ToS (IPv4) / Traffic Class (IPv6)**: **6 bits DSCP + 2 bits ECN**.

```
  0   1   2   3   4   5   6   7
+---+---+---+---+---+---+---+---+
|          DSCP         |  ECN  |
+---+---+---+---+---+---+---+---+
```

- O valor **DSCP** determina o **PHB (Per-Hop Behavior)** — o tratamento (fila, prioridade, probabilidade de descarte) que o pacote recebe **em cada nó**. O mapeamento DSCP → PHB é configurado em cada domínio (os valores recomendados são normalizados).
- **DSCP 0 = best-effort** (DF — Default Forwarding, também CS0).
- **Compatibilidade com o IP Precedence** (os 3 primeiros bits do antigo ToS): **Class Selectors CS0–CS7 = xxx000** (ex.: CS5 = 101000 = 40). Um router antigo que só lê a precedência continua a fazer algo sensato.
- **Valores a decorar:** **EF = 101110 = 46**; CS1 = 001000 = 8, CS2 = 010000 = 16, …, CS6 = 110000 = 48, CS7 = 56.

## 6. PHBs normalizados

### EF — Expedited Forwarding (RFC 3246/3247)

- **Baixo atraso, baixo jitter, baixa perda, largura de banda garantida, alta fiabilidade** → serviço tipo **"linha virtual"** (virtual leased line). Usado para **voz**.
- (complemento) Definição formal: a taxa de saída do agregado EF num nó é **≥ uma taxa configurada**, independentemente do restante tráfego. Para isso funcionar, a **taxa de chegada EF tem de ser limitada** (policing estrito no edge) — senão a fila EF cresce e o atraso deixa de ser baixo.
- Implementa-se com **PQ/LLQ** (fila de prioridade estrita, com limite de taxa).

### AF — Assured Forwarding (RFC 2597)

- Grupo de **4 classes independentes × 3 precedências de descarte**.
- **AFij**: **i = classe 1–4** → nível de **recursos** (buffers e largura de banda) que a classe recebe no nó; **j = drop precedence 1–3** → em caso de congestão, **o que se descarta primeiro** dentro da classe (j = 3 primeiro).
- Tráfego **in-profile** tem maior probabilidade de ser entregue; **out-of-profile** tem menor (não é logo descartado: passa se houver espaço).
- A precedência é definida (marcada) **nas fronteiras do domínio**, tipicamente por um policer de 3 cores (verde → AFx1, amarelo → AFx2, vermelho → AFx3).
- (complemento) Pacotes do **mesmo microfluxo** não devem ser **reordenados**, mesmo que tenham precedências diferentes — por isso ficam todos na mesma fila da classe, com limiares WRED diferentes.
- **Padrão binário: ccc dd0** (ccc = classe, dd = precedência: 01 baixa, 10 média, 11 alta). Atalho: **DSCP decimal de AFij = 8·i + 2·j**.

| | AF1x | AF2x | AF3x | AF4x |
|---|---|---|---|---|
| **low (x1)** | 001010 (10) | 010010 (18) | 011010 (26) | 100010 (34) |
| **med (x2)** | 001100 (12) | 010100 (20) | 011100 (28) | 100100 (36) |
| **high (x3)** | 001110 (14) | 010110 (22) | 011110 (30) | 100110 (38) |

Exemplos: AF31 = 8·3 + 2·1 = 26 = 011010; AF22 = 20 = 010100.

- **Exemplo de escalonamento (Cisco):** **EF numa Priority Queue**; classes **AF e default em WFQ**. Porquê? A PQ dá ao EF o **menor atraso e jitter** possíveis; o WFQ garante **largura de banda mínima e justiça** às restantes classes. O risco da PQ é a **starvation** → mitiga-se com **policing estrito do EF no ingress** e **controlo de admissão**, de modo que o EF seja uma fração pequena do link (complemento: regra prática Cisco, ≤ ~33%).

### Classes da RFC 4594 (slides do T01 e do T03 — muito útil para perguntas de "conceba")

Junta as duas tabelas dos slides: tolerância de cada classe (T01) e mecanismos (T03). Na coluna da tolerância, "sim" no jitter quer dizer que a classe **tolera** jitter. "sr+bs" = policer com token bucket (taxa + tamanho de burst); "Taxa" = fila com taxa garantida; "AQM por DSCP" = WRED com limiares por precedência.

| Classe | Aplicações | Tolerância perda / atraso / jitter | DSCP | Condicionamento no edge | Fila | AQM |
|---|---|---|---|---|---|---|
| Network Control | routing | baixa / baixa / sim | CS6 | (ver RFC) | taxa | sim |
| **Telephony** | VoIP (bearer) | **muito baixa / muito baixa / muito baixa** | **EF** | sr+bs | **prioridade** | **não** |
| Signaling | sinalização de telefonia IP | baixa / baixa / sim | CS5 | sr+bs | taxa | não |
| **Multimedia Conferencing** | videoconferência adaptativa (H.323) | baixa–média / muito baixa / baixa | **AF41/42/43** | trTCM (RFC 2698) | taxa | sim, por DSCP |
| Real-time Interactive | videoconferência e jogos interativos | baixa / muito baixa / baixa | CS4 | sr+bs | taxa | não |
| Multimedia Streaming | streaming de áudio/vídeo on demand | baixa–média / média / sim | AF31/32/33 | trTCM (RFC 2698) | taxa | sim, por DSCP |
| Broadcast Video | TV e eventos em direto | muito baixa / média / baixa | CS3 | sr+bs | taxa | não |
| Low-Latency Data | transações cliente/servidor, encomendas web | baixa / baixa–média / sim | AF21/22/23 | **srTCM (RFC 2697)** | taxa | sim, por DSCP |
| OAM | operação, administração e gestão | baixa / média / sim | CS2 | sr+bs | taxa | sim |
| High-Throughput Data | store-and-forward (bulk) | baixa / média–alta / sim | AF11/12/13 | trTCM (RFC 2698) | taxa | sim, por DSCP |
| **Standard** | aplicações não diferenciadas | não especificado | **DF** | não aplicável | taxa | sim |
| Low-Priority Data | tudo o que não precisa de garantia (scavenger, backups) | alta / alta / sim | CS1 | não aplicável | taxa | sim |

Padrão a reparar: as classes **inelásticas de tempo real (EF, CS5, CS4, CS3) não usam AQM** (descartar ao acaso não as faz abrandar, só as estraga); as classes **AF** usam policer de 3 cores + **WRED por DSCP** (é para isso que servem as 3 precedências).

## 7. Componentes e nós DiffServ

- **Boundary/edge nodes** (ingress IR, egress ER): **classificação MF, policing, marcação, shaping**, gestão de filas e escalonamento. É aqui que está a complexidade.
- **Core nodes (CR)**: só **classificação BA + gestão de filas + escalonamento**.
- **Classificação:**
  - **MF (Multi-Field)**: olha para vários campos (IPs, portas, protocolo, DS-field, interface). Feita **à entrada do domínio**, **por fluxo individual**; decide a marcação. Cara (muitos campos, muitas regras), mas feita só uma vez.
  - **BA (Behavior Aggregate)**: olha **só para o DSCP**. Usada **dentro da rede**, para agregados ou tráfego já marcado. Muito rápida.
- **Traffic Conditioning (TC)**: garante que o tráfego **cumpre o contrato**. Aplica-se no ingress/egress e as regras ficam na **TCS**. Componentes (o "traffic conditioner block"):

```
               ┌──────────┐
pacotes ──► [Classifier] ──► [Meter] ──► [Marker] ──► [Shaper/Dropper] ──► saída
                              │  mede a conformidade e
                              └─ diz ao marker/shaper/dropper o que fazer
```

  - **Meter**: mede o tráfego e verifica a conformidade com o perfil (in/out-of-profile) — ex.: token bucket, srTCM/trTCM; pode acionar o marker, o shaper ou o dropper.
  - **Marker**: escreve (ou reescreve) o **DSCP**.
  - **Dropper**: descarta pacotes segundo o meter e as regras (é um policer).
  - **Shaper**: atrasa pacotes para impor o perfil temporal.

## 8. SLA / SLS / TCS

Estão encaixados uns nos outros: **SLA ⊃ SLS ⊃ TCS**.

- **SLA (Service Level Agreement)**: **contrato** entre cliente e ISP, com aspetos **administrativos** (preço, penalizações, horários de suporte, faturação) e **técnicos**.
- **SLS (Service Level Specification)**: a parte **técnica** do SLA — parâmetros do serviço (ex.: "atraso < 150 ms, perda < 1%, disponibilidade 99,9%, débito garantido de 2 Mbps para a classe de voz").
- **TCS (Traffic Conditioning Specification)**: dentro da SLS, as **regras de classificação e de condicionamento** (ex.: "tráfego de 10.1.0.0/16 para porto UDP 16384–32767 é marcado EF, policer token bucket r = 2 Mbps, b = 10 kB, excesso descartado").

## 9. DiffServ vs IntServ

| | **DiffServ** | **IntServ** |
|---|---|---|
| Escalabilidade | **boa** | fraca |
| Sinalização | não | sim (RSVP) |
| Alocação de recursos / estado | por **classe** | por **fluxo** |
| Agregação de fluxos | sim | possível (RFC 3175) |
| Implementação global | pouco difícil | difícil |
| Ações de controlo | na **periferia** | em **toda a rede** |
| Alterações a hosts/routers | pequenas | grandes |
| Garantias de QoS | médias (**relativas**, por classe) | muito boas (**absolutas**, por fluxo) |

- RFCs DiffServ: arquitetura **RFC 2475**; terminologia RFC 3260; DS-field RFC 2474 e 3168; PHBs RFC 2597 (AF), 3246/3247 (EF); **PDBs (Per-Domain Behaviors)**: RFC 3086, 3662 — o PDB é o comportamento **de ponta a ponta de um domínio** (o que resulta de aplicar o mesmo PHB em todos os nós + o condicionamento nas fronteiras).
- O WG DiffServ fechou em **2003**. Testes em Internet2/QBone, TF-TANT, MESCAL.
- **Limitação do DiffServ:** sem controlo de admissão e sem sinalização, se demasiado tráfego for marcado numa classe, **todos os fluxos dessa classe degradam** — as garantias dependem do **dimensionamento** e do **policing** nas fronteiras.

## Perguntas prováveis (T04)

- Porque não escala o IntServ? O que faz o DiffServ de diferente? Como combiná-los?
- Estrutura do DS-field. Que PHB corresponde a 101110? E a 010100?
- EF vs AF. O que significam i e j em AFij? Como se implementam as precedências (WRED)?
- Classificação MF vs BA: onde e porquê.
- Funções do traffic conditioner (meter, marker, dropper, shaper).
- Relação SLA / SLS / TCS.
- **Conceba** uma solução DiffServ para um conjunto de serviços (ver respostas-modelo no fim).

# T05 — Direções recentes de investigação

Os slides são só uma lista de tópicos. O importante é **saber dar exemplos** de cada área e **ligá-los à matéria do T01–T04** (é assim que costumam aparecer: como "que direções respondem a este desafio?").

| Área | Exemplos | Liga a… |
|---|---|---|
| **QoS, QoE e inferência QoS→QoE** | foco em CDNs mas aplicável a outros serviços; inferir a QoE com **AI** a partir de métricas de rede | T01 (MOS, modelos ML de QoE) |
| **Monitorização em Cloud/Fog/Edge, 5G/6G, IoT, M2M, Smart Cities** | medir infraestruturas distribuídas e muito heterogéneas | T02 (distribuído vs centralizado) |
| **In-band Network Telemetry (INT)** | os **próprios pacotes recolhem métricas** (atraso por salto, ocupação de filas, ID do switch) nos switches por onde passam; o destino extrai-as | T02 (alternativa à medição ativa/passiva; visão hop-by-hop sem probes extra) |
| **Classificação de tráfego encriptado** | passar do **DPI** para **análise comportamental com AI** (tamanhos, tempos, padrões) | T02 (portas e TLS dificultam a medição) |
| **Análise massiva de tráfego** | amostragem, filtragem, agregação, **clustering**, **computação paralela na cloud** | T02 (redução de overhead) |
| **Tráfego heterogéneo** | suporte **semântico**, monitorização por contexto (**ontologias, web semântica**) | T01 (context awareness) |
| **Softwarização / virtualização** | monitorização baseada em **SDN (OpenFlow, P4)**, virtualização de recursos, funções de rede em **containers (NFV)** | T02/T03 (controlador SDN tem visão global e pode reprogramar filas/rotas) |
| **Segurança** | **IDS distribuídos** com balanceamento de tráfego; deteção em redes **anonimizadas** | QoP (Protection) |
| **Inteligência artificial** | classificação inteligente de tráfego; deteção de ataques e intrusões | T02 |
| **Transição energética** | monitorização **adaptativa** em redes de sensores, IoT e Smart Cities; mobilidade energética; **ODS da ONU (Agenda 2030)**: Objetivo **7** (energia acessível e limpa) e Objetivo **9** (indústria, inovação e infraestruturas) | — |

**Frase útil para respostas:** "A encriptação e os débitos crescentes tornaram a medição tão difícil como a garantia de QoS; as respostas atuais passam por classificação com AI/ML, telemetria in-band (INT) programável com P4, e monitorização baseada em SDN e na cloud."

# T06 — Encaminhamento IP (IP Routing)

## 1. Routing vs QoS

- O **routing decide o caminho**; a **QoS prioriza e gere** o tráfego nesse caminho. Trabalham em conjunto: o melhor escalonador do mundo não ajuda se o routing mandar o tráfego por um link de 56 kbps congestionado.
- O routing contribui para a QoS **escolhendo caminhos que cumprem os requisitos** (métricas adequadas) e **reagindo dinamicamente** a mudanças de topologia (**fiabilidade e estabilidade**: convergência rápida = menos perdas durante falhas; instabilidade = reordenação, jitter, perdas).

## 2. Requisitos de um protocolo de routing

- **Precisão**: encontrar mesmo a melhor rota (sem loops).
- **Simplicidade**: pouco overhead de memória, CPU e largura de banda.
- **Robustez**: aguentar falhas e situações anómalas.
- **Convergência rápida**: recálculo coerente em todo o domínio após uma mudança.
- **Flexibilidade**: várias métricas, rotas por defeito, hierarquia.
- Outros, como **segurança** (autenticação das mensagens).

## 3. Classificação dos algoritmos

- **Global (Link State)**: todos os routers conhecem a **topologia completa** e os custos; cada um calcula os caminhos sozinho.
- **Descentralizado (Distance Vector)**: cada router só conhece os **vizinhos** e o custo dos links para eles; o cálculo é **iterativo**, com trocas entre vizinhos ("routing por boato").
- **Estático vs dinâmico**: as rotas estáticas são configuradas à mão; as dinâmicas mudam com updates periódicos, alterações de custo ou de topologia e falhas.
- **IGP vs EGP**: dentro de um AS (RIP, OSPF, IS-IS, EIGRP) vs entre ASs (BGP).

### Distance Vector (Bellman-Ford)

- Cada router mantém uma tabela (destino, distância, próximo salto) e **anuncia aos vizinhos** as suas distâncias. Ao receber o vetor de um vizinho v, para cada destino y calcula **D(y) = min_v { c(x,v) + D_v(y) }**. Se encontrar uma rota melhor, atualiza e **volta a anunciar**.
- Processo **iterativo, assíncrono e distribuído**; o tempo de convergência pode ser longo.
- **Boas notícias propagam-se depressa, más notícias devagar.**

**Count-to-infinity (exemplo em linha A–B–C, custos 1):** inicialmente B tem "C a 1" e A tem "C a 2 via B".
1. O link B–C falha. B perde a rota direta para C.
2. Antes de B avisar, A anuncia "C a 2". B pensa: "posso chegar a C via A com 1 + 2 = **3**" — mas o caminho de A passa por B (**loop A↔B**).
3. B anuncia "C a 3"; A, que usa B como próximo salto, atualiza para **4**; B atualiza para 5; …
4. Os valores sobem até ao **infinito** (16 no RIP). Durante esse tempo os pacotes para C andam em **loop** entre A e B até o TTL expirar.

### Link State (Dijkstra)

- Cada router descreve os seus links (vizinhos e custos) num **LSA** e difunde-o por **flooding** a todo o domínio → todos ficam com uma **base de dados idêntica** (o mapa) e **cada nó calcula** os caminhos mais curtos com Dijkstra.
- **Dijkstra**: inicialização (custo dos vizinhos diretos, ∞ para os outros) + ciclo com **n.º de iterações = n.º de nós**; em cada iteração **fixa-se o nó não fixado com menor custo** e atualizam-se os vizinhos dele: D(w) = min(D(w), D(v) + c(v,w)). Ao fim de k iterações conhecem-se os **k destinos mais próximos**. Complexidade O(n²) (O(n log n + E) com heap).

**Exemplo resolvido** (a partir de u; links u–v 2, u–x 1, u–w 5, v–x 2, v–w 3, x–w 3, x–y 1, w–y 1, w–z 5, y–z 2):

| Passo | Fixado | D(v) | D(w) | D(x) | D(y) | D(z) |
|---|---|---|---|---|---|---|
| 0 | u | 2,u | 5,u | **1,u** | ∞ | ∞ |
| 1 | x | **2,u** | 4,x | — | 2,x | ∞ |
| 2 | v | — | 4,x | — | **2,x** | ∞ |
| 3 | y | — | **3,y** | — | — | 4,y |
| 4 | w | — | — | — | — | **4,y** |
| 5 | z | — | — | — | — | — |

Resultado: x = 1 (via x), v = 2 (via v), y = 2 (u–x–y), w = 3 (u–x–y–w), **z = 4 (u–x–y–z)**; o próximo salto é **x** para todos exceto v. Com pesos **Unit** (conta saltos), o caminho para z seria **u–w–z** (2 saltos), cujo custo real é 10 → a escolha dos pesos muda os caminhos e a carga.

- **Heurísticas de pesos** (a escolha dos pesos é um problema de **engenharia de tráfego**):
  - **Unit**: custo 1 por link = conta saltos (ignora capacidade);
  - **InvCap**: custo ∝ **1/capacidade** — favorece links rápidos (é o default do OSPF);
  - **L2-norm**: distância euclidiana entre routers ≈ **atraso de propagação**.

### LS vs DV

| | **Link State** | **Distance Vector** |
|---|---|---|
| Informação | mapa completo | só o que os vizinhos dizem |
| Complexidade das mensagens | **maior**: uma mudança de custo vai para **todos** os nós (flooding) | **menor**: só aos vizinhos, e só se a mudança criar um caminho melhor |
| Convergência | **mais rápida** (pode oscilar se o custo depender da carga) | **lenta** (ciclos, count-to-infinity) |
| Robustez | **superior**: cada nó calcula a sua tabela; um erro fica **isolado** | inferior: um router com erro **propaga-o** a toda a rede |
| Recursos | mais memória (base de dados) e CPU (Dijkstra) | menos |
| Resumo | **mais estável, menos escalável** (precisa de hierarquia/áreas) | simples, mas só para redes pequenas |

- **Link State**: OSPF, IS-IS. **Distance Vector**: RIP, IGRP, EIGRP (EIGRP é DV "avançado"). **Exterior**: EGP, **BGP (path vector)**.

**Distância administrativa (AD)** — complemento muito útil para interpretar tabelas: quando dois protocolos conhecem o mesmo destino, ganha a menor AD (confiança na fonte). Ligada 0, estática 1, **eBGP 20**, **EIGRP 90**, IGRP 100, **OSPF 110**, IS-IS 115, **RIP 120**, iBGP 200. Numa tabela Cisco, `[AD/métrica]`.

## 4. RIP (Routing Information Protocol)

- **Distance vector**; métrica = **número de saltos**; **16 = infinito** (inatingível) → **diâmetro máximo de 15**.
- Versões: **RIPv1** classful (não envia máscara, broadcast), **RIPv2** classless (envia máscara, multicast 224.0.0.9, autenticação), **RIPng** (IPv6).
- Mensagens em **UDP, porta 520**; envia a **tabela completa a cada 30 s**. Versões mais recentes variam (aleatorizam) este tempo para evitar a **sincronização global** dos routers.
- **Timers** (valores Cisco por defeito, complemento):
  - **update** (30 s): periodicidade dos anúncios;
  - **invalid** (180 s): sem updates durante este tempo, a rota fica **inválida** (métrica 16);
  - **holddown** (180 s): durante este tempo **não se aceitam "melhores" rotas** para esse destino (evita acreditar em informação antiga que ainda circula);
  - **flush** (240 s): **remove** a entrada da tabela.
- **Problemas de convergência:** ciclos, **count-to-infinity**, tempo de propagação. Os timers longos agravam-nos.
- **Soluções:**
  - **Split horizon**: **não anunciar uma rota pela interface por onde foi aprendida** (no exemplo A–B–C, A nunca diria a B "C a 2", porque aprendeu C de B → resolve). Resolve muitos casos, mas **não topologias em anel** (o boato pode dar a volta por outro caminho).
  - **Split horizon with poison reverse**: em vez de omitir, anuncia a rota por essa interface com **métrica 16** (diz ativamente "não chegas a C por mim") — mais robusto, mensagens maiores.
  - **Triggered updates**: propaga as alterações **imediatamente**, sem esperar 30 s — acelera a convergência, mas gera **mais tráfego em cascata**.
  - **Holddown**: ver acima.
- **Processamento de um update recebido:**
  - destino **novo** → instala (se métrica < 16);
  - métrica **melhor** → instala com o novo next-hop;
  - métrica **pior** de **outro** next-hop → ignora;
  - métrica **pior** do **mesmo** next-hop → instala (é o próprio next-hop a dizer que piorou; atualiza a métrica);
  - métrica **igual** de outro next-hop → o RFC manda ignorar; a **Cisco instala uma rota paralela** (load balancing).
- **`show ip route`**: `R 172.16.50.0 [120/1] via …` → **[distância administrativa / métrica]**; a AD do RIP é **120**, métrica 1 salto.
- **Rotas paralelas:** **process switching** consulta a tabela **por pacote** → balanceamento **por pacote** (pode reordenar pacotes, mau para TCP/voz); **fast switching** usa **cache** → os pacotes seguintes para o mesmo destino seguem a mesma rota (balanceamento **por destino**).
- **Fine-tuning:** `offset-list` **aumenta a métrica** das rotas aprendidas/anunciadas numa interface. Serve, por exemplo, para que um **link de backup lento com menos saltos não seja o preferido**.

**Cenário dos slides (NewYork / Chicago / Ames):** NewYork liga a Chicago por T1 (172.16.250.0), Chicago liga a Ames por T1 (172.16.252.0) e NewYork liga **diretamente a Ames por 56 kbps** (172.16.251.0). A rede de Ames é 172.16.100.0.
- Configuração: `router rip` + `network 172.16.0.0` (o RIP anuncia as redes ligadas dentro desse bloco).
- Depois dos updates, o NewYork tem `R 172.16.100.0 [120/1] via 172.16.251.2, Serial1` — **1 salto pelo link de 56 kbps** (rota "amarela": menos saltos, mas possivelmente muito pior).
- A rede 172.16.252.0 aparece com **duas rotas paralelas** `[120/1]` (via Chicago e via Ames): mesma métrica por next-hops diferentes → a Cisco instala as duas.
- E se o link de 56 kbps foi posto como **backup**? Com `offset-list` na Serial1 a métrica aprendida por ali sobe, e a tabela passa a `R 172.16.100.0 [120/2] via 172.16.250.2, Serial0` — **2 saltos via Chicago, pelos T1** (rota "verde": melhor qualidade).
- **Limitações (porque só serve redes pequenas):** só conta saltos (**ignora largura de banda e atraso** → pode escolher um link de 56 kbps em vez de dois de 100 Mbps); **envia tabelas completas** (overhead, escalabilidade); **convergência lenta**; **diâmetro máximo de 15**.

## 5. IGRP / EIGRP (Cisco)

### IGRP

- Distance vector **proprietário** da Cisco, substituído pelo EIGRP. Introduziu a **métrica composta**, agregada ao longo do caminho assim:
  - **bandwidth** → a **menor** do caminho (o gargalo);
  - **delay** → a **soma** dos delays;
  - **reliability** → a do **pior** link (1–255);
  - **load** → a do link **mais carregado** (1–255);
  - **MTU** → a **menor** (não entra na métrica).
- **Métrica por defeito = BW + Delay**, com **BW = 10 000 000 / menor largura de banda (kbps)** e **Delay = soma dos delays em dezenas de µs**.
- Fórmula geral: **Metric = [k1·BW + k2·BW/(256 − load) + k3·Delay] · [k5/(reliability + k4)]**, com **k1 = k3 = 1** e **k2 = k4 = k5 = 0** por defeito (com k5 = 0 o último fator é ignorado).
- Incluir **load e reliability** torna a métrica **dinâmica** → pode causar **instabilidade nas rotas** (as rotas mudam com a carga, a carga muda com as rotas → oscilação).

### EIGRP

- Cisco, **norma aberta desde 2013** (RFC 7868).
- **Métrica = (BW + Delay) × 256** (mesma lógica do IGRP, mais resolução).
- **Updates só quando há alterações** (não periódicos), **parciais** e **fiáveis**; suporta máscaras (**classless**); usa **hellos** para descobrir vizinhos.
- **DUAL (Diffusing Update Algorithm):**
  - descobre vizinhos e deteta a sua perda; transmite updates de forma **fiável**;
  - a **topology table** guarda **todas as rotas** conhecidas para cada destino (não só a melhor); a melhor (**successor**) é copiada para a routing table;
  - (complemento) uma rota alternativa é **feasible successor** se a distância que o vizinho anuncia (**reported distance**) for **menor que a nossa melhor distância atual** (**feasible distance**) — esta **condição de exequibilidade garante que a alternativa não passa por nós** (não há loop);
  - se o successor falha, usa **imediatamente** um feasible successor da topology table (sem recalcular nem perguntar); se não houver, entra em **modo ativo** e **pergunta aos vizinhos** (queries em difusão);
  - resultado: **convergência muito rápida e sem loops**.

## 6. OSPF (Open Shortest Path First)

### Funcionamento

- **Link state**: os routers descrevem as suas interfaces/links em **LSAs**, difundidos por flooding; cada nó tem a **visão global** (LSDB) e corre o **Dijkstra (SPF)**.
- (complemento) Corre diretamente sobre IP (**protocolo 89**), multicast **224.0.0.5** (todos os routers OSPF) e **224.0.0.6** (DR/BDR). Pacotes: **Hello** (descobrir/manter vizinhos — por defeito a cada 10 s, dead interval 40 s), **DBD** (resumo da base de dados), **LSR** (pedir LSAs), **LSU** (enviar LSAs), **LSAck**. Estados de vizinhança: Down → Init → 2-Way → ExStart → Exchange → Loading → **Full** (bases sincronizadas). Os LSAs são refrescados a cada 30 min.
- **Hierárquico com áreas:**
  - cada área tem routing local e **o SPF corre dentro dela** (cada router só tem o mapa detalhado da sua área);
  - **todas as áreas sumariam as suas rotas para a backbone (área 0)**, que as redistribui pelas outras (todo o tráfego inter-área passa pela área 0 — topologia em estrela, sem loops entre áreas);
  - as áreas **reduzem o impacto de alterações e falhas**: o SPF é pesado e corre de novo a cada mudança de estado — com áreas, uma falha só obriga a recalcular **na própria área**; as outras só veem uma mudança de resumo (ou nada).

### Custo

- **Custo = 10⁸ / largura de banda (bps)** (referência 100 Mbps):
  - Ethernet 10 Mbps = **10**; FastEthernet (100 Mbps) = **1**; T1 (1,544 Mbps) = **64**; 56 kbps = **1785**.
  - Custo de um caminho = **soma** dos custos das interfaces de **saída** ao longo do caminho.
  - O custo pode ser definido manualmente (`ip ospf cost`) ou alterando a referência 10⁸ (necessário hoje: com 10⁸, 1 Gbps e 10 Gbps davam ambos custo 1).
  - Atenção: o custo usa o valor de `bandwidth` configurado na interface (ex.: `bandwidth 56` numa série → custo 1785), não necessariamente o débito físico.

### Tipos de router

- **Backbone router**: tem interface na **área 0**.
- **Internal router**: todas as interfaces numa **só área**.
- **ABR (Area Border Router)**: interfaces em **várias áreas** (uma delas a 0); **sumaria** entre áreas.
- **ASBR (AS Boundary Router)**: **importa rotas externas** de outro AS ou protocolo (redistribuição).
- (Um router pode ter vários papéis — ex.: interno da área 1 e ASBR.)

### Tipos de área

- **Stub area**: **não recebe rotas externas** (LSA 5/4); usa uma **default route para o ABR** (o ABR tem de gerar a default).
- **Totally stubby**: o mesmo, mas também **não recebe rotas inter-área** (LSA 3) — usa a default para **todo** o tráfego que sai da área; só tem a base de dados local. Ideal para **filiais com uma única saída**.
- (complemento) **NSSA**: stub que pode ter um ASBR próprio (LSA tipo 7).

### LSAs

| Tipo | Nome | Gerado por | Âmbito / conteúdo |
|---|---|---|---|
| 1 | Router LSA | cada router | os seus links; inundado **dentro da área** |
| 2 | Network LSA | **DR** | routers ligados a uma rede multiacesso; dentro da área |
| 3 | Summary LSA | **ABR** | redes de **outras áreas**; **não vai para áreas totally stubby** |
| 4 | ASBR Summary LSA | ABR | como chegar ao **ASBR**; **não vai para áreas stub** |
| 5 | External LSA | **ASBR** | rotas **externas** ao AS; **não vai para áreas stub** |

### DR / BDR

- Numa rede **multiacesso** (ex.: Ethernet com n routers), se todos formassem adjacência com todos haveria n(n−1)/2 adjacências e flooding repetido. Elege-se um **DR (Designated Router)** e um **BDR (Backup)**: todos trocam LSAs **só com o DR/BDR**, e o DR gera o LSA tipo 2 e redistribui. **Reduz o tráfego** e mantém as bases **sincronizadas**.
- (complemento) Eleição: maior **prioridade OSPF**, desempate pelo maior **Router ID**; prioridade 0 = nunca é DR; a eleição não é preemptiva. **Não se escolhe um router fraco para DR** (é quem mais trabalha).

### Tipos de rota na tabela

- **O** = intra-área; **O IA** = inter-área; **O E1/E2** = externa. A **AD do OSPF é 110** → `[110/custo]`.
- (complemento) **E2** (por defeito): o custo é **só a métrica externa** (não soma o custo interno até ao ASBR); **E1**: soma o custo interno. E1 é melhor quando há vários ASBR (escolhe o mais próximo).

### Configuração (exemplo dos slides)

```
router ospf 10
 network 172.16.0.0 0.0.255.255 area 0     ! usa wildcard mask (inverso da máscara)
! no ASBR:
 redistribute rip metric 100 subnets       ! importa rotas RIP como externas (E2, custo 100)
```

### Design e avaliação

- A **backbone** precisa de boa capacidade e **redundância** e deve servir **só tráfego inter-área**.
- **Planear os endereços** para permitir **sumarização** (blocos contíguos por área).
- Cerca de **40–80 routers por área** (depende de n.º de redes, CPU, memória).
- ✅ **Escala bem** (áreas), **converge mais depressa** que DV, hellos pequenos e regulares, métrica baseada na largura de banda, classless, sem limite de saltos, autenticação.
- ❌ **Mais complexo**, exige **topologia bem estruturada**, **memória** para a LSDB e **CPU** para o Dijkstra.

### Exemplo de leitura de tabela (topologia NewYork / Chicago / Ames / Paris)

NewYork: Ethernet0 (10 Mbps) = **10**; Serial0 T1 = **64**; Serial1 com `bandwidth 56` = **1785** (confirmado nos slides com `show ip ospf interface`, que mostra o custo e o tipo de rede: BROADCAST na Ethernet, POINT_TO_POINT nas séries).
- `O 172.16.50.0 [110/74] via Serial0` → 64 (T1 até Chicago) + 10 (Ethernet de Chicago) = 74, intra-área.
- `O 172.16.252.0 [110/128] via Serial0` → 64 + 64 (os dois T1, até à série Chicago–Ames).
- `O 172.16.100.0 [110/138] via Serial0` → 64 + 64 + 10 (Ethernet de Ames). **Ao contrário do RIP, o OSPF escolhe sozinho o caminho via Chicago**: pelo link direto de 56 kbps custaria 1785 + 10 = 1795.
- `O IA 10.0.1.0 [110/1795]` → 10 (Ethernet até NewYork2, o ABR) + 1785 (série de 56 kbps para Paris); **IA** porque está na área 1.
- `O IA 10.0.2.0 [110/1805]` → 10 + 1785 + 10 (Ethernet do Paris).
- `O E2 10.0.3.0 [110/100]` → rota **externa** redistribuída pelo Paris (que é **ASBR**); em E2 o custo é só a métrica externa definida (100).
- Configuração dos slides: o NewYork2 (ABR) tem `network 172.16.0.0 0.0.255.255 area 0` e `network 10.0.0.0 0.255.255.255 area 1`; o Paris tem `network 10.0.0.0 0.255.255.255 area 1`, corre também `router rip` e faz `redistribute rip metric 100 subnets` (o `subnets` faz importar também as sub-redes, não só as redes classful).

## 7. BGP (Border Gateway Protocol)

### Conceitos

- **Routing entre ASs baseado em políticas** (não procura o "caminho mais curto", procura o caminho que as **políticas comerciais** permitem). É **path vector** (base distance vector, mas cada rota leva a **lista completa de ASs** e outros **atributos**). Versão atual: **BGP-4**.
- **AS (Autonomous System)**: rede sob uma administração com política própria, com **número único** registado num RIR (ex.: RIPE NCC).
  - **Stub AS**: só origem/destino de tráfego (ex.: empresa);
  - **Transit AS**: ISPs que **levam tráfego de outros ASs**;
  - **Single-homed / multi-homed**: um ou vários pontos de ligação a outros ASs.
- **Usar BGP quando:** o AS é de **trânsito**; há **várias ligações** a outros ASs (multi-homing); é preciso **aplicar políticas**.
- **Não usar quando:** há **só uma ligação** (uma rota por defeito chega); não há políticas; **faltam recursos** (a tabela global tem ~1 milhão de prefixos: memória, CPU); links com **muito pouca largura de banda**.

### Funcionamento

- O **administrador configura os vizinhos** (peers) manualmente — não há descoberta automática.
- Sessão sobre **TCP, porta 179** (fiabilidade dada pelo TCP; por isso o BGP não precisa de refrescos periódicos).
- Primeiro troca a **tabela completa**, depois só **updates incrementais** (anunciar ou retirar prefixos), com um **número de versão da tabela**.
- A **BGP table** guarda **todas as rotas de todos os vizinhos** (não só a melhor) → as alternativas permitem **recuperação imediata**.
- **Keepalive a cada 60 s**, **hold time de 180 s** (3 keepalives); se expirar, **apaga as rotas desse vizinho e fecha a sessão**.
- (complemento) Máquina de estados: Idle → Connect → Active → OpenSent → OpenConfirm → **Established**.

### eBGP vs iBGP

- **eBGP**: vizinhos em **ASs diferentes** (normalmente diretamente ligados).
- **iBGP**: vizinhos **no mesmo AS**; serve para **propagar as rotas externas** pelo interior do AS com uma **política consistente** (todos os routers de fronteira decidem da mesma forma).
- **O iBGP exige full mesh** (todos com todos): **regra de split horizon do iBGP** — uma rota aprendida por iBGP **não é reanunciada a outro vizinho iBGP** (porque o AS_PATH não muda dentro do AS e não serviria para detetar loops). Com n routers: n(n−1)/2 sessões.
- Para reduzir a full mesh: **Route Reflectors** (um router **reflete** as rotas iBGP para os seus clientes, que só falam com ele) ou **Confederations** (divide o AS em **sub-ASs**, com eBGP entre eles).

### 4 tipos de mensagem

- **OPEN**: abre a sessão e anuncia capacidades (versão, **n.º do AS**, **hold timer**, BGP ID, autenticação).
- **UPDATE**: **anuncia** prefixos com os seus atributos ou **retira** prefixos (withdrawn routes). Só se pode anunciar um prefixo para o qual **se tem rota**.
- **NOTIFICATION**: **erro** (hold timer expirado, atributo desconhecido, AS inválido…); depois a **sessão fecha**.
- **KEEPALIVE**: mantém a sessão viva (e confirma o OPEN).

### Anunciar rotas

- `network <prefixo> mask …` (o prefixo tem de existir na tabela de routing);
- `redistribute static`;
- `redistribute ospf` — **cuidado**: instabilidade interna (rotas a aparecer/desaparecer) gera **updates BGP sucessivos** para toda a Internet (*route flapping*);
- **reanunciar** o que foi aprendido de outros peers (é o que faz um AS de trânsito).

### Atributos

- **Obrigatórios** (well-known mandatory) ou **opcionais**; **transitivos** (passam para outros ASs) ou **não transitivos** (só relevantes para o AS que os recebe).
- **ORIGIN**: como a rota foi injetada — **IGP** (`network`), **EGP**, **incomplete** (redistribuída/estática). Preferência: IGP < EGP < incomplete.
- **AS_PATH**: lista dos ASs atravessados (cada AS acrescenta o seu ao anunciar por eBGP).
  - serve para **escolher a rota** (preferir a mais curta) e **detetar loops** (se o meu AS aparece no caminho, rejeito a rota);
  - permite **políticas** com AS-path access-lists e **expressões regulares** (`^4$` = originada no AS 4 e recebida diretamente dele; `^$` = originada no próprio AS; `_4_` = passa pelo AS 4).
- **NEXT_HOP**: o IP para onde enviar o tráfego. **O eBGP altera-o** para o IP da sua interface externa; **o iBGP não o altera** (por isso os routers internos têm de saber chegar ao next-hop externo, via IGP ou `next-hop-self`).
- (complemento) **LOCAL_PREF** (dentro do AS; maior = preferido; controla o tráfego de **saída**), **MED** (sugere ao vizinho por onde **entrar**; menor = preferido), **COMMUNITY** (etiquetas para aplicar políticas).

### Seleção do caminho

Regras aplicadas **em sequência** até sobrar uma rota. Ordem Cisco (complemento, os slides dão o início e o AS_PATH): **weight** mais alto (local ao router) → **LOCAL_PREF** mais alta → rota originada localmente → **AS_PATH mais curto** → **ORIGIN** mais baixo (IGP < EGP < incomplete) → **MED** mais baixo → **eBGP antes de iBGP** → menor métrica IGP até ao next-hop → … → menor router ID. Escolhe-se **uma** melhor rota, que vai para a tabela de routing e é a única anunciada; o load balancing exige configuração extra.

### Filtragem (base das políticas)

- Por **prefixo**: `access-list`, `prefix-list`, `distribute-list`.
- Por **AS_PATH**: `ip as-path access-list` (com expressões regulares), aplicada com `filter-list` ou num `route-map`.

### Exemplos dos slides

**Exemplo 1 — TraderMary: empresa (AS 100) ligada a dois ISPs** (ISP-A no AS 192, ISP-B no AS 200):

```
router bgp 100
 network 192.200.200.0 mask 255.255.255.192   ! prefixo próprio a anunciar
 neighbor 192.100.100.254 remote-as 192       ! peer eBGP com o ISP-A
 neighbor 200.1.1.254 remote-as 200           ! peer eBGP com o ISP-B
```

O `show ip bgp neighbor` mostra: BGP version 4, state = **Established**, table version, **hold time 180, keepalive 60 s**, *minimum time between advertisement runs* 30 s, o porto remoto **179**, e o n.º de prefixos recebidos.

**Exemplo 2 — Filtragem com distribute-list** — impedir a TraderMary de aprender certos prefixos do ISP-A:

```
router bgp 100
 neighbor 192.100.100.254 distribute-list 1 in
access-list 1 deny 160.160.0.0
access-list 1 deny 192.200.200.0          ! o próprio prefixo, se voltar pelo ISP
access-list 1 permit 0.0.0.0 255.255.255.255
```

**Exemplo 3 — Duas saídas para o mesmo ISP com route-map e AS-path prepend** — empresa no AS 209 ligada ao ISP-SouthAsia (AS 109) pelos routers **Bombay** e **Madras**; redes internas 192.100.1.0 e 192.100.2.0. Quer-se **distribuir o tráfego de entrada**, sabendo que o ISP usa o comprimento do AS_PATH como critério.

```
! Bombay
router bgp 209
 network 192.100.1.0
 network 192.100.2.0
 neighbor 10.1.1.1 remote-as 209                 ! iBGP com o Madras
 neighbor 192.100.100.253 remote-as 109          ! eBGP com o ISP
 neighbor 192.100.100.253 route-map metric-adj2 out
access-list 1 permit 192.100.2.0 0.0.0.255
access-list 2 permit 192.100.1.0 0.0.0.255
route-map metric-adj2 permit 10
 match ip address 1
 set as-path prepend 209 209                     ! 192.100.2.0 sai com AS_PATH mais longo
route-map metric-adj2 permit 20
 match ip address 2                              ! 192.100.1.0 sai normal
```

Resultado: pelo Bombay, 192.100.2.0 é anunciado com AS_PATH "209 209 209" e 192.100.1.0 com "209". O **Madras faz o inverso**. Logo, o tráfego de entrada para **192.100.1.0 entra pelo Bombay** e para **192.100.2.0 entra pelo Madras**. **Os dois routers anunciam os dois prefixos**: se uma saída falhar, a outra continua a servir ambos (redundância).

**Exemplo 4 — Aceitar só rotas originadas no AS vizinho (route-map + expressões regulares)** — o router R1 (AS 1) só aceita do Router 4 rotas **originadas** no AS 4:

```
ip as-path access-list 1 permit ^4$
router bgp 1
 neighbor 4.4.4.4 remote-as 4
 neighbor 4.4.4.4 route-map foo in
route-map foo permit 10
 match as-path 1
```

Expressões regulares do AS_PATH (tabela dos slides):

| Símbolo | Significado | | Expressão | Significado |
|---|---|---|---|---|
| `^` | início da string | | `.*` | qualquer caminho |
| `$` | fim da string | | `^$` | rotas **originadas localmente** (AS_PATH vazio) |
| `[ ]` | intervalo de caracteres | | `^100_` | **aprendidas do** AS 100 (vizinho direto) |
| `-` | intervalo (ex.: `[0-9]`) | | `_100$` | **originadas no** AS 100 |
| `( )` | agrupamento | | `_100_` | qualquer caminho que **passe** pelo AS 100 |
| `.` | qualquer carácter | | `^4$` | originadas no AS 4 **e** aprendidas diretamente dele |
| `*` / `+` / `?` | 0 ou mais / 1 ou mais / 0 ou 1 | | | |
| `_` | vírgula, chaveta, parêntese, início/fim ou espaço (separa números de AS) | | | |

### Técnicas gerais de política

- **Controlar o tráfego de ENTRADA (AS-path prepend):** com dois ISPs e dois prefixos P1 e P2, anuncia-se **P1 e P2 aos dois ISPs** (redundância), mas no ISP B anuncia-se P1 com o AS repetido (`set as-path prepend 65010 65010`) e no ISP A faz-se o mesmo a P2. Como se prefere o **AS_PATH mais curto**, o tráfego para P1 entra por A e para P2 por B; se um ISP falhar, o caminho mais longo continua disponível.
- **Controlar o tráfego de SAÍDA** (complemento): LOCAL_PREF (ou weight) mais alta nas rotas aprendidas pelo ISP preferido.
- **Não ser trânsito** (empresa multi-homed): só anunciar aos ISPs os **prefixos próprios** — `ip as-path access-list 1 permit ^$` aplicado à saída (ou prefix-list só com P1 e P2). Senão, a empresa anunciaria ao ISP A as rotas do ISP B e passaria a transportar tráfego entre eles.

## 8. Configuração do routing e QoS (ligar tudo)

Pergunta recorrente: *"Explique como as configurações dos protocolos de encaminhamento são cruciais para o funcionamento da rede e para a QoS."* Pontos a usar:

1. **Métricas e pesos decidem os caminhos → decidem a carga e o atraso.** RIP (saltos) pode mandar tráfego por um link de 56 kbps; OSPF (InvCap) e EIGRP (BW + delay) evitam-no. A escolha Unit/InvCap/L2-norm é **engenharia de tráfego**.
2. **Convergência e estabilidade**: timers (holddown, hello/dead, keepalive/hold), triggered updates e DUAL determinam quanto tempo há **perdas e loops** após uma falha → afetam disponibilidade e perdas.
3. **Métricas dinâmicas** (load/reliability no IGRP) e **redistribuição sem filtros** (OSPF → BGP) causam **oscilações** e route flapping → jitter, reordenação.
4. **Hierarquia e sumarização** (áreas OSPF, stub/totally stubby) reduzem a carga de CPU/memória e o impacto de falhas.
5. **Políticas BGP** (prepend, LOCAL_PREF, filtros) controlam por onde **entra e sai** o tráfego (balanceamento entre ISPs, redundância, evitar trânsito indesejado); uma má configuração pode tornar um AS em trânsito acidental ou deixar prefixos inalcançáveis.
6. **Distância administrativa** e rotas paralelas (load balancing por pacote vs por destino → reordenação).
7. Erros de configuração (máscaras, áreas, AD, filtros) → **loops, buracos negros, assimetria** — e nenhum mecanismo de QoS compensa isso.

**Exemplo de cálculo comparativo** (dois caminhos entre dois routers):
- Caminho A: 2 saltos — link de 100 Mbps (delay 100 µs) + link de 10 Mbps (delay 1000 µs);
- Caminho B: 1 salto — T1 de 1544 kbps (delay 20 000 µs).
- **RIP**: A = 2, B = 1 → escolhe **B** (o pior).
- **OSPF**: A = 1 + 10 = 11; B = 10⁸/1 544 000 ≈ 64 → escolhe **A**.
- **IGRP**: A = 10⁷/10 000 + (100 + 1000)/10 = 1000 + 110 = **1110**; B = 10⁷/1544 + 20 000/10 ≈ 6476 + 2000 = **8476** → **A**. EIGRP: × 256, mesma escolha.

## Perguntas prováveis (T06)

- LS vs DV (mensagens, convergência, robustez, escalabilidade). Aplicar Dijkstra.
- Count-to-infinity: o que é e como split horizon, poison reverse, triggered updates e holddown ajudam. Porque é que o RIP só serve redes pequenas?
- Métrica composta do IGRP/EIGRP; DUAL e topology table.
- OSPF: áreas, tipos de router, stub vs totally stubby, tipos de LSA, DR/BDR; calcular custos (10⁸/BW); interpretar `[120/1]`, `[110/74]`, `O IA`, `O E2`.
- BGP: eBGP vs iBGP, full mesh vs route reflector, NEXT_HOP, mensagens, keepalive/hold time, atributos, políticas (prepend, não-trânsito, filtros por AS_PATH).
- Como a configuração do routing afeta a QoS.

# Respostas-modelo às questões exemplo

## Questão 1 — Serviços diferenciados (DiffServ)

**(i) Mecanismos na periferia e no core**

*Periferia (ingress/egress, boundary nodes)* — onde está a complexidade:
- **Classificação MF** (multi-campo: IPs, portas, protocolo, interface) → identifica a que serviço/cliente pertence cada fluxo.
- **Meter** (ex.: token bucket, srTCM/trTCM) → verifica se o tráfego está dentro do perfil contratado (TCS).
- **Marker** → escreve o **DSCP** (e remarca o tráfego fora de perfil para uma precedência de descarte maior).
- **Policer/dropper** → descarta o excesso (protege a rede de quem envia mais do que contratou).
- **Shaper** (sobretudo no **egress**) → atrasa o tráfego para cumprir o perfil acordado com o domínio seguinte.
- Também gestão de filas e escalonamento, como qualquer nó.

*Core (interior)* — simples e rápido, para escalar:
- **Classificação BA** (só pelo DSCP) → identifica o agregado.
- **Escalonamento** (PQ para EF, WFQ/WRR para AF e default) → implementa o **PHB** (a quota de recursos de cada classe).
- **Gestão ativa de filas** (RED/WRED/RIO, ECN) → implementa as precedências de descarte do AF e evita congestão.

*Objetivo geral:* fazer o trabalho por fluxo (caro) **só uma vez, na fronteira**, para o core só tratar **agregados** → diferenciação **escalável**, sem estado por fluxo nem sinalização.

**(ii) Solução para telefonia IP num domínio**

1. **Requisitos**: atraso num sentido < 150 ms, jitter < ~30 ms, perda < 1% (Y.1541 classe 0, G.114). Débito por chamada: G.711 a 64 kbps com pacotes de 20 ms = 160 B de voz + 40 B de IP/UDP/RTP = 200 B × 50 pps = **80 kbps** por sentido (sem cabeçalho de ligação).
2. **Classificação e marcação no ingress**: MF por portas RTP/IPs dos telefones/VLAN de voz (ou confiar na marcação dos telefones, validando-a) → **EF (46)** para a voz; **CS5 (ou AF31)** para a sinalização SIP, que precisa de fiabilidade mas não de prioridade estrita.
3. **Policing estrito do EF no ingress** com token bucket (r = n.º máx. de chamadas × 80 kbps, b pequeno), **descartando** o excesso — não se faz shaping da voz (atrasaria) nem remarcação (a voz fora de perfil deixaria de ser útil). Isto também protege as outras classes da starvation.
4. **Controlo de admissão de chamadas (CAC)**, ex.: no servidor SIP, limitando o n.º de chamadas simultâneas ao que o EF suporta — sem CAC, a chamada n+1 degradaria **todas** as outras.
5. **Core**: classificação BA; EF numa **fila de prioridade estrita (PQ/LLQ) com limite de taxa** (ex.: ≤ 30% do link) → menor atraso e jitter; restantes classes em **WFQ**; **sem RED no EF** (o UDP não abranda, só se perderia voz); filas EF curtas.
6. **Egress**: shaping/remarcação conforme o SLA com o domínio seguinte.
7. **SLA/SLS/TCS**: a SLS fixa atraso, jitter, perda e disponibilidade; a TCS fixa a classificação (que tráfego é EF) e o token bucket.
8. **Monitorização** (liga ao T02): medição ativa (OWAMP/probes marcadas EF) entre edges para verificar o SLS.

*Justificação:* EF + PQ dá a "linha virtual" de que a voz precisa; o policing e o CAC garantem que a prioridade não rouba recursos às outras classes; o core continua simples (escala).

## Questão 2 — Medição de tráfego

**(i) Metodologias: ativa vs passiva** — ver a tabela do T02 (§6). Resposta tipo: definição de cada uma, como funcionam (probes com n.º de sequência e timestamps vs observação do tráfego real), exemplos (ping/OWAMP vs SNMP/NetFlow/tcpdump), vantagens (versatilidade e facilidade de estimar QoS edge-to-edge vs não intrusiva e realista) e desvantagens (overhead e perturbação, escolha do padrão de provas vs volume de dados, aplicabilidade limitada, combinação de medições hop-by-hop e sincronização). Fechar com **quando usar cada uma** e que se complementam.

**(ii) Online vs offline: âmbito, dificuldades, soluções**

- **Offline** — âmbito: planeamento de capacidade, accounting/faturação, caracterização de tráfego, diagnóstico e forense, estudos de longo prazo. Dificuldades: **volume** de dados a guardar e processar; **privacidade** (payloads, IPs); traces podem não ser representativos; atraso na obtenção de resultados. Soluções: guardar só **cabeçalhos (snaplen)** ou **registos de fluxo (IPFIX)**, **amostragem**, **agregação**, compressão, **anonimização**, processamento paralelo/cloud.
- **Online** — âmbito: feedback de curto prazo ao **routing e policing**, deteção de anomalias/ataques, verificação de SLA em tempo real. Dificuldades: **acompanhar o débito** (nanossegundos por pacote a 10–100 Gbps), memória limitada, **não ser intrusivo**, **sincronização** de relógios para medidas one-way, encriptação e portas dinâmicas que dificultam a classificação, decisões com dados incompletos. Soluções: **amostragem/filtragem/agregação** (PSAMP), medição **ao fluxo** em vez de ao pacote, **hardware dedicado** (DAG, FPGA, TAPs), **arquitetura distribuída** com processamento local e coletor central, **INT/P4/SDN**, classificação por **ML**, NTP/GPS/PTP para sincronização, escolha cuidadosa dos **vantage points**.

## Questão 3 — Encaminhamento

**(i) OSPF e diferenças face a outros protocolos** — usar o T06 §6: link state, LSAs e flooding, LSDB idêntica, Dijkstra/SPF, hierarquia em áreas com backbone 0, tipos de router e de área, LSAs, DR/BDR, custo 10⁸/BW, convergência rápida, classless, sem limite de saltos, hellos. **Diferenças:**
- vs **RIP**: RIP é DV, métrica em saltos (ignora capacidade), tabela completa a cada 30 s, convergência lenta, count-to-infinity, máx. 15 saltos, plano; OSPF é LS, custo por largura de banda, updates só com mudanças (+ refresco a 30 min), rápido, hierárquico, escalável, mas mais exigente em CPU/memória e configuração.
- vs **EIGRP**: EIGRP é DV avançado (DUAL), métrica composta BW + delay, updates parciais, convergência muito rápida com feasible successors; originalmente proprietário Cisco; OSPF é norma aberta e hierárquico.
- vs **BGP**: BGP é path vector **entre ASs**, decide por **políticas e atributos** (não por custo), sessões TCP configuradas manualmente; OSPF é IGP, **dentro de um AS**, decide pelo caminho de menor custo.

**(ii) Configurações e QoS** — usar o T06 §8 (métricas/pesos → caminhos → carga e atraso; timers → convergência → perdas; métricas dinâmicas e redistribuição → instabilidade; áreas e sumarização; políticas BGP; erros de configuração → loops/buracos negros), com o **exemplo numérico RIP vs OSPF vs IGRP** e o exemplo do `offset-list` (RIP a escolher o link de 56 kbps por ter menos saltos).

# Respostas às perguntas prováveis

Respostas curtas, ao nível de um teste, às perguntas deixadas no fim de cada tema. Remetem para as secções onde a matéria está desenvolvida. (O T05 não tem lista própria: a "frase útil" no fim dessa secção serve de resposta-tipo.)

## T01

**1. Porque é que o best-effort não chega? Porque não basta sobredimensionar?**
O IP é datagrama, sem reservas nem garantias: com pouca carga funciona bem, mas com congestão **todo o tráfego sofre por igual**, e um router FIFO não distingue uma chamada de voz de um download. O TCP elástico tolera isso; voz, vídeo interativo e controlo em tempo real não (atraso > 400 ms ou perdas de 10% tornam-nos inutilizáveis). Sobredimensionar não chega porque: (i) a largura de banda continua limitada e cara em muitos troços (acesso, móvel, ligações internacionais) e o tráfego cresce sempre; (ii) mesmo com capacidade folgada há **rajadas**, falhas e caminhos assimétricos que atrasam pacotes sensíveis, logo é preciso **diferenciar**; (iii) continuam a surgir aplicações exigentes e heterogéneas. Conclusão: são precisos **mecanismos de controlo** (modelos de serviço, policing, escalonamento, AQM) e contratos SLA que permitam vender serviços diferenciados.

**2. Distinga aplicações hard-RT, soft-RT e elásticas e os seus requisitos.**
- **Hard-RT** (VoIP clássico, emulação de circuitos): atraso e jitter apertados e perda baixa; **não se adaptam**, ou têm os recursos ou falham.
- **Soft-RT / adaptativas** (streaming, videoconferência adaptativa): precisam de uma largura de banda mínima e de limites de atraso/jitter, mas **adaptam-se dentro de limites** (baixam o bitrate, aumentam o buffer).
- **Elásticas** (FTP, web, e-mail sobre TCP): toleram atraso, **não toleram perda de dados** (o TCP retransmite) e usam a largura de banda que houver.
Intuição: a voz tolera alguma perda mas não atraso; um ficheiro tolera atraso mas não perda.

**3. Diferença entre QoS, QoE e QoP. O que é o MOS e como se obtém hoje?**
- **QoS**: desempenho **objetivo da rede** (atraso, jitter, perda, débito, disponibilidade), medido por equipamentos e sondas e usado em decisões de rede.
- **QoE**: qualidade **percebida pelo utilizador**, que depende também de expectativas, contexto, dispositivo e conteúdo; boa QoS é necessária mas não suficiente, e a relação QoS→QoE é não linear.
- **QoP**: visão **unificada** com três eixos: *Performance* (≈ QoS), *Perception* (≈ QoE) e *Protection* (segurança, disponibilidade, privacidade). Um serviço rápido e agradável mas inseguro não tem qualidade.
- **MOS**: nota de 1 (mau) a 5 (excelente) da qualidade global de voz/vídeo tal como julgada por pessoas. Originalmente era a média de **testes subjetivos** com observadores; hoje é **estimado por métodos objetivos** (PESQ P.862, POLQA P.863, E-model G.107, PEVQ para vídeo) e, cada vez mais, por **modelos de ML** que o inferem a partir de métricas de QoS.

**4. Calcule um rebuffering ratio. Que outras métricas de QoE recolheria?**
Rebuffering ratio = tempo parado em rebuffering / duração do vídeo. Ex.: num vídeo de 5 min (300 s) houve 3 paragens de 4 s → 12/300 = **4%** (o startup delay não entra). Outras métricas: **startup delay**, **bitrate médio**, **n.º de mudanças de bitrate**, **taxa de falhas de arranque** (video playback failure), e, de forma mais geral, **MOS**, TTR (tempo até a página/conteúdo aparecer) e frame rate percebido. Recolhem-se **no cliente** (ferramentas RUM como Conviva, Mux, Bitmovin) ou com testes sintéticos.

**5. Que limiares de atraso define a ITU para a interatividade?**
Atraso num sentido (G.114): **0–150 ms** boa interatividade; **150–400 ms** tolerável (ex.: ligações intercontinentais/satélite); **> 400 ms** má (as pessoas falam por cima umas das outras). Na Y.1541, as classes 0 e 2 exigem IPTD ≤ 100 ms, as 1 e 3 ≤ 400 ms.

## T02

**1. Porque são preferíveis métricas one-way? Que problema trazem e como se resolve?**
Porque os **caminhos são assimétricos**, a **alocação de recursos difere** entre sentidos (ex.: ADSL) e as **filas comportam-se de forma diferente** em cada direção: o RTT mistura os dois sentidos e não diz qual dos sentidos está mal. Muitas aplicações (streaming) dependem só de um sentido. O problema é a **sincronização de relógios** entre emissor e recetor: um desvio de 5 ms dá 5 ms de erro no OWD. Resolve-se com **NTP** (~ms, só para medidas grosseiras), **GPS** (µs) ou **PTP/IEEE 1588** (sub-µs, com hardware), ou recorrendo a métricas que não precisam de sincronização (IPDV).

**2. Defina OWD, IPDV e IPLR. Qual não precisa de sincronização e porquê?**
- **OWD/IPTD**: tempo desde que o 1.º bit sai da fonte até o último chega ao destino (indefinido se o pacote se perde).
- **IPDV**: diferença entre os OWD de dois pacotes; no IETF entre consecutivos, V_n = D_n − D_(n−1); na ITU face a uma referência, D_n − D_0. Pode ser positivo, zero ou negativo.
- **IPLR**: pacotes perdidos / pacotes enviados (perdido = não chegou, chegou depois do limite, corrompido ou falhou o reassembly).
O **IPDV não precisa de sincronização**: se o relógio do recetor tem um offset Δ, os dois OWD medidos trazem +Δ e na diferença o offset cancela-se. (O IPLR também não precisa, só de números de sequência; o OWD é o que precisa.)

**3. Calcule loss distances e loss periods para uma sequência `r`/`x`.**
Método: numerar os pacotes (dizer se começa em 0 ou 1); **loss distance** = diferença entre os números de sequência de duas perdas sucessivas (a 1.ª perda tem distância 0); um **loss period** começa em cada perda cujo pacote anterior foi recebido, e perdas consecutivas pertencem ao mesmo período.
Ex.: `r x x r r x r x` (P1…P8). Perdas em P2, P3, P6, P8 → **IPLR = 4/8 = 50%**; **loss distances = 0, 1, 3, 2**; **loss periods = 3**, a começar em P2, P6 e P8, com comprimentos 2, 1, 1. (O exemplo dos slides, com 4 períodos, está resolvido no T02 §5.)

**4. Medição ativa vs passiva; centralizada vs distribuída; online vs offline.**
- **Ativa** (ping, OWAMP, iperf): injeta probes com n.º de sequência e timestamp → versátil, mede edge-to-edge quando se quer, mas o overhead **perturba a rede** e é preciso escolher padrões de prova. **Passiva** (SNMP, NetFlow/IPFIX, tcpdump): observa o tráfego real → não intrusiva e realista, mas só mede onde/quando há tráfego, gera **muito volume** e medir edge-to-edge exige **combinar e sincronizar** medidas de vários pontos. Usa-se a ativa para verificar SLAs e a passiva para saber o que os utilizadores fazem; complementam-se.
- **Centralizada**: todos os pontos enviam para um servidor → visão integrada, mas não escala, ponto único de falha e gera tráfego. **Distribuída**: processamento local e só se enviam resultados → escala, mas exige coordenação e sincronização.
- **Offline**: planeamento, accounting, forense; dificuldades = volume, privacidade, representatividade; soluções = snaplen, registos de fluxo, amostragem/agregação, anonimização, compressão. **Online**: feedback ao routing/policing, deteção de ataques, SLA em tempo real; dificuldades = acompanhar o débito (~67 ns por pacote a 10 Gbps), memória, não ser intrusiva, encriptação; soluções = amostragem/filtragem/agregação, medição ao fluxo, hardware dedicado (DAG, FPGA, TAP), arquitetura distribuída, INT/P4/SDN e ML.

**5. SPAN vs TAP. O que é um vantage point e como se escolhem?**
- **SPAN** (port mirroring): o switch copia portas/VLANs para uma porta de análise → barato e configurável por software, mas **descarta pacotes com carga alta**, pode alterar o timing e não copia pacotes com erros. **TAP**: hardware passivo inline que faz uma **cópia exata e completa** (erros e timing fiéis), mas custa dinheiro e obriga a interromper o link para instalar.
- **Vantage point**: o local onde se observa o tráfego; determina **o que se vê** e com que granularidade. Escolhe-se em 3 passos: **obter o mapa da rede**, **identificar os pontos possíveis** (que tráfego passa por cada um) e **escolher a cobertura ótima**, equilibrando cobertura completa com evitar dados duplicados (sensores sobrepostos contam o mesmo tráfego duas vezes).

**6. Filtragem vs agregação vs amostragem. Pacote vs fluxo; porque se removem entradas da flow cache?**
- **Filtragem**: fica só com o que cumpre um critério definido *a priori* (exata, restrita). **Agregação**: guarda contadores por grupo (exata para o agregado, restrita, um bin por valor). **Amostragem**: escolhe alguns pacotes (aproximada, mas **geral**: responde a perguntas não previstas; estima-se o total multiplicando por n, e os fluxos pequenos podem escapar). Combinam-se.
- **Ao pacote** (tcpdump, Wireshark): granularidade máxima e timing exato (permite medir jitter), mas volume enorme e caro em links rápidos. **Ao fluxo** (NetFlow, IPFIX, sFlow): um registo por 5-tuplo + ToS + interface, com bytes, pacotes e instantes de início/fim → muito menos volume e suportado pelos routers, mas **perde o timing por pacote**.
- Uma entrada sai da flow cache (e é exportada) por: **timeout de inatividade** (o fluxo acabou), **cache cheia** (espaço para fluxos novos), **timeout ativo em fluxos longos** (para reportar estatísticas a tempo e evitar overflow dos contadores) e fim explícito da conexão TCP (FIN/RST).

## T03

**1. Diferença entre policing e shaping. Onde se aplica cada um?**
O **policing** compara o tráfego com um perfil e, ao excesso, **descarta ou remarca**; não tem buffer, logo **não acrescenta atraso** mas causa perdas (que no TCP originam retransmissões). Aplica-se tipicamente no **ingress**, para proteger a rede de quem envia mais do que contratou. O **shaping** **atrasa** o excesso num buffer até estar conforme (só descarta se o buffer encher): menos perdas, mais atraso. Aplica-se no **egress**, para que o tráfego entregue ao domínio seguinte cumpra o contrato e não seja cortado pelo policer do vizinho.

**2. Leaky bucket vs token bucket. Quanto tráfego admite um token bucket em T?**
O **leaky bucket** faz sair os pacotes a **taxa constante**: elimina rajadas mas usa mal os recursos (uma rajada espera mesmo com a rede livre). O **token bucket** gera tokens à taxa r até à capacidade b e **permite rajadas até b**, mantendo a média r: em qualquer intervalo T, tráfego ≤ **r·T + b**.
Ex.: r = 1 Mbps, b = 250 kB = 2 Mb. Em T = 3 s admite 1·3 + 2 = **5 Mb**. Uma rajada de 3,5 Mb com o balde cheio: 2 Mb conformes; com policer, 1,5 Mb são descartados/remarcados; com shaper, ficam em fila e saem à taxa r em 1,5/1 = **1,5 s**.

**3. srTCM vs trTCM: parâmetros e regra das cores; quando usar cada um.**
- **srTCM** (RFC 2697): **CIR, CBS, EBS**; tokens à taxa CIR enchem primeiro Tc (até CBS) e o excedente vai para Te (até EBS). B ≤ Tc → **verde**; senão B ≤ Te → **amarelo**; senão **vermelho**. Usa-se quando há **uma só taxa** e só interessa controlar o **tamanho das rajadas**.
- **trTCM** (RFC 2698): **CIR + CBS** e **PIR + PBS**, dois baldes independentes. Testa primeiro o pico: B > Tp → **vermelho**; senão B > Tc → **amarelo**; senão **verde**. Usa-se quando é preciso **policiar também a taxa de pico** (ex.: AF com CIR garantida e PIR máxima).
As cores mapeiam para as precedências AFx1/AFx2/AFx3.

**4. PQ vs CBQ vs WRR vs WFQ. Qual sofre de starvation e como se evita? Calcule frações WFQ.**
- **PQ**: serve sempre a fila mais prioritária não vazia → menor atraso para a classe alta, mas **starvation** das classes baixas. Evita-se com **policing/limite de taxa da classe prioritária e controlo de admissão** (ou trocando por CBQ/WFQ).
- **CBQ**: serve x_i bytes de cada fila em round-robin → resolve a starvation, escala mal com muitas classes.
- **WRR**: pesos fixos, w_i pacotes por volta → work-conserving, garante mínimo, mas injusto com pacotes de tamanhos diferentes (conta pacotes, não bytes).
- **WFQ**: a fila i recebe R·W_i/ΣW_j, recalculado à medida que fluxos entram e saem → justo em bytes, sem starvation, mais complexo.
Ex.: link de 20 Mbps, pesos = precedência + 1, com 1 fluxo de precedência 0, 2 de precedência 3 e 1 de precedência 5 → ΣW = 1 + 2·4 + 6 = 15. Prec. 0: 20/15 ≈ **1,33 Mbps**; cada prec. 3: 20·4/15 ≈ **5,33 Mbps**; prec. 5: 20·6/15 = **8 Mbps** (soma 20).

**5. RED vs RIO/WRED vs ECN. Papel dos bits ECT e CE. Porque é que o ECN é melhor para tráfego interativo?**
- **RED**: com a média da fila entre min_th e max_th descarta **ao acaso** com probabilidade crescente até max_p; acima de max_th descarta tudo. Mantém as filas curtas e evita a **sincronização global do TCP**, mas não distingue tráfego.
- **RIO/WRED**: vários perfis RED na mesma fila, com limiares mais baixos para o tráfego out-of-profile / de maior precedência de descarte → implementa as precedências AFx1/x2/x3.
- **ECN**: em vez de descartar, o router **marca** o pacote. **ECT** é posto pela **fonte** (os extremos sabem reagir); **CE** é posto pelo **router** quando o AQM teria descartado; o recetor ecoa (ECE), a fonte reduz a janela e confirma (CWR).
O ECN é melhor para tráfego interativo porque a fonte abranda **sem perder o pacote**: não há retransmissão nem timeout, o que, em fluxos curtos e interativos, evitaria atrasos de centenas de ms.

## T04

**1. Porque não escala o IntServ? O que faz o DiffServ de diferente? Como combiná-los?**
O IntServ reserva recursos **por fluxo** com RSVP: todos os routers do caminho guardam **estado por fluxo**, fazem controlo de admissão, classificação multi-campo e escalonamento por fluxo, e o soft state tem de ser **refrescado** → milhões de fluxos no core = memória, CPU e sinalização incomportáveis; além disso basta um router sem suporte para quebrar a garantia. O DiffServ **não tem sinalização nem estado por fluxo**: classifica e condiciona **uma vez no edge**, marca o DSCP, e o core trata só **agregados/classes** (escala, mas dá garantias relativas). Combinação: **IntServ/RSVP no acesso** (poucos fluxos, admissão por fluxo) e **DiffServ no core** (fluxos agregados e marcados no edge; o RSVP atravessa o core de forma transparente), ou RSVP agregado (RFC 3175).

**2. Estrutura do DS-field. Que PHB corresponde a 101110? E a 010100?**
Byte ToS/Traffic Class = **6 bits DSCP + 2 bits ECN**. **101110 = 46 = EF**. **010100 = 20 = AF22** (classe 010 = 2, precedência 10 = média; 8·2 + 2·2 = 20).

**3. EF vs AF. O que significam i e j em AFij? Como se implementam as precedências?**
**EF**: baixo atraso, jitter e perda, débito garantido ("linha virtual"), para voz; implementa-se com **fila de prioridade estrita com limite de taxa** e exige policing estrito no edge. **AF**: 4 classes × 3 precedências, entrega "assegurada" para o tráfego in-profile e melhor esforço para o excesso. Em **AFij**, **i** (1–4) = classe → quantidade de **recursos** (buffers, largura de banda); **j** (1–3) = **precedência de descarte** dentro da classe (j = 3 descartado primeiro). As precedências implementam-se com **WRED/RIO**: a mesma fila por classe (para não reordenar pacotes do mesmo fluxo) com limiares diferentes por precedência, sendo o j marcado no edge por um policer de 3 cores.

**4. Classificação MF vs BA: onde e porquê.**
**MF** (multi-campo: IPs, portas, protocolo, interface) faz-se **no ingress**, por fluxo, para decidir a marcação; é cara, por isso faz-se **uma só vez**. **BA** (só o DSCP) faz-se **no core**, sobre agregados; é rapidíssima. É esta divisão que torna o DiffServ escalável.

**5. Funções do traffic conditioner.**
**Classifier** (separa os pacotes por perfil) → **Meter** (mede e decide se está in/out-of-profile, ex.: token bucket, srTCM/trTCM) → **Marker** (escreve/reescreve o DSCP) → **Shaper** (atrasa para impor o perfil) e/ou **Dropper** (descarta o excesso, ou seja, é o policer). As regras vêm da TCS.

**6. Relação SLA / SLS / TCS.**
**SLA ⊃ SLS ⊃ TCS**. O **SLA** é o contrato cliente–ISP (aspetos administrativos e técnicos: preço, penalizações, suporte); a **SLS** é a parte **técnica** (ex.: atraso < 150 ms, perda < 1%, disponibilidade 99,9% para a classe de voz); a **TCS** são as **regras de classificação e condicionamento** (que tráfego é marcado EF, token bucket r/b, o que fazer ao excesso).

**7. Conceba uma solução DiffServ.**
Ver a resposta-modelo da Questão 1 (telefonia IP) e a tabela RFC 4594 no T04 §6. Esqueleto: requisitos por serviço → classes/DSCP (voz EF, sinalização CS5, vídeo AF4x, dados críticos AF2x, resto DF, scavenger CS1) → edge: MF + meter/marker (sr+bs para EF, trTCM para AF) + policing → core: BA, PQ com limite para EF, WFQ para o resto, WRED nas AF, sem AQM no EF → egress: shaping conforme o SLA → controlo de admissão para EF → monitorização (medição ativa entre edges).

## T06

**1. LS vs DV. Aplicar Dijkstra.**
No **LS** cada router difunde (flooding) LSAs com os seus links, todos ficam com o mesmo mapa e cada um corre o Dijkstra; no **DV** cada router só troca o seu vetor de distâncias com os vizinhos (Bellman-Ford: D(y) = min_v{c(x,v) + D_v(y)}). LS: mensagens mais pesadas (cada mudança vai para todos), **convergência rápida**, **mais robusto** (cada nó calcula sozinho, um erro fica isolado), mais memória/CPU e precisa de áreas para escalar. DV: mensagens só a vizinhos, simples, mas **convergência lenta**, loops e count-to-infinity, e um erro propaga-se.
Dijkstra: inicializar com os custos dos vizinhos diretos (∞ nos outros); em cada iteração **fixar o nó não fixado de menor custo** e atualizar os vizinhos dele com D(w) = min(D(w), D(v) + c(v,w)); n.º de iterações = n.º de nós. Ver a tabela resolvida no T06 §3 (z = 4 por u–x–y–z).

**2. Count-to-infinity e soluções. Porque é que o RIP só serve redes pequenas?**
Quando um link falha, um vizinho ainda anuncia a rota antiga (que passa pelo próprio router); os dois passam a apontar um para o outro e vão aumentando a métrica 1 a 1 até ao "infinito" (16 no RIP), com os pacotes em loop entretanto. **Split horizon**: não anunciar uma rota pela interface por onde foi aprendida (resolve o caso em linha, não anéis). **Poison reverse**: anunciá-la por essa interface com métrica 16 (mais robusto, mensagens maiores). **Triggered updates**: enviar logo as alterações em vez de esperar 30 s (converge mais depressa, mais tráfego). **Holddown**: durante 180 s não aceitar "melhores" rotas para um destino que caiu (ignora informação velha). O RIP só serve redes pequenas porque **conta saltos** (ignora largura de banda e atraso), envia a **tabela completa a cada 30 s**, **converge devagar** e tem **diâmetro máximo de 15**.

**3. Métrica composta do IGRP/EIGRP; DUAL e topology table.**
IGRP: **métrica = BW + Delay**, com BW = 10⁷ / menor largura de banda do caminho (kbps) e Delay = soma dos delays (µs) / 10; a fórmula geral inclui load e reliability (k2, k5), mas por defeito estão a 0 porque tornam a métrica dinâmica e instável. EIGRP: a mesma × 256. Ex.: caminho de 10 Mbps (1000 µs) + 100 Mbps (100 µs) → 10⁷/10 000 + 1100/10 = 1000 + 110 = **1110** (EIGRP 284 160). O **DUAL** mantém na **topology table** todas as rotas para cada destino; a melhor é o **successor**; uma alternativa cuja distância reportada é menor que a nossa feasible distance é um **feasible successor** (garantidamente sem loop) e entra **imediatamente** se o successor falhar. Sem feasible successor, o router fica ativo e pergunta aos vizinhos. Resultado: convergência muito rápida e sem loops, com updates só quando há mudanças, parciais e fiáveis.

**4. OSPF: áreas, routers, stub vs totally stubby, LSAs, DR/BDR, custos e leitura de tabelas.**
- **Áreas**: o SPF corre dentro de cada área; todas sumariam para a **área 0** (backbone), por onde passa todo o tráfego inter-área → uma falha só obriga a recalcular na própria área.
- **Routers**: internal, backbone (interface na área 0), **ABR** (várias áreas, sumaria), **ASBR** (importa rotas externas).
- **Stub**: sem rotas externas (LSA 4/5), usa uma default para o ABR; **totally stubby**: também sem rotas inter-área (LSA 3), só a default → ideal para filiais com uma saída.
- **LSAs**: 1 router (cada router, na área), 2 network (DR), 3 summary (ABR), 4 ASBR summary (ABR), 5 external (ASBR).
- **DR/BDR**: em redes multiacesso, todos trocam LSAs só com o DR/BDR, evitando n(n−1)/2 adjacências e flooding repetido.
- **Custo = 10⁸ / BW (bps)**: 100 Mbps = 1, 10 Mbps = 10, T1 = 64, 56 kbps = 1785; custo do caminho = soma das interfaces de saída. Ex.: T1 + T1 + Ethernet 10 Mbps = 64 + 64 + 10 = 138.
- **Leitura**: `[120/1]` = RIP (AD 120), 1 salto; `[110/74]` = OSPF (AD 110), custo 74 (64 + 10); `O IA` = rota OSPF **inter-área**; `O E2` = rota **externa** redistribuída por um ASBR, cujo custo é só a métrica externa (não soma o custo interno; o E1 soma).

**5. BGP: eBGP vs iBGP, full mesh vs route reflector, NEXT_HOP, mensagens, timers, atributos, políticas.**
- **eBGP** entre ASs diferentes; **iBGP** dentro do AS, para espalhar as rotas externas com política consistente.
- O iBGP exige **full mesh** porque uma rota aprendida por iBGP não é reanunciada a outro par iBGP (o AS_PATH não muda dentro do AS e não deteta loops) → n(n−1)/2 sessões; um **route reflector** reflete as rotas para os seus clientes, que só falam com ele (alternativa: confederações).
- **NEXT_HOP**: o eBGP muda-o para o seu IP; o iBGP não o altera → os routers internos têm de chegar ao next-hop externo (via IGP ou `next-hop-self`).
- **Mensagens**: OPEN, UPDATE (anuncia/retira prefixos), NOTIFICATION (erro, fecha a sessão), KEEPALIVE. Sessão TCP 179; **keepalive 60 s, hold time 180 s**.
- **Atributos**: ORIGIN, **AS_PATH** (escolha do caminho mais curto e deteção de loops), NEXT_HOP, LOCAL_PREF (saída), MED (entrada), COMMUNITY.
- **Políticas**: **AS-path prepend** para controlar por onde entra o tráfego (o prefixo anunciado com AS_PATH mais longo num ISP entra pelo outro, mantendo redundância); LOCAL_PREF para a saída; **não ser trânsito** anunciando só os prefixos próprios (`ip as-path access-list 1 permit ^$` à saída); filtros por prefixo (distribute/prefix-list) e por AS_PATH (`^4$` = originado e aprendido do AS 4).

**6. Como a configuração do routing afeta a QoS.**
O routing decide o caminho e a QoS só gere o tráfego nesse caminho. A métrica escolhida decide a carga e o atraso (o RIP pode escolher um link de 56 kbps por ter menos saltos; o OSPF e o EIGRP não). Os timers e o algoritmo decidem quanto tempo há perdas e loops depois de uma falha. Métricas dinâmicas e redistribuição sem filtros geram oscilações e route flapping (jitter, reordenação). Áreas e sumarização reduzem o impacto das falhas. As políticas BGP controlam por onde entra e sai o tráfego. Erros de configuração criam loops e buracos negros que nenhum mecanismo de QoS compensa. Ver o T06 §8 e o exemplo RIP vs OSPF vs IGRP.

# Fórmulas e valores a decorar

| O quê | Valor |
|---|---|
| Interatividade (atraso num sentido) | < 150 ms bom; 150–400 ms tolerável; > 400 ms mau |
| MOS | 1 (mau) a 5 (excelente) |
| Rebuffering ratio | tempo parado / duração do vídeo |
| IPLR | perdidos / enviados |
| IPDV (IETF) | OWD_i − OWD_(i−1); não precisa de relógios sincronizados |
| Disponibilidade Y.1540 | disponível se IPLR < c1 (ex.: 0,75 em 5 min) |
| snaplen | IP 20 B; IP+UDP 28 B; IP+TCP 40 B |
| Token bucket | tráfego em T ≤ r·T + b |
| WFQ | fração do fluxo i = W_i / ΣW_j |
| DS-field | 6 bits DSCP + 2 bits ECN |
| EF | 101110 = 46 |
| AFij | 8i + 2j (AF11 = 10 … AF43 = 38); binário ccc dd0 |
| CSn | n × 8 (xxx000) |
| ECN | ECT pela fonte; CE pelo router |
| RIP | UDP 520; 30 s; 16 = ∞; AD 120 |
| IGRP | BW = 10⁷ / BW_min(kbps); Delay = Σ delay(µs) / 10; métrica = BW + Delay; EIGRP × 256 |
| OSPF | custo = 10⁸ / BW(bps); 10 Mbps = 10, 100 Mbps = 1, T1 = 64, 56 kbps = 1785; AD 110 |
| BGP | TCP 179; keepalive 60 s; hold 180 s; AD eBGP 20 / iBGP 200 |
| G.711 sobre IP (20 ms) | 200 B × 50 pps = 80 kbps |
