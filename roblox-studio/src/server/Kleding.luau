--!strict
-- Hoed en spoor op de avatar, gemaakt van blokjes zodat er geen losse bestanden nodig zijn.
local Doelen = require(game:GetService("ReplicatedStorage").Gedeeld.Doelen)
local Kleding = {}
type Stuk = { number } -- x, y, z, breed, hoog, diep, kleur, licht (1 = neon)
local VORM: { [string]: { Stuk } } = {
	plukje = { { 0, 0.85, 0, 0.3, 0.7, 0.3, 0x3f7d43 }, { 0.3, 1.2, 0, 0.7, 0.25, 0.4, 0x5fae57 } },
	hoorns = { { -0.45, 0.75, 0, 0.35, 0.5, 0.35, 0xfff1e0 }, { 0.45, 0.75, 0, 0.35, 0.5, 0.35, 0xfff1e0 }, { -0.65, 1.15, 0, 0.25, 0.45, 0.25, 0xfff1e0 }, { 0.65, 1.15, 0, 0.25, 0.45, 0.25, 0xfff1e0 } },
	antenne = { { 0, 1, 0, 0.12, 0.9, 0.12, 0x9aa5ae }, { 0, 1.55, 0, 0.42, 0.42, 0.42, 0x5cf2ff, 1 } },
	pet = { { 0, 0.62, 0, 1.4, 0.45, 1.4, 0xff5fa2 }, { 0, 0.45, -0.95, 1.2, 0.14, 0.7, 0xff5fa2 } },
	vlam = { { 0, 0.75, 0, 1.1, 0.5, 0.9, 0xff5a2b, 1 }, { 0.1, 1.15, 0, 0.7, 0.45, 0.6, 0xffa31a, 1 }, { -0.05, 1.5, 0, 0.35, 0.4, 0.35, 0xffe45c, 1 } },
	halo = { { 0, 1.3, 0.65, 1.5, 0.16, 0.2, 0xffe45c, 1 }, { 0, 1.3, -0.65, 1.5, 0.16, 0.2, 0xffe45c, 1 }, { 0.65, 1.3, 0, 0.2, 0.16, 1.1, 0xffe45c, 1 }, { -0.65, 1.3, 0, 0.2, 0.16, 1.1, 0xffe45c, 1 } },
	kroon = { { 0, 0.68, 0, 1.3, 0.4, 1.3, 0xffb400 }, { -0.5, 1.02, -0.5, 0.28, 0.35, 0.28, 0xffb400 }, { 0.5, 1.02, -0.5, 0.28, 0.35, 0.28, 0xffb400 }, { -0.5, 1.02, 0.5, 0.28, 0.35, 0.28, 0xffb400 }, { 0.5, 1.02, 0.5, 0.28, 0.35, 0.28, 0xffb400 }, { 0, 0.7, -0.67, 0.28, 0.24, 0.08, 0xe0446a, 1 } },
	kristal = { { 0, 0.62, 0, 1.3, 0.25, 1.3, 0x2f9fc4 }, { 0, 1.25, -0.5, 0.32, 1.1, 0.32, 0x54f0ff, 1 }, { -0.5, 1.05, 0, 0.28, 0.75, 0.28, 0x9ffbff, 1 }, { 0.5, 1.05, 0, 0.28, 0.75, 0.28, 0x9ffbff, 1 }, { 0, 0.98, 0.5, 0.26, 0.6, 0.26, 0xff7ae0, 1 } },
	helm = { { 0, 0.55, 0, 1.5, 0.6, 1.5, 0x5d6974 }, { 0, 0.95, 0, 0.35, 0.35, 1.5, 0xb9c2ca } },
	wolk = { { 0, 1.5, 0, 1.6, 0.6, 1, 0xffffff }, { 0.55, 1.35, 0.1, 0.9, 0.5, 0.9, 0xe6f3ff }, { -0.55, 1.4, -0.1, 0.9, 0.5, 0.8, 0xe6f3ff } },
	ogen = { { -0.4, 0.75, -0.25, 0.55, 0.55, 0.55, 0x6fdc6a }, { 0.4, 0.75, -0.25, 0.55, 0.55, 0.55, 0x6fdc6a }, { -0.4, 0.8, -0.54, 0.26, 0.26, 0.06, 0x14222e }, { 0.4, 0.8, -0.54, 0.26, 0.26, 0.06, 0x14222e } },
	sterren = { { 0, 0.68, 0, 1.3, 0.4, 1.3, 0x2b2358 }, { -0.5, 1.1, -0.5, 0.3, 0.3, 0.3, 0xffe45c, 1 }, { 0.5, 1.1, -0.5, 0.3, 0.3, 0.3, 0xffe45c, 1 }, { -0.5, 1.1, 0.5, 0.3, 0.3, 0.3, 0xffe45c, 1 }, { 0.5, 1.1, 0.5, 0.3, 0.3, 0.3, 0xffe45c, 1 } },
}
local function kleur(k: number): Color3 return Color3.fromHex(string.format("%06x", k)) end

function Kleding.trekAan(lijf: Model, aan: { [string]: number })
	local oud = lijf:FindFirstChild("VersteenHoed")
	if oud then oud:Destroy() end
	local hoofd, romp = lijf:FindFirstChild("Head"), lijf:FindFirstChild("HumanoidRootPart")
	if not hoofd or not romp or not hoofd:IsA("BasePart") or not romp:IsA("BasePart") then return end
	for _, n in { "SpoorA", "SpoorB", "Spoor" } do
		local x = romp:FindFirstChild(n)
		if x then x:Destroy() end
	end
	local hoed = Doelen.DINGEN.hoed[aan.hoed + 1]
	if hoed and hoed.vorm then
		local m = Instance.new("Model"); m.Name = "VersteenHoed"
		for _, s in VORM[hoed.vorm] do
			local p = Instance.new("Part")
			p.Size = Vector3.new(s[4], s[5], s[6]); p.Color = kleur(s[7]); p.Material = if s[8] then Enum.Material.Neon else Enum.Material.SmoothPlastic
			p.Massless = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
			local l = Instance.new("Weld"); l.Part0 = hoofd; l.Part1 = p; l.C0 = CFrame.new(s[1], s[2], s[3]); l.Parent = p
			p.Parent = m
		end
		m.Parent = lijf
	end
	local spoor = Doelen.DINGEN.spoor[aan.spoor + 1]
	local k = spoor and spoor.k
	if k then
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Name = "SpoorA"; a.Position = Vector3.new(0, 0.9, 0); a.Parent = romp
		b.Name = "SpoorB"; b.Position = Vector3.new(0, -1.6, 0); b.Parent = romp
		local punten: { ColorSequenceKeypoint } = {}
		for i, c in k do table.insert(punten, ColorSequenceKeypoint.new((i - 1) / (#k - 1), kleur(c))) end
		local t = Instance.new("Trail")
		t.Name = "Spoor"; t.Attachment0 = a; t.Attachment1 = b; t.Lifetime = 0.7; t.LightEmission = 0.6
		t.Color = ColorSequence.new(punten); t.Transparency = NumberSequence.new(0.25, 1); t.WidthScale = NumberSequence.new(1, 0.2)
		t.Parent = romp
	end
end
return Kleding
