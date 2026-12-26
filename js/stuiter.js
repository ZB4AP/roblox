// Stuiter: vanzelf springen, alleen links en rechts sturen, helemaal rond de toren.
import { rng } from 'level';
import { aanpasser } from 'doelen';
import { Sim, HB, HOOG, G } from 'sim';
export const R = 10, HUP = 17, SUPER = 30, VAART = 9.5;

export class StuiterLevel {
  constructor(seed, pas) {
    this.pas = pas; this.r = rng(seed ^ 0x5bd1e995); this.blokken = []; this.munten = []; this.hoek = 0; this.y = 0;
    this.voeg({ x: R, y: 0, z: 0, hx: 3, hz: 3, soort: 'start', hoofd: true });
  }
  voeg(b) { b.idx = this.blokken.length; b.h = b.h || 0.6; b.bx = b.x; b.by = b.y; b.bz = b.z; b.dx = b.dy = b.dz = 0; if (this.pas) this.pas(b); this.blokken.push(b); return b; }
  tot(y) { while (this.y < y) this.volgende(); }
  volgende() {
    const r = this.r, d = Math.min(1, this.y / 300), y = this.y + 2.1 + 0.95 * d + r() * 0.45;
    this.hoek += (r() * 2 - 1) * (0.28 + 0.27 * d);
    const half = 1.4 - 0.45 * d, rij = [];
    const zoneNu = Math.floor((y + 2) / 50), plateau = zoneNu > Math.floor((this.y + 2) / 50);
    const maak = (h, yy, hoofd) => {
      const k = r(), b = { x: Math.cos(h) * R, z: Math.sin(h) * R, y: yy, hx: half, hz: half, soort: 'gewoon', hoofd };
      if (hoofd && plateau) { b.soort = 'plateau'; b.hx = b.hz = 2.4; b.kristal = true; return rij.push(b); }
      if (yy > 8) {
        if (k < 0.16 + 0.14 * d) { b.soort = 'beweeg'; b.gaat = { x: -Math.sin(h), y: 0, z: Math.cos(h) }; b.ampl = 1.4 + r(); b.w = 1.1 + 0.7 * d + r() * 0.3; b.fase = r() * 6.28; }
        else if (k < 0.34 + 0.2 * d) b.soort = 'brokkel';
        else if (k < 0.41 + 0.2 * d) { b.soort = 'veer'; b.hx = b.hz = 1.2; }
        else if (!hoofd && yy > 55 && k < 0.6 + 0.2 * d) { b.soort = 'klopper'; b.kw = 1.8 + d * 0.8; b.kfase = r() * 6.28; b.kh = h; }
      }
      if ((b.soort === 'gewoon' || b.soort === 'brokkel') && r() < (hoofd ? 0.06 : 0.16)) b.kristal = true;
      else if (b.soort === 'gewoon' && r() < 0.36) for (let i = 0; i < 3; i++) this.munten.push({ x: b.x, z: b.z, y: yy + 1.7 + i * 0.85 });
      rij.push(b);
    };
    maak(this.hoek, y, true);
    for (const s of [2.1, 4.2]) if (r() < 0.92 - 0.35 * d) maak(this.hoek + s + (r() - 0.5) * 1.1, y - r() * 1.2, false);
    rij.sort((a, b) => a.y - b.y).forEach(b => this.voeg(b));
    this.y = y;
  }
}

export class Stuiter extends Sim {
  constructor(seed, beelden, opties = {}) { super(new StuiterLevel(seed, aanpasser(opties)), beelden, opties); this.lava = -6; this.sinds = 0; this.top = 0; }
  stap(dt, inv) {
    if (this.dood) return;
    const p = this.p, L = this.level;
    if (!this.begonnen) { if (inv.x || inv.z || inv.spring || inv.versteen) { this.begonnen = true; p.vy = HUP; p.grond = false; this.meld('spring'); } else return; }
    this.t += dt; const t = this.t; L.tot(p.y + 60);
    for (const b of L.blokken) {
      if (b.by > p.y + 60) break; if (b.weg || b.y < p.y - 30) continue;
      if (b.gaat) { const s = Math.sin(t * b.w + b.fase) * b.ampl; b.x = b.bx + b.gaat.x * s; b.z = b.bz + b.gaat.z * s; }
      if (b.breekt && t > b.breekt) { b.weg = true; this.meld('breekt', { blok: b }); }
    }
    for (const b of this.beelden) if (b.breekt && !b.weg && t > b.breekt) { b.weg = true; this.meld('breekt', { blok: b }); }

    // sturen langs de toren
    p.verdoofd -= dt; const a = Math.atan2(p.z, p.x), tx = -Math.sin(a), tz = Math.cos(a);
    const wens = p.verdoofd > 0 ? 0 : (inv.x * tx + inv.z * tz) * VAART + (this.o.wind || 0) * Math.sin(t * 0.55), nu = p.va || 0, acc = 60 * dt;
    p.va = Math.abs(wens - nu) < acc ? wens : nu + Math.sign(wens - nu) * acc;
    const na = a + p.va * dt / R; p.x = Math.cos(na) * R; p.z = Math.sin(na) * R; p.vx = tx * p.va; p.vz = tz * p.va;
    if (Math.abs(p.va) > 1) p.kijk = Math.atan2(p.vx, p.vz);
    if (inv.versteen) this.versteen();

    const oud = p.y; p.vy = Math.max(-26, p.vy - G * dt); p.y += p.vy * dt; p.grond = false;
    if (p.vy <= 0) {
      let op = null; for (const b of this.vast()) if (oud >= b.y - 0.02 && p.y <= b.y && Math.abs(p.x - b.x) < b.hx + HB * 0.8 && Math.abs(p.z - b.z) < b.hz + HB * 0.8 && (!op || b.y > op.y)) op = b;
      if (op) this.stuit(op);
    }
    this.top = Math.max(this.top, p.y); this.pak();
    if (!this.zonderLava) {
      this.lava = Math.max(this.lava + Math.min(1.6, 0.2 + t * 0.008) * dt, this.hoogte - 8.5, this.top - 17); // nooit boven blokken waar je na een springkussen nog op kunt landen
      if (p.y < this.lava + 0.15) { this.dood = true; this.meld('dood'); }
    }
  }
  stuit(b) {
    const p = this.p; p.y = b.y; p.vy = b.soort === 'veer' ? SUPER : HUP;
    if (b.soort === 'veer') { b.veerde = this.t; this.meld('veer', { blok: b }); } else this.meld('spring');
    if (b.soort === 'brokkel') { b.breekt = this.t + 0.12; }
    if (b.soort === 'beeld' && !b.breekt) { b.breekt = this.t + 0.12; this.vreemd++; this.meld('beeld', { blok: b }); }
    if (b.y > this.hoogte + 0.01) {
      this.hoogte = b.y; if (b.idx > this.maxIdx) this.maxIdx = b.idx;
      this.vaart++; this.besteVaart = Math.max(this.besteVaart, this.vaart); this.laatste = this.t;
      const zone = Math.floor((b.y + 2) / 50); this.meld('verder', { blok: b, vaart: this.vaart });
      if (zone > (this.zone || 0)) { this.zone = zone; this.meld('zone', { nr: zone }); }
    } else if (this.vaart) { this.vaart = 0; this.meld('vaartweg'); }
  }
  versteen() {
    const p = this.p; if (this.steen < 1) return this.meld('leeg');
    this.steen--; this.gebruikt++; const b = { x: p.x, y: p.y + HOOG, z: p.z, hx: 0.6, hz: 0.6, h: HOOG, soort: 'eigen', idx: -1, dx: 0, dy: 0, dz: 0, kijk: p.kijk };
    this.eigen.push(b); p.y = b.y; p.vy = HUP; this.meld('versteen', { blok: b });
  }
}
