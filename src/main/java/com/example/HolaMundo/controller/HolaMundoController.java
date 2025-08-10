package com.example.HolaMundo.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.ui.Model;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Map;

@Controller
public class HolaMundoController {

    @Value("${app.environment:local}")
    private String ambiente;

    @Value("${app.version:1.0.0}")
    private String version;

    // Página principal con Thymeleaf
    @GetMapping("/")
    public String index(Model model) {
        model.addAttribute("ambiente", ambiente);
        model.addAttribute("version", version);
        model.addAttribute("timestamp", 
            LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss")));
        return "index";
    }

    // API REST para pruebas
    @GetMapping("/api/saludo")
    @ResponseBody
    public Map<String, String> saludo() {
        Map<String, String> response = new HashMap<>();
        response.put("mensaje", "¡Hola desde la API de Spring Boot!");
        response.put("ambiente", ambiente);
        response.put("version", version);
        response.put("timestamp", LocalDateTime.now().toString());
        return response;
    }

    // Endpoint de salud personalizado
    @GetMapping("/health")
    @ResponseBody
    public Map<String, String> health() {
        Map<String, String> response = new HashMap<>();
        response.put("status", "OK");
        response.put("application", "HolaMundo DevOps");
        response.put("version", version);
        response.put("ambiente", ambiente);
        response.put("timestamp", LocalDateTime.now().toString());
        return response;
    }
}
