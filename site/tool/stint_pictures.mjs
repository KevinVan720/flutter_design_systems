// Takes the home page's pictures of Stint, one in each look: site/assets/stint-<look>.webp. Run it on a build whose Stint
// has changed, then build the site again.
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium
//   python3 site/tool/serve.py &
//   node site/tool/stint_pictures.mjs [--base URL] [--looks a,b]
//
// Each is the Today page in a 1200 × 800 window, in light mode, in the look's own style.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {addressOf, camera, chosen, options, site} from './pictures.mjs';

const {values: args} = parseArgs({options});

const {still, close} = await camera();
for (const [id] of chosen(args)) {
  const {webp} = await still(addressOf(id, 'theme=light', args), {width: 1200, height: 800});
  const file = new URL(`assets/stint-${id}.webp`, site);
  fs.writeFileSync(file, Buffer.from(webp, 'base64'));
  console.log(`${id}: ${Math.round(fs.statSync(file).size / 1024)} KB`);
}
await close();
