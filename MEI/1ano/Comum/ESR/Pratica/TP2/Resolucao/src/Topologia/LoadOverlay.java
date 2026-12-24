package Topologia;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;

public final class LoadOverlay {
    public static final Path CAMINHO = Path.of("../Topologias/overlay.conf");

    public record Entrada(String nome, List<String> ips, List<String> vizinhos) {
        public String ipPrincipal() {
            return ips.get(0);
        }
    }

    private LoadOverlay() {
    }

    public static void escrever(Overlay ov, Map<String, Set<String>> overlay) {
        List<String> linhas = new ArrayList<>();
        linhas.add("# Overlay gerado a partir da topologia do CORE. Pode ser editado à mão.");
        linhas.add(String.format("# %-6s %-40s %s", "nome", "ips (o 1.º é o principal)", "vizinhos"));
        for (Map.Entry<String, Set<String>> e : new TreeMap<>(overlay).entrySet()) {
            String nome = e.getKey();
            List<String> ips = ov.ipsOf(nome);
            if (ips.isEmpty()) {
                System.err.println("[overlay] " + nome + " não tem IP, fica fora do ficheiro");
                continue;
            }
            String vizinhos = e.getValue().isEmpty() ? "-" : String.join(",", e.getValue());
            linhas.add(String.format("  %-6s %-40s %s", nome, String.join(",", ips), vizinhos));
        }
        try {
            Files.write(CAMINHO, linhas, StandardCharsets.UTF_8);
        } catch (IOException ex) {
            throw new UncheckedIOException("não consegui escrever " + CAMINHO.toAbsolutePath(), ex);
        }
        System.out.println("Overlay gravado em " + CAMINHO.toAbsolutePath().normalize());
    }

    public static Map<String, Entrada> ler() {
        List<String> linhas;
        try {
            linhas = Files.readAllLines(CAMINHO, StandardCharsets.UTF_8);
        } catch (IOException ex) {
            throw new UncheckedIOException("não consegui ler " + CAMINHO.toAbsolutePath(), ex);
        }
        Map<String, Entrada> conf = new LinkedHashMap<>();
        for (String l : linhas) {
            int cardinal = l.indexOf('#');
            if (cardinal >= 0)
                l = l.substring(0, cardinal);
            l = l.strip();
            if (l.isEmpty())
                continue;
            String[] col = l.split("\\s+");
            if (col.length != 3)
                throw new IllegalArgumentException("linha inválida (esperava 3 colunas): " + l);
            String nome = col[0];
            List<String> ips = List.of(col[1].split(","));
            List<String> vizinhos = col[2].equals("-") ? List.of() : List.of(col[2].split(","));

            conf.put(nome, new Entrada(nome, ips, vizinhos));
        }
        return conf;
    }

    public static void imprimir(Map<String, Entrada> conf) {
        int ligacoes = 0;
        for (Entrada e : conf.values())
            ligacoes += e.vizinhos().size();
        ligacoes /= 2;

        System.out.println("=== Overlay (" + conf.size() + " nós, " + ligacoes + " ligações virtuais) ===");
        for (Entrada e : conf.values()) {
            System.out.println(e.nome() + " " + e.ipPrincipal());
            for (String v : e.vizinhos())
                System.out.println("    -- " + v + " " + conf.get(v).ipPrincipal());
        }
    }

    public static Map<String, String> ipParaNo(Map<String, Entrada> conf) {
        Map<String, String> m = new HashMap<>();
        for (Entrada e : conf.values())
            for (String ip : e.ips())
                m.put(ip, e.nome());
        return m;
    }

    public static List<String> vizinhosIp(Map<String, Entrada> conf, String nome) {
        Entrada e = conf.get(nome);
        if (e == null)
            return List.of();

        List<String> res = new ArrayList<>();
        for (String v : e.vizinhos()) {
            Entrada ev = conf.get(v);
            if (ev != null)
                res.add(ev.ipPrincipal());
        }
        return res;
    }
}