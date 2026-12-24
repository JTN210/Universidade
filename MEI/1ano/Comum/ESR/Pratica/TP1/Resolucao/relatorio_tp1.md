# Trabalho Prático n.º 1 - Protocolos de Transporte e Streaming para Serviços Multimédia

**Unidade Curricular:** Engenharia de Serviços em Rede (2026/2027)
**Turno PL:** [PL1]
**Grupo:** [PL14]
**Perfil Experimental Atribuído:** [Perfil C]

**Elementos do Grupo:**

- [João Taveira] - [pg63983]
- [Dinis Peixoto] - [pg63939]
- [João Neiva] - [pg63978]

---

## 1. Configuração Experimental

As experiências documentadas neste relatório foram realizadas utilizando o CORE Emulator para emulação da infraestrutura de rede. A topologia base é composta por um servidor (Streamer), quatro clientes (PC1 a PC4) e dois routers (routerA e routerB) que interligam as redes de acesso.
Os testes decorreram com base no **Perfil [C]**, que define as seguintes condições na ligação principal (routerA-routerB):

- **Largura de Banda:** [10 Mbit/s]
- **Atraso CORE (por sentido):** [10 ms]
- **Perda de pacotes:** [1%]
- **Ping médio medido :** [20.371 ms]
![ping medio|400x300](pingmedio.png)
### Validação do Ambiente 

Após a validação da conectividade da topologia, procedeu-se à análise do ficheiro multimédia de referência (`video_ref.mp4`) através do utilitário `ffprobe`, obtendo-se as seguintes características:

- **Codec de Vídeo:** H264 (High) (avc1)
- **Codec de Áudio:** aac (LC) (mp4a) \*
- **Resolução:** 1280x720
- **Frame rate:** 25 fps
- **Duração:** 00:00:20.08
- **Débito aproximado (bitrate):** $2108 \text{ kbit/s}$

## 2. Baseline HTTP

_Para validar o caminho de dados, realizou-se uma transferência HTTP simples._
**![Gráfico I/O Baseline HTTP|650x300](wiresharkgrafico.png)**

**Análise:** A pilha observada na captura é `Ethernet › IPv4 › TCP` (porta `8080)› HTTP`. A transferência demorou cerca de 4 a 5 s, com um caudal estável cerca de $1250 \text{ pacotes/s}$, nos primeiros 3 s e uma queda no último intervalo, quando o ficheiro termina. Isto corresponde a um débito médio da ordem de $9\text{ Mbit/s}$, próximo da capacidade configurada, $10\text{ Mbit/s}$. Esta baseline serve de referência para o tráfego **HTTP/TCP** das etapas seguintes.

## 3. Etapa 1 - Streaming Adaptativo sobre HTTP (MPEG-DASH)

### 3.1. Representações e Ficheiro MPD

O mesmo conteúdo foi disponibilizado em três representações (R1, R2 e R3), cujas características, medidas com `ffprobe`, e o atributo `bandwidth` declarado no MPD são os seguintes:

| Rep. | Ficheiro             | Resolução | Codec        | Frame rate | Duração  | Débito (ffprobe)      | `bandwidth` no MPD        |
| ---- | -------------------- | --------- | ------------ | ---------- | -------- | --------------------- | ------------------------- |
| R1   | video_360p_500k.mp4  | 640×360   | H.264 (High) | 25 fps     | 00:02:15 | $502 \text{ kbit/s}$  | $502 040 \text{ bit/s}$   |
| R2   | video_540p_1000k.mp4 | 960×540   | H.264 (High) | 25 fps     | 00:02:15 | $1004 \text{ kbit/s}$ | $1 004 773\text{ bit/s}$  |
| R3   | video_720p_2000k.mp4 | 1280×720  | H.264 (High) | 25 fps     | 00:02:15 | $2040\text{ kbit/s}$  | $2 010 619 \text{ bit/s}$ |

**![Output do ffprobe|(400x400)](imagemffprobe.png)

**![Imagem das Representações](imagem2.png)**

Questão 3:￼￼ ￼￼Qual é o papel do ficheiro MPD no MPEG-DASH?

R.: O ficheiro MPD é apresentado como um "menu" em formato XML que descreve a estrutura de uma sessão streaming. Este ficheiro apresenta informações sobre várias representações disponíveis, tais como resoluções, bandwidth e localização dos segmentos, ao cliente. Assim, o leitor tem a capacidade de tomada de decisão sobre a qualidade de representação ideal, consoante as condições da rede em tempo real. No MPD utilizado, a informação relevante para a adaptação é:
- o identificador de cada `Representation` (`id` 0, 1 e 2 para vídeo, e 3 para áudio);
- o `bandwidth` de cada uma (≈ $0,50; 1,00 e 2,01 \text{ Mbit/s}$), que o player compara com o débito estimado;
- a resolução (`width` × `height`) e o `frameRate` (25/1);
- o `SegmentTemplate`, com `timescale`, o segmento de inicialização (`init_$RepresentationID$.m4s`) e o padrão de nome dos segmentos (`chunk_$RepresentationID$_$Number%05d$.m4s`).

### 3.2. Cenário de Referência vs. Perfil do Grupo

| CENÁRIO    | BW CONFIG.          | RTT         | PERDA | REPRESENTAÇÃO | DÉBITO                                                               |
| :--------- | :------------------ | :---------- | :---- | :------------ | :------------------------------------------------------------------- |
| Referência | $10 \text{ Mbit/s}$ | ~$0 ms$     | 0%    | R3            | $2011 \text{ kbit/s}$ (Nominal) / $8202 \text{ kbit/s}$ (Throughput) |
| Perfil C   | $10 \text{ Mbit/s}$ | $20.371 ms$ | 1%    | R3            | $2011 \text{ kbit/s}$ (Nominal) / $4931 \text{ kbit/s}$ (Throughput) |

**Questão 4:** _Compare o cenário de referência com o perfil atribuído. Que diferenças observou?_

R.: No cenário de referência, o leitor utiliza a qualidade máxima de representação, tirando total partido da largura de banda disponível. A introdução do Perfil C, adiciona um atraso de cerca de $20 ms$ e 1% de perda de pacotes, o throughput estimado sofreu uma ligeira redução. No entanto, a largura de banda efetiva permaneceu elevada, pelo que o algoritmo de adaptação conseguiu manter a estabilidade da reprodução na representação R3, embora exista um amortecimento do buffer ligeiramente inferior face às condições ideais. 

**Questão 5:** _O débito nominal corresponde exatamente ao débito observado?_

R.:O débito nominal da representação R3 é $2011 \text{ kbit/s}$, mas o débito observado é consideravelmente superior, atingindo cerca de $8202 \text{ kbit/s}$ no cenário de referência e $4931 \text{ kbit/s}$ no Perfil C. Esta diferença deriva do player não consumir o vídeo à taxa nominal, mas que descarrega os segmentos o mais depressa que a rede permite, para manter um buffer de cerca de 8 a 10 s, e depois espera pelo segmento seguinte. O débito medido durante estes pedidos reflete a capacidade disponível na ligação, e não o ritmo de reprodução. Contribuem ainda, em menor escala, os cabeçalhos **Ethernet, IP, TCP e HTTP** , o áudio e as retransmissões, que no Perfil C são mais frequentes.
 
### 3.3. Experiência de Variação Dinâmica da Largura de Banda

| Intervalo    | BW Config.           | Débito (Throughput)   | Representação | Mudança ABR         | Interrupção?       |
| ------------ | -------------------- | --------------------- | ------------- | ------------------- | ------------------ |
| **0–30 s**   | $10 \text{ Mbit/s}$  | $8202 \text{ kbit/s}$ | R3 (720p)     | Nenhuma (Estável)   | Não                |
| **30–60 s**  | $2 \text{ Mbit/s}$   | $1950 \text{ kbit/s}$ | R2 / R3       | Ajuste ligeiro      | Não                |
| **60–90 s**  | $800 \text{ kbit/s}$ | $517 \text{ kbit/s}$  | R1 (360p)     | Descida para R1     | Sim (Buffer baixo) |
| **90–120 s** | $5 \text{ Mbit/s}$   | $4500 \text{ kbit/s}$ | R3 (720p)     | Subida de qualidade | Não                |

---
### Questões e Análise 
**Questão 1:** *Relação entre a largura de banda disponível e a representação selecionada?* 

R.:O algoritmo ABR do leitor monitoriza constantemente o débito estimado da rede, o player maximiza a qualidade visual optando pelo o nível de representação mais elevado que seja estritamente inferior à largura de banda efetiva disponível no momento.

**Questão 2:** *A mudança de representação ocorre imediatamente?* 

R.: Não é imediata, uma vez que existe um buffer da reprodução, que armazena segmentos previamente descarregados, a transição de qualidade só é refletido no leitor após novos segmentos com um novo bitrate começarem a ser descarregados e consumidos pelo decodificador.

**Questão 6:** *Que condições originaram interrupções (rebuffering)?* 

R.: As interrupções ocorreram nos intervalos em que a largura de banda desceu drasticamente. Por exemplo, valores ligeiramente superiores ou inferiores ao bitrate de representação mínima, que provoca um esvaziamento completo do buffer de segurança, obrigando o leitor a pausar a reprodução até descarregar novos dados.

---

**Questão 1:** _Relação entre a largura de banda disponível e a representação selecionada?_

R.: Abaixo encontram-se as capturas de ecrã que demonstram a adaptação dinâmica do leitor face à variação da largura de banda na rede: 

* **Condição Estável (Alta Largura de Banda):** ![Evolução no player com largura de banda alta](videosembandaalterada.png)

* **Adaptação Dinâmica (Queda de Qualidade / Representação R1):** ![Qualidade reduzida devido à quebra de largura de banda](qualidadereduzida.png)

**Questão 2:** _A mudança de representação ocorre imediatamente?_

R.: O tráfego **HTTP** na porta `8080` foi monitorizado na ligação entre o `routerA` e o `routerB`, permitindo observar o caudal de pacotes nos diferentes cenários: 
* **Cenário de Referência (Sem perdas, $10\text{ Mbit/s}$):** ![Gráfico I/O do Wireshark - Cenário de Referência](graficodesemloss.png)

* **Cenário Dinâmico (Largura de banda reduzida):** ![Gráfico I/O do Wireshark - Largura de Banda Reduzida](graficoqualidadereduzida.png)

**Questão 6:** _Que condições originaram interrupções (rebuffering)?_

R.: As interrupções de reprodução foram causadas pelas restrições da largura de banda da camada de ligação, nas quais se registam numa maior frequência no intervalo de 60-90s com 800 kbit/s. Esta condição originou o rebuffering porque a largura de banda efetiva da rede caiu abaixo do bitrate nominal exigido pela menor qualidade de representação disponível no manifesto do vídeo. Como resultado, a taxa de descarregamento de novos segmentos tornou-se inferior à taxa de reprodução de vídeo pelo utilizador, o que provocou esvaziamento total do buffer de segurança do leitor. Para evitar o encerramento abrupto da transmissão, o player foi forçado a pausar a transmissão até conseguir acumular dados suficientes em buffer para retomar a reprodução de forma fluida.

---
## 4. Etapa 2 - HTTP/2 (TCP) vs HTTP/3 (QUIC)

### 4.1. Análise Protocolar
**![Inserir Print Wireshark HTTP/2 - Mostrar negociação TCP, TLS e ALPN 'h2'](Http2wireshrk.png)**
**![Inserir Print Wireshark HTTP/3 - Mostrar UDP, QUIC e ALPN 'h3'](http3wireshark.png)**

**Questão 1:** _Identifique e compare as pilhas protocolares. Que diferenças são observáveis?_

R.: **Pilhas Protocolares e Diferenças Observáveis:**
 
- **HTTP/2 (TCP/TLS):** Assenta sobre a pilha de transporte TCP e uma camada de segurança TLS (tipicamente TLS 1.3). A análise protocolar permite observar explicitamente um processo de estabelecimento de ligação longo e sequencial: primeiro ocorre o _3-way handshake_ do TCP (`SYN`, `SYN-ACK`, `ACK`), seguido da negociação criptográfica TLS e do respetivo preenchimento do campo ALPN com o valor `h2`.

- **HTTP/3 (QUIC/UDP):** Assenta diretamente sobre o protocolo de transporte UDP, englobando aspetos de segurança (TLS 1.3 integrado) e controlo de fluxo a nível de transporte. Na captura de tráfego, observa-se que o handshake e o estabelecimento da sessão QUIC ocorrem de forma muito mais integrada e rápida nos pacotes iniciais (_Initial_ / _Handshake_), não apresentando a separação tradicional entre o estabelecimento de transporte TCP e o handshake TLS observada no HTTP/2.


### 4.2. Desempenho e Tempos de Transferência

**Tabela Comparativa:**

| **CENÁRIO** | **PROTOCOLO** | **BW** | **RTT** | **PERDA** | **TEMPO MÉDIO** | **DÉBITO MÉDIO**      |
| ----------- | ------------- | ------ | ------- | --------- | --------------- | --------------------- |
| Referência  | HTTP/2/TCP    | 10M    | $10 ms$ | 0%        | $4,569 s$       | $9,26\text{ Mbit/s}$  |
| Referência  | HTTP/3/QUIC   | 10M    | $10 ms$ | 0%        | $4,653 s$       | $9,09 \text{ Mbit/s}$ |
| Perfil [C]  | HTTP/2/TCP    | 10M    | $10 ms$ | 1%        | $8,711 s$       | $4,86 \text{ Mbit/s}$ |
| Perfil [C]  | HTTP/3/QUIC   | 10M    | $10 ms$ | 1%        | $5,889 s$       | $7,18 \text{ Mbit/s}$ |

**![Inserir Gráfico/Figura a comparar Débitos ou Tempos das Capturas](graficotempo.png)**

![Grafico Debito](graficodebito.png)

**Questão 2:** _Diferenças relevantes no cenário de referência?_

R.: No cenário de referência (com largura de banda de 10 Mbps e 0% de perda), ambos os protocolos apresentam um desempenho excelente e tempos de transferência muito baixos. Observa-se que o HTTP/2 obteve um tempo ligeiramente inferior ao HTTP/3 para este ficheiro específico. Isto deve-se essencialmente à maturação e otimização profunda da pilha TCP no _kernel_ do sistema operativo e ao menor _overhead_ computacional em espaço de utilizador (_user-space_) que o QUIC exige em condições de rede ideais e sem perturbações.

**Questão 3:** _Impacto do perfil do grupo? Que parâmetro teve maior influência?_

R.: O parâmetro com uma **influência mais negativa** no desempenho foi a introdução da **Taxa de Perda de Pacotes (1%)**. Com esta alteração, o desempenho de ambos os protocolos degradou-se drasticamente, mas o **HTTP/3 (QUIC) lidou visivelmente melhor com o problema**, registando um tempo médio inferior ($5,889\text{ s}$ vs $8,711\text{ s}$ do HTTP/2) e um débito superior ($7,18\text{ Mbps}$ vs $4,86\text{ Mbps}$). Esta resiliência do HTTP/3 decorre da arquitetura do QUIC sobre UDP, que evita o fenómeno de _Head-of-Line Blocking_ a nível de transporte e gere as retransmissões de pacotes de forma mais eficiente perante perdas na rede.

**Questão 4:** _Porquê que HTTP/3 não é sempre melhor? Quando são relevantes estas diferenças num serviço multimédia?_

R.:Em redes estáveis, locais ou com latência e perdas quase nulas, o **HTTP/3 (QUIC)** pode ter desempenho igual ou ligeiramente inferior ao **HTTP/2 (TCP)**, porque o **QUIC** é implementado em user-space, com maior custo de CPU, enquanto o **TCP** beneficia de décadas de otimização no kernel e em hardware. Além disso, o **QUIC** usa UDP, que pode ser bloqueado ou limitado em algumas redes, obrigando a recorrer ao **HTTP/2**.

Estas diferenças invertem-se em redes móveis, Wi-Fi ou com perdas e variações de latência frequentes. No **HTTP/2 sobre TCP**, a perda de um pacote provoca _head-of-line blocking_ em todos os streams da ligação, já no **QUIC**, os streams são independentes, pelo que a perda afeta apenas o stream correspondente. Num serviço de streaming de vídeo ou de transmissão em direto, isto reduz o _stalling_ e as quebras de qualidade. A isto somam-se o handshake mais rápido (menor tempo de arranque) e a migração de ligação (por exemplo, na passagem de Wi-Fi para dados móveis sem interromper a sessão), melhorando de forma significativa a experiência do utilizador.

---

## 5. Etapa 3 - RTP/RTCP sobre UDP: Unicast vs Multicast

### 5.1. Cenários Unicast (U1 e U2)

**![Inserir Print Wireshark U1 - Mostrar endereços e campos RTP como Payload Type, Seq Num, SSRC](traficou1.png)**
**![Inserir Print Wireshark U2 - Mostrar 2 streams independentes (endereços IP/portas/SSRCs diferentes)](traficou1u2.png)**

**Tabela de Escalabilidade (Débitos):**

| CENÁRIO   | N.º CLIENTES (N) | DÉBITO CAMADA DE LIGAÇÃO (routerA-routerB) |
| :-------- | :--------------- | :----------------------------------------- |
| U1        | 1                | $0,91\text{ Mbit/s}$                       |
| U2        | 2                | $1,82\text{ Mbit/s}$                       |
| Multicast | 2                | $0,91\text{ Mbit/s}$                       |

**Questão 1:** _Como evoluiu o tráfego de U1 para U2?_

R.: O tráfego evoluiu de forma proporcional ao número de clientes. No cenário U1, com apenas um recetor (PC3), a ligação routerA-routerB registou um débito de cerca de $0,91\text{ Mbit/s}$. No cenário U2, ao adicionar o segundo recetor (PC4) com uma stream independente, o débito agregado duplicou para aproximadamente $1,82\text{ Mbit/s}$. Tal acontece porque, em unicast, o servidor envia uma cópia separada da stream a cada recetor, e todas essas cópias atravessam a mesma ligação. Isto confirma a relação teórica N × R (onde N é o número de clientes e R o débito de uma stream), evidenciando o custo linear do unicast em largura de banda e a sua limitação em termos de escalabilidade. Em contraste, no cenário multicast com dois clientes, o débito manteve-se em $0,91\text{ Mbit/s}$, pois o servidor envia uma única stream e a replicação é feita pela rede.

**Questão 2:** _Como distinguir as duas streams U2 no Wireshark?_

R.: No Wireshark, as duas streams do cenário U2 podem ser distinguidas através dos seguintes pontos:  
- **IPs de Destino:** Os pacotes contêm endereços IP de destino diferentes, que correspondem a cada máquina recetora (o PC3 em `10.0.2.13` e o PC4 em `10.0.2.14`), que podem ser isoladas com os filtros `ip.dst == 10.0.2.13` e `ip.dst == 10.0.2.14`.
- **Portas UDP:** Ambas usam a mesma porta de destino `5004`, mas a porta de origem difere (`53452 para o PC3` e `49159 para o PC4`), o que confirma que o servidor mantém dois fluxos UDP independentes, que podem ser utilizadas com os filtros `udp.srcport == 53452` e `udp.srcport == 49159`.
### 5.2. Cenário Multicast

**![Inserir Print Wireshark Multicast - Mostrar destino 239.10.10.10 e provar que há apenas 1 stream](traficomulticast.png)**

**Questão 3:** _Como evoluiu o tráfego no multicast ao juntar o 2º cliente? Onde ocorre a replicação?_

R.: Ao juntar o segundo cliente, o tráfego na ligação routerA-routerB manteve-se constante. Isto acontece porque o servidor envia uma única stream UDP destinada ao grupo multicast `239.10.10.10` , independentemente do número de recetores, como se verifica na captura do Wireshark. A replicação dos pacotes para os vários recetores (`PC3` e `PC4`) não é feita na rede central, mas no ponto onde a árvore de distribuição se ramifica, neste caso o routerB, que encaminha cópias apenas para as interfaces onde existem clientes que aderiram ao grupo através de mensagens IGMP. Assim, o custo na ligação partilhada é constante e independente de N, o que torna o multicast escalável.

**Questão 4:** _Informação do cabeçalho RTP._

R.: O cabeçalho RTP fornece os metadados necessários para a entrega e descodificação correta do fluxo multimédia:
- **Payload Type:** valor numérico que identifica o formato de codificação do conteúdo transportado, permitindo ao recetor escolher o descodificador adequado.
- **Sequence Number:** incrementa em uma unidade a cada pacote, permitindo reordenar os pacotes e detetar perdas, uma vez que o UDP não garante ordem nem entrega.
- **Timestamp:** indica o instante de amostragem do primeiro byte do payload, permitindo reproduzir o conteúdo à cadência correta, medir o _jitter_ e sincronizar streams diferentes (por exemplo, áudio e vídeo).
- **SSRC (Synchronization Source):** identificador, escolhido aleatoriamente pela fonte, que distingue cada stream numa sessão RTP.
- **Marker bit:** em vídeo, assinala normalmente o último pacote de uma frame.
O protocolo auxiliar **RTCP** usa uma porta separada, que serve para monitorizar a qualidade de serviço (QoS): emissor e recetores trocam periodicamente relatórios com estatísticas de perdas, jitter e atraso.

**Questão 5:** _Porquê não usar Multicast IP extremo-a-extremo globalmente (Internet)?_

R.: O multicast IP extremo-a-extremo na Internet global enfrenta várias barreiras técnicas, operacionais e económicas:
- **Suporte e interligação entre operadores:** exigiria que todos os `ISPs` ativassem e operassem protocolos multicast (`IGMP/MLD`, `PIM`) e os interligassem entre domínios, o que na prática não acontece fora de redes geridas.
- **Escalabilidade do encaminhamento:** cada grupo implica estado nos routers, e esse estado não se agrega como os prefixos unicast, tornando as tabelas insustentáveis com um grande número de grupos.
- **Controlo de acesso, segurança e faturação:** qualquer host pode aderir a um grupo, o que dificulta restringir o acesso a assinantes e contabilizar o consumo por utilizador, além de facilitar abusos.
- **Falta de adaptação por cliente:** todos recebem o mesmo fluxo, o que impede o ABR e a adaptação à largura de banda de cada utilizador, assim como o conteúdo a pedido (pausa, retrocesso).
Por estas razões, a solução dominante é o streaming adaptativo sobre `HTTP` (unicast) apoiado em CDNs, que aproximam o conteúdo dos clientes e escalam sem exigir suporte especial da rede. O multicast mantém-se em redes de um único operador, como o `IPTV`.

### 5.3. Projeção de Tráfego (Servidor)

Com base no valor R medido de **0,91**:

- **N = 10:** Unicast $\approx$ $10*0,91\text{ Mbit/s}$ | Multicast $\approx$ $0,91 \text{ Mbit/s}$
- **N = 100:** Unicast $\approx$ $100*0,91 \text{ Mbit/s}$ | Multicast $\approx$ $0,91\text{ Mbit/s}$
- **N = 1000:** Unicast $\approx$ $1000*0,91\text{ Mbit/s}$ | Multicast $\approx$ $0,91\text{ Mbit/s}$

---

## 6. Discussão

Os três mecanismos estudados mostram que não há soluções perfeitas, apenas compromissos diferentes entre qualidade, robustez e custo para a rede.

O streaming adaptativo sobre HTTP vive de um equilíbrio constante entre mostrar o melhor vídeo possível e evitar que a reprodução pare. Quando a largura de banda caiu para 800 kbit/s, o leitor optou por sacrificar a resolução, passando de 720p para 360p (representação R1), para manter a fluidez. Ainda assim, a adaptação é reativa e depende do estado do _buffer_: o débito medido (517 kbit/s) ficou praticamente ao nível do débito da representação mais baixa (502 kbit/s de vídeo, cerca de 525 kbit/s contando com o áudio), sem margem para repor o _buffer_, e por isso ocorreu um episódio de _rebuffering_.Com perdas de pacotes, o débito observado desceu cerca de 40% (de 8202 para 4931 kbit/s), mas a representação escolhida manteve-se, porque a margem em relação ao débito nominal de R3 era bastante ampla.

Na escolha do protocolo de transporte, o melhor depende das condições da rede. Sem perdas, o HTTP/2 sobre TCP foi ligeiramente mais rápido (4,569 s contra 4,653 s do HTTP/3), o que se explica por décadas de otimização do TCP no núcleo dos sistemas operativos. Com 1% de perda (Perfil C), a situação inverteu-se: o HTTP/3, assente em QUIC, reduziu o tempo de transferência em cerca de 32% face ao HTTP/2, por evitar o _head-of-line blocking_ típico do TCP. Estes resultados devem, no entanto, ser lidos com precaução, já que se baseiam em apenas três execuções por cenário e num único valor de perda.

No plano arquitetural, o confronto é entre eficiência técnica e viabilidade prática. O unicast RTP escala de forma linear, $O(N)$: o débito passou de 0,91 para 1,82 Mbit/s com dois clientes. O multicast mantém o custo constante, $O(1)$, nos 0,91 Mbit/s, deixando aos routers nas extremidades da árvore de distribuição o trabalho de replicar o tráfego. O problema é que gerir o estado de encaminhamento entre domínios na Internet global é muito complexo, pelo que o multicast só é realmente viável em redes geridas. Por isso, a Internet continua a apostar no unicast, combinado com CDNs e streaming adaptativo sobre HTTP, que facilita a entrega de conteúdo a pedido e traz robustez através da replicação.
## 7. Conclusões

Os ensaios realizados ao longo deste relatório permitem tirar as seguintes conclusões:

**O buffer protege, mas tem limites,** com cerca de 8 a 10 segundos, absorve bem as quebras de débito da rede, e a pausa não acontece logo no momento em que a rede piora. O rebuffering só surgiu no cenário de 800 kbit/s, quando o débito medido (517 kbit/s) ficou praticamente ao nível do exigido pela representação mais baixa (R1: 502 kbit/s de vídeo, cerca de 525 kbit/s com áudio), o que impediu o player de repor o buffer ao ritmo a que o descodificador o consumia. O player selecionou R3 com 10 Mbit/s (throughput de 8202 kbit/s) e R1 com 800 kbit/s, e a mudança de representação não foi imediata. Convém ainda notar que o débito nominal de uma representação não coincide com o débito observado, porque o player descarrega os segmentos em rajadas para encher o buffer.

**O HTTP/3 aguenta melhor as perdas,** com 1% de perda foi o único parâmetro a distinguir o Perfil C da referência, o tempo de transferência aumentou 91% no HTTP/2 e apenas 27% no HTTP/3. Na prática, o HTTP/2 desceu para um débito médio de 4,86 Mbit/s e 8,711 s de transferência, enquanto o HTTP/3 concluiu em 5,889 s com 7,18 Mbit/s. Sem perdas, porém, o HTTP/2 foi ligeiramente mais rápido (cerca de 2%), pelo que o HTTP/3 não é a melhor escolha em todas as situações.

**O unicast tem custo linear,** na camada de ligação routerA–routerB, o débito duplicou com duas streams unicast (de 0,91 para 1,82 Mbit/s), confirmando que o tráfego aumenta de acordo com a fórmula $N \times R$, o que cria um problema de sobrecarga $O(N)$ no servidor.

**O multicast mantém o custo constante,** o envio para o endereço de grupo `239.10.10.10` manteve o débito em 0,91 Mbit/s na ligação principal, quer com um, quer com dois recetores (PC3 e PC4), porque a replicação é feita junto dos recetores. É o comportamento O(1) esperado. Para N = 1000 clientes, a projeção dá cerca de 910 Mbit/s em unicast contra cerca de 0,91 Mbit/s em multicast, o que mostra bem a escalabilidade do multicast. No entanto, como este só é viável em redes de um único operador, a Internet global acaba por recorrer a arquiteturas de distribuição ao nível aplicacional, baseadas em CDN e HTTP.

---
