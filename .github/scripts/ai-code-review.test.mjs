import test from 'node:test';
import assert from 'node:assert/strict';
import {
  LIMITE_CARACTERES_DIFF,
  extrairCaminhoDoBlocoDiff,
  dividirBlocosDiff,
  ehArquivoPrioritario,
  priorizarDiffParaReview,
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
