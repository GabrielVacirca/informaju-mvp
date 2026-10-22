from pathlib import Path
import sys, json, shutil, hashlib, zipfile, textwrap, html
sys.path.insert(0,str(Path('.handoff-tools').resolve()))
import cv2
import numpy as np
from PIL import Image

ROOT=Path('entrega/InformAju-handoff').resolve()
for d in ['identidade/svg','identidade/previews','referencias/originais','referencias/landing-page','especificacoes']:
    (ROOT/d).mkdir(parents=True,exist_ok=True)
sources={
'01-prancha-identidade-1B2.png':r'C:\Users\marle\AppData\Local\Temp\codex-file-preview-EhbtA1\image(20260929-163210).png',
'02-referencia-simbolo-completo.png':r'C:\Users\marle\AppData\Local\Temp\codex-file-preview-Fuj0ts\image(20260929-162542).png',
'03-referencia-icone-pequeno.png':r'C:\Users\marle\AppData\Local\Temp\codex-file-preview-j1PjfO\image(20260929-163253).png',
'04-detalhe-risco-prioritario.png':r'C:\Users\marle\AppData\Local\Temp\codex-file-preview-cswset\image(20260929-163458).png'}
for name,p in sources.items(): shutil.copy2(p,ROOT/'referencias/originais'/name)

def trace(mask,sigma=.4):
    ys,xs=np.where(mask>0); x,y,w,h=xs.min(),ys.min(),xs.max()-xs.min()+1,ys.max()-ys.min()+1
    a=cv2.resize(mask[y:y+h,x:x+w],None,fx=6,fy=6,interpolation=cv2.INTER_CUBIC)
    a=cv2.GaussianBlur(a,(0,0),sigma*6)
    contours,_=cv2.findContours((a>127).astype('uint8'),cv2.RETR_LIST,cv2.CHAIN_APPROX_SIMPLE)
    paths=[]
    for c in contours:
        if cv2.contourArea(c)<12:continue
        pts=cv2.approxPolyDP(c,2.5,True)[:,0,:]/6
        mid=(pts[-1]+pts[0])/2
        d=f'M{mid[0]:.3f},{mid[1]:.3f}'
        for i,p in enumerate(pts):
            m=(p+pts[(i+1)%len(pts)])/2
            d+=f' Q{p[0]:.3f},{p[1]:.3f} {m[0]:.3f},{m[1]:.3f}'
        paths.append(d+' Z')
    return ' '.join(paths),int(w),int(h)

icon=np.array(Image.open(sources['02-referencia-simbolo-completo.png']).convert('RGB'))
mask=np.zeros(icon.shape[:2],np.uint8)
mask[25:95,20:100]=np.where(np.min(icon[25:95,20:100],axis=2)>190,255,0)
symbol,sw,sh=trace(mask,.75)
board=np.array(Image.open(sources['01-prancha-identidade-1B2.png']).convert('RGB'))
crop=board[91:158,773:1053]
mask=np.where((crop[:,:,0]<100)&(crop[:,:,1]<165),255,0).astype('uint8')
word,ww,wh=trace(mask)
symbol_group=f'<g data-geometry="informaju-simbolo-v1" transform="scale({100/sw:.7f})"><path fill-rule="evenodd" d="{symbol}"/></g>'
word_group=f'<g data-geometry="informaju-wordmark-1B2" transform="scale({183/ww:.7f})"><path fill-rule="evenodd" d="{word}"/></g>'
SYMBOL_H=sh*100/sw

def svg(w,h,body,title):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" role="img" aria-labelledby="title"><title id="title">{html.escape(title)}</title>{body}</svg>'
def sym(color):return f'<g fill="{color}">{symbol_group}</g>'
def logo(color='#0B6B6B',wordcolor='#084F4F'):
    return sym(color)+f'<g fill="{wordcolor}" transform="translate(111 {(SYMBOL_H-wh*183/ww)/2:.5f})">{word_group}</g>'

assets=[]
def save(name,w,h,body):
    (ROOT/'identidade/svg'/name).write_text(svg(w,h,body,'InformAju — '+name[:-4]),encoding='utf-8')
    assets.append(name)
for variant,c,wc in [('principal','#0B6B6B','#084F4F'),('branca','#FFFFFF','#FFFFFF'),('preta','#000000','#000000'),('cinza','#888888','#888888')]:
    save('informaju-horizontal-'+variant+'.svg',294,round(SYMBOL_H,5),logo(c,wc))
    save('informaju-simbolo-'+variant+'.svg',100,round(SYMBOL_H,5),sym(c))
    body=f'<g transform="translate(41.5 0)">{sym(c)}</g><g transform="translate(0 {SYMBOL_H+15:.5f})" fill="{wc}">{word_group}</g>'
    save('informaju-vertical-'+variant+'.svg',183,round(SYMBOL_H+15+wh*183/ww,5),body)
for variant,bg,c in [('escuro','#084F4F','#FFFFFF'),('claro','#F6F9F8','#0B6B6B')]:
    body=f'<rect width="128" height="128" rx="25" fill="{bg}"/><g transform="translate(24 {(128-SYMBOL_H*.8)/2:.5f}) scale(.8)">{sym(c)}</g>'
    save('informaju-icone-'+variant+'.svg',128,128,body)
save('informaju-favicon.svg',128,128,f'<rect width="128" height="128" rx="25" fill="#084F4F"/><g transform="translate(24 {(128-SYMBOL_H*.8)/2:.5f}) scale(.8)">{sym("#FFFFFF")}</g>')
save('informaju-wordmark-principal.svg',183,round(wh*183/ww,5),f'<g fill="#084F4F">{word_group}</g>')

palette={'teal-principal':'#0B6B6B','teal-claro':'#3BB3AD','teal-suave':'#E6F3F1','teal-escuro':'#084F4F','coral':'#FF7A5C','neutro-claro':'#F6F9F8','neutro-escuro':'#1F2933','superficie-landing':'#F7FAF9','branco':'#FFFFFF'}
(ROOT/'identidade/tokens.json').write_text(json.dumps({'colors':palette,'fontFamily':'Source Sans 3','status':'Cores da prancha; superfície landing do chat. Medidas não são tokens congelados.'},ensure_ascii=False,indent=2),encoding='utf-8')
(ROOT/'identidade/tokens.css').write_text(':root {\n'+''.join(f'  --informaju-{k}: {v};\n' for k,v in palette.items())+'  --informaju-font-family: "Source Sans 3", sans-serif;\n}\n',encoding='utf-8')

# A review sheet; the raster references are retained separately and unchanged.
sheet='<rect width="1200" height="1100" fill="#F7FAF9"/>'
def text(x,y,s,size=20,color='#084F4F',weight=400):
    return f'<text x="{x}" y="{y}" font-family="Arial, sans-serif" font-size="{size}" fill="{color}" font-weight="{weight}">{html.escape(s)}</text>'
sheet+=text(50,60,'InformAju / biblioteca vetorial',34,weight=700)+text(50,96,'Reconstrução a partir das imagens • um único desenho do símbolo',20)
for i,n in enumerate(assets):
    x=50+(i%4)*285;y=140+(i//4)*220
    dark='branca' in n
    bg='#084F4F' if dark else '#FFFFFF'
    sheet+=f'<rect x="{x}" y="{y}" width="265" height="174" rx="8" fill="{bg}"/>'
    import xml.etree.ElementTree as ET
    root=ET.fromstring((ROOT/'identidade/svg'/n).read_text())
    aw,ah=map(float,root.attrib['viewBox'].split()[2:])
    factor=min(225/aw,118/ah)
    inner=(ROOT/'identidade/svg'/n).read_text().split('</title>')[1].rsplit('</svg>',1)[0]
    sheet+=f'<g transform="translate({x+(265-aw*factor)/2} {y+(174-ah*factor)/2}) scale({factor})">{inner}</g>'
    sheet+=text(x,y+198,n.replace('informaju-','').replace('.svg',''),14)
(ROOT/'identidade/previews/catalogo.svg').write_text(svg(1200,1100,sheet,'Catálogo dos SVGs InformAju'),encoding='utf-8')

# Documentary composition references, not recovered approved screens.
sections=[
('Problema','Quando as respostas estão espalhadas...','descobrir o próximo passo também fica mais difícil.','registrado'),
('O Guia Confiável','Encontrar. Compreender. Confiar.','Encontrar uma informação é apenas o começo. O InformAju busca tornar mais claro o caminho entre aquilo que você precisa e o próximo passo.','registrado'),
('Como funciona','Da necessidade ao próximo passo.','Necessidade → encontrar/orientar → compreender o que fazer → conferir a fonte e seguir o próximo passo.','título sugerido'),
('Confiança e fontes','Informações com fontes identificadas.','Mostrar a origem das informações e facilitar o acesso às fontes correspondentes ou oficiais, quando aplicável.','texto de apoio sugerido'),
('Para quem é','Pessoas 50+ em Sergipe, com foco inicial em Aracaju.','Diferentes níveis de experiência e autonomia digital.','registrado'),
('Sobre o InformAju','Informação + Aju','Um projeto com origem em Aracaju que busca promover maior autonomia no acesso a serviços locais e governamentais.','texto de apoio sugerido'),
('Projeto e governança','Um projeto em construção.','[Responsáveis/líderes — dados pendentes de confirmação]\n[Política de governança — conteúdo pendente de definição]','título sugerido'),
('CTA final','Conheça o funcionamento do projeto.','Ver como funciona ↓','sugestão de redação')]

def lines(s,width,size):
    out=[]
    for paragraph in s.split('\n'):
        out.extend(textwrap.wrap(paragraph,max(12,int(width/(size*.51))),break_long_words=False) or [''])
    return out
def block(x,y,s,width,size=22,color='#1F2933',weight=400):
    ls=lines(s,width,size)
    return ''.join(text(x,y+i*size*1.4,l,size,color,weight) for i,l in enumerate(ls)),len(ls)*size*1.4
def landing(mobile=False):
    W=390 if mobile else 1440;pad=20 if mobile else 120;cw=W-2*pad
    b=f'<rect width="{W}" height="12000" fill="#FFFFFF"/>'
    b+=text(pad,32,'REFERÊNCIA RECONSTRUÍDA',13,weight=700)
    note='Baseada nas decisões do chat; não é a prancha V2 original.'
    t,hh=block(pad,58,note,cw,14);b+=t;y=75+hh
    b+=f'<g transform="translate({pad} {y}) scale(.62)">{logo()}</g>'
    if not mobile:b+=text(700,y+36,'Como funciona     Para quem é     Sobre     Projeto',18)
    else:b+=text(333,y+32,'☰',22)
    y+=90; heroH=530 if mobile else 490
    b+=f'<rect y="{y}" width="{W}" height="{heroH}" fill="#F7FAF9"/>'
    top=y+70
    for s in ['Encontre o serviço que precisa.','Entenda como resolver.']:
        t,hh=block(pad,top,s,cw if mobile else 1000,38 if mobile else 56,'#084F4F',700);b+=t;top+=hh
    top+=28
    t,hh=block(pad,top,'[Texto de apoio do Hero aprovado anteriormente — recuperar redação exata]',cw if mobile else 660,18,'#56616A');b+=t;top+=hh+36
    b+=text(pad,top,'Ver como funciona ↓',20,'#0B6B6B',700)
    y+=heroH
    for idx,(label,title,body,status) in enumerate(sections):
        h1=32 if mobile else 40
        headingW=cw if mobile else 1000
        bh=len(lines(title,headingW,h1))*h1*1.4
        contentW=cw if mobile else 740
        ph=len(lines(body,contentW,20))*28
        extra=(630 if mobile else 310) if label=='O Guia Confiável' else 0
        H=130+bh+ph+extra+(30 if mobile else 20)
        bg='#F7FAF9' if idx%2 else '#FFFFFF'
        b+=f'<rect y="{y}" width="{W}" height="{H}" fill="{bg}"/>'
        b+=text(pad,y+44,label.upper(),14,'#0B6B6B',700)
        t,_=block(pad,y+90,title,headingW,h1,'#084F4F',700);b+=t
        t,_=block(pad,y+90+bh+20,body,contentW,20);b+=t
        if label=='O Guia Confiável':
            py=y+90+bh+ph+70
            pillars=[('Encontrar','Ajudar a localizar informações e serviços relacionados à sua necessidade.'),('Compreender','Apresentar orientações de forma mais clara e organizada.'),('Confiar','Identificar as fontes para que você saiba de onde vêm as informações.')]
            for j,(pt,pb) in enumerate(pillars):
                px=pad if mobile else pad+j*410
                yy=py+j*145 if mobile else py
                b+=text(px,yy,pt,24,'#084F4F',700)
                t,_=block(px,yy+36,pb,cw if mobile else 320,18);b+=t
            ay=py+(470 if mobile else 190)
            t,_=block(pad if mobile else 700,ay,'O resultado que buscamos: mais autonomia para você seguir adiante.',cw if mobile else 620,24,'#084F4F',700);b+=t
        y+=H
    b+=f'<rect y="{y}" width="{W}" height="150" fill="#084F4F"/>'
    b+=f'<g transform="translate({pad} {y+35}) scale(.55)">{logo("#FFFFFF","#FFFFFF")}</g>'
    b+=text(pad,y+119,'Sem links institucionais não confirmados.',14,'#FFFFFF')
    return svg(W,round(y+150),b,'Referência documental da landing page — '+str(W)+'px')
for mob in [False,True]:
    (ROOT/f'referencias/landing-page/composicao-{390 if mob else 1440}.svg').write_text(landing(mob),encoding='utf-8')

(ROOT/'identidade/geometria.json').write_text(json.dumps({'symbolPath':symbol,'symbolOriginalBox':[sw,sh],'wordmarkPath':word,'wordmarkOriginalBox':[ww,wh],'method':'Contornos do símbolo completo e wordmark rasterizados, com suavização subpixel; uma geometria compartilhada em todas as variantes.','status':'reconstrucao-vetorial-nao-master-original'},ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps({'output':str(ROOT),'assets':len(assets),'symbol':[sw,sh],'wordmark':[ww,wh]},ensure_ascii=False))
