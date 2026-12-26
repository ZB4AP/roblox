--!strict
-- Bewaart voortgang, ranglijsten en beelden. Werkt opslag niet (Studio zonder API-toegang), dan speelt de game gewoon door.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local Doelen = require(game:GetService("ReplicatedStorage").Gedeeld.Doelen)
local Opslag = {}

local function probeer<T>(wat: string, f: () -> T): (boolean, T?)
	for poging = 1, 3 do
		local ok, uit = pcall(f)
		if ok then return true, uit end
		if poging == 3 then warn(`[Versteen] {wat} mislukt: {uit}`) else task.wait(poging) end
	end
	return false, nil
end
local spelers: DataStore? = nil
pcall(function() spelers = DataStoreService:GetDataStore("spelers_v1") end)

function Opslag.laad(id: number): (Doelen.Profiel, boolean)
	local vers = Doelen.nieuwProfiel()
	local winkel = spelers
	if not winkel then return vers, false end
	local ok, oud = probeer("Laden", function() return winkel:GetAsync("s" .. id) end)
	if type(oud) == "table" then
		for k, v in vers :: any do if type(oud[k]) == type(v) then (vers :: any)[k] = oud[k] end end
		for _, soort in { "hoed", "spoor", "beeld" } do
			if type(vers.heb[soort]) ~= "table" then vers.heb[soort] = {} end
			vers.heb[soort]["0"] = true
			if type(vers.aan[soort]) ~= "number" then vers.aan[soort] = 0 end
		end
	end
	return vers, ok
end
function Opslag.bewaar(id: number, p: Doelen.Profiel): boolean
	local winkel = spelers
	if not winkel then return false end
	return (probeer("Bewaren", function() winkel:SetAsync("s" .. id, p, { id }); return true end))
end

local function top(spel: string, dag: number): OrderedDataStore
	return DataStoreService:GetOrderedDataStore(`top_{spel}_{dag}`)
end
function Opslag.score(spel: string, dag: number, id: number, dm: number)
	probeer("Score", function()
		top(spel, dag):UpdateAsync(tostring(id), function(oud: number?): (number, { number }?, {}?) return math.max(oud or 0, dm), { id }, nil end)
		return true
	end)
end
export type Regel = { id: number, naam: string, dm: number }
local namen: { [number]: string } = {}
local lijsten: { [string]: { om: number, l: { Regel } } } = {}
function Opslag.lijst(spel: string, dag: number): { Regel }
	local sleutel = spel .. dag
	local bak = lijsten[sleutel]
	if bak and os.clock() - bak.om < 45 then return bak.l end
	local l: { Regel } = if bak then bak.l else {}
	lijsten[sleutel] = { om = os.clock(), l = l }
	local ok, blad = pcall(function() return top(spel, dag):GetSortedAsync(false, 25):GetCurrentPage() end)
	if not ok or not blad then return l end
	local nieuw: { Regel } = {}
	for _, r in blad :: { any } do
		local id = tonumber(r.key) or 0
		if not namen[id] then
			local gelukt, naam = pcall(function() return Players:GetNameFromUserIdAsync(id) end)
			namen[id] = if gelukt then naam else "Speler"
		end
		table.insert(nieuw, { id = id, naam = namen[id], dm = r.value })
	end
	lijsten[sleutel] = { om = os.clock(), l = nieuw }
	return nieuw
end

-- Beelden: { spel, x, y, z, kijk, stijl, naam }
export type Beeldje = { s: string, x: number, y: number, z: number, k: number, t: number, n: string, u: number }
local function beeldenWinkel(): DataStore return DataStoreService:GetDataStore("beelden_v1") end
function Opslag.beelden(dag: number): { Beeldje }
	local ok, l = pcall(function() return beeldenWinkel():GetAsync("d" .. dag) end)
	return if ok and type(l) == "table" then l else {}
end
function Opslag.bewaarBeelden(dag: number, erbij: { Beeldje })
	if #erbij == 0 then return end
	pcall(function()
		beeldenWinkel():UpdateAsync("d" .. dag, function(oud: any)
			local l: { any } = if type(oud) == "table" then oud else {}
			for _, b in erbij do table.insert(l, b) end
			while #l > 120 do table.remove(l, 1) end
			return l
		end)
	end)
end
return Opslag
