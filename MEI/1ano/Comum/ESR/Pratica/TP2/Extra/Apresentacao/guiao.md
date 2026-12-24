# Guião da apresentação, TP2 ESR (PL1, Grupo 14)

- **Ficheiro:** `apresentacao.html`. Abre em qualquer browser e não precisa de internet.
- **Teclas:** setas para avançar e recuar, `F` para ecrã inteiro. O slide 14 tem 8 passos.
- **Foco:** o professor vai olhar mais para a teoria de redes do que para o código. Os slides 2 a 10 e o 16 são o centro da apresentação. As mensagens (slide 11) e os resultados passam-se depressa.
- **Duração prevista:** cerca de 15 minutos, mais 5 se fizerem a demo. Se tiverem menos tempo, saltem o 11, o 13 e o 15.
- **Divisão:** três partes com tempos parecidos. Escrevam o nome de cada um na tabela.

| Pessoa | Nome | Slides | Tema | Tempo | Perguntas que responde |
|---|---|---|---|---|---|
| **A** | | 1 a 5 e a demo (18) | Porquê um overlay e como se constrói | ~5 min 20 s + 5 min de demo | multicast, articulação/centralidade, 80 %, 20 nós |
| **B** | | 6 a 10 | Protocolo: transporte, entrada, métrica, rotas, ativação | ~6 min 45 s | UDP, RTT/2, 1/8, perda, RIP, ciclos, bootstrapper, servidor reinicia |
| **C** | | 11 a 17, e os de reserva 19 e 20 | Mensagens, resultados e análise crítica | ~6 min 45 s | prova, 11,6 s, histerese, vizinho caído, MTU, RtpPacket |

  A passagem de uma pessoa para a seguinte faz-se com uma frase de ligação (está no fim do último slide de cada parte). No fim da apresentação, cada um faz o seu teste (última secção) sem olhar para as soluções.

## Slides

### Pessoa A: slides 1 a 5 (~5 min 20 s)

**1. Capa (20 s).** "Fizemos um serviço de vídeo em tempo real sobre um overlay: um vídeo, vários clientes e uma só cópia por ligação."

**2. Unicast, multicast, overlay (1 min 30 s).** "Em unicast, cada cliente é mais um fluxo igual a sair do servidor, e as ligações perto dele saturam primeiro. O multicast IP resolvia isto, mas precisa de IGMP e PIM em todos os routers, e quase nenhum operador o ativa entre domínios. Por isso, os serviços OTT fazem multicast na camada de aplicação: os nós da aplicação replicam. O preço são caminhos mais longos do que o caminho IP direto e o tráfego de controlo. Medimos: 795 kbit/s com um cliente, 793 com dois."

**3. Overlay e underlay (1 min).** "O underlay é a rede do CORE com o encaminhamento IP. O overlay são só os nós que correm a nossa aplicação. Uma ligação virtual é um caminho IP inteiro, e pode ter vários saltos. Um router que não corre a aplicação é transparente: se falhar, quem contorna é o IP, e o overlay nem dá por isso."

**4. Escolha dos nós (1 min 30 s).** "Escolhemos os nós em três passos. Primeiro, os terminais. Depois, os pontos de articulação, ou seja, os routers cuja remoção desliga algum terminal: o n3, o n5, o n6 e o n7. Todo o tráfego tem de passar por eles, por isso são bons sítios para replicar. São 11 nós. Se forem menos de 80 % dos PCs e routers, que aqui dá 16, acrescentamos os routers com maior centralidade de intermediação, isto é, por onde passam mais caminhos mais curtos entre terminais: o n8, o n20, o n22, o n19 e o n25. Com 50 % o alvo era 10, e os 11 críticos já chegavam, por isso não entrava nenhum router extra e não havia alternativas."

**5. Todos os routers (1 min).** "Com 16 nós, só os pares n3–n5 e n3–n6 têm caminhos alternativos. Por sugestão do docente, pusemos routers a meio das outras ligações e todos os routers a correr a aplicação. São 20 nós e 29 ligações virtuais. O custo é mais tráfego de controlo."

*Passagem para B:* "Com o overlay montado, o B explica o protocolo que corre em cima dele."

### Pessoa B: slides 6 a 10 (~6 min 45 s)

**6. Transporte (1 min 30 s).** "O bootstrap é TCP, porque é uma troca única que tem de chegar. O vídeo vai em UDP. A 10 fps, um frame vale 100 ms: retransmitido, chega tarde. Além disso, o TCP bloquearia os frames seguintes à espera do perdido, e o controlo de congestão cortaria o débito. O controlo também vai em UDP, porque é estado soft: tudo se repete de 2 em 2 s e expira em 6 s, e uma mensagem perdida é corrigida pela seguinte. O DEACTIVATE é a exceção, mas só acelera: se se perder, o estado expira na mesma."

**7. Entrada (1 min).** "Seguimos a estratégia 2, com um controlador. O nó só sabe o IP do bootstrapper: manda JOIN e recebe a identidade e os vizinhos. Depois manda ALIVE a cada 2 s. O ALIVE leva a hora e volta num ECHO. Como a hora é comparada no mesmo relógio, medimos o RTT sem sincronizar relógios."

**8. Métrica (1 min 15 s).** "O custo de uma ligação é 1 + RTT/2 + 100 vezes a perda. O RTT/2 estima o atraso num sentido, supondo ligações simétricas, e o 1 desempata a favor de menos saltos. O RTT é suavizado como no TCP, com uma média móvel exponencial de peso 1/8: um pico isolado quase não conta, e uma mudança persistente aparece em segundos. A perda mede-se com as mesmas mensagens: um ALIVE sem ECHO conta como perdido, com média de peso 1/5. Assim, 10 % de perda pesa como 10 ms de atraso. No teste, o RTT foi de 3,9 para 99 ms, e o custo daquela ligação passou de cerca de 3 para cerca de 50."

**9. Rotas (1 min 45 s).** "Seguimos a estratégia 1: o servidor inunda um ANNOUNCE a cada 2 s. Cada nó guarda o último anúncio de cada vizinho, escolhe o mais barato e só reenvia o da sua Origem, com o seu nome acrescentado ao caminho. Como no BGP, o caminho corta os ciclos: um nó ignora um anúncio onde já aparece. O resultado é uma árvore de caminhos mais curtos com raiz no servidor. Para não oscilar, só tentamos mudar se o caminho novo for 20 % mais barato. E, se a rota estiver a ser usada, não confiamos só na estimativa: pedimos o fluxo aos dois vizinhos durante 7 s e só trocamos se o novo entregar tantos frames como o atual. É o make-before-break. Se a Origem atual se calar 6 s, trocamos logo."

**10. Ativação (1 min 15 s).** "O cliente pede o fluxo ao vizinho de onde vem a rota, e o pedido sobe até ao servidor pelo caminho inverso, como o join do PIM. Um segundo cliente só se junta aos destinos de quem já recebe. A ativação renova-se a cada 2 s. Quem deixa de precisar envia DEACTIVATE e o ramo é podado logo; se o nó falhar sem avisar, o ramo morre sozinho em 6 s."

*Passagem para C:* "Falta ver se isto funciona: o C mostra as mensagens e os resultados."

### Pessoa C: slides 11 a 17 (~6 min 45 s)

**11. Mensagens (30 s).** "O cabeçalho é texto, fácil de ler nos logs. O remetente vai na mensagem porque um router envia com IPs diferentes consoante a interface."

**12. Cenário 1 (45 s).** "Quatro nós. O servidor tem um só destino, o n3, e é o n3 que replica. O segundo cliente não mudou o tráfego do servidor: 795 e 793 kbit/s. Zero perdas."

**13. Cenários 2 e 3 (30 s).** "Seis nós em triângulo, como no enunciado. Depois os 20 nós, com dois servidores e quatro vídeos ao mesmo tempo."

**14. Atraso, perda e falha (2 min 30 s, avançar passo a passo).**
1. "O fluxo vai pelo n8."
2. "Pomos 50 ms em cada sentido da ligação n3–n8: o RTT passa de 3,9 para 99 ms."
3. "O n5 vê que o caminho pelo n20 ficou mais barato e prova-o: recebe o fluxo pelos dois lados durante 7 s, 58 frames contra 59, e troca. Demorou 11,6 s, mas não perdemos nenhum frame, porque o caminho antigo continuou a entregar durante a prova."
4. "Tirámos o atraso e a rota ficou no n20 nos 100 s seguintes. Os custos são parecidos, e a histerese não deixa trocar."
5. "Agora 10 % de perda em n3–n20. Cada frame vai em 12 fragmentos, por isso a perda de frames é muito maior. Na prova, o n8 entregou 50 frames e o n20 só 29. Trocou em 18,4 s e perdemos 79 frames: a perda reage mais devagar, porque só a medimos com uma mensagem a cada 2 s."
6. "Parámos o n22, fora do caminho: nada se perdeu."
7. "Parámos o n8, que levava o fluxo."
8. "Em 5 s a rota passou para o n20, sem prova, porque a Origem se calou. Perdemos 50 frames, 5 s."

**15. Saídas (30 s).** "Parámos o servidor n12, e a rota dele desapareceu em toda a rede entre 5 e 7 s depois. É o timeout de 6 s, com a verificação a cada 2 s."

**16. Ideias de redes (1 min).** "Quase nada disto é novo: é o vetor de distância do RIP, os números de sequência do DSDV, o caminho no anúncio do BGP, o join e o prune pelo caminho inverso do PIM, o estado soft do IGMP, a média do RTT do TCP, o make-before-break do MPLS e uma histerese parecida com o amortecimento do BGP."

**17. Compromissos (1 min).** "O período de 2 s é um compromisso entre reagir depressa e gerar controlo. A histerese troca otimalidade por estabilidade. A prova torna a troca mais lenta, 12 a 18 s, mas nunca trocamos para um caminho pior. Um frame de 17 070 bytes vai num só datagrama, que o IP parte em 12 fragmentos: se se perder um, perde-se o frame. A seguir, fragmentaríamos na aplicação e mediríamos a perda com mais amostras."

*Passagem para A:* "Para terminar, o A mostra isto ao vivo."

### Pessoa A: slide 18, demonstração (~5 min)

**18. Demonstração.** Ver a secção seguinte. Os slides 19 e 20 são de reserva e quem os mostra é o C, se houver perguntas sobre isso.

## Demonstração ao vivo

Os scripts estão em `tp2-extra/Apresentacao/demo/` (não vão na entrega) e correm **na VM do CORE, num terminal normal** (não dentro de um nó). Lançam o programa em cada nó com `vcmd`, guardam os logs em `/tmp/demo/<nó>.log` e geram o `overlay.conf` certo para cada cenário. Os nós ficam a correr mesmo que o terminal feche; para os parar, usem `parar.sh`.

**Testado na VM a 13/12/2026**, com o código final e os valores abaixo. Os números mudam um pouco de corrida para corrida.

**Antes da aula:**
1. Pôr o código na VM: `cd ~/Desktop/redes && git pull`.
2. Abrir `Topologias/Topologia.xml` no CORE e carregar em **Start**. Em alternativa, no terminal: `/opt/core/venv/bin/core-cli xml -f ~/Desktop/redes/tp2/Topologias/Topologia.xml -s`.
3. `cd ~/Desktop/redes/tp2-extra/Apresentacao` e `./demo/preparar.sh`. Compila e gera o overlay, e não precisa do CORE ligado. Os outros scripts pedem a password do sudo (`core`) na primeira vez.

**Não compilem à mão.** Os scripts compilam sozinhos sempre que o código mudou (por exemplo, depois de um `git pull`). Se for mesmo preciso, compila-se a partir de `src/`, nunca de dentro de `src/Bootstrapper`: `javac -d out Main.java Bootstrapper/*.java Topologia/*.java Video/*.java`. Os scripts correm-se com `./demo/...`, nunca com `sh`.

**Se algo falhar (já nos aconteceu):**

| Sintoma | Causa | Solução |
|---|---|---|
| `package Video does not exist` ao compilar | Compilaram dentro de `src/Bootstrapper` | Não compilar à mão: correr `./demo/preparar.sh` |
| "Não há nenhuma sessão do CORE a correr" | A topologia não está em Start | Abrir no CORE e carregar em Start |
| `HeadlessException`, "No X11 DISPLAY…" a vermelho no cliente | Java *headless* (sem parte gráfica) ou `DISPLAY` vazio | `sudo apt install openjdk-17-jdk`; ou `export DISPLAY=:0`. O `preparar.sh` avisa destes dois casos |
| As janelas do vídeo não abrem, sem erro | Falta a autorização do X | `xhost +local:` |
| `atraso.sh` ou `falha.sh` "não fazem nada" | Mexeram num router que não está no caminho | Ver primeiro o caminho (`caminho.sh n9`), ou usar o `guiado.sh`, que escolhe sozinho |

**Durante a apresentação (recomendado): demo guiada**

```bash
cd ~/Desktop/redes/tp2-extra/Apresentacao
./demo/guiado.sh 1    # replicação no n3: segundo cliente, saída de um cliente
./demo/guiado.sh 4    # atraso: a rota foge (escolhe sozinho a ligação que o vídeo usa)
./demo/guiado.sh 5    # falha de um nó fora e dentro do caminho (continua o 4)
./demo/parar.sh
```

Cada caso diz primeiro o que tem de acontecer, corre os passos, marca cada evento com ✔ ou ✘ e o tempo que demorou e desenha o caminho do vídeo. Avança-se com Enter, e a pessoa A vai explicando enquanto espera. Cada nó abre o seu terminal e os clientes abrem a janela do vídeo. Se sobrar tempo: `./demo/guiado.sh 3` (dois servidores, quatro vídeos) e depois `./demo/guiado.sh 6` (saída de um servidor).

**Plano B (manual), se o `guiado.sh` falhar:**

| Comando | O que mostra | No teste |
|---|---|---|
| `./demo/politica.sh` | A política escolhe 16 nós (slide 4) | 16 nós, 23 ligações |
| `./demo/cenario1.sh` | n1 serve f1, n3 replica, abre a janela do n11 | |
| `./demo/trafego.sh n1 n3` | Com 1 cliente, n1 e n3 enviam o mesmo | 725 e 730 kbit/s |
| `./demo/cliente.sh n17 10.0.0.20/f1` | Segunda janela | |
| `./demo/trafego.sh n1 n3` | O n1 não muda; o n3 envia o dobro, porque é ele que replica | 994 e 1992 kbit/s |
| `./demo/falha.sh n17` | O cliente sai; uns 8 s depois o n3 retira-o dos destinos | |
| `./demo/alternativas.sh` | 20 nós, n1 serve f1, cliente n9 | |
| `./demo/caminho.sh n9` | Caminho do PING, com nomes | n1 → n3 → n20 → n5 → n9 |
| `./demo/atraso.sh n20 n5 on` | 50 ms em cada sentido na ligação entre o router do caminho e o n5 | ping de 100 ms |
| `./demo/caminho.sh n9` | Uns 10 s depois (a prova demora 7 s), o caminho já foge da ligação | passou para o n22 |
| `./demo/falha.sh n22` | Pára o nó que está agora no caminho | |
| `./demo/caminho.sh n9` | Uns 6 s depois, caminho por outro router | passou para o n8 |
| `./demo/parar.sh` | Pára tudo, tira o atraso de qualquer ligação e repõe o overlay completo | |

### ⚠️ Não esquecer: ver o caminho ANTES de pôr atraso ou parar um nó

Entre o n3 e o n5 há três caminhos com custo quase igual (n8, n22 e n20). Cada vez que se corre a demo, o vídeo pode ir por um diferente: no relatório foi pelo n8, no teste da demo de 13/12 foi pelo n20. O atraso e a falha só fazem efeito **no caminho que o vídeo está a usar**. Se não for esse, não acontece nada e a demo parece falhar.

1. `./demo/caminho.sh n9`, que mostra, por exemplo, `n1 → n3 → n20 → n5 → n9`.
2. O router entre o n3 e o n5 (aqui o **n20**) é onde se mexe, na ligação dele ao n5: `./demo/atraso.sh n20 n5 on`. Se mostrar n22, usar `n22 n5`; se mostrar n8, usar `n8 n5`. Do lado do n3 não: o n8 tem outros vizinhos e contorna ele próprio o atraso (pelo n6), sem o n5 trocar.
3. Esperar uns 10 s e voltar a correr `./demo/caminho.sh n9`. O vídeo já foi para outro router (por exemplo o n22). Antes de trocar, o nó faz uma prova de 7 s: se correrem o caminho cedo demais, ainda mostra o antigo.
4. Parar **esse novo** router: `./demo/falha.sh n22`.
5. Esperar uns 6 s e voltar a correr `./demo/caminho.sh n9`. O vídeo passa pelo router que sobra.

Logo a seguir à falha, o `caminho.sh` ainda mostra o caminho antigo, porque mostra o último PING que chegou. Esperar mais uns segundos e repetir.

Pode acontecer (1 vez em 6 ensaios na VM), depois da falha o caminho fica com um salto a mais, por exemplo `n1 → n3 → n8 → n5 → n10 → n9`. A recuperação funcionou na mesma. É a limitação da histerese descrita na Análise crítica do relatório: um salto a mais custa menos de 20 %, por isso a rota não volta ao caminho mais curto. Frase para dizer: "Recuperou, mas por um caminho com mais um salto; a histerese não o corrige, porque a diferença é menor do que 20 %."

Frase para dizer: "Vamos ver por onde vai o vídeo… vai pelo n20. Então vamos pôr atraso precisamente nessa ligação."

**Porque é que se mede o n1 e o n3 ao mesmo tempo?** Os frames do vídeo variam de tamanho: duas medições de 10 s em momentos diferentes podem dar 700 e 980 kbit/s com o mesmo número de clientes. Medidos na mesma janela, a comparação é justa.

**Cada nó abre o seu terminal** (título "nó n3"), arrumados em grelha, onde se vê em direto o que o programa escreve, com cores: vermelho para quedas e expirações, amarelo para provas, ciano para rotas, verde para o vídeo no cliente. O terminal é só um visor do log (`/tmp/demo/<nó>.log`): o nó corre em segundo plano, como sempre, e fechar o terminal não o pára. Parar um nó (`falha.sh`) escreve "[nó n8 parado]" a vermelho no seu terminal; o `parar.sh` fecha-os todos. As janelas do vídeo abrem encostadas à direita e sempre por cima dos terminais.

**Demo guiada:** `./demo/guiado.sh` mostra um menu com os seis casos (cenários 1 a 3, atraso, falha, saída de um servidor). Em cada caso diz o que tem de acontecer, corre os passos, espera por cada evento e marca ✔ ou ✘ com o tempo que demorou e desenha o caminho do vídeo (`n1 ━━▶ n3 ━━▶ n20 ━━▶ n5 ━━▶ n9`). Avança com Enter.

Extras: `./demo/rotas.sh n5` mostra os últimos eventos de rota de um nó (incluindo as linhas `[prova]`), `./demo/ver.sh n3` segue o log em direto, `./demo/cenario2.sh` corre o cenário 2 (n3 envia o dobro do n1) e `./demo/completo.sh` corre o cenário 3 (quatro janelas, f1 a f4).

Se as janelas não abrirem, voltem a correr `xhost +local:` no terminal da VM.

## Perguntas prováveis (teoria)

A letra diz quem responde. Se essa pessoa hesitar, quem souber completa, mas não se interrompem uns aos outros.

**[A] Porque não usaram multicast IP?**
"Precisa de suporte em todos os routers (IGMP no acesso, PIM no núcleo) e quase nunca está ativo entre domínios. O OTT existe precisamente para não depender da rede."

**[B] Qual é a diferença para o RIP?**
"No RIP, cada router anuncia a tabela inteira aos vizinhos e pode haver contagem até ao infinito. Aqui só o servidor origina anúncios, por fluxo, o número de sequência descarta informação velha, e o anúncio leva o caminho, por isso um nó nunca aceita um caminho que passe por ele próprio."

**[B] Como evitam ciclos?**
"O ANNOUNCE leva o caminho desde o servidor. Um nó ignora anúncios onde já aparece, não os reenvia a quem lá está, não escolhe uma Origem cujo caminho passe por um dos seus Destinos e recusa ACTIVATE de quem está entre ele e o servidor. Os dados só se aceitam da Origem. No teste da perda vimos isto a funcionar: o n10 tinha escolhido o n9 como Origem e recusou o pedido do n9."

**[A] O que é um ponto de articulação? E centralidade?**
"Um ponto de articulação é um nó cuja remoção desliga o grafo; aqui, um router sem o qual algum terminal fica isolado. A centralidade de intermediação conta quantos caminhos mais curtos entre terminais passam por um nó."

**[A] Porquê 80 %?**
"Com 50 % não entrava nenhum router além dos críticos, e não havia caminhos alternativos. Com 80 % entram o n8, o n20, o n22, o n19 e o n25, e os pares n3–n5 e n3–n6 passam a ter três caminhos cada. É um parâmetro: mais nós dão mais alternativas e mais controlo."

**[A] 20 nós de overlay em 25 não é demais?**
"É uma limitação assumida, por sugestão do docente. Se um router transparente falhar, quem reencaminha é o IP. Se falhar um nó do overlay, precisamos de outro nó do overlay. Numa rede real, seriam máquinas dedicadas junto a cada router."

**[B] Porquê RTT/2 e não o RTT?**
"É uma estimativa do atraso num sentido, que é o que o vídeo sente. Assume ligações simétricas. Não é só um fator de escala: como somamos 1 por salto e a penalização da perda, usar RTT/2 dá mais peso relativo aos saltos e à perda do que usar o RTT inteiro."

**[B] Porquê a média com 1/8?**
"É o valor do TCP (RFC 6298). Filtra os picos sem demorar muito a seguir uma mudança real."

**[B] Porquê UDP no controlo, se pode perder mensagens?**
"As mensagens repetem-se a cada 2 s, e o timeout de 6 s tolera duas perdas seguidas."

**[C] Porque é que a rota não voltou quando o atraso acabou?**
"Os dois caminhos ficaram com custo parecido, e só mudamos com 20 % de melhoria. É o preço da estabilidade."

**[C] Porque é que a deteção de vizinho caído não muda logo a rota?**
"Hoje só regista o evento. A rota muda quando o vizinho deixa de anunciar durante 6 s. Mas a perda dos ALIVE já sobe o custo antes disso: no teste, o n5 começou a provar outro caminho 2 s depois de pararmos o n8."

**[C] O que acontece quando um frame é maior do que o MTU?**
"O maior frame tem 17 070 bytes e vai num datagrama UDP, que o IP parte em 12 fragmentos de até 1480 bytes de dados. Se a probabilidade de perder um fragmento for p, a de perder o frame é cerca de 12p."

**[B] E se o bootstrapper falhar?**
"Quem já entrou continua, porque os vizinhos já são conhecidos. Só não entram nós novos."

**[C] Porquê a prova? Não basta a métrica?**
"A métrica é uma estimativa: o RTT e a perda são medidos com uma mensagem pequena a cada 2 s, e a perda, em particular, tem muito ruído. A prova mede o que interessa, os frames que chegam por cada caminho, e mede o caminho inteiro, porque o número do frame é o do servidor. Com atraso, a troca não perdeu nenhum frame."

**[C] Porque é que a troca por atraso demorou 11,6 s, e antes 4 s?**
"Antes, trocávamos assim que a estimativa ficava 20 % melhor. Agora, numa rota ativa, há 2 s de espera e 5 s de contagem. É mais lento, mas não troca para um caminho pior e não perde frames, porque o caminho antigo continua a entregar durante a prova."

**[B] Como medem a perda?**
"Com os keepalives. No fim de cada período de 2 s, um vizinho que já estava ligado quando o ALIVE saiu e não devolveu o ECHO conta como perda. A taxa é uma média com peso 1/5, e 100 % de perda soma 100 ao custo. Quem ainda não tinha arrancado não conta."

**[B] E se um servidor reiniciar?**
"O número de sequência dos anúncios começa na hora atual, em segundos, e não em zero. Assim, o servidor reiniciado anuncia sempre com um número maior do que antes, e os vizinhos não descartam esses anúncios como velhos. O cliente vê a numeração dos frames recuar mais de 50, conclui que o servidor reiniciou e volta a mostrar o vídeo. Antes desta correção, ficava parado até a numeração ultrapassar a antiga."

**[C] Porque não usaram o RtpPacket?** (mostrar o slide 19)
"O cabeçalho RTP não leva nem o nome do fluxo nem o nó que enviou, e os nós precisam dos dois para encaminhar. A numeração já está no campo `n`. O que nos falta é a marca temporal, que serviria para medir o jitter."

**[todos] O que foi feito com IA?**
O professor disse que podíamos usar vibecoding e que o foco não é o código. Respondam com a verdade. Todos devem saber explicar as três partes: `ServicoVizinhos`, `LigacoesOverlay` e `Rota`.

## Testes de preparação

Cada pessoa faz o seu teste sem olhar para os slides nem para as soluções. As soluções estão escondidas: clicar em "Solução" para abrir (no VS Code, na pré-visualização do Markdown; no GitHub também funciona). As últimas duas perguntas de cada teste são sobre a parte dos outros, porque o professor pode perguntar a qualquer um.

Critério: uma resposta só conta se tiver o número certo **e** o porquê. Abaixo de 8 em 10, repetir no dia seguinte.

### Teste da pessoa A (slides 1 a 5 e demo)

1. Com um servidor e N clientes em unicast, quantas cópias do vídeo saem do servidor? E com o overlay?
2. Dê duas razões para não se usar multicast IP.
3. Qual é a diferença entre underlay e overlay? O que é uma ligação virtual?
4. O que acontece quando falha um router que **não** corre a aplicação? E um que corre?
5. Defina ponto de articulação. Quais são os da nossa topologia e porque é que são bons sítios para replicar?
6. Como funciona a regra dos 80 %? Quantos nós dá, e porque é que 50 % não servia?
7. Porque é que acabámos com 20 nós e 29 ligações virtuais? Qual é o custo dessa escolha?
8. Na demo, porque é que se mede o tráfego do n1 e do n3 **ao mesmo tempo**? Com 2 clientes, quem envia o dobro e porquê?
9. Na demo, o que se faz **antes** de pôr atraso numa ligação, e porquê?
10. *(parte do B)* Qual é a fórmula do custo de uma ligação?
11. *(parte do C)* Quanto tempo demorou a recuperação quando parámos o n8, e quantos frames se perderam?

<details><summary>Solução A</summary>

1. N cópias em unicast. Com o overlay sai **uma** por ligação: no cenário 1, 795 kbit/s com 1 cliente e 793 com 2.
2. Precisa de IGMP e PIM em todos os routers; quase nenhum operador o ativa entre domínios. Os serviços OTT existem para não depender da rede.
3. Underlay: a rede do CORE com o encaminhamento IP (25 nós: 13 routers, 5 switches, 7 terminais). Overlay: só os nós que correm a aplicação. Uma ligação virtual é um caminho IP inteiro entre dois nós do overlay, que pode ter vários saltos.
4. Se o router não corre a aplicação, é transparente: o IP (OSPF) contorna a falha e o overlay nem dá por isso. Se corre, é o overlay que tem de encontrar outro vizinho por onde receber o fluxo.
5. Um nó cuja remoção desliga o grafo; aqui, um router sem o qual algum terminal fica isolado. São o n3, o n5, o n6 e o n7. Todo o tráfego para esses terminais tem de passar por eles, por isso replicar lá poupa cópias.
6. Terminais + pontos de articulação dão 11 nós. Se forem menos de 80 % dos PCs e routers (16 de 20), entram os routers com maior centralidade de intermediação: n8, n19, n20, n22 e n25. Com 50 % o alvo era 10, os 11 já chegavam e não havia caminhos alternativos.
7. Com 16 nós só n3–n5 e n3–n6 tinham alternativas. Por sugestão do docente, pusemos os routers n18 a n21 a meio das ligações e todos os routers a correr a aplicação (`--extra`). O custo é mais tráfego de controlo, e numa rede real seriam máquinas dedicadas junto aos routers.
8. Os frames variam de tamanho, por isso medições em momentos diferentes não se comparam. O n3 envia o dobro, porque é ele que replica para os dois clientes; o n1 continua igual.
9. Ver o caminho com `./demo/caminho.sh n9`. Entre o n3 e o n5 há três caminhos com custo parecido, e o atraso só faz efeito na ligação que o vídeo está a usar.
10. 1 + RTT/2 + 100 × perda.
11. 5,0 s, 50 frames (5 s de vídeo).
</details>

### Teste da pessoa B (slides 6 a 10)

1. Que transporte usa cada plano (bootstrap, controlo, dados), em que porta, e porquê?
2. Porque é que o TCP seria mau para o vídeo? Dê duas razões além de "é mais lento".
3. O controlo vai em UDP e pode perder-se. Porque é que isso não é um problema? Que números garantem isso?
4. Descreva a entrada de um nó, mensagem a mensagem. Como é que o bootstrapper sabe quem é o nó?
5. Como se mede o RTT sem sincronizar relógios? E a perda?
6. Que valores usamos nas médias móveis do RTT e da perda, e de onde vem o do RTT?
7. Explique o ANNOUNCE: o que leva, quem o reenvia, a quem e quantas vezes.
8. Como é que o caminho no ANNOUNCE evita ciclos? Dê pelo menos três regras.
9. O que é a histerese e quanto vale? Quando é que a troca de Origem é imediata, sem prova?
10. Como é que o ACTIVATE chega ao servidor? O que acontece ao segundo cliente? E como se poda um ramo?
11. O que acontece se um servidor reiniciar?
12. *(parte do A)* Quais são os pontos de articulação da topologia?
13. *(parte do C)* Na prova com atraso, quantos frames entregou cada caminho e quanto tempo demorou a troca?

<details><summary>Solução B</summary>

1. Bootstrap em TCP 5000: é uma troca única que tem de chegar. Controlo e dados em UDP 6000, com um único socket para todos os vizinhos.
2. Um frame retransmitido chega tarde (a 10 fps, um frame vale 100 ms); o TCP bloquearia os frames seguintes à espera do perdido (*head-of-line blocking*); e o controlo de congestão cortaria o débito.
3. É estado soft: tudo se repete a cada 2 s e expira ao fim de 6 s, por isso uma mensagem perdida é corrigida pela seguinte, e toleram-se duas perdas seguidas. O DEACTIVATE é a exceção, mas só acelera a poda.
4. O nó só conhece o IP do bootstrapper. Envia `JOIN` por TCP e recebe `NEIGHBOURS <identidade> <ip1,ip2,...>`. O bootstrapper identifica-o pelo IP de origem da ligação, procurado em todas as interfaces do `overlay.conf`. Se não responder, o nó tenta até 10 vezes. Depois envia `ALIVE` aos vizinhos a cada 2 s.
5. O ALIVE leva a hora do emissor e volta igual no ECHO: o emissor subtrai no seu próprio relógio. A perda: um ALIVE sem ECHO até ao fim da ronda de 2 s conta como perdido (só conta para quem já estava ligado quando a ronda abriu).
6. RTT: 0,875 × antigo + 0,125 × amostra, o valor do TCP (RFC 6298). Perda: peso 1/5 (0,2) para a amostra nova.
7. `ANNOUNCE eu fluxo seq custo caminho`, a cada 2 s, só originado pelo servidor. Cada nó guarda o último anúncio de cada vizinho como candidato e reenvia **só** o da sua Origem, uma vez por `seq`, com o seu custo e o seu IP acrescentado ao caminho, e nunca para a Origem nem para quem já está no caminho.
8. Ignora anúncios que já o contêm; não os reenvia a vizinhos que estão no caminho; não escolhe uma Origem cujo caminho passe por um dos seus Destinos; recusa ACTIVATE de quem está entre si e o servidor; só aceita dados da Origem.
9. Só se tenta mudar se o candidato custar menos de 80 % do atual (20 % de melhoria), para evitar o *flapping*. A troca é imediata quando a rota está inativa (não há tráfego a proteger) ou quando a Origem atual se calou durante 6 s.
10. Segue para a Origem de cada nó, salto a salto (como o *join* do PIM). Cada nó só o propaga na primeira ativação; o segundo cliente só se junta aos Destinos de quem já recebe. Renova-se a cada 2 s. Quem deixa de precisar envia DEACTIVATE e o ramo é podado de baixo para cima; sem renovação durante 6 s, o destino sai na mesma.
11. O `seq` começa na hora atual em segundos, por isso é sempre maior do que antes e os anúncios não são descartados como velhos. O cliente vê a numeração dos frames recuar mais de 50, conclui que o servidor reiniciou e volta a mostrar o vídeo.
12. n3, n5, n6 e n7.
13. 58 frames do candidato contra 59 da Origem atual (passou, com 1 de tolerância); trocou 11,6 s depois do início do atraso, sem perder frames.
</details>

### Teste da pessoa C (slides 11 a 17, reserva 19 e 20)

1. Porque é que cada mensagem leva o campo `eu`, se o IP de origem já está no pacote?
2. Para que serve o `n` no DATA? O que faz o cliente com ele?
3. No cenário 1, que números provam que o overlay funciona? Quem replica?
4. Explique a prova (*make-before-break*): quanto tempo, o que se conta, quando passa, o que acontece se chumbar.
5. Porque é que a troca por atraso demorou 11,6 s e não perdeu frames, mas a troca por perda demorou 18,4 s e perdeu 79?
6. Depois de tirarmos o atraso, a rota não voltou ao n8. Porquê? Isto é um erro?
7. Ao parar o n8, porque é que a troca foi feita sem prova? Quanto demorou e porquê esse valor?
8. Quando o servidor n12 saiu, quanto tempo levou a rota a desaparecer? Porque é que não é exatamente 6 s?
9. Um frame de 17 070 bytes: o que lhe acontece no IP e qual é a consequência? Como se resolvia?
10. Porque não usámos o RtpPacket do código de apoio? O que perdemos com isso?
11. Indique três ideias de protocolos conhecidos que reutilizámos e onde aparecem.
12. *(parte do A)* Porquê 80 % e não 50 %?
13. *(parte do B)* Como é medida a perda de uma ligação?

<details><summary>Solução C</summary>

1. Um router envia com IPs diferentes consoante a interface; o nó tem de ser reconhecido no overlay pela sua identidade (o IP principal), não pelo IP de origem do pacote.
2. É o número do frame, dado pelo servidor. O cliente deteta buracos (frames perdidos), descarta frames atrasados ou repetidos e, se o número recuar mais de 50, assume que o servidor reiniciou. Na prova, como é o mesmo número de ponta a ponta, mede o caminho inteiro.
3. 795 kbit/s à saída do servidor com 1 cliente e 793 com 2; 0 frames perdidos em 1358. O servidor tem um só destino (n3), e é o n3 que replica.
4. Numa rota ativa, quando um candidato é 20 % mais barato, o nó pede-lhe o fluxo sem largar a Origem atual. Ignora 2 s e conta durante 5 s os frames que chegam de cada um. Troca se o candidato entregar pelo menos tantos como a atual (1 de tolerância) e continuar mais barato. Se chumbar, recebe DEACTIVATE e não volta a ser provado durante 30 s.
5. Com atraso, o caminho antigo continuava a entregar (só mais tarde), por isso a prova não perdeu nada; a demora é a medição do RTT mais os 7 s da prova. A perda é estimada com um ALIVE a cada 2 s e uma média de peso 1/5, por isso demora várias rondas a subir o custo; e, como cada frame vai em 12 fragmentos, 10 % de perda de pacotes faz perder muito mais frames enquanto não se troca.
6. Os dois caminhos ficaram com custo parecido, e a histerese só deixa trocar com 20 % de melhoria. Não é um erro: é estabilidade em troca de otimalidade.
7. A Origem calou-se: não há tráfego a proteger, por isso troca-se já. Demorou 5,0 s, que é o tempo até o candidato expirar (6 s depois do último anúncio do n8). Perderam-se 50 frames.
8. Entre 5,0 e 7,0 s. O timeout é 6 s, mas só é verificado a cada 2 s, e o último anúncio pode ter chegado em qualquer ponto do período.
9. Vai num datagrama UDP que o IP parte em 12 fragmentos (MTU 1500, até 1480 bytes de dados cada). Perder um fragmento perde o frame inteiro: com probabilidade p por fragmento, perde-se o frame com cerca de 12p. Resolvia-se fragmentando na aplicação.
10. O cabeçalho RTP não tem o nome do fluxo nem o nó que enviou, e os nós precisam dos dois para encaminhar; teríamos de manter o nosso cabeçalho na mesma. Perdemos a marca temporal, que serviria para medir o *jitter*.
11. Três de: vetor de distância (RIP), números de sequência (DSDV), vetor de caminhos (BGP AS_PATH), *make-before-break* (MPLS RSVP-TE), *join* pelo caminho inverso e *prune* (PIM), estado soft (IGMP), EWMA do RTT (TCP), amortecimento (*route flap damping* do BGP).
12. Com 50 % não entrava nenhum router além dos 11 críticos, e não havia caminhos alternativos.
13. Um ALIVE sem ECHO numa ronda de 2 s conta como perdido; média móvel com peso 1/5; 100 % de perda soma 100 ao custo.
</details>
