import * as THREE from 'three';
import { rng } from 'level';
import { klopper } from 'sim';
import { figuur } from 'figuur';

export const ZONES = [
  { naam: 'De tuin', lucht: [0x3aa7e0, 0xbfeaf5], top: 0x7bd14f, lijf: 0x9a6a43, pilaar: 0xc9bfa8 },
  { naam: 'Het rif', lucht: [0x0f8f9e, 0xffc9a3], top: 0xff8f7a, lijf: 0xa8405e, pilaar: 0xe6cdb5 },
  { naam: 'De honingraat', lucht: [0xe09a1f, 0xfff0b8], top: 0xffcf3f, lijf: 0xa85a12, pilaar: 0xe0a94a },
  { naam: 'De ijswand', lucht: [0x5b8fd8, 0xe8f6ff], top: 0xf4fcff, lijf: 0x6fb0db, pilaar: 0xa9cbe6 },
  { naam: 'De avondmarkt', lucht: [0x3b2a7a, 0xff9e6b], top: 0xffc24a, lijf: 0x8a3f73, pilaar: 0x7a5a9a },
  { naam: 'Het paddenstoelenbos', lucht: [0x12403f, 0x7fd0a8], top: 0xe8463c, lijf: 0xf3e6cf, pilaar: 0x4f7a5c },
  { naam: 'De neonmijn', lucht: [0x101a3d, 0x2b4d8f], top: 0x3df0c2, lijf: 0x2a3f7d, pilaar: 0x31406e },
  { naam: 'Boven de wolken', lucht: [0x05060f, 0x3d2c66], top: 0xe7ddff, lijf: 0x6b5aa8, pilaar: 0x4a3f75 },
];
export const zoneVan = y => ZONES[Math.min(ZONES.length - 1, Math.max(0, Math.floor((y + 2) / 50)))];
const doos = new THREE.BoxGeometry(1, 1, 1), kleurtje = new THREE.Color(), M4 = new THREE.Matrix4(), Q0 = new THREE.Quaternion(), V1 = new THREE.Vector3(), V2 = new THREE.Vector3();

export function label(tekst, { kleur = '#fff', rand = '#14222e', groot = 0.55 } = {}) {
  const c = document.createElement('canvas'), g = c.getContext('2d'), f = '700 44px Rubik, sans-serif';
  g.font = f; const w = Math.ceil(g.measureText(tekst).width) + 28; c.width = w; c.height = 64;
  g.font = f; g.textBaseline = 'middle'; g.lineJoin = 'round'; g.lineWidth = 10; g.strokeStyle = rand; g.strokeText(tekst, 14, 34); g.fillStyle = kleur; g.fillText(tekst, 14, 34);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace;
  const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: t, transparent: true, depthWrite: false }));
  s.scale.set(groot * w / 64, groot, 1); return s;
}

export class Wereld {
  constructor(scene) {
    this.scene = scene; this.groep = new THREE.Group(); scene.add(this.groep);
    this.mat = new Map(); this.mesh = new Map();
    this.hemi = new THREE.HemisphereLight(0xffffff, 0xff8855, 1.5); scene.add(this.hemi);
    this.zon = new THREE.DirectionalLight(0xfff3dc, 2.1); this.zon.position.set(0.7, 1, 0.35); scene.add(this.zon);
    scene.fog = new THREE.Fog(0xffffff, 32, 95);

    this.lucht = new THREE.Mesh(new THREE.SphereGeometry(180, 16, 12), new THREE.ShaderMaterial({
      side: THREE.BackSide, depthWrite: false, fog: false, uniforms: { a: { value: new THREE.Color() }, b: { value: new THREE.Color() } },
      vertexShader: 'varying float h; void main(){ h=normalize(position).y; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }',
      fragmentShader: 'uniform vec3 a,b; varying float h; void main(){ gl_FragColor=vec4(mix(b,a,smoothstep(-.12,.55,h)),1.); \n#include <colorspace_fragment>\n }',
    })); this.lucht.renderOrder = -1; scene.add(this.lucht);

    this.lavaU = { t: { value: 0 }, f: { value: new THREE.Color() } };
    this.lava = new THREE.Mesh(new THREE.CircleGeometry(120, 40), new THREE.ShaderMaterial({
      uniforms: this.lavaU,
      vertexShader: 'varying vec2 p; void main(){ p=(modelMatrix*vec4(position,1.)).xz; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }',
      fragmentShader: `uniform float t; uniform vec3 f; varying vec2 p;
        float h(vec2 c){ return fract(sin(dot(c,vec2(127.1,311.7)))*43758.5453); }
        void main(){ vec2 c=floor(p/2.4); vec2 q=fract(p/2.4); float n=h(c); float g=.5+.5*sin(t*(.8+n*1.6)+n*40.);
          float rand=step(.025,min(min(q.x,q.y),min(1.-q.x,1.-q.y)));
          vec3 k=mix(vec3(.80,.13,.03),vec3(1.,.36,.06),g); k=mix(k,vec3(1.,.66,.16),smoothstep(.9,1.,g)*.8); k=mix(vec3(1.,.5,.1),k,rand);
          gl_FragColor=vec4(mix(k,f,smoothstep(38.,110.,length(p))),1.); \n#include <colorspace_fragment>\n }`,
    })); this.lava.rotation.x = -Math.PI / 2; scene.add(this.lava);

    // pilaar: ringen van losse blokken die meeschuiven
    this.RIJ = 62; this.PER = 14;
    this.pilaar = new THREE.InstancedMesh(doos, new THREE.MeshLambertMaterial(), this.RIJ * this.PER); this.pilaar.frustumCulled = false; scene.add(this.pilaar);
    this.pilaarBasis = null;
    // wolken van blokjes
    this.NW = 70; this.wolk = new THREE.InstancedMesh(doos, new THREE.MeshLambertMaterial({ transparent: true, opacity: 0.85 }), this.NW); this.wolk.frustumCulled = false; scene.add(this.wolk);
    this.muntMesh = new THREE.InstancedMesh(new THREE.CylinderGeometry(0.34, 0.34, 0.11, 8).rotateX(Math.PI / 2), new THREE.MeshLambertMaterial({ color: 0xffc93c, emissive: 0x8a5200 }), 160); this.muntMesh.frustumCulled = false; scene.add(this.muntMesh);
    // deeltjes
    this.ND = 260; this.deel = Array.from({ length: this.ND }, () => ({ leven: 0 })); this.dn = 0;
    this.deelMesh = new THREE.InstancedMesh(doos, new THREE.MeshBasicMaterial(), this.ND); this.deelMesh.frustumCulled = false; scene.add(this.deelMesh);
    for (let i = 0; i < this.ND; i++) this.deelMesh.setColorAt(i, kleurtje.set(0xffffff));
    // schaduw onder de speler: laat zien waar je landt
    this.schaduw = new THREE.Mesh(new THREE.CircleGeometry(0.55, 16).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ color: 0x0b1720, transparent: true, opacity: 0.42, depthWrite: false })); scene.add(this.schaduw);
    this.kristalGeo = new THREE.OctahedronGeometry(0.42); this.bolGeo = new THREE.IcosahedronGeometry(0.75, 0);
    this.ringen = [];
  }
  m(k, extra) { const s = k + (extra ? 'e' : ''); if (!this.mat.has(s)) this.mat.set(s, new THREE.MeshLambertMaterial({ color: k, ...extra })); return this.mat.get(s); }
  leeg() {
    for (const o of this.mesh.values()) this.groep.remove(o); this.mesh.clear();
    for (const r of this.ringen) this.scene.remove(r); this.ringen = [];
    for (const d of this.deel) d.leven = 0;
  }
  ring(y, tekst, kleur) {
    const g = new THREE.Group(), r = new THREE.Mesh(new THREE.TorusGeometry(13.4, 0.06, 4, 72).rotateX(Math.PI / 2), new THREE.MeshBasicMaterial({ color: kleur })); g.add(r);
    const l = label(tekst, { kleur: '#' + new THREE.Color(kleur).getHexString(), groot: 0.95 }); g.add(l); g.label = l; g.position.y = y; this.scene.add(g); this.ringen.push(g);
  }
  maakBlok(b) {
    const g = new THREE.Group();
    if (b.soort === 'eigen' || b.soort === 'beeld') {
      const f = figuur(0, { steen: true, stijl: b.stijl || 0 }); f.scale.y = 1; f.rotation.y = b.kijk ?? Math.atan2(-b.z, b.x); f.position.y = -b.h; g.add(f);
      f.armen.forEach(a => { a.rotation.x = -2.9; });
      if (b.naam) { const l = label(b.naam, { groot: 0.42, kleur: '#dfe9f0' }); l.position.y = 0.45; g.add(l); }
      return g;
    }
    const z = zoneVan(b.by), D = (m, y, w, h, d) => { const o = new THREE.Mesh(doos, m); o.position.y = y; o.scale.set(w, h, d); g.add(o); return o; };
    let top = z.top, lijf = z.lijf;
    if (b.soort === 'brokkel') { top = 0xe8c27a; lijf = 0xb07f42; }
    if (b.soort === 'veer') { top = 0xff4f9a; lijf = 0x7a1f56; }
    if (b.soort === 'beweeg') { top = 0x9f7bff; lijf = 0x4e35a0; }
    if (b.soort === 'klopper') { top = 0xc3ccd4; lijf = 0x5d6974; }
    const W = b.hx * 2, Dp = b.hz * 2, rnd = rng(b.idx * 977 + 5);
    if (b.soort === 'brokkel') { // vier losse stukken
      for (const [sx, sz] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) for (const [m, y, h, k] of [[top, -0.13, 0.26, 0.1], [lijf, -0.5, 0.5, 0.24]]) { const o = D(this.m(m), y, W / 2 - k, h, Dp / 2 - k); o.position.x = sx * W / 4; o.position.z = sz * Dp / 4; }
    } else {
      D(this.m(top), -0.14, W, 0.28, Dp); D(this.m(lijf), -0.28 - (b.h - 0.28) / 2, W - 0.16, b.h - 0.28, Dp - 0.16);
      if (b.soort === 'gewoon') { const n = 1 + Math.floor(rnd() * 2); for (let i = 0; i < n; i++) { const w = 0.5 + rnd() * 0.5, o = D(this.m(lijf), -b.h - 0.2 * rnd(), w, 0.9, w); o.position.x = (rnd() - 0.5) * (W - w - 0.3); o.position.z = (rnd() - 0.5) * (Dp - w - 0.3); } }
      if (b.soort === 'veer') { g.pad = D(this.m(0xfff06b, { emissive: 0x7a5f00 }), 0.06, W * 0.62, 0.14, Dp * 0.62); }
      if (b.soort === 'beweeg') { for (const s of [-1, 1]) { const o = D(this.m(0xffffff), 0.01, 0.18, 0.03, Dp * 0.55); o.position.x = s * W * 0.22; } }
      if (b.soort === 'plateau') { for (const [x, zz] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) { const o = D(this.m(z.lijf), 0.35, 0.45, 0.7, 0.45); o.position.x = x * (b.hx - 0.3); o.position.z = zz * (b.hz - 0.3); } }
      if (b.soort === 'klopper') { g.bol = new THREE.Mesh(this.bolGeo, this.m(0xe23b3b)); g.add(g.bol); }
    }
    if (b.kristal) { g.kristal = new THREE.Mesh(this.kristalGeo, this.m(0x54f0ff, { emissive: 0x0f7f9e })); g.kristal.position.y = 1.1; g.add(g.kristal); }
    return g;
  }
  sync(sim, echt) {
    const y = sim.p.y, zien = new Set();
    const doe = b => {
      if (b.weg || b.y < y - 32 || b.y > y + 46) return;
      zien.add(b); let g = this.mesh.get(b);
      if (!g) { g = this.maakBlok(b); g.geboren = echt; this.mesh.set(b, g); this.groep.add(g); }
      g.position.set(b.x, b.y, b.z);
      if (b.breekt) { g.position.x += Math.sin(echt * 70) * 0.05; g.position.z += Math.cos(echt * 61) * 0.05; }
      if (b.soort === 'eigen') { const l = Math.min(1, (echt - g.geboren) / 0.16); g.scale.set(1 + 0.25 * (1 - l), 1 - 0.3 * (1 - l), 1 + 0.25 * (1 - l)); }
      if (g.kristal) { g.kristal.visible = !b.kristalOp; g.kristal.rotation.y = echt * 2; g.kristal.position.y = 1.1 + Math.sin(echt * 3) * 0.1; }
      if (g.bol) { const k = klopper(b, sim.t); g.bol.position.set(k.x - b.x, k.y - b.y, k.z - b.z); g.bol.rotation.z = echt * 4; }
      if (g.pad) { const v = b.veerde ? Math.max(0, 1 - (sim.t - b.veerde) * 4) : 0; g.pad.position.y = 0.06 + v * 0.6; }
    };
    for (const b of sim.level.blokken) { if (b.by > y + 48) break; doe(b); }
    sim.beelden.forEach(doe); sim.eigen.forEach(doe);
    for (const [b, g] of this.mesh) if (!zien.has(b)) { this.groep.remove(g); this.mesh.delete(b); }
    let n = 0; Q0.setFromAxisAngle(V1.set(0, 1, 0), echt * 3);
    for (const m of sim.level.munten) { if (m.weg || m.y < y - 25 || m.y > y + 35 || n >= 160) continue; this.muntMesh.setMatrixAt(n++, M4.compose(V1.set(m.x, m.y, m.z), Q0, V2.set(1, 1, 1))); }
    this.muntMesh.count = n; this.muntMesh.instanceMatrix.needsUpdate = true;
    // schaduw
    let grond = -1e9; const p = sim.p;
    for (const b of zien) if (Math.abs(p.x - b.x) < b.hx + 0.35 && Math.abs(p.z - b.z) < b.hz + 0.35 && b.y <= p.y + 0.3 && b.y > grond) grond = b.y;
    this.schaduw.visible = grond > -1e8; this.schaduw.position.set(p.x, grond + 0.03, p.z); const s = Math.max(0.55, 1 - (p.y - grond) * 0.05); this.schaduw.scale.set(s, 1, s);
  }
  omgeving(cam, y, lavaY, echt, dt) {
    const f = Math.max(0, (y + 2) / 50), i = Math.min(ZONES.length - 1, Math.floor(f)), j = Math.min(ZONES.length - 1, i + 1), k = Math.max(0, Math.min(1, (f - i - 0.82) / 0.18));
    const A = this.lucht.material.uniforms.a.value, B = this.lucht.material.uniforms.b.value;
    A.set(ZONES[i].lucht[0]).lerp(kleurtje.set(ZONES[j].lucht[0]), k); B.set(ZONES[i].lucht[1]).lerp(kleurtje.set(ZONES[j].lucht[1]), k);
    if (this.nacht) { A.set(0x04060d); B.set(0x0b1226); }
    this.scene.fog.near = this.nacht ? 15 : 32; this.scene.fog.far = this.nacht ? 25 : 95; this.hemi.intensity = this.nacht ? 0.9 : 1.5; this.zon.intensity = this.nacht ? 0.8 : 2.1;
    this.scene.fog.color.copy(B); this.lavaU.f.value.copy(B).lerp(kleurtje.set(0xff5a2b), 0.35);
    this.lucht.position.copy(cam.position); this.lava.position.y = lavaY; this.lavaU.t.value = echt;
    const dicht = Math.max(0, 1 - (y - lavaY) / 16); this.hemi.groundColor.set(0x8a7a78).lerp(kleurtje.set(0xff6a20), 0.25 + 0.75 * dicht);
    const basis = Math.floor((y - 50) / 2);
    if (basis !== this.pilaarBasis) {
      this.pilaarBasis = basis; let n = 0;
      for (let r = 0; r < this.RIJ; r++) { const rij = basis + r, ra = rng(rij * 7331 + 17), z = zoneVan(rij * 2);
        for (let c = 0; c < this.PER; c++) { const h = (c + (rij & 1) * 0.5) / this.PER * Math.PI * 2, uit = ra() * 0.75, R = 4.55 + uit;
          Q0.setFromAxisAngle(V1.set(0, 1, 0), -h); this.pilaar.setMatrixAt(n, M4.compose(V1.set(Math.cos(h) * R, rij * 2 + 1, Math.sin(h) * R), Q0, V2.set(1.7, 1.94, 2.45)));
          this.pilaar.setColorAt(n++, kleurtje.set(z.pilaar).multiplyScalar(0.72 + ra() * 0.36)); } }
      this.pilaar.instanceMatrix.needsUpdate = true; this.pilaar.instanceColor.needsUpdate = true;
      n = 0; const wb = Math.floor((y - 60) / 6); Q0.identity();
      for (let r = 0; n < this.NW; r++) { const ra = rng((wb + r) * 919 + 3), h = ra() * 6.28, R = 34 + ra() * 32; for (let q = 0; q < 3 && n < this.NW; q++) this.wolk.setMatrixAt(n++, M4.compose(V1.set(Math.cos(h) * R + (ra() - 0.5) * 7, (wb + r) * 6 + ra() * 2, Math.sin(h) * R + (ra() - 0.5) * 7), Q0, V2.set(3 + ra() * 6, 1.2 + ra() * 1.6, 3 + ra() * 5))); }
      this.wolk.instanceMatrix.needsUpdate = true;
    }
    this.wolk.material.color.copy(B).lerp(kleurtje.set(0xffffff), 0.45);
    for (const g of this.ringen) { const h = Math.atan2(cam.position.z, cam.position.x) + 0.75; g.label.position.set(Math.cos(h) * 13.4, 0.75, Math.sin(h) * 13.4); g.visible = Math.abs(g.position.y - y) < 60; }
    // vonken uit de lava
    if (y - lavaY < 30 && Math.random() < dt * 26) { const h = Math.random() * 6.28, R = 7 + Math.random() * 14; this.strooi(Math.cos(h) * R, lavaY, Math.sin(h) * R, 1, [0xffb02e, 0xff6a20], { vy: 5 + Math.random() * 5, spreid: 1, g: 2, leven: 1.8, maat: 0.16 }); }
    let vuil = false;
    for (let q = 0; q < this.ND; q++) { const d = this.deel[q]; if (d.leven <= 0 && d.uit) continue; d.leven -= dt; vuil = true;
      if (d.leven <= 0) { d.uit = true; M4.makeScale(0, 0, 0); } else { d.vy -= d.g * dt; d.x += d.vx * dt; d.y += d.vy * dt; d.z += d.vz * dt; const s = d.maat * Math.min(1, d.leven * 3); Q0.setFromAxisAngle(V1.set(0.6, 0.8, 0), d.leven * 9); M4.compose(V1.set(d.x, d.y, d.z), Q0, V2.set(s, s, s)); }
      this.deelMesh.setMatrixAt(q, M4); }
    if (vuil) this.deelMesh.instanceMatrix.needsUpdate = true;
  }
  strooi(x, y, z, n, kleuren, { vy = 5, spreid = 5, g = 18, leven = 0.7, maat = 0.2 } = {}) {
    for (let i = 0; i < n; i++) { const q = this.dn++ % this.ND, d = this.deel[q]; Object.assign(d, { x, y, z, vx: (Math.random() - 0.5) * spreid * 2, vy: vy * (0.5 + Math.random()), vz: (Math.random() - 0.5) * spreid * 2, g, leven: leven * (0.6 + Math.random() * 0.6), maat: maat * (0.6 + Math.random() * 0.8), uit: false });
      this.deelMesh.setColorAt(q, kleurtje.set(kleuren[Math.floor(Math.random() * kleuren.length)])); }
    this.deelMesh.instanceColor.needsUpdate = true;
  }
}
