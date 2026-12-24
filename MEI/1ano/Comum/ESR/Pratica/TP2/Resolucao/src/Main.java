import Topologia.LoadOverlay;
import Topologia.Overlay;
import Topologia.Topology;
import java.nio.file.Files;
import java.util.*;

public class Main {
    public static void main(String[] args) throws Exception {
        Topology top = new Topology("../Topologias/Topologia.xml");

        boolean regenerar = Arrays.asList(args).contains("--regenerar");
        if (regenerar || !Files.exists(LoadOverlay.CAMINHO)) {
            Overlay ov = new Overlay(top);
            Set<String> nos;
            List<String> so = valor(args, "--so");
            if (!so.isEmpty()) {
                nos = new TreeSet<>(so);
            } else {
                nos = new TreeSet<>(ov.escolherNos(ov.detectEndpoints()));
                nos.addAll(valor(args, "--extra"));
            }
            LoadOverlay.escrever(ov, ov.build(nos));
        } else {
            System.out.println("A usar o " + LoadOverlay.CAMINHO + " existente (--regenerar para o refazer)");
        }
        LoadOverlay.imprimir(LoadOverlay.ler());
    }

    static List<String> valor(String[] args, String opcao) {
        for (int i = 0; i < args.length - 1; i++)
            if (args[i].equals(opcao))
                return List.of(args[i + 1].split(","));
        return List.of();
    }
}