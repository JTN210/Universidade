package Topologia;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.stream.Collectors;

public class Overlay {
    private final Topology topo;
    private final Map<String, Set<String>> adj;

    private static final double FRACAO_ALVO = 0.8;

    public Overlay(Topology topo) {
        this.topo = topo;
        this.adj = topo.getAdj();
    }

    public Set<String> essentialRelays(Set<String> endpoints) {
        if (endpoints.isEmpty()) {
            throw new IllegalArgumentException("É preciso indicar pelo menos um extremo");
        }
        for (String e : endpoints) {
            if (!adj.containsKey(e)) {
                throw new IllegalArgumentException("Nó desconhecido (ou sem ligações): " + e);
            }
        }

        String origem = endpoints.iterator().next();

        if (!alcancaveis(origem, null).containsAll(endpoints)) {
            throw new IllegalStateException("A topologia é desconexa: há extremos inalcançáveis entre si");
        }

        Set<String> res = new TreeSet<>();
        for (String r : topo.getRouter().keySet()) {
            if (endpoints.contains(r))
                continue;
            if (!alcancaveis(origem, r).containsAll(endpoints))
                res.add(r);
        }
        return res;
    }

    private Set<String> alcancaveis(String origem, String removido) {
        Set<String> vistos = new HashSet<>();
        Deque<String> fila = new ArrayDeque<>();
        vistos.add(origem);
        fila.add(origem);
        while (!fila.isEmpty()) {
            for (String n : adj.getOrDefault(fila.poll(), Set.of())) {
                if (!n.equals(removido) && vistos.add(n))
                    fila.add(n);
            }
        }
        return vistos;
    }

    public Map<String, Double> relayBetweenness(Set<String> endpoints) {
        Map<String, Double> score = new HashMap<>();
        for (String s : endpoints) {
            Map<String, Integer> dist = new HashMap<>();
            Map<String, Double> sigma = new HashMap<>();
            Map<String, List<String>> pred = new HashMap<>();
            Deque<String> ordem = new ArrayDeque<>();
            Deque<String> fila = new ArrayDeque<>();
            dist.put(s, 0);
            sigma.put(s, 1.0);
            fila.add(s);

            while (!fila.isEmpty()) {
                String v = fila.poll();
                ordem.push(v);
                int dv = dist.get(v);
                for (String w : adj.getOrDefault(v, Set.of())) {
                    if (!dist.containsKey(w)) {
                        dist.put(w, dv + 1);
                        fila.add(w);
                    }
                    if (dist.get(w) == dv + 1) {
                        sigma.merge(w, sigma.get(v), Double::sum);
                        pred.computeIfAbsent(w, x -> new ArrayList<>()).add(v);
                    }
                }
            }

            Map<String, Double> delta = new HashMap<>();
            while (!ordem.isEmpty()) {
                String w = ordem.pop();
                double d = delta.getOrDefault(w, 0.0);
                double peso = (endpoints.contains(w) && !w.equals(s) ? 1.0 : 0.0) + d;
                for (String v : pred.getOrDefault(w, List.of()))
                    delta.merge(v, sigma.get(v) / sigma.get(w) * peso, Double::sum);
                if (!w.equals(s) && topo.getRouter().containsKey(w))
                    score.merge(w, d, Double::sum);
            }
        }
        return score;
    }

    public Set<String> escolherNos(Set<String> extremos) {
        Set<String> nos = new TreeSet<>(extremos);
        nos.addAll(essentialRelays(extremos));

        int total = extremos.size() + topo.getRouter().size();
        int alvo = (int) Math.ceil(total * FRACAO_ALVO);

        if (nos.size() >= alvo)
            return nos;

        Map<String, Double> scores = relayBetweenness(extremos);
        List<String> candidatos = scores.entrySet().stream()
                .filter(e -> e.getValue() > 0 && !nos.contains(e.getKey()))
                .map(Map.Entry::getKey)
                .sorted((a, b) -> {
                    int c = Double.compare(scores.get(b), scores.get(a));
                    return c != 0 ? c : a.compareTo(b);
                })
                .collect(Collectors.toList());

        for (String r : candidatos) {
            if (nos.size() >= alvo)
                break;
            nos.add(r);
        }
        return nos;
    }

    public Set<String> detectEndpoints() {
        Set<String> res = new TreeSet<>();
        for (String nome : topo.getPc().keySet()) {
            if (adj.containsKey(nome))
                res.add(nome);
        }
        return res;
    }

    public Map<String, Set<String>> buildAuto() {
        Set<String> extremos = detectEndpoints();
        if (extremos.isEmpty()) {
            throw new IllegalStateException("A topologia não tem PCs/hosts ligados para servir de extremos");
        }
        return build(new LinkedHashSet<>(escolherNos(extremos)));
    }

    public Map<String, Set<String>> build(Set<String> overlayNodes) {
        Map<String, Set<String>> res = new TreeMap<>();
        for (String o : overlayNodes) {
            Set<String> viz = new TreeSet<>();
            Set<String> vistos = new HashSet<>();
            Deque<String> fila = new ArrayDeque<>();
            vistos.add(o);
            fila.add(o);
            while (!fila.isEmpty()) {
                for (String n : adj.getOrDefault(fila.poll(), Set.of())) {
                    if (!vistos.add(n))
                        continue;
                    if (overlayNodes.contains(n))
                        viz.add(n);
                    else
                        fila.add(n);
                }
            }
            res.put(o, viz);
        }
        return res;
    }

    public Map<String, List<String>> toNeighbourIps(Map<String, Set<String>> overlay) {
        Map<String, List<String>> res = new HashMap<>();
        overlay.forEach((no, vizinhos) -> res.put(no,
                vizinhos.stream().map(this::ipOf).filter(Objects::nonNull).collect(Collectors.toList())));
        return res;
    }

    public void print(Map<String, Set<String>> overlay) {
        int ligacoes = 0;
        for (Set<String> vs : overlay.values())
            ligacoes += vs.size();
        ligacoes /= 2;

        int totalUnderlay = topo.getPc().size() + topo.getRouter().size();
        System.out.println("=== Overlay (" + overlay.size() + " nós, " + ligacoes + " ligações virtuais) ===");
        System.out.printf("Razão overlay/underlay (PCs+routers): %d/%d = %.2f%n",
                overlay.size(), totalUnderlay, totalUnderlay == 0 ? 0.0 : (double) overlay.size() / totalUnderlay);
        for (Map.Entry<String, Set<String>> e : new TreeMap<>(overlay).entrySet()) {
            System.out.println(descrever(e.getKey()));
            for (String viz : e.getValue()) {
                System.out.println("    -- " + descrever(viz));
            }
        }
    }

    private String descrever(String nome) {
        return nome + " [" + tipo(nome) + "] " + Objects.requireNonNullElse(ipOf(nome), "sem IP");
    }

    private String tipo(String nome) {
        PC p = topo.getPc().get(nome);
        if (p != null)
            return p.get_isHost() ? "Host" : "PC";
        return topo.getRouter().containsKey(nome) ? "Router" : "?";
    }

    public List<String> ipsOf(String nome) {
        List<Links> ligacoes = null;
        PC p = topo.getPc().get(nome);
        if (p != null) {
            ligacoes = p.get_Connection();
        } else {
            Router r = topo.getRouter().get(nome);
            if (r != null)
                ligacoes = r.get_Connection();
        }
        List<String> res = new ArrayList<>();
        if (ligacoes == null)
            return res;
        for (Links l : ligacoes) {
            if (l.get_ipv4() != null)
                res.add(semMascara(l.get_ipv4()));
        }
        return res;
    }

    public String ipOf(String nome) {
        List<String> ips = ipsOf(nome);
        return ips.isEmpty() ? null : ips.get(0);
    }

    public Map<String, String> ipToNode() {
        Map<String, String> m = new HashMap<>();
        for (String nome : topo.getPc().keySet())
            for (String ip : ipsOf(nome))
                m.put(ip, nome);
        for (String nome : topo.getRouter().keySet())
            for (String ip : ipsOf(nome))
                m.put(ip, nome);
        return m;
    }

    private static String semMascara(String ip) {
        int i = ip.indexOf('/');
        return i < 0 ? ip : ip.substring(0, i);
    }
}