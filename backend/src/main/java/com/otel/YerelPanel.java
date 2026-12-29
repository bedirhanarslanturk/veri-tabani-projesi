package com.otel;

import java.awt.Desktop;
import java.io.*;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.sql.*;
import java.util.Arrays;
import javax.swing.*;
import org.springframework.boot.SpringApplication;

final class YerelPanel {
    private static final String[] BETIKLER = {
        "00_all_tables.sql", "04_indexes.sql", "05_triggers.sql", "06_seed_data.sql",
        "08_procedures_views.sql", "09_transaction_checkout.sql", "10_seed_large.sql"
    };

    static void baslat(String[] args) {
        boolean otomatik = Boolean.getBoolean("otel.otomatik");
        String parola = System.getenv("SPRING_DATASOURCE_PASSWORD");
        String kullanici = System.getenv().getOrDefault("SPRING_DATASOURCE_USERNAME", "root");
        String sema = System.getenv().getOrDefault("OTEL_SEMA", "otel_savunma2");
        if (!otomatik) {
            JPasswordField alan = new JPasswordField(24);
            JComboBox<String> secim = new JComboBox<>(new String[]{"Prova", "Savunma"});
            Object[] soru = {"Her ortam kendi örnek verisini ilk açılışta oluşturur.",
                    "Prova → otel_savunma_prova2     Savunma → otel_savunma2", secim,
                    "Yerel MySQL parolası (" + kullanici + ")", alan, "Parola dosyaya kaydedilmez."};
            if (JOptionPane.showConfirmDialog(null, soru, "Otel | Yerel demo",
                    JOptionPane.OK_CANCEL_OPTION, JOptionPane.PLAIN_MESSAGE) != JOptionPane.OK_OPTION) return;
            sema = secim.getSelectedIndex() == 0 ? "otel_savunma_prova2" : "otel_savunma2";
            char[] giris = alan.getPassword();
            parola = new String(giris);
            Arrays.fill(giris, '\0');
            alan.setText("");
        }
        if (!sema.matches("otel_savunma(2|_prova2|2_[a-z0-9]{1,16})")) throw new IllegalArgumentException("Geçersiz demo şeması");
        int port = Integer.parseInt(System.getenv().getOrDefault("OTEL_DB_PORT", "3306"));
        String sunucu = "jdbc:mysql://127.0.0.1:" + port + "/";
        String ayarlar = "?useSSL=false&allowPublicKeyRetrieval=true&connectTimeout=4000&characterEncoding=UTF-8";
        try (Connection db = DriverManager.getConnection(sunucu + ayarlar, kullanici, parola)) {
            if (!semaVar(db, sema)) {
                for (String dosya : BETIKLER) kur(db, dosya, sema);
            }
            try (Statement st = db.createStatement();
                 ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM " + sema + ".Rezervasyon")) {
                rs.next();
                System.out.println(sema + " / Rezervasyon sayısı " + rs.getInt(1));
            }
        } catch (SQLException | IOException e) {
            String mesaj = e instanceof SQLException sql && sql.getErrorCode() == 1045
                    ? "MySQL kullanıcı adı veya parola hatalı. Başlatıcıyı yeniden açın."
                    : "MySQL bağlantısını ve kurulum dosyalarını kontrol edin. " + e.getMessage();
            if (otomatik) throw new IllegalStateException(mesaj, e);
            JOptionPane.showMessageDialog(null, mesaj, "Otel | MySQL", JOptionPane.ERROR_MESSAGE);
            return;
        }
        SpringApplication app = new SpringApplication(OtelApplication.class);
        app.setHeadless(otomatik);
        var baglanti = new java.util.HashMap<String, Object>();
        baglanti.put("spring.datasource.url", sunucu + sema + ayarlar);
        baglanti.put("spring.datasource.username", kullanici);
        baglanti.put("spring.datasource.password", parola);
        // Komut satırına ya da kurulum dosyasına parola yazılmaz.
        app.addInitializers(ctx -> ctx.getEnvironment().getPropertySources().addFirst(
            new org.springframework.core.env.MapPropertySource("yerel", baglanti)));
        var context = app.run(args);
        String adres = "http://localhost:" + context.getEnvironment().getProperty("local.server.port") + "/";
        System.out.println("Panel hazır. " + adres + "  Bu pencereyi açık bırakın.");
        if (!otomatik) {
            try { Desktop.getDesktop().browse(URI.create(adres)); }
            catch (Exception e) { System.out.println("Tarayıcıda açın " + adres); }
        }
    }

    private static boolean semaVar(Connection db, String sema) throws SQLException {
        try (PreparedStatement ps = db.prepareStatement(
                "SELECT 1 FROM information_schema.schemata WHERE schema_name = ?")) {
            ps.setString(1, sema);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        }
    }

    // Yalnızca JAR'a eklenen, sabit listedeki MySQL kurulum betikleri okunur.
    private static void kur(Connection db, String dosya, String sema) throws SQLException, IOException {
        System.out.println("İlk kurulum / " + dosya);
        try (var in = YerelPanel.class.getResourceAsStream("/kurulum/" + dosya);
             var st = db.createStatement()) {
            if (in == null) throw new IOException("Eksik betik " + dosya);
            String metin = new String(in.readAllBytes(), StandardCharsets.UTF_8)
                    .replace("otel_savunma2", sema).replace("\uFEFF", "");
            String son = ";";
            var sql = new StringBuilder();
            for (String satir : metin.split("\\R")) {
                String t = satir.strip();
                if (t.startsWith("--") || t.isEmpty()) continue;
                if (t.regionMatches(true, 0, "DELIMITER ", 0, 10)) {
                    son = t.substring(10).trim();
                    continue;
                }
                sql.append(t);
                if (t.endsWith(son)) {
                    st.execute(sql.substring(0, sql.length() - son.length()));
                    sql.setLength(0);
                } else sql.append('\n');
            }
            if (sql.length() > 0) throw new IOException("Eksik SQL sonlandırıcı " + dosya);
        }
    }
}
