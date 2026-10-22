package com.informaju;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
@ActiveProfiles("test")
class InformajuApplicationTests {

    @Test
    void contextLoads() {
        // Valida que o contexto da aplicação carrega sem erros
    }
}
