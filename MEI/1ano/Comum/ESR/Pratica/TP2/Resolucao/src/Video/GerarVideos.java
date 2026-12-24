package Video;

import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.*;
import javax.imageio.ImageIO;

public class GerarVideos {
    public static void main(String[] args) throws Exception {
        String[] nomes = { "f1", "f2", "f3", "f4" };
        for (int efeito = 0; efeito < nomes.length; efeito++)
            gerar(nomes[efeito], efeito);
    }

    static void gerar(String nome, int efeito) throws Exception {
        VideoStream in = new VideoStream("movie.Mjpeg");
        byte[] buf = new byte[100000];
        int frames = 0;
        try (OutputStream out = new BufferedOutputStream(new FileOutputStream(nome + ".Mjpeg"))) {
            while (true) {
                int len;
                try {
                    len = in.getnextframe(buf);
                } catch (Exception fim) {
                    break;
                }
                if (len <= 0)
                    break;

                BufferedImage img = ImageIO.read(new ByteArrayInputStream(comJfif(buf, len)));
                BufferedImage res = aplicar(img, efeito, nome);
                ByteArrayOutputStream jpg = new ByteArrayOutputStream();
                ImageIO.write(res, "jpg", jpg);
                byte[] b = jpg.toByteArray();

                out.write(String.format("%05d", b.length).getBytes());
                out.write(b);
                frames++;
            }
        }
        System.out.println(nome + ".Mjpeg: " + frames + " frames");
    }

    static byte[] comJfif(byte[] buf, int len) {
        byte[] jfif = { (byte) 0xFF, (byte) 0xE0, 0, 16, 'J', 'F', 'I', 'F', 0, 1, 1, 0, 0, 1, 0, 1, 0, 0 };
        byte[] r = new byte[len + jfif.length];
        System.arraycopy(buf, 0, r, 0, 2);
        System.arraycopy(jfif, 0, r, 2, jfif.length);
        System.arraycopy(buf, 2, r, 2 + jfif.length, len - 2);
        return r;
    }

    static BufferedImage aplicar(BufferedImage img, int efeito, String nome) {
        int w = img.getWidth(), h = img.getHeight();
        BufferedImage res = new BufferedImage(w, h, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = res.createGraphics();

        switch (efeito) {
            case 1 -> {
                BufferedImage cinza = new BufferedImage(w, h, BufferedImage.TYPE_BYTE_GRAY);
                cinza.getGraphics().drawImage(img, 0, 0, null);
                g.drawImage(cinza, 0, 0, null);
            }
            case 2 -> g.drawImage(img, w, 0, -w, h, null);
            case 3 -> {
                g.drawImage(img, 0, 0, null);
                for (int y = 0; y < h; y++)
                    for (int x = 0; x < w; x++)
                        res.setRGB(x, y, res.getRGB(x, y) ^ 0xFFFFFF);
            }
            default -> g.drawImage(img, 0, 0, null);
        }

        g.setFont(new Font("SansSerif", Font.BOLD, 28));
        g.setColor(Color.BLACK);
        g.drawString(nome.toUpperCase(), 12, 37);
        g.setColor(Color.YELLOW);
        g.drawString(nome.toUpperCase(), 10, 35);
        g.dispose();
        return res;
    }
}