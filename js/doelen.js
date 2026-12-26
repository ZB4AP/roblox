// Alles om naartoe te spelen: prestaties, uitdagingen en vrij te spelen dingen.
// Een prestatie kijkt naar één teller. 'max' tellers onthouden de beste waarde, de rest telt op.
export const MAXTELLERS = ['hoogte', 'hoogteS', 'vaart', 'eerlijk', 'sterren', 'skins'];
const P = (id, titel, tekst, teller, doel, munten, geeft) => ({ id, titel, tekst, teller, doel, munten, geeft });
export const PRESTATIES = [
  P('steen1', 'Eerste steen', 'Versteen één keer', 'versteen', 1, 10),
  P('steen100', 'Beeldhouwer', 'Versteen 100 keer', 'versteen', 100, 75, ['beeld', 1]),
  P('steen500', 'Steengroeve', 'Versteen 500 keer', 'versteen', 500, 200, ['skin', 8]),
  P('v50', 'Uit de tuin', 'Haal 50 m in Versteen', 'hoogte', 50, 30),
  P('v100', 'Voorbij het rif', 'Haal 100 m in Versteen', 'hoogte', 100, 75, ['spoor', 1]),
  P('v150', 'Koude voeten', 'Haal 150 m in Versteen', 'hoogte', 150, 150, ['beeld', 2]),
  P('v250', 'Hoogtevrees', 'Haal 250 m in Versteen', 'hoogte', 250, 400, ['skin', 9]),
  P('s75', 'Opgewarmd', 'Haal 75 m in Stuiter', 'hoogteS', 75, 30),
  P('s150', 'Springveer', 'Haal 150 m in Stuiter', 'hoogteS', 150, 75, ['spoor', 2]),
  P('s300', 'Niet te stoppen', 'Haal 300 m in Stuiter', 'hoogteS', 300, 300, ['skin', 10]),
  P('eerlijk', 'Op eigen benen', 'Haal 100 m in Stuiter zonder te verstenen', 'eerlijk', 100, 100),
  P('vaart15', 'Op dreef', 'Haal een vaart van 15', 'vaart', 15, 40),
  P('vaart40', 'Zonder rem', 'Haal een vaart van 40', 'vaart', 40, 150, ['spoor', 3]),
  P('nipper', 'Op het nippertje', 'Versteen 5 keer met de lava vlak onder je', 'nipper', 5, 60),
  P('samen25', 'Op andermans schouders', 'Sta op 25 beelden van anderen', 'vreemd', 25, 100, ['beeld', 3]),
  P('veer50', 'Vliegbrevet', 'Gebruik 50 springkussens', 'veer', 50, 60),
  P('km1', 'Kilometer', 'Klim samen 1.000 m', 'klim', 1000, 75),
  P('km10', 'Tien kilometer', 'Klim samen 10.000 m', 'klim', 10000, 400, ['beeld', 4]),
  P('munt1000', 'Spaarder', 'Pak 1.000 munten', 'munten', 1000, 100),
  P('dagen7', 'Stamgast', 'Speel op 7 verschillende dagen', 'dagen', 7, 100, ['spoor', 4]),
  P('opdr10', 'Klusser', 'Rond 10 opdrachten af', 'opdr', 10, 100),
  P('ster8', 'Sterrenkijker', 'Verdien 8 sterren bij de uitdagingen', 'sterren', 8, 100, ['spoor', 5]),
  P('ster30', 'Alles gehaald', 'Verdien alle 30 sterren', 'sterren', 30, 500, ['skin', 11]),
  P('kast6', 'Volle kast', 'Bezit 6 poppetjes', 'skins', 6, 100),
];
// nodig = sterren om hem te openen, doelen = grens voor 1, 2 en 3 sterren
const U = (id, spel, titel, tekst, nodig, doelen, opties, meet = 'm') => ({ id, spel, titel, tekst, nodig, doelen, opties, meet });
export const UITDAGINGEN = [
  U('sprint', 'versteen', 'Lavasprint', 'De lava stijgt anderhalf keer zo snel.', 0, [25, 50, 90], { lavaX: 1.5 }),
  U('munt', 'stuiter', 'Muntjacht', 'Alleen munten tellen.', 0, [25, 60, 130], { munten: true }, 'munten'),
  U('maan', 'versteen', 'Maanspringen', 'Weinig zwaartekracht, dus je zweeft.', 2, [25, 50, 90], { zwaar: 0.6, lavaX: 0.9 }),
  U('smal', 'stuiter', 'Smalle steentjes', 'Alle blokken zijn een stuk kleiner.', 4, [40, 90, 160], { smal: 0.68 }),
  U('brok', 'versteen', 'Brokkeldag', 'Elk gewoon blok valt onder je weg.', 6, [25, 50, 90], { brokkel: true }),
  U('storm', 'stuiter', 'Storm', 'De wind duwt je heen en weer.', 9, [50, 100, 180], { wind: 4 }),
  U('een', 'versteen', 'Eén beeld', 'Je kunt maar één kristal dragen.', 12, [40, 80, 130], { maxSteen: 1, lavaX: 1.15 }),
  U('nacht', 'stuiter', 'Nachtklim', 'Je ziet alleen wat dichtbij is.', 15, [70, 140, 240], { nacht: true }),
  U('drijf', 'versteen', 'Losgeslagen', 'Geen blok blijft op zijn plek.', 18, [25, 50, 90], { drijf: true }),
  U('feest', 'stuiter', 'Springfeest', 'Overal springkussens, dus hou koers.', 21, [120, 250, 400], { feest: true }),
];
export const SPOREN = [{ naam: 'Geen', prijs: 0 }, { naam: 'Vonken', k: [0xff5a2b, 0xffb02e] }, { naam: 'Blaadjes', k: [0x7bd14f, 0x3f7d43] }, { naam: 'Regenboog', k: [0xff4f6d, 0xffc93c, 0x3df0a2, 0x54a8ff, 0xb07bff] }, { naam: 'Sneeuw', k: [0xffffff, 0xcff3ff] }, { naam: 'Sterrenstof', k: [0xffe45c, 0xffffff, 0xa58bff] }, { naam: 'Bellen', prijs: 250, k: [0x54f0ff, 0x9fe8ff] }];
export const BEELDEN = [{ naam: 'Graniet', prijs: 0, k: [0x9aa5ae, 0x86929c, 0x727d87] }, { naam: 'Klei', k: [0xd98a5b, 0xc06f43, 0x9c5432] }, { naam: 'IJs', k: [0xc9f2ff, 0x8fdcf7, 0x62bfe4] }, { naam: 'Jade', k: [0x7fe0ae, 0x45b884, 0x2c8a61] }, { naam: 'Goud', k: [0xffdf6b, 0xf0b51f, 0xc48a08] }, { naam: 'Obsidiaan', prijs: 400, k: [0x4a3f63, 0x322a47, 0x211b31] }];

/** Past blokken aan voor een uitdaging; geeft niets terug als er niets te wijzigen is. */
export function aanpasser(o) {
  if (o.brokkel) return b => { if (b.soort === 'gewoon') b.soort = 'brokkel'; };
  if (o.smal) return b => { if (b.soort !== 'start') { b.hx *= o.smal; b.hz *= o.smal; } };
  if (o.feest) return b => { if (b.soort === 'gewoon' && b.idx % 2) { b.soort = 'veer'; b.hx = b.hz = 1.1; } };
  if (o.drijf) return b => { if (b.soort !== 'gewoon' || b.idx < 2) return; const h = Math.atan2(b.z, b.x); b.soort = 'beweeg'; b.gaat = { x: Math.cos(h), y: 0, z: Math.sin(h) }; b.ampl = 0.9; b.w = 1.5; b.fase = b.idx * 1.7; };
}
export const sterrenVoor = (u, waarde) => u.doelen.filter(d => waarde >= d).length;
export const telSterren = s => Object.values(s || {}).reduce((a, b) => a + b, 0);
/** Werkt de teller bij en geeft de prestaties terug die daardoor net gehaald zijn. */
export function tel(st, teller, n) {
  const t = st.tellers; t[teller] = MAXTELLERS.includes(teller) ? Math.max(t[teller] || 0, n) : (t[teller] || 0) + n;
  const nieuw = PRESTATIES.filter(p => p.teller === teller && !st.prest.includes(p.id) && t[teller] >= p.doel);
  for (const p of nieuw) { st.prest.push(p.id); st.munten += p.munten; if (p.geeft) { const l = st[{ skin: 'skins', spoor: 'sporen', beeld: 'stijlen' }[p.geeft[0]]]; if (!l.includes(p.geeft[1])) l.push(p.geeft[1]); } }
  return nieuw;
}
