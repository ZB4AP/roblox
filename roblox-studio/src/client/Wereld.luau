--!strict
-- Tekent de toren bij de speler zelf: blokken, munten, pilaar, lava en licht.
-- Alleen wat in de buurt is bestaat echt, dus de toren kan eindeloos doorgaan.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Gedeeld = game:GetService("ReplicatedStorage"):WaitForChild("Gedeeld")
local Toren = require(Gedeeld.Toren)
local S = Toren.SCHAAL

export type Staat = { weg: boolean, breekt: number, terug: number, kristalOp: number }
type Ding = { b: Toren.Blok, m: Model, lijf: Part, rest: { { p: BasePart, d: CFrame } }, kristal: BasePart?, bol: BasePart?, cf: CFrame }
local Wereld = {}
Wereld.ZONES = {
	{ naam = "De tuin", lucht = 0xbfeaf5, top = 0x7bd14f, lijf = 0x9a6a43, pilaar = 0xc9bfa8, uur = 13 },
	{ naam = "Het rif", lucht = 0xffc9a3, top = 0xff8f7a, lijf = 0xa8405e, pilaar = 0xe6cdb5, uur = 17 },
	{ naam = "De honingraat", lucht = 0xfff0b8, top = 0xffcf3f, lijf = 0xa85a12, pilaar = 0xe0a94a, uur = 16 },
	{ naam = "De ijswand", lucht = 0xe8f6ff, top = 0xf4fcff, lijf = 0x6fb0db, pilaar = 0xa9cbe6, uur = 11 },
	{ naam = "De avondmarkt", lucht = 0xff9e6b, top = 0xffc24a, lijf = 0x8a3f73, pilaar = 0x7a5a9a, uur = 17.8 },
	{ naam = "Het paddenstoelenbos", lucht = 0x7fd0a8, top = 0xe8463c, lijf = 0xf3e6cf, pilaar = 0x4f7a5c, uur = 9 },
	{ naam = "De neonmijn", lucht = 0x2b4d8f, top = 0x3df0c2, lijf = 0x2a3f7d, pilaar = 0x31406e, uur = 19 },
	{ naam = "Boven de wolken", lucht = 0x3d2c66, top = 0xe7ddff, lijf = 0x6b5aa8, pilaar = 0x4a3f75, uur = 0 },
}
local SOORT: { [string]: { number } } = { brokkel = { 0xe8c27a, 0xb07f42 }, veer = { 0xff4f9a, 0x7a1f56 }, beweeg = { 0x9f7bff, 0x4e35a0 }, klopper = { 0xc3ccd4, 0x5d6974 } }
function Wereld.kleur(k: number): Color3 return Color3.fromHex(string.format("%06x", k)) end
local kleur = Wereld.kleur
function Wereld.zone(y: number) return Wereld.ZONES[math.clamp(math.floor((y + 2) / 50) + 1, 1, #Wereld.ZONES)] end

local map = Instance.new("Folder"); map.Name = "VersteenToren"; map.Parent = workspace
Wereld.map = map
local dingen: { [number]: Ding } = {}
local munten: { [number]: Part } = {}
local pilaar: { Part } = {}
local pilaarRij, zoneNu, nacht = -999, nil :: any, false
local o = Vector3.zero

local function deel(maat: Vector3, k: number, materiaal: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
	p.Size = maat; p.Color = kleur(k); p.Material = materiaal or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end
local lava = deel(Vector3.new(700, 6, 700), 0xff6a20, Enum.Material.CrackedLava); lava.Name = "Lava"; lava.Parent = map
local gloed = deel(Vector3.new(700, 1, 700), 0xffa030, Enum.Material.Neon); gloed.Transparency = 0.72; gloed.Parent = map
local kern = deel(Vector3.new(2000, 12 * S, 12 * S), 0x777777); kern.Shape = Enum.PartType.Cylinder; kern.Transparency = 1; kern.CanCollide = true; kern.Parent = map
for _ = 1, 24 * 10 do local p = deel(Vector3.one, 0xffffff, Enum.Material.Slate); p.Parent = map; table.insert(pilaar, p) end

local function maakBlok(b: Toren.Blok, vast: boolean): Ding
	local m, rest = Instance.new("Model"), {} :: { { p: BasePart, d: CFrame } }
	local z = Wereld.zone(b.by)
	local eigen = SOORT[b.soort]
	local top, onder = if eigen then eigen[1] else z.top, if eigen then eigen[2] else z.lijf
	local bx, bz, h = b.hx * 2 * S, b.hz * 2 * S, b.h * S
	local lijf = deel(Vector3.new(bx, h, bz), onder); lijf.CanCollide = vast; lijf.CanQuery = true; lijf.CastShadow = true
	lijf:SetAttribute("Idx", b.idx); lijf.Parent = m
	local function erbij(p: BasePart, x: number, y: number, zz: number): BasePart
		table.insert(rest, { p = p, d = CFrame.new(x, y, zz) }); p.Parent = m
		return p
	end
	if b.soort == "brokkel" then
		for _, sx in { -1, 1 } do for _, sz in { -1, 1 } do erbij(deel(Vector3.new(bx / 2 - 0.2, 0.7, bz / 2 - 0.2), top), sx * bx / 4, h / 2 - 0.3, sz * bz / 4) end end
	else erbij(deel(Vector3.new(bx + 0.2, 0.8, bz + 0.2), top), 0, h / 2 - 0.36, 0) end
	if b.soort == "veer" then erbij(deel(Vector3.new(bx * 0.65, 0.5, bz * 0.65), 0xfff06b, Enum.Material.Neon), 0, h / 2 + 0.2, 0) end
	if b.soort == "beweeg" then for _, s in { -1, 1 } do erbij(deel(Vector3.new(0.5, 0.1, bz * 0.55), 0xffffff), s * bx * 0.22, h / 2 + 0.05, 0) end end
	if b.soort == "plateau" then for _, sx in { -1, 1 } do for _, sz in { -1, 1 } do erbij(deel(Vector3.new(1.3, 2.4, 1.3), z.lijf), sx * (bx / 2 - 0.9), h / 2 + 1.2, sz * (bz / 2 - 0.9)) end end end
	local d: Ding = { b = b, m = m, lijf = lijf, rest = rest, cf = CFrame.identity }
	if b.kristal then
		local k = deel(Vector3.new(1.5, 1.5, 1.5), 0x54f0ff, Enum.Material.Neon); k.Parent = m; d.kristal = k
	end
	if b.soort == "klopper" then
		local k = deel(Vector3.new(4.5, 4.5, 4.5), 0xe23b3b); k.Shape = Enum.PartType.Ball; k.CastShadow = true; k.Parent = m; d.bol = k
	end
	m.Parent = map
	return d
end

function Wereld.leeg(oorsprong: Vector3)
	for _, d in dingen do d.m:Destroy() end
	for _, p in munten do p:Destroy() end
	table.clear(dingen); table.clear(munten)
	o = oorsprong; pilaarRij = -999; zoneNu = nil
	kern.CFrame = CFrame.new(o + Vector3.new(0, 960, 0)) * CFrame.Angles(0, 0, math.pi / 2)
end
function Wereld.nacht(aan: boolean) nacht = aan; zoneNu = nil end

function Wereld.strooi(plek: Vector3, n: number, k1: number, k2: number, kracht: number?)
	local p = deel(Vector3.one * 0.2, k1); p.Transparency = 1; p.Position = plek; p.Parent = map
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false; e.Color = ColorSequence.new(kleur(k1), kleur(k2)); e.LightEmission = 0.3
	e.Size = NumberSequence.new(0.9, 0); e.Lifetime = NumberRange.new(0.35, 0.9); e.Speed = NumberRange.new(6, kracht or 18)
	e.SpreadAngle = Vector2.new(180, 180); e.Acceleration = Vector3.new(0, -45, 0); e.Parent = p
	e:Emit(n)
	Debris:AddItem(p, 1.5)
end

local LEEG: Staat = { weg = false, breekt = 0, terug = 0, kristalOp = 0 }
-- y = hoogte van de speler in meters, t = klok
function Wereld.teken(level: Toren.Level, staat: { [number]: Staat }, gepakt: { [number]: boolean }, y: number, lavaY: number, t: number, vast: boolean)
	for i, d in dingen do if d.b.by < y - 27 or d.b.by > y + 46 then d.m:Destroy(); dingen[i] = nil end end
	for _, b in level.blokken do
		if b.by > y + 45 then break end
		if b.by < y - 25 then continue end
		local s = staat[b.idx] or LEEG
		local d = dingen[b.idx]
		if not d then d = maakBlok(b, vast); dingen[b.idx] = d end
		local zicht = not s.weg
		if (d.lijf.Transparency == 0) ~= zicht then
			d.lijf.Transparency = if zicht then 0 else 1; d.lijf.CanCollide = zicht and vast; d.lijf.CanQuery = zicht
			for _, r in d.rest do r.p.Transparency = if zicht then 0 else 1 end
		end
		local x, by, z = Toren.plek(b, t)
		local cf = CFrame.new(o + Vector3.new(x, by - b.h / 2, z) * S)
		if s.breekt > 0 then cf += Vector3.new(math.sin(t * 70), 0, math.cos(t * 61)) * 0.15 end
		if cf ~= d.cf then
			d.cf = cf; d.lijf.CFrame = cf
			for _, r in d.rest do r.p.CFrame = cf * r.d end
		end
		if d.kristal then
			d.kristal.Transparency = if s.kristalOp > 0 or s.weg then 1 else 0
			d.kristal.CFrame = CFrame.new(o + Vector3.new(x, by + 1.1 + math.sin(t * 3) * 0.1, z) * S) * CFrame.Angles(0, t * 2, 0) * CFrame.Angles(0.785, 0, 0.615)
		end
		if d.bol then local kx, ky, kz = Toren.bol(b, t); d.bol.Position = o + Vector3.new(kx, ky, kz) * S end
	end
	local draai = CFrame.Angles(0, t * 3, 0)
	for i, p in munten do local m = level.munten[i]; if gepakt[i] or m.y < y - 22 or m.y > y + 36 then p:Destroy(); munten[i] = nil end end
	for i, m in level.munten do
		if m.y > y + 40 then break end
		if gepakt[i] or m.y < y - 20 or m.y > y + 35 then continue end
		local p = munten[i]
		if not p then
			p = deel(Vector3.new(0.35, 2, 2), 0xffc93c, Enum.Material.Neon); p.Shape = Enum.PartType.Cylinder; p.Parent = map; munten[i] = p
		end
		p.CFrame = CFrame.new(o + Vector3.new(m.x, m.y, m.z) * S) * draai
	end
	lava.Position = o + Vector3.new(math.sin(t * 0.13) * 20, lavaY * S - 3, math.cos(t * 0.11) * 20)
	gloed.Position = o + Vector3.new(0, lavaY * S + 0.2 + math.sin(t * 2) * 0.15, 0)

	local rij = math.floor((y - 34) / 3)
	if rij ~= pilaarRij then
		pilaarRij = rij
		for i, p in pilaar do
			local r = rij + math.floor((i - 1) / 10)
			local g = Toren.rng((r * 7331 + i % 10 * 97 + 17) % 2 ^ 31)
			local h, uit = ((i % 10) + (r % 2) * 0.5) / 10 * math.pi * 2, g() * 0.6
			local R = (4.6 + uit) * S
			p.Size = Vector3.new(2.2 * S, 2.94 * S, 3.5 * S)
			p.CFrame = CFrame.new(o + Vector3.new(math.cos(h) * R, (r * 3 + 1.5) * S, math.sin(h) * R)) * CFrame.Angles(0, -h, 0)
			local c, f = kleur(Wereld.zone(r * 3).pilaar), 0.72 + g() * 0.36
			p.Color = Color3.new(math.min(1, c.R * f), math.min(1, c.G * f), math.min(1, c.B * f))
		end
	end
	local z = Wereld.zone(y)
	if z ~= zoneNu then
		zoneNu = z
		local lucht = Lighting:FindFirstChildOfClass("Atmosphere")
		local duur = TweenInfo.new(2)
		TweenService:Create(Lighting, duur, { ClockTime = if nacht then 0 else z.uur, Brightness = if nacht then 0.5 else 2.4, OutdoorAmbient = if nacht then Color3.new(0.12, 0.14, 0.22) else Color3.new(0.55, 0.52, 0.55) }):Play()
		if lucht then TweenService:Create(lucht, duur, { Density = if nacht then 0.62 else 0.28, Haze = if nacht then 6 else 1.2, Color = if nacht then Color3.new(0.04, 0.06, 0.14) else kleur(z.lucht) }):Play() end
	end
end
return Wereld
