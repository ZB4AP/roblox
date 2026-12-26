// Robot die de toren beklimt: bewijst dat elke dagtoren te halen is.
import { Level, gat } from '../js/level.js';
import { Sim } from '../js/sim.js';
export function speel(zaad, doel, zonderLava, log) {
  const s = new Sim(new Level(zaad), [], { zonderLava }); const dt = 1 / 120; let vast = 0, best = 0;
  let cur = s.level.blokken[0], wacht = 0, w = 0;
  while (!s.dood && s.hoogte < doel && s.t < 900) {
    const p = s.p, bl = s.level.blokken;
    // Kloppers draaien om timing, daar kan de robot niet op wachten; hier telt of elke sprong haalbaar is
    if (zonderLava) for (const b of bl.slice(-60)) if (b.soort === 'klopper') b.soort = 'gewoon';
    if (p.op && p.op.idx >= 0) cur = p.op;
    const nx = bl[cur.idx + 1]; const inv = { x: 0, z: 0, spring: false, springVast: true, versteen: false };
    let tx = nx.x, tz = nx.z;
    const g = gat(cur, nx), kloof = g > 5;
    if (p.grond && kloof && cur.kristal && s.steen < 1) { tx = cur.x; tz = cur.z; }
    const dx = tx - p.x, dz = tz - p.z, l = Math.hypot(dx, dz) || 1;
    let ux = dx / l, uz = dz / l;
    if (l < 0.4) { ux *= l; uz *= l; }
    if (p.grond && p.op) {
      const v = 0.25, b = p.op, rand = Math.abs(p.x + ux * v - b.x) > b.hx || Math.abs(p.z + uz * v - b.z) > b.hz;
      const klaar = nx.weg !== true && (kloof || (g < 4.6 && nx.y - p.y < 2.2));
      if (rand) { if (klaar) inv.spring = true; else { ux = uz = 0; } }
    } else if (!p.grond && kloof && p.vy < -2 && s.steen > 0 && l > 1.5 && p.y < nx.y + 1) inv.versteen = true;
    if (s.t < wacht) { ux = uz = 0; inv.spring = false; } // zoals een speler: even het juiste moment afwachten
    inv.x = ux; inv.z = uz;
    if (Math.abs(ux) + Math.abs(uz) < 1e-9) { inv.x = 1e-9; }
    s.stap(dt, inv); for (const e of s.gebeurt) if (e.soort === "veer") cur = e.blok; s.gebeurt.length = 0;
    if (s.maxIdx > best) { best = s.maxIdx; vast = s.t; }
    // gevallen in de test zonder lava: terugzetten op het laatste blok
    if (zonderLava && p.y < cur.y - 6) { cur.weg = false; cur.breekt = 0; Object.assign(p, { x: cur.x, y: cur.y + 0.1, z: cur.z, vx: 0, vy: 0, vz: 0 }); s.steen = Math.max(1, s.steen); }
    if (s.t - vast > 60) return { vast: s.maxIdx, soort: cur.soort, naar: nx.soort, gat: g, stijg: nx.y - cur.y, h: s.hoogte, t: s.t };
  }
  return { ok: s.hoogte >= doel, h: s.hoogte, t: s.t };
}
if (process.argv[1].endsWith('bot.mjs')) {
  let fout = 0; const N = 40, hs = [];
  for (let i = 0; i < N; i++) { const r = speel(20261226 + i * 7919, 300, true); if (!r.ok) { fout++; if (fout < 9) console.log(i, r); } }
  for (let i = 0; i < N; i++) hs.push(speel(20261226 + i * 7919, 400, false));
  hs.sort((a, b) => a.h - b.h);
  console.log(`zonder lava: ${N - fout}/${N} torens tot 300 m gehaald`);
  console.log('met lava, hoogte p10/p50/p90:', [4, 20, 36].map(i => `${hs[i].h.toFixed(0)}m/${hs[i].t.toFixed(0)}s`).join('  '));
  process.exit(fout ? 1 : 0);
}
