--!strict
-- De scheidsrechter: houdt op de server bij wat een speler echt gehaald kan hebben.
-- Geen Roblox-functies hierin, zodat het los te testen is. Plekken in meters, tijd in seconden.
local Toren = require(script.Parent.Toren)
local Doelen = require(script.Parent.Doelen)

export type Run = {
	nr: number, spel: string, dag: number, seed: number, uitd: Doelen.Uitdaging?, level: Toren.Level, begin: number?,
	maxIdx: number, hoogte: number, steen: number, maxSteen: number, munten: number, vaart: number, besteVaart: number, laatste: number,
	gepakt: { [number]: boolean }, kristal: { [number]: number }, gebruikt: number, vreemd: number, klaar: boolean,
}
local Run = {}
local RUIMTE = 9 -- meters speling voor vertraging op de lijn

function Run.nieuw(nr: number, spel: string, dag: number, uitd: Doelen.Uitdaging?): Run
	local o: Doelen.Opties = if uitd then uitd.opties else {}
	local seed = if uitd then uitd.seed else dag
	return {
		nr = nr, spel = spel, dag = dag, seed = seed, uitd = uitd, level = Toren.maak(spel, seed, Doelen.aanpasser(o)),
		begin = nil, maxIdx = 0, hoogte = 0, steen = 1, maxSteen = o.maxSteen or 3, munten = 0, vaart = 0, besteVaart = 0, laatste = -9,
		gepakt = {}, kristal = {}, gebruikt = 0, vreemd = 0, klaar = false,
	}
end

-- Zo hoog staat de lava minstens op tijd t
function Run.lava(r: Run, t: number): number
	local u = r.uitd
	local x = if u then u.opties.lavaX or 1 else 1
	if r.spel == "stuiter" then
		local k = math.min(t, 175)
		return -6 + 0.2 * k + 0.004 * k * k + math.max(0, t - 175) * 1.6
	end
	local k = math.min(t, 173)
	return -9 + x * (0.45 * k + 0.00375 * k * k + math.max(0, t - 173) * 1.75)
end
local function dichtbij(x: number, y: number, z: number, px: number, py: number, pz: number, extra: number): boolean
	return (x - px) ^ 2 + (y - py) ^ 2 + (z - pz) ^ 2 < (RUIMTE + extra) ^ 2
end
local function geheel(v: any): boolean
	return type(v) == "number" and v == v and math.abs(v) < 1e6 and v % 1 == 0
end

function Run.land(r: Run, nu: number, idx: any, px: number, py: number, pz: number): boolean
	local begin = r.begin
	if r.klaar or not begin or not geheel(idx) or idx <= r.maxIdx or idx > r.maxIdx + 40 then return false end
	local t = nu - begin
	r.level.tot(r.hoogte + 80)
	local b = r.level.blokken[idx + 1]
	if not b or b.by > r.hoogte + 18 then return false end
	if b.by > 12 + t * (if r.spel == "stuiter" then 13 else 4.5) then return false end
	if b.by < Run.lava(r, t) - 3 then return false end
	if not dichtbij(b.bx, b.by, b.bz, px, py, pz, b.ampl) then return false end
	r.maxIdx = idx
	r.hoogte = math.max(r.hoogte, b.by)
	r.vaart = if t - r.laatste < 2.8 then r.vaart + 1 else 1
	r.besteVaart = math.max(r.besteVaart, r.vaart)
	r.laatste = t
	return true
end
function Run.waarde(r: Run): number return 1 + math.min(2, math.floor(r.vaart / 8)) end

function Run.munt(r: Run, i: any, px: number, py: number, pz: number): number
	if r.klaar or not r.begin or not geheel(i) or i < 1 or r.gepakt[i] then return 0 end
	local m = r.level.munten[i]
	if not m or not dichtbij(m.x, m.y, m.z, px, py, pz, 0) then return 0 end
	r.gepakt[i] = true
	local w = Run.waarde(r)
	r.munten += w
	return w
end
function Run.pakKristal(r: Run, nu: number, idx: any, px: number, py: number, pz: number): boolean
	if r.klaar or not r.begin or not geheel(idx) or idx < 0 then return false end
	local b = r.level.blokken[idx + 1]
	if not b or not b.kristal then return false end
	local op = r.kristal[idx]
	if op and (not b.kristalTerug or nu - op < 2.2) then return false end
	if not dichtbij(b.bx, b.by, b.bz, px, py, pz, b.ampl) then return false end
	r.kristal[idx] = nu
	if r.steen < r.maxSteen then r.steen += 1 else r.munten += 5 end
	return true
end
function Run.versteen(r: Run, x: any, y: any, z: any, px: number, py: number, pz: number): boolean
	if r.klaar or not r.begin or r.steen < 1 then return false end
	for _, v in { x, y, z } do if type(v) ~= "number" or v ~= v or math.abs(v) > 1e5 then return false end end
	if not dichtbij(x, y, z, px, py, pz, 0) then return false end
	r.steen -= 1; r.gebruikt += 1
	return true
end
return Run
