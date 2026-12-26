package Bootstrapper;

import java.util.ArrayList;
import java.util.List;

public class No {
    static final int PORTA_BOOTSTRAP = 5000;

    public static void main(String[] args) throws Exception {
        if (args.length < 1) {
            System.out.println("Uso: java Bootstrapper.No <ip_bootstrapper> [--bootstrap] [--stream f1]... [--quero ip/f1]...");
            System.exit(1);
        }
        String ipBoot = args[0];
        boolean souBootstrapper = List.of(args).contains("--bootstrap");

        List<String> streams = valores(args, "--stream");
        List<String> quero = valores(args, "--quero");
        System.out.println("[no] sirvo: " + streams + ", quero: " + quero);

        Bootstrapper boot = new Bootstrapper();

        if (souBootstrapper) {

            boot.arrancar(new ServicoVizinhos(PORTA_BOOTSTRAP));
        }

        DescobertaVizinhos.Resposta r = DescobertaVizinhos.obter(ipBoot, PORTA_BOOTSTRAP);
        System.out.println("[no] sou " + r.eu() + ", vizinhos: " + r.vizinhos());
        boot.arrancar(new LigacoesOverlay(r.eu(), r.vizinhos(), streams, quero));

        synchronized (No.class) {
            No.class.wait();
        }
    }

    static List<String> valores(String[] args, String flag) {
        List<String> res = new ArrayList<>();
        for (int i = 0; i < args.length - 1; i++)
            if (args[i].equals(flag))
                res.add(args[i + 1]);
        return res;
    }
}