package Video;

import java.awt.*;
import javax.swing.*;

public class Ecra {
    private final JLabel imagem = new JLabel();
    private final JLabel estado = new JLabel(" ");
    private final JFrame janela;
    private static int abertas = 0;

    public Ecra(String titulo) {
        janela = new JFrame(titulo);
        janela.setLayout(new BorderLayout());
        janela.add(imagem, BorderLayout.CENTER);
        janela.add(estado, BorderLayout.SOUTH);
        janela.setSize(400, 330);
        janela.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);

        Dimension ecra = Toolkit.getDefaultToolkit().getScreenSize();
        int k = abertas++;
        int x = Math.max(0, ecra.width - 410 * (1 + k % 2));
        int y = Math.min(Math.max(0, ecra.height - 340), 30 + 340 * (k / 2 % 2));
        janela.setLocation(x, y);
        janela.setAlwaysOnTop(true);
        janela.setVisible(true);
        janela.toFront();
    }

    public boolean aberta() {
        return janela.isDisplayable();
    }

    public void mostrar(byte[] jpeg, String info) {
        Image img = Toolkit.getDefaultToolkit().createImage(jpeg);
        SwingUtilities.invokeLater(() -> {
            imagem.setIcon(new ImageIcon(img));
            estado.setText(info);
        });
    }
}
