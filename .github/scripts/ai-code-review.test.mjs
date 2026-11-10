import test from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import {
  LIMITE_CARACTERES_DIFF,
  extrairCaminhoDoBlocoDiff,
  dividirBlocosDiff,
  ehArquivoPrioritario,
  priorizarDiffParaReview,
  ehExecucaoDiretaCli,
  executarAnaliseHeuristica,
  montarComentarioReview,
  callGemini,
  runReview,
} from './ai-code-review.js';

function gerarBlocoDiff(caminho, tamanhoCorpo = 120, caminhoAnterior = caminho) {
  const cabecalho = `diff --git a/${caminhoAnterior} b/${caminho}\nindex 1111111..2222222 100644\n--- a/${caminhoAnterior}\n+++ b/${caminho}\n@@ -1,1 +1,1 @@\n`;
  return `${cabecalho}+${'x'.repeat(tamanhoCorpo)}\n`;
}

test('extrairCaminhoDoBlocoDiff extrai caminho padrao, com aspas/espacos e renomeacoes', () => {
  assert.equal(
    extrairCaminhoDoBlocoDiff(gerarBlocoDiff('backend/src/A.java', 10)),
    'backend/src/A.java',
  );
  assert.equal(
    extrairCaminhoDoBlocoDiff('diff --git "a/mobile/Minha Tela.dart" "b/mobile/Minha Tela.dart"\n+ok\n'),
    'mobile/Minha Tela.dart',
  );
  assert.equal(
    extrairCaminhoDoBlocoDiff(gerarBlocoDiff('mobile/lib/tela.dart', 10, 'docs/rascunho.md')),
    'mobile/lib/tela.dart',
  );
  assert.equal(extrairCaminhoDoBlocoDiff('texto sem cabecalho'), '');
});

test('dividirBlocosDiff separa somente em cabecalhos coluna-0 e ignora linhas de hunk com diff --git', () => {
  const blocoDocsComLiteral =
    'diff --git a/docs/plano.md b/docs/plano.md\n@@ -1,2 +1,3 @@\n+Exemplo:\n+diff --git a/fake/a.js b/fake/a.js\n linha final\n';
  const blocoBackend = gerarBlocoDiff('backend/src/Servico.java', 20);
  const blocos = dividirBlocosDiff(`${blocoDocsComLiteral}${blocoBackend}`);

  assert.equal(blocos.length, 2);
  assert.equal(blocos[0], blocoDocsComLiteral);
  assert.equal(blocos[1], blocoBackend);
});

test('ehArquivoPrioritario reconhece exatamente as cinco pastas prioritarias', () => {
  for (const caminho of [
    'backend/src/App.java',
    'frontend-web/src/App.tsx',
    'mobile/lib/main.dart',
    'scripts/db/seed.sql',
    '.github/scripts/ai-code-review.js',
  ]) {
    assert.equal(ehArquivoPrioritario(caminho), true);
  }
  for (const caminho of ['docs/plano.md', 'README.md', 'docs/backend/nota.md']) {
    assert.equal(ehArquivoPrioritario(caminho), false);
  }
});

test('priorizarDiffParaReview mantem backend e frontend-web intactos quando docs excede 55.000 chars', () => {
  const blocoDocsGrande = gerarBlocoDiff('docs/superpowers/plans/plano-extenso.md', 55500);
  const blocoBackend = gerarBlocoDiff('backend/src/CatalogoController.java', 800);
  const blocoWeb = gerarBlocoDiff('frontend-web/src/App.tsx', 600);
  const diffCompleto = `${blocoDocsGrande}${blocoBackend}${blocoWeb}`;

  const resultado = priorizarDiffParaReview(diffCompleto, LIMITE_CARACTERES_DIFF);

  assert.ok(resultado.length <= 50000);
  assert.ok(resultado.includes(blocoBackend));
  assert.ok(resultado.includes(blocoWeb));
  assert.ok(resultado.indexOf('backend/src/CatalogoController.java') < resultado.indexOf('frontend-web/src/App.tsx'));
  assert.ok(resultado.indexOf('frontend-web/src/App.tsx') < resultado.indexOf('docs/superpowers/plans/plano-extenso.md'));
});

test('priorizarDiffParaReview preserva ordem relativa dos grupos e respeita limites extremos', () => {
  const b1 = gerarBlocoDiff('README.md', 20);
  const b2 = gerarBlocoDiff('mobile/lib/a.dart', 20);
  const b3 = gerarBlocoDiff('docs/guia.md', 20);
  const b4 = gerarBlocoDiff('scripts/db/init.sql', 20);
  const reordenado = priorizarDiffParaReview(`${b1}${b2}${b3}${b4}`, 50000);

  const posMobile = reordenado.indexOf('mobile/lib/a.dart');
  const posScripts = reordenado.indexOf('scripts/db/init.sql');
  const posReadme = reordenado.indexOf('README.md');
  const posDocs = reordenado.indexOf('docs/guia.md');

  assert.ok(posMobile < posScripts);
  assert.ok(posScripts < posReadme);
  assert.ok(posReadme < posDocs);

  assert.equal(priorizarDiffParaReview('', 50000), '');
  assert.equal(priorizarDiffParaReview(null, 50000), '');
  assert.equal(priorizarDiffParaReview(b2, 0), '');
  assert.equal(priorizarDiffParaReview(b2, -10), '');
  assert.equal(priorizarDiffParaReview(gerarBlocoDiff('backend/a.java', 500), 100).length, 100);
});

test('ehExecucaoDiretaCli distingue importacao em teste de execucao direta do script', () => {
  const metaUrl = new URL('./ai-code-review.js', import.meta.url).href;
  assert.equal(ehExecucaoDiretaCli(undefined, metaUrl), false);
  assert.equal(ehExecucaoDiretaCli(path.resolve('.github/scripts/ai-code-review.test.mjs'), metaUrl), false);
  assert.equal(ehExecucaoDiretaCli(path.resolve('.github/scripts/ai-code-review.js'), metaUrl), true);
});

test('executarAnaliseHeuristica detecta ausencia de testes e alertas de linguagem/arquitetura', () => {
  const diffComProblemas = [
    gerarBlocoDiff('frontend-web/src/App.tsx', 10),
    '+let x: any = 1;\n+<div onClick={() => {}} />\n',
    gerarBlocoDiff('backend/src/Controller.java', 10),
    '+@Autowired private Repo repo;\n',
    gerarBlocoDiff('mobile/lib/Widget.dart', 10),
    '+class Foo extends StatelessWidget {}\n',
  ].join('');

  const itens = executarAnaliseHeuristica(diffComProblemas);
  const niveis = itens.map((i) => i.nivel);

  assert.ok(niveis.includes('⚠️ Atenção (TDD)'));
  assert.ok(niveis.includes('💡 Prática de Linguagem (TypeScript)'));
  assert.ok(niveis.includes('💡 Conceito Spring Boot (DIP)'));
  assert.ok(niveis.includes('♿ Acessibilidade 50+ (WCAG AA)'));
  assert.ok(niveis.includes('📱 Prática Flutter / Dart'));

  const diffComTeste = gerarBlocoDiff('backend/src/ServicoTest.java', 10);
  const itensComTeste = executarAnaliseHeuristica(diffComTeste);
  assert.equal(itensComTeste[0].nivel, '✅ Testes (TDD)');
});

test('callGemini envia diff priorizado dentro do limite e nao vaza chave no parecer', async () => {
  const blocoDocs = gerarBlocoDiff('docs/superpowers/plans/plano.md', 55500);
  const blocoBackend = gerarBlocoDiff('backend/src/X.java', 300);
  const chamadas = [];
  const logs = [];

  const fetchFake = async (url, init) => {
    chamadas.push({ url, init });
    if (url.includes('/v1beta/models?')) {
      return {
        ok: true,
        async json() {
          return { models: [{ name: 'models/gemini-2.5-flash' }] };
        },
      };
    }
    return {
      ok: true,
      async json() {
        return {
          candidates: [{ content: { parts: [{ text: 'Parecer tecnico simulado' }] } }],
        };
      },
    };
  };

  const parecer = await callGemini(`${blocoDocs}${blocoBackend}`, {
    apiKey: 'segredo-nao-vazar',
    fetchImpl: fetchFake,
    logger: { log: (m) => logs.push(m), warn: (m) => logs.push(m), error: (m) => logs.push(m) },
  });

  assert.ok(parecer.includes('Parecer tecnico simulado'));
  assert.equal(parecer.includes('segredo-nao-vazar'), false);
  assert.equal(logs.some((l) => String(l).includes('segredo-nao-vazar')), false);

  const chamadaGenerate = chamadas.find((c) => c.url.includes(':generateContent'));
  assert.ok(chamadaGenerate);
  const bodyPayload = JSON.parse(chamadaGenerate.init.body);
  const promptEnviado = bodyPayload.contents[0].parts[0].text;

  assert.ok(promptEnviado.includes('backend/src/X.java'));
  const trechoDiff = promptEnviado.split('```diff\n')[1].split('\n```')[0];
  assert.ok(trechoDiff.length <= LIMITE_CARACTERES_DIFF);
});

test('runReview degrada graciosamente sem tokens e publica no GitHub quando configurado', async () => {
  const blocoBackend = gerarBlocoDiff('backend/src/ControllerTest.java', 50);
  let chamadasFetchOffline = 0;
  const logsOffline = [];

  const reviewOffline = await runReview({
    env: {},
    execSyncImpl: () => blocoBackend,
    fetchImpl: async () => {
      chamadasFetchOffline++;
      throw new Error('Nao deveria chamar rede sem tokens');
    },
    logger: { log: (m) => logsOffline.push(m), warn: () => {}, error: () => {} },
  });

  assert.equal(chamadasFetchOffline, 0);
  assert.ok(reviewOffline.includes('Checklist de Qualidade'));
  assert.ok(logsOffline.some((m) => String(m).includes('Checklist de Qualidade')));

  const requisicoes = [];
  const fetchOnline = async (url, init) => {
    requisicoes.push({ url, init });
    if (url.includes('/v1beta/models?')) {
      return { ok: true, async json() { return { models: [{ name: 'models/gemini-2.5-flash' }] }; } };
    }
    if (url.includes(':generateContent')) {
      return {
        ok: true,
        async json() { return { candidates: [{ content: { parts: [{ text: 'Codigo aprovado' }] } }] }; },
      };
    }
    return { ok: true, async text() { return 'ok'; } };
  };

  const reviewOnline = await runReview({
    env: {
      GITHUB_TOKEN: 'gh-tok',
      GEMINI_API_KEY: 'gem-tok',
      PR_NUMBER: '21',
      GITHUB_REPOSITORY: 'GabrielVacirca/informaju-mvp',
    },
    execSyncImpl: () => blocoBackend,
    fetchImpl: fetchOnline,
    logger: { log: () => {}, warn: () => {}, error: () => {} },
  });

  const postPr = requisicoes.find(
    (r) => r.url === 'https://api.github.com/repos/GabrielVacirca/informaju-mvp/issues/21/comments',
  );
  assert.ok(postPr);
  assert.equal(postPr.init.method, 'POST');
  assert.equal(postPr.init.headers.Authorization, 'Bearer gh-tok');
  assert.ok(reviewOnline.includes('Codigo aprovado'));
  assert.ok(reviewOnline.includes('Verificações Heurísticas de Conformidade'));
  assert.equal(
    montarComentarioReview({ geminiAnalysis: null, feedbackItems: [] }).includes('Checklist de Qualidade'),
    true,
  );
});
