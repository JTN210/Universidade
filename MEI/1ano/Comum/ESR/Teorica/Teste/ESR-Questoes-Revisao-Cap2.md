# ESR — Questões de Revisão, Cap. 2 (Application Layer)

Respostas às 21 perguntas do questionário do Blackboard "ESR-24-25-Questões de Revisão-Chapter 2", agrupadas por tema. Em cada pergunta: o que pede, a resposta certa e porquê.

---

## 1. Cliente-Servidor vs P2P (2.1)

### P18 — 2.1-1 Características do **cliente-servidor**
**Resposta: B, C, D**
- B. Há um servidor com IP bem conhecido. ✔
- C. Há um servidor sempre ligado. ✔
- D. O HTTP usa esta estrutura. ✔
- A (cada processo pede e também serve) é **P2P**. E (não há servidor sempre ligado) também é **P2P**.

### P11 — 2.1-2 Características do **P2P**
**Resposta: C, D**
- C. **Não** há servidor sempre ligado. ✔
- D. Cada processo pede serviço aos outros **e** serve quem o contacta. ✔
- A, B e E são de cliente-servidor.

### P3 — 2.1-4 Serviços que o **TCP** dá à aplicação
**Resposta: B, D, E**
- B. Controlo de fluxo: não afoga o buffer do recetor. ✔
- D. Controlo de congestionamento: não afoga a rede. ✔
- E. Entrega sem perdas: retransmite o que se perde. ✔
- A (débito garantido) e F (tempo real garantido) **nenhum** protocolo da Internet dá. C (best effort) é o UDP.

### P6 — 2.1-3 Serviços que o **UDP** dá à aplicação
**Resposta: só C (best effort)**
- O UDP só entrega "se der". Não garante entrega, ordem, débito nem tempo, e não tem controlo de fluxo nem de congestionamento.

> **Regra para decorar:** TCP = fiável + fluxo + congestionamento. UDP = best effort e mais nada. Débito e tempo **ninguém** garante.

---

## 2. Streaming de vídeo e CDNs (2.6)

### P1 — 2.6-1 Como é que uma CDN serve milhares de utilizadores ao mesmo tempo?
**Resposta: A.** Guarda e serve várias cópias dos vídeos em vários sites espalhados geograficamente.
- B (um "mega-servidor" central) é o que **não** escala: é um ponto único de falha e fica longe de muitos clientes.
- C (push com machine learning) e D (os clientes trocam vídeo entre si, como em P2P) não são o que uma CDN faz.

### P4 — 2.6-3 O que é o DASH?
**Resposta: A.** O vídeo é dividido em chunks e cada chunk é guardado **em várias taxas (qualidades)**. O cliente pede chunk a chunk, na taxa que cabe na largura de banda **nesse momento**.
- C está errada: o cliente não recebe várias versões do mesmo chunk, pede **uma**, e escolhe pela largura de banda, não pelo tamanho do ecrã.

### P13 — 2.6-4 Para que serve o *manifest file*?
**Resposta: C.** Diz ao cliente **onde** buscar cada segmento de vídeo e **em que taxas** está codificado (URL + bitrate de cada versão).

### P17 — 2.6-2 Definições (associar)
| Definição | Nome |
|---|---|
| 1. Unidade de vídeo, codificada em várias taxas, cada uma num ficheiro | **Chunk** |
| 2. Ficheiro com a localização e a taxa dos ficheiros de cada segmento | **Manifest file** |
| 3. O cliente adapta a taxa ao congestionamento da rede | **DASH** |
| 4. CDN que põe conteúdo nas redes de acesso, perto dos clientes | **Enter deep** (ex.: Akamai) |

> O contrário do *enter deep* é o **bring home**: poucos clusters grandes, perto dos IXPs (ex.: Limelight).

### P20 — 2.6-5 Netflix (escolher as verdadeiras)
**Resposta: só B.** O cliente pede chunks, e cada chunk pode vir numa taxa diferente **e de um servidor diferente**.
- A é falsa: a qualidade muda durante o vídeo (é o DASH).
- C é falsa: o cliente pode mudar de servidor a meio.

### P7, P10, P16 — Playout delay (o gráfico das escadas)

No gráfico, cada unidade de tempo é uma linha vertical cinzenta. Lendo a escada preta (receção), os chunks chegam ao cliente em:

| Chunk | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Chega em t = | 10 | 12 | 13 | 13 | 14 | 17 | 19 | 20 | 22 | 23 | 24 |
| Toca em t = (atraso 6) | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23 | 24 | 25 | 26 |

O playout toca **1 chunk por unidade de tempo**. Com atraso inicial *d*, o chunk *k* toca em `10 + d + (k−1)`.

**P7 e P10 — Menor atraso inicial possível: 4** (na P7 é a opção **A**, na P10 é a **D**)
- Cada chunk tem de chegar até ao seu instante de playout: `chegada(k) − (k−1) ≤ 10 + d`.
- Os valores de `chegada(k) − (k−1)` são 10, 11, 11, 10, 10, 12, 13, 13, **14, 14, 14**. O máximo é 14, por isso 10 + d ≥ 14 e **d = 4**.
- Confirmação: com d = 4, o chunk 9 chega em 22 e toca em 22, o 10 chega em 23 e toca em 23, o 11 chega em 24 e toca em 24. Chegam mesmo à justa, e isso conta como OK. Com d = 3, o chunk 9 tocaria em 21 mas só chega em 22, e perde-se.

**P16 — Máximo de chunks no buffer (com atraso 6): 5** (opção **F**)
- Buffer = chunks recebidos − chunks já tocados.
- Entre t = 14 e t = 16 já chegaram 5 chunks (1 a 5) e ainda nenhum tocou: **5 no buffer**.
- Depois disso nunca passa de 4 (ex.: em t = 17 chegaram 6 e tocaram 2).

> **Ideia geral:** mais atraso inicial significa menos chunks perdidos, mas mais espera e mais buffer. O buffer absorve o **jitter** (atraso variável da rede).

---

## 3. Programação com sockets (2.7)

Código de referência (Python, livro do Kurose):

```
# UDP cliente
clientSocket = socket(AF_INET, SOCK_DGRAM)
clientSocket.sendto(msg, (serverName, serverPort))
resp, serverAddress = clientSocket.recvfrom(2048)

# UDP servidor
serverSocket = socket(AF_INET, SOCK_DGRAM)
serverSocket.bind(('', serverPort))
msg, clientAddress = serverSocket.recvfrom(2048)
serverSocket.sendto(resp, clientAddress)

# TCP cliente
clientSocket = socket(AF_INET, SOCK_STREAM)
clientSocket.connect((serverName, serverPort))
clientSocket.send(msg)

# TCP servidor
serverSocket = socket(AF_INET, SOCK_STREAM)
serverSocket.bind(('', serverPort))
serverSocket.listen(1)
connectionSocket, addr = serverSocket.accept()
connectionSocket.send(resp)
```

### P12 — 2.7-1 Características de um socket **UDP**
**Resposta: B, D, G, H**
- B. Dados de clientes diferentes chegam ao **mesmo** socket. ✔
- D. Transferência não fiável de datagramas. ✔
- G. A aplicação indica o IP e a porta de destino **em cada envio**. ✔
- H. É criado com `socket(AF_INET, SOCK_DGRAM)`. ✔

### P14 — 2.7-2 Características de um socket **TCP**
**Resposta: A, C, F, G**
- A. O servidor pode fazer `accept()`. ✔
- C. Quando um cliente se liga, o servidor cria um **socket novo** para esse cliente. ✔
- F. Transferência fiável e ordenada de bytes (um "tubo"). ✔
- G. É criado com `socket(AF_INET, SOCK_STREAM)`. ✔
- B, D, E e H são de UDP.

### P2 — 2.7-1 Ações do **cliente UDP** (associar)
| Ação | Implementação |
|---|---|
| 1. Criar socket | `socket(AF_INET, SOCK_DGRAM)` |
| 2. Como se identifica o servidor | `(serverName, serverPort)`, ou seja, IP + porta do servidor, em cada envio |
| 3. Enviar ao servidor | `clientSocket.sendto(msg, (serverName, serverPort))` |

### P21 — 2.7-2 Ações do **servidor UDP** (associar)
| Ação | Implementação |
|---|---|
| 1. Criar socket | `socket(AF_INET, SOCK_DGRAM)` |
| 2. Como se identifica o cliente | `clientAddress`, ou seja, IP + porta do cliente |
| 3. Enviar ao cliente | `serverSocket.sendto(resp, clientAddress)` |
| 4. Como sabe o IP e a porta do cliente | Vêm no datagrama recebido: `msg, clientAddress = serverSocket.recvfrom(2048)` |

### P5 — 2.7-3 Ações do **cliente TCP** (associar)
| Ação | Implementação |
|---|---|
| 1. Criar socket | `socket(AF_INET, SOCK_STREAM)` |
| 2. Como se identifica o servidor | No `connect((serverName, serverPort))`, **uma só vez** |
| 3. Enviar ao servidor | `clientSocket.send(msg)` (sem endereço: a ligação já está feita) |

### P8 — 2.7-4 Ações do **servidor TCP** (associar)
| Ação | Implementação |
|---|---|
| 1. Criar socket | `socket(AF_INET, SOCK_STREAM)` (+ `bind` + `listen`) |
| 2. Como se identifica o cliente | Pelo `connectionSocket` que o `accept()` devolve (um por cliente) |
| 3. Enviar (ao cliente) | `connectionSocket.send(resp)` |

### P15 — 2.7-3 Resposta do servidor **UDP**: como sabe o IP e a porta do cliente?
**Resposta: A.** O servidor tira o IP e a porta do cliente do datagrama recebido (`recvfrom`) e tem de os indicar explicitamente no `sendto`.
- D descreve o **TCP** (`accept()`), não o UDP.
- B está errada: a porta do **cliente** não é bem conhecida, só a do servidor. C também: o DNS não serve para descobrir o cliente.

### P9 — 2.7-5 O que faz o `connect()`?
**Resposta: A.** Faz o cliente contactar o servidor TCP e estabelecer a ligação entre os dois (é aqui que acontece o *3-way handshake*).
- C está errada porque o socket é criado pelo `socket()`, não pelo `connect()`.
- B está ao contrário: quem chama o `connect()` é o cliente, não o servidor.
- ⚠️ A opção A tem uma segunda frase esquisita ("se já houver servidores na ligação, este é adicionado"). Isso é falso, porque uma ligação TCP é sempre **ponto-a-ponto**, entre 1 cliente e 1 servidor. Mas a ideia principal de A é a certa.

### P19 — 2.7-4 Quantos sockets? (5 ligações TCP na porta 80)
**Resposta: D = 6.** São 5 sockets de ligação (um por cliente, criados pelo `accept()`) mais 1 socket de boas-vindas, que está em `listen` na porta 80.

> **Regra para decorar:**
> - **UDP**: 1 socket serve todos os clientes, e o endereço vai em **cada** `sendto`.
> - **TCP**: 1 socket de boas-vindas + 1 socket por cliente. O endereço só se dá no `connect`.
