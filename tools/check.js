// Static checks: Lua 5.1 syntax of every file, files listed in the .toc
// exist, and every language defines the same keys as English while the code
// uses only keys English defines. Usage:  node tools/check.js
const fs = require('fs');
const path = require('path');
const luaparse = require('luaparse');

const ROOT = path.resolve(__dirname, '..', 'SpeedMeter');
let problems = 0;
const fail = (msg) => { console.log(msg); problems++; };

function walk(dir) {
  return fs.readdirSync(dir, { withFileTypes: true }).flatMap((e) => {
    const p = path.join(dir, e.name);
    return e.isDirectory() ? walk(p) : p.endsWith('.lua') ? [p] : [];
  });
}

const files = walk(ROOT);
for (const file of files) {
  const src = fs.readFileSync(file, 'utf8');
  if (src.charCodeAt(0) === 0xfeff) fail(`BOM at the start of ${path.relative(ROOT, file)}`);
  try {
    luaparse.parse(src, { luaVersion: '5.1' });
  } catch (e) {
    fail(`syntax: ${path.relative(ROOT, file)}: ${e.message}`);
  }
}

const toc = fs.readFileSync(path.join(ROOT, 'SpeedMeter.toc'), 'utf8')
  .split(/\r?\n/).map((l) => l.trim()).filter((l) => l && !l.startsWith('#'));
for (const f of toc) if (!fs.existsSync(path.join(ROOT, ...f.split('\\')))) fail(`listed in .toc but missing: ${f}`);
for (const file of files) {
  const rel = path.relative(ROOT, file).split(path.sep).join('\\');
  if (!toc.includes(rel)) fail(`not listed in .toc: ${rel}`);
}

const keysOf = (code) => new Set([...fs.readFileSync(path.join(ROOT, 'Locale', `${code}.lua`), 'utf8')
  .matchAll(/^\s*([A-Z][A-Z0-9_]*)\s*=/gm)].map((m) => m[1]));
const en = keysOf('enUS');
for (const code of ['esMX', 'ptBR']) {
  const keys = keysOf(code);
  for (const k of en) if (!keys.has(k)) fail(`not translated (${code}): ${k}`);
  for (const k of keys) if (!en.has(k)) fail(`extra key in ${code}: ${k}`);
}

const used = new Set();
for (const file of files) {
  if (file.includes(`${path.sep}Locale${path.sep}`)) continue;
  const src = fs.readFileSync(file, 'utf8');
  for (const m of src.matchAll(/\bL\.([A-Z][A-Z0-9_]*)/g)) used.add(m[1]);
  for (const m of src.matchAll(/"(MODE_[A-Z]+)"/g)) used.add(m[1]);
}
for (const k of used) if (!en.has(k)) fail(`used but not in English: ${k}`);
for (const k of en) if (!used.has(k)) console.log(`(unused key: ${k})`);

console.log(`${files.length} Lua files, ${en.size} keys, ${problems} problem(s).`);
process.exit(problems ? 1 : 0);
