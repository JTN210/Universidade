Roadmap: Trabalho Prático 2 (ESR) - Serviço OTT

Fase 1: Planeamento e Preparação (Etapa 0)

Linguagem: Escolher a linguagem de programação de forma consensual entre todos os elementos do grupo.

Topologia Base: Preparar uma topologia de testes no emulador CORE, utilizando os cenários sugeridos no guião como base.

Protocolo de Transporte: Definir qual o protocolo de transporte que será utilizado no overlay, escolhendo entre TCP ou UDP.

Protótipo Base: Implementar um cliente e servidor simples, baseado em exemplos, para o protocolo de suporte escolhido.

Fase 2: Construção da Rede Overlay (Etapa 1)

Aplicação OTT: Desenvolver uma aplicação (ex: ott) que funcione simultaneamente como cliente e servidor, atendendo numa porta predefinida em modo full-duplex.

Execução Manual: Garantir que cada nó da rede overlay seja um programa executado manualmente numa máquina da rede IP de suporte (underlay).

Teste de Comunicação: Testar a comunicação com o envio e receção de uma mensagem simples de "HELLO".

Estratégia de Construção: Definir a estratégia de construção do overlay. Pode-se optar por uma abordagem manual (passando os vizinhos por linha de comando) ou baseada num nó controlador (bootstrapper).

Gestão de Conexões: Implementar o estabelecimento e a manutenção das conexões de transporte com um número predefinido (X) de nós vizinhos.

Dinamismo: Garantir que os nós da rede overlay possam ser criados e destruídos dinamicamente.

Fase 3: Encaminhamento e Gestão de Rotas (Etapas 2 e 3)

Métricas: Definir a métrica para a escolha da melhor rota (ex: número de saltos, tempo de atraso ou largura de banda).

Tabela de Rotas: Desenvolver o mecanismo para que os nós construam e mantenham uma tabela de rotas com a estrutura: Fluxo, Custo, Origem, Destinos e Estado.

Descoberta de Rotas: Implementar o preenchimento das tabelas de rotas, que pode ser feito por iniciativa do servidor (inundações periódicas) ou por iniciativa dos clientes (inundando a rede com pedidos).

Ativação de Rotas: Garantir que as rotas permaneçam num estado inativo até o cliente enviar uma mensagem de ativação pelo percurso inverso.

Inundação Controlada: Assegurar que cada mensagem é reencaminhada evitando repetições em ciclo (loops) e atualizando a métrica em cada salto.

Testes de Rota: Criar uma mensagem de teste (ex: "PING") gerada pelo servidor para testar os melhores caminhos, gerando registos de "log" para debug em cada nó.

Fase 4: Implementação do Streaming de Multimédia (Etapa 4)

Múltiplos Fluxos: Assegurar a presença de pelo menos dois servidores na rede, cada um a disponibilizar no mínimo dois fluxos de vídeo distintos.

Base de Código: Utilizar ou adaptar o código base do livro de Kurose (disponível em Python e Java) para a transmissão do vídeo.

Lógica do Servidor: Programar o servidor para ler o vídeo de um ficheiro (ex: movie.Mjpeg) e enviar os dados em pacotes numerados para a rede overlay.

Lógica do Cliente: Programar o cliente para receber os pacotes através da rede overlay, processar o número de sequência e reproduzir o vídeo numa janela.

Reencaminhamento no Overlay: Garantir que os nós intermédios da rede overlay reenviam todos os dados de vídeo estritamente de acordo com a tabela de rotas.

Fase 5: Integração, Testes Finais e Relatório

Validação de Cenários: Testar todos os cenários exigidos (Cenário 1, 2 e 3), assegurando que a topologia suporta rotas alternativas e múltiplos clientes em simultâneo.

Monitorização Dinâmica: Verificar se a rede lida bem com alterações, atualizando rotas dinamicamente face à entrada/saída de nós.

Escrita do Relatório: Redigir o relatório final em formato de artigo (máximo de 12 páginas, formato LNCS recomendado) contemplando: Introdução, Arquitetura, Especificação dos protocolos, Implementação, Testes/resultados e Conclusões.

Submissão: Agrupar o trabalho e submeter no Blackboard ("Grupos" -> "troca de ficheiros") com a nomenclatura: ESR-TP2-PLx-Gy-Rel.pdf (relatório) e ESR-TP2-PLx-Gy-Codigo.zip/rar (código fonte).
