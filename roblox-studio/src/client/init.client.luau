--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local SoundService = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Gedeeld = ReplicatedStorage:WaitForChild("Gedeeld")
local Toren = require(Gedeeld:WaitForChild("Toren"))
local Doelen = require(Gedeeld:WaitForChild("Doelen"))
local Beeld = require(Gedeeld:WaitForChild("Beeld"))
local Plek = require(Gedeeld:WaitForChild("Plek"))
local Wereld = require(script:WaitForChild("Wereld"))
local Scherm = require(script:WaitForChild("Scherm"))
local Actie = ReplicatedStorage:WaitForChild("Actie") :: RemoteEvent
local Nieuws = ReplicatedStorage:WaitForChild("Nieuws") :: RemoteEvent
local Beelden = workspace:WaitForChild("Beelden")
local ik = Players.LocalPlayer
local S = Toren.SCHAAL
local SPRING, VEER, ZWAAR = 13.2, 23, 34 -- meters per seconde
local HUP, SUPER, STUUR = 17, 30, 9.5 -- Stuiter

type Run = { nr: number, spel: string, uitd: Doelen.Uitdaging?, opties: Doelen.Opties, level: Toren.Level, staat: { [number]: Wereld.Staat }, gepakt: { [number]: boolean },
	begonnen: boolean, t: number, lava: number, hoogte: number, top: number, maxIdx: number, steen: number, munten: number, vaart: number, laatste: number, op: number?, zone: number,
	a: number, va: number, y: number, vy: number, verdoofd: number, eigen: { Model }, beeldStaat: { [Model]: number } }
local profiel: Doelen.Profiel = Doelen.nieuwProfiel()
local spel, stand, uitdId = "versteen", "menu", nil :: string?
local run: Run? = nil
local lijsten: { [string]: { any } } = {}
local lijsttab: string? = nil
local dagNu = 0
local wilVersteen, tiphulp, geleerd = false, false, { versteen = 0, stuiter = false }

----- geluid: alleen geluiden die met Roblox zelf meekomen
local geluiden: { [string]: Sound } = {}
for naam, d in {
	munt = { "electronicpingshort.wav", 1.6, 0.35 }, kristal = { "electronicpingshort.wav", 1, 0.5 }, verder = { "snap.mp3", 1, 0.25 }, versteen = { "bass.wav", 1.2, 0.6 },
	veer = { "swoosh.wav", 1, 0.6 }, breekt = { "collide.wav", 0.8, 0.4 }, klop = { "hit.wav", 0.8, 0.6 }, dood = { "splat.wav", 0.8, 0.6 }, leeg = { "clickfast.wav", 0.7, 0.4 }, zone = { "victory.wav", 1, 0.35 },
} :: { [string]: { any } } do
	local g = Instance.new("Sound"); g.SoundId = "rbxasset://sounds/" .. d[1]; g.PlaybackSpeed = d[2]; g.Volume = d[3]; g.Parent = SoundService; geluiden[naam] = g
end
local function piep(naam: string, toon: number?) local g = geluiden[naam]; if toon then g.PlaybackSpeed = toon end; g:Play() end

----- avatar
local function lijf(): (Model?, BasePart?, Humanoid?)
	local c = ik.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if c and r and r:IsA("BasePart") and h and h.Health > 0 then return c, r, h end
	return nil, nil, nil
end
local function klok(): number return workspace:GetServerTimeNow() % 86400 end
local function oorsprong(r: Run): Vector3 return Plek.oorsprong(r.spel, r.uitd ~= nil) end
local function lanceer(romp: BasePart, h: Humanoid, vy: number)
	h:ChangeState(Enum.HumanoidStateType.Jumping)
	local v = romp.AssemblyLinearVelocity
	romp.AssemblyLinearVelocity = Vector3.new(v.X, vy * S, v.Z)
	task.spawn(function() -- de avatar remt de eerste beeldjes soms af, daarom nog even vasthouden
		local t = 0
		for _ = 1, 3 do
			t += RunService.Heartbeat:Wait()
			local nu = romp.AssemblyLinearVelocity
			romp.AssemblyLinearVelocity = Vector3.new(nu.X, math.max(nu.Y, vy * S - workspace.Gravity * t), nu.Z)
		end
	end)
end
local function zetKlaar(r: Run)
	local c, romp, h = lijf()
	if not c or not romp or not h then return end
	h.PlatformStand = false; h.AutoRotate = true
	romp.Anchored = true
	local p = oorsprong(r) + Vector3.new(10 * S, Plek.heup(c) + 0.1, 0)
	c:PivotTo(CFrame.lookAt(p, p + Vector3.new(0, 0, 10)))
	romp.AssemblyLinearVelocity = Vector3.zero
	local cam = workspace.CurrentCamera :: Camera
	cam.CameraType = Enum.CameraType.Custom
	cam.CFrame = CFrame.lookAt(p + Vector3.new(7, 9, -22), p + Vector3.new(0, 2, 0))
end
local function maakRun(nr: number, welk: string, seed: number, u: Doelen.Uitdaging?): Run
	local o: Doelen.Opties = if u then u.opties else {}
	local r: Run = { nr = nr, spel = welk, uitd = u, opties = o, level = Toren.maak(welk, seed, Doelen.aanpasser(o)), staat = {}, gepakt = {}, begonnen = false, t = 0,
		lava = if welk == "stuiter" then -6 else -9, hoogte = 0, top = 0, maxIdx = 0, steen = 1, munten = 0, vaart = 0, laatste = -9, op = 0, zone = 0,
		a = 0, va = 0, y = 0, vy = 0, verdoofd = 0, eigen = {}, beeldStaat = {} }
	r.level.tot(60)
	workspace.Gravity = ZWAAR * S * (o.zwaar or 1)
	Wereld.leeg(oorsprong(r)); Wereld.nacht(o.nacht == true)
	return r
end
local function staat(r: Run, idx: number): Wereld.Staat
	local s = r.staat[idx]
	if not s then s = { weg = false, breekt = 0, terug = 0, kristalOp = 0 }; r.staat[idx] = s end
	return s
end

-- beelden van anderen doen mee, die van je huidige poging heb je zelf al
local function zetBeeld(m: Model)
	local r, blok = run, m.PrimaryPart
	if not r or not blok then return end
	local zien = r.uitd == nil and m:GetAttribute("Spel") == r.spel and not (m:GetAttribute("Eigenaar") == ik.UserId and m:GetAttribute("Run") == r.nr) and (r.beeldStaat[m] or 0) >= 0
	blok.CanCollide = zien and r.spel == "versteen"; blok.CanQuery = zien
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p ~= blok then p.LocalTransparencyModifier = if zien then 0 else 1 end
		if p:IsA("BillboardGui") then p.Enabled = zien end
	end
end
local function zetBeelden() for _, m in Beelden:GetChildren() do if m:IsA("Model") then zetBeeld(m) end end end
Beelden.ChildAdded:Connect(function(m) task.wait(); if m:IsA("Model") and m.Parent then zetBeeld(m) end end)

----- verloop van een poging
local function sterf()
	local r = run
	if not r or stand ~= "spel" then return end
	stand = "wacht"; Scherm.hud(false); Scherm.tip(nil); piep("dood")
	local _, romp = lijf()
	if romp then Wereld.strooi(romp.Position, 45, 0xff5a2b, 0xffb02e, 40) end
	Actie:FireServer("Dood")
	for _, m in r.eigen do m:Destroy() end
	zetKlaar(r)
end
local function meters(romp: BasePart, r: Run): (number, number, number) return Plek.meters(r.spel, r.uitd ~= nil, romp.Position - Vector3.new(0, Plek.heup(ik.Character), 0)) end
local function vertrek(r: Run) if not r.begonnen then r.begonnen = true; Actie:FireServer("Vertrek", r.nr) end end

local function verder(r: Run, b: Toren.Blok)
	r.maxIdx = b.idx
	if r.spel == "stuiter" or r.t - r.laatste < 2.2 then r.vaart += 1 else r.vaart = 1 end
	r.laatste = r.t
	Actie:FireServer("Land", b.idx)
	piep("verder", 0.8 + math.min(r.vaart, 20) * 0.05)
	local zone = math.floor((b.by + 2) / 50)
	if zone > r.zone then r.zone = zone; Scherm.flits(Wereld.zone(b.by).naam); piep("zone") end
	if r.spel == "versteen" and geleerd.versteen < 2 then
		if b.kristalTerug then tiphulp = true; Scherm.tip(if UserInputService.TouchEnabled then "Dit gat is te groot. Spring, en tik dan in de lucht op Versteen." else "Dit gat is te groot. Spring, en druk dan in de lucht op E.")
		elseif tiphulp then tiphulp = false; Scherm.tip(nil) elseif b.idx > 2 then Scherm.tip(nil) end
	elseif r.spel == "stuiter" and r.vaart > 3 then geleerd.stuiter = true; Scherm.tip(nil) end
end
local function pak(r: Run, x: number, y: number, z: number)
	for i, m in r.level.munten do
		if m.y > y + 4 then break end
		if not r.gepakt[i] and math.abs(m.y - y - 0.9) < 1.5 and (m.x - x) ^ 2 + (m.y - y - 0.9) ^ 2 + (m.z - z) ^ 2 < 1.45 then
			r.gepakt[i] = true; r.munten += 1 + math.min(2, math.floor(r.vaart / 8)); piep("munt"); Actie:FireServer("Munt", i)
		end
	end
	local t, max = klok(), r.opties.maxSteen or 3
	for _, b in r.level.blokken do
		if b.by > y + 5 then break end
		if b.by < y - 4 then continue end
		if b.kristal then
			local s = staat(r, b.idx)
			if s.kristalOp > 0 and b.kristalTerug and r.t > s.kristalOp + 2.5 then s.kristalOp = 0 end
			local bx, by, bz = Toren.plek(b, t)
			if s.kristalOp == 0 and not s.weg and (r.steen < max or not b.kristalTerug) and (bx - x) ^ 2 + (by + 0.2 - y) ^ 2 + (bz - z) ^ 2 < 2 then
				s.kristalOp = math.max(r.t, 0.01); if r.steen < max then r.steen += 1 else r.munten += 5 end
				piep("kristal"); Actie:FireServer("Kristal", b.idx)
			end
		end
	end
end
local function geklopt(r: Run, x: number, y: number, z: number): (boolean, number, number)
	if r.verdoofd > -0.4 then return false, 0, 0 end
	local t = klok()
	for _, b in r.level.blokken do
		if b.by > y + 6 then break end
		if b.soort == "klopper" and b.by > y - 6 then
			local kx, ky, kz = Toren.bol(b, t)
			local dx, dz = x - kx, z - kz
			if dx * dx + (y + 0.9 - ky) ^ 2 + dz * dz < 1.44 then
				local l = math.max(0.01, math.sqrt(dx * dx + dz * dz))
				r.verdoofd = 0.35; piep("klop"); return true, dx / l, dz / l
			end
		end
	end
	return false, 0, 0
end
local function brokkel(r: Run)
	for idx, s in r.staat do
		if s.breekt > 0 and r.t > s.breekt then
			s.breekt = 0; s.weg = true; s.terug = if r.spel == "stuiter" then math.huge else r.t + 3
			local b = r.level.blokken[idx + 1]; Wereld.strooi(Plek.wereld(r.spel, r.uitd ~= nil, b.bx, b.by, b.bz), 12, 0xe8c27a, 0xb07f42); piep("breekt")
		elseif s.weg and r.t > s.terug then s.weg = false end
	end
	for m, op in r.beeldStaat do
		if op > 0 and r.t > op then r.beeldStaat[m] = -1; if m.Parent then zetBeeld(m) end; piep("breekt") end
	end
end
local function nieuwBeeld(r: Run, x: number, y: number, z: number, kijk: number)
	r.steen -= 1
	local voet = Plek.wereld(r.spel, r.uitd ~= nil, x, y, z)
	local m = Beeld.maak(voet, kijk, profiel.aan.beeld, nil)
	m:SetAttribute("Eigen", true)
	if r.spel == "stuiter" and m.PrimaryPart then m.PrimaryPart.CanCollide = false end
	m.Parent = Wereld.map; table.insert(r.eigen, m)
	Wereld.strooi(voet + Vector3.new(0, 3, 0), 22, 0x9aa5ae, 0xc6d0d8, 24); piep("versteen")
	Actie:FireServer("Versteen", x, y, z, kijk, y - r.lava < 2.5)
	if tiphulp then tiphulp = false; geleerd.versteen = 2; Scherm.tip("Mooi. Je beeld blijft vandaag staan voor andere spelers."); task.delay(3, function() Scherm.tip(nil) end) end
end

----- Versteen: gewone Roblox-besturing, de toren doet de rest
local zoek = RaycastParams.new(); zoek.FilterType = Enum.RaycastFilterType.Include
local ruimte = OverlapParams.new(); ruimte.FilterType = Enum.RaycastFilterType.Include
zoek.FilterDescendantsInstances = { Wereld.map, Beelden }; ruimte.FilterDescendantsInstances = { Wereld.map, Beelden }
local vorigeHoek: number? = nil

local function stapVersteen(r: Run, dt: number, c: Model, romp: BasePart, h: Humanoid)
	if not r.begonnen and (h.MoveDirection.Magnitude > 0.05 or h.Jump or wilVersteen) then vertrek(r) end
	local t = klok()
	-- meebewegen met het blok onder je
	local op = r.op
	if op and h.FloorMaterial ~= Enum.Material.Air then
		local b = r.level.blokken[op + 1]
		if b and b.gaat then
			local x1, y1, z1 = Toren.plek(b, t - dt); local x2, y2, z2 = Toren.plek(b, t)
			romp.CFrame += Vector3.new(x2 - x1, y2 - y1, z2 - z1) * S
		end
	end
	if not r.begonnen then return end
	r.t += dt; r.verdoofd -= dt
	local x, y, z = meters(romp, r)
	if wilVersteen then
		if r.steen < 1 or #workspace:GetPartBoundsInBox(romp.CFrame + Vector3.new(0, Beeld.MAAT.Y + 0.3, 0), Vector3.new(2, 4.6, 2), ruimte) > 0 then piep("leeg")
		else
			local _, kijk = romp.CFrame:ToEulerAnglesYXZ()
			nieuwBeeld(r, x, y, z, kijk + math.pi)
			c:PivotTo(c:GetPivot() + Vector3.new(0, Beeld.MAAT.Y + 0.1, 0)); r.op = nil
			lanceer(romp, h, SPRING)
			x, y, z = meters(romp, r)
		end
	end
	brokkel(r); pak(r, x, y, z)
	local raak, dx, dz = geklopt(r, x, y, z)
	if raak then r.op = nil; lanceer(romp, h, 7); romp.AssemblyLinearVelocity = Vector3.new(dx * 9 * S, 7 * S, dz * 9 * S) end

	if h.FloorMaterial ~= Enum.Material.Air and romp.AssemblyLinearVelocity.Y < 12 then
		local hit = workspace:Spherecast(romp.Position, 0.9, Vector3.new(0, -3.4, 0), zoek)
		local idx = if hit then hit.Instance:GetAttribute("Idx") else nil
		if type(idx) == "number" then
			local b, nieuw = r.level.blokken[idx + 1], r.op ~= idx
			r.op = idx
			if b.soort == "veer" then
				r.op = nil; lanceer(romp, h, VEER); piep("veer"); Actie:FireServer("Veer"); if idx > r.maxIdx then r.hoogte = math.max(r.hoogte, b.by); verder(r, b) end
			elseif nieuw then
				if b.soort == "brokkel" and staat(r, idx).breekt == 0 then staat(r, idx).breekt = r.t + 0.95 end
				if idx > r.maxIdx then r.hoogte = math.max(r.hoogte, b.by); verder(r, b) end
			end
		elseif hit then
			r.op = nil
			local m = hit.Instance.Parent
			if m and m:IsA("Model") and m.Parent == Beelden and not r.beeldStaat[m] then r.beeldStaat[m] = r.t + 1.6; Actie:FireServer("Vreemd") end
		end
	end
	if r.vaart > 0 and r.t - r.laatste > 2.2 then r.vaart = 0; Actie:FireServer("Mis") end
	r.lava = math.max(r.lava + math.min(1.75, 0.45 + r.t * 0.0075) * (r.opties.lavaX or 1) * dt, r.hoogte - 24)
	if y < r.lava + 0.15 then sterf() end
end

----- Stuiter: vanzelf springen langs de rand van de toren
local besturing: any = nil
task.spawn(function()
	local ok, uit = pcall(function() return (require :: any)(ik:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end)
	if ok then besturing = uit end
end)
local function stapStuiter(r: Run, dt: number, romp: BasePart, h: Humanoid)
	romp.Anchored = false; h.PlatformStand = true; h.AutoRotate = false
	local stuur = 0
	if besturing then stuur = -(besturing:GetMoveVector() :: Vector3).X end -- rechts op het scherm is een kleinere hoek
	local test = if RunService:IsStudio() then ik:GetAttribute("TestStuur") else nil
	if type(test) == "number" then stuur = test end
	if not r.begonnen and (math.abs(stuur) > 0.1 or wilVersteen or h.Jump) then vertrek(r); r.vy = HUP end
	local t = klok()
	if r.begonnen then
		r.t += dt; r.verdoofd -= dt; brokkel(r)
		local wens = if r.verdoofd > 0 then 0 else stuur * STUUR + (r.opties.wind or 0) * math.sin(r.t * 0.55)
		r.va += math.clamp(wens - r.va, -60 * dt, 60 * dt)
		r.a += r.va * dt / 10
		if wilVersteen then
			if r.steen > 0 then
				nieuwBeeld(r, math.cos(r.a) * 10, r.y, math.sin(r.a) * 10, math.pi / 2 - r.a); r.y += Beeld.MAAT.Y / S; r.vy = HUP
			else piep("leeg") end
		end
		local oud = r.y
		r.vy = math.max(-26, r.vy - ZWAAR * dt); r.y += r.vy * dt
		local x, z = math.cos(r.a) * 10, math.sin(r.a) * 10
		if r.vy <= 0 then
			local raak: Toren.Blok? = nil
			local hoogst = -math.huge
			for _, b in r.level.blokken do
				if b.by > oud + 0.02 then break end
				if b.by < r.y or staat(r, b.idx).weg then continue end
				local bx, by, bz = Toren.plek(b, t)
				if by > hoogst and math.abs(x - bx) < b.hx + 0.32 and math.abs(z - bz) < b.hz + 0.32 then raak = b; hoogst = by end
			end
			local steen: Model? = nil
			local function kijk(m: Instance)
				local blok = if m:IsA("Model") then m.PrimaryPart else nil
				if not m:IsA("Model") or not blok or (r.beeldStaat[m] or 0) < 0 then return end
				if m.Parent == Beelden and not blok.CanQuery then return end
				local px, py, pz = Plek.meters(r.spel, r.uitd ~= nil, blok.Position + Vector3.new(0, Beeld.MAAT.Y / 2, 0))
				if py <= oud + 0.02 and py >= r.y and py > hoogst and math.abs(x - px) < 0.92 and math.abs(z - pz) < 0.92 then steen = m; hoogst = py end
			end
			for _, m in r.eigen do kijk(m) end
			for _, m in Beelden:GetChildren() do kijk(m) end
			if hoogst > -math.huge then
				r.y = hoogst; r.vy = HUP
				local b = raak
				if steen then
					if (steen :: Model).Parent == Beelden and not r.beeldStaat[steen] then r.beeldStaat[steen :: Model] = r.t + 0.12; Actie:FireServer("Vreemd") end
				elseif b then
					if b.soort == "veer" then r.vy = SUPER; piep("veer"); Actie:FireServer("Veer") end
					if b.soort == "brokkel" then staat(r, b.idx).breekt = r.t + 0.12 end
					if b.by > r.hoogte + 0.01 and b.idx > r.maxIdx then r.hoogte = b.by; verder(r, b)
					elseif r.vaart > 0 then r.vaart = 0; Actie:FireServer("Mis") end
				end
			end
		end
		r.top = math.max(r.top, r.y); pak(r, x, r.y, z)
		local raak, dx, dz = geklopt(r, x, r.y, z)
		if raak then r.vy = 7; r.va = (dx * -math.sin(r.a) + dz * math.cos(r.a)) * 9 end
		r.lava = math.max(r.lava + math.min(1.6, 0.2 + r.t * 0.008) * dt, r.hoogte - 8.5, r.top - 17)
	end
	local p = Plek.wereld(r.spel, r.uitd ~= nil, math.cos(r.a) * 10, r.y, math.sin(r.a) * 10) + Vector3.new(0, Plek.heup(ik.Character), 0)
	local raaklijn = Vector3.new(-math.sin(r.a), 0, math.cos(r.a)) * (if math.abs(r.va) > 1 then math.sign(r.va) else 0)
	local kijk = if raaklijn.Magnitude > 0 then raaklijn else Vector3.new(math.cos(r.a), 0, math.sin(r.a))
	romp.CFrame = CFrame.lookAt(p, p + kijk)
	romp.AssemblyLinearVelocity = Vector3.new(0, r.vy * S, 0); romp.AssemblyAngularVelocity = Vector3.zero
	if r.begonnen and r.y < r.lava + 0.15 then sterf() end
end

----- elke stap
RunService.PreSimulation:Connect(function(dt)
	local r = run
	if not r then return end
	dt = math.min(dt, 0.05)
	local c, romp, h = lijf()
	local y = 0
	if c and romp and h then
		if stand == "spel" then if r.spel == "stuiter" then stapStuiter(r, dt, romp, h) else stapVersteen(r, dt, c, romp, h) end end
		local _, my = meters(romp, r); y = if r.spel == "stuiter" then math.max(r.hoogte, r.y) else my
	end
	wilVersteen = false
	r.level.tot(math.max(r.hoogte, y) + 60)
	Wereld.teken(r.level, r.staat, r.gepakt, y, if stand == "spel" then r.lava else -5, klok(), r.spel == "versteen")
	if stand == "spel" then
		local rivaal: string? = nil
		if not r.uitd then
			for _, l in lijsten[r.spel] or {} do if l.id ~= ik.UserId and l.dm > r.hoogte * 10 then rivaal = `{l.naam} op {math.floor(l.dm / 10)} m` end end
		end
		Scherm.hud(true, r.hoogte, y - r.lava, profiel.munten + r.munten, r.vaart, r.steen, rivaal)
	end
end)

-- de camera draait vanzelf mee rond de toren; zelf kijken blijft gewoon werken
local camY = 0
RunService:BindToRenderStep("VersteenCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local r = run
	local cam = workspace.CurrentCamera
	local _, romp = lijf()
	if not r or not cam or not romp then vorigeHoek = nil; return end
	if r.spel == "stuiter" and stand == "spel" then
		cam.CameraType = Enum.CameraType.Scriptable
		local doel = math.max(r.hoogte + 2.5, r.y - 1)
		camY += (doel - camY) * math.min(1, dt * (if math.abs(doel - camY) > 5 then 9 else 5))
		local afstand = if cam.ViewportSize.X < cam.ViewportSize.Y then 27 else 24
		local o = oorsprong(r)
		cam.FieldOfView = 60
		cam.CFrame = CFrame.lookAt(o + Vector3.new(math.cos(r.a) * afstand, camY + 3, math.sin(r.a) * afstand) * S, o + Vector3.new(0, camY + 0.6, 0) * S)
		return
	end
	if stand ~= "spel" then -- in het menu kijk je je avatar aan
		cam.CameraType = Enum.CameraType.Scriptable; cam.FieldOfView = 60; vorigeHoek = nil
		local p = oorsprong(r) + Vector3.new(10 * S, 3, 0)
		cam.CFrame = CFrame.lookAt(p + Vector3.new(6, 1.5, 17), p + Vector3.new(0, -3.6, 0))
		return
	end
	if cam.CameraType == Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Custom; cam.FieldOfView = 70
		cam.CFrame = CFrame.lookAt(romp.Position + Vector3.new(7, 9, -22), romp.Position + Vector3.new(0, 2, 0))
	end
	local d = romp.Position - oorsprong(r)
	local hoek = math.atan2(d.Z, d.X)
	if vorigeHoek and stand == "spel" then
		local dh = math.atan2(math.sin(hoek - vorigeHoek), math.cos(hoek - vorigeHoek))
		local midden = CFrame.new(romp.Position)
		cam.CFrame = midden * CFrame.Angles(0, -dh, 0) * midden:Inverse() * cam.CFrame
	end
	vorigeHoek = hoek
end)

----- knoppen en menu
ContextActionService:BindAction("Versteen", function(_, s) if s == Enum.UserInputState.Begin and stand == "spel" then wilVersteen = true end; return Enum.ContextActionResult.Pass end, false, Enum.KeyCode.E, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonX)
Scherm.opVersteen = function() if stand == "spel" then wilVersteen = true end end
if RunService:IsStudio() then ik:GetAttributeChangedSignal("TestVersteen"):Connect(Scherm.opVersteen) end -- alleen voor testen in Studio

local function speel(u: string?)
	if stand == "laden" then return end
	stand = "laden"; uitdId = u; Scherm.klaar(false); Scherm.menu(false)
	Actie:FireServer("Start", spel, u)
	task.delay(4, function() if stand == "laden" then stand = "menu"; Scherm.menu(true, spel) end end)
end
local function naarMenu()
	stand = "menu"; uitdId = nil; Scherm.klaar(false); Scherm.hud(false)
	run = maakRun(0, spel, if dagNu > 0 then dagNu else Plek.dag(), nil)
	zetBeelden(); zetKlaar(run :: Run); Scherm.menu(true, spel)
	Actie:FireServer("Lijst", spel)
end
Scherm.opWeer = function() speel(uitdId) end
Scherm.opMenu = naarMenu
Scherm.opSluit = function() lijsttab = nil; if stand == "menu" then Scherm.menu(true, spel) end end

local function getal(n: number): string return tostring(math.floor(n)) end
local OPEN: { [string]: (houd: boolean?) -> () } = {}
function OPEN.lijst(houd)
	if not houd then Actie:FireServer("Lijst", spel) end
	local rijen: { Scherm.Rij } = {}
	for i, l in lijsten[spel] or {} do table.insert(rijen, { titel = `{i}. {l.naam}`, rechts = string.format("%.1f m", l.dm / 10), kleur = if l.id == ik.UserId then Color3.fromHex("ffc93c") else nil }) end
	if #rijen == 0 then table.insert(rijen, { titel = "Nog niemand vandaag" }) end
	Scherm.lijst(if spel == "stuiter" then "Stuiter vandaag" else "Versteen vandaag", rijen, houd)
end
function OPEN.uitd(houd)
	local tot = Doelen.telSterren(profiel)
	local rijen: { Scherm.Rij } = { { titel = `{tot} van {#Doelen.UITDAGINGEN * 3} sterren`, kop = true } }
	for _, u in Doelen.UITDAGINGEN do
		local n, open = profiel.sterren[u.id] or 0, tot >= u.nodig
		table.insert(rijen, { titel = `{u.titel} {string.rep("★", n)}{string.rep("☆", 3 - n)}`, tekst = `{if u.spel == "stuiter" then "Stuiter" else "Versteen"}. {u.tekst} Sterren bij {table.concat(u.doelen, ", ")} {u.meet}.`,
			knop = if open then "Speel" else `{u.nodig} sterren`, klik = if open then function() lijsttab = nil; spel = u.spel; Scherm.sluit(); speel(u.id) end else nil })
	end
	Scherm.lijst("Uitdagingen", rijen, houd)
end
function OPEN.prest(houd)
	local rijen: { Scherm.Rij } = {}
	local af = 0
	for _, p in Doelen.PRESTATIES do
		local heb, v = profiel.prest[p.id] == true, profiel.tellers[p.teller] or 0
		if heb then af += 1 end
		local g = p.geeft
		table.insert(rijen, { titel = p.titel, tekst = `{p.tekst}. {p.munten} munten{if g then " en " .. string.lower(Doelen.DINGEN[g.soort][g.nr + 1].naam) else ""}.`, rechts = if heb then "Gehaald" else `{getal(v)}/{p.doel}`, deel = if heb then 1 else v / p.doel })
	end
	table.insert(rijen, 1, { titel = `{af} van {#Doelen.PRESTATIES} gehaald`, kop = true })
	Scherm.lijst("Prestaties", rijen, houd)
end
function OPEN.opdr(houd)
	local rijen: { Scherm.Rij } = {}
	for _, o in profiel.opdr do
		local d = Doelen.OPDRACHTEN[o.i]
		table.insert(rijen, { titel = string.format(d.tekst, o.n), tekst = `{d.munten} munten`, rechts = if o.v >= o.n then "Klaar" else `{getal(o.v)}/{o.n}`, deel = o.v / o.n })
	end
	Scherm.lijst("Vandaag", rijen, houd)
end
local robuxPrijs: { [number]: number } = {}
task.spawn(function()
	for _, a in Doelen.ROBUX do
		if a.id > 0 then local ok, info = pcall(function() return MarketplaceService:GetProductInfoAsync(a.id, Enum.InfoType.Product) end); local prijs = if ok then tonumber(info.PriceInRobux) else nil; if prijs then robuxPrijs[a.id] = prijs end end
	end
end)
function OPEN.kast(houd)
	local rijen: { Scherm.Rij } = { { titel = `Je hebt {profiel.munten} munten`, kop = true } }
	for _, a in Doelen.ROBUX do
		local al, prijs = Doelen.heeftAl(profiel, a), robuxPrijs[a.id]
		if prijs or RunService:IsStudio() then -- zonder productnummer is het alleen in Studio te zien
			table.insert(rijen, { titel = a.naam, tekst = a.tekst, knop = if al then "Heb je al" elseif prijs then `{prijs} Robux` else "Nummer mist", klik = if prijs and not al then function() MarketplaceService:PromptProductPurchase(ik, a.id) end else nil })
		end
	end
	for _, k in { { "hoed", "Hoeden" }, { "spoor", "Sporen" }, { "beeld", "Beelden" } } do
		table.insert(rijen, { titel = k[2], kop = true })
		for i, d in Doelen.DINGEN[k[1]] do
			local nr = i - 1
			local heb, aan, prijs = profiel.heb[k[1]][tostring(nr)] == true, profiel.aan[k[1]] == nr, d.prijs
			local via = if not heb and not prijs and not d.robux then Doelen.prestatieVoor(k[1], nr) else nil
			local kan = not aan and (heb or (prijs ~= nil and profiel.munten >= prijs))
			table.insert(rijen, { titel = d.naam, tekst = if via then `Vrij te spelen met {via.titel}` elseif d.robux and not heb then "Zit in het Kristalpakket" else nil, kleur = if aan then Color3.fromHex("ffc93c") else nil,
				knop = if aan then "Aan" elseif heb then "Aantrekken" elseif via or not prijs then "Op slot" else `{prijs} munten`, klik = if kan then function() Actie:FireServer("Kies", k[1], nr) end else nil })
		end
	end
	Scherm.lijst("Uiterlijk", rijen, houd)
end
Scherm.verbind({
	kies = function(s) if s ~= spel and stand == "menu" then spel = s; naarMenu() end end,
	speel = function() speel(nil) end,
	open = function(welk) lijsttab = welk; Scherm.menu(false); OPEN[welk]() end,
})

----- berichten van de server
local NIEUWS: { [string]: (...any) -> () } = {}
function NIEUWS.Profiel(p: Doelen.Profiel, geladen: boolean, dag: number)
	local eerste, nieuweDag = dagNu == 0, dagNu ~= dag
	profiel = p; dagNu = dag
	if eerste and not geladen then Scherm.toast("Voortgang wordt niet bewaard", "Zet in Studio API-toegang aan, of kom later terug.") end
	if stand == "menu" and nieuweDag then naarMenu(); if lijsttab then Scherm.menu(false) end end
	if lijsttab and Scherm.isOpen() then OPEN[lijsttab](true) end
end
function NIEUWS.Begin(d)
	local u = if d.uitd then Doelen.uitdaging(d.uitd) else nil
	local r = maakRun(d.nr, d.spel, d.seed, u)
	run = r; camY = 2.5; vorigeHoek = nil; wilVersteen = false
	zetBeelden(); zetKlaar(r)
	Wereld.teken(r.level, r.staat, r.gepakt, 0, r.lava, klok(), r.spel == "versteen")
	Scherm.plaatsKnop(r.spel == "stuiter", UserInputService.TouchEnabled); Scherm.klaar(false); Scherm.menu(false)
	local _, romp = lijf()
	if romp then romp.Anchored = false end
	stand = "spel"
	if r.spel == "stuiter" and not geleerd.stuiter then Scherm.tip("Stuur naar links of rechts. Springen gaat vanzelf.") elseif r.spel == "versteen" and geleerd.versteen == 0 then geleerd.versteen = 1; Scherm.tip("Spring van blok naar blok en blijf voor de lava uit.") end
end
function NIEUWS.Einde(d)
	if stand ~= "wacht" and stand ~= "spel" then return end
	stand = "klaar"; Scherm.hud(false); Scherm.tip(nil)
	local u = if d.uitd then Doelen.uitdaging(d.uitd) else nil
	local m = string.format("%.1f m", d.dm / 10)
	if u then
		local volg = u.doelen[d.sterren + 1]
		Scherm.klaar(true, `{u.titel} {string.rep("★", d.sterren)}{string.rep("☆", 3 - d.sterren)}`, if u.meet == "munten" then `{d.munten}` else m, (if volg then `Volgende ster bij {volg} {u.meet}.` else "Alle drie de sterren gehaald.") .. (if d.sterren > d.had then ` Je verdient {(d.sterren - d.had) * 30} munten.` else ""))
	else
		local t = if d.dm > 0 and d.dm >= d.best then "Je beste van vandaag." else string.format("Je beste van vandaag is %.1f m.", d.best / 10)
		for _, l in lijsten[d.spel] or {} do if l.id ~= ik.UserId and l.dm > d.dm then t = string.format("Nog %.1f m en je bent %s voorbij.", (l.dm - d.dm + 1) / 10, l.naam) end end
		Scherm.klaar(true, "De lava had je", m, `{t} Je pakte {d.munten} munten.`)
	end
	Actie:FireServer("Lijst", d.spel)
end
function NIEUWS.Gehaald(g) Scherm.toast(g.titel, g.tekst); piep("zone") end
function NIEUWS.Lijst(welk, l) lijsten[welk] = l; if lijsttab == "lijst" and Scherm.isOpen() and welk == spel then OPEN.lijst(true) end end
Nieuws.OnClientEvent:Connect(function(soort: string, ...) local f = NIEUWS[soort]; if f then f(...) end end)

local function nieuwLijf(c: Model)
	c:WaitForChild("HumanoidRootPart"); c:WaitForChild("Humanoid"); task.wait()
	if stand == "menu" or stand == "klaar" or stand == "wacht" then local r = run; if r then zetKlaar(r) end end
	if stand == "spel" then stand = "wacht"; naarMenu() end
end
ik.CharacterAdded:Connect(nieuwLijf)
run = maakRun(0, spel, Plek.dag(), nil); Scherm.menu(true, spel)
if ik.Character then task.spawn(nieuwLijf, ik.Character) end
Actie:FireServer("Hallo"); Actie:FireServer("Lijst", "versteen"); Actie:FireServer("Lijst", "stuiter")
