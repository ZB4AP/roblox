# Versteen

Klimgame voor in de browser, op roblox.skln.nl. PHP met SQLite, geen buildstap en geen aparte database.

| Wat | Waar |
| --- | --- |
| Opbouw van de toren, moeilijkheid | `js/level.js` |
| Springen, verstenen, lava, munten | `js/sim.js` |
| Zones, kleuren, blokken, effecten | `js/wereld.js` |
| Poppetjes en prijzen | `js/figuur.js` |
| Menu, bediening, camera, opdrachten | `js/spel.js` |
| Ranglijst, beelden van spelers | `api.php`, `db.php` |

- PHP moet in `data/` kunnen schrijven. De database maakt zichzelf aan.
- Elke dag om 00:00 (Nederlandse tijd) komt er een nieuwe toren.
- `node test/bot.mjs` laat een robot 40 torens beklimmen en controleert of elke sprong haalbaar is.
