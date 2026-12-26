--!strict
-- Bouwt de toren uit een seed. Zelfde rekenwerk als js/level.js en js/stuiter.js,
-- dus dezelfde dag geeft in Roblox en in de browser dezelfde toren. Alles in meters.
export type Vec = { x: number, y: number, z: number }
export type Blok = {
	idx: number, soort: string, hx: number, hz: number, h: number,
	bx: number, by: number, bz: number, hoek: number,
	gaat: Vec?, ampl: number, w: number, fase: number,
	kristal: boolean, kristalTerug: boolean, hoofd: boolean,
}
export type Munt = { x: number, y: number, z: number }
export type Level = { spel: string, blokken: { Blok }, munten: { Munt }, tot: (y: number) -> () }

local Toren = {}
Toren.SCHAAL = 3 -- studs per meter
Toren.ZONE = 50

local function imul(a: number, b: number): number
	local ah, al = bit32.rshift(a, 16), bit32.band(a, 0xffff)
	local bh, bl = bit32.rshift(b, 16), bit32.band(b, 0xffff)
	return bit32.band(al * bl + bit32.lshift(bit32.band(ah * bl + al * bh, 0xffff), 16), 0xffffffff)
end

function Toren.rng(seed: number): () -> number
	local a = bit32.band(seed, 0xffffffff)
	return function()
		a = bit32.band(a + 0x6D2B79F5, 0xffffffff)
		local t = imul(bit32.bxor(a, bit32.rshift(a, 15)), bit32.bor(1, a))
		t = bit32.bxor(bit32.band(t + imul(bit32.bxor(t, bit32.rshift(t, 7)), bit32.bor(61, t)), 0xffffffff), t)
		return bit32.bxor(t, bit32.rshift(t, 14)) / 4294967296
	end
end

local function blok(soort: string, x: number, y: number, z: number, hx: number, hz: number, h: number): Blok
	return {
		idx = 0, soort = soort, hx = hx, hz = hz, h = h, bx = x, by = y, bz = z, hoek = math.atan2(z, x),
		gaat = nil, ampl = 0, w = 0, fase = 0, kristal = false, kristalTerug = false, hoofd = false,
	}
end

function Toren.gat(a: Blok, b: Blok): number
	local dx = math.max(0, math.abs(a.bx - b.bx) - a.hx - b.hx)
	local dz = math.max(0, math.abs(a.bz - b.bz) - a.hz - b.hz)
	return math.sqrt(dx * dx + dz * dz)
end

-- Plek van een (bewegend) blok op tijd t
function Toren.plek(b: Blok, t: number): (number, number, number)
	local g = b.gaat
	if not g then return b.bx, b.by, b.bz end
	local s = math.sin(t * b.w + b.fase) * b.ampl
	return b.bx + g.x * s, b.by + g.y * s, b.bz + g.z * s
end

-- Plek van de slingerende bol
function Toren.bol(b: Blok, t: number): (number, number, number)
	local s = math.sin(t * b.w + b.fase) * 3.4
	return b.bx + math.cos(b.hoek) * s, b.by + 0.75, b.bz + math.sin(b.hoek) * s
end

type Pas = ((Blok) -> ())?

function Toren.versteen(seed: number, pas: Pas): Level
	local r = Toren.rng(seed)
	local L: Level = { spel = "versteen", blokken = {}, munten = {}, tot = function() end }
	local hoek, sindsKloof, vorigSoort, zone, naKlim = 0, 0, "gewoon", 0, false
	local function voeg(b: Blok)
		b.idx = #L.blokken
		if pas then pas(b) end
		table.insert(L.blokken, b)
	end
	voeg(blok("start", 10, 0, 0, 3, 3, 0.9))

	local function volgende()
		local vorig, n = L.blokken[#L.blokken], #L.blokken
		local d = math.clamp(vorig.by / 260, 0, 1)
		local soort = "gewoon"
		local gatDoel = 1.9 + 1.5 * d + r() * 0.9
		local stijg = 0.5 + r() * 0.9
		local half = 1.65 - 0.6 * d + r() * 0.35
		local maat = half
		local zoneNu = math.floor((vorig.by + 2) / Toren.ZONE)
		sindsKloof += 1
		if naKlim then
			stijg = 4.6 + r(); gatDoel = 2.2; maat = math.max(half, 1.6); naKlim = false
		elseif zoneNu > zone then
			zone = zoneNu; soort = "plateau"; maat = 3; gatDoel = 2.4
		elseif (n == 6 or sindsKloof > 8 + r() * 5) and vorigSoort == "gewoon" then
			soort = "kloof"; sindsKloof = 0
			gatDoel = 6.8 + 1.4 * d; stijg = 0.8 + r() * 1.4; maat = math.max(half, 1.5)
			vorig.kristal = true; vorig.kristalTerug = true
		elseif n > 8 and vorigSoort == "gewoon" then
			local k = r()
			if k < 0.17 then soort = "beweeg"; gatDoel = 1.7 + 0.7 * d
			elseif k < 0.34 then soort = "brokkel"
			elseif k < 0.45 then soort = "veer"; maat = 1.4; gatDoel = 2.2; naKlim = true
			elseif k < 0.56 and vorig.by > 35 then soort = "klopper"; maat = 2.3; gatDoel = 2.4 end
		end
		local straal = if soort == "plateau" then 11 else 9.2 + r() * 1.9
		local b = blok(if soort == "kloof" then "gewoon" else soort, 0, vorig.by + stijg, 0, maat, maat, 0.9)
		local h = hoek + 0.05
		while true do
			b.bx = math.cos(h) * straal; b.bz = math.sin(h) * straal
			if Toren.gat(vorig, b) >= gatDoel or h > hoek + 2 then break end
			h += 0.012
		end
		hoek = h; b.hoek = h
		if soort == "beweeg" then
			local op = r() < 0.35
			b.gaat = if op then { x = 0, y = 1, z = 0 } else { x = math.cos(h), y = 0, z = math.sin(h) }
			b.ampl = if op then 0.8 else 1.5
			b.w = 1.3 + 0.6 * d + r() * 0.3; b.fase = r() * 6.28
		end
		if soort == "klopper" then b.w = 1.7 + d * 0.8; b.fase = r() * 6.28 end
		if soort == "gewoon" and r() < 0.05 then b.kristal = true end
		voeg(b)
		if soort == "plateau" then b.kristal = true end
		vorigSoort = if soort == "kloof" or soort == "plateau" then "gewoon" else soort
		if soort ~= "kloof" and r() < 0.5 then
			local boog = if vorig.soort == "veer" then 2.6 else 1.5
			for i = 1, 3 do
				local f = i / 4
				table.insert(L.munten, {
					x = vorig.bx + (b.bx - vorig.bx) * f, z = vorig.bz + (b.bz - vorig.bz) * f,
					y = vorig.by + (b.by - vorig.by) * f + 0.9 + math.sin(f * math.pi) * boog,
				})
			end
		end
	end
	L.tot = function(y: number) while L.blokken[#L.blokken].by < y do volgende() end end
	return L
end

function Toren.stuiter(seed: number, pas: Pas): Level
	local r = Toren.rng(bit32.bxor(bit32.band(seed, 0xffffffff), 0x5bd1e995))
	local L: Level = { spel = "stuiter", blokken = {}, munten = {}, tot = function() end }
	local hoek, hoogte = 0, 0
	local function voeg(b: Blok)
		b.idx = #L.blokken
		if pas then pas(b) end
		table.insert(L.blokken, b)
	end
	local start = blok("start", 10, 0, 0, 3, 3, 0.6); start.hoofd = true
	voeg(start)
	local function volgende()
		local d = math.min(1, hoogte / 300)
		local y = hoogte + 2.1 + 0.95 * d + r() * 0.45
		hoek += (r() * 2 - 1) * (0.28 + 0.27 * d)
		local half = 1.4 - 0.45 * d
		local rij: { Blok } = {}
		local plateau = math.floor((y + 2) / 50) > math.floor((hoogte + 2) / 50)
		local function maak(h: number, yy: number, hoofd: boolean)
			local k = r()
			local b = blok("gewoon", math.cos(h) * 10, yy, math.sin(h) * 10, half, half, 0.6)
			b.hoofd = hoofd; b.hoek = h
			if hoofd and plateau then
				b.soort = "plateau"; b.hx = 2.4; b.hz = 2.4; b.kristal = true
				table.insert(rij, b); return
			end
			if yy > 8 then
				if k < 0.16 + 0.14 * d then
					b.soort = "beweeg"; b.gaat = { x = -math.sin(h), y = 0, z = math.cos(h) }
					b.ampl = 1.4 + r(); b.w = 1.1 + 0.7 * d + r() * 0.3; b.fase = r() * 6.28
				elseif k < 0.34 + 0.2 * d then b.soort = "brokkel"
				elseif k < 0.41 + 0.2 * d then b.soort = "veer"; b.hx = 1.2; b.hz = 1.2
				elseif not hoofd and yy > 55 and k < 0.6 + 0.2 * d then b.soort = "klopper"; b.w = 1.8 + d * 0.8; b.fase = r() * 6.28 end
			end
			if (b.soort == "gewoon" or b.soort == "brokkel") and r() < (if hoofd then 0.06 else 0.16) then b.kristal = true
			elseif b.soort == "gewoon" and r() < 0.36 then
				for i = 0, 2 do table.insert(L.munten, { x = b.bx, z = b.bz, y = yy + 1.7 + i * 0.85 }) end
			end
			table.insert(rij, b)
		end
		maak(hoek, y, true)
		for _, s in { 2.1, 4.2 } do
			if r() < 0.92 - 0.35 * d then
				local h = hoek + s + (r() - 0.5) * 1.1
				maak(h, y - r() * 1.2, false)
			end
		end
		table.sort(rij, function(a: Blok, b: Blok): boolean return a.by < b.by end)
		for _, b in rij do voeg(b) end
		hoogte = y
	end
	L.tot = function(y: number) while hoogte < y do volgende() end end
	return L
end

function Toren.maak(spel: string, seed: number, pas: Pas): Level
	return if spel == "stuiter" then Toren.stuiter(seed, pas) else Toren.versteen(seed, pas)
end

return Toren
