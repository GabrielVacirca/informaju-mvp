/**
 * Script de Code Review Pedagógico Automatizado - InformAju
 * Executado pelo GitHub Actions em cada Pull Request.
 */

import { execSync } from 'child_process';

const GITHUB_TOKEN = process.env.GITHUB_TOKEN;
const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
const PR_NUMBER = process.env.PR_NUMBER;
const REPO = process.env.GITHUB_REPOSITORY;

async function runReview() {
  console.log(`Iniciando Code Review para o PR #${PR_NUMBER} em ${REPO}...`);

  // 1. Obter o diff do Pull Request
  let diff = '';
  try {
    diff = execSync('git diff origin/main...HEAD', { encoding: 'utf-8', maxBuffer: 10 * 1024 * 1024 });
  } catch (err) {
    console.error('Erro ao obter git diff:', err.message);
    diff = 'Não foi possível extrair o diff completo.';
  }

  // 2. Análise Heurística Rápida (Sempre executada)
  const feedbackItems = [];

  // Checagem: Presença de testes (TDD)
  const hasTests = diff.includes('Test.java') || diff.includes('.test.tsx') || diff.includes('.test.ts') || diff.includes('test.dart');
  if (!hasTests) {
    feedbackItems.push({
      nivel: '⚠️ Atenção (TDD)',
      mensagem: 'Não foram detectados novos arquivos de teste ou alterações em testes existentes. No InformAju, todo código novo deve ser guiado por testes unitários.'
    });
  } else {
    feedbackItems.push({
      nivel: '✅ Testes (TDD)',
      mensagem: 'Arquivos de teste identificados no Pull Request. Parabéns por seguir o fluxo orientado a testes!'
    });
  }

  // Checagem: Banimento de 'any' no TypeScript
  if (diff.includes(': any') || diff.includes('<any>')) {
    feedbackItems.push({
      nivel: '💡 Prática de Linguagem (TypeScript)',
      mensagem: 'Foi detectado o uso do tipo `any`. Para manter a segurança da aplicação, defina uma `interface` ou `type` explícito em `src/types/service.ts`.'
    });
  }

  // Checagem: Injeção por campo no Spring (@Autowired privado)
  if (diff.includes('@Autowired\n    private') || diff.includes('@Autowired private')) {
    feedbackItems.push({
      nivel: '💡 Conceito Spring Boot (DIP)',
      mensagem: 'Evite injetar dependências diretamente em atributos com `@Autowired`. Prefira **injeção via construtor** (ou Lombok `@RequiredArgsConstructor`), o que facilita testes unitários e reforça a imutabilidade.'
    });
  }

  // Checagem: Acessibilidade e Alvos de Toque (50+)
  if (diff.includes('onClick') && diff.includes('<div')) {
    feedbackItems.push({
      nivel: '♿ Acessibilidade 50+ (WCAG AA)',
      mensagem: 'Evite usar `<div onClick={...}>`. Utilize a tag semântica `<button>` para garantir navegabilidade por teclado e leitura correta por tecnologias assistivas.'
    });
  }

  // Checagem: Flutter const constructors
  if (diff.includes('class ') && diff.includes('extends StatelessWidget') && !diff.includes('const ')) {
    feedbackItems.push({
      nivel: '📱 Prática Flutter / Dart',
      mensagem: 'Lembre-se de utilizar construtores `const` em Widgets sem estado para otimizar o consumo de memória e a performance da árvore de renderização.'
    });
  }

  // 3. Montar Comentário de Parecer
  let reviewBody = `## 🤖 Parecer do Bot de Code Review Pedagógico - InformAju\n\n`;
  reviewBody += `Olá! Analisei as alterações propostas neste Pull Request com foco em **arquitetura, conceitos de engenharia e acessibilidade 50+**.\n\n`;
  reviewBody += `### 📋 Checklist de Qualidade:\n\n`;

  for (const item of feedbackItems) {
    reviewBody += `- **${item.nivel}:** ${item.mensagem}\n`;
  }

  reviewBody += `\n---\n`;
  reviewBody += `> 📌 **Próximo Passo:** Após verificar os pontos acima e garantir que o CI está verde, o PR está pronto para a avaliação final e aprovação de **Gabriel Vacirca**!\n`;

  // 4. Publicar Comentário no Pull Request via GitHub API
  if (GITHUB_TOKEN && PR_NUMBER && REPO) {
    try {
      const url = `https://api.github.com/repos/${REPO}/issues/${PR_NUMBER}/comments`;
      const response = await fetch(url, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${GITHUB_TOKEN}`,
          'Accept': 'application/vnd.github+json',
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({ body: reviewBody })
      });

      if (response.ok) {
        console.log('Comentário de Code Review publicado com sucesso!');
      } else {
        const errorText = await response.text();
        console.error('Falha ao publicar comentário no PR:', errorText);
      }
    } catch (e) {
      console.error('Erro de rede ao chamar a API do GitHub:', e);
    }
  } else {
    console.log('Ambiente sem token do GitHub ou PR_NUMBER. Exibindo parecer no log:');
    console.log(reviewBody);
  }
}

runReview();
