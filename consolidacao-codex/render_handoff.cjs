const fs = require('fs');
const path = require('path');
const sharp = require('C:/Users/marle/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/sharp');
const root=path.resolve('entrega/InformAju-handoff');
(async()=>{
for(const rel of ['identidade/previews/catalogo.svg','referencias/landing-page/composicao-1440.svg','referencias/landing-page/composicao-390.svg']) {
  const input=path.join(root,rel);
  await sharp(input).png().toFile(input.replace('.svg','.png'));
}
for(const name of fs.readdirSync(path.join(root,'identidade/svg'))) {
  await sharp(path.join(root,'identidade/svg',name)).resize({width:600}).png().toFile(path.join(root,'identidade/previews',name.replace('.svg','.png')));
}
console.log('Referências e 16 SVGs renderizados com sucesso.');
})();
