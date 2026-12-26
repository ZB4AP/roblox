// node --import ./test/lader.mjs test/stuiter.mjs
import { Stuiter } from 'stuiter';
let ok = 0, hs = [];
for (const lava of [false, true]) for (let i = 0; i < 40; i++) {
  const s = new Stuiter(20261226 + i * 7919, [], { zonderLava: !lava }), doel = lava ? 500 : 300; let laatst = 0, tv = 0, van = s.level.blokken[0];
  while (!s.dood && s.hoogte < doel && s.t - tv < 40) {
    const p = s.p, na = s.level.blokken.find(b => b.hoofd && !b.weg && b.by > van.by + 0.1) || van;
    let da = Math.atan2(na.z, na.x) - Math.atan2(p.z, p.x); da = Math.atan2(Math.sin(da), Math.cos(da)); const a = Math.atan2(p.z, p.x), u = Math.max(-1, Math.min(1, da * 8)) || 1e-9;
    s.stap(1 / 120, { x: -Math.sin(a) * u, z: Math.cos(a) * u });
    for (const e of s.gebeurt) if (e.soort === 'verder' || e.soort === 'veer') van = e.blok; s.gebeurt.length = 0;
    if (!lava && p.y < van.y - 9) { van.weg = false; van.breekt = 0; p.x = van.x; p.z = van.z; p.y = van.y + 0.5; p.vy = 0; }
    if (s.hoogte > laatst) { laatst = s.hoogte; tv = s.t; }
  }
  if (!lava) { if (s.hoogte >= doel) ok++; else console.log('vast', i, s.hoogte, van.soort, van.idx); } else hs.push([s.hoogte, s.t]);
}
hs.sort((a, b) => a[0] - b[0]); console.log(`Stuiter: ${ok}/40 torens tot 300 m; met lava p10/p50/p90 ${[4, 20, 36].map(i => hs[i].map(Math.round).join('m/') + 's').join('  ')}`);
process.exit(ok === 40 ? 0 : 1);
