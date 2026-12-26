-- lune run test/regels.luau : speelt mee als eerlijke speler en als valsspeler
local fs, luau = require("@lune/fs"), require("@lune/luau")
local basis = "src/shared/"
local geladen = {}
local function haal(naam)
	if not geladen[naam] then
		local ouder = setmetatable({}, { __index = function(_, k) return k end })
		local f = luau.load(fs.readFile(basis .. naam .. ".luau"), { debugName = naam, environment = { script = { Parent = ouder }, require = haal }, injectGlobals = true })
		geladen[naam] = f()
	end
	return geladen[naam]
end
local Run, Doelen = haal("Run"), haal("Doelen")
local function klim(spel, tempo, uitd)
	local r = Run.nieuw(1, spel, 20261226, uitd); r.begin = 0
	local t, goed, fout = 0, 0, 0
	for idx = 1, 90 do
		r.level.tot(400); local b = r.level.blokken[idx + 1]
		if spel == "stuiter" and not b.hoofd then continue end
		t += tempo
		if Run.land(r, t, idx, b.bx + 1, b.by, b.bz) then goed += 1 else fout += 1 end
	end
	return r, goed, fout
end
for _, spel in { "versteen", "stuiter" } do
	local r, goed, fout = klim(spel, if spel == "stuiter" then 0.75 else 0.9); assert(fout == 0, spel .. " keurt eerlijk spel af: " .. fout)
	print(spel, "eerlijk:", goed, "sprongen goedgekeurd, hoogte", math.floor(r.hoogte), "vaart", r.besteVaart)
	local v, g2 = klim(spel, 0.03); print(spel, "te snel:", g2, "goedgekeurd, hoogte", math.floor(v.hoogte)); assert(v.hoogte < 45)
	local _, g3 = klim(spel, 9); print(spel, "veel te traag (lava):", g3); assert(g3 < 25)
end
for _, u in Doelen.UITDAGINGEN do local _, _, fout = klim(u.spel, 0.8, u); assert(fout == 0, u.id) end
local r = Run.nieuw(1, "versteen", 20261226, nil); r.begin = 0; r.level.tot(100)
assert(not Run.land(r, 5, 1, 500, 0, 0), "te ver weg"); assert(not Run.land(r, 5, 0 / 0, 10, 0, 0)); assert(not Run.land(r, 5, "1", 10, 0, 0)); assert(not Run.land(r, 5, 1.5, 10, 0, 0))
local m = r.level.munten[1]; assert(Run.munt(r, 1, m.x, m.y, m.z) == 1 and Run.munt(r, 1, m.x, m.y, m.z) == 0, "munt maar één keer")
assert(Run.versteen(r, 10, 1, 0, 10, 1, 0) and not Run.versteen(r, 10, 1, 0, 10, 1, 0), "één kristal is één beeld")
local p = Doelen.nieuwProfiel(); Doelen.nieuweDag(p, 20261226); assert(#p.opdr == 3)
local uit = {}; Doelen.tel(p, "versteen", 1, uit); assert(uit[1].id == "steen1" and p.munten >= 10); Doelen.tel(p, "hoogte", 260, uit); assert(p.heb.hoed["9"] and p.heb.spoor["1"] and p.heb.beeld["2"])
for _, pr in Doelen.PRESTATIES do if pr.geeft then assert(Doelen.DINGEN[pr.geeft.soort][pr.geeft.nr + 1].prijs == nil, pr.id) end end
for soort, l in Doelen.DINGEN do for i, d in l do assert(d.prijs or d.robux or Doelen.prestatieVoor(soort, i - 1), soort .. i .. " is niet te krijgen") end end
-- Robux: één bon telt één keer, pakket geeft alle drie de dingen
local k = Doelen.nieuwProfiel()
assert(Doelen.koop(k, Doelen.ROBUX[1], "a") and not Doelen.koop(k, Doelen.ROBUX[1], "a") and k.munten == 300)
assert(Doelen.koop(k, Doelen.ROBUX[4], "b") and k.heb.hoed["12"] and k.heb.spoor["7"] and k.heb.beeld["6"] and Doelen.heeftAl(k, Doelen.ROBUX[4]))
assert(Doelen.aanbod(0) == nil)
for _, a in Doelen.ROBUX do for _, g in a.geeft or {} do assert(Doelen.DINGEN[g.soort][g.nr + 1].robux) end end
print("alles goed")
