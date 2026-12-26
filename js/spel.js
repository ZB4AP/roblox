import * as THREE from 'three';
import { Level } from 'level';
import { Sim } from 'sim';
import { Stuiter } from 'stuiter';
import { figuur, loopstand, UITERLIJK } from 'figuur';
import { Wereld, ZONES, label } from 'wereld';
import * as geluid from 'geluid';
import { PRESTATIES, UITDAGINGEN, SPOREN, BEELDEN, aanpasser, sterrenVoor, telSterren, tel } from 'doelen';

const $ = s => document.querySelector(s), body = document.body, fx = geluid.fx;
const rustig = matchMedia('(prefers-reduced-motion: reduce)').matches, tik = matchMedia('(pointer: coarse)').matches;
const lokaal = (d = new Date()) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
const m1 = dm => (dm / 10).toFixed(1).replace('.', ',');

/* ---------- opgeslagen voortgang ---------- */
const st = { id: '', naam: '', munten: 0, skins: [0], skin: 0, record: 0, geluid: true, geleerd: 0, opdr: null, wacht: null, spel: 'versteen', recordS: 0, geleerdS: 0, tellers: null, prest: [], sterren: {}, sporen: [0], spoor: 0, stijlen: [0], stijl: 0, laatsteDag: '' };
try { Object.assign(st, JSON.parse(localStorage.getItem('versteen') || '{}')); } catch {}
if (!/^[a-f0-9]{32}$/.test(st.id)) st.id = [...crypto.getRandomValues(new Uint8Array(16))].map(b => b.toString(16).padStart(2, '0')).join('');
if (!st.tellers) st.tellers = { hoogte: st.record / 10, hoogteS: st.recordS / 10, skins: st.skins.length };
const bewaar = () => { try { localStorage.setItem('versteen', JSON.stringify(st)); } catch {} };

/* ---------- twee games op dezelfde toren ---------- */
let spel = st.spel === 'stuiter' ? 'stuiter' : 'versteen';
const SPELLEN = {
  versteen: { titel: 'Versteen', uitleg: 'Klim voor de lava uit. Te ver om te springen? Verander in steen en spring van jezelf af.' },
  stuiter: { titel: 'Stuiter', uitleg: 'Je springt vanzelf. Stuur links en rechts rond de toren en mis geen blok.' },
};
const alle = {}, isS = () => spel === 'stuiter';

/* ---------- opdrachten, elke dag drie ---------- */
const OPDR = [
  ['versteen', n => `Versteen ${n} keer`, [8, 12, 15], 40], ['hoogte', n => `Klim in Versteen naar ${n} meter`, [40, 60, 80], 60],
  ['munten', n => `Pak ${n} munten`, [30, 45, 60], 35], ['vaart', n => `Haal een vaart van ${n}`, [6, 8, 10], 50],
  ['vreemd', n => `Sta op ${n} beelden van andere spelers`, [2, 3], 45], ['klim', n => `Klim ${n} meter in totaal`, [150, 200, 250], 45], ['kristal', n => `Pak ${n} kristallen`, [8, 12], 35],
  ['hoogteS', n => `Kom in Stuiter ${n} meter hoog`, [60, 100, 150], 60], ['veer', n => `Gebruik ${n} springkussens`, [4, 7], 40], ['ster', n => `Verdien ${n === 1 ? 'een ster' : n + ' sterren'} bij een uitdaging`, [1, 2], 60],
];
function opdrachten() {
  const dag = data?.dag || lokaal();
  if (st.opdr?.dag !== dag) {
    let z = +dag.replaceAll('-', ''); const r = () => (z = (z * 48271) % 2147483647) / 2147483647, over = OPDR.map((_, i) => i).filter(i => OPDR[i][0] !== 'vreemd' || data?.beelden?.length > 4);
    for (let i = 0; i < 5; i++) r();
    st.opdr = { dag, l: [0, 1, 2].map(() => { const i = over.splice(Math.floor(r() * over.length), 1)[0], d = OPDR[i][2]; return { i, n: d[Math.floor(r() * d.length)], v: 0 }; }) }; bewaar();
  }
  return st.opdr.l;
}
// één plek voor alles wat meetelt: prestaties en opdrachten
const wachtrij = []; let nieuwePrest = [];
function toast(kop, tekst) { wachtrij.push([kop, tekst]); if (wachtrij.length === 1) volgendeToast(); }
function volgendeToast() { const e = $('#toast'), [k, t] = wachtrij[0], b = document.createElement('b'); b.textContent = k; e.replaceChildren(b, t); e.classList.add('aan'); setTimeout(() => { e.classList.remove('aan'); setTimeout(() => { wachtrij.shift(); if (wachtrij.length) volgendeToast(); }, 280); }, 2300); }
const SOORT = { skin: ['poppetje', UITERLIJK], spoor: ['spoor', SPOREN], beeld: ['beeld', BEELDEN] };
const beloning = p => { if (!p.geeft) return `${p.munten} munten`; const [w, l] = SOORT[p.geeft[0]]; return `${p.munten} munten en ${w} ${l[p.geeft[1]].naam}`; };
function teller(t, n) { for (const p of tel(st, t, n)) { nieuwePrest.push(p); toast(p.titel, `Prestatie gehaald: ${beloning(p)}`); fx.record(); if (p.geeft?.[0] === 'skin') teller('skins', st.skins.length); } }
function vorder(soort, n, max) {
  if (soort !== 'ster') teller(soort, n);
  for (const o of opdrachten()) { const [s, , , prijs] = OPDR[o.i]; if (s !== soort || o.v >= o.n) continue; o.v = Math.min(o.n, max ? Math.max(o.v, n) : o.v + n); if (o.v >= o.n) { st.munten += prijs; toast('Opdracht klaar', `${prijs} munten verdiend`); fx.record(); teller('opdr', 1); } }
}
function toonOpdr(ul) { ul.replaceChildren(...opdrachten().map(o => { const [, t, , p] = OPDR[o.i], li = document.createElement('li'), af = o.v >= o.n; li.className = af ? 'af' : ''; li.innerHTML = '<span></span><span></span><div class="balk"><i></i></div>'; li.children[0].textContent = t(o.n); li.children[1].textContent = af ? 'Klaar' : `${Math.floor(o.v)}/${o.n}, ${p} munten`; li.querySelector('i').style.width = o.v / o.n * 100 + '%'; return li; })); }

/* ---------- server ---------- */
let data = null;
async function api(a, lijf) {
  const vak = lijf?.spel || spel, c = new AbortController(), to = setTimeout(() => c.abort(), 9000);
  try { const r = await fetch(`api.php?a=${a}&spel=${vak}`, { method: lijf ? 'POST' : 'GET', headers: { 'X-Speler': st.id, ...(lijf && { 'Content-Type': 'application/json' }) }, body: lijf && JSON.stringify(lijf), signal: c.signal }); if (!r.ok) throw new Error(r.status); return await r.json(); } finally { clearTimeout(to); }
}
async function haalDag() { const s = spel; try { const d = await api('dag'); alle[s] = d; if (s === spel) data = d; await inhalen(); } catch { if (s !== spel) return; if (!data || data.dag !== lokaal()) data = { dag: lokaal(), seed: +lokaal().replaceAll('-', ''), lijst: [], geesten: [], beelden: [], ik: null }; data.los = true; } if (s === spel) dagregel(); }
// score van een offline poging alsnog insturen, zolang het dezelfde dag is
async function inhalen() {
  const w = st.wacht; if (!w) return;
  if (w.dag === data.dag) { try { const a = await api('run', { ...w, naam: st.naam }); const d = alle[w.spel || 'versteen'] || data; d.lijst = a.lijst; d.ik = a.ik; } catch (e) { if (!/^4/.test(e.message)) return; } }
  if (st.wacht === w) { st.wacht = null; bewaar(); }
}
addEventListener('online', () => haalDag());
function dagregel() {
  const l = data.lijst, e = $('#dagregel');
  if (data.los) e.textContent = 'Geen verbinding met de ranglijst. Spelen kan wel.';
  else if (!l.length) e.textContent = 'Nieuwe toren. Niemand is nog omhoog geweest.';
  else if (data.ik) e.textContent = data.ik.plek === 1 ? `Jij staat bovenaan met ${m1(data.ik.dm)} m.` : `Jij staat op plek ${data.ik.plek}. ${l[0].naam} leidt met ${m1(l[0].dm)} m.`;
  else e.textContent = `${l[0].naam} leidt vandaag met ${m1(l[0].dm)} m.`;
  $('#menumunt').textContent = st.munten;
}

/* ---------- beeld ---------- */
let renderer;
try { renderer = new THREE.WebGLRenderer({ canvas: $('#beeld'), antialias: true, powerPreference: 'high-performance' }); }
catch { $('#uitleg').textContent = 'Deze browser kan geen 3D tonen. Zet hardwareversnelling aan of probeer een andere browser.'; $('#speel').disabled = true; throw new Error('geen webgl'); }
const scene = new THREE.Scene(), cam = new THREE.PerspectiveCamera(60, 1, 0.1, 400), wereld = new Wereld(scene);
let dpr = Math.min(devicePixelRatio || 1, 2);
function maat() { renderer.setPixelRatio(dpr); renderer.setSize(innerWidth, innerHeight, false); cam.aspect = innerWidth / innerHeight; cam.fovBasis = cam.aspect < 1 ? 70 : 56; cam.updateProjectionMatrix(); }
addEventListener('resize', maat); maat();

let ik = null; function kleed() { if (ik) scene.remove(ik); ik = figuur(st.skin); scene.add(ik); } kleed();

/* ---------- toestand ---------- */
let sim, uitd = null, nipT = -9, spoorT = 0, stand = 'menu', modus = 'dag', geesten = [], pad = [], padT = 0, traag = 0, schud = 0, plet = 0, fase = 0, yaw = 0, camY = 3, camH = 0, echt = 0, kloofTip = false, doodT = 0, laatsteRun = null, recordGemeld = false, stappen = 0;
const leegInv = { x: 0, z: 0, spring: false, springVast: false, versteen: false };

function nieuw(m) {
  modus = m; wereld.leeg(); geesten.forEach(g => scene.remove(g.f)); geesten = [];
  const dag = m === 'dag', o = m === 'uitd' ? uitd.opties : {}, seed = dag ? data.seed : m === 'uitd' ? 7000 + UITDAGINGEN.indexOf(uitd) * 131 : Math.floor(Math.random() * 1e9);
  wereld.nacht = !!o.nacht; nieuwePrest = []; nipT = -9;
  const beelden = dag ? data.beelden.map(b => ({ x: b.x / 10, y: b.y / 10, z: b.z / 10, naam: b.naam, stijl: b.stijl })) : [];
  sim = isS() ? new Stuiter(seed, beelden, o) : new Sim(new Level(seed, aanpasser(o)), beelden, o);
  if (dag) {
    geesten = data.geesten.filter(g => g.pad?.length > 6).map(g => { const f = figuur(g.kleur, { geest: true }), l = label(g.naam, { groot: 0.5 }); l.position.y = 2.15; f.add(l); scene.add(f); return { ...g, f }; });
    const top = data.lijst[0]; if (top && !top.ik) wereld.ring(top.dm / 10, `${top.naam} ${m1(top.dm)} m`, 0xffc93c);
    if (data.ik) wereld.ring(data.ik.dm / 10, `Jouw beste ${m1(data.ik.dm)} m`, 0x54f0ff);
  }
  pad = []; padT = 0; traag = schud = plet = 0; yaw = 0; camY = 3; camH = 0; recordGemeld = false; stappen = 0; ik.visible = true;
}
function speel(m) {
  if (st.laatsteDag !== lokaal()) { st.laatsteDag = lokaal(); teller('dagen', 1); }
  $('#flits').classList.remove('aan');
  geluid.start(); geluid.muziekAan(true); nieuw(m); stand = 'spel'; body.classList.remove('menu'); $('#klaar').hidden = $('#pauze').hidden = true; vingers.clear(); toets.clear(); kn.spring = kn.versteen = false;
  stick.x = stick.y = 0; hudVast = {}; $('#vaart').className = ''; document.activeElement?.blur();
  tip(isS() ? (st.geleerdS ? '' : tik ? 'Veeg met je duim naar links of rechts' : 'Stuur met A en D of de pijltjes. Shift maakt een beeld onder je.') : st.geleerd < 1 ? (tik ? 'Links lopen, rechts springen' : 'Lopen met WASD of pijltjes, springen met spatie') : '');
}
function menu() { stand = 'menu'; geluid.muziekAan(false); body.classList.add('menu'); $('#klaar').hidden = $('#pauze').hidden = true; nieuw('dag'); dagregel(); }

let tipT; function tip(t, duur) { const e = $('#tip'); clearTimeout(tipT); if (t) e.textContent = t; e.classList.toggle('aan', !!t); if (duur) tipT = setTimeout(() => tip(''), duur); }
function flits(t) { const e = $('#flits'); e.textContent = t; e.classList.toggle('lang', t.length > 16); e.classList.remove('aan'); void e.offsetWidth; e.classList.add('aan'); }

/* ---------- bediening ---------- */
const toets = new Set(), kn = { spring: false, springVast: false, versteen: false }, stick = { x: 0, y: 0 }, vingers = new Map();
const LOOPT = { KeyW: [0, 1], ArrowUp: [0, 1], KeyS: [0, -1], ArrowDown: [0, -1], KeyA: [-1, 0], ArrowLeft: [-1, 0], KeyD: [1, 0], ArrowRight: [1, 0] };
addEventListener('keydown', e => {
  if (e.target.tagName === 'INPUT') return;
  if (stand === 'klaar' && !$('#klaar').hidden && (e.code === 'Space' || e.code === 'KeyR') && !e.repeat) { e.preventDefault(); return opnieuw(); }
  if (e.code === 'Escape' && (stand === 'spel' || stand === 'pauze')) return pauze(stand === 'spel');
  if (stand !== 'spel') return;
  if (LOOPT[e.code] || e.code === 'Space') e.preventDefault();
  if (e.repeat) return; toets.add(e.code);
  if (e.code === 'Space') kn.spring = true;
  if (['ShiftLeft', 'ShiftRight', 'KeyE', 'KeyF'].includes(e.code)) kn.versteen = true;
  if (e.code === 'KeyR') speel(modus);
});
addEventListener('keyup', e => toets.delete(e.code));
const knopje = (sel, neer, los) => { const k = $(sel); k.addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); k.classList.add('in'); neer(); try { k.setPointerCapture(e.pointerId); } catch {} }); for (const s of ['pointerup', 'pointercancel']) k.addEventListener(s, () => { k.classList.remove('in'); los?.(); }); };
knopje('#kspring', () => { kn.spring = true; kn.springVast = true; }, () => { kn.springVast = false; });
knopje('#kversteen', () => { kn.versteen = true; });
const canvas = $('#beeld');
canvas.addEventListener('pointerdown', e => {
  if (stand !== 'spel') return; const v = { x: e.clientX, y: e.clientY, soort: 'kijk' };
  if (e.pointerType !== 'mouse' && (isS() || e.clientX < innerWidth * 0.5)) { v.soort = 'stick'; const s = $('#stick'); s.style.cssText = `left:${e.clientX - 62}px;top:${e.clientY - 62}px;bottom:auto`; }
  else if (e.pointerType === 'mouse' && e.button === 0) kn.versteen = true;
  vingers.set(e.pointerId, v); try { canvas.setPointerCapture(e.pointerId); } catch {}
});
canvas.addEventListener('pointermove', e => {
  const v = vingers.get(e.pointerId); if (!v) return;
  if (v.soort === 'stick') { let dx = e.clientX - v.x, dy = e.clientY - v.y; const l = Math.hypot(dx, dy), max = 46; if (l > max) { dx *= max / l; dy *= max / l; } const k = Math.min(1, l / 34); stick.x = l > 7 ? dx / Math.max(1, Math.hypot(dx, dy)) * k : 0; stick.y = l > 7 ? -dy / Math.max(1, Math.hypot(dx, dy)) * k : 0; $('#stick i').style.transform = `translate(${dx}px,${dy}px)`; }
  else { yaw = Math.max(-1.1, Math.min(1.1, yaw + (e.clientX - v.x) * 0.005)); v.x = e.clientX; }
});
for (const s of ['pointerup', 'pointercancel']) canvas.addEventListener(s, e => { const v = vingers.get(e.pointerId); vingers.delete(e.pointerId); if (v?.soort === 'stick') { stick.x = stick.y = 0; $('#stick').style.cssText = ''; $('#stick i').style.transform = ''; } });
addEventListener('contextmenu', e => e.preventDefault());
document.addEventListener('touchmove', e => { if (stand === 'spel') e.preventDefault(); }, { passive: false });

function invoer() {
  let x = stick.x, y = stick.y; for (const t of toets) if (LOOPT[t]) { x += LOOPT[t][0]; y += LOOPT[t][1]; }
  const pad1 = navigator.getGamepads?.()[0];
  if (pad1) { if (Math.hypot(pad1.axes[0], pad1.axes[1]) > 0.2) { x += pad1.axes[0]; y -= pad1.axes[1]; } const a = pad1.buttons[0]?.pressed, b = pad1.buttons[2]?.pressed || pad1.buttons[1]?.pressed; if (a && !kn.pa) kn.spring = true; if (b && !kn.pb) kn.versteen = true; kn.pa = a; kn.pb = b; } else kn.pa = false;
  const l = Math.hypot(x, y); if (l > 1) { x /= l; y /= l; }
  let fxx = sim.p.x - cam.position.x, fz = sim.p.z - cam.position.z; const fl = Math.hypot(fxx, fz) || 1; fxx /= fl; fz /= fl;
  return { x: fxx * y - fz * x, z: fz * y + fxx * x, spring: kn.spring, springVast: kn.springVast || toets.has('Space') || !!kn.pa, versteen: kn.versteen };
}

/* ---------- gebeurtenissen ---------- */
const STEENK = [0x9aa5ae, 0x727d87, 0xc6d0d8];
function verwerk() {
  const p = sim.p;
  for (const e of sim.gebeurt) {
    if (!(isS() && e.soort === 'breekt')) fx[e.soort]?.(e.vaart);
    if (e.soort === 'spring') { plet = isS() ? 0.3 : -0.18; if (!isS() && st.geleerd < 1 && ++stappen > 2) { st.geleerd = 1; tip(''); } }
    if (e.soort === 'verder') {
      plet = 0.25; wereld.strooi(p.x, p.y, p.z, 5, [0xffffff, 0xe6ecf0], { vy: 2, spreid: 2.5, maat: 0.13 });
      const v = $('#vaart'); v.classList.toggle('aan', e.vaart > 2); v.classList.remove('tik'); void v.offsetWidth; v.classList.add('tik'); v.children[0].textContent = e.vaart; v.children[1].textContent = sim.muntWaarde > 1 ? `vaart, munten ×${sim.muntWaarde}` : 'vaart';
      if (isS() && !st.geleerdS && e.vaart > 3) { st.geleerdS = 1; tip(''); }
      vorder('vaart', e.vaart, true);
      const vlg = sim.level.blokken[e.blok.idx + 1];
      if (!isS() && st.geleerd < 3 && e.blok.kristalTerug) { kloofTip = true; tip(tik ? 'Dit gat is te groot. Spring, en tik dan in de lucht op Versteen.' : 'Dit gat is te groot. Spring, en druk dan in de lucht op Shift.'); }
      else if (kloofTip && !e.blok.kristalTerug) { kloofTip = false; tip(''); }
    }
    if (e.soort === 'vaartweg') $('#vaart').classList.remove('aan');
    if (e.soort === 'land') plet = Math.min(0.4, -e.val * 0.02);
    if (e.soort === 'veer') vorder('veer', 1);
    if (e.soort === 'versteen') { e.blok.stijl = st.stijl; if (p.y - 1.7 - sim.lava < 2.5 && sim.t - nipT > 2) { nipT = sim.t; teller('nipper', 1); } traag = 0.07; schud = 0.22; plet = -0.3; wereld.strooi(p.x, p.y - 0.6, p.z, 22, STEENK, { vy: 4, spreid: 4.5, maat: 0.22 }); vorder('versteen', 1); navigator.vibrate?.(18); if (kloofTip) { st.geleerd = 3; kloofTip = false; tip('Mooi. Je beeld blijft vandaag staan voor andere spelers.', 3200); } }
    if (e.soort === 'munt') { wereld.strooi(e.m.x, e.m.y, e.m.z, 4, [0xffc93c, 0xfff0a8], { vy: 3, spreid: 2, maat: 0.12, leven: 0.4 }); vorder('munten', e.n); }
    if (e.soort === 'kristal') { wereld.strooi(p.x, p.y + 1, p.z, 10, [0x54f0ff, 0xffffff], { spreid: 3, maat: 0.14 }); vorder('kristal', 1); }
    if (e.soort === 'beeld') { vorder('vreemd', 1); tip(`Beeld van ${e.blok.naam}`, 1400); }
    if (e.soort === 'breekt') wereld.strooi(e.blok.x, e.blok.y, e.blok.z, 12, e.blok.soort === 'beeld' ? STEENK : [0xe8c27a, 0xb07f42], { vy: 1.5, spreid: 3, maat: 0.32 });
    if (e.soort === 'klop') { schud = 0.4; navigator.vibrate?.(30); }
    if (e.soort === 'zone') { const z = ZONES[Math.min(ZONES.length - 1, e.nr)]; flits(z.naam); wereld.strooi(p.x, p.y + 1, p.z, 40, [z.top, 0xffffff, 0xffc93c], { vy: 9, spreid: 6, leven: 1.2 }); }
    if (e.soort === 'dood') sterf();
  }
  sim.gebeurt.length = 0;
  const best = modus === 'dag' ? (data.ik?.dm || 0) : 0;
  if (best > 50 && !recordGemeld && sim.hoogte * 10 > best) { recordGemeld = true; flits('Nieuw record!'); fx.record(); }
}

function sterf() {
  stand = 'klaar'; doodT = echt; schud = 0.6; ik.visible = false; tip(''); geluid.muziekAan(false); navigator.vibrate?.([40, 40, 80]);
  wereld.strooi(sim.p.x, sim.p.y + 0.6, sim.p.z, 45, [0xff5a2b, 0xffb02e, UITERLIJK[st.skin].huid, UITERLIJK[st.skin].romp], { vy: 11, spreid: 6, leven: 1.3, maat: 0.3 });
  st.munten += sim.munten; const dm = Math.round(sim.hoogte * 10); if (modus !== 'uitd') vorder(isS() ? 'hoogteS' : 'hoogte', Math.floor(sim.hoogte), true); if (isS() && !sim.gebruikt && modus !== 'uitd') teller('eerlijk', Math.floor(sim.hoogte)); vorder('klim', sim.hoogte);
  const rk = isS() ? 'recordS' : 'record', eersteKeer = !st[rk], rec = modus !== 'uitd' && dm > st[rk]; if (rec) st[rk] = dm; bewaar();
  laatsteRun = { spel, dag: data.dag, dm, ms: Math.round(sim.t * 1000), kleur: st.skin, pad: pad.slice(0, 12000), beelden: sim.eigen.map(b => [...[b.x, b.y - 1.7, b.z].map(v => Math.round(v * 10)), st.stijl]), modus, rec: rec && !eersteKeer };
  if (modus === 'uitd') {
    const w = uitd.meet === 'munten' ? sim.munten : Math.floor(sim.hoogte), n = sterrenVoor(uitd, w), had = st.sterren[uitd.id] || 0;
    laatsteRun.uitd = { u: uitd, w, n, had };
    if (n > had) { st.sterren[uitd.id] = n; st.munten += (n - had) * 30; vorder('ster', n - had); teller('sterren', telSterren(st.sterren)); }
    bewaar();
  }
  setTimeout(() => klaar(laatsteRun), 750);
}
async function klaar(run) {
  if (stand !== 'klaar' || run !== laatsteRun) return;
  $('#ktitel').textContent = run.modus !== 'dag' ? 'Oefentoren' : run.rec ? 'Je hoogste ooit' : 'De lava had je';
  $('#kscore b').textContent = m1(run.dm); $('#krivaal').textContent = run.modus === 'dag' ? rivaal(run.dm) : `Je pakte ${sim.munten} munten.`;
  $('#kprest').replaceChildren(...nieuwePrest.map(p => { const li = document.createElement('li'); li.textContent = `${p.titel}: ${beloning(p)}`; return li; }));
  if (run.uitd) { const { u, w, n, had } = run.uitd, volg = u.doelen[n]; $('#ktitel').textContent = u.titel; if (u.meet === 'munten') $('#kscore b').textContent = w; $('#krivaal').replaceChildren(sterren(n), document.createElement('br'), (volg ? `Nog ${volg - w} ${u.meet === 'munten' ? 'munten' : 'm'} voor de volgende ster.` : 'Alle drie de sterren gehaald.') + (n > had ? ` Je verdient ${(n - had) * 30} munten.` : '')); }
  $('#kscore span').textContent = run.uitd?.u.meet === 'munten' ? 'munten' : 'meter'; $('#kopdr').hidden = !!run.uitd;
  toonOpdr($('#kopdr')); $('#naamform').hidden = !(run.modus === 'dag' && !st.naam && run.dm >= 5); $('#deel').hidden = run.modus !== 'dag'; $('#klaar').hidden = false;
  if (run.modus === 'dag' && st.naam) stuur(run);
}
function rivaal(dm) {
  const boven = data.lijst.filter(r => !r.ik && r.dm >= dm).at(-1), mijn = data.ik?.dm || 0;
  if (boven) return `Nog ${m1(boven.dm - dm + 1)} m en je bent ${boven.naam} voorbij.`;
  if (dm < mijn) return `Nog ${m1(mijn - dm)} m tot je beste van vandaag.`;
  return data.lijst.some(r => !r.ik) ? 'Niemand kwam vandaag hoger.' : 'Jij bent vandaag de eerste op de toren.';
}
async function stuur(run) {
  if (run.verstuurd || run.dm < 5) return; run.verstuurd = true;
  try {
    const { modus: _, rec, verstuurd, ...r } = run, a = await api('run', { ...r, naam: st.naam }); if (r.spel !== spel) return; data.lijst = a.lijst; data.ik = a.ik;
    if (run === laatsteRun) $('#krivaal').textContent = a.ik.plek === 1 && run.dm >= a.ik.dm ? 'Plek 1 van vandaag. Hou dat maar eens vast.' : `Plek ${a.ik.plek} vandaag. ${rivaal(run.dm)}`;
    api('dag').then(d => { alle[r.spel] = d; if (r.spel === spel) data = d; }).catch(() => {});
  } catch (e) {
    const { modus: _, rec, verstuurd, ...r } = run, weg = !/^\d+$/.test(e.message);
    if (weg && (st.wacht?.dag !== r.dag || r.dm > st.wacht.dm)) { st.wacht = r; bewaar(); }
    if (run === laatsteRun) $('#krivaal').textContent = weg ? 'Je bent offline. Deze score gaat de ranglijst op als je vandaag weer verbinding hebt.' : e.message === '409' ? 'Er staat een nieuwe dagtoren klaar. Deze poging telt niet meer mee.' : 'De ranglijst kon je score niet opslaan.';
    if (e.message === '409') haalDag();
  }
}
function opnieuw() { if (echt - doodT < 0.9) return; const r = laatsteRun; if (r && r.modus === 'dag' && !r.verstuurd) stuur(r); speel(modus); }
function pauze(v) { if (v) { stand = 'pauze'; $('#pauze').hidden = false; geluid.pauze(true); } else { $('#pauze').hidden = true; stand = 'spel'; geluid.pauze(false); toets.clear(); } }
document.addEventListener('visibilitychange', () => { if (document.hidden && stand === 'spel') pauze(true); });

/* ---------- knoppen ---------- */
document.addEventListener('click', e => { if (e.target.closest('button')) { geluid.start(); fx.klik(); } });
$('#speel').onclick = () => speel('dag'); $('#oefen').onclick = () => speel('oefen'); $('#weer').onclick = opnieuw;
$('#naarmenu').onclick = () => { const r = laatsteRun; if (r?.modus === 'dag' && !r.verstuurd) stuur(r).then(dagregel); menu(); };
$('#stop').onclick = () => pauze(true); $('#verder').onclick = () => pauze(false); $('#opgeven').onclick = () => { geluid.pauze(false); $('#pauze').hidden = true; sim.dood = true; sterf(); };
$('#naamform').onsubmit = e => { e.preventDefault(); const n = $('#naam').value.trim(); if (!n) return $('#naam').focus(); st.naam = n; bewaar(); $('#naam').blur(); $('#naamform').hidden = true; stuur(laatsteRun); };
$('#deel').onclick = async () => { const t = `Ik haalde ${m1(laatsteRun.dm)} m in ${SPELLEN[spel].titel}. Kom jij hoger?`, url = location.origin; try { if (navigator.share) await navigator.share({ title: 'Versteen', text: t, url }); else { await navigator.clipboard.writeText(`${t} ${url}`); $('#deel').textContent = 'Gekopieerd'; setTimeout(() => { $('#deel').textContent = 'Daag iemand uit'; }, 1600); } } catch {} };
const gknop = () => { $('#geluid').textContent = st.geluid ? 'Geluid aan' : 'Geluid uit'; $('#geluid').setAttribute('aria-pressed', st.geluid); geluid.zet(st.geluid); }; gknop();
$('#geluid').onclick = () => { st.geluid = !st.geluid; bewaar(); gknop(); };
document.querySelectorAll('[data-open]').forEach(b => { b.onclick = () => { const d = $('#' + b.dataset.open); if (d.id === 'lijst') { $('#lijsttitel').textContent = SPELLEN[spel].titel + ' vandaag'; ranglijst(); } if (d.id === 'winkel') winkel(); if (d.id === 'uitdagingen') toonUitd(); if (d.id === 'prestaties') toonPrest(); if (d.id === 'opdrachten') toonOpdr($('#opdrlijst')); d.showModal(); }; });
document.querySelectorAll('dialog').forEach(d => d.addEventListener('click', e => { if (e.target === d || e.target.closest('[data-dicht]')) d.close(); }));
async function ranglijst() {
  const vul = () => { const ol = $('#ranglijst'); if (!data.lijst.length) { ol.innerHTML = '<li class="niks"></li>'; ol.firstChild.textContent = data.los ? 'De ranglijst is nu niet bereikbaar.' : 'Nog niemand vandaag. Speel een ronde en je staat bovenaan.'; return; }
    ol.replaceChildren(...data.lijst.map((r, i) => { const li = document.createElement('li'); li.className = r.ik ? 'ik' : ''; for (const t of [i + 1, r.naam, m1(r.dm) + ' m']) { const s = document.createElement('span'); s.textContent = t; li.append(s); } return li; })); };
  vul(); await haalDag(); vul();
}
function sterren(n) { const s = document.createElement('span'); s.className = 'sterren'; s.setAttribute('role', 'img'); s.setAttribute('aria-label', `${n} van 3 sterren`); for (let i = 0; i < 3; i++) { const e = document.createElement('i'); if (i < n) e.className = 'vol'; s.append(e); } return s; }
const maak = (t, tekst) => { const e = document.createElement(t); e.textContent = tekst; return e; };
function toonUitd() {
  const tot = telSterren(st.sterren); $('#sterstand').textContent = `Je hebt ${tot} van de ${UITDAGINGEN.length * 3} sterren. Elke nieuwe ster is 30 munten waard.`;
  $('#uitdlijst').replaceChildren(...UITDAGINGEN.map(u => { const b = document.createElement('button'), dicht = tot < u.nodig; b.disabled = dicht;
    b.append(maak('b', u.titel), sterren(st.sterren[u.id] || 0), maak('small', dicht ? `Open bij ${u.nodig} sterren` : `${SPELLEN[u.spel].titel}. ${u.tekst} Sterren bij ${u.doelen.join(', ')} ${u.meet === 'munten' ? 'munten' : 'm'}.`));
    b.onclick = () => { $('#uitdagingen').close(); kies(u.spel); uitd = u; speel('uitd'); }; return b; }));
}
function toonPrest() {
  $('#preststand').textContent = `${st.prest.length} van ${PRESTATIES.length} gehaald`;
  const af = p => st.prest.includes(p.id), deel = p => Math.min(1, (st.tellers[p.teller] || 0) / p.doel);
  $('#prestlijst').replaceChildren(...[...PRESTATIES].sort((a, b) => af(a) - af(b) || deel(b) - deel(a)).map(p => { const li = document.createElement('li'), balk = document.createElement('div'), i = document.createElement('i'); li.className = af(p) ? 'af' : ''; balk.className = 'balk'; i.style.width = (af(p) ? 100 : deel(p) * 100) + '%'; balk.append(i);
    li.append(maak('b', p.titel), maak('span', af(p) ? '' : `${Math.floor(st.tellers[p.teller] || 0).toLocaleString('nl')}/${p.doel.toLocaleString('nl')}`), maak('span', `${p.tekst}. Beloning: ${beloning(p)}.`), balk); return li; }));
}
let portretten, tab = 'skin';
document.querySelectorAll('[data-tab]').forEach(b => { b.onclick = () => { tab = b.dataset.tab; winkel(); }; });
const KAST = { skin: [UITERLIJK, 'skins', 'skin'], spoor: [SPOREN, 'sporen', 'spoor'], beeld: [BEELDEN, 'stijlen', 'stijl'] };
function winkel() {
  document.querySelectorAll('[data-tab]').forEach(b => b.setAttribute('aria-selected', b.dataset.tab === tab)); const [lijst, bezit, aan] = KAST[tab];
  if (!portretten) { // teken elk poppetje één keer
    const r = new THREE.WebGLRenderer({ antialias: true, alpha: true }); r.setSize(220, 220); const s = new THREE.Scene(), c = new THREE.PerspectiveCamera(30, 1, 0.1, 20); c.position.set(1.7, 1.7, 4.1); c.lookAt(0, 0.98, 0); s.add(new THREE.HemisphereLight(0xffffff, 0x99a5b0, 2.2)); const z = new THREE.DirectionalLight(0xffffff, 2); z.position.set(2, 3, 3); s.add(z);
    portretten = UITERLIJK.map((_, i) => { const f = figuur(i); s.add(f); r.render(s, c); s.remove(f); return r.domElement.toDataURL(); }); r.dispose(); r.forceContextLoss();
  }
  $('#skins').replaceChildren(...lijst.map((u, i) => {
    const heb = st[bezit].includes(i), b = document.createElement('button'), t = document.createElement('span'), via = !heb && u.prijs === undefined && PRESTATIES.find(p => p.geeft?.[0] === tab && p.geeft[1] === i);
    let plaat; if (tab === 'skin') { plaat = new Image(); plaat.src = portretten[i]; plaat.alt = ''; } else { plaat = document.createElement('div'); plaat.className = 'staal'; for (const k of u.k || []) { const v = document.createElement('i'); v.style.background = '#' + k.toString(16).padStart(6, '0'); plaat.append(v); } }
    t.textContent = st[aan] === i ? 'Aan' : heb ? 'Aantrekken' : via ? `Via prestatie ${via.titel}` : st.munten >= u.prijs ? `Koop voor ${u.prijs}` : `Nog ${u.prijs - st.munten} munten`;
    b.append(plaat, u.naam, t); b.setAttribute('aria-pressed', st[aan] === i); b.disabled = !!via;
    b.onclick = () => { if (!heb) { if (st.munten < u.prijs) return fx.leeg(); st.munten -= u.prijs; st[bezit].push(i); fx.record(); if (tab === 'skin') teller('skins', st.skins.length); } st[aan] = i; bewaar(); if (tab === 'skin') kleed(); winkel(); dagregel(); };
    return b;
  }));
}

/* ---------- installeren ---------- */
if ('serviceWorker' in navigator) navigator.serviceWorker.register(body.dataset.sw, { scope: '/', updateViaCache: 'none' }).catch(() => {});
const app = matchMedia('(display-mode: standalone), (display-mode: fullscreen)').matches || navigator.standalone, ios = /iPhone|iPad|iPod/.test(navigator.userAgent) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
let vraag = null;
addEventListener('beforeinstallprompt', e => { e.preventDefault(); vraag = e; $('#installeer').hidden = false; });
addEventListener('appinstalled', () => { $('#installeer').hidden = true; });
if (ios && !app) $('#installeer').hidden = false;
$('#installeer').onclick = async () => { if (!vraag) return $('#ios').showModal(); vraag.prompt(); await vraag.userChoice; vraag = null; $('#installeer').hidden = true; };

/* ---------- game kiezen ---------- */
function toonSpel() { const s = SPELLEN[spel]; $('#titel').textContent = s.titel; $('#uitleg').textContent = s.uitleg; body.classList.toggle('stuiter', isS()); document.querySelectorAll('[data-spel]').forEach(b => b.setAttribute('aria-checked', b.dataset.spel === spel)); }
function kies(s) { if (s === spel) return; spel = st.spel = s; bewaar(); toonSpel(); data = alle[s] || leegDag(); nieuw('dag'); dagregel(); haalDag().then(() => { if (stand === 'menu' && spel === s) nieuw('dag'); }); }
document.querySelectorAll('[data-spel]').forEach(b => { b.onclick = () => kies(b.dataset.spel); }); toonSpel();

/* ---------- hud ---------- */
let hudVast = {};
const zet = (k, v, f) => { if (hudVast[k] !== v) { hudVast[k] = v; f(v); } };
function hud() {
  const dm = Math.floor(sim.hoogte * 10), afst = Math.max(0, sim.p.y - sim.lava);
  zet('h', Math.floor(sim.hoogte), v => { $('#hoogte').textContent = v; }); zet('m', st.munten + sim.munten, v => { $('#hudmunt').textContent = v; });
  zet('l', Math.round(afst), v => { $('#lavameter span').textContent = `Lava ${v} m onder je`; });
  zet('s', sim.steen, v => document.querySelectorAll('#ladingen i').forEach((e, i) => e.classList.toggle('vol', i < v)));
  const boven = modus === 'dag' && data.lijst.filter(r => !r.ik && r.dm > dm).at(-1);
  zet('d', boven ? `${boven.naam} op ${Math.round(boven.dm / 10)} m` : modus === 'dag' && data.lijst.some(r => !r.ik) ? 'Hoogste van vandaag' : '', v => { $('#doel').textContent = v; });
  zet('g', Math.round(Math.max(0, 1 - (afst - 2) / 9) * 20) / 20, v => { $('#gloed').style.opacity = v; });
}

/* ---------- lus ---------- */
let vorig = 0, rest = 0, traagTel = 0; const STAP = 1 / 120, kijk = new THREE.Vector3();
function beeld(nu) {
  let dt = Math.min(0.05, (nu - vorig) / 1000 || 0); const ruw = (nu - vorig) / 1000; vorig = nu;
  if (stand === 'pauze') return;
  if (stand === 'spel' && ruw > 0.024 && ruw < 0.2) { if (++traagTel > 90 && dpr > 1) { dpr = Math.max(1, dpr - 0.35); traagTel = 0; maat(); } } else traagTel = Math.max(0, traagTel - 1);
  echt += dt; const p = sim.p;
  if (stand === 'spel') {
    if (traag > 0) { traag -= dt; dt *= 0.25; }
    rest += dt; let inv = invoer(); 
    while (rest >= STAP && stand === 'spel') {
      rest -= STAP; sim.stap(STAP, inv); if (inv.spring || inv.versteen) { kn.spring = kn.versteen = false; inv = { ...inv, spring: false, versteen: false }; }
      if (sim.begonnen && sim.t >= padT) { padT += 1 / 6; if (pad.length < 12000) pad.push(Math.round(p.x * 10), Math.round(p.y * 10), Math.round(p.z * 10)); }
      if (sim.gebeurt.length) verwerk();
    }
    if (stand === 'spel') { hud(); geluid.maat(Math.max(0, 1 - (p.y - sim.lava) / 18)); }
  } else if (stand === 'klaar') sim.lava += dt * 0.6;

  // spoor achter het poppetje
  if (stand === 'spel' && st.spoor && sim.begonnen && (spoorT -= dt) < 0 && Math.hypot(p.vx, p.vy, p.vz) > 4) { spoorT = 0.05; wereld.strooi(p.x, p.y + 0.4, p.z, 1, SPOREN[st.spoor].k, { vy: 0.6, spreid: 0.7, g: 1.5, leven: 0.8, maat: 0.2 }); }
  // poppetje
  const v = Math.hypot(p.vx, p.vz); fase += dt * v * 1.9; plet += (0 - plet) * Math.min(1, dt * 14);
  ik.position.set(p.x, p.y, p.z); let dr = p.kijk - ik.rotation.y; dr = Math.atan2(Math.sin(dr), Math.cos(dr)); ik.rotation.y += dr * Math.min(1, dt * 16);
  ik.scale.set(1 + plet * 0.6, 1 - plet, 1 + plet * 0.6); loopstand(ik, fase, v, !p.grond);
  if (stand === 'menu') { ik.rotation.y = 0.75 + Math.sin(echt * 0.7) * 0.25; loopstand(ik, 0, 0, false); ik.armen[1].rotation.x = -2.7 + Math.sin(echt * 6) * 0.3; }
  for (const g of geesten) {
    const n = g.pad.length / 3, k = sim.t * 6, i = Math.floor(k); if (i >= n - 1 || stand === 'menu') { g.f.visible = stand !== 'menu' && k < n + 6; continue; }
    const a = i * 3, f = k - i, q = o => (g.pad[a + o] + (g.pad[a + 3 + o] - g.pad[a + o]) * f) / 10, dx = g.pad[a + 3] - g.pad[a], dz = g.pad[a + 5] - g.pad[a + 2], dy = g.pad[a + 4] - g.pad[a + 1];
    g.f.position.set(q(0), q(1), q(2)); if (dx || dz) g.f.rotation.y = Math.atan2(dx, dz); loopstand(g.f, k * 2.4, Math.hypot(dx, dz) * 0.6, Math.abs(dy) > 3); g.f.visible = Math.abs(g.f.position.y - p.y) < 40;
  }
  wereld.sync(sim, echt);

  // camera draait met de toren mee
  if (stand === 'menu') {
    const smal = cam.aspect < 1; cam.fov = cam.fovBasis; cam.position.set(smal ? 13.5 : 14.5, smal ? 2.2 : 2.6, smal ? 7.4 : 6.6); kijk.set(smal ? 9.6 : 7.4, smal ? -2.4 : 1.5, smal ? -0.4 : 1.2); cam.updateProjectionMatrix(); cam.lookAt(kijk); wereld.schaduw.visible = true;
  } else {
    const st_ = isS(), h = Math.atan2(p.z, p.x); let dh = h - camH; dh = Math.atan2(Math.sin(dh), Math.cos(dh)); camH += dh * Math.min(1, dt * 5);
    if (![...vingers.values()].some(q => q.soort === 'kijk')) yaw += (0 - yaw) * Math.min(1, dt * 1.2);
    const doelY = st_ ? Math.max(sim.hoogte + 2.5, p.y - 1) : p.y; camY += (doelY - camY) * Math.min(1, dt * (Math.abs(doelY - camY) > 5 ? 9 : 5));
    const a = camH - 0.72 + yaw, R = cam.aspect < 1 ? 20 : 18.5; schud = Math.max(0, schud - dt); const s = rustig ? 0 : schud * 0.7;
    cam.position.set(Math.cos(a) * R + (Math.random() - 0.5) * s, Math.max(sim.lava + 1.5, camY + 6.2) + (Math.random() - 0.5) * s, Math.sin(a) * R + (Math.random() - 0.5) * s);
    const vh = camH + 0.12; kijk.set(Math.cos(vh) * 9.6, camY + 1.7, Math.sin(vh) * 9.6);
    if (st_) { const W = cam.aspect < 1 ? 25 : 24; cam.position.set(Math.cos(camH + yaw) * W + (Math.random() - 0.5) * s, camY + 3 + (Math.random() - 0.5) * s, Math.sin(camH + yaw) * W); kijk.set(0, camY + 0.6, 0); }
    cam.lookAt(kijk);
    const fov = cam.fovBasis + (p.vy > (isS() ? 18 : 14) ? 5 : 0); cam.fov = (cam.fov || fov) + (fov - cam.fov) * Math.min(1, dt * 6); cam.updateProjectionMatrix();
  }
  wereld.omgeving(cam, stand === 'menu' ? 0 : camY, stand === 'menu' ? -4 : sim.lava, echt, dt);
  if (stand !== 'spel') $('#gloed').style.opacity = 0;
  renderer.render(scene, cam);
}

function leegDag() { return { dag: lokaal(), seed: +lokaal().replaceAll('-', ''), lijst: [], geesten: [], beelden: [], ik: null }; }
data = leegDag(); nieuw('dag'); $('#menumunt').textContent = st.munten;
renderer.setAnimationLoop(beeld);
document.fonts?.load('700 44px Rubik');
haalDag().then(() => { if (stand === 'menu') nieuw('dag'); });
if (location.hostname === 'localhost') window.v = { get sim() { return sim; }, get stand() { return stand; }, st, kn, toets, beeld, renderer, speel, kies, wereld, cam, get data() { return data; } };
