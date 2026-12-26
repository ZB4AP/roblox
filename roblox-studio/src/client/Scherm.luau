--!strict
-- Alle schermen: tijdens het klimmen, het menu, lijsten en het resultaat.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Taal = require(game:GetService("ReplicatedStorage"):WaitForChild("Gedeeld"):WaitForChild("Taal"))
local T = Taal.t
Taal.engels = string.sub(string.lower(Players.LocalPlayer.LocaleId), 1, 2) ~= "nl" -- de taal van je Roblox-account
local Scherm = {}
local INKT, WIT, ZON, STEEN = Color3.fromHex("14222e"), Color3.new(1, 1, 1), Color3.fromHex("ffc93c"), Color3.fromHex("e6ecf0")
local KOP, TEKST = Enum.Font.LuckiestGuy, Enum.Font.GothamBold

local gui = Instance.new("ScreenGui")
gui.Name = "Versteen"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = false; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function kader(ouder: Instance, maat: UDim2, plek: UDim2, anker: Vector2?, kleur: Color3?): Frame
	local f = Instance.new("Frame")
	f.Size = maat; f.Position = plek; f.AnchorPoint = anker or Vector2.zero; f.BorderSizePixel = 0
	if kleur then f.BackgroundColor3 = kleur; local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f else f.BackgroundTransparency = 1 end
	f.Parent = ouder
	return f
end
local function tekst(ouder: Instance, t: string, grootte: number, kleur: Color3, maat: UDim2, plek: UDim2, font: Enum.Font?, lijn: Enum.TextXAlignment?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1; l.Text = T(t); l.TextSize = grootte; l.TextColor3 = kleur; l.Size = maat; l.Position = plek
	l.Font = font or TEKST; l.TextXAlignment = lijn or Enum.TextXAlignment.Left; l.TextWrapped = true; l.Parent = ouder
	return l
end
local function rand(l: TextLabel, dik: number) local s = Instance.new("UIStroke"); s.Thickness = dik; s.Color = INKT; s.Parent = l end
local function knop(ouder: Instance, t: string, maat: UDim2, plek: UDim2, kleur: Color3, grootte: number, klik: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Text = T(t); b.Size = maat; b.Position = plek; b.BackgroundColor3 = kleur; b.TextColor3 = INKT; b.TextSize = grootte; b.Font = TEKST; b.TextWrapped = true
	b.BorderSizePixel = 0; b.AutoButtonColor = true; b.Parent = ouder
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b
	b.Activated:Connect(function() klik() end)
	return b
end
local schalen: { UIScale } = {}
local function schaal(f: Instance) local s = Instance.new("UIScale"); s.Parent = f; table.insert(schalen, s) end
local function meet()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local v = cam.ViewportSize
	local f = math.clamp(math.min(v.X / 460, v.Y / 600), 0.5, 1.15)
	for _, s in schalen do s.Scale = f end
end

-- tijdens het klimmen
local hud = kader(gui, UDim2.fromScale(1, 1), UDim2.new()); hud.Visible = false
local meterKader = kader(hud, UDim2.fromOffset(300, 160), UDim2.new(1, -14, 0, 6), Vector2.new(1, 0)); schaal(meterKader)
local hoogte = tekst(meterKader, "0 m", 58, WIT, UDim2.fromOffset(300, 56), UDim2.new(), KOP, Enum.TextXAlignment.Right); rand(hoogte, 3)
local lavaT = tekst(meterKader, "", 18, Color3.fromHex("ffd9a0"), UDim2.fromOffset(300, 22), UDim2.fromOffset(0, 58), nil, Enum.TextXAlignment.Right); rand(lavaT, 2)
local muntT = tekst(meterKader, "", 18, ZON, UDim2.fromOffset(300, 22), UDim2.fromOffset(0, 82), nil, Enum.TextXAlignment.Right); rand(muntT, 2)
local vaartT = tekst(meterKader, "", 34, ZON, UDim2.fromOffset(300, 40), UDim2.fromOffset(0, 110), KOP, Enum.TextXAlignment.Right); rand(vaartT, 3)
local versteenKnop = knop(hud, "", UDim2.fromOffset(120, 84), UDim2.new(1, -330, 1, -190), INKT, 20, function() Scherm.opVersteen() end)
versteenKnop.TextColor3 = WIT; versteenKnop.BackgroundTransparency = 0.15
local laadKader = kader(versteenKnop, UDim2.fromOffset(84, 20), UDim2.new(0.5, 0, 0, 12), Vector2.new(0.5, 0))
local ladingen: { Frame } = {}
for i = 1, 3 do local k = kader(laadKader, UDim2.fromOffset(16, 16), UDim2.fromOffset(6 + (i - 1) * 28, 2), nil, STEEN); k.Rotation = 45; table.insert(ladingen, k) end
local vt = tekst(versteenKnop, "Versteen", 18, WIT, UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 46), nil, Enum.TextXAlignment.Center); vt.TextWrapped = false
local rood = kader(gui, UDim2.fromScale(1, 0.35), UDim2.fromScale(0, 0.65)); rood.BackgroundTransparency = 1; rood.BackgroundColor3 = Color3.fromHex("ff5a2b"); rood.ZIndex = 0
local verloop = Instance.new("UIGradient"); verloop.Rotation = 90; verloop.Transparency = NumberSequence.new(1, 0); verloop.Parent = rood

local tip = tekst(gui, "", 20, INKT, UDim2.fromOffset(340, 58), UDim2.new(0.5, 0, 0.2, 0), nil, Enum.TextXAlignment.Center)
tip.AnchorPoint = Vector2.new(0.5, 0); tip.BackgroundTransparency = 0; tip.BackgroundColor3 = WIT; tip.Visible = false; schaal(tip)
do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = tip end
local flits = tekst(gui, "", 48, WIT, UDim2.new(1, 0, 0, 60), UDim2.fromScale(0, 0.34), KOP, Enum.TextXAlignment.Center); flits.TextTransparency = 1; schaal(flits)
local flitsRand = Instance.new("UIStroke"); flitsRand.Thickness = 3; flitsRand.Color = INKT; flitsRand.Transparency = 1; flitsRand.Parent = flits

local toast = kader(gui, UDim2.fromOffset(330, 62), UDim2.new(0.5, 0, 0, -120), Vector2.new(0.5, 0), WIT); toast.ZIndex = 30
local toastKop = tekst(toast, "", 19, INKT, UDim2.new(1, -24, 0, 24), UDim2.fromOffset(14, 7)); toastKop.ZIndex = 31
local toastT = tekst(toast, "", 14, INKT, UDim2.new(1, -24, 0, 28), UDim2.fromOffset(14, 30)); toastT.ZIndex = 31; toastT.Font = Enum.Font.GothamMedium
local rij: { { string } } = {}
function Scherm.toast(kop: string, t: string)
	table.insert(rij, { kop, t })
	if #rij > 1 then return end
	task.spawn(function()
		while rij[1] do
			toastKop.Text = T(rij[1][1]); toastT.Text = T(rij[1][2])
			TweenService:Create(toast, TweenInfo.new(0.25), { Position = UDim2.new(0.5, 0, 0, 12) }):Play(); task.wait(2.5)
			TweenService:Create(toast, TweenInfo.new(0.25), { Position = UDim2.new(0.5, 0, 0, -120) }):Play(); task.wait(0.3)
			table.remove(rij, 1)
		end
	end)
end
function Scherm.tip(t: string?) tip.Visible = t ~= nil; if t then tip.Text = T(t) end end
function Scherm.flits(t: string)
	flits.Text = T(t); flits.TextTransparency = 0; flitsRand.Transparency = 0
	local d = TweenInfo.new(0.7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 1)
	TweenService:Create(flits, d, { TextTransparency = 1 }):Play(); TweenService:Create(flitsRand, d, { Transparency = 1 }):Play()
end
Scherm.opVersteen = function() end
function Scherm.hud(aan: boolean, h: number?, lava: number?, munten: number?, vaart: number?, steen: number?, rivaal: string?)
	hud.Visible = aan
	if not aan then rood.BackgroundTransparency = 1; return end
	hoogte.Text = `{math.floor(h or 0)} m`; muntT.Text = T(`{munten or 0} munten` .. (if rivaal then `   {rivaal}` else ""))
	local l = math.max(0, math.floor((lava or 0) + 0.5)); lavaT.Text = T(`Lava {l} m onder je`)
	rood.BackgroundTransparency = math.clamp((l - 2) / 9, 0.35, 1)
	local v = vaart or 0
	vaartT.Text = if v > 2 then T(`{v} vaart`) else ""
	for i, k in ladingen do local vol = i <= (steen or 0); k.BackgroundColor3 = if vol then Color3.fromHex("54f0ff") else STEEN; k.BackgroundTransparency = if vol then 0 else 0.8 end
end
function Scherm.plaatsKnop(stuiter: boolean, tik: boolean)
	local v = (workspace.CurrentCamera :: Camera).ViewportSize
	if not tik then versteenKnop.Position = UDim2.new(0.5, -60, 1, -100)
	elseif stuiter then versteenKnop.Position = UDim2.new(1, -140, 1, -120)
	elseif math.min(v.X, v.Y) <= 500 then versteenKnop.Position = UDim2.new(1, -225, 1, -108)
	else versteenKnop.Position = UDim2.new(1, -310, 1, -205) end
end

-- menu
local menu = kader(gui, UDim2.fromOffset(420, 330), UDim2.new(0.5, 0, 1, -14), Vector2.new(0.5, 1)); schaal(menu)
local titel = tekst(menu, "Ultimate Jump Obby", 47, WIT, UDim2.new(1, 40, 0, 46), UDim2.fromOffset(-20, -8), KOP, Enum.TextXAlignment.Center); rand(titel, 4)
local onder = tekst(menu, "(impossible!!!!)", 26, ZON, UDim2.new(1, 0, 0, 28), UDim2.fromOffset(0, 35), KOP, Enum.TextXAlignment.Center); rand(onder, 3)
local uitleg = tekst(menu, "", 17, WIT, UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, 64), nil, Enum.TextXAlignment.Center); rand(uitleg, 2)
export type Menu = { kies: (string) -> (), speel: () -> (), open: (string) -> () }
local acties: Menu = { kies = function() end, speel = function() end, open = function() end }
function Scherm.verbind(m: Menu) acties = m end
local keus: { [string]: TextButton } = {
	versteen = knop(menu, "Versteen", UDim2.fromOffset(204, 44), UDim2.fromOffset(0, 114), STEEN, 19, function() acties.kies("versteen") end),
	stuiter = knop(menu, "Stuiter", UDim2.fromOffset(204, 44), UDim2.fromOffset(216, 114), STEEN, 19, function() acties.kies("stuiter") end),
}
knop(menu, "Speel de dagtoren", UDim2.new(1, 0, 0, 58), UDim2.fromOffset(0, 168), ZON, 25, function() acties.speel() end)
for i, k in { { "Ranglijst", "lijst" }, { "Uitdagingen", "uitd" }, { "Uiterlijk", "kast" }, { "Prestaties", "prest" }, { "Opdrachten", "opdr" } } do
	local breed = if i <= 3 then 132 else 204
	local x = if i <= 3 then (i - 1) * 144 else (i - 4) * 216
	knop(menu, k[1], UDim2.fromOffset(breed, 40), UDim2.fromOffset(x, if i <= 3 then 238 else 286), STEEN, 16, function() acties.open(k[2]) end)
end
function Scherm.menu(aan: boolean, spel: string?)
	menu.Visible = aan
	if spel then
		uitleg.Text = T(if spel == "stuiter" then "Je springt vanzelf. Stuur links en rechts rond de toren en mis geen blok." else "Klim voor de lava uit. Te ver? Verander in steen en spring van jezelf af.")
		for n, b in keus do b.BackgroundColor3 = if n == spel then WIT else INKT; b.TextColor3 = if n == spel then INKT else WIT end
	end
end

-- lijsten
export type Rij = { titel: string, tekst: string?, rechts: string?, deel: number?, kop: boolean?, kleur: Color3?, knop: string?, klik: (() -> ())? }
local paneel = kader(gui, UDim2.fromOffset(430, 540), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), WIT); paneel.Visible = false; paneel.ZIndex = 10; schaal(paneel)
local paneelTitel = tekst(paneel, "", 30, INKT, UDim2.new(1, -120, 0, 40), UDim2.fromOffset(18, 12), KOP)
knop(paneel, "Sluit", UDim2.fromOffset(84, 38), UDim2.new(1, -98, 0, 12), STEEN, 16, function() Scherm.sluit() end)
local rol = Instance.new("ScrollingFrame")
rol.Size = UDim2.new(1, -24, 1, -72); rol.Position = UDim2.fromOffset(12, 60); rol.BackgroundTransparency = 1; rol.BorderSizePixel = 0; rol.ScrollBarThickness = 6
rol.ScrollBarImageColor3 = INKT; rol.AutomaticCanvasSize = Enum.AutomaticSize.Y; rol.CanvasSize = UDim2.new(); rol.Parent = paneel
local stapel = Instance.new("UIListLayout"); stapel.Padding = UDim.new(0, 8); stapel.SortOrder = Enum.SortOrder.LayoutOrder; stapel.Parent = rol
Scherm.opSluit = function() end
local function chat(aan: boolean) pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, aan) end) end
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end) -- we hebben een eigen ranglijst
function Scherm.sluit() paneel.Visible = false; chat(true); Scherm.opSluit() end
function Scherm.isOpen(): boolean return paneel.Visible end
function Scherm.lijst(kop: string, rijen: { Rij }, houd: boolean?)
	paneelTitel.Text = T(kop)
	for _, k in rol:GetChildren() do if k:IsA("GuiObject") then k:Destroy() end end
	for i, r in rijen do
		local hoog = if r.kop then 34 elseif r.tekst then (if r.deel then 74 else 62) else 42
		local f = kader(rol, UDim2.new(1, -10, 0, hoog), UDim2.new(), nil, if r.kop then nil else r.kleur or STEEN); f.LayoutOrder = i
		local ruimte = if r.knop then 130 elseif r.rechts then 110 else 20
		local t = tekst(f, r.titel, if r.kop then 20 else 17, INKT, UDim2.new(1, -ruimte, 0, 22), UDim2.fromOffset(if r.kop then 2 else 12, if r.tekst then 7 else 9)); t.TextWrapped = false; t.TextTruncate = Enum.TextTruncate.AtEnd
		if r.tekst then local u = tekst(f, r.tekst, 13, INKT, UDim2.new(1, -ruimte, 0, 30), UDim2.fromOffset(12, 28), Enum.Font.GothamMedium); u.TextYAlignment = Enum.TextYAlignment.Top end
		if r.rechts then tekst(f, r.rechts, 16, INKT, UDim2.fromOffset(100, 22), UDim2.new(1, -110, 0, if r.tekst then 7 else 9), nil, Enum.TextXAlignment.Right) end
		if r.knop then
			local b = knop(f, r.knop, UDim2.fromOffset(112, 40), UDim2.new(1, -120, 0.5, -20), if r.klik then ZON else WIT, 14, r.klik or function() end)
			b.Active = r.klik ~= nil; b.AutoButtonColor = r.klik ~= nil
		end
		if r.deel then
			local achter = kader(f, UDim2.new(1, -24, 0, 7), UDim2.new(0, 12, 1, -13), nil, WIT)
			kader(achter, UDim2.fromScale(math.clamp(r.deel, 0.01, 1), 1), UDim2.new(), nil, Color3.fromHex(if r.deel >= 1 then "2f9e52" else "2a6fdb"))
		end
	end
	if not houd then rol.CanvasPosition = Vector2.zero end
	paneel.Visible = true; chat(false)
end

-- resultaat
local klaar = kader(gui, UDim2.fromOffset(380, 330), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), WIT); klaar.Visible = false; schaal(klaar)
local kTitel = tekst(klaar, "", 28, INKT, UDim2.new(1, -40, 0, 34), UDim2.fromOffset(20, 16), KOP)
local kScore = tekst(klaar, "", 66, INKT, UDim2.new(1, -40, 0, 66), UDim2.fromOffset(20, 50), KOP)
local kTekst = tekst(klaar, "", 17, INKT, UDim2.new(1, -40, 0, 64), UDim2.fromOffset(20, 118), Enum.Font.GothamMedium); kTekst.TextYAlignment = Enum.TextYAlignment.Top
Scherm.opWeer = function() end
Scherm.opMenu = function() end
knop(klaar, "Nog een keer", UDim2.new(1, -40, 0, 60), UDim2.fromOffset(20, 190), ZON, 24, function() Scherm.opWeer() end)
knop(klaar, "Menu", UDim2.new(1, -40, 0, 44), UDim2.fromOffset(20, 264), STEEN, 17, function() Scherm.opMenu() end)
function Scherm.klaar(aan: boolean, kop: string?, score: string?, t: string?)
	klaar.Visible = aan
	if kop then kTitel.Text = T(kop); kScore.Text = score or ""; kTekst.Text = T(t or "") end
end
meet()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(meet)
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(meet) end
return Scherm
