--!strict
-- Prestaties, uitdagingen, opdrachten en vrij te spelen dingen. Zelfde lijst als js/doelen.js.
-- Nummers van dingen tellen vanaf 0 (0 = wat iedereen heeft).
local Toren = require(script.Parent.Toren)

export type Geeft = { soort: string, nr: number }
export type Prestatie = { id: string, titel: string, tekst: string, teller: string, doel: number, munten: number, geeft: Geeft? }
export type Opties = { lavaX: number?, zwaar: number?, smal: number?, wind: number?, maxSteen: number?, brokkel: boolean?, drijf: boolean?, feest: boolean?, nacht: boolean? }
export type Uitdaging = { id: string, spel: string, titel: string, tekst: string, nodig: number, doelen: { number }, meet: string, seed: number, opties: Opties }
export type Ding = { naam: string, prijs: number?, k: { number }?, vorm: string?, robux: boolean? }
export type Aanbod = { id: number, naam: string, tekst: string, munten: number, geeft: { Geeft }? }
export type Opdracht = { i: number, n: number, v: number }
export type Profiel = {
	munten: number, tellers: { [string]: number }, prest: { [string]: boolean }, sterren: { [string]: number },
	heb: { [string]: { [string]: boolean } }, aan: { [string]: number },
	opdrDag: number, opdr: { Opdracht }, laatsteDag: number, bestDag: number, best: { [string]: number }, bonnen: { string },
}

local Doelen = {}
Doelen.MAX = { hoogte = true, hoogteS = true, vaart = true, eerlijk = true, sterren = true, hoeden = true } :: { [string]: boolean }

local function P(id: string, titel: string, tekst: string, teller: string, doel: number, munten: number, soort: string?, nr: number?): Prestatie
	return { id = id, titel = titel, tekst = tekst, teller = teller, doel = doel, munten = munten, geeft = if soort and nr then { soort = soort, nr = nr } else nil }
end
Doelen.PRESTATIES = {
	P("steen1", "Eerste steen", "Versteen één keer", "versteen", 1, 10),
	P("steen100", "Beeldhouwer", "Versteen 100 keer", "versteen", 100, 75, "beeld", 1),
	P("steen500", "Steengroeve", "Versteen 500 keer", "versteen", 500, 200, "hoed", 8),
	P("v50", "Uit de tuin", "Haal 50 m in Versteen", "hoogte", 50, 30),
	P("v100", "Voorbij het rif", "Haal 100 m in Versteen", "hoogte", 100, 75, "spoor", 1),
	P("v150", "Koude voeten", "Haal 150 m in Versteen", "hoogte", 150, 150, "beeld", 2),
	P("v250", "Hoogtevrees", "Haal 250 m in Versteen", "hoogte", 250, 400, "hoed", 9),
	P("s75", "Opgewarmd", "Haal 75 m in Stuiter", "hoogteS", 75, 30),
	P("s150", "Springveer", "Haal 150 m in Stuiter", "hoogteS", 150, 75, "spoor", 2),
	P("s300", "Niet te stoppen", "Haal 300 m in Stuiter", "hoogteS", 300, 300, "hoed", 10),
	P("eerlijk", "Op eigen benen", "Haal 100 m in Stuiter zonder te verstenen", "eerlijk", 100, 100),
	P("vaart15", "Op dreef", "Haal een vaart van 15", "vaart", 15, 40),
	P("vaart40", "Zonder rem", "Haal een vaart van 40", "vaart", 40, 150, "spoor", 3),
	P("nipper", "Op het nippertje", "Versteen 5 keer met de lava vlak onder je", "nipper", 5, 60),
	P("samen25", "Op andermans schouders", "Sta op 25 beelden van anderen", "vreemd", 25, 100, "beeld", 3),
	P("veer50", "Vliegbrevet", "Gebruik 50 springkussens", "veer", 50, 60),
	P("km1", "Kilometer", "Klim samen 1.000 m", "klim", 1000, 75),
	P("km10", "Tien kilometer", "Klim samen 10.000 m", "klim", 10000, 400, "beeld", 4),
	P("munt1000", "Spaarder", "Pak 1.000 munten", "munten", 1000, 100),
	P("dagen7", "Stamgast", "Speel op 7 verschillende dagen", "dagen", 7, 100, "spoor", 4),
	P("opdr10", "Klusser", "Rond 10 opdrachten af", "opdr", 10, 100),
	P("ster8", "Sterrenkijker", "Verdien 8 sterren bij de uitdagingen", "sterren", 8, 100, "spoor", 5),
	P("ster30", "Alles gehaald", "Verdien alle 30 sterren", "sterren", 30, 500, "hoed", 11),
	P("kast6", "Volle kast", "Bezit 6 hoeden", "hoeden", 6, 100),
}

local function U(nr: number, id: string, spel: string, titel: string, tekst: string, nodig: number, doelen: { number }, opties: Opties, meet: string?): Uitdaging
	return { id = id, spel = spel, titel = titel, tekst = tekst, nodig = nodig, doelen = doelen, opties = opties, meet = meet or "m", seed = 7000 + nr * 131 }
end
Doelen.UITDAGINGEN = {
	U(0, "sprint", "versteen", "Lavasprint", "De lava stijgt anderhalf keer zo snel.", 0, { 25, 50, 90 }, { lavaX = 1.5 }),
	U(1, "munt", "stuiter", "Muntjacht", "Alleen munten tellen.", 0, { 25, 60, 130 }, {}, "munten"),
	U(2, "maan", "versteen", "Maanspringen", "Weinig zwaartekracht, dus je zweeft.", 2, { 25, 50, 90 }, { zwaar = 0.6, lavaX = 0.9 }),
	U(3, "smal", "stuiter", "Smalle steentjes", "Alle blokken zijn een stuk kleiner.", 4, { 40, 90, 160 }, { smal = 0.68 }),
	U(4, "brok", "versteen", "Brokkeldag", "Elk gewoon blok valt onder je weg.", 6, { 25, 50, 90 }, { brokkel = true }),
	U(5, "storm", "stuiter", "Storm", "De wind duwt je heen en weer.", 9, { 50, 100, 180 }, { wind = 4 }),
	U(6, "een", "versteen", "Eén beeld", "Je kunt maar één kristal dragen.", 12, { 40, 80, 130 }, { maxSteen = 1, lavaX = 1.15 }),
	U(7, "nacht", "stuiter", "Nachtklim", "Je ziet alleen wat dichtbij is.", 15, { 70, 140, 240 }, { nacht = true }),
	U(8, "drijf", "versteen", "Losgeslagen", "Geen blok blijft op zijn plek.", 18, { 25, 50, 90 }, { drijf = true }),
	U(9, "feest", "stuiter", "Springfeest", "Overal springkussens, dus hou koers.", 21, { 120, 250, 400 }, { feest = true }),
}
Doelen.DINGEN = {
	hoed = {
		{ naam = "Geen hoed", prijs = 0 }, { naam = "Plukje", prijs = 60, vorm = "plukje" }, { naam = "Hoorns", prijs = 120, vorm = "hoorns" },
		{ naam = "Antenne", prijs = 200, vorm = "antenne" }, { naam = "Pet", prijs = 320, vorm = "pet" }, { naam = "Vlam", prijs = 480, vorm = "vlam" },
		{ naam = "Halo", prijs = 700, vorm = "halo" }, { naam = "Kroon", prijs = 1200, vorm = "kroon" },
		{ naam = "Graniethelm", vorm = "helm" }, { naam = "Wolkje", vorm = "wolk" }, { naam = "Kikkerogen", vorm = "ogen" }, { naam = "Sterrenkroon", vorm = "sterren" },
		{ naam = "Kristalkroon", vorm = "kristal", robux = true },
	},
	spoor = {
		{ naam = "Geen spoor", prijs = 0 }, { naam = "Vonken", k = { 0xff5a2b, 0xffb02e } }, { naam = "Blaadjes", k = { 0x7bd14f, 0x3f7d43 } },
		{ naam = "Regenboog", k = { 0xff4f6d, 0xffc93c, 0x3df0a2, 0x54a8ff, 0xb07bff } }, { naam = "Sneeuw", k = { 0xffffff, 0xcff3ff } },
		{ naam = "Sterrenstof", k = { 0xffe45c, 0xffffff, 0xa58bff } }, { naam = "Bellen", prijs = 250, k = { 0x54f0ff, 0x9fe8ff } },
		{ naam = "Kristalspoor", k = { 0x54f0ff, 0xff7ae0, 0xffffff }, robux = true },
	},
	beeld = {
		{ naam = "Graniet", prijs = 0, k = { 0x9aa5ae, 0x86929c, 0x727d87 } }, { naam = "Klei", k = { 0xd98a5b, 0xc06f43, 0x9c5432 } },
		{ naam = "IJs", k = { 0xc9f2ff, 0x8fdcf7, 0x62bfe4 } }, { naam = "Jade", k = { 0x7fe0ae, 0x45b884, 0x2c8a61 } },
		{ naam = "Goud", k = { 0xffdf6b, 0xf0b51f, 0xc48a08 } }, { naam = "Obsidiaan", prijs = 400, k = { 0x4a3f63, 0x322a47, 0x211b31 } },
		{ naam = "Kristal", k = { 0x9ffbff, 0x54d8f0, 0x2f9fc4 }, robux = true },
	},
} :: { [string]: { Ding } }

Doelen.OPDRACHTEN = {
	{ teller = "versteen", tekst = "Versteen %d keer", keus = { 8, 12, 15 }, munten = 40 }, { teller = "hoogte", tekst = "Klim in Versteen naar %d meter", keus = { 40, 60, 80 }, munten = 60 },
	{ teller = "munten", tekst = "Pak %d munten", keus = { 30, 45, 60 }, munten = 35 }, { teller = "vaart", tekst = "Haal een vaart van %d", keus = { 6, 8, 10 }, munten = 50 },
	{ teller = "klim", tekst = "Klim %d meter in totaal", keus = { 150, 200, 250 }, munten = 45 }, { teller = "kristal", tekst = "Pak %d kristallen", keus = { 8, 12 }, munten = 35 },
	{ teller = "hoogteS", tekst = "Kom in Stuiter %d meter hoog", keus = { 60, 100, 150 }, munten = 60 }, { teller = "veer", tekst = "Gebruik %d springkussens", keus = { 4, 7 }, munten = 40 },
}

-- Te koop met Robux. Alleen uiterlijk en munten, nooit hoogte of extra kansen.
-- Maak de producten op create.roblox.com (Monetization, Developer Products) en zet de nummers hier. 0 = niet te koop.
Doelen.ROBUX = {
	{ id = 3753040390, naam = "Zakje munten", tekst = "300 munten", munten = 300 },
	{ id = 3753040471, naam = "Kist munten", tekst = "1.000 munten", munten = 1000 },
	{ id = 3753040477, naam = "Schatkamer", tekst = "3.000 munten", munten = 3000 },
	{ id = 3753040485, naam = "Kristalpakket", tekst = "Kristalkroon, kristalspoor en kristallen beelden", munten = 0, geeft = { { soort = "hoed", nr = 12 }, { soort = "spoor", nr = 7 }, { soort = "beeld", nr = 6 } } },
} :: { Aanbod }
function Doelen.aanbod(id: number): Aanbod?
	if id <= 0 then return nil end
	for _, a in Doelen.ROBUX do if a.id == id then return a end end
	return nil
end
function Doelen.heeftAl(p: Profiel, a: Aanbod): boolean
	local g = a.geeft
	return g ~= nil and p.heb[g[1].soort][tostring(g[1].nr)] == true
end
-- Verwerkt een aankoop precies één keer; hetzelfde bonnummer telt nooit dubbel.
function Doelen.koop(p: Profiel, a: Aanbod, bon: string): boolean
	if table.find(p.bonnen, bon) then return false end
	table.insert(p.bonnen, bon)
	if #p.bonnen > 100 then table.remove(p.bonnen, 1) end
	if Doelen.heeftAl(p, a) then p.munten += 1000 end -- toch dubbel gekocht: dan munten
	p.munten += a.munten
	for _, g in a.geeft or {} do p.heb[g.soort][tostring(g.nr)] = true end
	return true
end

function Doelen.nieuwProfiel(): Profiel
	return {
		munten = 0, tellers = {}, prest = {}, sterren = {}, heb = { hoed = { ["0"] = true }, spoor = { ["0"] = true }, beeld = { ["0"] = true } },
		aan = { hoed = 0, spoor = 0, beeld = 0 }, opdrDag = 0, opdr = {}, laatsteDag = 0, bestDag = 0, best = {}, bonnen = {},
	}
end

function Doelen.nieuweDag(p: Profiel, dag: number)
	if p.bestDag ~= dag then p.bestDag = dag; p.best = {} end
	if p.opdrDag == dag then return end
	local r = Toren.rng(dag * 31 + 7)
	local over: { number } = {}
	for i = 1, #Doelen.OPDRACHTEN do table.insert(over, i) end
	p.opdrDag = dag; p.opdr = {}
	for _ = 1, 3 do
		local i = table.remove(over, 1 + math.floor(r() * #over)) :: number
		local keus = Doelen.OPDRACHTEN[i].keus
		table.insert(p.opdr, { i = i, n = keus[1 + math.floor(r() * #keus)], v = 0 })
	end
end

function Doelen.telSterren(p: Profiel): number
	local n = 0
	for _, v in p.sterren do n += v end
	return n
end
function Doelen.sterrenVoor(u: Uitdaging, waarde: number): number
	local n = 0
	for _, d in u.doelen do if waarde >= d then n += 1 end end
	return n
end
function Doelen.uitdaging(id: string): Uitdaging?
	for _, u in Doelen.UITDAGINGEN do if u.id == id then return u end end
	return nil
end
function Doelen.prestatieVoor(soort: string, nr: number): Prestatie?
	for _, p in Doelen.PRESTATIES do
		local g = p.geeft
		if g and g.soort == soort and g.nr == nr then return p end
	end
	return nil
end

-- Telt iets mee. Geeft terug wat er net gehaald is: { soort = "prestatie" | "opdracht", titel, munten }
export type Gehaald = { soort: string, titel: string, tekst: string, munten: number, id: string? }
function Doelen.tel(p: Profiel, teller: string, n: number, uit: { Gehaald })
	local oud, max = p.tellers[teller] or 0, Doelen.MAX[teller]
	p.tellers[teller] = if max then math.max(oud, n) else oud + n
	for _, pr in Doelen.PRESTATIES do
		if pr.teller == teller and not p.prest[pr.id] and p.tellers[teller] >= pr.doel then
			p.prest[pr.id] = true; p.munten += pr.munten
			local g, extra = pr.geeft, ""
			if g then
				p.heb[g.soort][tostring(g.nr)] = true
				extra = " en " .. string.lower(Doelen.DINGEN[g.soort][g.nr + 1].naam)
			end
			table.insert(uit, { soort = "prestatie", titel = pr.titel, tekst = `Prestatie gehaald: {pr.munten} munten{extra}`, munten = pr.munten, id = pr.id })
			if g and g.soort == "hoed" then Doelen.telHoeden(p, uit) end
		end
	end
	for _, o in p.opdr do
		local def = Doelen.OPDRACHTEN[o.i]
		if def and def.teller == teller and o.v < o.n then
			o.v = math.min(o.n, if max then math.max(o.v, n) else o.v + n)
			if o.v >= o.n then
				p.munten += def.munten
				table.insert(uit, { soort = "opdracht", titel = "Opdracht klaar", tekst = `{def.munten} munten verdiend`, munten = def.munten })
				Doelen.tel(p, "opdr", 1, uit)
			end
		end
	end
end
function Doelen.telHoeden(p: Profiel, uit: { Gehaald })
	local n = 0
	for _ in p.heb.hoed do n += 1 end
	Doelen.tel(p, "hoeden", n, uit)
end

function Doelen.aanpasser(o: Opties): ((Toren.Blok) -> ())?
	if o.brokkel then return function(b) if b.soort == "gewoon" then b.soort = "brokkel" end end end
	local smal = o.smal
	if smal then return function(b) if b.soort ~= "start" then b.hx *= smal; b.hz *= smal end end end
	if o.feest then return function(b) if b.soort == "gewoon" and b.idx % 2 == 1 then b.soort = "veer"; b.hx = 1.1; b.hz = 1.1 end end end
	if o.drijf then
		return function(b)
			if b.soort ~= "gewoon" or b.idx < 2 then return end
			b.soort = "beweeg"; b.gaat = { x = math.cos(b.hoek), y = 0, z = math.sin(b.hoek) }
			b.ampl = 0.9; b.w = 1.5; b.fase = b.idx * 1.7
		end
	end
	return nil
end
return Doelen
