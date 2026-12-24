package Bootstrapper;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

final class DescobertaVizinhos {

    record Resposta(String eu, List<String> vizinhos) {
    }

    static Resposta obter(String ipBootstrapper, int porta) throws Exception {
        for (int tentativa = 1; tentativa <= 10; tentativa++) {
            try (Socket s = new Socket()) {
                s.connect(new InetSocketAddress(ipBootstrapper, porta), 2000);
                s.setSoTimeout(3000);

                var out = new PrintWriter(new OutputStreamWriter(s.getOutputStream(), StandardCharsets.UTF_8), true);
                var in = new BufferedReader(new InputStreamReader(s.getInputStream(), StandardCharsets.UTF_8));

                out.println("JOIN");
                String msg = in.readLine();

                if (msg != null && msg.startsWith("NEIGHBOURS ")) {
                    String[] p = msg.split(" ");
                    List<String> viz = p[2].equals("-") ? List.of() : List.of(p[2].split(","));
                    return new Resposta(p[1], viz);
                }

                throw new IllegalStateException("bootstrapper respondeu: " + msg);

            } catch (ConnectException | SocketTimeoutException e) {
                System.out.println("[no] bootstrapper não responde (tentativa " + tentativa + "/10)");
                Thread.sleep(1000);
            }
        }
        throw new IllegalStateException("bootstrapper inalcançável");
    }
}
