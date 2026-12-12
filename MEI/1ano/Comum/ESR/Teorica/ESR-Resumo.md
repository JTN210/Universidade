# ESR — Resumo para o teste

Baseado nos slides 1 a 4 (Cap. 2, Multicast, Cap. 9, SIP/RTP/SCTP/QUIC) e nas fichas de autoavaliação + exame 2024/25.

---

## 1. Aplicações em rede (Cap. 2)

### Cliente-Servidor vs P2P

| | Cliente-Servidor | P2P |
|---|---|---|
| Quem serve | Um servidor sempre ligado, IP fixo | Os próprios peers (são cliente **e** servidor) |
| Clientes | Falam só com o servidor, podem ter IP dinâmico | Falam diretamente entre si, entram e saem (*churn*) |
| Escala | Mal: o servidor é o gargalo | Bem: cada peer novo traz mais capacidade (*self-scalability*) |
| Falhas | Servidor = **ponto único de falha** | Resiliente à falha de peers |
| Gestão / segurança | Simples, mais seguro | Complexo, segurança depende dos peers |
| Custo | Mais caro (servidores, data centers) | Mais barato |
| Exemplos | Web, e-mail | BitTorrent, Skype (antigo) |

### Comunicação entre processos
- **Processo cliente** = quem inicia; **processo servidor** = quem espera.
- **Socket** = "porta" entre a aplicação e a camada de transporte.
- Um processo identifica-se por **IP + porta** (ex.: HTTP 80, SMTP 25).
- Sockets podem usar TCP (stream), UDP (datagram) ou **raw** (acesso a ICMP / nível 2). Não são só TCP/UDP e não implicam a Internet (podem ser locais).
- **Princípio end-to-end**: a lógica das aplicações corre nos sistemas finais, não no núcleo da rede.

### Sockets UDP vs TCP
- **UDP**: sem ligação; cada datagrama leva IP + porta destino (`sendto`/`recvfrom`). Pode perder e trocar a ordem.
- **TCP**: o cliente faz `connect`; o servidor tem um socket de boas-vindas (`listen`) e o `accept()` cria **um socket novo por cliente**. Entrega fiável e ordenada (um "tubo" de bytes).

### O que uma aplicação precisa da rede

| Aplicação | Débito | Atraso / jitter | Perdas |
|---|---|---|---|
| Web browsing | elástico | pouco sensível | não tolera |
| Transferência de ficheiros | elástico (quanto mais melhor) | não sensível | não tolera |
| Streaming multimédia (gravado) | alto (vídeo 1–5+ Mbps) | alguns segundos (buffer) | tolera algumas |
| VoIP | baixo (~5–64 kbps) | **muito sensível** (< 150 ms bom, > 300 ms mau) | tolera 1–10% |
| Jogos interativos | baixo (poucos kbps) | **muito sensível** (dezenas de ms) | tolera pouco |
| Videoconferência | médio/alto | **muito sensível** | tolera algumas |

- **TCP**: fiável, controlo de fluxo e congestão, orientado à ligação. Não dá: tempo, débito mínimo, segurança.
- **UDP**: nada disso — mas é simples e rápido (bom para tempo real).
- **TLS**: cifra por cima do TCP (implementado na camada aplicação, com bibliotecas).

### Distribuição de ficheiros: as fórmulas (sai sempre!)

F = tamanho do ficheiro, N = nº de nós, uₛ = upload do servidor, dₘᵢₙ = menor download dos clientes, Σuᵢ = soma dos uploads dos peers.

- **Cliente-servidor:**  D(C-S) ≥ max{ N·F / uₛ ,  F / dₘᵢₙ }
  - cresce **linearmente com N** (o servidor tem de enviar N cópias).
- **P2P:**  D(P2P) ≥ max{ F / uₛ ,  F / dₘᵢₙ ,  N·F / (uₛ + Σuᵢ) }
  - o servidor só envia 1 cópia; os peers ajudam. Cresce muito mais devagar com N.
  - P2P é **sempre ≤** cliente-servidor nas mesmas condições.

**Exemplo (exame 2024/25):** F = 4 Gbit, uₛ = 1 Gbps, dᵢ = 500 Mbps, uᵢ = 100 Mbps (1k = 1000).
- C-S, N=10: max{10·4/1, 4/0,5} = max{40, 8} = **40 s**. Mesmo com download infinito, nunca baixa de 40 s. Se N duplica, o tempo duplica (80 s).
- C-S, N=100, dᵢ = 2 Gbps: 100·4/1 = **400 s** (não 200).
- No C-S o upload dos clientes **não conta**; no P2P conta.
- P2P, N=30: max{4/1, 4/0,5, 30·4/(1+30·0,1)} = max{4, 8, 120/4} = **30 s**.

> Atenção à unidade: se o enunciado disser 1 kbit = 1024 bits, então 4 Gbit = 4·1024³ bits, mas 1 Gbps = 10⁹ bit/s.

### BitTorrent
- Ficheiro dividido em **chunks de 256 kB**. **Torrent** = grupo de peers que trocam chunks. **Tracker** = regista os peers.
- Pede primeiro os chunks **mais raros** (*rarest first*).
- **Tit-for-tat**: envio para os **4 peers que me enviam mais depressa** (revejo a cada 10 s). A cada 30 s escolho 1 peer ao calhas (*optimistic unchoke*) para descobrir parceiros melhores.

### Vídeo, streaming e CDNs
- Vídeo = sequência de imagens (ex.: 24 img/s). A compressão usa 2 tipos de redundância:
  - **Espacial** (dentro da imagem): ex. "N píxeis roxos" em vez de N valores.
  - **Temporal** (entre imagens): só se envia a diferença para a imagem anterior.
  - Custo/benefício: menos bits → menos largura de banda, mas mais processamento e perda de qualidade.
- **CBR** = taxa de codificação fixa; **VBR** = taxa varia. MPEG-1 1,5 Mbps; MPEG-2 3–6 Mbps; MPEG-4 64 kbps–12 Mbps.
- Desafios: **escala** (milhões de utilizadores) e **heterogeneidade** (rede móvel vs fibra).

**DASH** (Dynamic Adaptive Streaming over HTTP):
- Servidor parte o vídeo em **chunks**, cada um codificado em **várias taxas**; um **manifest** dá os URLs.
- O cliente mede a largura de banda e escolhe, chunk a chunk, a **maior qualidade sustentável**. A inteligência está no cliente: **quando** pedir, **que taxa**, **de onde** (servidor perto).
- Equivalente da Apple: HLS.

**CDN** (Content Distribution Network): cópias do conteúdo em muitos servidores perto dos utilizadores.
- Um mega-servidor único não serve: ponto único de falha, congestão, caminho longo, cópias repetidas no mesmo link.
- **Enter deep** (Akamai): muitos servidores **dentro** das redes de acesso, perto do utilizador.
- **Bring home** (Limelight): poucos clusters grandes em POPs **perto** (não dentro) das redes de acesso.
- Funciona com **DNS**: o DNS do site devolve um nome da CDN, e o DNS da CDN devolve o IP do servidor mais próximo.
- A CDN **reduz** a latência, não a elimina.
- Netflix: conta/registo na cloud (Amazon) → manifest → streaming DASH a partir dos servidores CDN.

### Digitalização (resumo rápido)
- Texto: cada carácter → bits (ASCII, 8 bits = 256 caracteres).
- Imagem: matriz de píxeis; RGB 24 bits = 16,7 milhões de cores.
- Áudio: amostrar (ex.: 44,1 kHz) e quantizar cada amostra em bits.

---

## 2. Multicast (comunicação em grupo)

### Porquê?
Mandar N cópias unicast desperdiça recursos (a fonte precisa da lista toda e manda cópias iguais). Com multicast, manda-se **uma cópia** para um **endereço de grupo** e os routers **duplicam** só onde é preciso.

### IGMP (IPv4) / MLD (IPv6) — entre host e router da LAN
- Host quer entrar → envia **IGMP Report** (sem lhe pedirem).
- O router **querier** envia periodicamente **Query**; os hosts respondem com Report (com um timer aleatório, e cancelam se outro já respondeu pelo mesmo grupo).
- Sem Reports durante um tempo → o router assume que já não há membros.
- **IGMPv2**: eleição do querier + mensagem **Leave**. **IGMPv3**: filtrar por fonte (incluir/excluir fontes).
- IGMP funciona na camada de rede (3).

### ASM vs SSM
- **ASM** (Any-Source): recebo de qualquer fonte → só indico o grupo **(\*, G)**.
- **SSM** (Source-Specific): só de uma fonte → indico **(S, G)**. Obriga a árvores baseadas na fonte.

### Como construir a árvore
- **Opt-in** (por pedido): os routers pedem para entrar (join). Ex.: PIM-SM.
- **Opt-out** (flood & prune): manda-se para todos e quem não quer corta (prune). Ex.: PIM-DM.

### Source-based tree vs Shared tree (pergunta clássica)

| | Source-based (por fonte) | Shared (partilhada) |
|---|---|---|
| Árvores | **Uma por fonte** | **Uma para todo o grupo** |
| Raiz | Router junto à fonte | Ponto escolhido: **RP** (Rendezvous Point), configurado ou eleito |
| Join | (S, G) | (\*, G) |
| Vantagem | Caminhos **eficientes** (mais curtos) | **Escala melhor** com muitas fontes (menos estado nos routers) |
| Desvantagem | Não escala com muitas fontes (estado por fonte) | Caminhos menos eficientes; é preciso escolher o RP e levar os dados fonte → RP (encapsulamento unicast) |

### RPF (Reverse Path Forwarding)
O router aceita pacotes multicast só se chegarem pela interface que usaria para **voltar à fonte** (consulta a MRIB). Se chegam por outra, descarta → evita duplicados e ciclos.

### PIM (Protocol Independent Multicast)
"Independente" = funciona com **qualquer protocolo unicast** por baixo (usa a tabela unicast, não tem o seu).

**Porque há dois modos?** Porque depende de como os recetores estão espalhados.

- **PIM-SM (Sparse Mode)** — recetores **poucos e espalhados** (ex.: IPTV na Internet, grandes domínios).
  - Opt-in; por omissão usa **shared tree com RP**; também pode mudar para source-based (caminho melhor, evita encapsulamento, SSM).
  - Host avisa por IGMP → o **DR** (Designated Router) da LAN envia **(\*, G) Join** em direção ao RP.
  - **Soft-state**: os joins são reenviados periodicamente, senão o estado expira.
  - Escala bem, suporta ASM e SSM.
  - **Atenção (ficha 2):** PIM-SM **não usa rede overlay** — trabalha nos routers, ao nível de rede. Overlay é multicast **aplicacional**.
- **PIM-DM (Dense Mode)** — recetores **muitos e concentrados** (ex.: LAN de empresa, domínio pequeno).
  - Opt-out (flood & prune), **só source-based trees**.
  - Inunda tudo → quem não quer envia **(S, G) Prune**. O prune expira e volta a inundar.
  - Novo recetor numa zona cortada → **Graft** (é a única mensagem PIM com ACK).
  - Vantagem: simples, não precisa de RP. Desvantagem: todos os routers guardam estado por fonte; não escala.

### Multicast aplicacional (overlay) — exercício de desenhar árvores (exame)
- Os nós da overlay fazem o papel dos routers.
- **Join**: o cliente pede ao nó vizinho; o pedido sobe até alguém que já esteja na árvore desse grupo (ou até à raiz). Cada nó do caminho passa a encaminhar para baixo.
- Source-based: a raiz está junto à fonte. Shared: a raiz é um nó escolhido (tipo RP) e a fonte envia-lhe os dados.
- Se o caminho até à raiz já tem ramo do grupo, junta-se aí (não cria caminho novo). Usar o caminho mais curto (custos iguais nos links).

---

## 3. Redes multimédia (Cap. 9)

### Áudio digital
- Amostrar a taxa constante e quantizar. **Débito = amostras/s × bits por amostra.**
  - Telefone: 8000 × 8 bits = **64 kbps**. CD: 44 100 amostras/s → 1,411 Mbps.
  - Ficha 3: 16 000 amostras/s, 1024 níveis = 10 bits → 16 000 × 10 = **160 kbps**.
- Exemplos: MP3 96–160 kbps; G.711 64 kbps; G.723.1 5,3 kbps.

**Volume de dados (ficha 3):** vídeo 4 Mbps × 3600 s = 14 400 Mbit = **1800 MB**; áudio 200 kbps × 3600 s = 720 Mbit = **90 MB**. O vídeo pesa 20× mais; o áudio é mais sensível a perdas (o ouvido nota mais).

### 3 tipos de aplicações multimédia
1. **Streaming de conteúdo gravado** — começa a ver antes de descarregar tudo; pode enviar mais depressa do que se vê (buffer). Ex.: YouTube, Netflix.
2. **Voz/vídeo conversacional** — interativo, pouca tolerância a atraso. Ex.: Zoom, WhatsApp.
3. **Streaming ao vivo** — enviado à medida que é produzido. Ex.: jogo de futebol em direto.

### Buffer do cliente e atraso de reprodução
- A rede tem atraso variável (**jitter**) → o cliente guarda um buffer antes de começar a reproduzir (**playout delay**).
- Taxa média de chegada **x** vs taxa de reprodução **r**:
  - x < r → o buffer esvazia → vídeo congela.
  - x > r → não esvazia, se o atraso inicial for suficiente.
- Compromisso: atraso inicial maior = menos congelamentos, mas espera mais.
- **Ficha 3:** servidor a 2 Mbps, começa com 8 Mbit → 8 / 2 = **4 s** de atraso inicial.

### Streaming sobre UDP (clássico, com RTP)
- Envia à taxa de codificação, ignora a congestão; atraso curto (1–2 s); recuperação de erros na aplicação.
- Precisa de **RTP/RTCP** e **RTSP** (controlo: play, pause, saltar).
- **Problemas:** se a largura de banda baixa → congelamentos/perdas; precisa de servidor de controlo RTSP à parte; **firewalls bloqueiam UDP**; difícil em larga escala.

### Streaming sobre HTTP/TCP
- HTTP GET do ficheiro, à taxa máxima que o TCP deixar.
- Taxa varia (controlo de congestão, retransmissões) → precisa de buffer maior.
- Buffer cheio trava o servidor (o servidor não envia mais rápido do que o cliente consome).
- Saltar no vídeo = novo GET com **byte-range** (o que estava no buffer perde-se).
- **Vantagens:** passa firewalls, não precisa de servidor de controlo, mais barato em larga escala.
- **Limitação:** não se adapta à rede (mesma qualidade para todos) → daí o **DASH**.

### VoIP
- Requisito de atraso fim-a-fim: **< 150 ms bom, > 300 ms mau**.
- Fala alterna com silêncio; só se enviam pacotes quando se fala: a 64 kbps, um chunk de **20 ms = 160 bytes**.
- Perdas: **de rede** (buffer do router cheio) e **por atraso** (chega tarde → conta como perdido). Tolera 1–10% de perdas.

**Playout delay fixo (q):** chunk com timestamp t é reproduzido em t + q. q grande → menos perdas; q pequeno → mais interativo.

**Playout delay adaptativo:** estima o atraso com média móvel (EWMA), igual ao RTT do TCP:
- dᵢ = (1 − α)·dᵢ₋₁ + α·(rᵢ − tᵢ)  (α ≈ 0,1)
- vᵢ = (1 − β)·vᵢ₋₁ + β·|rᵢ − tᵢ − dᵢ|  (desvio)
- reprodução do 1.º pacote do *talk spurt* = tᵢ + dᵢ + K·vᵢ
- Só se ajusta no início de cada *talk spurt* (estica/encolhe o silêncio). Deteta-se o início porque o timestamp salta mais de 20 ms sem buraco no nº de sequência.

**Recuperar perdas (escolher um para explicar):**
1. **FEC simples**: a cada n chunks envia 1 extra = XOR dos n. Recupera 1 perda em n+1. Custo: +1/n de largura de banda.
2. **FEC com stream de baixa qualidade**: cada pacote leva também uma cópia fraca do chunk anterior (ex.: PCM 64 kbps + GSM 13 kbps). Se um se perde, usa-se a cópia fraca.
3. **Interleaving**: parte cada chunk de 20 ms em pedaços de 5 ms e mistura-os por vários pacotes. Se um pacote se perde, falta só um bocadinho de cada chunk. Sem overhead, mas mais atraso.
- Retransmitir (ACK/NAK) não serve: demora 1 RTT.

**Skype (antigo):** P2P com **supernós** (overlay para encontrar utilizadores) + servidor de login central. Se os dois estão atrás de **NAT**, usam supernós como **relay**.

---

## 4. SIP — sinalização

### Objetivo
Protocolo de **sinalização** (camada aplicação) para **criar, modificar e terminar sessões** (chamadas, videoconferências). Visão: chamar alguém pelo **nome/e-mail**, esteja onde estiver, em qualquer dispositivo.

**Funcionalidades:** localizar o utilizador; ver se está disponível; acordar media/codecs (capacidades); estabelecer a sessão; gerir a sessão (transferir, pôr em espera, mudar codec, convidar outros, terminar).

- Endereço **SIP URI**, tipo e-mail: `sip:bob@domain.com`.
- Estilo **HTTP**: pedido/resposta em texto, mesmos códigos.
- Usa **SDP** para descrever a sessão (IP, porta, codec).
- Porta por omissão: **5060**. Corre sobre UDP, TCP, SCTP…
- Dá primitivas, não serviços: junta-se a RTP, SDP, RTSP para fazer a aplicação completa.

### Entidades
- **User Agent (UA)**: o terminal. **UAC** envia pedidos; **UAS** responde.
- **Registrar**: recebe os **REGISTER** e guarda "este utilizador está neste IP" no **Location Service**.
- **Proxy**: encaminha pedidos em nome do cliente (como um DNS **recursivo**); aplica políticas.
- **Redirect server**: responde "tenta ali" (como DNS **iterativo**).
- **Location Service**: base de dados endereço SIP ↔ IP.

### Mensagens
- Pedidos: **REGISTER**, **INVITE** (começar), **ACK** (confirmar), **BYE** (terminar), **CANCEL** (cancelar pedido pendente), **OPTIONS** (perguntar capacidades).
- Respostas: **1xx** a processar (100 Trying, 180 Ringing) · **2xx** sucesso (200 OK) · **3xx** redireção · **4xx** erro do cliente · **5xx** erro do servidor · **6xx** falha global (ex.: 606 Not Acceptable = não tenho esse codec).

### Chamada no mesmo domínio (alice@mysip.pt → bob@mysip.pt)
```
Bob ──REGISTER──► Registrar (mysip.pt)          (antes, Bob regista o seu IP)
Alice ─INVITE bob@mysip.pt─► Proxy mysip.pt
Proxy ── consulta Location Service → IP do Bob
Proxy ─INVITE─► Bob
Alice ◄─100 Trying── Proxy
Alice ◄─180 Ringing── Proxy ◄── Bob
Alice ◄─200 OK (SDP do Bob)── Proxy ◄── Bob
Alice ─ACK─────────────────────────────► Bob
Alice ◄════ media RTP (diretamente) ════► Bob
Alice ─BYE─► Bob ;  Bob ─200 OK─► Alice
```

### Chamada entre domínios diferentes
Alice → **proxy do domínio dela** → (pelo DNS encontra) **proxy/registrar do domínio do Bob** → Bob. As respostas voltam pelo mesmo caminho. Pode haver redireções (ex. slides: jim@umass.edu liga a keith@poly.edu, o registrar da Poly responde "redirect, tenta keith@eurecom.fr", e o proxy da UMass manda o INVITE para a Eurecom). Os dados de media vão **diretamente** entre os clientes.

### SIP vs H.323
H.323 (ITU, "telefonia") = pacote completo e pesado. SIP (IETF, "web", tipo HTTP) = um só componente, simples (KISS), muito adotado (incluindo 4G/3GPP).

---

## 5. RTP / RTCP — tempo real

### RTP
- Define o **formato dos pacotes** de áudio/vídeo. Corre **por cima do UDP**, nos sistemas finais.
- Cabeçalho (12 bytes) com:
  - **Payload type** (7 bits): que codec (0 = PCM 64 kbps, 3 = GSM 13 kbps, 33 = MPEG2…). Pode mudar a meio.
  - **Nº de sequência** (16 bits): +1 por pacote → **detetar perdas e reordenar**.
  - **Timestamp** (32 bits): instante de amostragem → reproduzir no **tempo certo** e medir jitter. Áudio 8 kHz com chunks de 160 amostras → +160 por pacote. Um frame de vídeo em vários pacotes = mesmo timestamp, sequência diferente.
  - **SSRC** (32 bits): identifica a fonte do stream. Um **mixer** junta streams e as fontes originais passam a **CSRC**.
- **NÃO garante** entrega, ordem nem atraso (os routers nem veem o RTP).
- **Porque se chama "tempo real" então?** Porque dá a informação (timestamp, sequência, tipo) para o recetor **reconstruir o tempo** do media, detetar perdas e identificar o conteúdo.
- Sessão RTP = canal de dados (RTP, porta par) + canal de controlo (**RTCP = porta RTP + 1**).

### RTCP
- Cada participante envia periodicamente relatórios a todos. Serve para **monitorizar a qualidade** e dar feedback (o emissor pode adaptar a taxa).
- Tipos de relatório:
  - **Receiver Report (RR)**: fração de pacotes perdidos, último nº de sequência, jitter médio.
  - **Sender Report (SR)**: SSRC, hora atual, nº de pacotes e bytes enviados.
  - **Source Description (SDES)**: nome, e-mail, ligação SSRC ↔ utilizador.
- **Sincronização** áudio/vídeo (lip-sync): o SR liga o timestamp RTP à hora real (wall-clock).
- **Limite de largura de banda: 5%** da sessão; 75% para os recetores (divididos por todos) e 25% para o emissor.
  - Ex.: vídeo a 2 Mbps → RTCP 100 kbps → emissor 25 kbps, cada um dos R recetores 75/R kbps.

---

## 6. SCTP e QUIC — novos protocolos de transporte

### Porquê? (problemas do TCP)
- **Head-of-line blocking**: se um segmento se perde, tudo o que vem atrás espera, mesmo que não tenha nada a ver.
- É um **fluxo de bytes**: a aplicação tem de marcar onde começa/acaba cada mensagem.
- **Sem multihoming**: uma ligação = um IP de cada lado.
- Vulnerável a **SYN flood**.
- Ligação lenta a estabelecer (TCP + TLS = vários RTT).

### SCTP (RFC 4960) — nasceu para sinalização telefónica (SS7 sobre IP)
Como o TCP (fiável, controlo de congestão, orientado à ligação, full-duplex) **mais**:
- **Mensagens (chunks)**: preserva os limites das mensagens.
- **Multistreaming**: até 64k streams independentes numa só associação → uma perda só bloqueia o seu stream (adeus HOL blocking). Ex.: objetos de uma página web, áudio/vídeo/texto separados.
- **Entrega não ordenada** opcional.
- **Multihoming**: vários IPs por extremo (ex.: Wi-Fi + 4G, dois ISPs). Usa um caminho **primário**; os outros são **reserva** (verificados com HEARTBEAT). É para **redundância, não para balanceamento de carga**.
- **4-way handshake com cookie** (INIT → INIT-ACK com cookie → COOKIE-ECHO → COOKIE-ACK): o servidor não guarda estado até o cookie voltar → protege de SYN flood.
- **SACK** (ACKs seletivos) sempre.
- "Ligação" chama-se **associação**. SCTP é **tão fiável como o TCP**, não menos.
- Usos: sinalização telefónica, redes móveis, aplicações críticas que precisam de failover.

### Tabela SCTP vs TCP vs UDP (ficha 4)

| Serviço | SCTP | TCP | UDP |
|---|---|---|---|
| Entrega fiável | sim | sim | não |
| Entrega não ordenada | sim | não | sim |
| ACKs seletivos | sim | opcional | não |
| Multistreaming | sim | não | não |
| Multihoming | sim | não | não |
| Preserva limites de mensagens | sim | não | sim |
| Proteção SYN flood | sim | não | — |
| Controlo de congestão | sim | sim | não |

Exemplos: fiável → transferência de ficheiros/web (TCP); não ordenada → media/jogos (UDP); multistreaming/multihoming → sinalização telefónica (SCTP).

### QUIC (RFC 9000, Google 2012) — base do HTTP/3
- Corre **sobre UDP** (passa nos middleboxes e pode evoluir no espaço do utilizador) e implementa ele próprio fiabilidade e controlo de congestão.
- **TLS 1.3 incorporado** (tudo cifrado).
- **Streams independentes** → sem HOL blocking entre streams.
- **Estabelecimento rápido**: junta o handshake de transporte e o criptográfico.
- **Migração de ligação**: a ligação tem um ID, não está presa ao IP → muda de Wi-Fi para 4G sem cair.
- Controlo de fluxo por créditos.

### Tempo para estabelecer ligação (nova ligação)
- **TCP**: 1 RTT (SYN, SYN-ACK, ACK) antes dos dados.
- **TCP + TLS**: TCP 1 RTT + TLS 1–2 RTT = **2–3 RTT**.
- **QUIC**: **1 RTT** numa ligação nova (transporte + cripto juntos); **0 RTT** se já falou com o servidor antes.

### HTTP/1.1 vs HTTP/2 vs HTTP/3

| | HTTP/1.1 | HTTP/2 | HTTP/3 |
|---|---|---|---|
| Transporte | TCP | TCP | **QUIC/UDP** |
| Vários pedidos | 1 de cada vez por ligação (ou várias ligações) | Multiplexado numa ligação | Multiplexado em streams QUIC |
| HOL blocking | sim (aplicação e TCP) | resolvido na aplicação, **mas fica no TCP** | **resolvido** |
| Segurança | TLS opcional | TLS na prática | **TLS 1.3 obrigatório** |
| Ligação | lenta | lenta (TCP+TLS) | rápida (1-RTT / 0-RTT) |

Desvantagens do HTTP/3: UDP às vezes bloqueado por firewalls, mais CPU (corre no espaço do utilizador), mais difícil de monitorizar porque vai tudo cifrado.

