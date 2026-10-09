from pathlib import Path
import json,hashlib,zipfile,xml.etree.ElementTree as ET
from PIL import Image
R=Path('entrega/InformAju-handoff').resolve()
ns={'s':'http://www.w3.org/2000/svg'}
files=sorted((R/'identidade/svg').glob('*.svg'))
assert len(files)==16
geometries=[]
for p in files:
    doc=ET.parse(p).getroot()
    assert len(doc.attrib['viewBox'].split())==4
    assert float(doc.attrib['viewBox'].split()[2])>0
    for el in doc.iter():
        assert el.tag.split('}')[-1] not in ['image','script','text','foreignObject']
        assert all('href' not in k for k in el.attrib)
    groups=[e for e in doc.iter() if e.attrib.get('data-geometry')=='informaju-simbolo-v1']
    if groups:geometries.append([e.attrib['d'] for e in groups[0].iter() if 'd' in e.attrib])
    preview=R/'identidade/previews'/p.with_suffix('.png').name
    with Image.open(preview) as im:im.verify()
assert len(geometries)==15
assert all(g==geometries[0] for g in geometries)
sources={
'referencias/originais/01-prancha-identidade-1B2.png':r'C:\Users\marle\AppData\Local\Temp\codex-file-preview-EhbtA1\image(20260929-163210).png',
'referencias/originais/02-referencia-simbolo-completo.png':r'C:\Users\marle\AppData\Local\Temp\codex-file-preview-Fuj0ts\image(20260929-162542).png',
'referencias/originais/03-referencia-icone-pequeno.png':r'C:\Users\marle\AppData\Local\Temp\codex-file-preview-j1PjfO\image(20260929-163253).png',
'referencias/originais/04-detalhe-risco-prioritario.png':r'C:\Users\marle\AppData\Local\Temp\codex-file-preview-cswset\image(20260929-163458).png',
'referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png':r'C:\Users\marle\AppData\Local\Temp\codex-clipboard-4a899263-61fb-4f57-8587-0d75f09d71f0.png'}
for rel,p in sources.items():assert (R/rel).read_bytes()==Path(p).read_bytes()
assert not list((R/'referencias/landing-page').glob('composicao-*'))
for p in R.rglob('*.md'):
    s=p.read_text(encoding='utf-8')
    assert '\ufffd' not in s,p
for rel in ['PROMPT-MASTER.md','PENDENCIAS.md','especificacoes/CONTEUDO.md']:
    assert '[Política de governança — conteúdo pendente de definição]' in (R/rel).read_text(encoding='utf-8')
(R/'VERIFICACAO.md').write_text('''# Verificação da entrega

Realizada em 29/09/2026.

- 16 arquivos SVG analisados como XML e renderizados em PNG sem erro.
- Os 15 arquivos que contêm o símbolo compartilham exatamente os mesmos comandos de contorno. O 16º é o wordmark isolado.
- Nenhum SVG de identidade depende de fonte, imagem raster embutida, script ou referência externa.
- ViewBoxes válidos; previews PNG íntegros.
- Catálogo renderizado inspecionado visualmente; suavização dos contornos revisada para reduzir o serrilhado da origem raster.
- Cinco imagens de referência conferidas byte a byte contra os arquivos recebidos: quatro de identidade e uma de landing page.
- Prancha da LP enviada na última mensagem definida como referência principal; composições reconstruídas anteriormente removidas do pacote.
- Placeholder literal de governança presente no Prompt Master, nas pendências e na especificação de conteúdo.
- Documentos lidos como UTF-8 e sem caracteres de substituição.
- Manifesto SHA-256 gerado para conferir integridade. O próprio manifesto é excluído de sua lista.
- ZIP verificado por leitura, integridade CRC e comparação de conteúdo com os arquivos de origem.

## Limites desta verificação

Os SVGs são reconstruções das imagens, não o master vetorial original. A uniformidade entre variantes foi verificada; equivalência matemática ao master ausente não pode ser certificada.

A imagem da LP corta as regiões inferiores; nenhuma aprovação de layout/copy ausente foi inventada. Não há código React neste pacote, portanto nenhum build ou teste de aplicativo é alegado. O Prompt Master exige essas verificações ao chat de desenvolvimento.
''',encoding='utf-8')
manifest={p.relative_to(R).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(R.rglob('*')) if p.is_file() and p.name!='manifesto-sha256.json'}
(R/'manifesto-sha256.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
out=R.parent/'InformAju-handoff.zip'
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for p in sorted(R.rglob('*')):
        if p.is_file():z.write(p,Path(R.name)/p.relative_to(R))
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
    for rel,h in manifest.items():assert hashlib.sha256(z.read(R.name+'/'+rel)).hexdigest()==h
print(json.dumps({'zip':str(out),'files':len(manifest)+1,'bytes':out.stat().st_size,'svg':len(files),'status':'verified'},ensure_ascii=False))
