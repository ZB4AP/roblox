<?php
header('Cache-Control: no-cache');
header('X-Content-Type-Options: nosniff');
header('Referrer-Policy: same-origin');
$v = fn(string $p) => "$p?v=" . filemtime(__DIR__ . '/' . $p);
?><!doctype html>
<html lang="nl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, user-scalable=no">
<title>Versteen en Stuiter: klim hoger dan de lava</title>
<meta name="description" content="Beklim elke dag een nieuwe toren. Verander midden in de lucht in steen en spring van jezelf af. Jouw beelden helpen de volgende speler omhoog.">
<meta name="theme-color" content="#3aa7e0">
<meta property="og:title" content="Versteen">
<meta property="og:description" content="Elke dag een nieuwe toren. Hoe hoog kom jij voor de lava je pakt?">
<meta property="og:image" content="https://roblox.skln.nl/deel.jpg">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<meta name="apple-mobile-web-app-title" content="Versteen">
<link rel="manifest" href="manifest.webmanifest">
<link rel="icon" href="icoon.png">
<link rel="apple-touch-icon" href="icoon.png">
<link rel="preload" href="fonts/bungee.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="<?= $v('css/stijl.css') ?>">
<script type="importmap">{"imports":{
"three":"./js/lib/three.module.min.js",
"level":"./<?= $v('js/level.js') ?>",
"sim":"./<?= $v('js/sim.js') ?>",
"figuur":"./<?= $v('js/figuur.js') ?>",
"wereld":"./<?= $v('js/wereld.js') ?>",
"doelen":"./<?= $v('js/doelen.js') ?>",
"stuiter":"./<?= $v('js/stuiter.js') ?>",
"geluid":"./<?= $v('js/geluid.js') ?>"}}</script>
</head>
<body class="menu" data-sw="<?= $v('sw.js') ?>">
<canvas id="beeld" aria-label="Speelveld"></canvas>
<div id="gloed" aria-hidden="true"></div>

<div id="hud" aria-hidden="true">
  <div id="meter"><b id="hoogte">0</b><span>m</span><div id="doel"></div></div>
  <div id="rechts"><div class="munt" id="hudmunt">0</div><button id="stop" aria-label="Pauze"><i></i><i></i></button></div>
  <div id="vaart"><b></b><span></span></div>
  <div id="lavameter"><i></i><span></span></div>
  <div id="tip"></div>
  <div id="flits"></div>
</div>
<div id="toast" role="status"></div>
<div id="touch">
  <div id="stick"><i></i></div>
  <button id="kversteen" aria-label="Versteen"><span id="ladingen"><i></i><i></i><i></i></span>Versteen</button>
  <button id="kspring" aria-label="Spring">Spring</button>
</div>

<main id="menu" class="scherm">
  <header><div class="munt" id="menumunt">0</div><span class="knoppen"><button class="vlak" id="installeer" hidden>Installeer</button><button class="vlak" id="geluid" aria-pressed="true">Geluid aan</button></span></header>
  <section class="onder">
    <h1 id="titel">Versteen</h1>
    <p id="uitleg">Klim voor de lava uit. Te ver om te springen? Verander in steen en spring van jezelf af.</p>
    <div id="kies" role="radiogroup" aria-label="Kies een game"><button role="radio" data-spel="versteen">Versteen<span>Klimmen en springen</span></button><button role="radio" data-spel="stuiter">Stuiter<span>Vanzelf omhoog, jij stuurt</span></button></div>
    <button class="groot" id="speel">Speel de dagtoren</button>
    <p id="dagregel"></p>
    <nav><button class="vlak" data-open="lijst">Ranglijst</button><button class="vlak" data-open="uitdagingen">Uitdagingen</button><button class="vlak" data-open="winkel">Uiterlijk</button><button class="vlak" data-open="prestaties">Prestaties</button><button class="vlak" data-open="opdrachten">Opdrachten</button><button class="vlak" id="oefen">Oefenen</button></nav>
  </section>
</main>

<section id="klaar" class="scherm" hidden>
  <div class="paneel">
    <h2 id="ktitel"></h2>
    <div id="kscore"><b></b><span>meter</span></div>
    <p id="krivaal"></p>
    <ul id="kprest"></ul>
    <form id="naamform" hidden><label for="naam">Spelersnaam voor de ranglijst</label><div><input id="naam" maxlength="14" autocomplete="off" placeholder="Niet je echte naam"><button class="vlak">Opslaan</button></div></form>
    <ul id="kopdr"></ul>
    <button class="groot" id="weer">Nog een keer</button>
    <nav><button class="vlak" id="deel">Daag iemand uit</button><button class="vlak" id="naarmenu">Menu</button></nav>
  </div>
</section>

<section id="pauze" class="scherm" hidden><div class="paneel"><h2>Pauze</h2><button class="groot" id="verder">Speel verder</button><nav><button class="vlak" id="opgeven">Stop deze poging</button></nav></div></section>

<dialog id="lijst"><div class="kop"><h2 id="lijsttitel">Ranglijst</h2><button class="vlak" data-dicht>Sluit</button></div><ol id="ranglijst"></ol></dialog>
<dialog id="winkel"><div class="kop"><h2>Uiterlijk</h2><button class="vlak" data-dicht>Sluit</button></div><p class="klein">Munten verdien je door te spelen. Er is niets te koop met echt geld.</p><div id="tabs" role="tablist"><button role="tab" data-tab="skin">Poppetje</button><button role="tab" data-tab="spoor">Spoor</button><button role="tab" data-tab="beeld">Beeld</button></div><div id="skins"></div></dialog>
<dialog id="uitdagingen"><div class="kop"><h2>Uitdagingen</h2><button class="vlak" data-dicht>Sluit</button></div><p class="klein" id="sterstand"></p><div id="uitdlijst"></div></dialog>
<dialog id="prestaties"><div class="kop"><h2>Prestaties</h2><button class="vlak" data-dicht>Sluit</button></div><p class="klein" id="preststand"></p><ul id="prestlijst"></ul></dialog>
<dialog id="opdrachten"><div class="kop"><h2>Opdrachten van vandaag</h2><button class="vlak" data-dicht>Sluit</button></div><ul id="opdrlijst"></ul></dialog>
<dialog id="ios"><div class="kop"><h2>Op je beginscherm</h2><button class="vlak" data-dicht>Sluit</button></div><ol class="stappen"><li>Tik in Safari op Deel, het vierkant met het pijltje omhoog.</li><li>Kies Zet op beginscherm.</li><li>Tik op Voeg toe.</li></ol></dialog>
<noscript>Versteen heeft JavaScript nodig.</noscript>
<script type="module" src="<?= $v('js/spel.js') ?>"></script>
</body>
</html>
