package com.otel;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.security.servlet.UserDetailsServiceAutoConfiguration;

@SpringBootApplication(exclude = UserDetailsServiceAutoConfiguration.class)
public class OtelApplication {
    public static void main(String[] args) {
        if (Boolean.getBoolean("otel.panel")) {
            YerelPanel.baslat(args);
        } else {
            SpringApplication.run(OtelApplication.class, args);
        }
    }
}
