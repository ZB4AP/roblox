// Bouwt de toren. Zelfde seed = zelfde toren, bij iedereen.
export function rng(a) {
  return () => {
    a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
export const ZONE = 50; // meters per zone
const klem = (v, a, b) => Math.max(a, Math.min(b, v));

export function gat(a, b) {
  const dx = Math.max(0, Math.abs(a.x - b.x) - a.hx - b.hx);
  const dz = Math.max(0, Math.abs(a.z - b.z) - a.hz - b.hz);
  return Math.hypot(dx, dz);
}

export class Level {
  constructor(seed, pas) {
    this.r = rng(seed); this.pas = pas;
    this.blokken = [];
    this.munten = [];
    this.hoek = 0;
    this.sindsKloof = 0;
    this.vorigSoort = 'gewoon';
    this.zone = 0;
    this.voeg({ x: 10, y: 0, z: 0, hx: 3, hz: 3, soort: 'start' });
  }
  voeg(b) {
    b.idx = this.blokken.length;
    b.h = b.h || 0.9;
    b.bx = b.x; b.by = b.y; b.bz = b.z;
    b.dx = b.dy = b.dz = 0;
    if (this.pas) this.pas(b);
    this.blokken.push(b);
    return b;
  }
  tot(y) { while (this.blokken[this.blokken.length - 1].by < y) this.volgende(); }

  volgende() {
    const r = this.r, vorig = this.blokken[this.blokken.length - 1], n = this.blokken.length;
    const d = klem(vorig.by / 260, 0, 1);
    let soort = 'gewoon', gatDoel = 1.9 + 1.5 * d + r() * 0.9, stijg = 0.5 + r() * 0.9;
    const half = 1.65 - 0.6 * d + r() * 0.35;
    let hx = half, hz = half;

    const zoneNu = Math.floor((vorig.by + 2) / ZONE);
    this.sindsKloof++;
    if (this.naKlim) {                       // landing na een springkussen: ruim
      stijg = 4.6 + r(); gatDoel = 2.2; hx = hz = Math.max(half, 1.6); this.naKlim = false;
    } else if (zoneNu > this.zone) {
      this.zone = zoneNu; soort = 'plateau'; hx = hz = 3; gatDoel = 2.4;
    } else if ((n === 6 || this.sindsKloof > 8 + r() * 5) && this.vorigSoort === 'gewoon') {
      soort = 'kloof'; this.sindsKloof = 0;
      gatDoel = 6.8 + 1.4 * d; stijg = 0.8 + r() * 1.4; hx = hz = Math.max(half, 1.5);
      vorig.kristal = true; vorig.kristalTerug = true;
    } else if (n > 8 && this.vorigSoort === 'gewoon') {
      const k = r();
      if (k < 0.17) { soort = 'beweeg'; gatDoel = 1.7 + 0.7 * d; }
      else if (k < 0.34) soort = 'brokkel';
      else if (k < 0.45) { soort = 'veer'; hx = hz = 1.4; gatDoel = 2.2; this.naKlim = true; }
      else if (k < 0.56 && vorig.by > 35) { soort = 'klopper'; hx = hz = 2.3; gatDoel = 2.4; }
    }
    const straal = soort === 'plateau' ? 11 : 9.2 + r() * 1.9;
    const y = vorig.by + stijg;
    const b = { hx, hz, y, soort: soort === 'kloof' ? 'gewoon' : soort };
    let h = this.hoek + 0.05;
    for (;;) {
      b.x = Math.cos(h) * straal; b.z = Math.sin(h) * straal;
      if (gat(vorigBasis(vorig), b) >= gatDoel || h > this.hoek + 2) break;
      h += 0.012;
    }
    this.hoek = h;
    if (soort === 'beweeg') {
      const op = r() < 0.35;
      b.gaat = op ? { x: 0, y: 1, z: 0 } : { x: Math.cos(h), y: 0, z: Math.sin(h) };
      b.ampl = op ? 0.8 : 1.5; b.w = 1.3 + 0.6 * d + r() * 0.3; b.fase = r() * 6.28;
    }
    if (soort === 'klopper') { b.kw = 1.7 + d * 0.8; b.kfase = r() * 6.28; b.kh = h; }
    if (soort === 'gewoon' && r() < 0.05) b.kristal = true;
    this.voeg(b);
    if (soort === 'plateau') b.kristal = true;
    this.vorigSoort = soort === 'kloof' || soort === 'plateau' ? 'gewoon' : soort;

    if (soort !== 'kloof' && r() < 0.5) {
      const veer = vorig.soort === 'veer', boog = veer ? 2.6 : 1.5;
      for (let i = 1; i <= 3; i++) {
        const f = i / 4;
        this.munten.push({
          x: vorig.bx + (b.x - vorig.bx) * f, z: vorig.bz + (b.z - vorig.bz) * f,
          y: vorig.by + (b.y - vorig.by) * f + 0.9 + Math.sin(f * Math.PI) * boog,
        });
      }
    }
    return b;
  }
}
const vorigBasis = v => ({ x: v.bx, z: v.bz, hx: v.hx, hz: v.hz });
