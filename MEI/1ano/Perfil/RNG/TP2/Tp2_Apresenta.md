# Guião da apresentação: TP2 MPLS-TE

Grupo 2: José Novais, João Neiva, Afonso Quartas. Duração prevista: cerca de 11 minutos.

## Organização

| Orador | Diapositivos | Tempo |
|---|---|---|
| José Novais | 1, 2, 3, 4 | 3:30 |
| João Neiva | 5, 6, 7 | 3:45 |
| Afonso Quartas | 8, 9, 10, 11 | 4:15 |

Na apresentação: setas ou clique para avançar, **N** mostra as notas de cada orador, **F** põe em ecrã inteiro.
A divisão por pessoa é uma proposta: se quiserem trocar, basta trocar os nomes.

## 1. Abertura (José Novais, 0:30)

- Bom dia. Somos o grupo 2: o José, o João e o Afonso.
- Vamos apresentar o TP2: engenharia de tráfego com MPLS-TE num domínio emulado no EVE-NG.
- Eu falo do ambiente e da base de encaminhamento, o João dos LSP e do balanceamento, e o Afonso da diferenciação de tráfego e da resiliência.

## 2. Objetivo e ambiente (José Novais, 1:00)

- O enunciado tem sete pontos; agrupámo-los nestes seis blocos.
- Primeiro montámos a base de encaminhamento: primeiro estática com LDP, depois dinâmica com OSPF e extensões de engenharia de tráfego.
- Sobre essa base criámos dois túneis RSVP-TE com caminho explícito e usámo-los para balanceamento, diferenciação de tráfego e recuperação de falhas.
- Tudo corre no EVE-NG, com 13 routers Cisco IOSv. Para medir usámos ping, IP SLA e, no ponto 5, iPerf3.

## 3. Topologia (José Novais, 1:00)

- Esta é a topologia. A azul estão os quatro LER, que são as fronteiras do domínio MPLS; a cinzento os cinco LSR do núcleo.
- Fora do domínio estão os routers cliente e os hosts. O foco do trabalho é o tráfego do HostA, no Site A, para o HostB, no Site B.
- Os enlaces são /30 do bloco 10.0.0.0/16 e cada LER e LSR tem uma loopback /32, que serve de identificador ao LDP e ao MPLS-TE.
- Os dois caminhos realçados são os LSP de que o João vai falar: o vermelho por cima, com 3 saltos, e o verde por baixo, com 4.

## 4. Estático → OSPF-TE (José Novais, 1:00)

- Começámos com rotas estáticas pelo caminho com menos saltos e LDP para distribuir as etiquetas.
- Funciona, mas tem uma limitação: sem IGP, o penúltimo salto não aplica PHP para o LERW.
- Depois passámos para OSPF na área 0 com as extensões de engenharia de tráfego: cada router anuncia a banda reservável de cada enlace, e é isso que permite ao LERE calcular e sinalizar túneis com RSVP.
- Passo a palavra ao João.

## 5. LSP explícitos (João Neiva, 1:15)

- No ponto 3 criámos dois túneis RSVP-TE no LERE, ambos com destino ao LERW.
- O Tunnel0 segue por cima, LSR1 e LSR6, em 3 saltos. O Tunnel1 segue por baixo, LSR3, LSR8 e LSR4, em 4 saltos. Os dois não partilham nenhum enlace nem nenhum LSR.
- Os caminhos são explícitos e estritos: indicamos cada próximo salto, como se vê no exemplo do LSP2. Cada túnel reserva 10 Mbit/s.
- Confirmámos o caminho com o record-route e com traceroute MPLS. Tivemos um problema: o LSR8 enviava uma etiqueta que o LSR4 não esperava; resolvemos voltando a sinalizar o túnel.

## 6. Balanceamento (João Neiva, 1:30)

- No ponto 4 pusemos os dois túneis a partilhar o tráfego para o Site B.
- Com os dois túneis anunciados com o mesmo peso temos 50/50; com load-share 3 e 2 temos 60/40.
- O CEF não divide pacotes um a um: atribui cada fluxo a um túnel, através de um hash dos endereços. Por isso, com 16 fluxos tivemos 44/56 no 50/50 e, por coincidência dos hashes, 50/50 no 60/40.
- Com 64 fluxos, o 60/40 deu 59,3/40,7, o que mostra que os pesos estão bem aplicados e que o desvio diminui com mais fluxos.
- Uma nota prática: o load-share só teve efeito depois de limpar a rota no LERE.

## 7. Verificação (João Neiva, 1:00)

- No ponto 6 verificámos o percurso salto a salto. Aqui está o traceroute pelo LSP2: vê-se a etiqueta a mudar em cada LSR e, no LSR4, o PHP, ou seja, o LERW já recebe o pacote sem etiqueta.
- Confirmámos também nas tabelas de comutação: o LSR8 só aparece no LSP2.
- Nas métricas, nenhum dos caminhos perdeu pacotes. O LSP2 tem mais 1 ms de RTT médio, coerente com o salto extra, embora no limite da resolução.
- Os máximos de jitter perto de 1000 ms são um artefacto do relógio dos routers emulados. Passo ao Afonso.

## 8. DiffServ-TE (Afonso Quartas, 1:30)

- No ponto 5 diferenciámos duas classes. Os dados, TCP na porta 5201, são marcados AF21 e vão pelo Tunnel0. O tempo real, UDP na porta 5202, é marcado EF e vai pelo Tunnel1.
- O Tunnel1 reserva a sua banda num sub-pool próprio, a implementação da Cisco do DiffServ-TE.
- Este ponto foi feito numa segunda instância da topologia, com hosts Alpine, porque os nossos hosts não tinham internet para instalar o iPerf3. A lógica e os endereços IP são os mesmos.
- Com cada classe isolada não houve perdas. Com as duas ao mesmo tempo, o UDP perdeu cerca de 22 a 23 por cento, com ou sem PBR.
- A conclusão é que o congestionamento está no troço que os dois túneis partilham, e aí separar caminhos não ajuda. Para proteger o EF seria preciso uma fila prioritária, LLQ, nesses pontos.

## 9. Resiliência (Afonso Quartas, 1:30)

- No ponto 7 simulámos a falha do enlace LSR1–LSR6 com tráfego contínuo, a 10 ms por pacote.
- Sem proteção local, o LERE é notificado e sinaliza o túnel pelo caminho de backup. Perdemos 20 pacotes, cerca de 200 ms.
- Quando o enlace volta, o túnel não regressa sozinho: só na reotimização periódica, ou à mão. Quando forçámos, não houve perdas, porque o IOS faz make-before-break.
- Com Fast Reroute, o LSR1 tem um túnel de desvio pelo LSR8 e troca o tráfego localmente. No sentido protegido, zero perdas.
- Mas a volta não usa o túnel; segue pelo OSPF, e um dos fluxos perdeu 6 a 7 segundos até o OSPF reconvergir. Para proteger os dois sentidos seriam precisos túneis também do LERW para o LERE.

## 10. Conclusões (Afonso Quartas, 1:00)

- Para fechar: conseguimos caminhos explícitos e disjuntos, balanceamento com pesos verificado e recuperação sem perdas com FRR no sentido protegido.
- Três lições: o balanceamento é por fluxo e só se aproxima dos pesos com muitos fluxos; a engenharia de tráfego e o DiffServ completam-se e um não substitui o outro; e túneis unidirecionais deixam a volta sem proteção.
- As principais dificuldades foram práticas: interfaces em shutdown depois de reiniciar o EVE-NG, a etiqueta inconsistente no LSP2 e a falta de internet nos hosts.
- Como trabalho futuro: túneis no sentido inverso com FRR, fila prioritária para EF e convergência mais rápida do OSPF.

## 11. Perguntas (Afonso Quartas, 0:15)

- Obrigado. Estamos disponíveis para perguntas.

## Perguntas prováveis

**Porque é que o 60/40 deu 50/50 com 16 fluxos?**

O CEF atribui fluxos inteiros a cada túnel por hash dos endereços. Com 16 fluxos cada fluxo vale 6,25 % e calharam 8 em cada lado. Com 64 fluxos deu 59,3/40,7.

**Porque não balanceamento por pacote?**

Daria a proporção exata, mas reordena pacotes do mesmo fluxo e prejudica o TCP.

**Porque é que o ponto 5 foi feito noutra instância?**

Os hosts Tiny Core da nossa instância não tinham acesso à internet para instalar o iPerf3. A segunda instância tem a mesma topologia lógica e os mesmos IP; só muda a numeração das interfaces (Gi0/0 em vez de Gi0/3 no LERE).

**Se a separação de caminhos não reduziu as perdas, para que serve?**

Protege quando o congestionamento está nos troços separados. No ensaio o estrangulamento estava no troço comum e no plano de dados em software dos IOSv; aí só ajuda uma fila prioritária (LLQ) para EF.

**Porque é que o túnel não regressou sozinho ao caminho primário?**

O RSVP-TE só reotimiza periodicamente (3600 s) ou por comando, para evitar oscilações se o enlace for instável. Também se pode ativar reoptimize events link-up.

**De onde vêm as perdas no sentido de volta com FRR?**

Os túneis são unidirecionais: a volta segue pelo OSPF com LDP, que não tem FRR. Há dois caminhos de custo igual e o fluxo que usava o enlace falhado ficou sem caminho até o OSPF reconvergir.

**Porque é que o jitter máximo é ~1000 ms?**

São amostras isoladas com saltos de um segundo nos carimbos temporais do relógio dos IOSv. Nenhum RTT passou de 13 ms e não houve perdas.
