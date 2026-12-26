package Bootstrapper;

import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

final class Rota {
    final String fluxo;
    int seq;
    double custo;
    volatile String origem;
    final Map<String, Long> destinos = new ConcurrentHashMap<>();
    volatile boolean ativa = false;
    long ultimoAnuncio = System.currentTimeMillis();

    Rota(String fluxo, int seq, double custo, String origem) {
        this.fluxo = fluxo;
        this.seq = seq;
        this.custo = custo;
        this.origem = origem;
    }

    @Override
    public String toString() {
        return "{Fluxo: " + fluxo + ", Origem: " + (origem == null ? "eu" : origem)
                + ", Custo: " + String.format(Locale.ROOT, "%.1f", custo)
                + ", Destinos: " + destinos.keySet() + ", Estado: " + (ativa ? "ativa" : "inativa") + "}";
    }
}
