package Bootstrapper;

import Topologia.LoadOverlay;
import Topologia.LoadOverlay.Entrada;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

final class ServicoVizinhos implements Lifecycle {
    private final ServerSocket servidor;
    private final Map<String, Entrada> conf;
    private final Map<String, String> ipToNode;
    private volatile boolean ativo = true;

    ServicoVizinhos(int porta) throws IOException {
        this.conf = LoadOverlay.ler();
        this.ipToNode = LoadOverlay.ipParaNo(conf);
        this.servidor = new ServerSocket(porta);
    }

    public void start() {
        Thread t = new Thread(this::ciclo, "bootstrap");
        t.setDaemon(true);
        t.start();
        System.out.println("[bootstrap] à escuta em TCP na porta " + servidor.getLocalPort()
                + " (" + conf.size() + " nós no overlay)");
    }

    private void ciclo() {
        while (ativo) {
            try (Socket s = servidor.accept();
                    var in = new BufferedReader(new InputStreamReader(s.getInputStream(), StandardCharsets.UTF_8));
                    var out = new PrintWriter(new OutputStreamWriter(s.getOutputStream(), StandardCharsets.UTF_8),
                            true)) {

                s.setSoTimeout(3000);
                String pedido = in.readLine();
                String ip = s.getInetAddress().getHostAddress();
                String no = ipToNode.get(ip);

                String resp;
                if (!"JOIN".equals(pedido))
                    resp = "ERRO pedido invalido";
                else if (no == null)
                    resp = "ERRO desconhecido";
                else {
                    List<String> viz = LoadOverlay.vizinhosIp(conf, no);
                    resp = "NEIGHBOURS " + conf.get(no).ipPrincipal() + " "
                            + (viz.isEmpty() ? "-" : String.join(",", viz));
                }
                out.println(resp);
                System.out.println("[bootstrap] " + pedido + " de " + (no == null ? "?" : no)
                        + " (" + ip + ") -> " + resp);
            } catch (IOException e) {
                if (ativo)
                    System.err.println("[bootstrap] " + e);
            }
        }
    }

    public void stop() {
        ativo = false;
        try {
            servidor.close();
        } catch (IOException ignorado) {
        }
    }
}