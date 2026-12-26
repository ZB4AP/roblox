import * as THREE from 'three';
import { BEELDEN } from 'doelen';
const doos = new THREE.BoxGeometry(1, 1, 1);
export const UITERLIJK = [
  { naam: 'Kei', prijs: 0, huid: 0xf0a868, romp: 0x7a3fa0, been: 0x3d2457 },
  { naam: 'Mos', prijs: 60, huid: 0x9bd770, romp: 0x3f7d43, been: 0x27492a, op: 'plukje' },
  { naam: 'Koraal', prijs: 120, huid: 0xff9d8a, romp: 0xe0446a, been: 0x7c2146, op: 'hoorns' },
  { naam: 'Vonk', prijs: 200, huid: 0x3b4252, romp: 0xffb400, been: 0x242a36, op: 'antenne' },
  { naam: 'IJsje', prijs: 320, huid: 0xcff3ff, romp: 0x59b7e8, been: 0x2f6f9e, op: 'pet' },
  { naam: 'Lavakind', prijs: 480, huid: 0x3a2326, romp: 0xff5a2b, been: 0x261517, op: 'vlam' },
  { naam: 'Spook', prijs: 700, huid: 0xf4f0ff, romp: 0xa58bff, been: 0x5b46a8, op: 'halo' },
  { naam: 'Goudklomp', prijs: 1200, huid: 0xffdf6b, romp: 0xd99a00, been: 0x8a5a00, op: 'kroon' },
  // vrij te spelen met een prestatie
  { naam: 'Graniet', huid: 0xb9c2ca, romp: 0x5d6974, been: 0x3c454d, op: 'antenne' },
  { naam: 'Wolkenkind', huid: 0xffffff, romp: 0x9ad4ff, been: 0x5f9fd6, op: 'halo' },
  { naam: 'Kikker', huid: 0x6fdc6a, romp: 0xf2e35c, been: 0x2f8f4a, op: 'ogen' },
  { naam: 'Sterrenvorst', huid: 0x2b2358, romp: 0xffd34d, been: 0x181236, op: 'kroon' },
];
const gezichten = {};
function gezicht(kleur, steen) {
  const k = kleur + (steen ? 's' : ''); if (gezichten[k]) return gezichten[k];
  const c = document.createElement('canvas'); c.width = c.height = 64; const g = c.getContext('2d');
  const donker = new THREE.Color(kleur).getHSL({}).l < 0.35;
  g.fillStyle = '#' + new THREE.Color(kleur).getHexString(); g.fillRect(0, 0, 64, 64);
  g.fillStyle = steen ? '#59646e' : donker ? '#ffe9a8' : '#1c2733';
  if (steen) { g.fillRect(12, 28, 14, 4); g.fillRect(38, 28, 14, 4); g.fillRect(24, 44, 16, 6); }
  else { g.fillRect(14, 22, 10, 15); g.fillRect(40, 22, 10, 15); g.fillRect(22, 46, 20, 5); g.fillRect(18, 42, 5, 6); g.fillRect(41, 42, 5, 6); }
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.magFilter = THREE.NearestFilter;
  return gezichten[k] = t;
}
export function figuur(nr, { steen = false, geest = false, stijl = 0 } = {}) {
  const u = UITERLIJK[nr] || UITERLIJK[0], g = new THREE.Group();
  const opt = geest ? { transparent: true, opacity: 0.38, depthWrite: false } : {};
  const M = k => new THREE.MeshLambertMaterial({ color: k, ...opt });
  const sk = (BEELDEN[stijl] || BEELDEN[0]).k, kl = steen ? { huid: sk[0], romp: sk[1], been: sk[2] } : u;
  const huid = M(kl.huid), romp = M(kl.romp), been = M(kl.been), acc = M(steen ? 0x86929c : 0xffffff);
  const deel = (m, x, y, z, w, h, d, ouder = g) => { const o = new THREE.Mesh(doos, m); o.position.set(x, y, z); o.scale.set(w, h, d); ouder.add(o); return o; };
  const scharnier = (x, y, m, w, h) => { const s = new THREE.Group(); s.position.set(x, y, 0); deel(m, 0, -h / 2, 0, w, h, w * 1.05, s); g.add(s); return s; };
  g.benen = [scharnier(-0.17, 0.42, been, 0.28, 0.42), scharnier(0.17, 0.42, been, 0.28, 0.42)];
  deel(romp, 0, 0.68, 0, 0.66, 0.54, 0.42);
  const kern = deel(steen ? been : M(0x54f0ff), 0, 0.72, 0.21, 0.17, 0.17, 0.06); kern.rotation.z = Math.PI / 4; // het kristal
  g.armen = [scharnier(-0.44, 0.92, romp, 0.2, 0.5), scharnier(0.44, 0.92, romp, 0.2, 0.5)];
  const hoofd = new THREE.Group(); hoofd.position.y = 0.95; g.add(hoofd); g.hoofd = hoofd;
  const kop = new THREE.Mesh(doos, [huid, huid, huid, huid, new THREE.MeshLambertMaterial({ map: gezicht(kl.huid, steen), ...opt }), huid]);
  kop.position.y = 0.37; kop.scale.set(0.8, 0.74, 0.74); hoofd.add(kop);
  if (!steen) {
    const op = (k, ...a) => deel(M(k), ...a, hoofd);
    if (u.op === 'plukje') { op(0x3f7d43, 0, 0.86, 0, 0.12, 0.26, 0.12); op(0x5fae57, 0.12, 0.98, 0, 0.26, 0.1, 0.16); }
    if (u.op === 'hoorns') { for (const s of [-1, 1]) { op(0xfff1e0, 0.3 * s, 0.82, 0, 0.14, 0.2, 0.14); op(0xfff1e0, 0.38 * s, 0.98, 0, 0.1, 0.16, 0.1); } }
    if (u.op === 'antenne') { op(0x9aa5ae, 0, 0.9, 0, 0.06, 0.34, 0.06); op(0x5cf2ff, 0, 1.12, 0, 0.17, 0.17, 0.17); }
    if (u.op === 'pet') { op(0xff5fa2, 0, 0.8, 0, 0.84, 0.18, 0.78); op(0xff5fa2, 0, 0.74, 0.5, 0.7, 0.07, 0.34); }
    if (u.op === 'vlam') { op(0xff5a2b, 0, 0.84, 0, 0.5, 0.22, 0.4); op(0xffa31a, 0.05, 1, 0, 0.3, 0.2, 0.26); op(0xffe45c, -0.03, 1.15, 0, 0.14, 0.16, 0.14); }
    if (u.op === 'halo') { for (const [x, z, w, d] of [[0, 0.3, 0.7, 0.1], [0, -0.3, 0.7, 0.1], [0.3, 0, 0.1, 0.5], [-0.3, 0, 0.1, 0.5]]) op(0xffe45c, x, 1.0, z, w, 0.08, d); }
    if (u.op === 'ogen') for (const s of [-1, 1]) { op(0x6fdc6a, 0.24 * s, 0.84, 0.1, 0.26, 0.24, 0.26); op(0x14222e, 0.24 * s, 0.87, 0.24, 0.12, 0.12, 0.04); }
    if (u.op === 'kroon') { op(0xffb400, 0, 0.82, 0, 0.7, 0.18, 0.64); for (const x of [-0.28, 0, 0.28]) op(0xffb400, x, 0.98, 0.26, 0.13, 0.18, 0.1); op(0xe0446a, 0, 0.83, 0.33, 0.12, 0.1, 0.04); }
  }
  g.materialen = [huid, romp, been, acc];
  return g;
}
export function loopstand(g, fase, snelheid, lucht) {
  const z = lucht ? 0 : Math.sin(fase) * Math.min(1, snelheid / 6) * 0.95;
  g.benen[0].rotation.x = lucht ? 0.5 : z; g.benen[1].rotation.x = lucht ? -0.4 : -z;
  g.armen[0].rotation.x = lucht ? -2.6 : -z; g.armen[1].rotation.x = lucht ? -2.6 : z;
  g.hoofd.rotation.z = lucht ? 0 : Math.sin(fase) * 0.04;
}
