// node --import ./test/lader.mjs test/uitdagingen.mjs : zijn drie sterren haalbaar voor een robot?
import { UITDAGINGEN, sterrenVoor, aanpasser } from 'doelen';
import { Stuiter } from 'stuiter'; import { Sim } from 'sim'; import { Level, gat } from 'level';
UITDAGINGEN.forEach((u, n) => {
  const seed = 7000 + n * 131, o = u.opties; let best = 0;
  for (let poging = 0; poging < 12; poging++) {
    let s, van, cur; const S = u.spel === 'stuiter';
    s = S ? new Stuiter(seed, [], o) : new Sim(new Level(seed, aanpasser(o)), [], o); van = cur = s.level.blokken[0]; const wacht = poging * 0.21; let echt = 0;
    while (!s.dood && s.t < 400) { const p = s.p, bl = s.level.blokken; let inv = { x: 0, z: 0, springVast: true };
      if (S) { const na = bl.find(b => b.hoofd && !b.weg && b.by > van.by + 0.1); let da = Math.atan2(na.z, na.x) - Math.atan2(p.z, p.x); da = Math.atan2(Math.sin(da), Math.cos(da)); const a = Math.atan2(p.z, p.x), U = Math.max(-1, Math.min(1, da * (8 - poging * 0.4))) || 1e-9; inv.x = -Math.sin(a) * U; inv.z = Math.cos(a) * U; }
      else { if (p.op && p.op.idx >= 0) cur = p.op; const nx = bl[cur.idx + 1], dx = nx.x - p.x, dz = nx.z - p.z, l = Math.hypot(dx, dz) || 1, g = gat(cur, nx), kl = g > 5; let ux = dx / l, uz = dz / l; if (l < .4) { ux *= l; uz *= l; }
        const bij = bl.slice(Math.max(0, cur.idx - 1), cur.idx + 3).some(b => b.soort === 'klopper') && ((s.t + wacht) % 1.9) < wacht % 1.2;
        if (p.grond && p.op) { const b = p.op, rand = Math.abs(p.x + ux * .25 - b.x) > b.hx || Math.abs(p.z + uz * .25 - b.z) > b.hz; if (rand) { if (!bij && (kl || (g < 4.6 && nx.y - p.y < 2.2))) inv.spring = true; else ux = uz = 0; } } else if (kl && p.vy < -2 && s.steen > 0 && l > 1.5 && p.y < nx.y + 1) inv.versteen = true;
        inv.x = ux || 1e-9; inv.z = uz; }
      s.stap(1 / 120, inv); for (const e of s.gebeurt) { if (e.soort === 'veer') cur = van = e.blok; if (e.soort === 'verder') van = e.blok; } s.gebeurt.length = 0; }
    best = Math.max(best, u.meet === 'munten' ? s.munten : s.hoogte);
  }
  console.log(u.titel.padEnd(18), Math.round(best), u.doelen.join('/'), '*'.repeat(sterrenVoor(u, best)));
});
