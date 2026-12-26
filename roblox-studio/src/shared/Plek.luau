--!strict
-- Omrekenen tussen meters in de toren en studs in de wereld, en de datum in Nederland.
local Toren = require(script.Parent.Toren)
local Plek = {}
-- van voeten tot het midden van de avatar, in studs; verschilt per avatar
function Plek.heup(lijf: Model?): number
	local h = lijf and lijf:FindFirstChildOfClass("Humanoid")
	local r = lijf and lijf:FindFirstChild("HumanoidRootPart")
	if not h or not r or not r:IsA("BasePart") or h.RigType == Enum.HumanoidRigType.R6 then return 3 end
	return h.HipHeight + r.Size.Y / 2
end
local S = Toren.SCHAAL

-- Elke game heeft een eigen toren; uitdagingen staan apart
function Plek.oorsprong(spel: string, uitd: boolean): Vector3
	return Vector3.new(if spel == "stuiter" then 1200 else 0, 0, if uitd then 1200 else 0)
end
function Plek.wereld(spel: string, uitd: boolean, x: number, y: number, z: number): Vector3
	return Plek.oorsprong(spel, uitd) + Vector3.new(x, y, z) * S
end
function Plek.meters(spel: string, uitd: boolean, v: Vector3): (number, number, number)
	local d = (v - Plek.oorsprong(spel, uitd)) / S
	return d.X, d.Y, d.Z
end

local function laatsteZondag(jaar: number, maand: number): number
	local t = os.time({ year = jaar, month = maand, day = 31, hour = 1 })
	return t - ((os.date("!*t", t) :: any).wday - 1) * 86400
end
-- 20261226 op 26 december 2026, Nederlandse tijd
function Plek.dag(nu: number?): number
	local t = nu or os.time()
	local jaar = (os.date("!*t", t) :: any).year
	local zomer = t >= laatsteZondag(jaar, 3) and t < laatsteZondag(jaar, 10)
	local d = os.date("!*t", t + (if zomer then 7200 else 3600)) :: any
	return d.year * 10000 + d.month * 100 + d.day
end
return Plek
