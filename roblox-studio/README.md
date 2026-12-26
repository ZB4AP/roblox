# Ultimate Jump Obby (impossible!!!!)

De Roblox-versie, met twee spelvormen: Versteen en Stuiter.

`UltimateJumpObby.rbxl` is het complete project. Dubbelklik erop om het in Roblox Studio te openen.

## Proberen
1. Open `UltimateJumpObby.rbxl` en druk op **Play** (F5).
2. Wil je dat voortgang en ranglijst bewaard worden? Publiceer eerst (File, Publish to Roblox) en zet dan in Studio bij de game-instellingen, Security, **Studio Access to API Services** aan.

Besturing: Versteen speelt met de gewone Roblox-besturing, **E**, **Shift** of de knop maakt een beeld. In Stuiter stuur je alleen links en rechts.

## Waar staat wat
| Wat | Waar |
| --- | --- |
| Toren (zelfde als op de website) | `src/shared/Toren.luau` |
| Prestaties, uitdagingen, prijzen | `src/shared/Doelen.luau` |
| Nederlands en Engels | `src/shared/Taal.luau` |
| Controle tegen valsspelen | `src/shared/Run.luau` |
| Opslag, ranglijst, beelden | `src/server/` |
| Spel, wereld en schermen | `src/client/` |

- Badges: maak ze op create.roblox.com en zet de nummers bovenin `src/server/init.server.luau`.
- Bestand opnieuw maken na een wijziging in `src`: `rojo build default.project.json -o UltimateJumpObby.rbxl`.
- Regels testen: `lune run test/regels.luau`.

## Verkopen voor Robux
Munten en het Kristalpakket (alleen uiterlijk) staan klaar in de winkel, maar hebben productnummers nodig:
1. Publiceer de game naar Roblox.
2. Maak op create.roblox.com bij de game vier **Developer Products** (Monetization) en kies zelf de prijs.
3. Zet de vier nummers bij `Doelen.ROBUX` in `src/shared/Doelen.luau` (in Studio: ReplicatedStorage, Gedeeld, Doelen) en publiceer opnieuw.

Zonder nummer is een product voor spelers onzichtbaar. Een aankoop wordt pas afgerond als hij bewaard is, dus **Studio Access to API Services** moet aan staan om het in Studio te testen.
