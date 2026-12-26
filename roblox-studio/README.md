# Versteen en Stuiter voor Roblox

`Versteen.rbxl` is het complete project. Dubbelklik erop om het in Roblox Studio te openen.

## Proberen
1. Open `Versteen.rbxl` en druk op **Play** (F5).
2. Wil je dat voortgang en ranglijst bewaard worden? Publiceer eerst (File, Publish to Roblox) en zet dan in Studio bij de game-instellingen, Security, **Studio Access to API Services** aan.

Besturing: Versteen speelt met de gewone Roblox-besturing, **E**, **Shift** of de knop maakt een beeld. In Stuiter stuur je alleen links en rechts.

## Waar staat wat
| Wat | Waar |
| --- | --- |
| Toren (zelfde als op de website) | `src/shared/Toren.luau` |
| Prestaties, uitdagingen, prijzen | `src/shared/Doelen.luau` |
| Controle tegen valsspelen | `src/shared/Run.luau` |
| Opslag, ranglijst, beelden | `src/server/` |
| Spel, wereld en schermen | `src/client/` |

- Badges: maak ze op create.roblox.com en zet de nummers bovenin `src/server/init.server.luau`.
- Bestand opnieuw maken na een wijziging in `src`: `rojo build default.project.json -o Versteen.rbxl`.
- Regels testen: `lune run test/regels.luau`.
