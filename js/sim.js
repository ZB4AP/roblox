// Spelregels en natuurkunde, los van het beeld (draait ook in node voor de test).
export const HB = 0.4, HOOG = 1.7, G = 34, SPRING = 13.2, LOOP = 8, VEER = 23, MAXSTEEN = 3;
export const PILAAR = 6;

export class Sim {
  constructor(level, beelden = [], opties = {}) {
    this.level = level; level.tot(60);
    this.t = 0; this.begonnen = false; this.dood = false;
    this.lava = -9; this.zonderLava = !!opties.zonderLava; this.o = opties;
    this.g = G * (opties.zwaar || 1); this.maxSteen = opties.maxSteen || MAXSTEEN; this.lavaX = opties.lavaX || 1;
    this.p = { x: 10, y: 0, z: 0, vx: 0, vy: 0, vz: 0, kijk: Math.PI / 2, grond: true, op: level.blokken[0], coyote: 0, buffer: 0, verdoofd: 0, veerT: 0 };
    this.steen = 1; this.hoogte = 0; this.maxIdx = 0; this.laatste = -9; this.vaart = 0; this.besteVaart = 0;
    this.munten = 0; this.gebruikt = 0; this.vreemd = 0;
    this.eigen = [];
    this.beelden = beelden.map(b => ({ x: b.x, y: b.y + HOOG, z: b.z, hx: 0.6, hz: 0.6, h: HOOG, soort: 'beeld', naam: b.naam, idx: -1, dx: 0, dy: 0, dz: 0 }));
    this.gebeurt = [];
  }
  *vast() {
    const y = this.p.y, bl = this.level.blokken;
    for (let i = Math.max(0, this.eerste || 0); i < bl.length; i++) {
      const b = bl[i];
      if (b.by > y + 14) break;
      if (!b.weg && b.y > y - 14) yield b;
    }
    for (const b of this.beelden) if (!b.weg && Math.abs(b.y - y) < 14) yield b;
    for (const b of this.eigen) if (Math.abs(b.y - y) < 14) yield b;
  }
  raakt(b, x, y, z) {
    return Math.abs(x - b.x) < b.hx + HB && Math.abs(z - b.z) < b.hz + HB && y < b.y - 1e-4 && y + HOOG > b.y - b.h;
  }
  meld(soort, extra) { this.gebeurt.push({ soort, ...extra }); }

  stap(dt, inv) {
    if (this.dood) return;
    const p = this.p, L = this.level;
    if (!this.begonnen) { if (inv.x || inv.z || inv.spring || inv.versteen) this.begonnen = true; else return; }
    this.t += dt; const t = this.t;
    L.tot(p.y + 60);

    // blokken die bewegen of vallen
    for (const b of L.blokken) {
      if (b.weg && t > b.terug && !this.raakt(b, p.x, p.y, p.z)) b.weg = false; // brokkelblok groeit terug
      if (b.weg || b.y < p.y - 40) continue;
      if (b.by > p.y + 60) break;
      if (b.gaat) {
        const s = Math.sin(t * b.w + b.fase) * b.ampl, ox = b.x, oy = b.y, oz = b.z;
        b.x = b.bx + b.gaat.x * s; b.y = b.by + b.gaat.y * s; b.z = b.bz + b.gaat.z * s;
        b.dx = b.x - ox; b.dy = b.y - oy; b.dz = b.z - oz;
      }
      if (b.breekt && t > b.breekt) { b.weg = true; b.terug = t + 3; b.breekt = 0; this.meld('breekt', { blok: b }); }
      if (b.kristalOp && b.kristalTerug && t > b.kristalOp + 2.5) b.kristalOp = 0;
    }
    for (const b of this.beelden) if (b.breekt && !b.weg && t > b.breekt) { b.weg = true; this.meld('breekt', { blok: b }); }

    if (p.op && p.grond && !p.op.weg) { p.x += p.op.dx; p.z += p.op.dz; p.y += p.op.dy; }

    // lopen
    p.verdoofd -= dt;
    const stuur = p.verdoofd > 0 ? 0 : 1, acc = (p.grond ? 75 : 48) * dt * (stuur || 0.1);
    const wx = inv.x * LOOP * stuur, wz = inv.z * LOOP * stuur, ax = wx - p.vx, az = wz - p.vz, al = Math.hypot(ax, az);
    if (al > acc) { p.vx += ax / al * acc; p.vz += az / al * acc; } else { p.vx = wx; p.vz = wz; }
    if (Math.hypot(inv.x, inv.z) > 0.1) p.kijk = Math.atan2(inv.x, inv.z);

    // springen, met een beetje vergeving
    p.coyote = p.grond ? 0.11 : p.coyote - dt;
    p.buffer = inv.spring ? 0.13 : p.buffer - dt;
    p.veerT -= dt;
    if (p.buffer > 0 && p.coyote > 0) {
      p.vy = SPRING; p.grond = false; p.op = null; p.buffer = p.coyote = 0; p.knip = true; this.meld('spring');
    }
    if (p.knip && !inv.springVast && p.vy > 5) { p.vy = 5; p.knip = false; }

    // verstenen
    if (inv.versteen) this.versteen();

    p.vy = Math.max(-30, p.vy - this.g * dt);
    const vorigY = p.y, wasGrond = p.grond;
    // horizontaal, per as
    for (const as of ['x', 'z']) {
      p[as] += p['v' + as] * dt;
      for (const b of this.vast()) {
        if (!this.raakt(b, p.x, p.y, p.z)) continue;
        if (p.y >= b.y - 0.5 && p.vy <= 4) { p.y = b.y; p.vy = Math.max(p.vy, 0); continue; }
        const kant = p[as] >= b[as] ? 1 : -1;
        if (Math.abs(p[as] - b[as]) < (as === 'x' ? b.hx : b.hz) * 0.5) continue; // zit er middenin: y lost het op
        p[as] = b[as] + kant * ((as === 'x' ? b.hx : b.hz) + HB + 1e-4); p['v' + as] = 0;
      }
    }
    const rr = Math.hypot(p.x, p.z);
    if (rr < PILAAR + HB) { const f = (PILAAR + HB) / rr; p.x *= f; p.z *= f; }

    // verticaal
    p.y += p.vy * dt; p.grond = false; let op = null;
    for (const b of this.vast()) {
      if (!this.raakt(b, p.x, p.y, p.z)) continue;
      if (p.vy <= 0 && (vorigY >= b.y - 0.45 || p.y > b.y - 0.45)) { p.y = b.y; op = b; }
      else if (p.vy > 0 && p.y + HOOG - (b.y - b.h) < 0.6) { p.y = b.y - b.h - HOOG - 1e-3; p.vy = 0; }
    }
    if (op) this.landt(op, wasGrond); else p.op = null;

    this.pak();
    if (p.grond && p.y > this.hoogte) this.hoogte = p.y;
    if (this.vaart && t - this.laatste > 2.2) { this.vaart = 0; this.meld('vaartweg'); }

    // lava: rustig begin, daarna steeds sneller; blijft nooit ver achter
    if (!this.zonderLava) {
      const v = Math.min(1.75, 0.45 + t * 0.0075) * this.lavaX;
      this.lava = Math.max(this.lava + v * dt, this.hoogte - 24);
      if (p.y < this.lava + 0.15) { this.dood = true; this.meld('dood'); }
    }
  }
  landt(b, was) {
    const p = this.p, val = p.vy;
    p.grond = true; p.vy = 0; p.knip = false;
    if (b.soort === 'veer' && p.veerT <= 0) {
      p.vy = VEER; p.grond = false; p.veerT = 0.2; p.coyote = -1; b.veerde = this.t; this.meld('veer', { blok: b });
    }
    if (p.op !== b) {
      if (b.soort === 'brokkel' && !b.breekt) { b.breekt = this.t + 0.95; this.meld('kraak', { blok: b }); }
      if (b.soort === 'beeld' && !b.breekt) { b.breekt = this.t + 1.6; this.vreemd++; this.meld('beeld', { blok: b }); }
      if (b.idx > this.maxIdx) {
        this.maxIdx = b.idx;
        this.vaart = this.t - this.laatste < 2.2 ? this.vaart + 1 : 1;
        this.besteVaart = Math.max(this.besteVaart, this.vaart);
        this.laatste = this.t;
        this.meld('verder', { blok: b, vaart: this.vaart });
        if (b.soort === 'plateau') this.meld('zone', { nr: Math.round(b.by / 50) });
      } else if (!was && val < -6) this.meld('land', { val });
    }
    p.op = p.grond ? b : null;
  }
  versteen() {
    const p = this.p;
    if (this.steen < 1) return this.meld('leeg');
    const top = p.y + HOOG;
    for (const b of this.vast()) if (this.raakt(b, p.x, top, p.z)) return this.meld('leeg');
    this.steen--; this.gebruikt++;
    const b = { x: p.x, y: top, z: p.z, hx: 0.6, hz: 0.6, h: HOOG, soort: 'eigen', idx: -1, dx: 0, dy: 0, dz: 0, kijk: p.kijk };
    this.eigen.push(b);
    p.y = top; p.vy = SPRING; p.grond = false; p.op = null; p.knip = false; p.coyote = -1; p.buffer = 0;
    this.meld('versteen', { blok: b });
  }
  get muntWaarde() { return 1 + Math.min(2, Math.floor(this.vaart / 8)); }
  pak() {
    const p = this.p, cy = p.y + 0.9;
    for (const m of this.level.munten) {
      if (m.weg || Math.abs(m.y - cy) > 1.5) continue;
      if (Math.hypot(m.x - p.x, m.y - cy, m.z - p.z) < 1.15) { m.weg = true; this.munten += this.muntWaarde; this.meld('munt', { m, n: this.muntWaarde }); }
    }
    for (const b of this.vast()) {
      if (b.kristal && !b.kristalOp && Math.hypot(b.x - p.x, b.y + 1 - cy, b.z - p.z) < 1.35 && (this.steen < this.maxSteen || !b.kristalTerug)) {
        b.kristalOp = this.t;
        if (this.steen < this.maxSteen) this.steen++; else this.munten += 5;
        this.meld('kristal', { blok: b });
      }
      if (b.soort === 'klopper' && p.verdoofd < -0.4) {
        const k = klopper(b, this.t), dx = p.x - k.x, dz = p.z - k.z;
        if (Math.hypot(dx, cy - k.y, dz) < 1.2) {
          const l = Math.hypot(dx, dz) || 1;
          p.vx = dx / l * 9; p.vz = dz / l * 9; p.vy = 7; p.grond = false; p.op = null; p.verdoofd = 0.35; this.meld('klop');
        }
      }
    }
  }
}
export function klopper(b, t) {
  const s = Math.sin(t * b.kw + b.kfase) * 3.4;
  return { x: b.x + Math.cos(b.kh) * s, y: b.y + 0.75, z: b.z + Math.sin(b.kh) * s };
}
