// Résume coverage/lcov.info (hors fichiers générés) : total, par dossier, plus gros trous, fichiers à 0 %.
// Usage : node tool/coverage_summary.mjs [coverage/lcov.info]  (après flutter test --coverage)
// Limite : flutter ne liste que les fichiers chargés par au moins un test.
import fs from 'node:fs';

const lines = fs.readFileSync(process.argv[2] ?? 'coverage/lcov.info', 'utf8').split('\n');
const rows = [];
let file = null;
let total = 0;
let hit = 0;
for (const l of lines) {
  if (l.startsWith('SF:')) {
    file = l.slice(3).replaceAll('\\', '/');
    total = hit = 0;
  } else if (l.startsWith('LF:')) total = Number(l.slice(3));
  else if (l.startsWith('LH:')) hit = Number(l.slice(3));
  else if (l === 'end_of_record') rows.push({ file, total, hit });
}

const pct = (h, t) => `${((100 * h) / t).toFixed(0)}%`;
const own = rows.filter((r) => !/\.(g|freezed)\.dart$/.test(r.file) && r.total > 0);
const sum = own.reduce((a, r) => [a[0] + r.total, a[1] + r.hit], [0, 0]);
console.log(`${own.length} fichiers, ${sum[0]} lignes, couverture ${((100 * sum[1]) / sum[0]).toFixed(1)} %`);

const groups = {};
for (const r of own) {
  const depth = r.file.startsWith('lib/features') ? 4 : 2;
  const key = r.file.split('/').slice(0, depth).join('/');
  groups[key] ??= [0, 0];
  groups[key][0] += r.total;
  groups[key][1] += r.hit;
}
console.log('\n--- par dossier');
for (const [k, v] of Object.entries(groups).sort()) {
  console.log(k.padEnd(44), pct(v[1], v[0]).padStart(4), String(v[0]).padStart(6));
}

console.log('\n--- 25 plus gros trous (lignes non couvertes)');
own
  .map((r) => ({ ...r, miss: r.total - r.hit }))
  .sort((a, b) => b.miss - a.miss)
  .slice(0, 25)
  .forEach((r) => console.log(String(r.miss).padStart(5), pct(r.hit, r.total).padStart(4), r.file));

console.log('\n--- fichiers à 0 %');
own.filter((r) => r.hit === 0).forEach((r) => console.log(String(r.total).padStart(5), r.file));
