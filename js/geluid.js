// Alle geluid wordt ter plekke gemaakt, er zijn geen geluidsbestanden.
let ctx, uit, muziek, aan = true, volgende = 0, tel = 0, spanning = 0, speelt = false;
const LADDER = [0, 3, 5, 7, 10], hz = n => 110 * 2 ** (n / 12);
export function start() {
  if (!ctx) {
    const AC = window.AudioContext || window.webkitAudioContext; if (!AC) return;
    ctx = new AC(); uit = ctx.createGain(); uit.gain.value = aan ? 0.5 : 0;
    const c = ctx.createDynamicsCompressor(); uit.connect(c); c.connect(ctx.destination);
    muziek = ctx.createGain(); muziek.gain.value = 0.32; muziek.connect(uit);
  }
  if (ctx.state === 'suspended') ctx.resume();
}
export function zet(v) { aan = v; if (uit) uit.gain.setTargetAtTime(v ? 0.5 : 0, ctx.currentTime, 0.02); }
export function pauze(v) { if (ctx) v ? ctx.suspend() : ctx.resume(); }
function toon(f, duur, { vorm = 'square', vol = 0.15, naar = f, t = 0, door = uit } = {}) {
  if (!ctx || !aan) return;
  const s = ctx.currentTime + t, o = ctx.createOscillator(), g = ctx.createGain();
  o.type = vorm; o.frequency.setValueAtTime(f, s); o.frequency.exponentialRampToValueAtTime(Math.max(20, naar), s + duur);
  g.gain.setValueAtTime(vol, s); g.gain.exponentialRampToValueAtTime(0.0008, s + duur);
  o.connect(g); g.connect(door); o.start(s); o.stop(s + duur + 0.02);
}
let ruisBuf;
function ruis(duur, { vol = 0.3, f = 800, t = 0, door = uit, soort = 'lowpass' } = {}) {
  if (!ctx || !aan) return;
  if (!ruisBuf) { ruisBuf = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate); const d = ruisBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; }
  const s = ctx.currentTime + t, b = ctx.createBufferSource(), g = ctx.createGain(), q = ctx.createBiquadFilter();
  b.buffer = ruisBuf; q.type = soort; q.frequency.value = f; g.gain.setValueAtTime(vol, s); g.gain.exponentialRampToValueAtTime(0.0008, s + duur);
  b.connect(q); q.connect(g); g.connect(door); b.start(s, Math.random() * 0.4); b.stop(s + duur);
}
const trede = n => LADDER[n % 5] + 12 * Math.floor(n / 5);
export const fx = {
  spring: () => toon(260, 0.14, { naar: 520, vol: 0.08 }),
  land: () => ruis(0.1, { vol: 0.25, f: 300 }),
  verder: v => toon(hz(24 + trede(Math.min(v, 14))), 0.12, { vorm: 'triangle', vol: 0.2 }),
  versteen: () => { ruis(0.25, { vol: 0.6, f: 420 }); toon(170, 0.3, { naar: 45, vol: 0.35, vorm: 'sine' }); toon(700, 0.12, { naar: 1300, vol: 0.05, t: 0.03 }); },
  munt: () => { toon(1050, 0.06, { vol: 0.06 }); toon(1570, 0.16, { vol: 0.06, t: 0.05 }); },
  kristal: () => [0, 4, 7, 12].forEach((n, i) => toon(hz(36 + n), 0.22, { vorm: 'triangle', vol: 0.14, t: i * 0.045 })),
  veer: () => toon(150, 0.35, { naar: 900, vol: 0.13, vorm: 'sawtooth' }),
  kraak: () => ruis(0.35, { vol: 0.2, f: 1600, soort: 'bandpass' }),
  breekt: () => ruis(0.3, { vol: 0.35, f: 500 }),
  klop: () => { toon(120, 0.2, { naar: 50, vol: 0.5, vorm: 'sine' }); ruis(0.1, { vol: 0.4 }); },
  leeg: () => toon(130, 0.12, { vol: 0.1 }),
  beeld: () => [0, 7].forEach((n, i) => toon(hz(31 + n), 0.3, { vorm: 'sine', vol: 0.2, t: i * 0.08 })),
  zone: () => [0, 5, 7, 12, 17].forEach((n, i) => toon(hz(24 + n), 0.4, { vol: 0.09, t: i * 0.08 })),
  dood: () => { ruis(0.9, { vol: 0.5, f: 700 }); toon(330, 0.8, { naar: 40, vol: 0.2, vorm: 'sawtooth' }); },
  record: () => [0, 4, 7, 12, 16, 19].forEach((n, i) => toon(hz(24 + n), 0.35, { vorm: 'triangle', vol: 0.18, t: i * 0.09 })),
  klik: () => toon(620, 0.05, { vol: 0.05 }),
};
const BAS = [0, 0, 3, 3, 5, 5, -2, -2], PLUK = [0, 2, 4, 2, 3, 1, 4, 3, 0, 4, 2, 5, 3, 2, 1, 4];
export function muziekAan(v) { speelt = v; if (ctx) volgende = ctx.currentTime + 0.05; }
export function maat(gevaar) {
  spanning += (gevaar - spanning) * 0.02;
  if (!ctx || !speelt || !aan) return;
  if (volgende < ctx.currentTime - 0.3) volgende = ctx.currentTime;
  while (volgende < ctx.currentTime + 0.12) {
    const t = volgende - ctx.currentTime, grond = BAS[(tel >> 4) % 8];
    if (tel % 4 === 0) { toon(140, 0.14, { naar: 45, vorm: 'sine', vol: 0.8, t, door: muziek }); }
    if (tel % 4 === 2) ruis(0.05, { vol: 0.16, f: 6000, soort: 'highpass', t, door: muziek });
    if (tel % 8 === 4) ruis(0.12, { vol: 0.25, f: 1800, soort: 'bandpass', t, door: muziek });
    if (tel % 2 === 0) toon(hz(grond - 12 + (tel % 8 === 6 ? 12 : 0)), 0.18, { vorm: 'sawtooth', vol: 0.16, t, door: muziek });
    if ((tel * 5) % 8 < 5) toon(hz(grond + 24 + trede(PLUK[tel % 16])), 0.16, { vorm: 'triangle', vol: 0.2, t, door: muziek });
    tel++; volgende += 60 / (118 + 34 * spanning) / 4;
  }
}
