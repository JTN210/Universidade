# Pinta as linhas do log de um nó (usado pelos terminais dos nós e pelo ver.sh).
# vermelho: quedas, expirações, saídas   amarelo: provas   ciano: rotas   verde: cliente/vídeo
# azul: vizinhos e entrada   cinzento: rotina (PING reencaminhado, RTT)
/CAIU|expirou|saiu|parado|CHUMBOU|DEACTIVATE|removido|erro|reiniciou|Exception/ { print "\033[1;31m" $0 "\033[0m"; fflush(); next }
/\[prova\]/                                          { print "\033[1;33m" $0 "\033[0m"; fflush(); next }
/ATIVA|novo destino|atualizada|PASSOU|\[rota\] nova/ { print "\033[1;36m" $0 "\033[0m"; fflush(); next }
/\[cliente\]/                                        { print "\033[32m" $0 "\033[0m"; fflush(); next }
/LIGADO|sou |sirvo|bootstrap/                        { print "\033[34m" $0 "\033[0m"; fflush(); next }
/\[ping\]|\[rtt\]|ignorado/                          { print "\033[2m" $0 "\033[0m"; fflush(); next }
                                                     { print; fflush() }
