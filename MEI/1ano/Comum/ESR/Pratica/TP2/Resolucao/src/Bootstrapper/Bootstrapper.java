package Bootstrapper;

import java.util.Deque;
import java.util.concurrent.ConcurrentLinkedDeque;
import java.util.concurrent.atomic.AtomicBoolean;

final class Bootstrapper {
    private final Deque<Lifecycle> arrancados = new ConcurrentLinkedDeque<>();
    private final AtomicBoolean parado = new AtomicBoolean();

    Bootstrapper() {
        Runtime.getRuntime().addShutdownHook(new Thread(this::parar, "shutdown"));
    }

    <T extends Lifecycle> T arrancar(T c) throws Exception {
        c.start();
        arrancados.push(c);
        return c;
    }

    private void parar() {
        if (!parado.compareAndSet(false, true))
            return;
        while (!arrancados.isEmpty()) {
            try {
                arrancados.pop().stop();
            } catch (RuntimeException e) {
                System.err.println("erro ao parar: " + e);
            }
        }
    }
}
