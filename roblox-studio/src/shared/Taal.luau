--!strict
-- Nederlands of Engels. De game is in het Nederlands geschreven; deze module vertaalt wat op het scherm komt.
-- Vaste zinnen staan in ENGELS, zinnen met getallen of namen in REGELS (elk stukje wordt zelf ook vertaald).
local Taal = {}
Taal.engels = false

local ENGELS: { [string]: string } = {
	["Versteen"] = "Petrify", ["Stuiter"] = "Bounce", ["Speel de dagtoren"] = "Play today's tower", ["Ranglijst"] = "Leaderboard", ["Uitdagingen"] = "Challenges", ["Uiterlijk"] = "Outfit",
	["Prestaties"] = "Achievements", ["Opdrachten"] = "Missions", ["Sluit"] = "Close", ["Nog een keer"] = "Play again", ["Menu"] = "Menu", ["Speel"] = "Play", ["Vandaag"] = "Today",
	["Je springt vanzelf. Stuur links en rechts rond de toren en mis geen blok."] = "You jump by yourself. Steer left and right around the tower and don't miss a block.",
	["Klim voor de lava uit. Te ver? Verander in steen en spring van jezelf af."] = "Outclimb the lava. Too far to jump? Turn to stone and leap off yourself.",
	["Stuur naar links of rechts. Springen gaat vanzelf."] = "Steer left or right. Jumping is automatic.",
	["Spring van blok naar blok en blijf voor de lava uit."] = "Jump from block to block and stay ahead of the lava.",
	["Dit gat is te groot. Spring, en tik dan in de lucht op Versteen."] = "This gap is too big. Jump, then tap Petrify in mid-air.",
	["Dit gat is te groot. Spring, en druk dan in de lucht op E."] = "This gap is too big. Jump, then press E in mid-air.",
	["Mooi. Je beeld blijft vandaag staan voor andere spelers."] = "Nice! Your statue stays all day for other players.",
	["De lava had je"] = "The lava got you", ["Alle drie de sterren gehaald."] = "You got all three stars.", ["Je beste van vandaag."] = "Your best today.",
	["Nog niemand vandaag"] = "Nobody yet today", ["Gehaald"] = "Done", ["Klaar"] = "Done", ["Aan"] = "On", ["Aantrekken"] = "Wear", ["Op slot"] = "Locked", ["Heb je al"] = "Owned", ["Nummer mist"] = "No ID yet",
	["Zit in het Kristalpakket"] = "Part of the Crystal Pack", ["Hoeden"] = "Hats", ["Sporen"] = "Trails", ["Beelden"] = "Statues", ["Opdracht klaar"] = "Mission complete", ["Bedankt!"] = "Thank you!",
	["Voortgang wordt niet bewaard"] = "Progress is not being saved", ["Zet in Studio API-toegang aan, of kom later terug."] = "Turn on API access in Studio, or come back later.", ["Speler"] = "Player",
	-- werelden
	["De tuin"] = "The Garden", ["Het rif"] = "The Reef", ["De honingraat"] = "The Honeycomb", ["De ijswand"] = "The Ice Wall", ["De avondmarkt"] = "The Night Market", ["Het paddenstoelenbos"] = "The Mushroom Forest", ["De neonmijn"] = "The Neon Mine", ["Boven de wolken"] = "Above the Clouds",
	-- prestaties
	["Eerste steen"] = "First Stone", ["Beeldhouwer"] = "Sculptor", ["Steengroeve"] = "Quarry", ["Uit de tuin"] = "Out of the Garden", ["Voorbij het rif"] = "Past the Reef", ["Koude voeten"] = "Cold Feet", ["Hoogtevrees"] = "Fear of Heights",
	["Opgewarmd"] = "Warmed Up", ["Springveer"] = "Spring Loaded", ["Niet te stoppen"] = "Unstoppable", ["Op eigen benen"] = "On My Own Feet", ["Op dreef"] = "On a Roll", ["Zonder rem"] = "No Brakes", ["Op het nippertje"] = "Close Call", ["Op andermans schouders"] = "On Their Shoulders",
	["Vliegbrevet"] = "Pilot's License", ["Kilometer"] = "Kilometer", ["Tien kilometer"] = "Ten Kilometers", ["Spaarder"] = "Saver", ["Stamgast"] = "Regular", ["Klusser"] = "Handyman", ["Sterrenkijker"] = "Stargazer", ["Alles gehaald"] = "Perfectionist", ["Volle kast"] = "Full Wardrobe",
	["Versteen één keer"] = "Petrify once", ["Versteen 5 keer met de lava vlak onder je"] = "Petrify 5 times with the lava right below you", ["Haal 100 m in Stuiter zonder te verstenen"] = "Reach 100 m in Bounce without petrifying",
	["Sta op 25 beelden van anderen"] = "Stand on 25 statues made by others", ["Speel op 7 verschillende dagen"] = "Play on 7 different days", ["Rond 10 opdrachten af"] = "Complete 10 missions", ["Verdien 8 sterren bij de uitdagingen"] = "Earn 8 stars in challenges", ["Verdien alle 30 sterren"] = "Earn all 30 stars", ["Bezit 6 hoeden"] = "Own 6 hats",
	-- uitdagingen
	["Lavasprint"] = "Lava Sprint", ["Muntjacht"] = "Coin Hunt", ["Maanspringen"] = "Moon Jump", ["Smalle steentjes"] = "Tiny Blocks", ["Brokkeldag"] = "Crumble Day", ["Storm"] = "Storm", ["Eén beeld"] = "One Statue", ["Nachtklim"] = "Night Climb", ["Losgeslagen"] = "On the Loose", ["Springfeest"] = "Bounce Party",
	["De lava stijgt anderhalf keer zo snel."] = "The lava rises one and a half times as fast.", ["Alleen munten tellen."] = "Only coins count.", ["Weinig zwaartekracht, dus je zweeft."] = "Low gravity, so you float.", ["Alle blokken zijn een stuk kleiner."] = "Every block is a lot smaller.",
	["Elk gewoon blok valt onder je weg."] = "Every normal block falls away under you.", ["De wind duwt je heen en weer."] = "The wind pushes you around.", ["Je kunt maar één kristal dragen."] = "You can only carry one crystal.", ["Je ziet alleen wat dichtbij is."] = "You can only see what's close.", ["Geen blok blijft op zijn plek."] = "No block stays in place.", ["Overal springkussens, dus hou koers."] = "Bounce pads everywhere, so stay on course.",
	-- dingen
	["Geen hoed"] = "No hat", ["Plukje"] = "Sprout", ["Hoorns"] = "Horns", ["Antenne"] = "Antenna", ["Pet"] = "Cap", ["Vlam"] = "Flame", ["Halo"] = "Halo", ["Kroon"] = "Crown", ["Graniethelm"] = "Granite Helmet", ["Wolkje"] = "Little Cloud", ["Kikkerogen"] = "Frog Eyes", ["Sterrenkroon"] = "Star Crown", ["Kristalkroon"] = "Crystal Crown",
	["Geen spoor"] = "No trail", ["Vonken"] = "Sparks", ["Blaadjes"] = "Leaves", ["Regenboog"] = "Rainbow", ["Sneeuw"] = "Snow", ["Sterrenstof"] = "Stardust", ["Bellen"] = "Bubbles", ["Kristalspoor"] = "Crystal Trail",
	["Graniet"] = "Granite", ["Klei"] = "Clay", ["IJs"] = "Ice", ["Jade"] = "Jade", ["Goud"] = "Gold", ["Obsidiaan"] = "Obsidian", ["Kristal"] = "Crystal",
	["Zakje munten"] = "Pouch of Coins", ["Kist munten"] = "Chest of Coins", ["Schatkamer"] = "Treasure Room", ["Kristalpakket"] = "Crystal Pack", ["Kristalkroon, kristalspoor en kristallen beelden"] = "Crystal crown, crystal trail and crystal statues",
	["munten"] = "coins", ["m"] = "m",
}
-- volgorde telt: de langste zinnen eerst
local REGELS: { { string } } = {
	{ "(.+) ([★☆]+)", "%1 %2" },
	{ "([%d%.]+) munten   (.+) op (%d+) m", "%1 coins   %2 at %3 m" },
	{ "Lava (%d+) m onder je", "Lava %1 m below you" }, { "(%d+) vaart", "%1 combo" },
	{ "(.+) Je pakte (%d+) munten%.", "%1 You grabbed %2 coins." }, { "(.+) Je verdient (%d+) munten%.", "%1 You earn %2 coins." },
	{ "Volgende ster bij ([%d%.]+) (%a+)%.", "Next star at %1 %2." }, { "Je beste van vandaag is ([%d%.]+) m%.", "Your best today is %1 m." }, { "Nog ([%d%.]+) m en je bent (.+) voorbij%.", "%1 m more and you pass %2." },
	{ "(%a+)%. (.+) Sterren bij (.+) (%a+)%.", "%1. %2 Stars at %3 %4." },
	{ "(%d+) van (%d+) sterren", "%1 of %2 stars" }, { "(%d+) van (%d+) gehaald", "%1 of %2 done" }, { "(%d+) sterren", "%1 stars" }, { "Je hebt (%d+) munten", "You have %1 coins" },
	{ "Prestatie gehaald: (%d+) munten en (.+)", "Achievement unlocked: %1 coins and %2" }, { "Prestatie gehaald: (%d+) munten", "Achievement unlocked: %1 coins" },
	{ "([%d%.]+) munten verdiend", "%1 coins earned" }, { "(.+) is van jou%.", "%1 is yours." }, { "Vrij te spelen met (.+)", "Unlock with %1" }, { "(.+) vandaag", "%1 today" },
	{ "(.+)%. (%d+) munten en (.+)%.", "%1. %2 coins and %3." }, { "(.+)%. (%d+) munten%.", "%1. %2 coins." },
	{ "Versteen (%d+) keer", "Petrify %1 times" }, { "Haal (%d+) m in (%a+)", "Reach %1 m in %2" }, { "Haal een vaart van (%d+)", "Get a combo of %1" }, { "Gebruik (%d+) springkussens", "Use %1 bounce pads" }, { "Klim samen ([%d%.]+) m", "Climb %1 m in total" },
	{ "Pak ([%d%.]+) munten", "Grab %1 coins" }, { "Pak (%d+) kristallen", "Grab %1 crystals" }, { "Klim in Versteen naar (%d+) meter", "Climb to %1 meters in Petrify" }, { "Klim (%d+) meter in totaal", "Climb %1 meters in total" }, { "Kom in Stuiter (%d+) meter hoog", "Reach %1 meters in Bounce" },
	{ "([%d%.]+) munten", "%1 coins" },
}
local klein: { [string]: string } = {}
for nl, en in ENGELS do klein[string.lower(nl)] = en end

function Taal.t(s: string): string
	if not Taal.engels then return s end
	if ENGELS[s] then return ENGELS[s] end
	if klein[s] then return string.lower(klein[s]) end -- in een zin, dus zonder hoofdletters
	for _, r in REGELS do
		local stukken = { string.match(s, "^" .. r[1] .. "$") }
		if stukken[1] then
			return (string.gsub(r[2], "%%(%d)", function(n)
				local st = stukken[tonumber(n) :: number] or ""
				if string.match(st, "^%d+%.%d%d%d$") then return (string.gsub(st, "%.", ",")) end
				return Taal.t(st)
			end))
		end
	end
	return s
end
return Taal
