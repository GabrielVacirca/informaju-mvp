/**
 * Script de Code Review Pedagógico Automatizado - InformAju
 * Executado pelo GitHub Actions em cada Pull Request.
 * Suporta análise heurística e análise profunda via Google Gemini API.
 */

import { execSync } from 'child_process';

const GITHUB_TOKEN = process.env.GITHUB_TOKEN;
const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
const PR_NUMBER = process.env.PR_NUMBER;
const REPO = process.env.GITHUB_REPOSITORY;

async function getCandidateModels(apiKey) {
  const fallbackList = ['gemini-3.1-pro-preview', 'gemini-3-flash-preview', 'gemini-2.5-flash', 'gemini-flash-latest', 'gemini-flash-lite-latest'];
  try {
    const res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models?key=${apiKey}`);
    if (res.ok) {
      const data = await res.json();
      const models = data.models || [];
      const modelNames = models.map(m => m.name.replace('models/', ''));
      console.log('Modelos disponíveis no catálogo da chave:', modelNames.join(', '));
      
      const candidates = [];
      // Prioridade 1: Modelos Pro (se a conta tiver cota ou billing ativo)
      for (const m of ['gemini-3.1-pro-preview', 'gemini-pro-latest']) {
        if (modelNames.includes(m)) candidates.push(m);
      }
      // Prioridade 2: Modelos Flash (rápidos, gratuitos, alta cota na Free Tier)
      for (const m of ['gemini-3-flash-preview', 'gemini-2.5-flash', 'gemini-flash-latest', 'gemini-3.1-flash-lite-preview', 'gemini-flash-lite-latest']) {
        if (modelNames.includes(m) && !candidates.includes(m)) candidates.push(m);
      }
      if (candidates.length > 0) return candidates;
    } else {
      console.warn(`Falha ao listar modelos (Status ${res.status}): ${await res.text()}`);
    }
  } catch (e) {
    console.warn('Erro ao consultar catálogo de modelos:', e.message);
  }
  return fallbackList;
}

async function callGemini(diff) {
  if (!GEMINI_API_KEY) return null;

  console.log('Chave GEMINI_API_KEY detectada! Solicitando parecer ao Google Gemini...');
  try {
    const truncatedDiff = diff.slice(0, 50000);

    const prompt = `
Você é o Senior Code Reviewer e Mentor de uma equipe de pessoas desenvolvedoras iniciantes no projeto InformAju (guia de serviços públicos em Aracaju para o público 50+).
Sua missão é fazer um code review pedagógico, construtivo e rigoroso sobre o seguinte diff de Pull Request.

Diretrizes e Regras Inegociáveis do InformAju:
1. Arquitetura (Monólito Modular): Controller apenas roteia HTTP, Service tem a regra de negócio, Repository acessa o banco (ADR-018). Proibido Controller chamar Repository diretamente.
2. Contratos & Imutabilidade: DTOs em Java 21 devem usar records. Não retornar a @Entity JPA do banco no Controller. No TypeScript, proibido usar 'any' (criar interfaces em types/service.ts).
3. Acessibilidade 50+ (WCAG AA): Alvos de clique mínimos de 48x48px, alto contraste, HTML semântico (nada de <div onClick>).
4. Dados Oficiais (Anti-alucinação): Proibido inventar dados de serviços públicos, telefones ou regras sem base nas fontes oficiais (CRAS / GOV.BR).
5. TDD: Deve haver arquivos de teste unitário/integrado acompanhando o código.
6. Linguagens Modernas: Java 21 (records, injeção por construtor sem @Autowired privado), React 19 (hooks limpos, sem useEffect desnecessário), Flutter/Dart (const constructors).

Diff do Pull Request:
\`\`\`diff
${truncatedDiff}
\`\`\`

Formate sua resposta em Markdown didático, com:
- Um resumo geral da qualidade da entrega.
- Pontos positivos observados (elogiar boas práticas aplicadas).
- Pontos de melhoria com exemplos de código "Antes vs Depois" quando aplicável.
- Um veredito final claro: Aprovado para revisão de Gabriel Vacirca OU Sugestões de ajuste antes do merge.
`;

    const candidates = await getCandidateModels(GEMINI_API_KEY);

    for (const model of candidates) {
      console.log(`Tentando análise com o modelo: ${model}...`);
      try {
        const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${GEMINI_API_KEY}`;
        const response = await fetch(url, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': GEMINI_API_KEY
          },
          body: JSON.stringify({
            contents: [{ parts: [{ text: prompt }] }]
          })
        });

        if (response.ok) {
          const data = await response.json();
          const reviewText = data.candidates?.[0]?.content?.parts?.[0]?.text;
          if (reviewText) {
            console.log(`Análise concluída com sucesso usando ${model}!`);
            return `### 🧠 Parecer Aprofundado (Google Gemini - ${model})\n\n${reviewText}`;
          }
        } else {
          const errText = await response.text();
          console.warn(`Modelo ${model} retornou status ${response.status}: ${errText.slice(0, 200)}... Tentando próximo modelo...`);
        }
      } catch (err) {
        console.warn(`Erro na chamada ao modelo ${model}: ${err.message}. Tentando próximo modelo...`);
      }
    }
  } catch (error) {
    console.error('Erro ao consultar Gemini API:', error.message);
  }
  return null;
}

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

  if (diff.includes(': any') || diff.includes('<any>')) {
    feedbackItems.push({
      nivel: '💡 Prática de Linguagem (TypeScript)',
      mensagem: 'Foi detectado o uso do tipo `any`. Para manter a segurança da aplicação, defina uma `interface` ou `type` explícito em `src/types/service.ts`.'
    });
  }

  if (diff.includes('@Autowired\n    private') || diff.includes('@Autowired private')) {
    feedbackItems.push({
      nivel: '💡 Conceito Spring Boot (DIP)',
      mensagem: 'Evite injetar dependências diretamente em atributos com `@Autowired`. Prefira **injeção via construtor**, o que facilita testes unitários e reforça a imutabilidade.'
    });
  }

  if (diff.includes('onClick') && diff.includes('<div')) {
    feedbackItems.push({
      nivel: '♿ Acessibilidade 50+ (WCAG AA)',
      mensagem: 'Evite usar `<div onClick={...}>`. Utilize a tag semântica `<button>` para garantir navegabilidade por teclado e leitura correta por tecnologias assistivas.'
    });
  }

  if (diff.includes('class ') && diff.includes('extends StatelessWidget') && !diff.includes('const ')) {
    feedbackItems.push({
      nivel: '📱 Prática Flutter / Dart',
      mensagem: 'Lembre-se de utilizar construtores `const` em Widgets sem estado para otimizar o consumo de memória e a performance da árvore de renderização.'
    });
  }

  // 3. Tentar obter a análise profunda do Gemini
  const geminiAnalysis = await callGemini(diff);

  // 4. Montar Comentário de Parecer
  let reviewBody = `## 🤖 Parecer do Bot de Code Review Pedagógico - InformAju\n\n`;

  if (geminiAnalysis) {
    reviewBody += geminiAnalysis;
    reviewBody += `\n\n---\n### 🔍 Verificações Heurísticas de Conformidade:\n`;
    for (const item of feedbackItems) {
      reviewBody += `- **${item.nivel}:** ${item.mensagem}\n`;
    }
  } else {
    reviewBody += `Olá! Analisei as alterações propostas neste Pull Request com foco em **arquitetura, conceitos de engenharia e acessibilidade 50+**.\n\n`;
    reviewBody += `### 📋 Checklist de Qualidade:\n\n`;
    for (const item of feedbackItems) {
      reviewBody += `- **${item.nivel}:** ${item.mensagem}\n`;
    }
  }

  reviewBody += `\n---\n`;
  reviewBody += `> 📌 **Próximo Passo:** Após verificar os pontos acima e garantir que o CI está verde, o PR está pronto para a avaliação final e aprovação de **Gabriel Vacirca**!\n`;

  // 5. Publicar Comentário no Pull Request via GitHub API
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
