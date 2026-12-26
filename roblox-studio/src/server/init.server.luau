--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")
local BadgeService = game:GetService("BadgeService")
local MarketplaceService = game:GetService("MarketplaceService")
local Gedeeld = ReplicatedStorage:WaitForChild("Gedeeld")
local Doelen = require(Gedeeld.Doelen)
local Run = require(Gedeeld.Run)
local Beeld = require(Gedeeld.Beeld)
local Plek = require(Gedeeld.Plek)
local Opslag = require(script.Opslag)
local Kleding = require(script.Kleding)

-- Maak je badges aan op create.roblox.com, zet dan hier het nummer achter de prestatie, bijvoorbeeld v100 = 123456
local BADGES: { [string]: number } = {}

local Actie = Instance.new("RemoteEvent"); Actie.Name = "Actie"; Actie.Parent = ReplicatedStorage
local Nieuws = Instance.new("RemoteEvent"); Nieuws.Name = "Nieuws"; Nieuws.Parent = ReplicatedStorage
local Beelden = Instance.new("Folder"); Beelden.Name = "Beelden"; Beelden.Parent = workspace

-- spelers botsen niet met elkaar, dus niemand kan je van een blok duwen
PhysicsService:RegisterCollisionGroup("Spelers")
PhysicsService:CollisionGroupSetCollidable("Spelers", "Spelers", false)

type Speler = { p: Doelen.Profiel, geladen: boolean, run: Run.Run?, nr: number, tik: number, tel: number, nip: number }
local spelers: { [Player]: Speler } = {}
local dag = Plek.dag()
local nieuweBeelden: { Opslag.Beeldje } = {}

local function plaats(b: Opslag.Beeldje, run: number)
	local m = Beeld.maak(Plek.wereld(b.s, false, b.x, b.y, b.z), b.k, b.t, b.n)
	m:SetAttribute("Eigenaar", b.u); m:SetAttribute("Run", run); m:SetAttribute("Spel", b.s)
	m.Parent = Beelden
	local alle = Beelden:GetChildren()
	if #alle > 90 then alle[1]:Destroy() end
end
local function laadBeelden()
	Beelden:ClearAllChildren()
	for _, b in Opslag.beelden(dag) do pcall(plaats, b, 0) end
end
task.spawn(laadBeelden)

local function stuurProfiel(speler: Player)
	local s = spelers[speler]
	if s then Nieuws:FireClient(speler, "Profiel", s.p, s.geladen, dag) end
end
local function meld(speler: Player, gehaald: { Doelen.Gehaald })
	for _, g in gehaald do
		Nieuws:FireClient(speler, "Gehaald", g)
		local badge = if g.id then BADGES[g.id] else nil
		if badge then task.spawn(function() pcall(function() BadgeService:AwardBadgeAsync(speler.UserId, badge) end) end) end
	end
	if #gehaald > 0 then stuurProfiel(speler) end
end
local function voeten(speler: Player, r: Run.Run): (number?, number, number)
	local lijf = speler.Character
	local romp = lijf and lijf:FindFirstChild("HumanoidRootPart")
	if not romp or not romp:IsA("BasePart") then return nil, 0, 0 end
	return Plek.meters(r.spel, r.uitd ~= nil, romp.Position - Vector3.new(0, Plek.heup(lijf), 0))
end

local function einde(speler: Player, s: Speler)
	local r = s.run
	if not r or r.klaar then return end
	r.klaar = true
	local p, uit = s.p, {} :: { Doelen.Gehaald }
	local dm, sterren, had = math.floor(r.hoogte * 10 + 0.5), 0, 0
	p.munten += r.munten
	Doelen.tel(p, "klim", r.hoogte, uit)
	local u = r.uitd
	if u then
		had = p.sterren[u.id] or 0
		sterren = Doelen.sterrenVoor(u, if u.meet == "munten" then r.munten else r.hoogte)
		if sterren > had then
			p.sterren[u.id] = sterren; p.munten += (sterren - had) * 30
			Doelen.tel(p, "sterren", Doelen.telSterren(p), uit)
		end
	else
		Doelen.tel(p, if r.spel == "stuiter" then "hoogteS" else "hoogte", math.floor(r.hoogte), uit)
		if r.spel == "stuiter" and r.gebruikt == 0 then Doelen.tel(p, "eerlijk", math.floor(r.hoogte), uit) end
		if r.dag == p.bestDag and dm > (p.best[r.spel] or 0) then
			p.best[r.spel] = dm
			if dm > 0 then task.spawn(Opslag.score, r.spel, r.dag, speler.UserId, dm) end
		end
	end
	local bord = speler:FindFirstChild("leaderstats")
	local h = bord and bord:FindFirstChild("Hoogte")
	if h and h:IsA("IntValue") and not u then h.Value = math.max(h.Value, math.floor(r.hoogte)) end
	Nieuws:FireClient(speler, "Einde", { dm = dm, munten = r.munten, spel = r.spel, uitd = if u then u.id else nil, sterren = sterren, had = had, best = p.best[r.spel] or 0, vaart = r.besteVaart })
	meld(speler, uit)
	stuurProfiel(speler)
end

local ACTIES: { [string]: (Player, Speler, ...any) -> () } = {}
function ACTIES.Hallo(speler) stuurProfiel(speler) end
function ACTIES.Start(speler, s, spel, uitdId)
	if spel ~= "versteen" and spel ~= "stuiter" then return end
	local u = if type(uitdId) == "string" then Doelen.uitdaging(uitdId) else nil
	if u and (Doelen.telSterren(s.p) < u.nodig or u.spel ~= spel) then return end
	einde(speler, s)
	Doelen.nieuweDag(s.p, dag)
	local uit = {} :: { Doelen.Gehaald }
	if s.p.laatsteDag ~= dag then s.p.laatsteDag = dag; Doelen.tel(s.p, "dagen", 1, uit) end
	s.nr += 1
	local r = Run.nieuw(s.nr, spel, dag, u)
	s.run = r
	Nieuws:FireClient(speler, "Begin", { nr = s.nr, spel = spel, seed = r.seed, uitd = if u then u.id else nil })
	meld(speler, uit)
end
function ACTIES.Vertrek(_, s, nr)
	local r = s.run
	if r and r.nr == nr and not r.begin then r.begin = os.clock() end
end
function ACTIES.Land(speler, s, idx)
	local r = s.run
	if not r then return end
	local x, y, z = voeten(speler, r)
	if x and Run.land(r, os.clock(), idx, x, y, z) then
		local uit = {} :: { Doelen.Gehaald }
		Doelen.tel(s.p, "vaart", r.vaart, uit); meld(speler, uit)
	end
end
function ACTIES.Mis(_, s) if s.run then s.run.vaart = 0 end end
function ACTIES.Munt(speler, s, i)
	local r = s.run
	if not r then return end
	local x, y, z = voeten(speler, r)
	local w = if x then Run.munt(r, i, x, y, z) else 0
	if w > 0 then local uit = {} :: { Doelen.Gehaald }; Doelen.tel(s.p, "munten", w, uit); meld(speler, uit) end
end
function ACTIES.Kristal(speler, s, idx)
	local r = s.run
	if not r then return end
	local x, y, z = voeten(speler, r)
	if x and Run.pakKristal(r, os.clock(), idx, x, y, z) then local uit = {} :: { Doelen.Gehaald }; Doelen.tel(s.p, "kristal", 1, uit); meld(speler, uit) end
end
function ACTIES.Versteen(speler, s, bx, by, bz, kijk, nippertje)
	local r = s.run
	if not r then return end
	local x, y, z = voeten(speler, r)
	if not x or not Run.versteen(r, bx, by, bz, x, y, z) then return end
	local uit = {} :: { Doelen.Gehaald }
	Doelen.tel(s.p, "versteen", 1, uit)
	if nippertje == true and os.clock() - s.nip > 2 then s.nip = os.clock(); Doelen.tel(s.p, "nipper", 1, uit) end
	meld(speler, uit)
	if r.uitd or by < 6 or r.dag ~= dag then return end -- niet bij de start, daar zou het in de weg staan
	local b: Opslag.Beeldje = { s = r.spel, x = bx, y = by, z = bz, k = if type(kijk) == "number" and kijk == kijk then kijk else 0, t = s.p.aan.beeld, n = speler.DisplayName, u = speler.UserId }
	plaats(b, r.nr)
	table.insert(nieuweBeelden, b)
end
function ACTIES.Veer(speler, s)
	local r = s.run
	if not r or not r.begin or r.klaar then return end
	local uit = {} :: { Doelen.Gehaald }; Doelen.tel(s.p, "veer", 1, uit); meld(speler, uit)
end
function ACTIES.Vreemd(speler, s)
	local r = s.run
	if not r or not r.begin or r.klaar or r.vreemd >= 90 then return end
	r.vreemd += 1
	local uit = {} :: { Doelen.Gehaald }; Doelen.tel(s.p, "vreemd", 1, uit); meld(speler, uit)
end
function ACTIES.Dood(speler, s) einde(speler, s) end
function ACTIES.Kies(speler, s, soort, nr)
	local lijst = if type(soort) == "string" then Doelen.DINGEN[soort] else nil
	if not lijst or type(nr) ~= "number" or nr % 1 ~= 0 then return end
	local ding = lijst[nr + 1]
	if not ding then return end
	local heb, uit = s.p.heb[soort], {} :: { Doelen.Gehaald }
	if not heb[tostring(nr)] then
		local prijs = ding.prijs
		if not prijs or ding.robux or s.p.munten < prijs then return end
		s.p.munten -= prijs; heb[tostring(nr)] = true
		if soort == "hoed" then Doelen.telHoeden(s.p, uit) end
	end
	s.p.aan[soort] = nr
	local lijf = speler.Character
	if lijf then Kleding.trekAan(lijf, s.p.aan) end
	meld(speler, uit); stuurProfiel(speler)
end
function ACTIES.Lijst(speler, _, spel)
	if spel ~= "versteen" and spel ~= "stuiter" then return end
	Nieuws:FireClient(speler, "Lijst", spel, Opslag.lijst(spel, dag))
end

Actie.OnServerEvent:Connect(function(speler, soort: any, ...: any)
	local s = spelers[speler]
	local f = if type(soort) == "string" then ACTIES[soort] else nil
	if not s or not f then return end
	local nu = os.clock() -- rem: ruim genoeg voor normaal spelen
	if nu - s.tik > 1 then s.tik = nu; s.tel = 0 end
	s.tel += 1
	if s.tel <= 60 then f(speler, s, ...) end
end)

-- Robux: Roblox blijft dit aanroepen tot wij zeggen dat het bewaard is, dus niemand raakt een aankoop kwijt
MarketplaceService.ProcessReceipt = function(bon: any)
	local speler = Players:GetPlayerByUserId(bon.PlayerId)
	local s = speler and spelers[speler]
	local a = Doelen.aanbod(bon.ProductId)
	if not speler or not s or not s.geladen or not a then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if Doelen.koop(s.p, a, tostring(bon.PurchaseId)) then
		Nieuws:FireClient(speler, "Gehaald", { soort = "aankoop", titel = "Bedankt!", tekst = `{a.naam} is van jou.`, munten = a.munten })
		stuurProfiel(speler)
	end
	return if Opslag.bewaar(speler.UserId, s.p) then Enum.ProductPurchaseDecision.PurchaseGranted else Enum.ProductPurchaseDecision.NotProcessedYet
end

local function lijfErbij(speler: Player, lijf: Model)
	local s = spelers[speler]
	if s and s.run then einde(speler, s) end -- opnieuw verschenen, dus de poging is voorbij
	local function groep(d: Instance) if d:IsA("BasePart") then d.CollisionGroup = "Spelers" end end
	lijf.DescendantAdded:Connect(groep)
	for _, d in lijf:GetDescendants() do groep(d) end
	lijf:WaitForChild("Head", 10)
	if s then Kleding.trekAan(lijf, s.p.aan) end
end
local function erbij(speler: Player)
	if spelers[speler] then return end
	local bord = Instance.new("Folder"); bord.Name = "leaderstats"
	local h = Instance.new("IntValue"); h.Name = "Hoogte"; h.Parent = bord
	bord.Parent = speler
	local p, geladen = Opslag.laad(speler.UserId)
	if not speler.Parent then return end
	Doelen.nieuweDag(p, dag)
	spelers[speler] = { p = p, geladen = geladen, run = nil, nr = 0, tik = 0, tel = 0, nip = -9 }
	speler.CharacterAdded:Connect(function(l) lijfErbij(speler, l) end)
	if speler.Character then task.spawn(lijfErbij, speler, speler.Character) end
	stuurProfiel(speler)
end
Players.PlayerAdded:Connect(erbij)
for _, speler in Players:GetPlayers() do task.spawn(erbij, speler) end

local function bewaar(speler: Player)
	local s = spelers[speler]
	if s and s.geladen then Opslag.bewaar(speler.UserId, s.p) end -- nooit een niet-geladen profiel over het echte heen schrijven
end
Players.PlayerRemoving:Connect(function(speler)
	local s = spelers[speler]
	if s then einde(speler, s); bewaar(speler); spelers[speler] = nil end
end)
local function bewaarBeelden()
	local l = nieuweBeelden
	nieuweBeelden = {}
	Opslag.bewaarBeelden(dag, l)
end
game:BindToClose(function()
	local bezig = 0
	for speler in spelers do bezig += 1; task.spawn(function() bewaar(speler); bezig -= 1 end) end
	bewaarBeelden()
	local tot = os.clock() + 20
	while bezig > 0 and os.clock() < tot do task.wait(0.1) end
end)
task.spawn(function()
	local n = 0
	while true do
		task.wait(15); n += 1
		local nu = Plek.dag()
		if nu ~= dag then -- middernacht: nieuwe toren
			bewaarBeelden(); dag = nu; laadBeelden()
			for speler, s in spelers do
				Doelen.nieuweDag(s.p, dag); stuurProfiel(speler)
			end
		end
		if n % 10 == 0 then bewaarBeelden() end
		if n % 12 == 0 then for speler in spelers do task.spawn(bewaar, speler) end end
	end
end)
