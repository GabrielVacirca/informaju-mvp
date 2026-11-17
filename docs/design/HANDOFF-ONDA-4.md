# Handoff Visual e de Acessibilidade: Onda 4 (Release 3)

**Versão:** 0.1.0  
**Data:** 17/11/2026  
**Status:** Especificação aprovada de design e interação para desenvolvedores frontend (Web e Mobile)  
**Identidade Visual:** Acesso v1.1.0 (Aracaju/SE)  
**Público-alvo prioritário:** Pessoas com 50 anos ou mais (Silver Economy / WCAG AA)  

---

## 1. Componente: Barra de Ajuste de Tamanho do Texto (`MVP-10`)

### Localização:
- **Web:** Localizada no topo do `Header`, acima da barra de pesquisa e acessível por leitor de tela como primeira opção interativa (`skip-link` adjacente).
- **Mobile:** Integrada na AppBar ou logo abaixo do cabeçalho da tela de busca e de detalhes.

### Elementos Visuais e Semânticos:
- Botão `A-` (Diminuir fonte): Altura mínima 48px (Web) / 56dp (Mobile). Desabilitado visual e semanticamente (`aria-disabled="true"`) no nível mínimo (100%).
- Indicador textual: `"Tamanho do texto: Padrão (100%)"`, `"Grande (125%)"` ou `"Muito Grande (150%)"`.
- Botão `A+` (Aumentar fonte): Altura mínima 48px (Web) / 56dp (Mobile). Desabilitado visual e semanticamente no nível máximo (150%).
- Botão de Redefinir: Ícone discreto ou link acessível para voltar ao padrão com um único toque.

### Contraste e Acessibilidade:
- Fundo dos botões: `#F0F4F8` com borda `#CBD5E1`.
- Texto dos botões: `#084F4F` (Azul-petróleo profundo, contraste $> 7:1$ sobre branco).
- Foco visível via teclado: anel duplo `#084F4F` com offset de 2px.

---

## 2. Componente: Busca por Necessidade / Orientação Assistida (`MVP-11` / `F01`)

### Localização:
- Logo abaixo da barra de pesquisa por nome/palavra-chave, apresentada como uma alternativa acolhedora:
  > *"Prefere explicar com suas palavras? Conte o que você precisa."*

### Campo de Entrada:
- Área de texto acessível com borda destacada e contraste alto.
- Placeholder orientador: *"Ex: Minha mãe tem 68 anos e precisa de remédios para pressão sem pagar..."*
- Contador de caracteres acessível (até 500 caracteres).
- Botão de envio: *"Buscar orientação"* com ícone de lâmpada/orientação (`Sparkles` ou `Lightbulb`), altura mínima de 48px (Web) / 56dp (Mobile) e cor de ação `#084F4F`.

### Painel de Resposta da IA / Fallback:
1. **Caixa Calma de Orientação:**
   - Fundo verde-claro acolhedor `#E6F3F1` com borda lateral esquerda de 4px `#0D6E6E`.
   - Cabeçalho: `"Orientação sugerida para sua necessidade"` com ícone amigável.
   - Parágrafo explicativo em linguagem simples, sem termos jurídicos ou burocráticos.
2. **Cards de Serviços Recomendados:**
   - Mesma anatomia do `ServiceCard` já aprovado na Onda 1 e 2, acrescido de uma tarja destacada:
     > *"Por que foi sugerido: Fornece medicamentos de uso contínuo gratuitamente."*
3. **Aviso de Transparência e Limites (Anti-Alucinação):**
   - Caixa informativa discreta no rodapé do painel:
     > *"Esta orientação foi sugerida por inteligência artificial para ajudar você a encontrar o serviço certo. O InformAju não substitui o atendimento oficial. Confirme sempre nos locais indicados."*

---

## 3. Componente: Destaque da Data de Atualização (`MVP-09`)

### Localização:
- No topo do card de detalhes do serviço (`DetalheServicoPage.tsx` e `DetalhesServicoScreen.dart`), logo abaixo do órgão responsável.

### Visual e Hierarquia:
- Ícone de relógio ou calendário (`Calendar` ou `Clock`) marcado com `aria-hidden="true"`.
- Texto formatado: *"Informação verificada em 20 de outubro de 2026"*.
- Badge sutil de frescor:
  - Fundo `#F1F5F9` com texto `#475569`: *"Atualizado recentemente"*
  - Se a fonte oficial estiver com erro de coleta (ADR-017), exibe imediatamente o banner de alerta já existente com `role="alert"`.
