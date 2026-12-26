package Bootstrapper;

import Video.Ecra;
import Video.VideoStream;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

final class LigacoesOverlay implements Lifecycle {
    static final int PORTA = 6000;
    static final long PERIODO_MS = 2000;
    static final long TIMEOUT_MS = 6000;
    static final long FRAME_MS = 100;
    static final int REINICIO_FRAMES = 50;

    static final double K_PERDA = 100.0;
    static final double ALFA_PERDA = 0.2;
    static final double HISTERESE = 0.8;
    static final long TRIAL_GRACE_MS = 2000; // tempo para o caminho novo começnta)ar a entregar (não co
    static final long TRIAL_JANELA_MS = 5000; // janela de contagem (~50 frames a 10 fps)
    static final int TOLERANCIA_FRAMES = 1; // o candidato pode entregar 1 frame a menos (jitter na fronteira da janela)
    static final long PROIBIDO_MS = 30000;

    static final class Candidato {
        volatile int seq = 0;
        volatile double custoAnunciado = 0;
        volatile long ultimoAnuncio = 0;
        volatile String caminho = "";
        volatile Set<String> caminhoSet = Set.of();
    }

    static final class Prova {
        final String candidato;
        final long inicio = System.currentTimeMillis();
        final AtomicInteger daAtual = new AtomicInteger();
        final AtomicInteger doCandidato = new AtomicInteger();

        Prova(String candidato) {
            this.candidato = candidato;
        }
    }

    private final String eu;
    private final List<String> vizinhos;
    private final List<String> streams;
    private final Map<String, Rota> rotas = new ConcurrentHashMap<>();
    private final Map<String, Long> ultimoContacto = new ConcurrentHashMap<>();
    private int seq = (int) (System.currentTimeMillis() / 1000);
    private final List<String> quero;
    private final Map<String, VideoStream> videos = new ConcurrentHashMap<>();
    private final Map<String, Integer> nFrame = new ConcurrentHashMap<>();
    private final Map<String, Ecra> ecras = new ConcurrentHashMap<>();
    private final Map<String, Integer> ultimoN = new ConcurrentHashMap<>();
    private final Map<String, Integer> perdidos = new ConcurrentHashMap<>();
    private final Map<String, Double> rtt = new ConcurrentHashMap<>();

    private final Map<String, Double> perda = new ConcurrentHashMap<>();
    private final Set<String> echoRecebido = ConcurrentHashMap.newKeySet();
    private Set<String> esperados = Set.of();

    private final Map<String, Map<String, Candidato>> candidatos = new ConcurrentHashMap<>();
    private final Map<String, Integer> ultimoReenviado = new ConcurrentHashMap<>();
    private final Map<String, Prova> provas = new ConcurrentHashMap<>();
    private final Map<String, Long> proibidos = new ConcurrentHashMap<>();

    private final Set<String> semVideo = ConcurrentHashMap.newKeySet();

    private final ScheduledExecutorService timer = Executors.newSingleThreadScheduledExecutor(r -> {
        Thread t = new Thread(r, "overlay-timer");
        t.setDaemon(true);
        return t;
    });
    private DatagramSocket socket;

    LigacoesOverlay(String eu, List<String> vizinhos, List<String> streams, List<String> quero) {
        this.eu = eu;
        this.vizinhos = vizinhos;
        this.streams = streams;
        this.quero = quero;
        for (String s : streams) {
            String fluxo = eu + "/" + s;
            rotas.put(fluxo, new Rota(fluxo, 0, 0, null));
            System.out.println("[rota] minha " + rotas.get(fluxo));
        }
    }

    public void start() throws Exception {
        socket = new DatagramSocket(PORTA);

        Thread t = new Thread(this::receber, "overlay-rx");
        t.setDaemon(true);
        t.start();

        timer.scheduleAtFixedRate(this::tick, 0, PERIODO_MS, TimeUnit.MILLISECONDS);
        timer.scheduleAtFixedRate(this::enviarFrames, 0, FRAME_MS, TimeUnit.MILLISECONDS);
    }

    private synchronized void tick() {
        long agora = System.currentTimeMillis();

        for (String v : esperados) {
            double amostra = echoRecebido.contains(v) ? 0.0 : 1.0;
            perda.merge(v, ALFA_PERDA * amostra,
                    (antigo, novo) -> (1 - ALFA_PERDA) * antigo + novo);
        }
        echoRecebido.clear();

        esperados = Set.copyOf(ultimoContacto.keySet());
        enviarATodos(null, "ALIVE " + eu + " " + System.nanoTime());

        for (var e : ultimoContacto.entrySet()) {
            if (agora - e.getValue() > TIMEOUT_MS && ultimoContacto.remove(e.getKey(), e.getValue()))
                System.out.println("[overlay] vizinho " + e.getKey() + " CAIU");
        }

        for (String fluxo : candidatos.keySet())
            reavaliar(fluxo);

        seq++;
        for (String s : streams)
            enviarATodos(null, "ANNOUNCE " + eu + " " + eu + "/" + s + " " + seq + " 0 " + eu);

        for (Rota rota : rotas.values()) {
            rota.destinos.entrySet().removeIf(d -> {
                boolean calado = agora - d.getValue() > TIMEOUT_MS;
                if (calado)
                    System.out.println("[rota] " + rota.fluxo + ": destino " + d.getKey() + " saiu");
                return calado;
            });

            boolean precisa = quero.contains(rota.fluxo) || !rota.destinos.isEmpty();
            if (precisa && !rota.ativa) {
                rota.ativa = true;
                System.out.println("[rota] ATIVA " + rota);
            } else if (!precisa && rota.ativa) {
                podar(rota);
            }

            if (precisa && rota.origem != null) {
                try {
                    enviar(rota.origem, "ACTIVATE " + eu + " " + rota.fluxo);
                } catch (Exception ex) {
                }
            }
        }

        for (var e : provas.entrySet()) {
            try {
                enviar(e.getValue().candidato, "ACTIVATE " + eu + " " + e.getKey());
            } catch (Exception ex) {
            }
        }

        for (String s : streams) {
            Rota rota = rotas.get(eu + "/" + s);
            if (rota == null || !rota.ativa)
                continue;
            for (String d : rota.destinos.keySet()) {
                try {
                    enviar(d, "PING " + eu + " " + rota.fluxo + " " + seq + " " + eu);
                } catch (Exception ex) {
                }
            }
        }

        if (seq % 5 == 0 && !rtt.isEmpty()) {
            StringBuilder sb = new StringBuilder("[rtt]");
            rtt.forEach((v, ms) -> sb.append(String.format(java.util.Locale.ROOT, " %s=%.2fms/perda=%.1f%%",
                    v, ms, 100 * perda.getOrDefault(v, 0.0))));
            System.out.println(sb);
        }

        if (seq % 5 == 0)
            for (String f : quero)
                if (ultimoN.containsKey(f))
                    System.out.println("[cliente] " + f + ": frame #" + ultimoN.get(f)
                            + ", perdidos " + perdidos.getOrDefault(f, 0));
    }

    void enviarATodos(String exceto, String msg) {
        for (String ip : vizinhos) {
            if (ip.equals(exceto))
                continue;
            try {
                enviar(ip, msg);
            } catch (Exception e) {
            }
        }
    }

    void enviar(String ip, String msg) throws Exception {
        byte[] d = msg.getBytes(StandardCharsets.UTF_8);
        socket.send(new DatagramPacket(d, d.length, new InetSocketAddress(ip, PORTA)));
    }

    void enviar(String ip, String cab, byte[] payload) throws Exception {
        byte[] c = (cab + "\n").getBytes(StandardCharsets.UTF_8);
        byte[] d = new byte[c.length + payload.length];
        System.arraycopy(c, 0, d, 0, c.length);
        System.arraycopy(payload, 0, d, c.length, payload.length);
        socket.send(new DatagramPacket(d, d.length, new InetSocketAddress(ip, PORTA)));
    }

    private void enviarFrames() {
        for (String s : streams) {
            String fluxo = eu + "/" + s;
            Rota rota = rotas.get(fluxo);
            if (rota == null || !rota.ativa)
                continue;

            byte[] frame = proximoFrame(fluxo);
            if (frame == null)
                continue;
            int n = nFrame.merge(fluxo, 1, Integer::sum);

            for (String d : rota.destinos.keySet()) {
                try {
                    enviar(d, "DATA " + eu + " " + fluxo + " " + n, frame);
                } catch (Exception e) {
                }
            }
        }
    }

    private byte[] proximoFrame(String fluxo) {
        try {
            VideoStream v = videos.get(fluxo);
            if (v == null) {
                String nome = fluxo.substring(fluxo.indexOf('/') + 1);
                v = new VideoStream(nome + ".Mjpeg");
                videos.put(fluxo, v);
            }
            byte[] buf = new byte[65000];
            int len;
            try {
                len = v.getnextframe(buf);
            } catch (Exception fim) {
                len = -1;
            }
            if (len <= 0) {
                videos.remove(fluxo);
                return null;
            }
            return java.util.Arrays.copyOf(buf, len);
        } catch (Exception e) {
            if (semVideo.add(fluxo))
                System.out.println("[video] " + fluxo + ": " + e.getMessage());
            return null;
        }
    }

    private void receber() {
        byte[] buf = new byte[65535];
        DatagramPacket p = new DatagramPacket(buf, buf.length);
        try {
            while (true) {
                p.setLength(buf.length);
                socket.receive(p);

                int fim = -1;
                for (int i = 0; i < p.getLength(); i++) {
                    if (p.getData()[i] == '\n') {
                        fim = i;
                        break;
                    }
                }

                int tamCab = (fim < 0) ? p.getLength() : fim;
                String msg = new String(p.getData(), 0, tamCab, StandardCharsets.UTF_8);
                byte[] payload = (fim < 0) ? null : java.util.Arrays.copyOfRange(p.getData(), fim + 1, p.getLength());
                String[] partes = msg.split(" ");

                if (partes.length < 2) {
                    System.out.println("[overlay] mensagem mal formada: '" + msg + "'");
                    continue;
                }
                String tipo = partes[0];
                String de = partes[1];

                if (!vizinhos.contains(de)) {
                    System.out.println("[overlay] ignorado: " + de + " não é meu vizinho");
                    continue;
                }
                if (ultimoContacto.put(de, System.currentTimeMillis()) == null) {
                    perda.remove(de);
                    System.out.println("[overlay] vizinho " + de + " LIGADO");
                }

                try {
                    switch (tipo) {
                        case "ALIVE" -> {
                            if (partes.length >= 3)
                                try {
                                    enviar(de, "ECHO " + eu + " " + partes[2]);
                                } catch (Exception e) {
                                }
                        }
                        case "ECHO" -> processarEcho(de, partes);
                        case "ANNOUNCE" -> processarAnnounce(de, partes);
                        case "ACTIVATE" -> processarActivate(de, partes);
                        case "DEACTIVATE" -> processarDeactivate(de, partes);
                        case "PING" -> processarPing(de, partes);
                        case "DATA" -> processarData(de, partes, payload);
                        default -> System.out.println("[overlay] tipo desconhecido: " + msg);
                    }
                } catch (RuntimeException | java.awt.AWTError e) {
                    System.out.println("[overlay] erro a processar '" + msg + "': " + e);
                }
            }
        } catch (Exception e) {
            if (!socket.isClosed())
                System.err.println("[overlay] " + e);
        }
    }

    private void processarEcho(String de, String[] p) {
        if (p.length < 3)
            return;
        echoRecebido.add(de);
        double amostra = (System.nanoTime() - Long.parseLong(p[2])) / 1_000_000.0;
        rtt.merge(de, amostra, (antigo, novo) -> 0.875 * antigo + 0.125 * novo);
    }

    private double custoLigacao(String v) {
        return 1 + rtt.getOrDefault(v, 0.0) / 2 + K_PERDA * perda.getOrDefault(v, 0.0);
    }

    private void processarAnnounce(String de, String[] p) {
        if (p.length < 6) {
            System.out.println("[rota] ANNOUNCE mal formado");
            return;
        }
        String fluxo = p[2];
        if (fluxo.startsWith(eu + "/"))
            return;
        int seqMsg = Integer.parseInt(p[3]);
        double custoAnunciado = Double.parseDouble(p[4]);
        String caminho = p[5];
        Set<String> caminhoSet = new HashSet<>(Arrays.asList(caminho.split(">")));

        // o anúncio já passou por mim: é um ciclo. Ignorar.
        if (caminhoSet.contains(eu)) {
            System.out.println("[rota] ANNOUNCE de " + de + " ignorado (ciclo): " + caminho);
            return;
        }

        Candidato c = candidatos.computeIfAbsent(fluxo, f -> new ConcurrentHashMap<>())
                .computeIfAbsent(de, v -> new Candidato());
        if (seqMsg < c.seq)
            return;
        c.seq = seqMsg;
        c.custoAnunciado = custoAnunciado;
        c.ultimoAnuncio = System.currentTimeMillis();
        c.caminho = caminho;
        c.caminhoSet = caminhoSet;

        reavaliar(fluxo);

        Rota r = rotas.get(fluxo);
        if (r != null && de.equals(r.origem) && seqMsg > ultimoReenviado.getOrDefault(fluxo, -1)) {
            ultimoReenviado.put(fluxo, seqMsg);
            reenviar(r, seqMsg, caminho, caminhoSet);
        }
    }

    private void reenviar(Rota r, int seqMsg, String caminho, Set<String> caminhoSet) {
        String msg = "ANNOUNCE " + eu + " " + r.fluxo + " " + seqMsg + " "
                + String.format(java.util.Locale.ROOT, "%.2f", r.custo) + " " + caminho + ">" + eu;
        for (String v : vizinhos) {
            if (v.equals(r.origem) || caminhoSet.contains(v))
                continue;
            try {
                enviar(v, msg);
            } catch (Exception e) {
            }
        }
    }

    // um candidato só pode ser Origem se: o seu caminho não me contém, não passa
    // por nenhum dos meus
    // destinos (descendentes), e não foi chumbado numa prova recente (a Origem
    // atual nunca é proibida).
    private boolean elegivel(String fluxo, String v, Candidato c, Rota r, long agora) {
        if (c.caminhoSet.contains(eu))
            return false;
        if (r != null) {
            for (String d : r.destinos.keySet())
                if (c.caminhoSet.contains(d))
                    return false;
            if (v.equals(r.origem))
                return true;
        }
        Long ate = proibidos.get(fluxo + "|" + v);
        return ate == null || agora > ate;
    }

    private synchronized void reavaliar(String fluxo) {
        Map<String, Candidato> cands = candidatos.get(fluxo);
        if (cands == null)
            return;
        long agora = System.currentTimeMillis();

        cands.values().removeIf(cd -> agora - cd.ultimoAnuncio > TIMEOUT_MS);

        Rota r = rotas.get(fluxo);
        if (r != null && r.origem == null)
            return;

        String melhor = null;
        double custoMelhor = Double.MAX_VALUE;
        for (var e : cands.entrySet()) {
            if (!elegivel(fluxo, e.getKey(), e.getValue(), r, agora))
                continue;
            double custo = e.getValue().custoAnunciado + custoLigacao(e.getKey());
            if (custo < custoMelhor) {
                custoMelhor = custo;
                melhor = e.getKey();
            }
        }

        if (melhor == null) {
            cancelarProva(fluxo);
            if (r != null && rotas.remove(fluxo, r)) {
                System.out.println("[rota] expirou " + fluxo);
                if (r.ativa)
                    desativar(r.origem, fluxo);
            }
            return;
        }

        Candidato nova = cands.get(melhor);

        if (r == null) {
            r = new Rota(fluxo, nova.seq, custoMelhor, melhor);
            rotas.put(fluxo, r);
            System.out.println("[rota] nova " + r + " caminho=" + nova.caminho);
            return;
        }

        Candidato atual = cands.get(r.origem);
        if (atual == null || !elegivel(fluxo, r.origem, atual, r, agora)) {
            trocarOrigem(r, melhor, nova, custoMelhor, "origem calou-se/invalida");
            return;
        }

        double custoAtual = atual.custoAnunciado + custoLigacao(r.origem);
        r.custo = custoAtual;
        r.seq = atual.seq;
        r.ultimoAnuncio = atual.ultimoAnuncio;

        Prova pv = provas.get(fluxo);
        if (pv != null) {
            decidirProva(r, fluxo, pv, cands, custoAtual, agora);
            return;
        }

        if (!melhor.equals(r.origem) && custoMelhor < custoAtual * HISTERESE) {
            if (r.ativa) {
                provas.put(fluxo, new Prova(melhor));
                System.out.println("[prova] " + fluxo + ": a testar " + melhor + " (custo " + fmt(custoMelhor)
                        + " vs " + fmt(custoAtual) + " via " + r.origem + ")");
                try {
                    enviar(melhor, "ACTIVATE " + eu + " " + fluxo);
                } catch (Exception e) {
                }
            } else {
                trocarOrigem(r, melhor, nova, custoMelhor, "melhor caminho (rota inativa)");
            }
        }
    }

    private void decidirProva(Rota r, String fluxo, Prova pv, Map<String, Candidato> cands,
            double custoAtual, long agora) {
        Candidato c = cands.get(pv.candidato);
        if (c == null || !elegivel(fluxo, pv.candidato, c, r, agora)) {
            System.out.println("[prova] " + fluxo + ": " + pv.candidato + " desapareceu, prova cancelada");
            cancelarProva(fluxo);
            return;
        }
        if (agora - pv.inicio < TRIAL_GRACE_MS + TRIAL_JANELA_MS)
            return;

        provas.remove(fluxo);
        double custoCand = c.custoAnunciado + custoLigacao(pv.candidato);
        int a = pv.daAtual.get(), t = pv.doCandidato.get();

        if (t > 0 && t + TOLERANCIA_FRAMES >= a && custoCand < custoAtual) {
            System.out.println("[prova] " + fluxo + ": " + pv.candidato + " PASSOU (candidato=" + t
                    + " frames, atual=" + a + ")");
            trocarOrigem(r, pv.candidato, c, custoCand, "prova passou");
        } else {
            System.out.println("[prova] " + fluxo + ": " + pv.candidato + " CHUMBOU (candidato=" + t
                    + " frames, atual=" + a + ")");
            desativar(pv.candidato, fluxo);
            proibidos.put(fluxo + "|" + pv.candidato, agora + PROIBIDO_MS);
        }
    }

    private void cancelarProva(String fluxo) {
        Prova pv = provas.remove(fluxo);
        if (pv != null)
            desativar(pv.candidato, fluxo);
    }

    private void trocarOrigem(Rota r, String nova, Candidato c, double custo, String motivo) {
        String antiga = r.origem;
        Prova pv = provas.remove(r.fluxo);
        if (pv != null && !pv.candidato.equals(nova))
            desativar(pv.candidato, r.fluxo);

        r.origem = nova;
        r.seq = c.seq;
        r.custo = custo;
        r.ultimoAnuncio = c.ultimoAnuncio;
        System.out.println("[rota] atualizada (" + motivo + ") " + r + " caminho=" + c.caminho);

        // anunciar já o caminho novo (como o triggered update do RIP): sem isto, quem
        // está abaixo
        // pode ficar 6 s sem anúncios meus enquanto eu troco, e dar a rota como
        // expirada
        ultimoReenviado.merge(r.fluxo, c.seq, Math::max);
        reenviar(r, c.seq, c.caminho, c.caminhoSet);

        r.destinos.keySet().removeIf(d -> {
            boolean noCaminho = c.caminhoSet.contains(d);
            if (noCaminho)
                System.out.println("[rota] " + r.fluxo + ": destino " + d + " removido (está no meu caminho)");
            return noCaminho;
        });

        if (r.ativa) {
            try {
                enviar(nova, "ACTIVATE " + eu + " " + r.fluxo);
            } catch (Exception e) {
            }
            if (antiga != null && !antiga.equals(nova))
                desativar(antiga, r.fluxo);
        }
    }

    private void desativar(String vizinho, String fluxo) {
        if (vizinho == null)
            return;
        try {
            enviar(vizinho, "DEACTIVATE " + eu + " " + fluxo);
        } catch (Exception e) {
        }
        System.out.println("[rota] DEACTIVATE " + fluxo + " -> " + vizinho);
    }

    private void podar(Rota r) {
        r.ativa = false;
        System.out.println("[rota] inativa (poda) " + r);
        cancelarProva(r.fluxo);
        if (r.origem != null)
            desativar(r.origem, r.fluxo);
    }

    private Set<String> caminhoDa(String fluxo, Rota r) {
        if (r.origem == null)
            return Set.of();
        Map<String, Candidato> cands = candidatos.get(fluxo);
        Candidato c = (cands == null) ? null : cands.get(r.origem);
        return (c == null) ? Set.of(r.origem) : c.caminhoSet;
    }

    private synchronized void processarActivate(String de, String[] p) {
        if (p.length < 3) {
            System.out.println("[rota] ACTIVATE mal formado");
            return;
        }
        String fluxo = p[2];
        Rota r = rotas.get(fluxo);
        if (r == null) {
            System.out.println("[rota] ACTIVATE de " + de + " para " + fluxo + ", mas não tenho rota");
            return;
        }

        // nunca enviar o fluxo a um nó que já está no meu caminho até ao servidor
        if (caminhoDa(fluxo, r).contains(de)) {
            System.out.println("[rota] ACTIVATE de " + de + " ignorado: está no meu caminho (ciclo)");
            return;
        }

        if (r.destinos.put(de, System.currentTimeMillis()) == null)
            System.out.println("[rota] " + fluxo + ": novo destino " + de);

        if (!r.ativa) {
            r.ativa = true;
            System.out.println("[rota] ATIVA " + r);
            if (r.origem != null)
                try {
                    enviar(r.origem, "ACTIVATE " + eu + " " + fluxo);
                } catch (Exception e) {
                }
        }
    }

    private synchronized void processarDeactivate(String de, String[] p) {
        if (p.length < 3) {
            System.out.println("[rota] DEACTIVATE mal formado");
            return;
        }
        String fluxo = p[2];
        Rota r = rotas.get(fluxo);
        if (r == null)
            return;

        if (r.destinos.remove(de) != null)
            System.out.println("[rota] " + fluxo + ": destino " + de + " saiu (DEACTIVATE)");

        boolean precisa = quero.contains(fluxo) || !r.destinos.isEmpty();
        if (!precisa && r.ativa)
            podar(r);
    }

    private void processarPing(String de, String[] p) {
        if (p.length < 5) {
            System.out.println("[ping] mal formado");
            return;
        }
        String fluxo = p[2], n = p[3], caminho = p[4] + ">" + eu;

        Rota r = rotas.get(fluxo);
        if (r == null || !de.equals(r.origem)) {
            System.out.println("[ping] #" + n + " ignorado (não veio da Origem)");
            return;
        }

        if (quero.contains(fluxo))
            System.out.println("[cliente] PING #" + n + " chegou: " + caminho);
        else
            System.out.println("[ping] #" + n + " reencaminhado para " + r.destinos.keySet());

        for (String d : r.destinos.keySet())
            try {
                enviar(d, "PING " + eu + " " + fluxo + " " + n + " " + caminho);
            } catch (Exception e) {
            }
    }

    private void processarData(String de, String[] p, byte[] frame) {
        if (p.length < 4 || frame == null) {
            System.out.println("[data] mal formado");
            return;
        }
        String fluxo = p[2];
        int n = Integer.parseInt(p[3]);

        Rota r = rotas.get(fluxo);

        // durante uma prova, contar os frames que cada caminho entrega. Como o frame é
        // o
        // mesmo (n end-to-end), isto mede a rota INTEIRA até aqui, não só a ligação ao
        // vizinho.
        Prova pv = provas.get(fluxo);
        if (pv != null && r != null && System.currentTimeMillis() - pv.inicio >= TRIAL_GRACE_MS) {
            if (de.equals(pv.candidato))
                pv.doCandidato.incrementAndGet();
            else if (de.equals(r.origem))
                pv.daAtual.incrementAndGet();
        }

        if (r == null || !de.equals(r.origem))
            return;

        if (quero.contains(fluxo)) {
            int ultimo = ultimoN.getOrDefault(fluxo, 0);
            if (n < ultimo - REINICIO_FRAMES) { // a numeração recuou muito: o servidor reiniciou
                System.out.println("[cliente] " + fluxo + ": servidor reiniciou (frame #" + n
                        + " depois do #" + ultimo + ")");
                ultimo = 0;
            }
            if (n > ultimo) {
                if (ultimo > 0 && n > ultimo + 1)
                    perdidos.merge(fluxo, n - ultimo - 1, Integer::sum);
                ultimoN.put(fluxo, n);

                Ecra e = ecras.compute(fluxo, (f, j) -> (j != null && j.aberta()) ? j
                        : new Ecra("Cliente " + eu + " - " + f));
                e.mostrar(frame, "frame #" + n + "   perdidos: " + perdidos.getOrDefault(fluxo, 0));
            }
        }
        for (String d : r.destinos.keySet()) {
            try {
                enviar(d, "DATA " + eu + " " + fluxo + " " + n, frame);
            } catch (Exception e) {
            }
        }
    }

    private static String fmt(double v) {
        return String.format(java.util.Locale.ROOT, "%.2f", v);
    }

    public void stop() {
        timer.shutdownNow();
        if (socket != null)
            socket.close();
    }
}