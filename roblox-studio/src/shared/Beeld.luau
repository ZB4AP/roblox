--!strict
-- Maakt een stenen beeld. De server gebruikt dit voor iedereen, de speler zelf voor een beeld zonder vertraging.
local Doelen = require(script.Parent.Doelen)
local Beeld = {}
Beeld.MAAT = Vector3.new(3.6, 5.1, 3.6)

-- voet = plek van de voeten in studs
function Beeld.maak(voet: Vector3, kijk: number, stijl: number, naam: string?): Model
	local m = Instance.new("Model")
	m.Name = "Beeld"
	local k = (Doelen.DINGEN.beeld[stijl + 1] or Doelen.DINGEN.beeld[1]).k or { 0x9aa5ae, 0x86929c, 0x727d87 }
	local basis = CFrame.new(voet) * CFrame.Angles(0, kijk, 0)
	local function deel(x: number, y: number, z: number, maat: Vector3, kleur: number): Part
		local p = Instance.new("Part")
		p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
		p.Size = maat; p.CFrame = basis * CFrame.new(x, y, z)
		p.Color = Color3.fromHex(string.format("%06x", kleur)); p.Material = Enum.Material.Slate
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = m
		return p
	end
	deel(-0.5, 0.65, 0, Vector3.new(0.85, 1.3, 0.9), k[3]); deel(0.5, 0.65, 0, Vector3.new(0.85, 1.3, 0.9), k[3])
	deel(0, 2.1, 0, Vector3.new(2, 1.6, 1.2), k[2])
	deel(-1.3, 2.9, 0, Vector3.new(0.6, 2.2, 0.7), k[2]); deel(1.3, 2.9, 0, Vector3.new(0.6, 2.2, 0.7), k[2])
	deel(0, 4, 0, Vector3.new(2.2, 2.2, 2.1), k[1])
	local blok = Instance.new("Part") -- onzichtbaar blok waar je op staat
	blok.Name = "Blok"; blok.Anchored = true; blok.CanTouch = false; blok.Transparency = 1
	blok.Size = Beeld.MAAT; blok.CFrame = CFrame.new(voet + Vector3.new(0, Beeld.MAAT.Y / 2, 0))
	blok.Parent = m
	m.PrimaryPart = blok
	if naam then
		local bord = Instance.new("BillboardGui")
		bord.Size = UDim2.fromScale(7, 1.3); bord.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0); bord.MaxDistance = 90
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.TextScaled = true; t.Font = Enum.Font.GothamBold
		t.TextColor3 = Color3.new(1, 1, 1); t.TextStrokeTransparency = 0.3; t.Text = naam; t.Parent = bord
		bord.Parent = blok
	end
	return m
end
return Beeld
